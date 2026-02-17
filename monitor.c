/*
 * monitor.c — Linux File Monitoring Tool
 *
 * Uses the inotify API (POSIX/Linux) to watch a directory for file
 * operations: CREATE, DELETE, MODIFY, OPEN, CLOSE, MOVE.
 * Every event is logged to  logs/monitor.log  with a timestamp.
 *
 * Build  :  make
 * Run    :  ./monitor <directory_to_watch>
 * Stop   :  Ctrl-C  (SIGINT — handled gracefully)
 */

#define _POSIX_C_SOURCE 200809L   /* enable sigaction, inotify, etc. */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <time.h>
#include <signal.h>
#include <unistd.h>
#include <sys/inotify.h>

/* ── constants ──────────────────────────────────────────────────── */
#define EVENT_SIZE   (sizeof(struct inotify_event))
#define BUF_LEN      (1024 * (EVENT_SIZE + 16))   /* read buffer   */
#define LOG_FILE     "logs/monitor.log"

/* ── globals (for signal handler) ──────────────────────────────── */
static volatile int keep_running = 1;
static FILE *log_fp = NULL;

/* ── signal handler ────────────────────────────────────────────── */
void handle_sigint(int sig) {
    (void)sig;                       /* suppress unused-param warning */
    keep_running = 0;
}

/* ── helper: current timestamp string ─────────────────────────── */
const char *timestamp(void) {
    static char buf[64];
    time_t now = time(NULL);
    struct tm *t = localtime(&now);
    strftime(buf, sizeof(buf), "%Y-%m-%d %H:%M:%S", t);
    return buf;
}

/* ── helper: translate inotify mask → human-readable string ───── */
const char *event_type(uint32_t mask) {
    if (mask & IN_CREATE)       return "CREATED";
    if (mask & IN_DELETE)       return "DELETED";
    if (mask & IN_MODIFY)       return "MODIFIED";
    if (mask & IN_MOVED_FROM)   return "MOVED_FROM";
    if (mask & IN_MOVED_TO)     return "MOVED_TO";
    if (mask & IN_OPEN)         return "OPENED";
    if (mask & IN_CLOSE_WRITE)  return "CLOSE_WRITE";
    if (mask & IN_CLOSE_NOWRITE)return "CLOSE_NOWRITE";
    if (mask & IN_ACCESS)       return "ACCESSED";
    if (mask & IN_ATTRIB)       return "ATTRIB_CHANGED";
    return "UNKNOWN";
}

/* ── log one event to file + stdout ───────────────────────────── */
void log_event(const char *dir, const char *name, uint32_t mask) {
    const char *ts   = timestamp();
    const char *type = event_type(mask);
    const char *kind = (mask & IN_ISDIR) ? "DIR" : "FILE";

    /* stdout */
    printf("[%s]  %-14s  %-4s  %s/%s\n", ts, type, kind, dir, name);

    /* log file */
    if (log_fp) {
        fprintf(log_fp, "[%s]  %-14s  %-4s  %s/%s\n",
                ts, type, kind, dir, name);
        fflush(log_fp);              /* flush so logs survive a crash */
    }
}

/* ── main ──────────────────────────────────────────────────────── */
int main(int argc, char *argv[]) {

    /* --- 1. parse args ------------------------------------------------ */
    if (argc != 2) {
        fprintf(stderr, "Usage: %s <directory_to_watch>\n", argv[0]);
        return EXIT_FAILURE;
    }
    const char *watch_dir = argv[1];

    /* --- 2. open log file -------------------------------------------- */
    log_fp = fopen(LOG_FILE, "a");
    if (!log_fp) {
        perror("fopen log");
        return EXIT_FAILURE;
    }

    /* --- 3. set up signal handler ------------------------------------ */
    struct sigaction sa;
    memset(&sa, 0, sizeof(sa));
    sa.sa_handler = handle_sigint;
    sigaction(SIGINT, &sa, NULL);

    /* --- 4. initialise inotify --------------------------------------- */
    int fd = inotify_init();
    if (fd < 0) {
        perror("inotify_init");
        fclose(log_fp);
        return EXIT_FAILURE;
    }

    /* watch for the most common file-system events */
    uint32_t watch_mask = IN_CREATE | IN_DELETE | IN_MODIFY
                        | IN_MOVED_FROM | IN_MOVED_TO
                        | IN_OPEN | IN_CLOSE_WRITE | IN_CLOSE_NOWRITE
                        | IN_ACCESS | IN_ATTRIB;

    int wd = inotify_add_watch(fd, watch_dir, watch_mask);
    if (wd < 0) {
        perror("inotify_add_watch");
        close(fd);
        fclose(log_fp);
        return EXIT_FAILURE;
    }

    printf("=== File Monitor started ===\n");
    printf("Watching : %s\n", watch_dir);
    printf("Log file : %s\n", LOG_FILE);
    printf("Press Ctrl-C to stop.\n\n");

    fprintf(log_fp, "\n=== Monitor started at %s  dir=%s ===\n", timestamp(), watch_dir);
    fflush(log_fp);

    /* --- 5. event loop ----------------------------------------------- */
    char buffer[BUF_LEN];

    while (keep_running) {
        int length = read(fd, buffer, BUF_LEN);

        if (length < 0) {
            if (errno == EINTR)      /* interrupted by SIGINT — normal */
                break;
            perror("read");
            break;
        }

        int i = 0;
        while (i < length) {
            struct inotify_event *event = (struct inotify_event *)&buffer[i];
            if (event->len > 0) {
                log_event(watch_dir, event->name, event->mask);
            }
            i += EVENT_SIZE + event->len;
        }
    }

    /* --- 6. cleanup -------------------------------------------------- */
    printf("\n=== Monitor stopped ===\n");
    fprintf(log_fp, "=== Monitor stopped at %s ===\n", timestamp());

    inotify_rm_watch(fd, wd);
    close(fd);
    fclose(log_fp);

    return EXIT_SUCCESS;
}
