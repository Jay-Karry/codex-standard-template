#!/usr/bin/env python3
"""Codex Session Manager — List, filter, and delete Codex sessions."""

import json
import os
import glob
import sys
import datetime
import sqlite3


CODEX_DIR = os.path.join(os.environ.get("USERPROFILE", "C:\\Users\\Administrator"), ".codex")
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


USER_HOME = os.environ.get("USERPROFILE", "C:\\Users\\Administrator").lower()


def trunc(text, width):
    if not text:
        return ""
    text = str(text)
    return text[:width] if len(text) > width else text


def fmt_policy(val):
    """Extract a short label from a policy value that may be JSON or plain text."""
    if not val:
        return ""
    s = str(val).strip()
    if s.startswith("{"):
        import json as _json
        try:
            obj = _json.loads(s)
            return obj.get("type", "") or obj.get("level", "") or ""
        except Exception:
            return ""
    return s


def clean_path(p):
    if not p:
        return ""
    s = str(p)
    s = s.replace("\\\\?\\", "").replace("\\?", "").replace("\\\\?\\", "")
    # Shorten home directory prefix like Unix ~
    home = USER_HOME
    s_lower = s.lower()
    if s_lower.startswith(home):
        suffix = s[len(USER_HOME):]
        s = "~" + suffix
    elif s_lower.startswith("c:\\users\\"):
        # also shorten other users or alternate casing
        parts = s.split("\\", 3)
        if len(parts) >= 4:
            s = "~\\" + parts[3] if len(parts) > 3 else s
    return s
 
 
def load_threads_from_db():
    threads = []
    if not os.path.exists(STATE_DB):
        return threads
    conn = sqlite3.connect(STATE_DB)
    c = conn.cursor()
    try:
        c.execute("SELECT id, title, created_at, updated_at, source, model_provider, cwd, sandbox_policy, approval_mode, archived FROM threads ORDER BY updated_at DESC")
        rows = c.fetchall()
    except sqlite3.OperationalError:
        # fallback: some columns may be missing
        c.execute("SELECT id, title, created_at, updated_at FROM threads ORDER BY updated_at DESC")
        rows = [(r[0], r[1], r[2], r[3], "", "", "", "", "", 0) for r in c.fetchall()]
    for row in rows:
        tid = row[0]
        title = row[1] or ""
        created_at = row[2]
        updated_at = row[3]
        source = row[4] if len(row) > 4 else ""
        provider = row[5] if len(row) > 5 else ""
        cwd = row[6] if len(row) > 6 and row[6] else ""
        sandbox = row[7] if len(row) > 7 and row[7] else ""
        approval = row[8] if len(row) > 8 and row[8] else ""
        archived = row[9] if len(row) > 9 else 0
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
            print("  Deleted file: " + fp)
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
    print("Current working directory: " + os.getcwd())
    print("Total sessions: " + str(total))
    print()
    idx = 1
    for t in threads:
        print("  [{}] {}".format(idx, t.get("id", "") or ""))
        print("      Title:      {}".format(t.get("title", "") or "(untitled)"))
        print("      Created:    {}".format(t.get("created_at", "") or "unknown"))
        print("      Updated:    {}".format(t.get("updated_at", "") or "unknown"))
        print("      CWD:        {}".format(str(t.get("cwd", "") or "unknown").replace("\\\\?\\", "")))
        print("      Sandbox:    {}".format(fmt_policy(t.get("sandbox_policy", "")) or "unknown"))
        print("      Approval:   {}".format(fmt_policy(t.get("approval_mode", "")) or "unknown"))
        print("      Source:     {}".format(t.get("source", "") or "unknown"))
        print("      Provider:   {}".format(t.get("provider", "") or "unknown"))
        if t.get("model"):
            print("      Model:      {}".format(t["model"]))
        if t.get("reasoning_effort"):
            print("      Reasoning:  {}".format(t["reasoning_effort"]))
        if t.get("git_branch"):
            print("      Git branch: {}".format(t["git_branch"]))
        if t.get("git_origin_url"):
            print("      Git remote: {}".format(t["git_origin_url"]))
        if t.get("tokens_used"):
            print("      Tokens:     {}".format(t["tokens_used"]))
        print()
        idx = idx + 1


def show_session_detail(session_id):
    threads = load_threads_from_db()
    found = [t for t in threads if t.get("id", "").startswith(session_id)]
    if not found:
        print("Session not found: " + session_id)
        return
    t = found[0]
    print("Session Detail")
    print("=" * 60)
    print("  ID:       " + t.get("id", ""))
    print("  Title:    " + (t.get("title", "") or ""))
    print("  Created:  " + t.get("created_at", ""))
    print("  Updated:  " + t.get("updated_at", ""))
    print("  CWD:      " + str(t.get("cwd", "") or "").replace("\\\\?\\", ""))
    print("  Sandbox:  " + fmt_policy(t.get("sandbox_policy", "")))
    print("  Approval: " + fmt_policy(t.get("approval_mode", "")))
    print("  Source:   " + (t.get("source", "") or ""))
    print("  Provider: " + (t.get("provider", "") or ""))
    print("  Archived: " + str(t.get("archived", False)))
    print("  Model:    " + (t.get("model", "") or ""))
    print("  Reasoning:" + (t.get("reasoning_effort", "") or ""))
    print("  Git branch: " + (t.get("git_branch", "") or ""))
    print("  Git remote: " + (t.get("git_origin_url", "") or ""))
    print("  Tokens:   " + str(t.get("tokens_used", "") or ""))


def show_help():
    print("Codex Session Manager")
    print("=====================")
    print()
    print("Usage:")
    print("  codex-session list [--after YYYY-MM-DD]       List sessions with CWD/sandbox/approval info")
    print("  codex-session info <SESSION_ID>               Show full details of one session")
    print("  codex-session delete SESSION_ID               Delete one session")
    print("  codex-session delete-before YYYY-MM-DD        Delete sessions before date")
    print("  codex-session delete-all                      Delete all sessions (with confirmation)")
    print()
    print("Examples:")
    print("  codex-session list                              # show all sessions")
    print("  codex-session list --after 2026-07-09           # show since July 9")
    print("  codex-session info 019f40d0                      # full details of one session")
    print("  codex-session delete 019f40d0-a300-79b0-bdf6   # delete one session by ID")
    print("  codex-session delete-before 2026-07-09          # delete sessions before July 9")
    print("  codex-session delete-all                        # delete everything")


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
    elif cmd == "info":
        if len(sys.argv) < 3:
            print("Usage: codex-session info SESSION_ID")
            sys.exit(1)
        show_session_detail(sys.argv[2])
    elif cmd == "delete":
        if len(sys.argv) < 3:
            print("Usage: codex-session delete SESSION_ID")
            sys.exit(1)
        sid = sys.argv[2]
        count = delete_session(sid)
        print("Deleted " + str(count) + " file(s) for session: " + sid)
    elif cmd == "delete-before":
        if len(sys.argv) < 3:
            print("Usage: codex-session delete-before YYYY-MM-DD")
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
