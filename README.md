# SF Icon Menu

**Find any SF Symbol in seconds, from the menu bar or right inside your code.**

SF Icon Menu is a small, fast macOS app for browsing, searching and copying SF Symbols without opening Apple's SF Symbols app every time you need an icon. Press a shortcut, type a few letters, and copy the name. Or, in Xcode, VS Code or Cursor, type it straight into your code at the cursor.

[![Latest release](https://img.shields.io/github/v/release/kmshiii/TraySFIconMenu?include_prereleases&label=release)](https://github.com/kmshiii/TraySFIconMenu/releases/latest)
![macOS 26+](https://img.shields.io/badge/macOS-26%2B-blue)
![Swift](https://img.shields.io/badge/Swift-SwiftUI-orange)

![Inline insert in Xcode: press ⇧⌘T, type, and the symbol is typed into your code](docs/inline-insert-demo.gif)

**[See SF Icon Menu in my portfolio](https://abdallah.ly/work/sf-icon-menu)**, with a video and more screenshots.

## Contents

- [Install](#install)
- [Features](#features)
- [Keyboard shortcuts](#keyboard-shortcuts)
- [Settings](#settings)
- [Building from source](#building-from-source)
- [Data source](#data-source)
- [Privacy](#privacy)
- [Support](#support)

## Install

1. Download **SFIconMenu.app.zip** from the [latest release](https://github.com/kmshiii/TraySFIconMenu/releases/latest) and unzip it.
2. Move **SF Icon Menu.app** to your Applications folder.
3. Open it. A short welcome tour shows you around.

> [!NOTE]
> **Beta builds aren't notarized yet.** The first time you open the app, macOS will block it. Close that message, go to **System Settings → Privacy & Security**, scroll down to **Security** and click **Open Anyway**. The button stays there for about an hour after you try to open the app. You only need to do this once.

<details>
<summary><b>Upgrading from SF Icons Tray Menu (Beta 4 or earlier)</b></summary>

The app was renamed in Beta 5, so macOS sees it as a new app. Your tour progress, shortcut and recent symbols carry over automatically, but:

- Delete the old **SFIconsTrayMenu.app** from Applications.
- Allow **SF Icon Menu** again under **System Settings → Privacy & Security → Accessibility** if you use inline insert, and remove the old entry.
- Turn **Launch at login** back on in Settings if you used it.

</details>

## Features

### Browse and search

![The symbol browser in the menu bar](https://repository-images.githubusercontent.com/1128224065/ff9e5187-b6a8-4b62-8e81-e96a8b6e00ee)

- **The full, current catalog.** Every symbol in SF Symbols 27.3, limited to the ones your version of macOS can actually render: over 8,200 on macOS 27.3, and over 7,700 on macOS 26.0. Localized versions are extra.
- **Search that understands you.** Search by name, Apple's keywords, or plain words:
  - Numbers by value: `1`, `01`, `one`, `one circle` or `one.circle` all find `01.circle` and `1.circle`.
  - Characters and currencies: `+`, `!`, `%`, `$`, `€`, `dollar`, `euro` …
  - Old names: renamed symbols are found by their legacy names (e.g. `volume` → `speaker`).
- **Browse by category**, using the same categories as Apple's SF Symbols app, including Apple's own **What's New** list.
- **Variants at a glance.** Right-click a symbol for its whole family: `.fill`, `.slash`, badges, and localized versions (Arabic, Hindi, right-to-left …).
- **Availability info.** See which macOS and SF Symbols version introduced each symbol.

### Copy what you need

- Copy the **symbol name** with `Return`, `Space`, `⌘C` or a double-click.
- Copy the **icon itself** as a high-resolution image from the right-click menu.

### Insert while you code

In Xcode, VS Code or Cursor, the shortcut opens a small Liquid Glass search right at your text cursor instead of the menu bar browser.

- Type to search, with the top match completed in grey. `Tab` accepts it.
- `Return` types the symbol into your code, adding quotes when needed.
- `⌥Return` inserts `Image(systemName: "…")` instead.
- Recently used symbols show up before you type.
- Your clipboard is restored afterwards.

Inline insert needs Accessibility access so it can find the cursor and type for you. The welcome tour walks you through granting it.

### Use it your way

- **Global shortcut.** `⇧⌘T` by default, or record your own in Settings.
- **Hide it from the menu bar** if you only use it inside your editor. The shortcut keeps working, and opening the app again from Finder or Spotlight brings up Settings.
- **Keyboard first.** Navigate everything without touching the mouse.
- **Launch at login**, optional.
- **VoiceOver support** for the menu bar icon and the symbol grid.

## Keyboard Shortcuts

**Symbol browser**

| Key | Action |
|-----|--------|
| `⇧⌘T` | Show/hide the browser from any app (change it in Settings) |
| Any letter or number | Start typing to search |
| `Tab` | Move focus between search, sidebar and grid |
| `↑` `↓` `←` `→` | Move around the grid |
| `Return`, `Enter` or `Space` | Copy the selected symbol's name |
| `⌘C` or double-click | Copy the selected symbol's name |
| `Esc` | Clear the search, then close the browser |
| Right-click a symbol | Copy Name, Copy Icon, Variants, availability |
| Right-click or Control-click the menu bar icon | Settings, Guide, About, Quit |

**Inline insert** (after pressing the shortcut in a supported editor)

| Key | Action |
|-----|--------|
| Type | Search, with the top match completed in grey |
| `Tab` | Accept the grey completion |
| `↑` `↓` | Choose a suggestion |
| `Return` | Insert (format set in Settings → Inline Insert) |
| `⌥Return` | Insert the alternative format, e.g. `Image(systemName: "star.fill")` |
| `Esc` | Close without inserting |

## Settings

Open Settings from the menu bar icon's right-click menu, or by opening the app again while it's running.

| Tab | Options |
|-----|---------|
| **General** | Launch at login · Show in menu bar · Launch animation · Keyboard shortcut |
| **Inline Insert** | On/off · Accessibility status · Which editors (Xcode, VS Code, Cursor) · Swift files only or any file · What `Return` inserts (smart, name only, or `Image(systemName:)`) · Number of suggestions · Recent symbols · Clipboard restore |

## Requirements

- **To run:** macOS 26.0 or later
- **To build:** Xcode 26.2 or later

## Building from Source

```bash
git clone https://github.com/kmshiii/TraySFIconMenu.git
cd TraySFIconMenu
open SFIconMenu.xcodeproj
```

Build and run with `⌘R`, and run the unit tests with `⌘U`. From the terminal:

```bash
xcodebuild -project SFIconMenu.xcodeproj -scheme SFIconMenu test
```

The only dependency, [LaunchAtLogin-Modern](https://github.com/sindresorhus/LaunchAtLogin-Modern), is fetched automatically by Swift Package Manager.

### Project Structure

| Path | What's inside |
|------|---------------|
| `SFIconMenu/AppDelegate.swift` | Menu bar item, popover, windows, launch flow |
| `SFIconMenu/SymbolBrowserView.swift` | The main symbol browser (sidebar, search, grid) |
| `SFIconMenu/SymbolCell.swift` | A single symbol in the grid |
| `SFIconMenu/SymbolCategory.swift` | Loads and caches the bundled SF Symbols metadata |
| `SFIconMenu/SymbolSynonyms.swift` | Search: synonyms, number words, ranking |
| `SFIconMenu/RecentSymbols.swift` | Recently used symbols |
| `SFIconMenu/InlineInsert.swift` | The inline insert panel and how it types into the editor |
| `SFIconMenu/InlineInsertPreferences.swift` | Every inline insert setting and its default |
| `SFIconMenu/EditorAccessibility.swift` | Finding the editor, the open file and the text cursor |
| `SFIconMenu/HotKeyManager.swift` | Global shortcut registration and storage |
| `SFIconMenu/ShortcutRecorder.swift` | The shortcut recorder in Settings |
| `SFIconMenu/KeyCode.swift` | Named virtual key codes |
| `SFIconMenu/SettingsView.swift` | The Settings window |
| `SFIconMenu/OnboardingView.swift` | First-launch welcome tour |
| `SFIconMenu/LaunchOverlay.swift` | The menu bar launch animation |
| `SFIconMenu/AboutView.swift` | The About window |
| `SFIconMenuTests/` | Unit tests (Swift Testing) |

## Data Source

The symbol data comes from the metadata inside Apple's SF Symbols app, bundled with SF Icon Menu:

- Symbol names and the release that introduced each one (`name_availability.plist`), used to hide symbols your macOS version can't render
- Categories, including Apple's own "What's New" list (`categories.plist`, `symbol_categories.plist`)
- Search keywords plus current and legacy (renamed) names (`symbol_search.plist`, `name_aliases.strings`, `legacy_aliases.strings`)
- Symbol variant families such as `.fill`, `.slash` and localized versions (`base_symbols_map.json`)

To update to a newer SF Symbols release, copy the files listed above from `/Applications/SF Symbols.app/Contents/Resources/Metadata/` into `SFIconMenu/` and rebuild.

## Privacy

SF Icon Menu works completely offline. It doesn't collect, store, or send any data. The only time it touches the internet is when you click a link in the About window.

Inline insert uses Accessibility access to find your text cursor, read the name of the open file, and read up to 60 characters before the cursor, so it knows whether to add quotes. It inserts the symbol by pasting it, then puts your clipboard back (you can turn that off in Settings). None of this is saved or sent. Because macOS doesn't allow this inside the App Sandbox, the app is not sandboxed.

## Support

Found a bug or have an idea? [Open an issue](https://github.com/kmshiii/TraySFIconMenu/issues). If you find the app useful, please star the repository or share it with others.

## License

SF Icon Menu is open source under the [MIT License](LICENSE). You're welcome to use, change and share the code, as long as you keep the copyright notice.

One friendly request: if you plan to use most of the code to make something similar, please ask me first at [me@abdallah.ly](mailto:me@abdallah.ly). It's a courtesy, not a condition of the license, and I'd love to see what you're making.

The MIT License covers my code only. The SF Symbols data files in `SFIconMenu/` come from Apple and stay under Apple's license terms.

## Acknowledgments

- Apple for the incredible SF Symbols library
- [Sindre Sorhus](https://github.com/sindresorhus) for LaunchAtLogin-Modern
- The SwiftUI community for inspiration and best practices

---

SF Symbols are provided by Apple and are subject to Apple's license terms. SF Icon Menu is an independent project and is not affiliated with Apple.
