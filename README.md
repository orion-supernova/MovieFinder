<p align="center">
  <img src="Docs/Images/icon.png" width="128" alt="MovieFinder icon">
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
  <img src="Docs/Images/watch-trending.png" width="190" alt="Trending on Apple Watch">
  &nbsp;&nbsp;
  <img src="Docs/Images/watch-detail.png" width="190" alt="Movie on Apple Watch">
</p>

## Highlights

|  |  |
| --- | --- |
| 🔥 **Trending, Popular, Top Rated** | Fresh every day, with a hero carousel and endless scrolling |
| 🎬 **Rich details** | Cast, trailers, similar movies. Tap any actor to see their films |
| ❤️ **Favorites everywhere** | Synced with iCloud across iPhone, iPad, Mac and Watch |
| 👋 **A friendly first run** | One welcome screen that connects your key, then tips right where you need them |
| ⚡️ **Fast, even offline** | Smart caching only downloads what changed |
| ♿️ **Made for everyone** | VoiceOver, Dynamic Type and Reduce Motion, checked with Apple's audit |
| 🇹🇷 **Speaks your language** | English and Turkish, with movie info in your language |

<p align="center">
  <img src="Docs/Images/iphone-welcome.png" width="200" alt="Welcome">
  <img src="Docs/Images/iphone-tip.png" width="200" alt="Tip">
  <img src="Docs/Images/iphone-settings.png" width="200" alt="Settings">
  <img src="Docs/Images/iphone-turkish.png" width="200" alt="Turkish">
</p>

## Get started

1. Get a free API key from [TMDB](https://www.themoviedb.org/settings/api).
2. Open `MovieFinder.xcodeproj` in Xcode 27 and press **⌘R**.
3. Paste your key on the welcome screen.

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

<details>
<summary><b>iCloud sync</b></summary>

Favorites use the CloudKit container `iCloud.com.muratcankoc.MovieFinder` and fall back automatically:

| Situation | Storage |
| --- | --- |
| Signed in to iCloud, built with the capability | iCloud |
| No iCloud account or capability | This device |
| Store can't be opened | Memory, for this session |

For another team, change the bundle identifiers and the container in `Config/MovieFinder.entitlements` and `AppDependencies.iCloudContainer`. To build without iCloud, remove `CODE_SIGN_ENTITLEMENTS` and the `ICLOUD_SYNC` condition.
</details>

<details>
<summary><b>Under the hood</b></summary>

- **MV architecture**: `@Observable` stores in the environment, with no view models
- **Everything injectable**: protocols for networking, storage, images, cache, screen capture and credentials, with `.live()`, `.mock()` and `.uiTesting` setups
- **Swift 6**: main actor by default, with `@concurrent` for decoding
- **Combine where it shines**: search debounce, iCloud change merging
- **HTTP caching**: ETag revalidation, offline fallback, and a cost-limited image memory cache
- **SwiftData + CloudKit**, String Catalogs, Liquid Glass, zoom transitions

The full story of every concept and decision, with alternatives, is in the [developer guide](Docs/MovieFinder-Gelistirici-Rehberi.html) (Turkish).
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
