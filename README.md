# xsay

**xsay v3.6.1** reads text aloud on macOS. See [release notes](docs/CHANGELOG.md) for changes and upgrade guidance.

```bash
xsay "Hello world"
xsay "Tests passed. The build is ready."
xsay -k                               # kill all speech instantly
```

---

## Install

### Homebrew (recommended)

```bash
brew install serglav/xsay/xsay
```

### Git clone

```bash
git clone https://github.com/serglav/xsay.git
cd xsay
make install
```

### curl one-liner

```bash
curl -fsSL https://raw.githubusercontent.com/serglav/xsay/main/install.sh | bash
```

Installs to `~/.local/bin` by default. Set `PREFIX` to change:

```bash
PREFIX=/usr/local make install
```

### Default Voice

Use `xsay "message"` for normal speech. Without a profile or a project voice override, xsay leaves voice selection to macOS. Preview or download voices in **System Settings → Accessibility → Read & Speak → System voice**. See [Apple’s voice settings](https://support.apple.com/guide/mac-help/mchlp2290/mac) and [voice research](docs/voice-installation-research.md).

---

## Quick Start

```bash
xsay "I found the cause. I’m checking the fix."
xsay --verbose "The checks passed."   # queue confirmation on stderr
xsay --sounds                         # list available sound effects
xsay -l                               # list voice profiles
xsay -k                               # kill speech immediately
```

---

## AI Agent Integration

Use plain sentences for progress, blockers and summaries. Switch voices only on request. Successful speech requests produce no terminal output. `--verbose` reports a successful queue write. Playback happens later.

| Command | Purpose |
|---------|---------|
| `xsay --context` | Quick reference for natural speech and optional sounds |
| `xsay --afk` | Self-contained autonomous session protocol — voice rules, update tiers, session boundaries |
| `xsay -k` | Kill switch — instantly stops all speech |

### `--context` — AI Quick Reference

Lists the preferred command and pacing guidance. Use `--list-voices` and `--sounds` for the full inventories.

```bash
xsay --context    # paste into AI context or load via tool
```

### `--afk` — Autonomous Session Protocol

Covers brief spoken updates, milestones, blockers, test results and handoffs when a session ends early.

```bash
xsay --afk       # agent reads this once, knows how to keep you posted
```

### `-k` / `--kill` — Kill Switch

Instantly kills the xsay consumer process and all child `say`/`afplay` processes. Cleans up the FIFO.

```bash
xsay -k           # silence everything immediately
xsay --kill       # same thing, long form
```

### Claude Code Output Style

```bash
mkdir -p ~/.claude/output-styles
cp docs/claude-output-style.md ~/.claude/output-styles/xsay-tts.md
```

Then activate in Claude Code:
```
/output-style xsay-tts
```

Claude can give short spoken updates at milestones. Sounds are optional.

---

## Flags

| Flag | Action |
|------|--------|
| `--verbose` | Report the queued message and profile on stderr |
| `-v NAME`, `--voice NAME` | Select voice profile by section name |
| `-l`, `--list-voices` | List all profiles with voice/rate/vol/pitch/flags |
| `--sounds [name]` | List sound effects or preview one by name |
| `--update` | Sync built-in profiles from master config, preserve custom |
| `--config` | Show paths, architecture, config status |
| `--context` | Agent speech and pacing guide |
| `--afk` | Autonomous session protocol for AI agents (self-contained) |
| `-k`, `--kill` | Kill consumer + child processes (`say`/`afplay`), clean up FIFO |
| `--version` | Print version |
| `-h`, `--help` | Human-readable help |
| `flag:` | Shorthand — matches `flag=` key in profiles (e.g., `narrate:` resolves to zoe) |
| `name+:` | Speed modifier — +10 wpm per `+` (max `+++`, e.g., `evan++:`) |

---

## Sound Effects

Inline sound effects via `{name}` tokens. Plays `.aiff` files between speech segments.

| Token | Sound | Semantic Use |
|-------|-------|-------------|
| `{ping}` | Ping | Attention, turn start, new phase |
| `{tink}` | Tink | Light transition, acknowledgment |
| `{hero}` | Hero | Completion, success, milestone |
| `{glass}` | Glass | Error detected, issue found |
| `{funk}` | Funk | Blocked, warning, needs attention |
| `{pop}` | Pop | Quick ack, minor transition |
| `{basso}` | Basso | Low alert, serious warning |
| `{blow}` | Blow | Gentle notification |
| `{bottle}` | Bottle | Casual alert |
| `{frog}` | Frog | Playful notification |
| `{morse}` | Morse | Data, communication |
| `{purr}` | Purr | Soft confirmation |
| `{sosumi}` | Sosumi | Classic Mac alert |
| `{submarine}` | Submarine | Deep notification |

### Pauses

Let punctuation handle pacing. Most messages need no explicit pauses. Use `{1}` sparingly between phrases where you want a brief extra break. Avoid pause tokens after punctuation or at the end of a message.

`{N}` requests N tenths of a second. The actual timing depends on the voice. Some voices ignore embedded pauses.

### Emphasis

Literal double quotes inside a message request 200 ms of silence each. Shell quoting around the whole argument has no speech effect.

```bash
xsay 'This is "really" important'
```

---

## Voice Profiles

The shipped config has six optional profiles. See [Voice Profiles](docs/PROFILES.md) for existing projects and local voice availability.

| Profile | Voice | Rate | Flags |
|---------|-------|------|-------|
| default | (system voice) | 180 | — |
| aaron | Voice 1 (US English) | inherited | aaron |
| nora | Voice 4 (US English) | inherited | nora |
| evan | Evan (Enhanced) | 175 | evan |
| nathan | Nathan (Enhanced) | 190 | nathan, repo |
| zoe | Zoe (Premium) | 180 | zoe, narrate |
| tom | Tom (Enhanced) | 185 | tom |

```bash
xsay zoe: "Hello from Zoe"            # flag shorthand
xsay -v nathan "Clear and crisp"      # explicit profile
xsay narrate: "Uses Zoe"              # flag resolves to profile
```

Custom profiles can be added to your project `.xsay` config file.

### Speed Modifiers

Append `+` to any profile name to boost speech rate (+10 wpm per `+`, max `+++`):

```bash
xsay evan+: "a bit faster"           # +10 wpm
xsay evan++: "getting urgent"        # +20 wpm
xsay evan+++: "full speed"           # +30 wpm
```

---

## Configuration

### User config (global defaults)

```
~/.config/xsay/xsay.conf
```

Created automatically on first run. Edit to change default voice, rate, volume, pitch, and profiles.

### Project config (per-project overrides)

```
<project-root>/.xsay
```

Copied automatically from the master config on first use. Existing projects keep their settings. `--update` replaces top-level settings and matching sections from the master, retaining project-only sections.

### Repo context announcements

When you switch git repos, xsay announces the new repository using the `[nathan]` profile. Configure in `.xsay`:

```ini
[nathan]
voice=Nathan (Enhanced)
rate=190
stale_minutes=5
enabled=true
template=REPO {repo}.
# Placeholders: {repo}, {branch}, {commit}, {time}
```

### Environment variables

| Variable | Purpose |
|----------|---------|
| `XSAY_PREFIX` | Override install prefix for path resolution |
| `XDG_CONFIG_HOME` | Override config directory (default: `~/.config`) |

---

## How It Works

xsay uses an async FIFO queue architecture:

1. `xsay "message"` writes to a named pipe (`/tmp/xsay-$USER.fifo`)
2. A background worker in a separate session reads the pipe and calls macOS `say`
3. Speech plays in order after queueing
4. The consumer self-terminates after 30 seconds of silence

On first use, xsay waits for the worker to open the queue. The calling shell can then exit while playback continues. Use `xsay -k` to stop playback and clear the queue.

---

## Requirements

- macOS 12+ (uses the built-in `say` command)
- bash 3.2+ (ships with macOS)
- macOS `/usr/bin/perl` with POSIX and Fcntl for starting the worker
- Additional voices are optional

---

## License

MIT - see [LICENSE](LICENSE)
