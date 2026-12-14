<p align="center">
  <img src="Docs/Images/icon.png" width="128" alt="MovieFinder icon"> <img src="Docs/Images/icon-dark.png" width="128" alt="MovieFinder icon in dark mode">
</p>

<h1 align="center">MovieFinder</h1>

<p align="center">
  <b>Every movie, beautifully. On iPhone, iPad, Mac, Vision Pro and Apple Watch.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/SwiftUI-Liquid%20Glass-0A84FF?logo=apple&logoColor=white" alt="SwiftUI">
  <img src="https://img.shields.io/badge/iOS%20·%20macOS%20·%20visionOS%20·%20watchOS-27-black?logo=apple" alt="Platforms">
  <img src="https://img.shields.io/badge/Languages-English%20·%20Türkçe-34C759" alt="Languages">
</p>

<p align="center">
  <img src="Docs/Images/iphone-trending.png" width="200" alt="Trending">
  <img src="Docs/Images/iphone-detail.png" width="200" alt="Movie details">
  <img src="Docs/Images/iphone-person.png" width="200" alt="Actor page">
  <img src="Docs/Images/iphone-search.png" width="200" alt="Search">
</p>

<h3 align="center">On your Mac</h3>

<p align="center">
  <img src="Docs/Images/mac-detail.jpg" width="820" alt="Movie details on Mac">
</p>
<p align="center">
  <img src="Docs/Images/mac-trending.jpg" width="820" alt="Trending on Mac">
</p>

<h3 align="center">On your wrist</h3>

<p align="center">
  <img src="Docs/Images/watch-trending.png" width="155" alt="Trending on Apple Watch">
  <img src="Docs/Images/watch-toprated.png" width="155" alt="Top Rated on Apple Watch">
  <img src="Docs/Images/watch-favorites.png" width="155" alt="Favorites on Apple Watch">
  <img src="Docs/Images/watch-search.png" width="155" alt="Search on Apple Watch">
  <img src="Docs/Images/watch-detail.png" width="155" alt="Movie on Apple Watch">
</p>

## Highlights

|  |  |
| --- | --- |
| 🔥 **Trending, Popular, Top Rated** | Fresh every day, with a hero carousel and endless scrolling |
| 🎬 **Rich details** | Cast, trailers, similar movies. Tap any actor to see their films |
| ❤️ **Favorites everywhere** | Synced with iCloud across iPhone, iPad, Mac, Vision Pro and Watch |
| 👋 **A friendly first run** | One welcome screen that connects your key, then a short tour of animated tips, one step at a time |
| ⚡️ **Fast, even offline** | Smart caching only downloads what changed |
| ♿️ **Made for everyone** | VoiceOver, Dynamic Type and Reduce Motion, checked with Apple's audit |
| 🇹🇷 **Speaks your language** | English and Turkish, with movie info in your language |

<p align="center">
  <img src="Docs/Images/iphone-welcome.png" width="200" alt="Welcome">
  <img src="Docs/Images/iphone-tip.png" width="200" alt="Tip">
  <img src="Docs/Images/iphone-settings.png" width="200" alt="Settings">
  <img src="Docs/Images/iphone-turkish.png" width="200" alt="Turkish">
</p>

## One app, every screen

| | |
| --- | --- |
| 📱 **iPhone** | Tab bar that shrinks as you scroll, zoom transition from poster to details, haptics on favorite |
| 🗂 **iPad** | The same tabs become a sidebar with sections, posters reflow to any window size |
| 💻 **Mac** | Native sidebar, full-bleed artwork under the toolbar, ⌘R to refresh, a real Settings window, **Help → Report a Problem…** |
| 🥽 **Vision Pro** | Glass windows with hover highlights on every poster and button |
| ⌚️ **Apple Watch** | A standalone app: swipe between Trending, Top Rated, Favorites and Search. Search by voice with dictation, and favorite right from your wrist with the heart at the top |

Liquid Glass buttons are used where the system offers them, with a matching fallback where it doesn't.

## ♿️ Accessibility

Accessibility was part of every screen from the start, not added at the end.

- **VoiceOver**
  - Every poster reads as one sentence: *"The Odyssey, 2026, rated 8 out of 10, button"*.
  - Favorite works from the **Actions** rotor, so there's no hunting for a small heart.
  - Section titles are headers, so the **Headings** rotor jumps between Cast, Similar Movies and more.
  - Decorative images are hidden, and buttons have clear labels and hints.
- **Dynamic Type**
  - Text grows all the way to the largest accessibility sizes.
  - Grids use fewer, larger columns, and headers grow with the text.
  - Nothing is cut off. "Show More" appears only when the text really is truncated, because it's measured, not guessed.
