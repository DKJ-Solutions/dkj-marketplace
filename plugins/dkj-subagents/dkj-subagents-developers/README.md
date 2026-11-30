# dkj-subagents-developers -- deprecated, renamed to dkj-specialists-developers

The specialist team family was renamed from `dkj-subagents` to `dkj-specialists` in 8.0.0
([#4618](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4618)). The team now lives in
[`dkj-specialists-developers`](https://github.com/DKJ-Solutions/dkj-marketplace/tree/main/plugins/dkj-specialists/dkj-specialists-developers).

This plugin keeps the old name for one release and carries nothing but a SessionStart notice that names
the migration command, so a repo that updates before it migrates sees the rename instead of silently
losing its specialists. Install `dkj-specialists-developers`, run the migration, and remove this plugin. A
later release drops it.