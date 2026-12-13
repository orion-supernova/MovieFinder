# MovieFinder

A movie browser for iPhone, iPad, Mac, Apple Vision Pro and Apple Watch, powered by [TMDB](https://www.themoviedb.org).

<p align="center">
  <img src="Docs/Images/iphone-trending.png" width="230" alt="Trending">
  <img src="Docs/Images/iphone-detail.png" width="230" alt="Movie details">
  <img src="Docs/Images/iphone-search.png" width="230" alt="Search">
</p>

<p align="center">
  <img src="Docs/Images/ipad-trending.png" width="700" alt="iPad">
</p>

## Features

- **Trending, Popular and Top Rated** feeds with a hero carousel and infinite scrolling
- **Movie details** with a stretchy backdrop, cast, trailer and similar movies
- **Actor pages**: tap anyone in the cast to see their biography and filmography
- **Search** with live, debounced results
- **Favorites** stored with SwiftData and synced through iCloud when it's available
- **Settings** with your API key, cache size and a Clear Cache button (gear button on iPhone and iPad, ⌘, on the Mac)
- **One codebase** for iOS, iPadOS, macOS and visionOS, plus a watchOS app
- Liquid Glass, zoom transitions, sidebar on iPad and Mac, keyboard shortcuts, Dynamic Type and VoiceOver

## Requirements

- Xcode 27 or later
- iOS, iPadOS, macOS, visionOS and watchOS 27
- A free TMDB account

## Getting a TMDB API key

1. Create a free account at [themoviedb.org/signup](https://www.themoviedb.org/signup) and verify your email.
2. Open **Settings → API** ([themoviedb.org/settings/api](https://www.themoviedb.org/settings/api)). If you don't have a key yet, choose **Create → Developer**, accept the terms and fill in the short form. Any app name and URL are fine for personal use.

   ![TMDB API settings](Docs/Images/tmdb-api-settings.png)

3. Scroll down and copy either the **API Key** or the **API Read Access Token**. MovieFinder accepts both.

   ![TMDB API keys](Docs/Images/tmdb-api-keys.png)

## Adding the key to the app

Pick one of these:

**In the app.** Run MovieFinder and tap **Add API Key**, then paste your key. It's stored in the Keychain.

**In the project.** Copy the template and paste your key into it:

```sh
cp Config/Secrets.example.plist Shared/Resources/Secrets.plist
```

```xml
<key>TMDBAPIKey</key>
<string>your key here</string>
```

`Shared/Resources/Secrets.plist` is ignored by git, so your key never gets committed.

**For CI or tests.** Set the `TMDB_API_KEY` environment variable in the scheme.

The app checks these in order: environment variable, Keychain, then `Secrets.plist`.

## iCloud sync

Favorites sync between devices through the CloudKit container `iCloud.com.muratcankoc.MovieFinder`. The app falls back on its own:

| Situation | Storage |
| --- | --- |
| Signed in to iCloud, built with the iCloud capability | iCloud |
| No iCloud account or no capability | On this device |
| Store can't be opened | In memory for this session |

The Favorites screen shows which one is active.

**Using a different team.** Change the bundle identifiers and the container in `Config/MovieFinder.entitlements` and `AppDependencies.iCloudContainer`. Then open **Signing & Capabilities** once so Xcode registers them.

**Building without iCloud.** Remove `CODE_SIGN_ENTITLEMENTS` and the `ICLOUD_SYNC` compilation condition from the targets. Favorites are then saved on the device only.

## Project structure

```
MovieFinder/          App screens for iOS, iPadOS, macOS and visionOS
  App/                App entry, root tabs, menu commands
  Browse/             Category feeds, hero carousel, poster grid
  Detail/             Movie detail, cast and similar rows
  Favorites/          Saved movies
  Search/             Search screen
  Settings/           API key entry
  Common/             Navigation, favorite button, error states
MovieFinderWatch/     watchOS app
Shared/               Code shared by every target
  Models/             Movie, MovieDetail, Page, MovieCategory
  Networking/         TMDB service, endpoints, credentials, image pipeline, mocks
  Persistence/        SwiftData model, repository, storage fallback
  Stores/             Observable stores and the dependency container
  Components/         Poster, backdrop, rating, previews
MovieFinderTests/     Unit tests (Swift Testing)
MovieFinderUITests/   UI tests (XCTest)
Config/               Secrets template and entitlements
```

## Architecture

MovieFinder follows the **MV** pattern. Views read `@Observable` stores straight from the environment, with no view models in between.

- **Stores**: `CatalogStore` and `MovieFeed`, `MovieDetailStore` and `PersonStore` (both built on one generic `ResourceStore`), `FavoritesStore`, `SearchStore`, `CredentialsStore` and `StorageStore` own state and logic. `AppModel` creates them and injects them all.
- **Dependencies**: every outside dependency sits behind a protocol: `MovieService`, `HTTPTransport`, `CredentialProviding`, `FavoritesRepository`, `ImageLoading` and `CacheManaging`. `AppDependencies` provides `.live()`, `.mock()`, `.preview` and `.uiTesting`.
- **Concurrency**: Swift 6 with main-actor isolation by default. Networking uses async/await.
- **Combine**: used where values arrive over time. Search debouncing, merging local and iCloud changes, and credential updates.
- **Caching**: TMDB sends proper HTTP cache headers, so the app relies on them. Movie data and images each get their own disk cache (100 MB and 500 MB). Fresh responses come straight from disk. Stale ones are revalidated with ETag or Last-Modified, so nothing is downloaded again unless it changed on the server. When you're offline, the last cached copy is shown. Decoded images live in a memory cache with a size limit, and duplicate requests for the same image are merged into one.
- **Previews**: every preview runs offline with sample data through the `.mockData` preview trait.

## Developer guide

[`Docs/MovieFinder-Gelistirici-Rehberi.html`](Docs/MovieFinder-Gelistirici-Rehberi.html) is an in-depth guide in Turkish. It covers every concept, pattern and decision in the project, along with its alternatives, and maps each source file to the explanation for it. Open it in any browser.

## Tests

```sh
xcodebuild test -scheme MovieFinderTests -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
xcodebuild test -scheme MovieFinderUITests -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

UI tests launch the app with `-ui-testing`, so they use sample data and never touch the network.

To refresh the README screenshots with live data:

```sh
TEST_RUNNER_RUN_SCREENSHOTS=1 xcodebuild test -scheme MovieFinderUITests \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -only-testing:MovieFinderUITests/ScreenshotTests
```

## Attribution

This product uses the TMDB API but is not endorsed or certified by TMDB.
