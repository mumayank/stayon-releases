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

The script runs the house copy lint, the private-data scan and the audit at the 1,100,000 byte budget. The audit renders four viewports in light and dark, runs axe, and checks overflow, alt text, placeholders, links, page weight and cache busting. Reports stay local.

## Captures

`tools/shots.json` is the capture manifest. `tools/assets.json` is the fit plan. `captures/` and `reports/` are local only and gitignored. The WebP files under `assets/img/` are the committed result: real app captures, real notification shade and Quick Settings crops, and three real tile renders at 30 seconds, 1 hour and 24 hours.

The WOFF2 files are subsetted to the glyphs this page uses. The hand note face is subsetted to the two note strings. If the copy changes, regenerate the subset from the original font or replace the file.

## Deploy

GitHub Pages serves the repository root from `main`. Pages stays off until the 1.2.0 release exists and the update proof passes, so the install link never points at a missing release.

The repository holds site files only. It must never contain source, a keystore, credentials, a mapping file, an APK or an AAB.
