#ifndef _QNX_COMPAT_PTHREAD_H
#define _QNX_COMPAT_PTHREAD_H

#include <stddef.h>
#include <sys/types.h>
#include <time.h>
#include <signal.h>

typedef unsigned int pthread_t;
typedef unsigned int pthread_key_t;

typedef struct {
    unsigned int __count;
    unsigned int __owner;
} pthread_mutex_t;

typedef struct {
    unsigned int __count;
    unsigned int __owner;
} pthread_cond_t;

typedef struct {
    int __active;
    void *__spare;
    int __blockedwriters;
    int __blockedreaders;
    int __heavy;
    pthread_mutex_t __lock;
    pthread_cond_t __rcond;
    pthread_cond_t __wcond;
    unsigned int __owner;
} pthread_rwlock_t;

typedef struct {
    int __once;
    pthread_mutex_t __mutex;
} pthread_once_t;

typedef struct {
    unsigned int __data[8];
} pthread_attr_t;

typedef struct {
    int __data;
} pthread_mutexattr_t;

typedef struct {
    int __data;
} pthread_condattr_t;

typedef struct {
    int __data;
} pthread_rwlockattr_t;

#define PTHREAD_MUTEX_INITIALIZER { 0x80000000U, 0xffffffffU }
#define PTHREAD_COND_INITIALIZER  { 0xfffffffbU, 0xffffffffU }
#define PTHREAD_RWLOCK_INITIALIZER \
    { 0, 0, 0, 0, 0, \
      { 0x80000000U, 0xffffffffU }, \
      { 0xfffffffbU, 0xffffffffU }, \
      { 0xfffffffbU, 0xffffffffU }, \
      0xfffffffeU }
#define PTHREAD_ONCE_INIT { 0, { 0x80000000U, 0xffffffffU } }

int pthread_mutex_init(pthread_mutex_t *__mutex, const pthread_mutexattr_t *__attr);
int pthread_mutex_lock(pthread_mutex_t *__mutex);
int pthread_mutex_unlock(pthread_mutex_t *__mutex);
int pthread_cond_init(pthread_cond_t *__cond, const pthread_condattr_t *__attr);
int pthread_cond_wait(pthread_cond_t *__cond, pthread_mutex_t *__mutex);
int pthread_cond_timedwait(pthread_cond_t *__cond, pthread_mutex_t *__mutex,
                           const struct timespec *__abstime);
int pthread_cond_signal(pthread_cond_t *__cond);
int pthread_cond_broadcast(pthread_cond_t *__cond);
int pthread_rwlock_rdlock(pthread_rwlock_t *__rwlock);
int pthread_rwlock_wrlock(pthread_rwlock_t *__rwlock);
int pthread_rwlock_unlock(pthread_rwlock_t *__rwlock);
int pthread_once(pthread_once_t *__once_control, void (*__init_routine)(void));
int pthread_create(pthread_t *__tid, const pthread_attr_t *__attr,
                   void *(*__start)(void *), void *__arg);
int pthread_join(pthread_t __tid, void **__value);
int pthread_detach(pthread_t __tid);
int pthread_sigmask(int __how, const sigset_t *__set, sigset_t *__oset);

#endif
