# Scarlet Raven

A raven banks through battlefield smoke and emerges as a brushstroke on paper. Three standards on the ridge can catch the wind as your agents work.

![Scarlet Raven on Omarchy with an ink raven carrying a sword beneath a red sun, theme notes in Omawrite, source in Neovim and a frame from the intro in mpv](preview.png)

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

The violet horns are on the left, the amber hammer in the centre and the teal eye on the right. With reduced motion, look for a highlight on the crest.

**Upgrading from 1.0** — Switch the old slot arguments to `violet`, `amber` and `teal` in left-to-right order. Disable and remove the old plugin with `omarchy-plugin-disable nismerf.scarlet-raven` and `omarchy-plugin-remove nismerf.scarlet-raven` before enabling this version. Keep your earlier archive for rollback.

Download and unpack the [complete edition](https://github.com/nismerf/omarchy-scarlet-raven-theme/releases/latest/download/scarlet-raven-complete.tar.gz) for the optional hooks. The registry installs the palette, wallpaper and intro separately. Use Omarchy Shell with OWE, Quickshell, jq and util-linux. Review the scripts first. From the folder containing `raven-run`, enable the plugin once and try three overlapping jobs.

```bash
bash enable-banners.sh
bash raven-run violet sleep 24 &
bash raven-run amber sleep 16 &
bash raven-run teal sleep 8 &
wait
```

Uncover the desktop after the opening finishes. The lights or flags should drop out one by one. [Connect an agent or build command](HOOKS.md) to keep the same colours across all three themes.

### Wallpaper and opening

Use `backgrounds/1-scarlet-raven.png` with `backgrounds/intros/1-scarlet-raven.mp4`. Switch from another theme with background intros enabled. The plugin waits for that exact still. If the indicators stay dark, check the selected image and movie.

```bash
omarchy-shell shell selectedBackground
omarchy-theme-bg-boot-intro --resolve-only
```

Disable activity with `omarchy-plugin-disable nismerf.scarlet-raven`. The wallpaper and intro work independently.

## License

Scarlet Raven by nismerf. The code, palette and documentation use the [MIT License](LICENSE). The wallpaper, preview, banner artwork and films use [CC BY 4.0](LICENSE-ART.md).
