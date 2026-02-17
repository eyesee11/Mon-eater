#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────
# explain.sh — Two-mode project explanation script
#
# Usage:
#   ./explain.sh simple       # Layman / non-technical explanation
#   ./explain.sh technical    # Comprehensive technical deep-dive
#   ./explain.sh              # Shows both
# ─────────────────────────────────────────────────────────────────

BOLD="\033[1m"
CYAN="\033[1;36m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
MAGENTA="\033[1;35m"
DIM="\033[2m"
RESET="\033[0m"

# ═══════════════════════════════════════════════════════════════════
#  SIMPLE EXPLANATION (layman / recruiter-friendly)
# ═══════════════════════════════════════════════════════════════════
simple_explanation() {
cat << 'SIMPLE'

╔═══════════════════════════════════════════════════════════════╗
║         LINUX FILE MONITORING TOOL — SIMPLE EXPLANATION      ║
╚═══════════════════════════════════════════════════════════════╝

WHAT DOES THIS PROJECT DO?
──────────────────────────
  Imagine you have a folder on your computer and you want to know
  every time someone:
    • Creates a new file
    • Deletes a file
    • Edits / modifies a file
    • Renames or moves a file
    • Even just opens a file to read it

  This tool does exactly that. It sits in the background and
  WATCHES a folder. The moment anything happens to any file
  inside that folder, it:
    1. Detects what happened  (created? deleted? modified?)
    2. Records the exact time it happened
    3. Writes it to a log file (like a diary of file activity)
    4. Shows it on screen in real time

  Think of it like a SECURITY CAMERA, but for files instead
  of a room.


WHY IS THIS USEFUL?
───────────────────
  • Security     — Detect if someone tampers with important files
  • Debugging    — See which files a program reads/writes
  • Automation   — Trigger actions when new files appear
                   (e.g., auto-process uploaded files)
  • Audit trails — Keep a record of who changed what and when


HOW IS IT BUILT? (Non-technical)
────────────────────────────────
  The project uses THREE languages, each for what it's best at:

  ┌──────────┬──────────────────────────────────────────────┐
  │ Language │ Role                                         │
  ├──────────┼──────────────────────────────────────────────┤
  │ C        │ The "watcher" — fast, lightweight, talks     │
  │          │ directly to Linux to detect file changes     │
  ├──────────┼──────────────────────────────────────────────┤
  │ Python   │ The "analyst" — reads the log file and       │
  │          │ creates a summary report (charts, counts)    │
  ├──────────┼──────────────────────────────────────────────┤
  │ Bash     │ The "glue" — simple scripts to build, run,   │
  │          │ test, and demo everything with one command   │
  └──────────┴──────────────────────────────────────────────┘


HOW DOES IT WORK? (Analogy)
───────────────────────────
  1. You tell the Linux operating system:
     "Hey, watch this folder for me."

  2. Linux says: "OK, I'll tap you on the shoulder every time
     something happens."

  3. Our C program waits patiently. When Linux taps its shoulder,
     it wakes up, sees what happened, writes it down, and goes
     back to waiting.

  4. Later, the Python script reads that diary and tells you:
     "Today there were 15 file creations, 8 modifications,
      and 3 deletions. The busiest file was report.txt."

  This is MUCH smarter than checking the folder every second
  ("Are we there yet? Are we there yet?"). Instead, the system
  only wakes up when something actually happens — like a motion
  sensor vs. staring at a screen 24/7.


SIMPLE
}


