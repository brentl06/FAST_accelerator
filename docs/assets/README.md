# Project figures

The [original architecture sketch](orb-architecture-sketch.jpg) documents the design of the FPGA ORB pipeline. The [benchmark gallery](benchmarks/README.md) includes the archived comparison plots and their data.

## Demo media

The source is `IMG_5054.mov`. Approximate timestamps are measured from the start of the recording.

| Figure | Time | Content |
|---|---:|---|
| [Animated tracking demo](demo-tracking.gif) | 0:43–0:49 | Six-second looping GIF at 400 × 711 pixels and 8 FPS. This is the README asset for portfolio reuse. |
| [Board close-up](demo-board.jpg) | 0:06.5 | FPGA board, cabling, and host feature display |
| [Tracking demo](demo-tracking.jpg) | 0:45.6 | ORB-SLAM2 map viewer and feature display with the board in the foreground |

## Host timing

The [TUM-only chart used in the README](host-timing-tum.png) compares all frames with successfully tracked frames on `fr1_xyz`.

The [timing chart](host-timing.png) and [machine-readable summary](host-timing.json) come from the `timing/` directory of `orbslam-timing-and-benchmarks.zip`. Runs used an eight-core Intel Xeon VM. The FPGA path replayed features from the 2/2/1 software model. `TrackMonocular` excludes local mapping and loop closing. System latency adds an estimated 33.3 ms to host tracking for the FPGA path.

## Existing figures

- [TUM feature examples](../../reports/tests/2026-11-24-tum/examples.png) and [threshold-20 hardware/software comparison](../../reports/tests/2026-11-24-tum/hardware-vs-software-t20.png)
- [Software comparison](../../reports/tests/2026-11-25-software-comparison/side-by-side.png)
- [Extended benchmark overview](../../reports/tests/2026-11-27-orb-slam2-extended/overview.png), [tracking states](../../reports/tests/2026-11-27-orb-slam2-extended/tracking-state.png), and [KITTI 07 detail](../../reports/tests/2026-11-27-orb-slam2-extended/kitti-07.png)
- The benchmark archive also contains ATE, descriptor-drop, trajectory, and tracking-state plots under `benchmarks/paper_figs/`, plus per-dataset plots under `benchmarks/more_datasets/`.
