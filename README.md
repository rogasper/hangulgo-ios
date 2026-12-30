# 한글GO! — iOS Native (`hangulgo-ios`)

Offline-first **FinTech & Backend Korean** learning app built with **SwiftUI**, **SwiftData**, **FSRS-6**, and **AVFoundation** (`ko-KR` multi-voice HVPT). Part of the dual-repo native architecture paired with [`hangulgo-android`](https://github.com/rogasper/hangulgo-android).

## Tech Stack

- **Language & UI:** Swift 6 / SwiftUI (`iOS 17.0+`)
- **Bundle Identifier:** `com.hangulgo.app`
- **Local Persistence:** SwiftData (`VocabCardEntity`, `MasteryMetricEntity`, `DailyTaskEntity`, `UserProfileEntity`)
- **Spaced Repetition:** Local **FSRS-6** scheduler with **Anti-Backlog (`freezeNewCards`)**
- **Audio & HVPT:** `AVSpeechSynthesizer` (`ko-KR`, 4 pitch/rate profiles + `0.65x` slow playback)
- **Project Generation:** [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`project.yml` -> `HangulGO.xcodeproj`)
- **Shared Seed Contract:** `HangulGO/Resources/fintech_korean_seed.json` (`schema_version: "1.0.0"`)

## Project Structure

```text
hangulgo-ios/
├── project.yml
├── HangulGO.xcodeproj/
├── HangulGO/
│   ├── App/
│   │   ├── HangulGOApp.swift                  # @main entry + SwiftData ModelContainer
│   │   ├── AppSessionState.swift              # Active tab, study modal, domain & search state
│   │   ├── MainTabShellView.swift             # Floating Dark Pill Dock + SwiftData actions
│   │   └── SetupVerificationView.swift        # Bundle seed summary helper
│   ├── Core/
│   │   ├── Hangul/HangulEngine.swift          # Unicode 0xAC00 composer/decomposer + lookahead
│   │   ├── FSRS/FSRS6Scheduler.swift          # FSRS-6 scheduler + due queue & freeze filter
│   │   └── TTS/KoreanTTSService.swift         # AVSpeechSynthesizer ko-KR multi-voice wrapper
│   ├── Data/
│   │   ├── Models/SwiftDataModels.swift       # SwiftData @Model schema
│   │   └── Seed/
│   │       ├── SeedModels.swift               # Codable structs for seed contract v1.0.0
│   │       └── SeedRepository.swift           # Idempotent SwiftData seeder
│   ├── DesignSystem/
│   │   ├── Theme.swift                        # Neo-Brutalist palette, sticker modifiers & peekable romanization
│   │   ├── HangulGOIcons.swift                # 20 custom 2px-stroke vector icons (zero emojis)
│   │   └── MascotViews.swift                  # 3 SwiftUI clay Hangul mascots
│   ├── Features/
│   │   ├── Home/BerandaView.swift             # Dashboard, FSRS-6 mission, Freeze toggle, micro-tasks
│   │   ├── Modules/ModulView.swift            # 4 research-backed curriculum modules
│   │   ├── Glossary/GlossaryView.swift        # Searchable FinTech glossary + FSRS-6 deck toggle
│   │   ├── Progress/ProgresView.swift         # Mastery Heatmap (>= 85% auto Buta Latin) & roadmap
│   │   └── Study/
│   │       ├── StudySessionView.swift         # Full-screen active study overlay
│   │       ├── StudyMode1SyllableView.swift   # Syllable builder + sound-shift retrieval quiz
│   │       ├── StudyMode2EarDrillView.swift   # HVPT multi-voice minimal pair ear drill
│   │       ├── StudyMode3SpecDeconstructorView.swift # 3-stage spec fading + inspector panel
│   │       └── StudyMode4DictationView.swift  # Blocked domain dictation + Jamo block assembler
│   └── Resources/
│       ├── Assets.xcassets/
│       └── fintech_korean_seed.json
└── HangulGOTests/
    ├── HangulGOTests.swift
    ├── DesignSystemTests.swift
    ├── HangulEngineTests.swift
    ├── FSRS6SchedulerTests.swift
    └── SeedRepositoryTests.swift
```

## Getting Started

1. **Install XcodeGen** (if not installed):
   ```bash
   brew install xcodegen
   ```
2. **Generate Xcode Project & Run Tests:**
   ```bash
   xcodegen generate
   xcodebuild test \
     -project HangulGO.xcodeproj \
     -scheme HangulGO \
     -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
   ```
   *(If multiple simulators share the same name, pass the explicit simulator `id=<UUID>` from `xcrun simctl list devices available`.)*
3. **Sync Shared Seed JSON** (after editing `../shared-design/fintech_korean_seed.json`):
   ```bash
   ../shared-design/sync-seed.sh
   ```

## Implementation Roadmap

- [x] **Phase 1:** XcodeGen project setup (`com.hangulgo.app`), shared seed contract v1.0.0, bundle smoke test.
- [x] **Phase 2 — Step 2.1:** Core engines (`HangulEngine`, `FSRS6Scheduler`, `KoreanTTSService`), SwiftData schema & idempotent `SeedRepository`, unit tests.
- [x] **Phase 2 — Step 2.2:** Neo-Brutalist Design System (Acid Volt Lime `#D9F93D` + Onyx `#1C1D21`), custom 2px-stroke vector icon set (zero emojis), SwiftUI clay mascots.
- [x] **Phase 2 — Step 2.3:** Floating Dark Pill Dock shell + 4 main tabs (`Beranda`, `Modul`, `Glossary`, `Progres` with Mastery Heatmap & auto No-Romanization >= 85%).
- [x] **Phase 2 — Step 2.4:** Active Study Session overlay (Syllable & Batchim Builder, HVPT Ear Drill, 3-Stage Spec Fading, Blocked Domain Dictation).
- [x] **Phase 3 — Step 3.1:** Interactive FSRS-6 flashcard review session (`FSRSReviewSessionView`) with live interval previews.
- [x] **Phase 3 — Step 3.2:** WidgetKit Home & Lock Screen widget (`HangulGOWidget`) synced via App Group (`group.com.rogas.hangulgo.app`) with deep links (`hangulgo://fsrs-review`).
- [x] **Phase 3 — Step 3.3:** Expanded FinTech seed content (30 cards, 5 specs, 6 sound shifts, 6 HVPT drills, 10 dictation items) & custom term / spec importer with live Lexical Coverage meter in Glossary.
