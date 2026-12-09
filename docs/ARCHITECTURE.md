# Proposed Architecture

## Scope

The agreed target is an Android application, initially serving students near PLV Annex and CPAG in Malinta, Valenzuela City, with Filipino (Tagalog) and English language support. The current delivery target is an installable APK for class presentation/testing; Google Play publication and a separate public webpage are not required. Flutter is the framework for this MVP, although it is not school-mandated. A browser build of the same app is also published to GitHub Pages as a client review channel; it is not a deliverable and does not change the Android target. The class-demo MVP reads shared listings from a Supabase Free-plan table, saves the latest non-empty listing snapshot on-device for offline browsing, and keeps bundled local JSON as the first-install seed and fallback before a successful sync. Production framework, minimum Android version, production map stack, and any production backend remain undecided.

## Guiding boundaries

- **Feature-first organization:** group code by user capability so related behavior can evolve together.
- **Domain before framework:** represent core concepts and rules without depending on UI widgets, platform APIs, network clients, or a particular database.
- **Explicit adapters:** keep external systems (maps, geolocation, persistence, APIs) behind interfaces owned by the application/domain boundary.
- **Thin presentation:** Android screens should render state and translate user actions into application operations; avoid putting business rules in UI components.
- **Shared visual theme:** define shared semantic colors, typography, spacing, and component styles in Flutter's app-level theme for this MVP. Screens should consume theme values instead of duplicating hard-coded styling. The current theme bundles Fredoka and Nunito (with their OFL licences) so headings and body text render consistently offline. This does not commit a later production app to Flutter.
- **Share only stable code:** share domain, validation, and use-case logic when useful. Keep platform-specific presentation and integrations in their platform layer rather than forcing artificial cross-platform abstractions.
- **Start small:** do not create empty packages, layers, or services just to match a diagram.

## Feature areas in the agreed direction

These are capabilities in the agreed product direction. Their presentation priority is recorded in the project brief; details still need definition:

- **Place discovery:** browse and filter student-friendly places by category, budget, amenities, environment, capacity, and intended activity. Places are sorted by straight-line Haversine distance to the active campus anchor (**PLV Annex** vs **CPAG**). Swiping down on the list triggers an on-demand pull-to-refresh sync from Supabase. Search matches the place name, area, and localized category label.
- **Place details:** show verified-as-possible listing information such as address, photos, amenities, estimated prices, and operating hours.
- **Map and directions:** MapLibre Flutter with OpenFreeMap public tiles/styles. Directions open externally in Google Maps for verified coordinates.
- **Listing operations:** listings load from Supabase `places` and `place_photos` tables with on-device caching and bundled local JSON seed.
- **Bilingual experience and guidance:** Filipino and English language switching, visual onboarding wizard, and detailed section-navigable guide.
- **Mood check-in:** 4-step check-in flow with `public.mood_check_ins` table, 90-day automated retention, explicit privacy consent, nickname privacy tips, and local `SharedPreferences` offline queueing.
- **Public product information:** no separate landing page is needed for the current APK presentation/testing delivery. Revisit only if the team later requests one.

## Possible feature-first shape

Adapt names and boundaries to the selected stack. Do not create these folders until implementation begins.

```text
src/
  app/                 # Composition, routing, and platform entry point
  shared/
    domain/            # Truly cross-feature concepts and primitives
    infrastructure/    # Shared external-service adapters, if any
  features/
    place-discovery/
      domain/          # Feature rules and models
      application/     # Use cases and ports
      data/            # Repository and service adapters
      presentation/    # Screens, components, and view state
    place-details/
    map-and-routing/
    localization/
    onboarding/
    mood-check-in/     # Optional; isolate until privacy and data handling are defined
  platform/
    android/           # Android-specific APIs, permissions, and composition
tests/
  ...                  # Mirror the chosen stack's test conventions
```

### Current Flutter MVP baseline layout

