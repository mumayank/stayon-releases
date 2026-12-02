# StayOn

The public site and release assets for StayOn, a small Android utility with one job: keep the screen on when you need it, then let it go.

- Site: https://mumayank.github.io/stayon-releases/
- Releases: https://github.com/mumayank/stayon-releases/releases
- Privacy note: https://mumayank.github.io/stayon-releases/privacy/
- Android 9 (API 28) and later.

The site is one page plus a privacy route. It is plain HTML, CSS and vanilla JavaScript. No build step, no framework, no CDN, no analytics, no cookies, no forms, no third-party scripts.

## Release assets

The signed APK and its checksum are GitHub release assets, never files in this repository.

- `StayOn-1.2.0-9.apk`
- `StayOn-1.2.0-9.apk.sha256`

The release body starts with the version code, version name and SHA-256. The app reads those lines, downloads the APK, verifies the checksum and hands it to the Android installer.

## Install truth

- Download the signed APK from the release page.
- Android asks to allow installs from this source once.
- Play Protect may warn because this is a direct APK. Install anyway only if the download came from this page.
- A device on 1.1.6 has no updater, so 1.2.0 is a one-time manual install. Updates are automatic after that.

## Preview

```bash
python3 -m http.server 4173
```

Open `http://localhost:4173`.

## Verify

```bash
./scripts/verify.sh
```

The script runs the house copy lint, the private-data scan and the audit at the 1,100,000 byte budget. The audit renders four viewports in light and dark, runs axe, and checks overflow, alt text, placeholders, links, page weight, cache busting and the intrinsic resolution of every image against its rendered width. Reports stay local.

## Captures

`tools/shots.json` is the capture manifest. `tools/assets.json` is the fit plan for real captures. `captures/` and `reports/` are local only and gitignored. The WebP files under `assets/img/` are the committed result: real app captures and real notification shade and Quick Settings crops.

## Tile specimens

The three tile images in the range strip are drawn, not captured. The real system surface is too small to upscale, so `tools/hq-tiles/render.mjs` renders the Android Quick Settings pill at 1440x720 from `tools/hq-tiles/specimen.html`, with the local Roboto family, and encodes it with `cwebp`. The square bento tile is rendered at 960x960. The images are 3x or more of their largest rendered width. The house floor is 2x for UI chrome, text and drawn art, and 1.5x for a real capture marked `data-quality="photo"`; no image is upscaled. Run:

```bash
node tools/hq-tiles/render.mjs
```

The font files are Apache-2.0 licensed; see `tools/hq-tiles/FONT-NOTICE.txt`.

The WOFF2 files are subsetted to the glyphs this page uses. The hand note face is subsetted to the two note strings. If the copy changes, regenerate the subset from the original font or replace the file.

## Deploy

GitHub Pages serves the repository root from `main`. The site and the release page are live; the install link always points at the latest published release.

The repository holds site files only. It must never contain source, a keystore, credentials, a mapping file, an APK or an AAB.
