# No Weather

A standalone, native KDE Plasma 6 weather Plasmoid.

## One-command install / update

Open Konsole and paste:

```bash
curl -fsSL https://raw.githubusercontent.com/Thijsbeertje/MediaTable/b3673241cb68133e308c170f611065f97b4cd21a/install-online.sh | bash
```

The installer installs the base widget if needed, then downloads and applies the pinned updated QML layout with the vertical seven-day forecast and expanded weather data. Existing installations are updated in place.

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
