# halmg-keln-app

Dual-platform language trainer prototype for **Kalmyk (Oirat)**:
- **Web (GitHub Pages):** lexicon search, vowel harmony filter, draft 9-case inflection, SRS flashcards, RU/EN UI toggle.
- **Mobile (`mobile_flutter/`):** Flutter Clean Architecture prototype (`Presentation / Domain / Data`) with `flutter_bloc`, `AppResult` error handling, offline JSON corpus loading, and unit tests.

## Demo
- Live Web Prototype: [https://badmuchi.github.io/halmg-keln-app/](https://badmuchi.github.io/halmg-keln-app/)

## Quick Check (Mobile)
    cd mobile_flutter
    flutter pub get
    dart analyze
    flutter test
    flutter run
