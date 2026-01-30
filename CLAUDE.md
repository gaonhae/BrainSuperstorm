# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Key Documentation

- `docs/PRD.md` — Product requirements, user stories, roadmap
- `docs/ARCHITECTURE.md` — MVVM architecture, directory structure, code conventions, Supabase/Edge Function conventions, git flow
- `docs/spec.md` — Confirmed implementation specs (UI/UX decisions, matching logic, linking behavior, validation rules, network handling, environment config, seed data plan, etc.)

Always consult `docs/spec.md` for implementation details not covered in PRD or ARCHITECTURE.

## Project Overview

BrainSuperstorm is a semantic idea-matching mobile app. Users record anonymous text ideas, which are converted to vector embeddings via OpenAI. The app then recommends semantically similar ideas from other users (top 5 by cosine similarity, threshold ≥ 0.6). Identity is device-based (UUID stored locally, no login). Data is irrecoverable on app reinstall.

## Tech Stack

- **Frontend:** Flutter (Dart), Android-first MVP
- **State Management:** Provider pattern with ChangeNotifier
- **Backend:** Supabase (PostgreSQL + pgvector) with Deno Edge Functions (TypeScript)
- **Embedding:** OpenAI text-embedding-3-small
- **Auth:** Anonymous device ID via `uuid` package, stored in SharedPreferences

## Build & Development Commands

```bash
# Install dependencies
flutter pub get

# Run the app (debug)
flutter run

# Run all tests
flutter test

# Run a single test file
flutter test test/path/to_test.dart

# Analyze/lint
flutter analyze

# Build Android APK
flutter build apk

# Deploy Edge Functions
supabase functions deploy process-idea
```

## Architecture

**Pattern:** MVVM + Repository, feature-first directory structure.

```
lib/
├── main.dart                  # Entry point
├── app.dart                   # MaterialApp setup, Theme, Routing
├── core/                      # Shared utilities
│   ├── config/                # Env vars, Supabase keys
│   ├── constants/             # Colors, Styles, Strings
│   ├── services/              # LocalStorage, UUID, etc.
│   └── utils/                 # Extensions, Validators
├── data/repositories/         # Supabase repository implementations
├── features/                  # Feature modules (home/, archive/, etc.)
│   └── <feature>/
│       ├── models/
│       ├── view_models/       # ChangeNotifier classes
│       ├── views/             # Widgets (pure UI, no logic)
│       └── repository/        # Feature-specific repos (optional)
└── models/                    # Global shared models
```

**Layer separation:**
- **Views** render UI only — no business logic
- **ViewModels** manage state (Loading/Error/Success) and call repositories
- **Repositories** implement Supabase API and Edge Function calls
- **Models** are plain data structures (entities)

## Backend Structure

```
supabase/
├── functions/
│   └── process-idea/          # Language detection + embedding generation
│       └── index.ts
└── config.toml
```

**Edge Function flow:** App → Edge Function (raw text) → detect language + call OpenAI embedding API → return vector + language code as JSON.

**Database tables:** `ideas` (id, user_id, content, embedding, created_at, user_ip, language_code) and `idea_links` (junction table: source_idea_id ↔ target_idea_id). RLS enabled on all tables with policies keyed on `user_id`.

## Code Conventions

- **Files:** `snake_case.dart` — **Classes/Enums:** `PascalCase` — **Variables/Functions:** `camelCase`
- **Constants:** `kPascalCase` (e.g., `kMaxInputLength`)
- **Imports:** Use absolute package imports (`package:brain_superstorm/...`), not relative paths (except within the same feature folder)
- **Async:** Always `async/await`, never `.then()` chaining
- **Types:** Prefer explicit type declarations over `var`
- **Linter:** Strict `flutter_lints` adherence

## Git Conventions

- **Branches:** `main` (deployable), `feature/feature-name`
- **Commits:** `[Type] Description` (e.g., `[Feat] Add text input widget`, `[Fix] Resolve matching timeout`)

## Key Business Rules

- Input: 2–500 characters
- Matching: Top 5 results by cosine similarity; if all < 0.6, show "No similar ideas exist yet. You've come up with a creative idea!"
- Cold start: Preload 100–200 AI-generated seed ideas via DB initialization script
- All Edge Function responses must be JSON with an explicit `error` field on failure