- **Reduce Motion**: the stretchy header stays still and tip hints don't move when it's on.
- **Contrast**: text over artwork always sits on a dark gradient, in light and dark mode.
- **Pointer and keyboard**: hover effects on iPad, Mac and Vision Pro, plus menu commands on Mac.
- **Verified**: a UI test runs Apple's `performAccessibilityAudit()` on the main screens on every run.

## ☁️ iCloud sync that never gets in the way

Favorites are stored with **SwiftData** and synced through **CloudKit** to every device on the same Apple Account, Apple Watch included. Changes from other devices appear live, without a refresh.

- **An honest status, everywhere.** Settings and Favorites show what's really happening: *"Last synced 2 minutes ago"*, *"Syncing with iCloud…"*, or exactly why it isn't syncing. The watch shows a note in Favorites only when something needs attention.
- **Follows your account while the app is open.** Sign in to iCloud and your device favorites move into iCloud and merge with the ones already there. Sign out and a copy stays on the device. You don't need to restart.
- **Every problem says what to do:**

| Situation | What you see | What you can do |
| --- | --- | --- |
| Not signed in to iCloud | iCloud Is Off: favorites are saved on this device | Open Settings |
| Apple Account needs attention | iCloud Is Unavailable | Open Settings, Try Again |
| iCloud storage full | iCloud Storage Is Full: new favorites stay on this device | Open Settings |
| No network | Waiting for Network: syncs when you're back online | Nothing, it resumes by itself |
| A sync error | Sync Paused: favorites are safe on this device | Try Again |
| Built without iCloud | Saved on This Device | |
| The store can't be opened | Not Saved, kept in memory for this session | |

There's no "Sync Now" button, because iCloud syncs on its own schedule and offers no way to force it. Buttons appear only where they actually do something. The app checks its iCloud capability before touching CloudKit, so builds without an Apple developer team still run.

## 🌍 Localization

- **English and Turkish**, all 133 strings in one **String Catalog**, including the onboarding, tips and accessibility labels.
- **Movie data follows your language too**: titles, overviews and genres are requested from TMDB in the app's language.
- **Each app can have its own language.** Settings → Language opens the system page for MovieFinder's language.
- **Dates, runtimes, ratings and lists format themselves**: *"8.1"* in English becomes *"8,1"* in Turkish, and *"2 hr, 46 min"* becomes *"2 sa. 46 dk."*.
- **No glued-together sentences**: every phrase is translated as a whole, so grammar works in both languages.
- A UI test launches the whole app in Turkish to keep it that way.

## 🧑‍💻 Built with modern Swift

