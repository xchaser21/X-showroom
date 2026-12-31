# X showroom

**BY Xchaser**

A Flutter car showroom app for Algeria featuring real car prices (**DA** and **centimes**), real photos from Wikimedia Commons, an interactive 3D perspective viewer, and **Free**, **Premium**, and **Showroom** account passes.

## Supported Platforms
- Android (`.apk`)
- Linux (`x64`)
- Windows (`x64`)
- macOS (unsigned `.app`)
- iOS (unsigned `.ipa` — requires signing/TestFlight to install on device)

## Releases
Automated multi-platform builds run via GitHub Actions ([release.yml](.github/workflows/release.yml)) when pushing a version tag (`v*`):

```bash
git tag v1.0.0
git push origin v1.0.0
```

You can also trigger builds manually from the **Actions** tab → **Release All Platforms** → **Run workflow**.

## Demo Accounts (Local)
Password for all demo accounts: `password123`
- **Free Pass**: `free@xshowroom.dz` (browse all cars, up to 5 favorites)
- **Premium Pass**: `premium@xshowroom.dz` (interactive 3D viewer, unlimited favorites)
- **Showroom Pass**: `showroom@xshowroom.dz` (dealer badge + publish new car listings)

## Run Locally
```bash
flutter pub get
flutter run
```
