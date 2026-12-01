# News App (Flutter · Clean Architecture · GNews)

Top headlines by category (India, English), search, saved articles stored locally in SQLite, and a System / Light / Dark theme switch, using the free [GNews API](https://gnews.io).

## Run

1. Get a free key at https://gnews.io (100 requests/day).
2. Run:

```bash
flutter run --dart-define=GNEWS_API_KEY=your_key
```

The key is injected at build time and never committed. Change country or language in `lib/core/config/api_config.dart`.

## Structure

```
lib/
├── core/                  config, errors (exceptions → failures), Result type, Dio
├── features/news/
│   ├── domain/            entities, repository contract, use cases   (pure Dart)
│   ├── data/              GNews models + remote source, SQLite saved-articles source, repository impls
│   └── presentation/      blocs with events (flutter_bloc + bloc_concurrency), pages, widgets
├── injection_container.dart   get_it wiring
└── main.dart
```

Dependencies point inward: presentation → domain ← data.

## Test

```bash
flutter test
```
