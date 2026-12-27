# Working on xsay

xsay is a macOS command-line tool written for Bash 3.2 and later. The checkout can contain unreleased changes. Use [the changelog](docs/CHANGELOG.md) to distinguish them from the installed version.

## Source of truth

- `bin/xsay` owns argument handling, speech markup, the queue and all three help screens.
- `share/xsay/xsay.conf` seeds new installations. The master config seeds new projects. Existing files keep their values. Check [profile setup](docs/PROFILES.md) before changing defaults.
- `share/xsay/soundfx/` supplies the bundled sound files.
- `README.md` covers usage. [Agent guidance](docs/claude-output-style.md) covers spoken updates. Keep voice-specific findings and their tested OS versions in [voice research](docs/voice-installation-research.md).

## Speech behavior

Use `xsay "message"` for all routine updates. Respect project overrides. Keep voice switches optional and use punctuation for pacing. Never stack pause tokens after punctuation or at the end. A successful queue write is quiet. `--verbose` reports queueing on stderr. It cannot confirm playback.

## Change and verify

1. Trace a failure to its owner. Add a check for the failing case in `tests/cli.sh`. Preserve existing profile flags, explicit choices and user settings.
2. Run `/bin/bash tests/cli.sh` and repeat with a modern Bash. The suite uses a private queue and requires `trash` for cleanup. Run `shellcheck -x -S warning bin/xsay tests/cli.sh` and `git diff --check`.
3. Test installation with a temporary prefix and isolated `XDG_CONFIG_HOME`. Check `--help`, `--context`, `--afk` and `--list-voices` on that copy. Verify audio separately when making claims about what people hear.
4. Keep local settings and logs out of commits. Record pending behavior under Unreleased. Keep installation, publication and local commits separate.