The prototype uses a deliberately small Flutter layout:

```text
lib/
  app/                  # App shell, shared theme, bilingual copy, responsive
                        # layout tokens, build config
  features/
    home/               # Hub screen, speech-bubble chrome, branding, sidebar
    info/               # Static Vision/Privacy/Terms pages, credits, licences
    mood/               # Anonymous mood check-in wizard and Supabase repository
    places/             # Place model, repository port, bundled/shared sources,
                        # on-device cache, sync/fallback policy, browse/filter/detail UI
    map/                # MapLibre renderer and verified-coordinate markers
    onboarding/         # Intro guide
assets/
  brand/                # Supplied wordmark, logo badge, student figure, splash and
                        # launcher-icon artwork
  data/
    sample_places.json  # Canonical demo listings; also the offline fallback
  fonts/                # Bundled Fredoka/Nunito files and OFL licences
test/
  widget_test.dart                  # Main interaction, hub navigation, and contrast tests
  app_layout_test.dart              # Responsive bands, margins, content cap, sizing
  place_test.dart                   # Model parsing
  place_filters_test.dart           # Filter matching and budget limits
  opening_hours_test.dart           # Weekly schedule, timezone, boundaries
  place_categories_test.dart        # Category catalog and labels
  place_photo_test.dart             # Gallery and photo fallbacks
  places_map_test.dart              # Map markers and carousel
  google_maps_directions_test.dart  # Directions URL and gating
  sample_places_repository_test.dart
  synced_places_repository_test.dart
  places_cache_test.dart
```

This layout is an implementation detail for the current MVP, not a commitment to production architecture. Replace the sample repository only after scope and data decisions are confirmed.

### Navigation shell

`TambayanApp` owns the session state (language, filters, campus, selected section) and renders an `IndexedStack` of sections rather than pushing a navigator route per tab. The home section is the hub; the other sections are Explore, Map, the mood check-in, the Vision & Mission, Privacy, and Terms information pages, and the factual Credits page. A shell-owned `Scaffold` drawer opens from the home hamburger, More bubble, top-right menu buttons on spoke screens, or an edge swipe; it contains Home, Instructions, the three information destinations plus Credits, the in-memory language segmented control, and the version note. Instructions closes the drawer before opening the existing guide dialog. There is no bottom bar. `PopScope` returns to the hub before allowing the app to exit. The map section is built only after it is first opened, so the MapLibre surface is not created during launch. Because all sections stay mounted, menu-control keys must stay scoped or hit-testable in tests rather than assuming a single instance in the tree.

### Responsive layout

`lib/app/app_layout.dart` is the single source for width bands, page margins, readable content width, drawer sizing, sheet height, and the large-text threshold. Screens use `AppResponsiveBuilder` when they need the local box or `AppLayout.of(context)` when the screen size is enough; they should not re-derive breakpoints with ad-hoc `MediaQuery` checks.

- Bands are coarse because the product targets phones: compact below 360 logical pixels, regular from 360 to 599, and expanded at 600 or wider.
- Page margins are 16 on compact widths and 24 otherwise. List-based pages use `contentInset`, which keeps the 24 margin and caps content at 600 logical pixels, adding a centered gutter on wide screens. The home hub is full-bleed on phones; at 600 pixels and wider it switches to the wide-window composition in `home_screen.dart`, caps its content at 1120 logical pixels, and sizes the bubble chain from the window height. From 860 pixels the bubble chain sits on the left with the student figure on the right; 600–859 pixels stack them.
- Text scale above 1.3 counts as large text. Rows that would otherwise overflow stack instead: the detail fact tiles, the Explore campus label above its selector, and the filter sheet's reset/apply actions. Sheets also gain height (up to 95% of the window) so their content stays reachable.
- The sidebar is most of a phone width but never wider than 320 logical pixels, and interactive rows keep a 48-pixel minimum height.
- `test/app_layout_test.dart` covers the utility, while `test/widget_test.dart` checks the home hub and drawer across 320, 360, 390, 430, and 600-pixel widths at 1.0, 1.5, and 2.0 text scale, plus a long-content pass at the narrowest size. Desktop widths above 600 pixels, including the home hub's ≥860-pixel variant, are not covered yet.

