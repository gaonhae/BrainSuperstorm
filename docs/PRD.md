## **[PRD] Project Name: BrainSuperstorm**

### **1. Product Overview (Conclusion First)**

The goal of this app is **"to solve the isolation of ideas and connect collective intelligence."** When a user records their thoughts in text, AI (using an embedding model) recommends semantically similar anonymous ideas from others, helping to expand thinking. It starts as a Flutter-based Android MVP and actively utilizes the Cluade code for development efficiency.

---

### **2. Core Values & Goals**

*   **Connectivity:** Enabling thoughts to intersect with others' perspectives rather than remaining isolated.
*   **Anonymity:** Providing an environment where users can freely record without fear of judgment.
*   **Simplicity:** A seamless UX where results appear immediately upon recording.
*   **Speed:** A system that operates at very high speeds.

---

### **3. Key Features (User Stories)**

| Feature | Description | Priority |
| :--- | :--- | :--- |
| **Idea Recording** | Users freely input ideas as text. (Voice input excluded from MVP) | P0 (Required) |
| **AI Semantic Analysis** | Converts input ideas into vector embeddings and stores them in the database. | P0 (Required) |
| **Similar Idea Matching** | Extracts 3-5 anonymous ideas with high cosine similarity from the database. | P0 (Required) |
| **Anonymous Feedback** | Simple reactions like 'Helpful' (Linking) on matched ideas. | P1 (Normal) |
| **Idea Archive** | Reviewing my written ideas and the results connected to them. | P1 (Normal) |

---

### **4. Technical Stack (Technical Architecture)**

*   **Frontend:** Flutter (Android priority)
*   **Embedding:** text-embedding-3-small (using OpenAI Embedding model)
*   **Backend & DB:**
    *   **Supabase** (PostgreSQL + pgvector): For user preferences, vector storage, and search.
    *   **Go (Option):** Considered as a backend server if complex logic is required.
*   **Infrastructure:** Code generation and refactoring utilizing Claude code.

---

### **5. User Flow**

1.  **Entry:** Input field appears immediately upon app launch. Fast loading speed under 1 second. Supports text input only.
2.  **Recording:** Click the 'Connect' button after writing an idea.
3.  **Processing:** Edge Function calls OpenAI to quantify the meaning of the sentence (Embedding), and the server searches for similar vectors.
4.  **Discovery:** Anonymous idea cards are displayed in a **List View** with the phrase "Here is someone's idea that resembles your thoughts." If a recommended idea is useful, a system to link it with the existing idea.

---

### **6. Success Metrics**

*   Average daily idea recording count per user.
*   Feedback (linking) rate for matched ideas.
*   Initial user retention rate in the Android Market.

---

### **7. Roadmap**

*   **Phase 1:** Android MVP launch and market validation.
*   **Phase 2:** Expansion to iOS and Web versions.
*   **Phase 3:** Introduction of idea-based anonymous chat (community) features.
*   **Future:** Voice input support.

---

### **8. Detailed Policies & Specs (Detailed Specs)**

*   **Identity Policy (Authentication & Identification)**
    *   **Device ID / Local Storage** based non-login method adopted. (Option A)
    *   **Data Persistence:** Explicitly accept that data is **irrecoverable** if the app is deleted or reinstalled. No backup/restore function in MVP.
    *   Generate a unique ID per device using the `uuid` package and store it locally.

*   **Data Policy (Data Schema)**
    *   **Input Limits:** Minimum 2 characters (including spaces) ~ Maximum 500 characters.
    *   **Main Storage Fields (Ideas):**
        *   `id`: UUID (Primary Key)
        *   `user_id`: Device ID (Index)
        *   `content`: Text Body
        *   `embedding`: Vector (OpenAI Embedding Dimension)
        *   `created_at`: Timestamp
        *   `user_ip`: IP Address (For abuse monitoring)
        *   `language_code`: Language detection code (e.g., 'ko', 'en') - **Detected via Edge Function**.
    *   **Linking Storage (Idea Links):**
        *   **Table:** `idea_links` (Junction Table for archiving and counting)
        *   **Purpose:** To archive connected ideas and calculate 'linking counts'.
        *   `id`: UUID (PK)
        *   `source_idea_id`: UUID (FK to Ideas - The user's current idea)
        *   `target_idea_id`: UUID (FK to Ideas - The matched idea)
        *   `created_at`: Timestamp

*   **Matching Algorithm (Matching Logic)**
    *   **Cold Start Strategy:** Preload 100~200 dummy data items via **DB initialization script** (AI-generated quotes, thoughts, etc.).
    *   **Result Exposure:** Display the top **5** cards based on cosine similarity in a **List View**.
    *   **Exception Handling:** If there are no ideas with a similarity of **0.6** or higher, display the text **"No similar ideas exist yet. You've come up with a creative idea!"** instead of matching results.

*   **AI Configuration (AI Implementation Method)**
    *   **Server-side (Supabase Edge Function):**
        *   Call OpenAI APIs via Edge Function for security (API Key concealment) and maintainability.
        *   **Tasks:** Language Detection (using lightweight library e.g., `languagedetect`) + Embedding Generation.
        *   **Flow:** App -> Edge Function (Text) -> Detect Language & Call OpenAI API (Embedding) -> Edge Function -> App (Vector).





