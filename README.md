# Binge Study

An AI-powered adaptive study companion built with Flutter. Generate practice questions
from your own topics and documents, review them with spaced repetition, follow structured
learning roadmaps, and track your progress with streaks and achievements.

> Course project for **HSE University**
> Author: **Arseniy Arsentyev**, group **DSBA 241**

## Features

- **Study sessions** — AI-generated questions (multiple choice, true/false, written,
  matching, ordering, fill-in-the-blank) with hints and detailed solutions.
- **Spaced repetition** — an SM-2 based review scheduler that resurfaces cards right
  before you would forget them.
- **Exams** — create exams from topics or by uploading PDFs/images; text is extracted and
  used as context for question generation.
- **Roadmaps** — structured, multi-section learning paths with progress tracking.
- **Gamification** — XP, daily challenges, streaks, and tiered achievements.
- **Localization** — available in 10 languages.

## Tech stack

- **Flutter** (Dart) with Material 3
- **Riverpod** for state management and dependency injection
- **go_router** for navigation
- **google_generative_ai** (Gemini) for question and solution generation
- **Freezed** + **json_serializable** for immutable models and serialization
- Clean architecture: `presentation` → `domain` → `data`

## Getting started

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate Freezed / JSON code
dart run build_runner build --delete-conflicting-outputs

# 3. Run (a Gemini API key is required and is NOT bundled in the repo)
flutter run --dart-define=GEMINI_API_KEY=your_api_key_here
```

You can obtain a Gemini API key from [Google AI Studio](https://aistudio.google.com/).

## Project structure

```
lib/
├── core/          # theming, routing, providers, services, utils, localization
├── data/          # data sources (Gemini, local storage) and repositories
├── domain/        # entities, repositories (interfaces), use cases, services
└── presentation/  # pages and widgets
```
