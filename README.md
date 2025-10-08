# Random Image (Flutter) — Clean Architecture, Feature‑First

Single‑screen app that fetches a random image from the API and displays it centered as a square. The background color smoothly adapts to the image’s dominant color. A button loads another image. The implementation is deliberately **senior‑grade** and demonstrates **Clean Architecture**, **SOLID**, explicit error handling, and testability.

## Demo 🎥

<p align="center">
  <a href="https://github.com/GianlucaP17/Random-Image/blob/main/Simulator%20Screen%20Recording%20-%20iPhone%2016%20Pro%20-%202025-10-08%20at%2015.44.43.mov">
    <img src="https://github.com/GianlucaP17/Random-Image/blob/main/preview.png" width="300" alt="App demo video">
  </a>
</p>

---

## TL;DR — Running It

### Prereqs

- Flutter (stable, 3.x or newer)
- Dart SDK that ships with Flutter

### Install & Run

```bash
flutter pub get
flutter run
```

### Run tests

```bash
flutter test
```

> API base URL is defined in **`lib/core/http/dio_client.dart`** inside `buildDioClient()`. The project calls `GET /image/` on `https://november7-730026606190.europe-west1.run.app` and expects `{ "url": "https://images.unsplash.com/..." }`. See the Swagger docs: https://november7-730026606190.europe-west1.run.app/docs#/default/get_random_image_image__get

---

## What’s Inside

- **Clean Architecture (feature‑first)** distilled into a tiny demo
- **Presentation**: Riverpod (AsyncNotifier), a single page, animated background, top overlays for loading/error
- **Domain**: pure use case (`GetRandomImage`), entities (`ImageUrl`), repository interface (`ImageRepository`)
- **Data**: `RandomImageRemoteDataSource` + `RandomImageApi` (Dio), DTO → Entity mapping (`RandomImageMapper`)
- **Explicit error modeling**: `Result<T>` + `Failure` hierarchy (`NetworkFailure`, `ServerFailure`, `ParsingFailure`, `UnknownFailure`)
- **Cross‑cutting services**: `TopOverlayService` (toast‑like banners), `ColorExtractor` (palette extraction)
- **Polish**: cached image with fade‑in, animated background, responsive square, accessibility hints
- **Tests**: core (`Result`), error mapping, data source & repository, controller, page overlays

> The codebase follows the split shown below; each layer lives in its own folder to keep responsibilities isolated and testable.

---

## Screens & UX

- One screen (`RandomImagePage`)
- Square image, centered and responsive
- **Fade‑in** for image load
- Background color **animates** to the image’s dominant color
- **“Another”** button triggers a new fetch
- **Top overlay** (toast) for loading and errors, with a minimal dwell time to avoid flicker
- Accessibility: button semantics, clear error copy, system light/dark

---

## Architecture (Senior Rationale)

### Layering (feature‑first)

```
App (bootstrap, DI, theme)
└── Features
    └── RandomImage
        ├─ Presentation (page, controller/state, overlays)
        ├─ Domain (use case, entity, repository interface)
        └─ Data (remote data source, API client, DTO/mapper)
```

Each box maps 1‑to‑1 to the folders/files listed in **Project Structure**.

### Dependency Flow

- **Presentation → Domain**: `RandomImageController` depends on `GetRandomImage` (use case) and `ColorExtractor` (service abstraction).
- **Domain → Data (inversion)**: `ImageRepository` is an **interface**; `ImageRepositoryImpl` depends on `RandomImageRemoteDataSource` (another interface) — not on Dio. This is **DIP** and enables testability.
- **Error handling**: domain boundaries return `Result<T>` with typed `Failure`s instead of throwing. UIs can decide how to render errors and alternatives (retry, fallback to cache, etc.).

### Key Decisions

- **Riverpod** for **state + DI**
  - Pros: unified DI & state, excellent test overrides, low boilerplate
  - Cons: requires familiarity with providers
  - Alternatives: BLoC/Cubit (+ get_it) — also solid; chosen Riverpod to reduce indirection and ease testing
- **Dio** for networking
  - Pros: interceptors, cancel tokens, timeouts, fine‑grained error types
  - Alternatives: `http` (simpler, fewer features), Retrofit codegen over Dio (less manual code, more templates)
- **Explicit `Result<T>`** vs exceptions across layers
  - Pros: total control on error surfaces, predictable call sites, better tests
  - Cons: some verbosity; mitigated with `fold`, `map`, `flatMap`, `getOrElse`
- **Palette extraction service** (`ColorExtractor`)
  - Pros: isolates image processing; easy to mock; replaceable algorithm
  - Implementation note: uses `ResizeImage(CachedNetworkImageProvider(...), width/height: 256)` to avoid server‑side transforms that can 404 on Unsplash.
- **Top overlays** via `OverlayEntry`
  - Pros: no layout shift (unlike MaterialBanner), control over dwell time and replacement
  - Cons: small custom code; encapsulated in `TopOverlayService`

---

## Project Structure

**Structure**

