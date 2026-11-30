#ifndef _QNX_COMPAT_UNISTD_H
#define _QNX_COMPAT_UNISTD_H

#include <sys/types.h>

#define STDIN_FILENO  0
#define STDOUT_FILENO 1
#define STDERR_FILENO 2

#define F_OK 0
#define X_OK 1
#define W_OK 2
#define R_OK 4

#define SEEK_SET 0
#define SEEK_CUR 1
#define SEEK_END 2

ssize_t read(int __fd, void *__buf, size_t __n);
ssize_t write(int __fd, const void *__buf, size_t __n);
int close(int __fd);
off_t lseek(int __fd, off_t __offset, int __whence);
int usleep(unsigned int __usec);
int access(const char *__path, int __mode);
int unlink(const char *__path);
pid_t getpid(void);
int fsync(int __fd);
unsigned int sleep(unsigned int __sec);

#endif
