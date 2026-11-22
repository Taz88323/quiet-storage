# Quiet Storage

A tiny macOS app with one switch: hide the **“Store in iCloud”** recommendation in
**System Settings → General → Storage**.

Apple doesn't provide a way to dismiss that card. If you keep your files somewhere other
than iCloud, it just sits there.

## Download

1. Download `QuietStorage-x.y.z.zip` from [Releases](../../releases/latest) and unzip it.
2. Move **Quiet Storage.app** to Applications.
3. Open it. The app isn't notarised by Apple, so macOS will block it the first time:
   - **macOS 15 and later:** open System Settings → Privacy & Security, scroll down and click
     **Open Anyway** next to “Quiet Storage”, then confirm.
   - **macOS 13–14:** right-click the app, choose **Open**, then **Open** again.

   Or from Terminal: `xattr -dr com.apple.quarantine "/Applications/Quiet Storage.app"`

Each release lists the zip's SHA-256 so you can check the download:
`shasum -a 256 QuietStorage-x.y.z.zip`

## How it works

When the Storage pane builds its recommendations, it skips the iCloud card if these
iCloud restriction keys are set in the `com.apple.icloud.managed` preferences domain:

| Key | Effect |
| --- | --- |
| `DisableDesktopAndDocumentsSetting` | removes the “Desktop & Documents” version of the card |
| `DisablePhotosiCloudSetting` | removes the “files, photos and messages” version that replaces it |

The switch sets both keys at user level, the same as running:

```sh
defaults write com.apple.icloud.managed DisableDesktopAndDocumentsSetting -bool true
defaults write com.apple.icloud.managed DisablePhotosiCloudSetting -bool true
```

It then quits System Settings and the storage helper processes so the pane rebuilds,
and reopens Storage if it was open. Turning the switch off deletes both keys.

You don't need the app at all. The two commands above do the same thing, and
`defaults delete com.apple.icloud.managed` undoes it.

### Side effects

These are real iCloud restrictions, so while they're set:

- the **Desktop & Documents Folders** switch in iCloud Drive settings is greyed out
- the **iCloud Photos** switch is greyed out

Don't turn this on if you use either of those. Nothing else in iCloud is affected, and turning
it off restores both switches.

If a configuration profile (MDM) already manages these keys, the app shows that and leaves
them alone.

## Compatibility

Tested on macOS 26.2 (Apple Silicon). It should run on macOS 13 or later on Apple Silicon and
Intel, but the Storage pane's behaviour may differ on older versions. This relies on
undocumented behaviour, so a future macOS update could bring the card back.

## Build from source

Needs the Xcode Command Line Tools (`xcode-select --install`).

```sh
scripts/build-app.sh 1.0.0   # → dist/Quiet Storage.app and dist/QuietStorage-1.0.0.zip
```

## Licence

MIT
