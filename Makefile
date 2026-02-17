# ─────────────────────────────────────────────────────────────────
# Makefile — Linux File Monitoring Tool
# ─────────────────────────────────────────────────────────────────
CC      = gcc
CFLAGS  = -Wall -Wextra -pedantic -std=c11
DBG     = -g -O0                    # debug symbols for gdb
TARGET  = monitor
SRC     = monitor.c

# ── default: build with debug symbols ────────────────────────────
all: $(TARGET)

$(TARGET): $(SRC)
	$(CC) $(CFLAGS) $(DBG) -o $@ $<

# ── optimised release build (no debug info) ──────────────────────
release: CFLAGS += -O2
release: DBG =
release: $(TARGET)

# ── clean ────────────────────────────────────────────────────────
clean:
	rm -f $(TARGET)

# ── run (build + execute) ────────────────────────────────────────
run: $(TARGET)
	./$(TARGET) test_dir

.PHONY: all clean run release
