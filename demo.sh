#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────
# demo.sh — Live demo script for the Linux File Monitoring Tool
#
# Run this AFTER the monitor is already running in another terminal.
# It performs a series of file operations with pauses and narration
# so a recruiter can follow along.
#
# Usage:
#   Terminal 1:  ./monitor test_dir
#   Terminal 2:  ./demo.sh
# ─────────────────────────────────────────────────────────────────
set -euo pipefail

WATCH_DIR="test_dir"
PAUSE=2   # seconds between steps (gives time to narrate)

# ── colours ──────────────────────────────────────────────────────
BOLD="\033[1m"
CYAN="\033[1;36m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
RED="\033[1;31m"
RESET="\033[0m"

step=0
narrate() {
    step=$((step + 1))
    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
    echo -e "${BOLD}  STEP $step: $1${RESET}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
    sleep "$PAUSE"
}

cmd() {
    echo -e "  ${YELLOW}\$ $*${RESET}"
    eval "$@"
    sleep "$PAUSE"
}

# ── demo begins ──────────────────────────────────────────────────
echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${RESET}"
echo -e "${GREEN}║   LINUX FILE MONITORING TOOL — LIVE DEMO         ║${RESET}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${RESET}"
echo ""
echo -e "  Make sure ${BOLD}./monitor test_dir${RESET} is running in another terminal."
echo -e "  Press Enter to begin..."
read -r

# ── 1. CREATE ────────────────────────────────────────────────────
narrate "Creating a new file  →  triggers CREATED + MODIFIED events"
cmd "echo 'Hello, recruiter!' > $WATCH_DIR/greeting.txt"

# ── 2. MODIFY ────────────────────────────────────────────────────
narrate "Appending to the file  →  triggers MODIFIED event"
cmd "echo 'This line was appended.' >> $WATCH_DIR/greeting.txt"

# ── 3. READ / ACCESS ────────────────────────────────────────────
narrate "Reading the file  →  triggers OPENED + ACCESSED + CLOSE events"
cmd "cat $WATCH_DIR/greeting.txt"

# ── 4. PERMISSION CHANGE ────────────────────────────────────────
narrate "Changing permissions  →  triggers ATTRIB_CHANGED event"
cmd "chmod 755 $WATCH_DIR/greeting.txt"

# ── 5. DIRECTORY CREATE ─────────────────────────────────────────
narrate "Creating a subdirectory  →  triggers CREATED (DIR) event"
cmd "mkdir -p $WATCH_DIR/reports"

# ── 6. MOVE / RENAME  ───────────────────────────────────────────
narrate "Renaming a file  →  triggers MOVED_FROM + MOVED_TO events"
cmd "mv $WATCH_DIR/greeting.txt $WATCH_DIR/hello.txt"

# ── 7. MULTIPLE FILES (burst) ───────────────────────────────────
narrate "Creating multiple files rapidly  →  burst of CREATED events"
cmd "for i in 1 2 3 4 5; do echo \"file \$i\" > $WATCH_DIR/batch_\$i.txt; done"

# ── 8. DELETE ────────────────────────────────────────────────────
narrate "Deleting files  →  triggers DELETED events"
cmd "rm -f $WATCH_DIR/batch_*.txt"
cmd "rm -f $WATCH_DIR/hello.txt"
cmd "rm -rf $WATCH_DIR/reports"

# ── 9. Show the raw log ─────────────────────────────────────────
narrate "Viewing the raw log file (what the C program wrote)"
cmd "echo '--- last 20 lines of logs/monitor.log ---'"
cmd "tail -20 logs/monitor.log"

# ── 10. Run Python analyzer ─────────────────────────────────────
narrate "Running the Python log analyzer for a summary report"
cmd "python3 log_analyzer.py --top 5"

# ── done ─────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${RESET}"
echo -e "${GREEN}║   DEMO COMPLETE — Thank you for watching!        ║${RESET}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${RESET}"
echo ""
echo -e "  Next you can show:"
echo -e "    • ${BOLD}gdb -x debug.gdb ./monitor${RESET}   (debugging walkthrough)"
echo -e "    • ${BOLD}cat monitor.c${RESET}                 (explain the code)"
echo -e "    • ${BOLD}cat Makefile${RESET}                  (build system)"
echo ""
