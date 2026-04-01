# Flodo Task Manager

A full-stack task management application built with Flutter (frontend) and FastAPI + SQLite (backend).

---

## Track & Stretch Goal

- **Track A – Full-Stack Builder**: Flutter + Python FastAPI + SQLite
- **Stretch Goal**: Debounced Autocomplete Search with inline match highlighting

---

## Project Structure

```
flodo_task_app/
├── backend/             # Python FastAPI server
│   ├── main.py
│   └── requirements.txt
└── flutter_app/         # Flutter application
    ├── lib/
    │   ├── main.dart
    │   ├── models/       task.dart
    │   ├── services/     api_service.dart, draft_service.dart
    │   ├── providers/    task_provider.dart
    │   ├── screens/      task_list_screen.dart, task_form_screen.dart
    │   ├── widgets/      task_card.dart
    │   └── theme/        app_theme.dart
    └── pubspec.yaml
```

---

## Prerequisites

| Tool | Version |
|------|---------|
| Python | 3.10+ |
| Flutter | 3.22+ (stable) |
| Dart | 3.3+ |

---

## Setup & Running

### 1. Backend

```bash
cd backend
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

The API will be available at `http://localhost:8000`.  
Interactive docs: `http://localhost:8000/docs`

> **SQLite database** (`tasks.db`) is created automatically on first run — no setup needed.

---

### 2. Flutter App

**Note:** If you want to skip setting up the Android SDK, you can test drive the app directly on the web!

```bash
cd flutter_app
flutter pub get
flutter run -d chrome  # Or just `flutter run` and select a target device
```

> **Troubleshooting Android:** If you see "No Android SDK found" or red IDE errors in `build.gradle.kts`, ensure you have your Android SDK properly configured. You can fix this by running `flutter config --android-sdk <path-to-sdk>`. This is entirely optional if you are only running on the web!

#### Device / Base URL

The base URL is configured in `lib/services/api_service.dart`:

| Target | URL |
|--------|-----|
| Android Emulator | `http://10.0.2.2:8000` |
| iOS Simulator / Web | `http://localhost:8000` ← default |
| Physical device | `http://<your-machine-LAN-IP>:8000` |

Change `_baseUrl` in `api_service.dart` to match your target.

---

## Features

### Core (All Required Features)

| Feature | Implementation |
|---------|---------------|
| Task data model | 5 fields: Title, Description, Due Date, Status, Blocked By |
| CRUD | Create / Read / Update / Delete via REST API |
| Blocked By logic | Server computes `is_blocked`; card is greyed out + locked |
| Drafts | `SharedPreferences` persists the creation form on background/swipe-back |
| Search | Text input on main screen, server-side `LIKE` query |
| Status filter | Popup menu filtering by status (`All` / `To-Do` / `In Progress` / `Done`) |
| 2-second delay | `asyncio.sleep(2)` on POST/PATCH; UI shows spinner, Save button disabled |

### Stretch Goal — Debounced Autocomplete Search

- **300 ms debounce**: `Timer(Duration(milliseconds: 300), ...)` prevents API calls on every keystroke
- **Match highlighting**: `_HighlightText` widget renders a `RichText` with `backgroundColor: Colors.amber.shade200` on matched substrings
- **Server-side**: FastAPI uses `LIKE %query%` for full-text title matching

---

## Technical Decisions I'm Proud Of

### 1. `is_blocked` computed on the server

Instead of sending all task data to the client and computing blocking relationships there, the server evaluates whether each task's blocker is `Done` and attaches a boolean `is_blocked` field. This keeps the Flutter widget stateless and simple — it just reads a flag.

### 2. Draft persistence with `WidgetsBindingObserver`

The form screen implements `WidgetsBindingObserver` and calls `_saveDraft()` when `AppLifecycleState.paused` fires. This covers the "accidentally swipes back" case (handled by `TextEditingController` listeners) *and* the "minimizes the app" case (handled by the observer), ensuring no text is ever lost.

### 3. Riverpod `AsyncNotifier` for reactive state

Using `AsyncNotifier` means the task list, its loading state, and its error state are all expressed in one place. Any screen watching `taskListProvider` automatically rebuilds on changes — no manual `setState` needed outside the notifier.

---

## API Reference

| Method | Path | Description |
|--------|------|-------------|
| GET | `/tasks` | List tasks (supports `?search=` and `?status=` query params) |
| GET | `/tasks/{id}` | Get single task |
| POST | `/tasks` | Create task (2 s delay) |
| PATCH | `/tasks/{id}` | Update task (2 s delay) |
| DELETE | `/tasks/{id}` | Delete task |
| GET | `/health` | Health check |

---

## AI Usage Report

### Most Helpful Prompts

1. **"Write a FastAPI route that computes `is_blocked` for each task by joining against the blocker row and returning a boolean field alongside the task data."**  
   → Produced the `get_blocker_done()` helper and the enrichment logic inside `list_tasks` in one shot.

2. **"Write a Flutter `RichText` widget that highlights all occurrences of a search query inside a task title string, case-insensitively, with an amber background."**  
   → Generated `_HighlightText` almost verbatim; only minor tweaks were needed for overflow handling.

3. **"How do I persist a Flutter form's state when the user backgrounds the app AND when they swipe back?"**  
   → Explained the combination of `TextEditingController` listeners (swipe-back) and `WidgetsBindingObserver` (background) — a subtlety I wouldn't have connected on my own.

### AI Hallucination — Fixed

**Problem**: Claude initially suggested using `riverpod_generator` annotations (`@riverpod`) on the `TaskListNotifier` and running `build_runner`. The generated code had a naming collision (`taskListProvider` vs `$TaskListProvider`) that caused a compile error.

**Fix**: Removed the code-gen annotations entirely and wrote the `AsyncNotifierProvider` manually. Manual declaration is cleaner for a project this size and avoids the extra build step.

---

## Demo Video

[Watch the 1-Minute Demo Video](https://drive.google.com/file/d/10YpJnQLCidSQi5tihTCnQ6toc0uVCpUf/view?usp=sharing)

*(Note to reviewer: Google Drive's web player compresses the streaming preview. If the video looks blurry in the browser, please click the "Download" icon in the top right to view the original high-quality file!)*

---

## Submission

Submitted by: Harshith Nama
Deadline track: Track A
