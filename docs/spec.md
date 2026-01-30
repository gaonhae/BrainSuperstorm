# BrainSuperstorm — Implementation Spec

This document defines implementation details not covered in PRD.md or ARCHITECTURE.md.

---

## 1. UI/UX

- **Colors:** Primary — white, Secondary — dark navy. Other design elements to be decided during implementation and refined later.
- **Design System:** Material 3 (`useMaterial3: true`)
- **Home Screen:** Input field and result list coexist on a single screen.
- **Navigation:** `BottomNavigationBar` — MVP includes only 2 tabs: Home and Archive.
- **Loading UI:** Skeleton shimmer
- **Error Messages:** SnackBar
- **App UI Language:** Korean throughout. However, apply an i18n structure to enable future localization.
- **Functionality first.** Visual polish deferred to post-MVP.

---

## 2. Matching Logic

- **Cross-language matching allowed.** No filtering by `language_code`.
- **Past ideas from the same `user_id` are included in results.** However, **the just-submitted idea itself is excluded from results.**
- **If fewer than 5 results exist, show as many as available.** Do not lower the threshold (0.6).
- No result caching — re-match every time.

---

## 3. Linking (Feedback)

- **Toggleable.** Both link and unlink are supported; each toggle is immediately persisted to the DB.
- **No duplicate links.** A `(source_idea_id, target_idea_id)` unique constraint is applied on the `idea_links` table.
- **Post-link UI:**
  - Button state change (visual distinction between linked/unlinked — button color change)
  - Toast message display
- **Already linked ideas:** Display link status by differentiating button color.

---

## 4. Archive

- **Sort order:** Most recent first (MVP). Additional sort options deferred to post-MVP.
- **Display scope:** Only the user's own ideas. Linked ideas from other users are not shown.
- **On idea tap:** Navigate to a new detail screen and re-fetch matching results via the `search-similar` Edge Function.
- **Delete feature:** Supported. Show a **confirmation dialog** before deletion.
- **Delete method:** Soft delete — add a `deleted_at` (nullable timestamp) column to the `ideas` table. Deleted ideas cannot receive new links, but their content remains viewable from previously existing links.
- **Soft-deleted ideas are excluded from matching results.** Apply `deleted_at IS NULL` condition during similarity search.
- **Pagination:** Infinite scroll.

---

## 5. Input Validation

| Rule | Handling |
|------|----------|
| Whitespace-only input | Reject |
| Input containing line breaks | Allow (multiline input supported) |
| Special characters/emoji-only input | Reject |
| Duplicate idea | Reject |

- **Duplicate detection criteria:** Two strings are considered duplicates if they are identical after removing all whitespace and special characters.
- **Duplicate detection scope:** Only compared against ideas submitted in the current session. (Past ideas from Archive are not compared.)
- All validation is performed **client-side (in the app)** — if validation fails, the embedding API is not called.

---

## 6. Security & Abuse Prevention

- **Rate Limiting:** Omitted for MVP.
- **Content Moderation:** Omitted for MVP.

---

## 7. Network & Offline Handling

- **When offline:** Show SnackBar notifying offline status + message: "Only idea recording is available."
- **Offline recording:** Temporarily stored locally (SharedPreferences, etc.). Queue persists across app termination and restart.
- **Sync on reconnection:** Queued ideas are **submitted sequentially in order** (calling Edge Function `process-idea`). No matching results are displayed after sync completes (background sync).
- **API call timeout:** 15 seconds.
- **Edge Function retry:** Up to 3 attempts. If all 3 fail, show SnackBar with error message: `"Failed to search for similar ideas."`.

---

## 8. Environment Configuration & Key Management

- **Injection method:** Inject Supabase URL, Anon Key, etc. at build time via `--dart-define`.
- **Environment separation:** Single environment for MVP. Separate later if needed.

---

## 9. Embedding

- **Dimensions:** Use the default dimensions (1536) of `text-embedding-3-small` as-is.
- **Pre-filtering:** Empty text and meaningless input are blocked client-side — the embedding call is not made at all.

---

## 10. Routing

- **Method:** Navigator 2.0 + `go_router` package.
- **Screen transition animations:** Use Flutter's default animations.

---

## 11. Flutter Project Settings

- **App icon, splash screen, minSdkVersion, target Flutter version:** Omitted or decided as needed for MVP.

---

## 12. Cold Start Seed Data

- **Languages:** Korean + English mix.
- **Content:** 50 Korean proverbs + 50 American (English) proverbs = 100 total.
- **Insertion method:** Must be inserted by calling the **Edge Function (`process-idea`)**. Ensure no embeddings are NULL in the DB.
- **Execution method:** Shell script. Each seed idea is submitted with a randomly generated UUID as `user_id`.

---

## 13. Test Strategy

- Decided during implementation. Default approach is mock injection based on Repository interfaces.

---

## 14. Edge Function Responsibilities

Edge Functions are **split into 2**, with the similarity search query shared via a common Deno module.

### `process-idea` (Idea Submission)
1. Receive text
2. Detect language (`language_code`)
3. Generate OpenAI embedding
4. **DB INSERT** (save idea)
5. **pgvector cosine similarity search** (the just-submitted idea itself is excluded from results)
6. Return matching results as JSON to the app — each result includes the current user's **link status (`is_linked`)**

### `search-similar` (Re-fetch Matches — used by Archive, etc.)
1. Receive existing idea ID + requesting user's `user_id`
2. Fetch the idea's embedding from the DB
3. **pgvector cosine similarity search** (fetch matching results)
4. Return matching results as JSON to the app — each result includes the current user's **link status (`is_linked`)**

### Shared Module (`_shared/`)
- Extract the similarity search query logic into a shared function imported by both Edge Functions.

---

## 15. Result Card Display Information

Each matching result card displays 3 pieces of information:
1. **Idea text** (content)
2. **Created at** (created_at)
3. **Link count** (total number of links the idea has received)

---

## 16. Post-Submission UI Behavior

- After submission, **clear the input field** (text reset).
- When a new idea is submitted, **previous results are preserved.** New results are added above existing results.
- **Separate by section header per submission.** e.g., "Results for my idea: OOO" format to visually separate each submission's results.

---

## 17. pgvector Index

- **Index type:** IVFFlat
- **Target column:** `ideas.embedding` (1536 dimensions)
- **Similarity operator:** Cosine distance (`<=>` operator)