# ═══════════════════════════════════════════════════════════════════
#  TECHNICAL EXPLANATION (comprehensive deep-dive)
# ═══════════════════════════════════════════════════════════════════
technical_explanation() {
cat << 'TECHNICAL'

╔═══════════════════════════════════════════════════════════════╗
║      LINUX FILE MONITORING TOOL — TECHNICAL DEEP-DIVE        ║
╚═══════════════════════════════════════════════════════════════╝

PROJECT OVERVIEW
────────────────
  A real-time filesystem event monitoring tool built using the
  Linux inotify subsystem. The project demonstrates proficiency
  in systems programming (C with POSIX APIs), scripting (Python,
  Bash), build automation (Makefile), and debugging (GDB).


ARCHITECTURE
────────────
  ┌─────────────────┐     inotify events     ┌────────────────┐
  │   Linux Kernel  │ ─────────────────────▶  │  monitor (C)   │
  │                 │   (via file descriptor)  │                │
  │  VFS layer      │                          │ • read() loop  │
  │  inotify subsys │                          │ • decode mask  │
  └─────────────────┘                          │ • timestamp    │
                                               │ • write log    │
                                               └───────┬────────┘
                                                       │
                                                       ▼
                                              logs/monitor.log
                                                       │
                                               ┌───────▼────────┐
                                               │ log_analyzer   │
                                               │   (Python 3)   │
                                               │                │
                                               │ • regex parse  │
                                               │ • Counter agg  │
                                               │ • CLI filters  │
                                               └────────────────┘

COMPONENT 1: monitor.c  (166 lines of C)
─────────────────────────────────────────
  Language  : C11 with _POSIX_C_SOURCE 200809L
  API       : Linux inotify (kernel 2.6.13+)
  Compiles  : gcc -Wall -Wextra -pedantic -std=c11 -g

  KEY SYSTEM CALLS USED:
  ┌─────────────────────────┬─────────────────────────────────┐
  │ System Call             │ Purpose                         │
  ├─────────────────────────┼─────────────────────────────────┤
  │ inotify_init()          │ Creates an inotify instance,    │
  │                         │ returns a file descriptor (fd)  │
  ├─────────────────────────┼─────────────────────────────────┤
  │ inotify_add_watch(fd,   │ Registers a directory path with │
  │   path, mask)           │ a bitmask of events to watch    │
  ├─────────────────────────┼─────────────────────────────────┤
  │ read(fd, buf, len)      │ Blocks until ≥1 event arrives;  │
  │                         │ returns packed inotify_event     │
  │                         │ structs in the buffer            │
  ├─────────────────────────┼─────────────────────────────────┤
  │ inotify_rm_watch(fd,wd) │ De-registers the watch          │
  ├─────────────────────────┼─────────────────────────────────┤
  │ sigaction(SIGINT, ...)  │ Installs async-signal-safe       │
  │                         │ handler for graceful shutdown    │
  └─────────────────────────┴─────────────────────────────────┘

  EVENT MASK (what we watch for):
    IN_CREATE | IN_DELETE | IN_MODIFY | IN_MOVED_FROM |
    IN_MOVED_TO | IN_OPEN | IN_CLOSE_WRITE |
    IN_CLOSE_NOWRITE | IN_ACCESS | IN_ATTRIB

  PROGRAM FLOW:
    1. Parse CLI args (expects exactly one directory path)
    2. Open log file in append mode (logs/monitor.log)
    3. Install SIGINT handler via sigaction()
       - Sets volatile flag  keep_running = 0
       - Uses sigaction (not signal()) for POSIX compliance
    4. Call inotify_init() → get file descriptor
    5. Call inotify_add_watch() → register directory + event mask
    6. Enter blocking read() loop:
       - read() blocks until kernel delivers ≥1 event
       - Buffer may contain multiple packed inotify_event structs
       - Each struct has: wd, mask, cookie, len, name[]
       - We iterate buffer, decode mask → human string, log it
    7. On SIGINT: read() returns -1 with errno==EINTR
       → break loop → cleanup (rm_watch, close fd, fclose log)

  SIGNAL HANDLING DETAIL:
    - volatile sig_atomic_t pattern for the keep_running flag
    - sigaction() preferred over signal() because:
      • signal() has undefined re-entrancy on some UNIX systems
      • sigaction() gives control over SA_RESTART behavior
    - Handler only sets a flag (async-signal-safe)

  ERROR HANDLING:
    - Every system call return value is checked
    - perror() used for meaningful error messages
    - Cleanup on all error paths (no fd/memory leaks)
    - fflush() after every log write (survives crashes)


COMPONENT 2: log_analyzer.py  (130 lines of Python 3)
──────────────────────────────────────────────────────
  PURPOSE:  Post-processing of the raw log file into a
            human-readable analytical report.

  KEY TECHNIQUES:
    • Regex parsing with named capture groups:
        \[(?P<ts>...)\]\s+(?P<event>\S+)\s+(?P<kind>...)\s+(?P<path>.+)
    • collections.Counter for O(n) frequency aggregation
    • datetime.strptime() for timestamp filtering
    • argparse for CLI interface (--top N, --after, --before)

  OUTPUT INCLUDES:
    • Total event count + time range
    • Event type breakdown with bar chart
    • FILE vs DIR split
    • Top-N most active file paths


COMPONENT 3: Makefile
─────────────────────
  TARGETS:
    all     → gcc -Wall -Wextra -pedantic -std=c11 -g -O0
    release → same but with -O2, no -g (stripped)
    clean   → rm -f monitor
    run     → build + execute with test_dir

  The default build includes -g (DWARF debug symbols) and -O0
  (no optimization) so GDB can map instructions 1:1 to source.


COMPONENT 4: debug.gdb
───────────────────────
  Pre-configured GDB script with:
    • Breakpoint at main() — inspect initialization
    • Breakpoint at log_event() — inspect every captured event
    • Breakpoint at the read() call — inspect raw buffer contents
    • display keep_running — auto-print flag on every stop

  DEBUGGING WORKFLOW:
    $ gdb -x debug.gdb ./monitor
    (gdb) info locals          # show all local variables
    (gdb) print *event         # inspect inotify_event struct
    (gdb) print event->mask    # check raw bitmask (e.g. 0x100 = IN_CREATE)
    (gdb) x/64xb buffer       # hex dump of raw read buffer
    (gdb) backtrace            # full call stack


COMPONENT 5: run.sh + demo.sh  (Bash)
──────────────────────────────────────
  run.sh  → Operational script (build/start/stop/status/test/analyze/clean)
  demo.sh → Presentation script with narrated steps and pauses

  BASH TECHNIQUES USED:
    • set -euo pipefail (strict error handling)
    • PID file management (logs/monitor.pid)
    • Process control: pgrep, kill -SIGINT, kill -0
    • ANSI escape codes for colored terminal output
    • trap / signal forwarding


WHY INOTIFY INSTEAD OF POLLING?
────────────────────────────────
  Polling (stat() in a loop):
    • CPU overhead proportional to check frequency
    • Misses rapid events between polls
    • O(n) per cycle where n = number of files

  inotify (event-driven):
    • Zero CPU when idle (process sleeps in read())
    • Kernel delivers events as they happen — no gaps
    • O(1) per event regardless of directory size
    • Scales to thousands of watches per instance


KEY LEARNING OUTCOMES
─────────────────────
  1. POSIX systems programming — direct kernel API interaction
  2. Signal handling — safe asynchronous event handling
  3. File descriptor management — open/read/close lifecycle
  4. Event-driven architecture — blocking I/O without busy-wait
  5. Multi-language integration — C (performance) + Python
     (analysis) + Bash (automation)
  6. Build systems — Makefile with multiple targets
  7. Debugging — GDB breakpoints, variable inspection, stack traces
  8. Logging — structured, timestamped, crash-resilient logs


TECHNICAL

}


# ═══════════════════════════════════════════════════════════════════
#  DISPATCH
# ═══════════════════════════════════════════════════════════════════
case "${1:-both}" in
    simple)    simple_explanation    ;;
    technical) technical_explanation ;;
    both)      simple_explanation
               echo ""
               echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
               echo ""
               technical_explanation ;;
    *)         echo "Usage: $0 [simple|technical|both]" ;;
esac
