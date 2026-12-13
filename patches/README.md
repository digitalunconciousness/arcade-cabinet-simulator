# MAME patch series
Each `*.patch` here is a `git format-patch` export of a commit we keep on
top of upstream MAME, kept under VCS so the tree at `vendor/mame/` can be
re-cloned at will without losing our work.
## Apply to a fresh clone
From the repository root:
```bash
bash tools/fetch-mame.sh
```
It fetches upstream MAME at the commit named in `MAME_BASE` (that one commit, no
history) into `vendor/mame/`, then runs `git am` on every patch in numbered order.
It refuses to touch a `vendor/mame/` that already exists. CI runs the same script,
and each release's notes name the commit.
## Regenerate after editing the MAME tree
Commit inside `vendor/mame/` as
`digitalunconciousness <240414701+digitalunconciousness@users.noreply.github.com>`
and with `TZ=UTC git commit`: each patch's `From:` and `Date:` lines come from the
commit, and this repository is public. Then, from the repository root:
```bash
source patches/MAME_BASE
git -C vendor/mame format-patch -o "$PWD/patches/" --start-number=1 "$MAME_COMMIT"..HEAD
```
A `vendor/mame/` cloned before `MAME_BASE` existed sits on an older MAME commit.
Move its commits onto the pinned one first:
```bash
source patches/MAME_BASE
git -C vendor/mame fetch --depth 1 origin "$MAME_COMMIT"
git -C vendor/mame rebase --onto FETCH_HEAD "$(git -C vendor/mame rev-list --max-parents=0 HEAD)"
```
Conflicts in the two generated files (`nld_devinc.h`, `lib_entries.hxx`) are
expected across MAME versions: regenerate them with the scripts in
`src/lib/netlist/build/`. To move to a newer MAME, change `MAME_BASE` in the same
commit as the regenerated patches.
## Current series
- `0001-Add-FAULT_BUFFER-netlist-device-for-runtime-fault-in.patch`
  - Adds `FAULT_BUFFER` netlist device with stuck-hi / stuck-lo / open modes.
  - Registers it in the build (`netlist.lua`) and the two checked-in
    generated files (`nld_devinc.h`, `lib_entries.hxx`).
- `0002-Add-cabinet_bus-plugin-socket-bridge-for-the-cabinet.patch`
  - Adds `plugins/cabinet_bus/` (Lua plugin + `plugin.json`).
  - Opens `127.0.0.1:5051`, accepts JSON-line commands
    (`ping / get_state / pause / resume / soft_reset`), returns JSON-line
    replies. Defaults to `start: false`; load with `-plugin cabinet_bus`.
