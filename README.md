# Linux File Monitoring Tool

A lightweight file-system monitoring tool built with **C** (POSIX `inotify`), **Python 3** (log analysis), and **Bash** (automation). Designed to track real-time file operations and produce human‑readable reports.

---

## Project Structure

```
mini_project/
├── monitor.c          # C program — watches a directory using inotify
├── log_analyzer.py    # Python script — parses & summarises the log
├── run.sh             # Bash script — build / start / stop / test helpers
├── Makefile           # Build system
├── debug.gdb          # GDB script for debugging
├── .gitignore
├── logs/              # Monitor writes logs here
│   └── monitor.log
└── test_dir/          # Default directory to watch
```

---

## Prerequisites

| Tool        | Why                           |
| ----------- | ----------------------------- |
| **gcc**     | Compile the C source          |
| **make**    | Build automation              |
| **python3** | Log analysis script           |
| **gdb**     | Debugging (optional)          |
| Linux       | `inotify` is a Linux-only API |

Install on Ubuntu / Debian:

```bash
sudo apt update
sudo apt install gcc make python3 gdb
```

---

## Step-by-Step: Build & Run

### Step 1 — Clone / enter the project

```bash
cd mini_project
```

### Step 2 — Build

```bash
make            # compiles monitor.c → ./monitor (with debug symbols)
```

Or use the helper script:

```bash
chmod +x run.sh
./run.sh build
```

### Step 3 — Start the monitor

```bash
./run.sh start          # runs ./monitor test_dir in the background
```

Or run directly in the foreground (so you see events live):

```bash
./monitor test_dir
```

### Step 4 — Generate test events (open another terminal)

```bash
./run.sh test           # creates, modifies, renames, deletes files in test_dir/
```

Or do it manually:

```bash
echo "hello" > test_dir/demo.txt      # triggers CREATED + MODIFIED
cat test_dir/demo.txt                  # triggers OPENED + ACCESSED + CLOSE_NOWRITE
rm  test_dir/demo.txt                  # triggers DELETED
```

### Step 5 — Stop the monitor

```bash
./run.sh stop           # sends SIGINT; the C program exits gracefully
```

Or press **Ctrl-C** if it is running in the foreground.

### Step 6 — Analyse the log

```bash
python3 log_analyzer.py                # full summary
python3 log_analyzer.py --top 5        # top 5 most-active files
python3 log_analyzer.py --after "2026-02-18 10:00:00"   # filter by time
```

Or:

```bash
./run.sh analyze
```

### Step 7 — Clean up

```bash
./run.sh clean          # removes binary, logs, test files
```

---

## Debugging with GDB

The Makefile compiles with `-g -O0` by default so debug symbols are included.

```bash
# Quick interactive session
gdb ./monitor
(gdb) break main
(gdb) run test_dir
(gdb) next            # step over
(gdb) print watch_dir # inspect variable
(gdb) break log_event # break every time an event is logged
(gdb) continue
```

Or use the provided GDB script:

```bash
gdb -x debug.gdb ./monitor
```

### Useful GDB commands cheat-sheet

| Command              | What it does                  |
| -------------------- | ----------------------------- |
| `break <func>`       | Set breakpoint at a function  |
| `break monitor.c:42` | Breakpoint at a specific line |
| `run test_dir`       | Start program with argument   |
| `next` / `step`      | Step over / step into         |
| `print <var>`        | Print variable value          |
| `info locals`        | Show all local variables      |
| `backtrace`          | Show call stack               |
| `continue`           | Resume execution              |
| `quit`               | Exit GDB                      |

---

## How It Works (Architecture)

```
┌──────────────────┐        inotify events        ┌───────────────┐
│   Linux Kernel   │ ──────────────────────────▶  │  monitor (C)  │
│  (inotify API)   │                               │               │
└──────────────────┘                               │  • reads events│
                                                   │  • timestamps  │
                                                   │  • writes log  │
                                                   └──────┬────────┘
                                                          │
                                                   logs/monitor.log
                                                          │
                                                   ┌──────▼────────┐
                                                   │ log_analyzer  │
                                                   │   (Python)    │
                                                   │               │
                                                   │ • parses log  │
                                                   │ • counts events│
                                                   │ • prints report│
                                                   └───────────────┘
```

1. **`monitor.c`** uses `inotify_init()` + `inotify_add_watch()` to register interest in file events on a directory.
2. The kernel delivers events through a file descriptor; `read()` blocks until events arrive.
3. Each event is decoded (CREATE/DELETE/MODIFY/…), timestamped, and appended to `logs/monitor.log`.
4. **`log_analyzer.py`** reads that log file, uses regex to parse lines, and produces a summary report (event counts, most-active files, timeline).
5. **`run.sh`** ties everything together with simple `build / start / stop / test / analyze / clean` commands.

---

## Key System Calls Used

| System call           | Header            | Purpose                                  |
| --------------------- | ----------------- | ---------------------------------------- |
| `inotify_init()`      | `<sys/inotify.h>` | Create an inotify instance               |
| `inotify_add_watch()` | `<sys/inotify.h>` | Add a directory watch                    |
| `inotify_rm_watch()`  | `<sys/inotify.h>` | Remove a watch                           |
| `read()`              | `<unistd.h>`      | Read events from the inotify fd          |
| `sigaction()`         | `<signal.h>`      | Install signal handler for graceful stop |

---

## License

MIT — free to use for academic and personal projects.
