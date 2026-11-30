#ifndef _QNX_COMPAT_ERRNO_H
#define _QNX_COMPAT_ERRNO_H

int *__get_errno_ptr(void) __attribute__((__const__));
#define errno (*__get_errno_ptr())

#define EOK           0
#define ENOENT        2
#define EINTR         4
#define EBADF         9
#define EAGAIN       11
#define EWOULDBLOCK  EAGAIN
#define ENOMEM       12
#define EACCES       13
#define EFAULT       14
#define EINVAL       22
#define EPIPE        32
#define ENOSYS       89

#endif
