#ifndef _QNX_COMPAT_STDLIB_H
#define _QNX_COMPAT_STDLIB_H

#include <stddef.h>

void *malloc(size_t __size);
void *calloc(size_t __n, size_t __size);
void *realloc(void *__p, size_t __size);
void free(void *__p);
void abort(void) __attribute__((__noreturn__));
void exit(int __status) __attribute__((__noreturn__));
char *getenv(const char *__name);
int atoi(const char *__s);
long strtol(const char *__s, char **__end, int __base);
unsigned long strtoul(const char *__s, char **__end, int __base);
unsigned long long strtoull(const char *__s, char **__end, int __base);
int rand(void);
void srand(unsigned int __seed);

#endif