```
lib/
  app/
    main.dart
    app.dart
    theme/theme.dart
    di/providers.dart
  core/
    errors/failure.dart
    result/result.dart
    http/dio_client.dart
  features/random_image/
    domain/
      entities/image_url.dart
      repositories/image_repository.dart
      usecases/get_random_image.dart
      services/color_extractor.dart
    data/
      remote/api/random_image_api.dart
      datasources/random_image_remote_ds.dart
      dto/random_image_dto.dart
      mapper/random_image_mapper.dart
      repositories/image_repository_impl.dart
      services/unsplash_color_extractor.dart
    presentation/
      pages/random_image_page.dart
      state/random_image_controller.dart
      widgets/overlays.dart
      widgets/image_square.dart
```

This keeps **SRP** clean and enables package extraction later (e.g., `packages/core`, `packages/features/random_image`).

---

## Configuration

- **API base URL**: `buildDioClient()` → `BaseOptions.baseUrl`
- **Timeouts**: `connectTimeout` / `receiveTimeout` / `sendTimeout` in `buildDioClient()`
- **Logging**: `LogInterceptor(error: true)` minimal by default; extend as needed
- **Error mapping**: centralized in `mapDioError(DioException)`

> Mobile clients don’t care about CORS (it’s a browser concern), but the API enables it anyway.

---

## Testing Strategy

### Unit tests

- **Core**: `Result<T>` helpers (`fold` / `map` / `flatMap` / `getOrElse`)
- **Error mapping**: `mapDioError` → `Failure` types (timeouts, 404 vs 500, cancel)
- **Data**: `RandomImageRemoteDataSourceImpl` delegates to `RandomImageApi`
- **Repository**:
  - success: DTO → Entity mapping
  - errors: `DioException` → mapped `Failure`, `FormatException` → `ParsingFailure`
- **Controller**: `RandomImageController` builds → loading → success/error; `refresh()` path

### Widget tests

- Page wiring (no network): provider overrides, loading state, “Another” tap triggers overlay service (fake service to assert calls), error overlay on failure

Run all tests:

```bash
flutter test
```

---

## Performance & Reliability Notes

- **Image caching**: `CachedNetworkImage` caches remote images; fade‑in for polish
- **Dominant color**: decode resized image in memory (256×256) for palette → avoids network transforms and jank
- **Overlays**: dwell time (min 500–900 ms) to avoid flicker; instant replacement on state change
- **Error handling**: domain returns typed `Failure`; UI decides how to recover (retry, keep previous image)

Potential next steps:

- Add **CancelToken** per fetch in the repository to cancel in‑flight requests on rapid taps
- Deduplicate concurrent fetches, debounce taps
- Set `memCacheWidth/Height` in `CachedNetworkImage` based on layout size

---

## Alternatives & Trade‑offs

- **State mgmt**: BLoC/Cubit

  - Stream‑first, widely adopted, great tooling  
    – Additional boilerplate, DI often added via `get_it`  
    → Chosen **Riverpod** to unify DI and state, and for provider overrides in tests

- **DI**: `get_it` (+ `injectable`)

  - Familiar, invisible in widgets  
    – Two parallel graphs (state mgmt + DI)  
    → Chosen **Riverpod only** (one graph, one mental model)

- **Networking**: Retrofit (codegen) over Dio

  - Typed APIs, less manual code  
    – Build‑runner loop, heavier setup for a tiny demo  
    → Chosen **hand‑rolled Dio** for compactness; would switch to Retrofit/OpenAPI for larger codebases

- **Modeling**: `freezed` + `json_serializable`

  - Immutability, `copyWith`, deep equality, safer DTOs  
    – Codegen overhead for small sample  
    → Chosen **manual DTO** here; would adopt `freezed` in production

- **Feedback UI**: MaterialBanner vs SnackBar vs Overlay
  - Banner pushes layout and is accessible by default
  - SnackBar sits at bottom; may clash with gesture areas  
    → Chosen **Overlay** to avoid layout shift and to control timing/stacking

---

## Roadmap / How I’d Scale This

- **Multi‑feature app**: extract each feature into its own package (`packages/features/...`), shared `core` package (errors, result, http, analytics)
- **Offline‑first**: introduce `LocalDataSource` (Isar/Hive), repository orchestrates **Remote/Local/Sync** and returns last‑known good on failures
- **Resilience**: retry with backoff, circuit‑breaker, connectivity awareness, request coalescing
- **Observability**: structured logging, Crashlytics/Sentry, analytics events (screen views, errors, retries)
- **Security**: TLS pinning, allow‑list for hosts, secrets via env/flavors (Dev/Staging/Prod)
- **UX**: prefetch next image, shimmer placeholders, motion reduced for accessibility, dynamic color on Android 12+
- **Testing**: golden tests for the image card, integration tests with a fake server (Dio adapter), performance tests (frame timing)
- **Tooling/CI**: strong lints, formatting, coverage gates, GitHub Actions/Codemagic, fastlane store automation

---

## Thank you