| | |
| --- | --- |
| **Swift 6** | Strict data-race safety, main actor by default, `nonisolated` and `@concurrent` only where work belongs in the background |
| **MV architecture** | `@Observable` stores in the environment and no view models. [Compared with MVVM and TCA](Docs/MovieFinder-Gelistirici-Rehberi.html#arch-compare) |
| **Everything injectable** | Networking, storage, images, cache, credentials and screen capture sit behind protocols, with `.live()`, `.mock()`, `.preview` and `.uiTesting` setups |
| **async/await + Combine** | async/await for requests, Combine where it shines: search debounce, iCloud changes, account and sync events |
| **Actors** | Image pipeline with ImageIO downsampling and a byte-limited memory cache |
| **HTTP caching** | `URLCache` with ETag revalidation, so unchanged data isn't downloaded again, and an offline fallback |
| **Security** | API key in the Keychain, never in source control |
| **SwiftUI, current APIs** | `Tab`/`TabSection` with `.sidebarAdaptable`, zoom transitions, `@Entry`, `PreviewModifier`, `onGeometryChange`, `backgroundExtensionEffect`, TipKit |
| **Micro-animations** | SF Symbol effects (bounce, breathe, wiggle, rotate), a finger in each tip that swipes, scrolls or taps, keyframe hints that move the screen the same way, staggered welcome. All respect Reduce Motion |
| **Zero dependencies** | Only Apple frameworks |

## ✅ Quality

- **75 unit tests** (Swift Testing): decoding, caching, networking, stores, favorites, iCloud sync, onboarding.
- **13 UI tests** (XCTest), running on sample data with no network: browse, details, cast, search, favorites, settings, report a problem, welcome flow, the tip tour, Turkish, and the accessibility audit.
- **Previews everywhere**: every screen has `#Preview`s that run offline on sample data.
- **Report a Problem** collects the app version, OS and a readable device model (*"iPhone17,5 (iPhone 16e)"*), plus an optional screenshot. Everything that will be sent is shown first.

## Get started

1. Get a free API key from [TMDB](https://www.themoviedb.org/settings/api).
2. Open `MovieFinder.xcodeproj` in Xcode 27 and press **⌘R**.
3. Paste your key on the welcome screen.

**iCloud sync** turns on by itself when the device is signed in to iCloud. In the simulator, sign in under **Settings › Apple Account** first, or favorites stay on that simulator. On a real iPhone, iCloud needs signing with a **paid Apple Developer account**: see [Running on your own iPhone](#running-on-your-own-iphone) below. Without it, everything else works and favorites are saved on the device. The app always says which one it's doing in **Settings**.

<details>
<summary><b>Step-by-step: getting a TMDB key</b></summary>

1. Create a free account at [themoviedb.org/signup](https://www.themoviedb.org/signup).
2. Open **Settings → API** and choose **Create → Developer**. Any app name and URL are fine.

   <img src="Docs/Images/tmdb-api-settings.png" width="600" alt="TMDB API settings">

3. Copy the **API Key** or the **API Read Access Token**. Both work.

   <img src="Docs/Images/tmdb-api-keys.png" width="600" alt="TMDB API keys">

You can also put the key in the project instead of the app:

```sh
cp Config/Secrets.example.plist Shared/Resources/Secrets.plist   # git-ignored
```

The app checks, in order: `TMDB_API_KEY` environment variable → Keychain → `Secrets.plist`.
</details>

<a id="running-on-your-own-iphone"></a>
<details>
<summary><b>Running on your own iPhone</b></summary>

The simulator needs nothing extra. A real device needs signing, and because the app uses iCloud, it needs a paid Apple Developer account. A free personal team can't use iCloud: in that case build without iCloud (see below).

1. **Sign in to Xcode.** Open **Xcode › Settings › Accounts**, press **+** and add your Apple Account.
2. **Pick your team.** Select the **MovieFinder** target, open **Signing & Capabilities** and choose your team. Leave **Automatically manage signing** on. Do the same for **MovieFinderWatch**.
3. **Prepare the iPhone.** Connect it with a cable, unlock it and tap **Trust**. Then turn on **Settings › Privacy & Security › Developer Mode**. The iPhone restarts once.
4. **Run.** Choose your iPhone at the top of the Xcode window and press **⌘R**. On the first run Xcode registers the App ID, the iCloud container and push notifications in your account, and makes a matching provisioning profile. You don't need to open the developer website.
5. **Check iCloud.** The iPhone must be signed in to iCloud. In the app, open **Settings**: the Favorites section should say **Last synced…** after a moment.

From the terminal, the same build, install and launch:

```sh
xcrun devicectl list devices                     # find your iPhone's identifier
xcodebuild build -scheme MovieFinder -destination "id=<device-id>" \
  -derivedDataPath build -allowProvisioningUpdates
xcrun devicectl device install app --device <device-id> \
  build/Build/Products/Debug-iphoneos/MovieFinder.app
xcrun devicectl device process launch --device <device-id> com.muratcankoc.MovieFinder
```

`-allowProvisioningUpdates` is what lets Xcode create the App ID, container and profile for you. It still needs the account from step 1.

If the build says the profile **doesn't include the iCloud capability**, Xcode isn't signed in yet or isn't allowed to update provisioning: go back to step 1, or run once from Xcode with ⌘R.
</details>

<details>
<summary><b>Using your own iCloud container</b></summary>

Favorites use the CloudKit container `iCloud.com.muratcankoc.MovieFinder`. For another team, change the bundle identifiers and the container in `Config/MovieFinder.entitlements` and `AppDependencies.iCloudContainer`. To build without iCloud, remove `CODE_SIGN_ENTITLEMENTS` and the `ICLOUD_SYNC` condition.
</details>

<details>
<summary><b>Developer guide</b></summary>

Every concept, setting and decision in this project is explained in the [developer guide](Docs/MovieFinder-Gelistirici-Rehberi.html) (Turkish). It has simple analogies and the real code, plus alternatives with their pros and cons. It covers concurrency, SwiftUI, Combine, SwiftData and CloudKit, accessibility, localization, MV vs MVVM vs TCA, UI/UX choices, onboarding with TipKit, the app icon, and a map of all 81 Swift files.
</details>

<details>
<summary><b>Tests</b></summary>

```sh
xcodebuild test -scheme MovieFinderTests   -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
xcodebuild test -scheme MovieFinderUITests -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

Unit tests use Swift Testing. UI tests run on sample data, so they need no network. They include an accessibility audit and a Turkish run.

To refresh these screenshots with live data:

```sh
TEST_RUNNER_RUN_SCREENSHOTS=1 xcodebuild test -scheme MovieFinderUITests \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:MovieFinderUITests/ScreenshotTests
```
</details>

<details>
<summary><b>Feedback</b></summary>

Found a problem? Use **Settings → Report a Problem** in the app, or **Help → Report a Problem…** on the Mac.
</details>

---

<p align="center">
  <sub>This product uses the TMDB API but is not endorsed or certified by TMDB.</sub>
</p>
