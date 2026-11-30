#ifndef _QNX_COMPAT_ARPA_INET_H
#define _QNX_COMPAT_ARPA_INET_H

#include <netinet/in.h>

in_addr_t inet_addr(const char *__cp);
char *inet_ntoa(struct in_addr __in);
int inet_pton(int __af, const char *__src, void *__dst);
const char *inet_ntop(int __af, const void *__src, char *__dst, socklen_t __size);

#endif