### Third-party credits

- `lib/features/info/credits_screen.dart` owns the in-app inventory of maps, routing, platform, font, and content credits. The repository-root `CREDITS.md` mirrors that inventory for readers of the public repo; update both together.
- The map needs a visible chip because the OpenFreeMap Positron style has no `attribution` metadata, so MapLibre's info button would otherwise show nothing. The chip credits OpenStreetMap, OpenFreeMap, and OpenMapTiles.
- `lib/app/app_licenses.dart` registers the bundled Fredoka and Nunito OFL texts with `LicenseRegistry`; `main.dart` calls it at startup and `pubspec.yaml` ships the texts as assets. Package licences are already collected in Flutter's generated `NOTICES` and appear on the same licence page.
- `lib/app/external_links.dart` holds the canonical map and directions attribution URLs so the map and Credits screen cannot drift. No new runtime dependency was added; `url_launcher` was already present.

### Visual system boundary

Palette, typography, button/chip/input themes, and card radii live in `lib/app/app_theme.dart`; screens consume those tokens instead of literal colors. The home bubble outlines and decoration are custom-painted in `lib/features/home/speech_bubble.dart`, which keeps the shapes crisp without an SVG dependency. The wide wordmark, the client-supplied logo badge, the student figure, and the white splash artwork are bundled image assets under `assets/brand/`. The home header keeps its wordmark and menu button and uses `logo_black.png` as the emblem; the native splash uses the white logo on the brand-blue background. The Android launcher icon is generated by `flutter_launcher_icons` (dev-only) as the black logo on a white background: the legacy mipmaps use `app_icon_legacy.png`, a white-backed copy of `logo_black.png` rendered at 67% scale, and the adaptive layer uses `logo_black.png` itself. Because the supplied artwork is full-bleed (the ring covers 96% of its canvas), the adaptive layer relies on a 20% foreground inset, which lands the ring at about 62 dp of the 108 dp canvas — inside the 66 dp safe circle and filling most of the 72 dp visible viewport. Both generators write Android resources under `android/app/src/main/res/`, so rerun `dart run flutter_native_splash:create` and `dart run flutter_launcher_icons` after changing the artwork. The wordmark and logo remain provisional client-supplied artwork rather than a confirmed official logo; the SVG masters stay in the repository but are not bundled or rendered by the app.

### Listing data flow

