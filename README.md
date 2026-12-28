# AlNetto 🪙

[![Get it on Google Play](https://img.shields.io/badge/Google_Play-AlNetto_v1.12.0-34A853?logo=google-play&logoColor=white)](https://play.google.com/store/apps/details?id=dev.tommasoscalici.alnetto)
[![Product Page](https://img.shields.io/badge/Website-tommasoscalici.dev-0F172A?logo=google-chrome&logoColor=white)](https://tommasoscalici.dev/apps/alnetto/)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

> **AlNetto** is a privacy-first, local-first Android mobile application designed to track recurring fixed expenses (subscriptions, utility bills, rent, installments) against a monthly budget limit.

All financial data is entered manually and stays on device: no open-banking credentials or third-party financial aggregators are required. The application operates natively in **Guest Mode (offline & privacy-first)**: no account is required, and zero financial data leaves your device. Multi-device cloud synchronization (Cloud Firestore in `europe-west1`) and assistive AI features belong to the upcoming **AlNetto PRO** plan (currently available via an optional, free early-access waitlist using **Google SSO**, with no active billing in `v1.12.0`). Default active cloud services are strictly limited to app integrity verification (Firebase App Check), while stability telemetry (Firebase Crashlytics) and anonymous usage statistics (Firebase Analytics, with Advertising ID permanently stripped) remain disabled by default and strictly opt-in under GDPR.

---

## 🎯 Core Principles

1. **Local-First & Guest Mode by Default**: Fully functional without requiring an account, storing all data in a local SQLite database. Multi-device sync is strictly optional (via Google SSO and Cloud Sync). Manual backup and export are always available in open formats (JSON, CSV, and native Excel `.xlsx`).
2. **Material Design 3 (M3)**: Faithful adherence to Android Material 3 guidelines, leveraging tonal surface levels (`surfaceContainerLowest` to `surfaceContainerHighest`), standard Android components, and the bundled *Plus Jakarta Sans* typeface.
3. **Android Mobile First**: Designed specifically for Android smartphones, while retaining responsive adaptive layout principles across diverse form factors.
4. **Financial Integrity**: Monetary amounts are represented strictly in integer minor units (cents) via dedicated value objects, never as floating-point `double` numbers. Explicit, tested financial half-up rounding and ISO 4217 currencies.
5. **Tool-Enforced Quality**: Pure Dart workspace modular architecture, strict static analysis, exhaustive automated test pyramid, and CI automation. Project rules are enforced by linters, scripts, and pipelines.

---

## 🏗️ Monorepo Architecture

The repository is organized as a **Dart Pub Workspace** with a single deterministic lockfile:

```text
alnetto/
├── pubspec.yaml                  # Root workspace (SDK, shared dev tooling)
├── pubspec.lock                  # Single deterministic lockfile (tracked in git)
├── analysis_options.yaml         # Shared static analysis rules
├── storeship.yaml                # Google Play metadata, assets & release config
├── docs/                         # Formal project engineering documentation
├── tool/                         # Maintenance scripts (quality gates, release build prep, git hooks)
├── apps/
│   └── alnetto/                  # Android Mobile App (presentation, routing & composition root)
└── packages/
    ├── alnetto_domain/           # Pure Dart: entities, value objects, recurrence & budget rules
    ├── alnetto_data/             # Drift SQLite persistence, DTOs & mappers
    ├── alnetto_design_system/    # M3 tokens, semantic themes, UI widgets, preview wrappers
    └── alnetto_lints/            # Custom analyzer plugin enforcing design system rules
```

---

## 🛠️ Tech Stack

- **Target Platform**: Android (Smartphones)
- **Framework & Language**: [Flutter](https://flutter.dev) 3.50.x & [Dart](https://dart.dev) 3.14.x
- **Design System**: Material Design 3, *Plus Jakarta Sans* (locally bundled offline)
- **State Management & DI**: [Riverpod 3](https://riverpod.dev) with code generation (`@riverpod`)
- **Persistence**: [Drift](https://drift.simonbinder.eu) (type-safe SQLite with tested migrations)
- **Navigation & Routing**: [go_router](https://pub.dev/packages/go_router) with typed compile-time routes
- **Infrastructure & Telemetry**: [Firebase](https://firebase.google.com) (App Check, opt-in Crashlytics & anonymous Analytics without `AD_ID`, EU `europe-west1` Firestore & Firebase AI / Gemini API)
- **Static Analysis**: [very_good_analysis](https://pub.dev/packages/very_good_analysis) in strict mode (`strict-casts`, `strict-inference`, `strict-raw-types`)
- **Localization**: Native Flutter ARB localization (`app_it.arb` primary, `app_en.arb` secondary)

---

## 📖 Documentation

Internal engineering documentation is located in [`docs/`](docs/README.md). Architecture rules and guidelines for AI coding agents are defined in [`AGENTS.md`](AGENTS.md), the visual/brand design specification is documented in [`DESIGN.md`](DESIGN.md), and our accessibility commitment and current status are documented in [`ACCESSIBILITY.md`](ACCESSIBILITY.md).

---

## ⚖️ License

Copyright (C) 2026 Tommaso Scalici.

The source code is licensed under the **GNU General Public License v3.0**: see [LICENSE](LICENSE). Anyone distributing modified versions must license them under the same terms and make the source code available.

The *AlNetto* brand name, logo, and app store assets are **not** covered by the GPL and remain proprietary: see [TRADEMARKS.md](TRADEMARKS.md).
