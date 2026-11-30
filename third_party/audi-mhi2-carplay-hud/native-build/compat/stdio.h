#ifndef _QNX_COMPAT_STDIO_H
#define _QNX_COMPAT_STDIO_H

#include <stddef.h>
#include <stdarg.h>

typedef struct __qnx_FILE FILE;

int snprintf(char *__s, size_t __n, const char *__fmt, ...);
int vsnprintf(char *__s, size_t __n, const char *__fmt, va_list __ap);
int sprintf(char *__s, const char *__fmt, ...);
int sscanf(const char *__s, const char *__fmt, ...);
int rename(const char *__old, const char *__new);
int remove(const char *__path);

#endif
