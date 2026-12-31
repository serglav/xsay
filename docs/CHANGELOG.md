# xsay Changelog

## v3.6.1 — 2026-12-30

- Start the speech worker in a separate session so short-lived shells can exit without cutting off playback. The launcher uses the system Perl interpreter.
- Wait for the queue reader to be ready and share a single worker across simultaneous starts. Preserve ordered playback and the 30-second idle timeout.

## v3.6.0 — 2026-12-27

- Speech requests are quiet on success. `--verbose` reports the requested profile and message on stderr after a queue write.
- Fixed unwanted emphasis pauses around numeric and sound tokens on Bash 3.2.
- Simplified help and agent instructions around plain speech and natural punctuation.
- Added optional Aaron and Nora profiles to the shipped configuration. Existing configs are preserved. See [profile setup](PROFILES.md).
- New repository announcements rely on punctuation and the existing end-of-message buffer.

## v3.5.1 — 2026-03-17

### Changed
- **Default voice → system voice**: removed hardcoded `Evan (Enhanced)` as default. When no profile is specified, xsay now uses whatever voice is set in macOS System Settings > Accessibility > Spoken Content. Profiles (`evan:`, `zoe:`, etc.) still override with their specific voice.
- **Consumer**: conditionally omits `-v` flag when voice is empty, allowing `say` to use system default
- **Config**: top-level `voice=` removed from shipped config and seed generators. Commented placeholder shows how to override.

### Archived
- `~/bin/csay` → `_archive/cleanup_mar17_2026/` (replaced by xsay)
- `~/bin/ssay` → `_archive/cleanup_mar17_2026/` (dead symlink)
- `_xsay_local/` → `_archive/cleanup_mar17_2026/` (research docs promoted to `_xsay/docs/`)

## v3.5 — 2026-03-17

### Added
- **`--afk` flag**: self-contained autonomous session protocol for AI agents — includes syntax cheat sheet, voice rules, update tiers (heartbeat/phase gate/inflection), session boundary handling. No need to also run `--context`; `--afk` is fully self-contained
- **`-k` / `--kill` flag**: instantly kills xsay consumer + child processes (`say`/`afplay`), cleans up FIFO. Targeted kill via PID file — no broad `pkill` patterns
- **AFK session protocol**: voice rules (default/narrate:/announce:), three update tiers (heartbeat → phase gate → inflection), session boundary handling, on-completion TLDR narration

### Changed
- **`--context` redesigned for AI agents**: stripped from ~90 lines to ~40. Removed: markdown tables, architecture section, paths, config format, verbose flags list. Now focused on one call pattern, pause rule, sound semantics
- **Dynamic voice listing**: `--context` parses project `.xsay` config and emits tabular format (voice/rate/vol/pitch/flags) instead of hardcoded table
- **Dynamic sound listing**: `--context` scans `soundfx/` directory for count and names instead of hardcoded list
- **Pause tokens**: `{2}` (200ms) is now the hard max — `{3}`/`{5}`/`{10}` removed from recommendations entirely. GOOD/BAD examples reinforce the punctuation rule
- **Output style (`claude-output-style.md`)**: removed all 8 `{5}` pauses from xsay templates — every one was after punctuation, violating its own RULE

### Removed
- Architecture section from `--context` (moved to `--config`)
- Paths section from `--context` (available via `--config`)
- Config format section from `--context` (available via `--help`)
- Static built-in profiles table from `--context` (replaced by dynamic emission)
- Markdown tables from `--context` (replaced by indented plain lists)

### Docs
- **Meta-project CLAUDE.md**: added "Three Repos" section explaining each location's role, expanded version alignment checklist from 4 → 11 touch points
- **Project CLAUDE.md**: version refs updated to v3.5

## v3.2.2 — 2026-03-04

### Added
- **Speed modifiers**: `evan+:` (+10 wpm), `evan++:` (+20), `evan+++:` (+30 max) — shell-safe `+` syntax
- **`--version` flag**: prints `xsay 3.2.2`
- **Monorepo layout**: dev workspace (`_xsay_local/`), homebrew tap (`_xsay_homebrew/`), archive (`_archive/`)

### Changed
- **Pause examples**: primary examples now use `{1}`-`{3}` (shorter pauses), `{5}`/`{10}` demoted to "sparingly"/"rare"
- **Punctuation warning**: context docs note that `.` `,` `!` `?` add natural pauses — don't stack with `{N}`
- **Fixed default voice text**: help/context said "Zoe" but default is Evan (Enhanced)
- **Removed dead `xsay_SPEC.yaml` reference** from `--config` output
- **Updated output style version** from v3.1 to v3.2

