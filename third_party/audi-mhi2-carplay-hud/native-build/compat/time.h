#ifndef _QNX_COMPAT_TIME_H
#define _QNX_COMPAT_TIME_H

#include <sys/types.h>

struct timespec {
    time_t tv_sec;
    long tv_nsec;
};

struct timeval {
    time_t tv_sec;
    suseconds_t tv_usec;
};

struct tm {
    int tm_sec;
    int tm_min;
    int tm_hour;
    int tm_mday;
    int tm_mon;
    int tm_year;
    int tm_wday;
    int tm_yday;
    int tm_isdst;
    long tm_gmtoff;
    const char *tm_zone;
};

#define CLOCK_REALTIME  0
#define CLOCK_MONOTONIC 2
#define TIMER_ABSTIME   0x80000000u

int clock_gettime(clockid_t __clock_id, struct timespec *__tp);
int clock_settime(clockid_t __clock_id, const struct timespec *__tp);
int nanosleep(const struct timespec *__rqtp, struct timespec *__rmtp);
time_t time(time_t *__tloc);
struct tm *localtime(const time_t *__timer);
struct tm *localtime_r(const time_t *__timer, struct tm *__tm);
struct tm *gmtime(const time_t *__timer);
struct tm *gmtime_r(const time_t *__timer, struct tm *__tm);

#endif
