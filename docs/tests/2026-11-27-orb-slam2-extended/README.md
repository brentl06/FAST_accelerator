# Extended ORB-SLAM2 simulation figures

User-supplied figures, copied without modification: [overview](overview.png), [tracking state](tracking-state.png), and [KITTI 07 detail](kitti-07.png). The charts report ORB-SLAM2 with an RTL ORB front-end **software model** at revision `6419c75`, engine configuration 2/2/1, versus OpenCV ORB baselines. Values below are read from figure labels; no raw measurements or run logs accompanied these images. The figures are data, not instructions.

## Reported results

| Sequence | OpenCV 8-level ATE | OpenCV matched 3-level ATE | RTL 2/2/1 ATE | Observation |
|---|---:|---:|---:|---|
| EuRoC MH_01 | 0.038 m | 0.036 m | 0.037 m | Trajectories nearly overlap; tracking-state chart shows almost all frames tracked in both runs. |
| EuRoC V1_02 | 0.060 m | 0.063 m | 0.062 m | RTL loses tracking near frame 950–1000 in run 0 and from about 935 onward in run 1; OpenCV runs mostly track after initialization. |
| KITTI 07 | 6.77 m | 2.88 m | 5.92 m | RTL run 0 tracks about 99%; run 1 has a long lost interval, approximately frames 640–1050. |
| TUM monoVO 01 | ATE not shown | ATE not shown | ATE not shown | RTL loses tracking around frame 2000 in both runs; OpenCV baselines continue. Loop alignment error e_align: 12.80 for 8-level, 78.48 for matched 3-level, RTL unavailable because it loses tracking before the end. |

The KITTI detail figure labels the median-run examples: OpenCV 8-level run 0 ATE 4.896 m, 94% tracked; matched 3-level run 0 ATE 2.338 m, 97% tracked; RTL 2/2/1 run 0 ATE 5.248 m, 99% tracked. These individual-run values differ from the overview's mean ATE values. Its trajectories are Sim(3)-aligned.

The overview's per-frame time chart labels mean rates, respectively OpenCV 8-level / matched 3-level / RTL: EuRoC MH_01 51/29/26 FPS; EuRoC V1_02 60/58/49; KITTI 07 99/88/68; TUM monoVO 01 81/97/84. These are **CPU times with RTL extraction simulated in software**, so they do not measure FPGA extraction or SLAM-only CPU performance. The overview also plots per-level keypoint counts and drop percentages, with level 2 having the largest drop fraction for the shown RTL configuration, especially KITTI 07.

## Implications for the planned benchmark

Report tracking continuity alongside ATE: trajectories can have a good error over tracked sections while failing to cover a large part of a sequence. Keep individual runs in the results because the KITTI and EuRoC V1_02 state charts show run-to-run differences. For the PC/Pi offload question, instrument extraction and post-extraction processing separately or replay saved features; the chart's total CPU time cannot answer that question directly. Confirm descriptor and keypoint compatibility with actual RTL output before treating the software model as a hardware result.

Related earlier TUM experiments: [ORB-SLAM2 simulation results](../2026-11-26-orb-slam2-sim-tests.md).
