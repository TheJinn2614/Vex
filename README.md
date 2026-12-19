# vex

A command-line swiss-army knife for the **tedious chores** of a CTF
(HackTheBox / TryHackMe style). It spins up listeners, upgrades shells, serves
files, moves loot, summarizes your scans, remembers the target IP and scaffolds
your notes - the repetitive stuff you do on every single box.

**vex does not solve, exploit, or hack anything for you.** That's the whole
point: it automates the chores so you can spend your brain on the actual
challenge. Every command it runs is printed before it runs, so you stay in
control and keep learning the underlying tools.

- Pure **Python standard library** - no `pip install`, runs on a bare Ubuntu.
- **Linux only.** Built for an attacker VM (tested on Ubuntu + Terminator).

---

## Install

### One-liner (fast)

```bash
curl -fsSL https://raw.githubusercontent.com/TheJinn2614/vex/main/install.sh | bash
```

This downloads vex to `~/.local/vex`, symlinks the `vex` command into
`~/.local/bin`, and sets up shell completion (sourced from your `~/.bashrc`, and
`~/.zshrc` if you use zsh). If `~/.local/bin` isn't on your `PATH`, the installer
tells you the one line to add. Completion kicks in in a new shell.

> Piping a remote script into `bash` runs code you haven't read. Fine for your
> own repo; use the manual path below if you'd rather read it first.

### Manual (read it first)

```bash
git clone https://github.com/TheJinn2614/vex.git
cd vex
less vex          # read the whole thing, it's one file
./install.sh      # installs from the clone (no download)
```

---

## Usage

Run these in a normal terminal. `cd` to wherever you keep your CTF work first.

```bash
vex new blackbox 10.10.10.5   # make a room folder + set it as the current box
vex use blackbox              # switch back to an existing box later
vex ip                        # print your attack IP (tun0, else ens33, else any up)
vex iface [name]              # show interface priority, or pin one to the front
vex scan                      # run your nmap preset against the current box
vex ports                     # tidy table of open ports from the room's nmap.md
vex serve [port]              # host the current folder + print the wget line
vex payload [port] [type]     # print reverse-shell one-liners, IP/port filled
vex loot creds admin:hunter2  # file a finding under a category in loot.md
vex listen [port]             # the shell catcher + manager cockpit
vex host add box.htb          # add an /etc/hosts entry for the current box
vex done                      # finish a box: clear its /etc/hosts entries
vex doctor                    # check your box has the tools vex needs
vex status                    # one-glance summary of the current box
vex completion bash           # print a shell-completion script (bash|zsh)
```

`vex new` creates a folder **right where you are** containing `writeup.md`,
`nmap.md` and `loot.md`, and records the box as "current". Every other command
reads that, so you never retype the IP. The IP lives in a tiny `.vex` file
inside each room, so switching boxes never loses it. `vex status` sums up the
current box - target, your attack IP, open-port count, hosts entries and room
files - in one glance.

### The cockpit (`vex listen`)

`vex listen 4444` **becomes** the cockpit: that terminal is now vex and stays
busy until you quit, so run your other `vex` commands in a **separate
Terminator pane.**

- A shell connects → you're dropped straight into it, raw, like `nc`.
- Press **`Ctrl+B`** → pop out to the `vex>` prompt (your keys never leak into
  the victim shell).
- Another shell lands while you're busy → a bell, and it shows up in `list`.

At the `vex>` prompt (type the commands bare, no `vex`):

```
list              show the session table
use <sid>         attach to a shell
back              re-enter the shell you escaped from
upgrade           magic-upgrade the active shell to a full PTY
upload <l> [r]    send a local file to the active shell
download <r> [l]  pull a file off the active shell
tag <sid> <name>  name a session (e.g. tag 1 root)
info <sid>        details for one session
log [on|off]      transcript of the active session into the room folder
kill <sid|dead|all> close a session, prune dead ones, or kill every one
clear             clear the screen
quit              leave the cockpit (closes all shells)
```

The prompt is a real line editor: **Tab** completes commands, session ids and
local paths; **Up/Down** walk history; **Ctrl-A/E/U/K/W** and the arrow keys
edit the line. Shells keep landing while you type. The prompt shows the active
session (`vex(box)[2]>`), and attaching to a shell clears the screen and prints
a one-line banner so you always know where you are.

### Magic upgrade

`upgrade` turns a dumb shell into a real PTY - tab-completion, arrow keys, a
`Ctrl+C` that kills the remote command instead of your shell. It probes the
target for `python3` → `python` → `script` (and tells you which it used), sets
`TERM` and the terminal size, and re-sizes automatically if you resize the
pane. No `Ctrl+Z`/`fg` dance, because vex already holds the socket.

### File transfer

From `vex>`, `upload ./linpeas.sh /tmp` pushes a local file to the active
shell and `download /etc/passwd` pulls one back (into the room folder by
default). It base64s through the shell over the socket vex already holds, so
unlike `serve` it needs no second connection or listener - handy when the
target's outbound traffic is filtered. Slower than `serve` for big files;
needs `base64` on the target (nearly always present).

### Hosts and finishing a box

`vex host add blackbox.htb` adds the entry to `/etc/hosts` using the current
box's IP, tagged so vex can find its own lines later. `vex host rm` /
`vex host list` manage them; vex only ever touches lines it tagged, never your
hand-added ones. `vex done` wraps up a box by clearing its hosts entries - it
never deletes your notes. `vex doctor` is a read-only check that your attacker
box has the tools vex uses.

### Network interface

`vex` picks your attack IP from an ordered list of interfaces (default
`tun0, ens33`): the first one that's up wins, else it falls back to any
non-loopback interface. When several are up and you want a specific one,
`vex iface tun0` pins it to the front (saved to config); `vex iface` with no
argument shows the priority and which one's active.

### Shell completion

The installer sets this up for you, so Tab-completion of subcommands, box names
and interface names works out of the box. If you ever need to wire it up by
hand, `vex completion` prints the script:

```bash
# bash (~/.bashrc)
source <(vex completion bash)

# zsh (~/.zshrc)
source <(vex completion zsh)
```

---

## Config

One INI file at `~/.config/vex/config`, created on first run from
[`config.default`](config.default). Edit it to change the nmap preset, default
ports, the interface priority list (or set it live with `vex iface`), and to add
your own payloads - everything uses `{ip}` / `{port}` placeholders, no code
changes needed.

State (the current box) lives at `~/.local/state/vex/state`.

---

## License

MIT - see [LICENSE](LICENSE).
