#ifndef _QNX_COMPAT_STRINGS_H
#define _QNX_COMPAT_STRINGS_H

#include <stddef.h>

int strcasecmp(const char *__a, const char *__b);
int strncasecmp(const char *__a, const char *__b, size_t __n);
int stricmp(const char *__a, const char *__b);

#endif
