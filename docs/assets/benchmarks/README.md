# FPGA front-end software-model benchmarks

These figures and summaries come from `orbslam-timing-and-benchmarks.zip`. They compare ORB-SLAM2 using features from a software model of the FPGA ORB front end with OpenCV ORB baselines. The extended experiments use model revision `6419c75`, a 2/2/1 engine allocation across three pyramid levels, and two runs per configuration.

![Extended benchmark dashboard](more_datasets/dashboard.png)

| Sequence | Trajectory figure |
|---|---|
| EuRoC MH_01 | [Overlay](more_datasets/traj_euroc_MH01.png) |
| EuRoC V1_02 | [Overlay](more_datasets/traj_euroc_V102.png) |
| KITTI odometry 07, full view resized | [Overlay](more_datasets/traj_kitti_07r.png) |
| TUM monoVO 01 | [Overlay](more_datasets/traj_monovo_01.png) |

Compare the [tracking timeline](more_datasets/tracking_timeline.png) with [trajectory error](more_datasets/ate_bars.png) to see how much of each sequence contributed to the error. TUM monoVO 01 reports loop-segment alignment where ground truth is available. See the archive's [dataset preparation notes](more_datasets/README.md) and the repository's [extended results write-up](../../../reports/tests/2026-11-27-orb-slam2-extended/README.md).

- Extended plots: [keypoints and drops by pyramid level](more_datasets/levels_221.png), [CPU timing distributions](more_datasets/timing_violin.png). CPU timing includes model execution.
- Earlier comparison plots: [ATE](paper_figs/fig1_ate.png), [descriptor drops](paper_figs/fig2_drops.png), [trajectories](paper_figs/fig3_traj.png), [tracking](paper_figs/fig4_tracking.png), and [reported numbers](paper_figs/numbers.txt).
- Extended data: [summary CSV](more_datasets/summary.csv) and [per-run JSON](more_datasets/summary_runs.json).

| Archive series | Aggregate summary | Individual runs |
|---|---|---|
| Original | [JSON](results/summary_agg.json) | [JSON](results/summary_runs.json) |
| v2 | [JSON](results_v2/summary_agg.json) | [JSON](results_v2/summary_runs.json) |
| v3 | [JSON](results_v3/summary_agg.json) | [JSON](results_v3/summary_runs.json) |
| v4 | [JSON](results_v4/summary_agg.json) | [JSON](results_v4/summary_runs.json) |
