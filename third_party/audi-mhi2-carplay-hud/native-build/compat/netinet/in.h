#ifndef _QNX_COMPAT_NETINET_IN_H
#define _QNX_COMPAT_NETINET_IN_H

#include <sys/types.h>
#include <sys/socket.h>

#define IPPROTO_IP  0
#define IPPROTO_ICMP 1
#define IPPROTO_TCP 6
#define IPPROTO_UDP 17

#define INADDR_ANY       ((in_addr_t)0x00000000)
#define INADDR_LOOPBACK  ((in_addr_t)0x7f000001)
#define INADDR_BROADCAST ((in_addr_t)0xffffffff)

struct in_addr {
    in_addr_t s_addr;
} __attribute__((__packed__));

struct sockaddr_in {
    uint8_t sin_len;
    sa_family_t sin_family;
    in_port_t sin_port;
    struct in_addr sin_addr;
    int8_t sin_zero[8];
};

uint16_t htons(uint16_t __hostshort);
uint16_t ntohs(uint16_t __netshort);
uint32_t htonl(uint32_t __hostlong);
uint32_t ntohl(uint32_t __netlong);

#endif
