#!/usr/bin/env python3
"""
log_analyzer.py — Analyze the monitor.log produced by the C file monitor.

Features
--------
* Shows a summary count of each event type.
* Lists the top-N most active files.
* Optionally filters events by a time window.

Usage
-----
    python3 log_analyzer.py                        # full report
    python3 log_analyzer.py --top 5                # top 5 files
    python3 log_analyzer.py --after "2026-02-18 10:00:00"
"""

import argparse
import re
import os
import sys
from collections import Counter
from datetime import datetime

# ── constants ────────────────────────────────────────────────────
LOG_FILE = os.path.join("logs", "monitor.log")

# Regex that matches a normal event line produced by monitor.c
# Example: [2026-02-18 09:30:12]  CREATED        FILE  test_dir/hello.txt
LINE_RE = re.compile(
    r"\[(?P<ts>\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})\]\s+"
    r"(?P<event>\S+)\s+"
    r"(?P<kind>FILE|DIR)\s+"
    r"(?P<path>.+)"
)

TS_FMT = "%Y-%m-%d %H:%M:%S"


# ── parsing ──────────────────────────────────────────────────────
def parse_log(path, after=None, before=None):
    """Yield dicts for every valid event line in the log."""
    if not os.path.exists(path):
        print(f"[!] Log file not found: {path}")
        sys.exit(1)

    with open(path, "r") as f:
        for line in f:
            m = LINE_RE.match(line.strip())
            if not m:
                continue
            ts = datetime.strptime(m.group("ts"), TS_FMT)
            if after and ts < after:
                continue
            if before and ts > before:
                continue
            yield {
                "timestamp": ts,
                "event":     m.group("event"),
                "kind":      m.group("kind"),
                "path":      m.group("path"),
            }


# ── reporting ────────────────────────────────────────────────────
def print_summary(events, top_n):
    """Print a human-readable summary."""
    if not events:
        print("No events found.")
        return

    event_counts = Counter(e["event"] for e in events)
    file_counts  = Counter(e["path"]  for e in events)
    kind_counts  = Counter(e["kind"]  for e in events)

    total = len(events)
    first = events[0]["timestamp"]
    last  = events[-1]["timestamp"]

    print("=" * 60)
    print("       FILE MONITOR — LOG ANALYSIS REPORT")
    print("=" * 60)
    print(f"  Log file    : {LOG_FILE}")
    print(f"  Total events: {total}")
    print(f"  Time range  : {first} → {last}")
    print()

    # --- event type breakdown ---
    print("  Event Type Breakdown")
    print("  " + "-" * 40)
    for evt, cnt in event_counts.most_common():
        bar = "█" * min(cnt, 30)
        print(f"    {evt:<16} {cnt:>5}  {bar}")
    print()

    # --- file vs dir ---
    print("  File / Directory Split")
    print("  " + "-" * 40)
    for kind, cnt in kind_counts.most_common():
        print(f"    {kind:<6} {cnt:>5}")
    print()

    # --- top active files ---
    print(f"  Top {top_n} Most Active Paths")
    print("  " + "-" * 40)
    for path, cnt in file_counts.most_common(top_n):
        print(f"    {cnt:>5}  {path}")
    print()
    print("=" * 60)


# ── main ─────────────────────────────────────────────────────────
def main():
    parser = argparse.ArgumentParser(description="Analyze file-monitor logs")
    parser.add_argument("--log",    default=LOG_FILE, help="Path to log file")
    parser.add_argument("--top",    type=int, default=10, help="Top N files")
    parser.add_argument("--after",  default=None, help="Only after  YYYY-MM-DD HH:MM:SS")
    parser.add_argument("--before", default=None, help="Only before YYYY-MM-DD HH:MM:SS")
    args = parser.parse_args()

    after  = datetime.strptime(args.after,  TS_FMT) if args.after  else None
    before = datetime.strptime(args.before, TS_FMT) if args.before else None

    events = list(parse_log(args.log, after=after, before=before))
    print_summary(events, args.top)


if __name__ == "__main__":
    main()
