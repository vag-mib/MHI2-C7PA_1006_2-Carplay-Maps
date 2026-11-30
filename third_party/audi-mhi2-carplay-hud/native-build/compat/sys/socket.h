#ifndef _QNX_COMPAT_SYS_SOCKET_H
#define _QNX_COMPAT_SYS_SOCKET_H

#include <sys/types.h>

#define SOCK_STREAM 1
#define SOCK_DGRAM  2
#define SOCK_RAW    3

#define AF_UNSPEC 0
#define AF_UNIX   1
#define AF_INET   2
#define AF_INET6  24

#define PF_UNSPEC AF_UNSPEC
#define PF_UNIX   AF_UNIX
#define PF_INET   AF_INET
#define PF_INET6  AF_INET6

#define SHUT_RD   0
#define SHUT_WR   1
#define SHUT_RDWR 2

#define SOL_SOCKET 0xffff

#define SO_REUSEADDR 0x0004
#define SO_KEEPALIVE 0x0008
#define SO_RCVTIMEO  0x1006
#define SO_SNDTIMEO  0x1005

struct sockaddr {
    uint8_t sa_len;
    sa_family_t sa_family;
    char sa_data[14];
};

struct sockaddr_storage {
    uint8_t ss_len;
    sa_family_t ss_family;
    char __data[126];
};

int socket(int __domain, int __type, int __protocol);
int connect(int __fd, const struct sockaddr *__addr, socklen_t __len);
int bind(int __fd, const struct sockaddr *__addr, socklen_t __len);
int listen(int __fd, int __backlog);
int accept(int __fd, struct sockaddr *__addr, socklen_t *__len);
int shutdown(int __fd, int __how);
ssize_t send(int __fd, const void *__buf, size_t __n, int __flags);
ssize_t recv(int __fd, void *__buf, size_t __n, int __flags);
ssize_t sendto(int __fd, const void *__buf, size_t __n, int __flags,
               const struct sockaddr *__addr, socklen_t __len);
ssize_t recvfrom(int __fd, void *__buf, size_t __n, int __flags,
                 struct sockaddr *__addr, socklen_t *__len);
int setsockopt(int __fd, int __level, int __optname, const void *__val,
               socklen_t __len);
int getsockopt(int __fd, int __level, int __optname, void *__val,
               socklen_t *__len);

#endif
