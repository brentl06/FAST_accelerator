Visuals for the v3 RTL model (6419c75, 2/2/1, 8 clk/px) vs OpenCV ORB-SLAM2 on EuRoC, KITTI and TUM monoVO.
Rebuild: python3 analyze_more.py && python3 plots.py
How images were prepared (see prep.py):
- EuRoC MH_01 / V1_02, cam0: centre-cropped 752x480 -> 640x480 (cx -= 56). Distortion kept; ORB-SLAM2 undistorts keypoints. EuRoC.yaml intrinsics otherwise unchanged.
- KITTI odometry 07 (2011_09_30_drive_0027, image_00): full 1226x370 view resized to 640x193 (scale 640/1226), fx/fy/cx/cy scaled. The 640-wide centre crop (kitti_07) is in results_excluded/ — OpenCV 8-level segfaulted and the RTL model lost tracking immediately.
- TUM monoVO sequence_01: undistorted from the dataset FOV model to its own 640x480 pinhole target (fx=256, fy=254.4). Ground truth exists only on start and end loop segments; e_align is the RMS disagreement after separately Sim(3)-aligning each segment.
Two runs per config. Timing is CPU wall-clock; RTL extract time is the software model, not FPGA time.
