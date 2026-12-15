# SnowGlobeScreensaver

![](docs/res/snowfalling.gif)

Snow Falling screensaver for macOS.

The Xcode project lives in `SnowGlobe/SnowGlobe.xcodeproj` and contains two targets:

| Target | Product | Description |
| --- | --- | --- |
| `SnowGlobe` | `SnowGlobe.app` | Companion app for previewing the snow effect |
| `SnowScreenSaver` | `SnowScreenSaver.saver` | The macOS screensaver bundle |

## Requirements

- A Mac running **macOS 26.6 or later** (the `SnowScreenSaver` deployment target)
- **Xcode 26** or later

## 1. Build the `SnowScreenSaver` target

### Option A – In Xcode

1. Open `SnowGlobe/SnowGlobe.xcodeproj` in Xcode.
2. In the scheme picker in the toolbar, choose the **SnowScreenSaver** scheme and set the destination to **My Mac**.
3. Choose **Product ▸ Build** (⌘B).

> A screensaver is a plug-in, not an app, so **Run** (⌘R) has nothing to launch. Use **Build**.

For a release build, choose **Product ▸ Scheme ▸ Edit Scheme…**, select **Run**, set **Build Configuration** to **Release**, then build again.

### Option B – From Terminal

From the repository root:

```bash
xcodebuild \
  -project SnowGlobe/SnowGlobe.xcodeproj \
  -scheme SnowScreenSaver \
  -configuration Release \
  -derivedDataPath build \
  build
```

Using `-derivedDataPath build` keeps the build output inside the repo so it is easy to find.

## 2. Locate the built `SnowScreenSaver.saver`

### If you built in Xcode

- Choose **Product ▸ Show Build Folder in Finder**, then open `Products/Debug/` (or `Products/Release/`). `SnowScreenSaver.saver` is in there.
- Alternatively, open the **Report navigator** (⌘9), select the latest build, and look for the product path in the log.

By default Xcode places it under DerivedData:

```
~/Library/Developer/Xcode/DerivedData/SnowGlobe-<random-id>/Build/Products/Debug/SnowScreenSaver.saver
```

You can find it from Terminal with:

```bash
find ~/Library/Developer/Xcode/DerivedData -name "SnowScreenSaver.saver" -type d -path "*/Build/Products/*"
```

### If you built from Terminal (Option B)

```
build/Build/Products/Release/SnowScreenSaver.saver
```

Reveal it in Finder with:

```bash
open -R build/Build/Products/Release/SnowScreenSaver.saver
```

## 3. Install the screensaver on macOS

### Option A – Double-click

1. Double-click `SnowScreenSaver.saver` in Finder.
2. When macOS asks, choose **Install for this user only** (or for all users, which needs an admin password).
3. **System Settings ▸ Screen Saver** opens. Select **SnowScreenSaver** from the list.

### Option B – Copy manually

Copy the bundle into your user's Screen Savers folder:

```bash
mkdir -p ~/Library/Screen\ Savers
cp -R build/Build/Products/Release/SnowScreenSaver.saver ~/Library/Screen\ Savers/
```

(Use `/Library/Screen Savers/` with `sudo` to install for all users.)

Then open **System Settings ▸ Screen Saver** and select **SnowScreenSaver**.

### Preview it

- Use the preview in **System Settings ▸ Screen Saver**, or
- Set a **Hot Corner** (System Settings ▸ Desktop & Dock ▸ Hot Corners… ▸ *Start Screen Saver*) and move the pointer into that corner.

## Updating to a new build

macOS caches loaded screensavers, so after rebuilding:

1. Replace the old bundle in `~/Library/Screen Savers/` with the new `SnowScreenSaver.saver`.
2. Quit the cached screensaver host:
   ```bash
   killall legacyScreenSaver 2>/dev/null; killall "System Settings" 2>/dev/null
   ```
3. Reopen **System Settings ▸ Screen Saver** and select **SnowScreenSaver** again.

If the old version still appears, log out and back in.

## Uninstalling

- In **System Settings ▸ Screen Saver**, Control-click **SnowScreenSaver** and choose **Delete "SnowScreenSaver"**, or
- Delete the bundle directly:
  ```bash
  rm -rf ~/Library/Screen\ Savers/SnowScreenSaver.saver
  ```

## Troubleshooting

- **"SnowScreenSaver.saver can't be opened because Apple cannot check it for malicious software"** – this happens when a build that isn't notarised is copied from another Mac. Control-click the file and choose **Open**, or remove the quarantine flag:
  ```bash
  xattr -dr com.apple.quarantine SnowScreenSaver.saver
  ```
- **"You cannot use the SnowScreenSaver screen saver with this version of macOS"** – the Mac is older than the deployment target (macOS 26.6). Update macOS, or lower `MACOSX_DEPLOYMENT_TARGET` for the `SnowScreenSaver` target and rebuild.
- **Black screen or no snow** – make sure you installed the latest build and followed *Updating to a new build* above.
