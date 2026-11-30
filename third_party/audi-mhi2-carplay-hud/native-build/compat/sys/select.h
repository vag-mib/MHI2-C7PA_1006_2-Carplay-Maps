#ifndef _QNX_COMPAT_SYS_SELECT_H
#define _QNX_COMPAT_SYS_SELECT_H

#include <sys/types.h>
#include <time.h>

#define FD_SETSIZE 256

typedef struct {
    unsigned int fds_bits[FD_SETSIZE / 32];
} fd_set;

#define FD_SET(fd, p)   ((p)->fds_bits[(fd) / 32] |= (1U << ((fd) % 32)))
#define FD_CLR(fd, p)   ((p)->fds_bits[(fd) / 32] &= ~(1U << ((fd) % 32)))
#define FD_ISSET(fd, p) ((p)->fds_bits[(fd) / 32] & (1U << ((fd) % 32)))
#define FD_ZERO(p)      memset((p), 0, sizeof *(p))

int select(int __width, fd_set *__readfds, fd_set *__writefds,
           fd_set *__exceptfds, struct timeval *__timeout);

#endif
