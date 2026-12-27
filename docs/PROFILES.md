# Voice Profiles

Prefer `xsay "message"` for routine speech. The top-level `voice` setting in the project config overrides the macOS default. Use `xsay --list-voices` to inspect project profiles and `say -v '?'` for voices installed on this Mac.

## Built-in Profiles

| Profile | Voice | Rate (wpm) | Volume | Pitch | Flags | Use Case |
|---------|-------|-----------|--------|-------|-------|----------|
| default | macOS system voice | 180 | 1.0 | 45 | — | Everyday speech |
| aaron | Voice 1 | inherited | inherited | inherited | aaron | Optional US English |
| nora | Voice 4 | inherited | inherited | inherited | nora | Optional US English |
| evan | Evan (Enhanced) | 175 | 1.0 | 45 | evan | General use |
| nathan | Nathan (Enhanced) | 190 | 0.9 | 45 | nathan, repo | Repo context announcer |
| zoe | Zoe (Premium) | 180 | 1.0 | 45 | zoe, narrate | Narration |
| tom | Tom (Enhanced) | 185 | 1.0 | 45 | tom | Deep, calm |

## Adding Aaron and Nora to older projects

The shipped config includes both profiles. Existing configs stay unchanged after an upgrade. Check for `Voice 1` and `Voice 4` under `en_US` in `say -v '?'`. Names and availability can vary by Mac. Preview the voices before choosing one.

Add only missing sections to the project `.xsay` and optionally to `~/.config/xsay/xsay.conf` for new projects. `--update` copies from the master config and replaces matching project sections and top-level settings.

```ini
[aaron]
voice=Voice 1
flag=aaron

[nora]
voice=Voice 4
flag=nora
```

```bash
xsay aaron: "The tests passed."
xsay -v nora "The tests passed."
```

## Flags

Profiles can have comma-separated flags. Any flag resolves to its profile:

```bash
xsay narrate: "This uses the zoe profile"
xsay repo: "This uses the nathan profile"
```

## Custom Profiles

Add custom profiles to your project `.xsay` or global `~/.config/xsay/xsay.conf`:

```ini
[custom]
voice=Zoe (Premium)
rate=170
volume=1.0
pitch=50
flag=custom,myvoice
```

Then use:
```bash
xsay custom: "Hello from custom profile"
xsay myvoice: "Same profile via flag"
```

## Speed Modifiers

Append `+`, `++`, or `+++` to any profile name before the colon to boost speech rate:

```bash
xsay evan+: "a bit faster"         # +10 wpm
xsay evan++: "getting urgent"      # +20 wpm
xsay evan+++: "full speed"         # +30 wpm (max)
```

Works with any profile or flag: `zoe+:`, `narrate++:`, `tom+++:`

## Available macOS Voices

To see all voices installed on your Mac:

```bash
say -v '?'
```

Preview and download voices in **System Settings → Accessibility → Read & Speak → System voice**. See [voice research](voice-installation-research.md) for observed differences between macOS speech engines.
