from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, List
import sqlite3
import asyncio
from datetime import datetime
from contextlib import contextmanager

app = FastAPI(title="Flodo Task Manager API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

DB_PATH = "tasks.db"

# ── DB helpers ────────────────────────────────────────────────────────────────

@contextmanager
def get_db():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    try:
        yield conn
        conn.commit()
    finally:
        conn.close()


def init_db():
    with get_db() as conn:
        conn.execute("""
            CREATE TABLE IF NOT EXISTS tasks (
                id          INTEGER PRIMARY KEY AUTOINCREMENT,
                title       TEXT    NOT NULL,
                description TEXT    NOT NULL DEFAULT '',
                due_date    TEXT    NOT NULL,
                status      TEXT    NOT NULL DEFAULT 'To-Do',
                blocked_by  INTEGER REFERENCES tasks(id) ON DELETE SET NULL,
                sort_order  INTEGER NOT NULL DEFAULT 0,
                created_at  TEXT    NOT NULL DEFAULT (datetime('now')),
                updated_at  TEXT    NOT NULL DEFAULT (datetime('now'))
            )
        """)


init_db()

# ── Schemas ───────────────────────────────────────────────────────────────────

class TaskCreate(BaseModel):
    title: str
    description: str = ""
    due_date: str          # ISO date string  e.g. "2025-07-20"
    status: str = "To-Do"  # "To-Do" | "In Progress" | "Done"
    blocked_by: Optional[int] = None


class TaskUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    due_date: Optional[str] = None
    status: Optional[str] = None
    blocked_by: Optional[int] = None


class TaskResponse(BaseModel):
    id: int
    title: str
    description: str
    due_date: str
    status: str
    blocked_by: Optional[int]
    sort_order: int
    created_at: str
    updated_at: str
    is_blocked: bool         # convenience flag: blocker exists AND not Done


def row_to_task(row: sqlite3.Row, blocker_done: bool = True) -> dict:
    d = dict(row)
    d["is_blocked"] = (d["blocked_by"] is not None) and (not blocker_done)
    return d


def get_blocker_done(conn, blocked_by_id: Optional[int]) -> bool:
    if blocked_by_id is None:
        return True
    row = conn.execute("SELECT status FROM tasks WHERE id = ?", (blocked_by_id,)).fetchone()
    if row is None:
        return True
    return row["status"] == "Done"

# ── Routes ────────────────────────────────────────────────────────────────────

@app.get("/tasks", response_model=List[dict])
async def list_tasks(
    search: Optional[str] = Query(None),
    status: Optional[str] = Query(None),
):
    with get_db() as conn:
        query = "SELECT * FROM tasks WHERE 1=1"
        params: list = []

        if search:
            query += " AND title LIKE ?"
            params.append(f"%{search}%")

        if status and status != "All":
            query += " AND status = ?"
            params.append(status)

        query += " ORDER BY sort_order ASC, id ASC"
        rows = conn.execute(query, params).fetchall()

        tasks = []
        for row in rows:
            blocker_done = get_blocker_done(conn, row["blocked_by"])
            tasks.append(row_to_task(row, blocker_done))
        return tasks


@app.get("/tasks/{task_id}", response_model=dict)
async def get_task(task_id: int):
    with get_db() as conn:
        row = conn.execute("SELECT * FROM tasks WHERE id = ?", (task_id,)).fetchone()
        if not row:
            raise HTTPException(status_code=404, detail="Task not found")
        blocker_done = get_blocker_done(conn, row["blocked_by"])
        return row_to_task(row, blocker_done)


@app.post("/tasks", response_model=dict, status_code=201)
async def create_task(task: TaskCreate):
    # Validate status
    valid_statuses = {"To-Do", "In Progress", "Done"}
    if task.status not in valid_statuses:
        raise HTTPException(status_code=422, detail=f"status must be one of {valid_statuses}")

    # Validate blocked_by exists
    if task.blocked_by is not None:
        with get_db() as conn:
            exists = conn.execute("SELECT id FROM tasks WHERE id = ?", (task.blocked_by,)).fetchone()
            if not exists:
                raise HTTPException(status_code=422, detail="blocked_by task not found")

    # Simulate 2-second backend delay (as per assignment)
    await asyncio.sleep(2)

    now = datetime.utcnow().isoformat()
    with get_db() as conn:
        max_order = conn.execute("SELECT COALESCE(MAX(sort_order),0) FROM tasks").fetchone()[0]
        cur = conn.execute(
            """INSERT INTO tasks (title, description, due_date, status, blocked_by, sort_order, created_at, updated_at)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?)""",
            (task.title, task.description, task.due_date, task.status,
             task.blocked_by, max_order + 1, now, now),
        )
        task_id = cur.lastrowid
        row = conn.execute("SELECT * FROM tasks WHERE id = ?", (task_id,)).fetchone()
        blocker_done = get_blocker_done(conn, row["blocked_by"])
        return row_to_task(row, blocker_done)


@app.patch("/tasks/{task_id}", response_model=dict)
async def update_task(task_id: int, task: TaskUpdate):
    with get_db() as conn:
        existing = conn.execute("SELECT * FROM tasks WHERE id = ?", (task_id,)).fetchone()
        if not existing:
            raise HTTPException(status_code=404, detail="Task not found")

    # Simulate 2-second backend delay (as per assignment)
    await asyncio.sleep(2)

    fields, params = [], []
    if task.title is not None:
        fields.append("title = ?"); params.append(task.title)
    if task.description is not None:
        fields.append("description = ?"); params.append(task.description)
    if task.due_date is not None:
        fields.append("due_date = ?"); params.append(task.due_date)
    if task.status is not None:
        valid_statuses = {"To-Do", "In Progress", "Done"}
        if task.status not in valid_statuses:
            raise HTTPException(status_code=422, detail=f"status must be one of {valid_statuses}")
        fields.append("status = ?"); params.append(task.status)
    if task.blocked_by is not None:
        fields.append("blocked_by = ?"); params.append(task.blocked_by)
    elif task.blocked_by is None and "blocked_by" in task.model_fields_set:
        fields.append("blocked_by = ?"); params.append(None)

    if not fields:
        with get_db() as conn:
            row = conn.execute("SELECT * FROM tasks WHERE id = ?", (task_id,)).fetchone()
            blocker_done = get_blocker_done(conn, row["blocked_by"])
            return row_to_task(row, blocker_done)

    fields.append("updated_at = ?")
    params.append(datetime.utcnow().isoformat())
    params.append(task_id)

    with get_db() as conn:
        conn.execute(f"UPDATE tasks SET {', '.join(fields)} WHERE id = ?", params)
        row = conn.execute("SELECT * FROM tasks WHERE id = ?", (task_id,)).fetchone()
        blocker_done = get_blocker_done(conn, row["blocked_by"])
        return row_to_task(row, blocker_done)


@app.delete("/tasks/{task_id}", status_code=204)
async def delete_task(task_id: int):
    with get_db() as conn:
        existing = conn.execute("SELECT id FROM tasks WHERE id = ?", (task_id,)).fetchone()
        if not existing:
            raise HTTPException(status_code=404, detail="Task not found")
        # Remove this task as a blocker from other tasks
        conn.execute("UPDATE tasks SET blocked_by = NULL WHERE blocked_by = ?", (task_id,))
        conn.execute("DELETE FROM tasks WHERE id = ?", (task_id,))


@app.patch("/tasks/{task_id}/reorder")
async def reorder_task(task_id: int, new_order: int = Query(...)):
    with get_db() as conn:
        existing = conn.execute("SELECT id FROM tasks WHERE id = ?", (task_id,)).fetchone()
        if not existing:
            raise HTTPException(status_code=404, detail="Task not found")
        conn.execute("UPDATE tasks SET sort_order = ? WHERE id = ?", (new_order, task_id))
    return {"ok": True}


@app.get("/health")
async def health():
    return {"status": "ok"}