- `PlacesRepository` is a read-only port that emits a `PlacesSnapshot`: the listings plus whether they are live, a saved snapshot, the bundled seed, or an offline fallback. UI code depends on this port, not on a vendor SDK.
- Category vocabulary is fixed in `lib/features/places/place_categories.dart`, not derived from loaded rows. All five agreed categories stay visible, selectable, and searchable before any listing uses them, and the filter chips, card labels, search, and no-photo placeholder all read that one list. An unrecognised stored key is shown verbatim rather than hidden, so an import mistake stays visible. When no listing exists in the selected category, the empty state says so instead of implying the filters are wrong.
- Price ranges are optional as a pair. A listing without both bounds shows a localized "not listed" label and is excluded while a budget limit is active; the null budget state means "any", so no preset acts as a hidden ceiling. Filtering currently compares the lowest estimated spend, and whether that bound is the right choice remains an open product question recorded in the brief.
- Opening hours are stored twice on purpose. `hoursByDay` is the structured weekly schedule and is the only source for the derived open/closed state; `hours` is an optional human-readable note. The derived state is computed from `opening_hours.dart` against Asia/Manila time (fixed UTC+8, no DST), opening minute inclusive and closing minute exclusive, and overnight windows are supported. Cards and the detail sheet recompute it from one shared timestamp, and the explore screen refreshes that timestamp every minute and on app resume so the badge does not go stale. Nothing is inferred from the free-text field, and days with no entry stay unknown rather than reading as closed.
- Language choice and the intro guide are session state, not persisted. The English/Filipino segmented control lives in the sidebar and is held in memory, so it resets to English on relaunch; the guide opens at launch and can be reopened from Sidebar → Instructions. Vision/Mission, Privacy, and Terms are static information pages rendered by `InfoContentScreen` from the copy in `lib/app/app_copy.dart`; they carry no draft or "pending review" labels. Final client sign-off (vision/mission) and qualified legal review (Privacy/Terms) remain open, so agents must still avoid claiming compliance. Credits is factual attribution and links, not a legal review or a compliance claim. Whether the guide should appear only on first launch is an open client question recorded in the brief.
- `SamplePlacesRepository` reads the bundled JSON. `PlacesRemoteSource` isolates the shared provider, implemented by `SupabasePlacesSource` against the `places` table.
- `SharedPreferencesPlacesCache` stores the versioned last-successful listing snapshot locally. The cache adapter logs malformed saved data and falls back without blocking the bundled or live source.
- `SyncedPlacesRepository` composes the sources: it shows the saved listing snapshot when one exists, otherwise the bundled listings, waits up to five seconds for the first shared snapshot, streams later updates, and saves each non-empty shared snapshot. When no saved snapshot exists, bundled data is the fallback; when saved data exists and the shared source fails or is empty, the UI labels that saved copy as offline. Cache read/write failures are logged and do not block displaying bundled or live listings. Empty shared results never erase the saved copy.
- The client is read-only. The app ships the publishable key, row-level security permits `select` only, and there is no sign-in. No student account or profile is created.
- Shared listings are enabled with `--dart-define` build values. Without them the app runs on the bundled listings alone, so tests and offline builds need no network or credentials.
- The repository JSON is the bundled seed/fallback and is the source for Supabase imports. The on-device cache stores listing JSON, including photo references/URLs, not downloaded image files. Remote photos and map tiles may still require internet unless an image is bundled or independently available from platform caching. Its fictional sample rows have illustrative coordinates for the local map preview only; those coordinates must be replaced with verified values or omitted before importing real listings. Its nested offline `photos` entries map to the separate shared `place_photos` table, so dashboard edits to either table must be exported back before an APK build to prevent drift.
- Places may include a nullable latitude/longitude pair in decimal degrees. The map shows only places with a complete, in-range pair; old schematic `mapX`/`mapY` values are ignored. Fictional bundled rows use clearly labeled illustrative coordinates to preview the map, not as real destinations. Fixed PLV Annex and CPAG anchors, maintained separately from place listings in the map feature, keep the basemap available without geocoded places; the initial camera centers at the midpoint of the two supplied coordinates. Campus anchors use visually distinct markers and labels; place marker/label taps open place details, while campus-anchor taps do not.
- Google Maps directions are launched with a URL only for a place whose valid coordinates have an explicit `location_verified` confirmation. The flag defaults to false (including existing database rows and bundled illustrative samples); unverified or incomplete locations produce a localized explanation rather than a route.
- The map feature renders OpenFreeMap's Positron style with MapLibre and keeps the attribution control enabled. The full-body map section overlays a top-right menu button, a horizontal carousel of coordinate-valid places along the bottom with equal left/right insets, positioned above the attribution control, and a compact internet/coordinate note at the top-left; carousel cards and place markers open place details. The carousel is tall enough for its card content. Places without valid coordinates are omitted from both map pins and the carousel; the full place list stays on Explore. Map tiles require internet. The user supplied campus-anchor coordinates; confirm their pin placement visually before treating them as verified.
- Photos use a `place_photos` child table: up to 10 ordered entries per place, with one marked cover, public Storage URL, and optional bundled asset/captions. The detail interface displays an ordered swipeable gallery; cards use the cover. The existing optional `places.photoUrl` and `photoAsset` remain a compatibility fallback for bundled rows and older single-photo data. The interface prefers Storage and falls back to a bundled asset when it is missing or cannot load, then a neutral placeholder. Network photo loading uses an accessible, static skeleton styled from the app theme. Decoded image size is bounded to the rendered size, with a larger bound in the full-screen viewer, and visited gallery pages stay mounted so swiping back does not re-download or re-decode a photo. Detail-gallery and card photos use a consistent cover crop; gallery photos can open in a separate full-screen `InteractiveViewer` that contains the full image and overlays a transparent app bar with a dark readability gradient. This presentation behavior does not change the read-only data model. Mood and nickname data must never be added to the shared project as part of listing work.

