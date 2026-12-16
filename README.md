# Scarlet Raven

A raven banks through battlefield smoke and emerges as a brushstroke on paper. Three standards on the ridge can catch the wind as your agents work.

![Scarlet Raven with a parchment-bordered terminal showing the palette](preview.png)

**[Download Scarlet Raven with Flight and the agent banners](https://github.com/nismerf/omarchy-scarlet-raven-theme/releases/latest/download/scarlet-raven-complete.tar.gz)**

The [nine-second opening](backgrounds/intros/1-scarlet-raven.mp4) lands on a 2880 × 1920 painting. The [32-second Flight screensaver](screensaver/raven.mp4) follows the raven over the valley in a continuous loop. Both films are silent at 48 fps. The focused window has a parchment border. Inactive windows are charcoal.

## Get the complete theme

Extract the complete archive above or choose **Code → Download ZIP** on GitHub. Open a terminal in the extracted folder. If you installed Scarlet Raven through the [Omarchy registry](https://github.com/omacom/omarchy-theme-registry), you already have the colours, wallpaper and opening. Skip the base install and use the extracted folder for [Flight](#flight-screensaver) and [agent activity](#make-the-banners-respond-to-your-agents). The registry leaves out these helpers.

## Install

For the base theme alone, back up any existing Scarlet Raven theme before using the Omarchy installer.

```bash
omarchy theme install https://github.com/nismerf/omarchy-scarlet-raven-theme
```

### Manual install from the full download

Designed for Omarchy 4.5. Start with a fresh folder. Keep a backup if you already have a theme called `scarlet-raven`. From the extracted package directory, run the following in Bash.

```bash
(
  set -eu
  dest="$HOME/.config/omarchy/themes/scarlet-raven"
  mkdir -p "$(dirname "$dest")"
  mkdir "$dest"
  cp -R colors.toml backgrounds preview.png "$dest/"
  omarchy theme set scarlet-raven
)
```

Enable background intros in Omarchy to see the opening. The desktop also works as a still. The two features below run local code. Review the files first and opt into either or both from the extracted package directory. No Blender, agent subscription or model is required.

## Flight screensaver

With Scarlet Raven active, preview the loop using `mpv --fs --loop-file screensaver/raven.mp4`. Press Q to close it. For automatic idle playback you need Quickshell, Qt Multimedia with H.264 support and the Omarchy shell.

```bash
bash enable-flight.sh
command -v omarchy-launch-screensaver
omarchy-launch-screensaver force
```

Look for the launcher under `~/.local/bin`. That directory must precede the system launcher in the desktop session's PATH. Move the pointer or press a key to leave. The helper follows the existing idle settings, hands other themes to the stock launcher and leaves the lock timer alone. A screensaver does not lock your computer.

The installer refuses to replace existing launchers. If you already use a custom launcher, keep it and use manual playback or integrate the Scarlet Raven branch from [the launcher](screensaver/omarchy-launch-screensaver) yourself. To undo the idle integration, unlink only the link created by this package.

```bash
link="$HOME/.local/bin/omarchy-launch-screensaver"
if [ "$(readlink "$link")" = "$HOME/.local/share/nismerf-scarlet-raven/launcher" ]; then
  unlink "$link"
fi
```

The inert copy in `~/.local/share/nismerf-scarlet-raven` can be archived separately.

## Make the banners respond to your agents

The optional Quickshell service overlays the painted flags while this wallpaper is visible. It waits for the intro to finish. It uses local file locks in the desktop session and needs `flock` from util-linux, `jq`, Omarchy's plugin commands and OWE. It reads no chats or agent output and sends no network requests.

```bash
chmod +x ./raven-run
bash enable-banners.sh
./raven-run imp sleep 8
```

Watch the left flag during the eight-second test. With reduced motion, watch for a crest highlight. The first test can take a few seconds while the desktop settles.

| Slot | Flag | Example assignment |
|---|---|---|
| `imp` | Left, violet horns | Planner |
| `anvil` | Centre, amber hammer | Builder |
| `veritas` | Right, teal eye | Reviewer |

Put `./raven-run SLOT` before a foreground command. Replace `sleep 8` with your agent CLI and its arguments. For an agent with task hooks, wrap the command that runs one task. Wrapping an interactive agent session keeps the flag up for the whole session, even while waiting for input.

```bash
./raven-run anvil cargo build
./raven-run veritas cargo test
```

The wrapper passes through the command's exit status. Jobs can share a flag until the last job exits. The service checks every 1.2 seconds, so short jobs can pass unseen. A raised flag means a command is running. It makes no claim about success. The small lock files may stay behind after a job finishes. Their existence alone does not light a flag.

For an agent on another machine, wrap the local command that waits for that remote job. Set the slot on the desktop where the flags are visible. Avoid passing credentials in command arguments.

Disable the overlay with `omarchy-plugin-disable nismerf.scarlet-raven`. To remove it, use `omarchy-plugin-remove nismerf.scarlet-raven`. The painting, opening and screensaver work independently. If you already have a Scarlet Raven overlay, keep only one enabled.


## License

Scarlet Raven by nismerf. The code, palette and documentation use the [MIT License](LICENSE). The wallpaper, preview, banner artwork and films use [CC BY 4.0](LICENSE-ART.md).
