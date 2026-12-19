# ORB-SLAM on FPGA
A vision front end built off budget hardware (Nexys A7-100T and OV7670 camera) that extracts ORB features and sends them to PC running ORB-SLAM2 for camera tracking and mapping.
This project is based off Vibhakar Vemulapati and Deming Chen’s [ORB-based SLAM accelerator on SoC FPGA](https://arxiv.org/html/2207.08405v1#S3.E2).

![Animated hardware demo showing the ORB-SLAM2 map and incoming feature markers updating on the host laptop](docs/assets/demo-tracking.gif)
*Hardware demo pointed at a kitchen table with ORB-SLAM2 map on the left and feature locations on the right. Note: image frames did not stream with features through ethernet*

**What I Did:** I rebuilt their design to learn deeply about mapping vision to hardware, and to improve my past ORB attempts by moving toward a streaming architecture.

I also wanted to see how FPGAs could support more complex systems without an SoC. Further testing requires a higher quality camera, further development, and would benefit from an SoC board.

## System overview
```mermaid
%%{init: {"flowchart": {"diagramPadding": 0}}}%%
flowchart LR
    Camera[OV7670 camera] --> FPGA[Nexys A7-100T ORB front end]
    FPGA -->|UDP feature packets| Host[Host PC running ORB-SLAM2]
```
The FPGA takes inputs from the OV7670 camera (low quality at 0.3 MP), builds three-level image pyramid with 1.2x scaler, and feeds each level into its own ORB engine that computes rBRIEF descriptors for extracted FAST features that survive non max suppression. The three levels have 2, 2, and 1 BRIEF engines respectively.

The ORB front end streams pixels through detection and orientation. Each BRIEF engine works on one keypoint at a time and needs at least 256 clock cycles to produce a 256-bit descriptor. The five engines are split 2/2/1 across the three pyramid levels. If all engines at a keypoint’s level are busy when it is ready for dispatch, the hardware drops that keypoint.

Architecture tree below:
```text
orb_udp_board_top.sv
├── ssd_status.sv
├── image_scaler.sv ×2
├── system_top.sv
│   ├── camera_capture_top.sv
│   ├── orb_engine_top.sv ×3
│   │   ├── line_window.sv ×2
│   │   ├── fast_top.sv
│   │   │   ├── fast_score.sv
│   │   │   └── fast_nms.sv
│   │   ├── fifo_sync.sv
│   │   ├── gaussian_blur.sv
│   │   ├── orientation_top.sv
│   │   │   ├── moment_compute.sv
│   │   │   └── quadrant_angle_compute.sv
│   │   ├── brief_engine.sv
│   │   └── round_robin_arbiter.sv
│   └── descriptor_output.sv
│       ├── round_robin_arbiter.sv
│       └── fifo_sync.sv
├── descriptor_udp_packetizer.sv
└── orb_udp_stack.sv
```

![Notebook sketch showing image scaling, pixel buffers, FAST, orientation, and BRIEF engines](docs/assets/orb-architecture-sketch.jpg)
*Sketch of the ORB engines.*

## Accuracy Evaluation
I developed an ideal software model of the RTL engine for quick testing against datasets without needing hardware sim. The three level model engine was evaluated in ORB-SLAM2 against 8-level and 3-level OpenCV ORB baselines.

The tests cover four sequences:
- **EuRoC MH_01** — An indoor drone flight through a machine hall. [EuRoC MAV dataset](https://projects.asl.ethz.ch/datasets/euroc-mav/)
- **EuRoC V1_02** — An indoor drone flight in a motion-capture room. [EuRoC MAV dataset](https://projects.asl.ethz.ch/datasets/euroc-mav/)
- **KITTI odometry 07** — A road sequence recorded from a moving car. [KITTI odometry benchmark](https://www.cvlibs.net/datasets/kitti/eval_odometry.php)
- **TUM monoVO 01** — A single-camera loop used to measure accumulated drift. [TUM monoVO dataset](https://vision.in.tum.de/data/datasets/mono-dataset)
![Trajectory overlays and error comparisons for the FPGA front-end software model and OpenCV on EuRoC MH_01, EuRoC V1_02, KITTI 07, and TUM monoVO 01](docs/assets/benchmarks/trajectory-comparison.png)
*Measuring error of three ORB-SLAM2 configs against various datasets*

As shown above, the ideal model of the ORB extractor yields similar accuracy to the other software OpenCV configurations, with tracking lost in the final dataset run. In the future, it could be interesting to explore what the smallest ORB/BRIEF configuration in hardware could still result in usable features for SLAM.

However, these results were not able to be replicated in physical testing. The most likely cause is **due to the lower quality of the camera** that I had available (0.3 mp). Future efforts could most benefit from a higher quality camera, which would not increase hardware complexity as only size of line buffers and FIFO depths would change.

## Speed Evaluation
The key aspect of the paper was that the ORB extraction was a large bottleneck in the ORB-SLAM2 algorithm. So I tested it below by splitting the algorithm into extraction and tracking phases, which were both measured.

The chart below shows average **host time per frame** on TUM `fr1_xyz`, left shows avg for all frames in the dataset run and the right for successfully tracked frames only. Gray is feature extraction or unpacking, orange is the rest of tracking, and the label above each bar is the total in milliseconds.

OpenCV extracts features on the PC. In the FPGA-model replay, the PC unpacks precomputed features from ethernet in about 0.02 ms per frame.
![Mean host time on TUM fr1_xyz for all frames and successfully tracked frames, split into extraction or ingest and the rest of tracking](docs/assets/host-timing-tum.png)
The results suggest a clear speedup in steady tracking (5.8 ms decrease) but near no benefits when considering the entire run. Initialization of the map took significantly more frames in the FPGA case, resulting in a much higher total average/frame. It may be that early features getting dropped by lack of BRIEF engines are contributing to higher initilization times.

In the future, it is best to explore different configurations of BRIEF engines with image pyramid levels to reduce the initialization time and reach the ideal speedup of accelerated ORB extraction.

## Build and run
The [hardware](hardware/) folder contains RTL, constraints, testbenches, and the Vivado project. The [software](software/) folder contains ORB-SLAM2 integration and host utilities. See [reports](reports/) for validation and synthesis results and [docs](docs/) for figures and demo media.
1. Open `hardware/vivado/ORB-SLAM-on-FPGA.xpr` in Vivado. The board top is `orb_udp_board_top`, targeting `xc7a100tcsg324-1`. Follow the [Vivado project notes](hardware/vivado/README.md) for the build settings.
2. From the repository root, clone the host code and apply the patch for the tested PC integration:

   ```sh
   git clone https://github.com/raulmur/ORB_SLAM2.git software/ORB_SLAM2
   git -C software/ORB_SLAM2 checkout --detach f2e6f51cdc8d067655d90a78c06261378e07e8f3
   git -C software/ORB_SLAM2 apply ../patches/orbslam2-pc-integration.patch
   ```

   Follow the ORB-SLAM2 README in that checkout for dependencies. See the [descriptor output notes](hardware/rtl/system_top/descriptor_output.md) for the board interface.
