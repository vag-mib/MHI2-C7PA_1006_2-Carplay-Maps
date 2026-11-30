#ifndef _QNX_COMPAT_DLFCN_H
#define _QNX_COMPAT_DLFCN_H

#define RTLD_LAZY    0x0001
#define RTLD_NOW     0x0002
#define RTLD_NOLOAD  0x0004
#define RTLD_GLOBAL  0x0100
#define RTLD_LOCAL   0x0200
#define RTLD_DEFAULT ((void *)-2)
#define RTLD_NEXT    ((void *)-3)

void *dlopen(const char *__path, int __mode);
int dlclose(void *__handle);
void *dlsym(void *__handle, const char *__name);
char *dlerror(void);

#endif
