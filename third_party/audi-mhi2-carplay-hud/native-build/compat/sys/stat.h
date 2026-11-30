#ifndef _QNX_COMPAT_SYS_STAT_H
#define _QNX_COMPAT_SYS_STAT_H

#include <sys/types.h>

struct stat {
    ino_t st_ino;
    ino_t st_ino_hi;
    off_t st_size;
    off_t st_size_hi;
    dev_t st_dev;
    dev_t st_rdev;
    uid_t st_uid;
    gid_t st_gid;
    time_t st_mtime;
    time_t st_atime;
    time_t st_ctime;
    mode_t st_mode;
    nlink_t st_nlink;
    blksize_t st_blocksize;
    int32_t st_nblocks;
    blksize_t st_blksize;
    blkcnt_t st_blocks;
    blkcnt_t st_blocks_hi;
};

int stat(const char *__path, struct stat *__buf);
int fstat(int __fd, struct stat *__buf);
int mkdir(const char *__path, mode_t __mode);
int chmod(const char *__path, mode_t __mode);

#endif
