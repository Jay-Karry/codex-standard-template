#!/usr/bin/env python3
"""Codex Session Manager - List, filter, and delete Codex sessions."""

import json
import os
import glob
import sys
import datetime
import sqlite3


CODEX_DIR = r"C:\Users\Administrator\.codex"
STATE_DB = os.path.join(CODEX_DIR, "state_5.sqlite")
SESSIONS_DIR = os.path.join(CODEX_DIR, "sessions")
ARCHIVED_DIR = os.path.join(CODEX_DIR, "archived_sessions")


def ts_to_iso(val):
    if not val or val == 0:
        return ""
    if val > 1000000000000:
        dt = datetime.datetime.fromtimestamp(val / 1000.0, tz=datetime.timezone.utc)
    else:
        dt = datetime.datetime.fromtimestamp(val, tz=datetime.timezone.utc)
    return dt.isoformat()


def load_threads_from_db():
    threads = []
    if not os.path.exists(STATE_DB):
        return threads
    conn = sqlite3.connect(STATE_DB)
    c = conn.cursor()
    c.execute("SELECT id, title, created_at, updated_at, source, model_provider, cwd, sandbox_policy, approval_mode, archived FROM threads ORDER BY updated_at DESC")
    rows = c.fetchall()
    for row in rows:
        tid = row[0]
        title = row[1] or ""
        created_at = row[2]
        updated_at = row[3]
        source = row[4]
        provider = row[5]
        cwd = row[6] or ""
        sandbox = row[7]
        approval = row[8]
        archived = row[9]
        threads.append({
            "id": tid,
            "title": title,
            "created_at": ts_to_iso(created_at),
            "updated_at": ts_to_iso(updated_at),
            "source": source,
            "provider": provider,
            "cwd": cwd,
            "sandbox_policy": sandbox,
            "approval_mode": approval,
            "archived": bool(archived),
            "created_at_raw": created_at,
            "updated_at_raw": updated_at
        })
    conn.close()
    return threads


def find_session_file(session_id):
    candidates = []
    for root, dirs, files in os.walk(SESSIONS_DIR):
        for fn in files:
            if session_id in fn:
                candidates.append(os.path.join(root, fn))
    if not candidates:
        candidates = glob.glob(os.path.join(ARCHIVED_DIR, "*" + session_id + "*.jsonl"))
    return candidates


def delete_session(session_id):
    files = find_session_file(session_id)
    deleted = 0
    for fp in files:
        if os.path.exists(fp):
            os.remove(fp)
            deleted += 1
            print("Deleted file: " + fp)
    if os.path.exists(STATE_DB):
        conn = sqlite3.connect(STATE_DB)
        c = conn.cursor()
        c.execute("DELETE FROM threads WHERE id=?", (session_id,))
        c.execute("DELETE FROM thread_dynamic_tools WHERE thread_id=?", (session_id,))
        conn.commit()
        conn.close()
    return deleted


def delete_by_date_cutoff(cutoff_date_str):
    threads = load_threads_from_db()
    cutoff = datetime.datetime.fromisoformat(cutoff_date_str)
    deleted_ids = []
    for t in threads:
        updated_raw = t.get("updated_at_raw", 0)
        if updated_raw and updated_raw > 1000000000000:
            t_dt = datetime.datetime.fromtimestamp(updated_raw / 1000.0, tz=datetime.timezone.utc).replace(tzinfo=None)
        else:
            t_dt = datetime.datetime.fromtimestamp(updated_raw, tz=datetime.timezone.utc).replace(tzinfo=None)
        if t_dt < cutoff:
            deleted_ids.append(t["id"])
    for sid in deleted_ids:
        delete_session(sid)
    return deleted_ids


def list_threads(filter_date=None):
    threads = load_threads_from_db()
    if filter_date:
        threads = [t for t in threads if t.get("updated_at", "")[:10] >= filter_date]
    total = len(threads)
    print("Total threads: " + str(total))
    print()
    header = "{:>4}  {:>12}  {:>8}  {:>36}  {:<8}  {:<8}  {:<8}  {}".format(
        "#", "Date", "Time", "Session ID", "Archived", "Source", "Provider", "Title")
    print(header)
    print("-" * len(header))
    idx = 1
    for t in threads:
        ts = t.get("updated_at", "")
        dp = ts[0:10] if len(ts) >= 10 else ts
        tp = ts[11:19] if len(ts) >= 19 else ""
        tid = t.get("id", "")
        title = (t.get("title", "") or "")[:60]
        archived = "Y" if t.get("archived") else "N"
        source = t.get("source", "")
        provider = t.get("provider", "")
        row = "{:>4}  {:>12}  {:>8}  {:>36}  {:<8}  {:<8}  {:<8}  {}".format(
            idx, dp, tp, tid[:36], archived, source, provider, title)
        print(row)
        idx = idx + 1


def show_help():
    print("Codex Session Manager (SQLite-backed)")
    print("=====================================")
    print()
    print("Usage:")
    print("  python codex_sessions.py list [--after YYYY-MM-DD]       List all sessions")
    print("  python codex_sessions.py delete SESSION_ID               Delete one session")
    print("  python codex_sessions.py delete-before YYYY-MM-DD        Delete all before date")
    print("  python codex_sessions.py delete-all                      Delete all sessions")
    print()
    print("Examples:")
    print("  python codex_sessions.py list                              # show all")
    print("  python codex_sessions.py list --after 2026-07-09           # show since July 9")
    print("  python codex_sessions.py delete 019f40d0-a300-79b0-bdf6   # delete one")
    print("  python codex_sessions.py delete-before 2026-07-09          # delete before July 9")
    print("  python codex_sessions.py delete-all                        # delete everything")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        show_help()
        sys.exit(0)
    cmd = sys.argv[1]
    if cmd == "list":
        filter_date = None
        if "--after" in sys.argv:
            idx_arg = sys.argv.index("--after")
            if idx_arg + 1 < len(sys.argv):
                filter_date = sys.argv[idx_arg + 1]
        list_threads(filter_date)
    elif cmd == "delete":
        if len(sys.argv) < 3:
            print("Usage: python codex_sessions.py delete SESSION_ID")
            sys.exit(1)
        sid = sys.argv[2]
        count = delete_session(sid)
        print("Deleted " + str(count) + " file(s) for session: " + sid)
    elif cmd == "delete-before":
        if len(sys.argv) < 3:
            print("Usage: python codex_sessions.py delete-before YYYY-MM-DD")
            sys.exit(1)
        cutoff = sys.argv[2] + "T00:00:00"
        deleted = delete_by_date_cutoff(cutoff)
        print("Deleted " + str(len(deleted)) + " session(s) before " + cutoff)
    elif cmd == "delete-all":
        confirm = input("Delete ALL sessions? Type yes to confirm: ")
        if confirm.lower() == "yes":
            if os.path.exists(STATE_DB):
                conn = sqlite3.connect(STATE_DB)
                conn.execute("DELETE FROM threads")
                conn.execute("DELETE FROM thread_dynamic_tools")
                conn.commit()
                conn.close()
            for root, dirs, files in os.walk(SESSIONS_DIR):
                for fn in files:
                    os.remove(os.path.join(root, fn))
            for fn in glob.glob(os.path.join(ARCHIVED_DIR, "*.jsonl")):
                os.remove(fn)
            idx_file = os.path.join(CODEX_DIR, "session_index.jsonl")
            if os.path.exists(idx_file):
                os.remove(idx_file)
            print("All sessions deleted.")
        else:
            print("Cancelled.")
    else:
        print("Unknown command: " + cmd)
        show_help()
        sys.exit(1)
