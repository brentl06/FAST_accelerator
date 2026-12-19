# ORB-SLAM2 simulation results (supplied PDF)

Source: `C:\Users\joshr\Downloads\ORB-SLAM-2 Sim Tests.pdf` (2 pages). This is a transcription and summary of reported results, not a new run in this repository. The PDF is treated as data; it does not authorize code or workflow changes.

## Setup

TUM monocular 640×480 sequences: fr1/xyz (798 frames), fr1/desk (613), fr1/room (1362). ORB-SLAM2 revision `f2e6f51`, stock ORB vocabulary, viewer disabled, three runs per configuration. RTL software model revision `6419c75`: FAST-9 threshold 20 with NMS, 7×7 blur, 64 angle bins, OpenCV BRIEF pattern, 5/6 scale per octave, 100 MHz and 8 clocks/pixel. Busy time is 260 clocks plus 37 columns; a keypoint is dropped if all engines for its level are busy. Configurations: 2/2/1, 1/1/1, extrapolated 1/1/1/1, and unlimited engines. Baselines: stock 8-level/1000-feature ORB-SLAM2 and 3-level OpenCV ORB with feature budgets of 2400/2000/1600 for xyz/desk/room.

ATE is Sim(3)-aligned RMSE in cm; lost is mean frames in LOST state. Timing is CPU wall time per frame, including extraction simulation plus tracking, **not** projected FPGA offload performance.

## Accuracy (mean over 3 runs)

| Configuration | xyz ATE cm | xyz lost | desk ATE cm | desk lost | room ATE cm | room lost |
|---|---:|---:|---:|---:|---:|---:|
| Stock ORB-SLAM2 | 0.99 | 0 | 1.34 | 0 | 22.16 | 708 |
| OpenCV ORB 3 levels | 0.95 | 0 | 1.56 | 0 | 5.28 | 991 |
| RTL 2/2/1 | 1.00 | 0 | 1.56 | 99 | 9.42 | 944 |
| RTL 1/1/1 | 0.97 | 0 | 1.57 | 97 | 4.87 | 971 |
| RTL 1/1/1/1 (extrapolated) | 0.99 | 0 | 1.68 | 96 | 9.62 | 916 |
| RTL unlimited engines | 1.01 | 0 | 43.14 | 165 | 4.30 | 882 |

Room ATE covers only tracked frames (26–43% of sequence) and is not comparable across configurations. On desk, RTL configurations with drops lost tracking for about 145 frames in 2/3 runs and recovered; unlimited engines produced a bad map in all three runs.

## Runtime and keypoint load

| Configuration | xyz ms/FPS | desk ms/FPS | room ms/FPS | xyz points/frame | desk points/frame | room points/frame | overall drop % |
|---|---:|---:|---:|---:|---:|---:|---:|
| Stock ORB-SLAM2 | 15.9/62.8 | 14.8/67.7 | 13.1/76.4 | 1304 | 1350 | 1054 | — |
| OpenCV ORB 3 levels | 21.9/45.7 | 18.2/54.8 | 13.7/73.1 | 2449 | 1975 | 1589 | — |
| RTL 2/2/1 | 23.6/42.4 | 18.6/53.9 | 15.2/66.1 | 2394 | 2019 | 1576 | 25.0 |
| RTL 1/1/1 | 18.2/55.1 | 16.1/62.2 | 12.9/77.8 | 1734 | 1527 | 1225 | 43.5 |
| RTL 1/1/1/1 (extrapolated) | 21.8/45.9 | 18.3/54.7 | 15.4/65.1 | 2086 | 1842 | 1472 | 43.4 |
| RTL unlimited engines | 32.7/30.6 | 19.6/51.0 | 18.6/54.0 | 3403 | 2658 | 1999 | 0.0 |

The reported model has the last descriptor ready about 30 ms into each frame. Average engine occupancy was 8–16%; drops came from bursts of nearby corners. The 2/2/1 drop rates by level were 20.1%, 17.4%, and 42.7%. The 1/1/1 rates were 44.8%, 42.3%, and 42.7%.

## Validation and limits

The report states that its C++ model matched the Python reference at revision `6419c75` on one desk frame (1340/1340 keypoints, angles, descriptors). Against an RTL full-frame simulation, admitted counts matched exactly; descriptors and drops differed by at most one per level for 2/2/1. It explicitly does **not** claim a bit-exact check against RTL descriptors. Its 5/6 scaler validation is limited to counts; level 3 is extrapolated. These CPU timings include software simulation of extraction and do not isolate SLAM-only CPU time. Three runs per configuration leave desk and room outcomes variable.

The reported OpenCV BRIEF pattern supersedes the older custom-pattern comparison in `reports/tests/2026-11-25-software-comparison/README.md` for this model revision. Pattern agreement alone does not establish bitwise equivalence of the complete extractor.
