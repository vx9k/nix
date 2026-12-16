# sched_ext: scx_lavd replaces BORE while it runs (BORE comes back if it
# exits or crashes). LAVD ranks tasks by latency-criticality, worked out from
# who wakes whom, so the input -> game -> render -> present chain runs ahead
# of background work. That fits a single-CCD Ryzen 5 5600XT: one shared L3,
# no hybrid cores, so cache-topology schedulers (bpfland, cake) have nothing
# to gain over it.
#
# Gaming mode is scx_loader's built-in `--performance --pinned-slice-us 500`:
# all cores, no core compaction. Switch at runtime with
# `scxctl switch --sched lavd --mode lowlatency`, or `scxctl stop` for BORE.
{
  services.scx-loader = {
    enable = true;
    config = {
      default_sched = "scx_lavd";
      default_mode = "Gaming";
    };
  };
}
