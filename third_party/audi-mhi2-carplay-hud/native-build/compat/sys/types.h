#ifndef _QNX_COMPAT_SYS_TYPES_H
#define _QNX_COMPAT_SYS_TYPES_H

#include <stddef.h>
#include <stdint.h>

typedef long ssize_t;
typedef long off_t;
typedef long time_t;
typedef long suseconds_t;
typedef long clockid_t;
typedef uint32_t ino_t;
typedef uint32_t dev_t;
typedef uint32_t mode_t;
typedef uint32_t nlink_t;
typedef int32_t blksize_t;
typedef int32_t blkcnt_t;
typedef int pid_t;
typedef unsigned int uid_t;
typedef unsigned int gid_t;
typedef unsigned short in_port_t;
typedef uint32_t in_addr_t;
typedef unsigned char sa_family_t;
typedef int socklen_t;
typedef int pthread_once_bool;

typedef struct _sync_attr {
    int __data;
} sync_attr_t;

#endif
