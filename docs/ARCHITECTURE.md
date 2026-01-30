# BrainSuperstorm Architecture & Conventions

## 1. Architectural Pattern
This project adopts the **MVVM (Model - View - ViewModel) pattern** and the **Repository pattern** to ensure maintainability and scalability.
We adhere to the guidelines in `flutter.md` to separate concerns.

### **Layers**
1.  **Presentation Layer (UI):**
    *   **View (Widgets):** Responsible only for UI rendering. Contains no logic.
    *   **ViewModel (Provider/Controller):** Manages the state of the View and executes business logic. Calls Repositories to fetch data.
2.  **Domain Layer (Business Logic):**
    *   **Model:** Data structure definitions (Entities).
    *   **Repository Interface:** Defines the contract for communication with data sources (DB, API).
3.  **Data Layer (Data Access):**
    *   **Repository Implementation:** Implements actual calls to Supabase API and Edge Functions.
    *   **Data Source:** Access to local storage (SharedPreferences) and remote DB (Supabase).

---

## 2. Directory Structure
We follow the **Feature-first** approach, structuring folders by feature.

```text
lib/
├── main.dart                  # App Entry Point
├── app.dart                   # MaterialApp setup, Theme, Routing
├── core/                      # Utilities shared across the project
│   ├── config/                # Environment configuration (Env vars, Supabase keys)
│   ├── constants/             # Constants (Colors, Styles, Strings)
│   ├── services/              # External services (LocalStorage, UUID, etc.)
│   └── utils/                 # Shared functions (Extension methods, Validators)
├── data/                      # Global data handling (Common Repositories, etc.)
│   └── repositories/          # Supabase implementations
├── features/                  # Modules by feature
│   ├── home/                  # Main Home (Input and Result List)
│   │   ├── models/            # Idea Model
│   │   ├── view_models/       # HomeViewModel (State Management)
│   │   ├── views/             # HomeScreen, ResultCardWidget
│   │   └── repository/        # Feature-specific Repository (Optional)
│   └── archive/               # Archive feature
│       ├── view_models/
│       └── views/
└── models/                    # Globally used common models (User, Idea, etc.)
```

---

## 3. Code Conventions

### **Naming Rules**
*   **Classes/Enums:** `PascalCase` (e.g., `IdeaRepository`)
*   **Variables/Functions:** `camelCase` (e.g., `fetchIdeas`, `userId`)
*   **Files:** `snake_case` (e.g., `home_screen.dart`, `idea_model.dart`)
*   **Constants:** `kPascalCase` (e.g., `kMaxInputLength`) *(`flutter.md` style)* or `lowerCamelCase`

### **Coding Style**
*   **Imports:** Avoid relative paths (like `../../core/`) except within the same feature folder. Prefer **Package Absolute Imports** (e.g., `package:brain_superstorm/...`).
*   **Async/Await:** Mandatory use of `async/await` syntax instead of `.then()` chaining.
*   **Types:** Prefer explicit type declarations over type inference (`var`), especially for function return types.
*   **Linter:** Strictly adhere to the rules of the `flutter_lints` package.

---

## 4. State Management
*   **Provider Pattern:** Manage state using `ChangeNotifier` and handle dependency injection (DI) and state subscription via the `Provider` package.
*   **State Separation:** Clearly separate UI states (Loading, Error, Success) so that the View reacts accordingly.

---

## 5. Supabase & Backend Conventions

### **Database (PostgreSQL)**
*   **Table Names:** `snake_case` (e.g., `ideas`, `idea_links`)
*   **Columns:** `snake_case` (e.g., `user_id`, `created_at`)
*   **RLS (Row Level Security):** Enable RLS on all tables and establish policies based on `user_id` (Device ID) for `anon` key access.

### **Edge Functions**
*   **Runtime:** Deno (TypeScript)
*   **Structure:**
    ```text
    supabase/
    ├── functions/
    │   └── process-idea/      # Integrated function for Embedding generation and Language detection
    │       ├── index.ts       # Main logic
    │       └── ...
    └── config.toml
    ```
*   **Response:** Always respond in JSON format and include a clear `error` field in case of errors.

---

## 6. Git Flow
*   **Main Branch:** `main` (Maintains deployable state)
*   **Feature Branch:** `feature/feature-name` (PR and Merge to main after work)
*   **Commit Message:** [Type] Description (e.g., `[Feat] Add text input widget`, `[Fix] Resolve matching timeout`)