In smaller projects, combine layers where the framework makes separate files clearer than separate packages. Keep dependencies directed inward: presentation and adapters may depend on application/domain contracts; domain rules should not depend on presentation or vendor SDKs.

## Android and cross-platform considerations

The Android target is agreed and Flutter is the framework for the current class-demo MVP; the production framework is not decided. Keep Android permission handling, lifecycle behavior, navigation, map SDKs, connectivity behavior, and deployment details in the Android platform layer. Avoid introducing cross-platform abstractions unless a confirmed need emerges.

The first successful shared listing sync requires connectivity. Thereafter the app can browse the most recently saved non-empty listing snapshot offline; before that first sync it uses bundled sample listings. The snapshot does not contain downloaded remote images or map tiles, which may require internet. Directions should open in Google Maps externally rather than adding a Maps SDK, API key, or billing account for this delivery.

Request location access only when needed, explain why it is requested, and provide useful discovery from the known PLV Annex/CPAG anchors when permission is denied. Avoid collecting or retaining precise location unless a confirmed requirement justifies it.

Mood check-ins and precise location can reveal sensitive information about a person. Keep mood functionality optional and isolated; before implementing it, define consent, purpose, data linkage, storage, access, retention, deletion, and whether any aggregate analysis is intended. Do not frame correlations as diagnoses or causal conclusions.

Listing photos, map data, and route estimates may have separate permission, attribution, licensing, or provider terms. Verify the applicable terms and obtain appropriate permissions before publication.

### Web preview target

The browser build exists only so the client can review changes without reinstalling the APK. Add web platform files (`web/`) and a GitHub Actions workflow; keep application code platform-neutral so this does not fork the Android implementation.

- **Platform support:** `maplibre_gl` declares web support through its `maplibre_gl_web` implementation, and the existing `MapLibreMap` usage works unchanged. The web build injects `maplibre-gl` as an ES module from `unpkg.com` by default; a strict Content-Security-Policy or a blocked CDN breaks the map, and `MapLibreMap.webLibrarySource` is the escape hatch if the library must be self-hosted.
- **Hosting:** GitHub Pages serves the release build from `/<repo>/`, so builds must pass `--base-href` matching the repository name. Deployment uses GitHub Actions, so the preview updates on every push to `master` without a manual step.
- **Data access:** the Supabase REST and Storage endpoints return permissive CORS headers, so the same read-only publishable key works from the browser. This is what makes the key's public exposure meaningful: row-level security must remain read-only, since anyone can call it.
- **Known gaps:** `flutter_native_splash` is disabled for web, so the browser shows the index background until Flutter's first frame. `url_launcher` ignores `LaunchMode.externalApplication` on web and simply opens a new tab. The generated web icons are still the Flutter defaults.
- **Scope discipline:** do not treat the preview as a second product surface. No analytics, no landing content, and no web-only features get added without a separate decision.

## Revisit when

Update this document when the selected Android stack or a confirmed requirement changes module boundaries, dependencies, data flow, privacy assumptions, or other architectural decisions. Keep the structure proportionate to the actual implementation.
