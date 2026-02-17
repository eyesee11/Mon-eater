# ─────────────────────────────────────────────────────────────────
# debug.gdb — GDB convenience script for the file monitor
#
# Usage:  gdb -x debug.gdb ./monitor
# ─────────────────────────────────────────────────────────────────

# Set the argument (directory to watch)
set args test_dir

# Break at main entry
break main

# Break when an event is logged (most useful spot for inspection)
break log_event

# Break at the event-loop read() call — lets you inspect raw buffers
break monitor.c:127

# Helpful display on every stop
display keep_running

# Run the program
run

# After hitting main, continue to the event loop
# (type 'c' manually or use:)
# continue
