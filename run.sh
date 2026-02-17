#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────
# run.sh — one-stop script to build, run, and test the file monitor
# ─────────────────────────────────────────────────────────────────
set -euo pipefail

WATCH_DIR="test_dir"
LOG_DIR="logs"
BINARY="./monitor"

# ── helper: coloured output ──────────────────────────────────────
info()  { echo -e "\033[1;34m[INFO]\033[0m  $*"; }
ok()    { echo -e "\033[1;32m[ OK ]\033[0m  $*"; }
err()   { echo -e "\033[1;31m[ERR ]\033[0m  $*"; }

# ── ensure directories exist ─────────────────────────────────────
mkdir -p "$WATCH_DIR" "$LOG_DIR"

# ── menu ─────────────────────────────────────────────────────────
usage() {
    echo ""
    echo "Usage: $0 <command>"
    echo ""
    echo "Commands:"
    echo "  build      Compile monitor.c  (calls make)"
    echo "  start      Start the file monitor in the background"
    echo "  stop       Stop  the file monitor"
    echo "  status     Check if the monitor is running"
    echo "  test       Generate sample file events for testing"
    echo "  analyze    Run the Python log analyzer"
    echo "  clean      Remove build artefacts and logs"
    echo ""
}

# ── commands ─────────────────────────────────────────────────────
do_build() {
    info "Building monitor..."
    make clean && make
    ok "Build complete."
}

do_start() {
    if pgrep -f "$BINARY" > /dev/null 2>&1; then
        err "Monitor is already running (PID $(pgrep -f "$BINARY"))."
        exit 1
    fi
    info "Starting monitor on '$WATCH_DIR' ..."
    $BINARY "$WATCH_DIR" &
    MONITOR_PID=$!
    echo "$MONITOR_PID" > "$LOG_DIR/monitor.pid"
    ok "Monitor started  (PID $MONITOR_PID)."
}

do_stop() {
    if [ -f "$LOG_DIR/monitor.pid" ]; then
        PID=$(cat "$LOG_DIR/monitor.pid")
        if kill -0 "$PID" 2>/dev/null; then
            kill -SIGINT "$PID"
            ok "Sent SIGINT to PID $PID."
            rm -f "$LOG_DIR/monitor.pid"
        else
            err "PID $PID is not running."
            rm -f "$LOG_DIR/monitor.pid"
        fi
    else
        err "No PID file found. Is the monitor running?"
    fi
}

do_status() {
    if [ -f "$LOG_DIR/monitor.pid" ] && kill -0 "$(cat "$LOG_DIR/monitor.pid")" 2>/dev/null; then
        ok "Monitor is running (PID $(cat "$LOG_DIR/monitor.pid"))."
    else
        info "Monitor is NOT running."
    fi
}

do_test() {
    info "Generating sample file events in '$WATCH_DIR' ..."

    # create files
    echo "hello"   > "$WATCH_DIR/file1.txt"
    echo "world"   > "$WATCH_DIR/file2.txt"
    mkdir -p "$WATCH_DIR/subdir"
    echo "nested"  > "$WATCH_DIR/subdir/file3.txt"

    # modify a file
    echo "appended" >> "$WATCH_DIR/file1.txt"

    # rename
    mv "$WATCH_DIR/file2.txt" "$WATCH_DIR/file2_renamed.txt"

    # delete
    rm -f "$WATCH_DIR/file2_renamed.txt"

    sleep 1
    ok "Test events generated.  Check logs/monitor.log or run: $0 analyze"
}

do_analyze() {
    info "Running log analyzer..."
    python3 log_analyzer.py
}

do_clean() {
    info "Cleaning up..."
    make clean 2>/dev/null || true
    rm -rf "$LOG_DIR"/*.log "$LOG_DIR"/*.pid
    rm -rf "$WATCH_DIR"/*
    ok "Clean complete."
}

# ── dispatch ─────────────────────────────────────────────────────
case "${1:-}" in
    build)   do_build   ;;
    start)   do_start   ;;
    stop)    do_stop    ;;
    status)  do_status  ;;
    test)    do_test    ;;
    analyze) do_analyze ;;
    clean)   do_clean   ;;
    *)       usage      ;;
esac
