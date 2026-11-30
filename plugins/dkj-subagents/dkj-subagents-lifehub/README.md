# dkj-subagents-lifehub -- deprecated, renamed to dkj-specialists-lifehub

The specialist team family was renamed from `dkj-subagents` to `dkj-specialists` in 8.0.0
([#4618](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4618)). The team now lives in
[`dkj-specialists-lifehub`](https://github.com/DKJ-Solutions/dkj-marketplace/tree/main/plugins/dkj-specialists/dkj-specialists-lifehub).

This plugin keeps the old name for one release and carries nothing but a SessionStart notice that names
the migration command, so a repo that updates before it migrates sees the rename instead of silently
losing its specialists. Install `dkj-specialists-lifehub`, run the migration, and remove this plugin. A
later release drops it.