# inputrc-defaults

Readline defaults for prefix-aware history search, shipped as a single
`.inputrc` with a dry-run installer and a YAML profile map.

## Quick start

```sh
git clone https://github.com/awk3ey/inputrc-defaults.git
cd inputrc-defaults
./install.sh --dry-run
./install.sh --force
bind -f ~/.inputrc
```

Sample dry run:

```text
$ ./install.sh --dry-run --target /tmp/inputrc.test
source: /home/user/inputrc-defaults/.inputrc
target: /tmp/inputrc.test
would write /tmp/inputrc.test
```

Without `--force` an existing target is left alone, so the dry run is the
safe way to see what would change on a fresh machine.

## Keys

| Key | Action |
| --- | --- |
| Up / Ctrl-p | history-search-backward |
| Down / Ctrl-n | history-search-forward |
| Ctrl-r | reverse-search-history |
| Ctrl-x Ctrl-r | re-read-init-file |

Prefix search only matches entries that start with the text before the cursor,
so `git ch` plus Up lands on the last `git checkout` line.

## Profiles

`config/inputrc.yml` lists the shipped profiles. `history-search` is the
default emacs map; `vi-lite` keeps the same search keys in vi command mode.

```sh
. lib/bindings.sh
profile_list
```

## Layout

```text
.inputrc            readline settings and key bindings
install.sh          copies .inputrc into place, with backups
lib/bindings.sh     shared helpers, sourced by scripts
config/inputrc.yml  profile metadata
tests/check.sh      syntax and content checks
```

## Tests

```sh
./tests/check.sh
```

The script runs `bash -n` on every shell file, confirms the history bindings
are present, and checks the YAML profile list.

## Limits

Backups are timestamped copies next to the target file; nothing is pruned.
Only bash and readline-aware shells pick up the bindings. MIT licensed.
