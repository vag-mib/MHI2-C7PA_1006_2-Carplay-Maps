#ifndef _QNX_COMPAT_SIGNAL_H
#define _QNX_COMPAT_SIGNAL_H

#include <sys/types.h>

typedef struct {
    unsigned int __bits[2];
} sigset_t;

struct sigaction {
    void (*sa_handler)(int);
    int sa_flags;
    sigset_t sa_mask;
};

#define SIG_ERR  ((void (*)(int))-1)
#define SIG_DFL  ((void (*)(int))0)
#define SIG_IGN  ((void (*)(int))1)
#define SIG_HOLD ((void (*)(int))2)

#define SIGHUP   1
#define SIGINT   2
#define SIGQUIT  3
#define SIGILL   4
#define SIGTRAP  5
#define SIGABRT  6
#define SIGFPE   8
#define SIGBUS   10
#define SIGSEGV  11
#define SIGPIPE  13
#define SIGALRM  14
#define SIGTERM  15
#define SIGUSR1  16
#define SIGUSR2  17

#define SIG_BLOCK   0
#define SIG_UNBLOCK 1
#define SIG_SETMASK 2

typedef void (*__sighandler_t)(int);

__sighandler_t signal(int __sig, __sighandler_t __func);
int raise(int __sig);
int sigaction(int __sig, const struct sigaction *__act, struct sigaction *__oact);
int sigemptyset(sigset_t *__set);
int sigfillset(sigset_t *__set);
int sigaddset(sigset_t *__set, int __sig);
int sigdelset(sigset_t *__set, int __sig);
int sigismember(const sigset_t *__set, int __sig);
int sigprocmask(int __how, const sigset_t *__set, sigset_t *__oset);

#endif