## v3.2 — 2026-03-03

### Changed
- **Trimmed to 4 voices**: Evan (Enhanced), Nathan (Enhanced), Zoe (Premium), Tom (Enhanced)
- **Removed profiles**: ava, lee, allison, nicky, samantha — config bloat without quality justification
- **Added [zoe] profile**: Zoe (Premium) at 180 wpm with `narrate` flag
- **Undid evan↔nathan voice swap**: Each profile now uses its own voice
- **Minimal flags**: Removed legacy aliases (narrate→ava, announce→lee, instructor→evan, student→ava)
- **New flag mapping**: narrate→zoe, repo→nathan

## v3.1 — 2026-03-02

### Added
- **Inline sound effects**: `{name}` tokens in messages play `.aiff` files from `soundfx/` directory
- **Sound effects library**: 14 macOS system sounds copied to `_xsay/soundfx/` (basso, blow, bottle, frog, funk, glass, hero, morse, ping, pop, purr, sosumi, submarine, tink)
- **`expand_soundfx()` function**: Producer-side expansion converting `{name}` → `[[sfx:name]]` markers, gated by file existence
- **Consumer interleave engine**: Splits messages at `[[sfx:*]]` boundaries, alternates `say`/`afplay` calls sequentially
- **`--sounds [name]` flag**: List all available sound effects or preview one by name
- **`list_sounds()` function**: Discovery and preview CLI for sound effects

### Changed
- `show_help()` updated with SOUND EFFECTS section and `--sounds` flag
- `show_context()` updated with Sound Effects section, `--sounds` flag, architecture note
- `show_config_info()` updated with soundfx dir path and count
- `write_to_fifo()` now chains `expand_soundfx()` after `expand_pauses()`
- Version bumped to v3.1 in header, help, and context outputs

### Technical Notes
- `{name}` regex (`[a-z_]+`) is disjoint from `{N}` regex (`[0-9]+`) — zero collision risk
- Non-matching `{name}` tokens pass through as literal text (file-existence gated)
- `afplay -v` volume matches profile's `volume=` setting
- FIFO protocol unchanged — `[[sfx:name]]` markers embedded in message field like `[[slnc]]`
- Consumer non-sfx path unchanged (single string check gates interleave)

## v3.0 — 2026-03-02

### Breaking Changes
- Master config moved from `~/.config/xsay/xsay.conf` to `_xsay/xsay.conf`
- FIFO protocol extended from 3-field to 5-field (backward compatible)
- Profile sections renamed: `[narrator]`->`[ava]`, `[announcer]`->`[lee]`, `[instructor]`->`[evan]`, `[student]` merged into `[ava]`, `[repo]`->`[nathan]`

### Added
- **Voice-name profiles**: section names match voices (`[ava]`, `[lee]`, `[evan]`, `[nathan]`)
- **4 new profiles**: `[allison]`, `[nicky]`, `[samantha]`, `[tom]`
- **Volume control**: `volume=0.0-1.0` config key, applied via `[[volm V]]`
- **Pitch control**: `pitch=0-127` config key, applied via `[[pbas P]]`
- **Comma-separated flags**: `flag=ava,narrate,student` — all resolve to same profile
- **5-field FIFO protocol**: `voice|rate|volume|pitch|message [[slnc 500]]`
- **Backward-compat consumer**: auto-detects 3-field (v2) vs 5-field (v3) lines
- **Vertical slice**: all source files consolidated in `_xsay/`

### Changed
- Pause token docs updated: `{N}` = tenths of a second (code was already correct)
- `--config` spec path now points to `_xsay/xsay_SPEC.yaml`
- `list_profiles` output includes Vol/Pitch columns
- Built-in profile count: 5 -> 8 (+ default)

### Removed
- `tone=` config key (was dead code — parsed but never affected output)
- `~/.config/xsay/` directory (archived to `_xsay/_archive/old_xsay/`)
- `_x00-extensions/x01-xsay/` directory (archived)
- `_k00_kanban/k09_xsay_v2_deploy/` directory (archived)
- Dead blueprint path in `show_config_info()`

## v2.0 — 2026-02-28

- Async FIFO consumer with double-fork spawn
- INI-style config with [section] profiles and flag= shortcuts
- Git repo context announcements with staleness detection
- YAML logging with per-day rotation
- Master config at `~/.config/xsay/xsay.conf`
- 5 built-in profiles: narrator, announcer, instructor, student, repo

## v1.0 — 2026-02-13

- Initial xsay CLI with basic TTS via macOS `say`
- Single voice, no profiles
