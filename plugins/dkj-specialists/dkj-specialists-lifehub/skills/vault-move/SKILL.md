---
name: vault-move
description: >-
  Move a vault note or folder and rewrite its wikilinks. Use for an owed "move X to Y".
---

# /vault-move: a move is a move, never a copy

**Ian (04-03, Information Architect) owns this skill.** Ian has no shell, so he cannot move or delete a
file, and a "move" with Read/Write/Edit alone is a copy that leaves the original behind: a duplicate
name, which #4504 forbids. So **his deliverable names each owed move as `move <from> -> <to>`, and the
main thread runs this script** on it, the same way it runs the word count after Ian returns (#4763).
It works directly in the hub's store, with no branch or PR (#4214).

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/vault-move/move-note.ps1" -VaultRoot <vault folder> -From <vault-relative path> -To <vault-relative path> [-DryRun]
```

- `-VaultRoot`: the vault's absolute folder (the hub's settings name it).
- `-From` / `-To`: vault-relative paths, a `.md` file, or a folder for a dossier's subtree.
- `-DryRun`: prints the moves and the rewrites and changes nothing. **Run it first** for a folder or a
  move that touches many links, then run it for real.

**What it does.** Creates the destination's parent folder, moves the file or the subtree, then rewrites
every `[[old/path]]` in every `.md` file under the vault (the moved subtree included): the alias,
heading, `.md`, table-cell (`[[old/path\|alias]]`) and embed (`![[...]]`) forms too, and every HTML internal link (`data-href`, and `href` with its URL encoding kept as written), matched case-insensitively with the rest of the link
kept as written. A bare-name link `[[Name]]` is left alone, the vault resolves it by name. A rewritten
file is saved as UTF-8 without a BOM with its line endings kept; a file with no matching link is not
touched. Dot-folders (`.obsidian`) are not scanned. It prints each moved item, each rewritten file with
its link count, and a summary.

**What it refuses** (exit 1, nothing changed): a path outside the vault root, a missing source, an
existing destination (nothing is ever overwritten), a destination inside the source folder, and a file
move whose source or destination is not a `.md` path. It deletes nothing except through the move.

**Under Obsidian Sync, a move waits for every device** (#5420). Sync overwrites nothing, so a device
that still holds the old paths writes them back on its next sync. Measured in a consumer: after a folder
reorganisation, 15 stale copies from the old layout were back in the vault, each with a newer twin at
the new path. So, before a rename or a folder move:

1. Let Sync finish on every device. Then each other device is either off or running Obsidian.
2. Run this script while Obsidian runs on this machine, or make the move inside Obsidian itself. Either
   way Sync sees a move, not a delete plus a create.

**Archiving is moving**, so an archive is a move to the archive folder, never a delete. A file inside
the vault's rules folder is never a source or a destination ([`vault-schema.md`](../agenda-sync/vault-schema.md#the-rules-folder-no-writer-writes-there), #4731).
The script's suite is `scripts/tests/vault-move.tests.ps1` in the source repo.
