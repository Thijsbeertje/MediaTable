# No Weather

A standalone, native KDE Plasma 6 weather Plasmoid (version 0.1.2).

## One-command install

Open Konsole and paste:

```bash
curl -fsSL https://raw.githubusercontent.com/Thijsbeertje/MediaTable/f8853a232623bcdc99fe32cab9838a5631bd1e16/install-online.sh | bash
```

The installer downloads the packaged widget, installs or upgrades it with `kpackagetool6`, and refreshes the Plasma service cache.

Then open **Desktop Edit Mode → Add Widgets**, search for **No Weather**, and add it to your desktop or panel.

## Uninstall

Download the source tarball from this branch, extract it, and run:

```bash
bash NoWeather/uninstall.sh
```

## Project

- Widget ID: `com.noweather.plasmoid`
- Target: KDE Plasma 6
- Weather data: Open-Meteo
- Licence: MIT

This branch is a standalone distribution snapshot for No Weather. It does not modify the MediaTable `main` branch.
