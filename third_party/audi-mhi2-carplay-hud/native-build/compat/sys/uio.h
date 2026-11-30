#ifndef _QNX_COMPAT_SYS_IOVEC_H
#define _QNX_COMPAT_SYS_IOVEC_H

#include <sys/types.h>

struct iovec {
    void *iov_base;
    size_t iov_len;
};

ssize_t readv(int __fd, const struct iovec *__iov, int __iovcnt);
ssize_t writev(int __fd, const struct iovec *__iov, int __iovcnt);

#endif
