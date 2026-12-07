/* SPDX-License-Identifier: GPL-3.0-only
 * Retain the owner's existing decoder, window management and map renderer.
 * This preload is supplied to the CarPlay stream-player command only.
 */
#include <stdint.h>
#include <stdio.h>
#include <time.h>
#include <dlfcn.h>
#include <pthread.h>
#include <EGL/egl.h>
#include <GLES2/gl2.h>
#define LOG(...) do { fprintf(stderr, "[C7PA overlay] "); fprintf(stderr, __VA_ARGS__); fputc('\n', stderr); } while (0)
#define LOGE(...) LOG(__VA_ARGS__)
#include "player/speed_overlay.h"
#include "player/speed_limit_overlay.h"

struct Attrib {
    GLint size, type, normalized, stride, buffer, enabled;
    void *pointer;
    void save(GLuint n) {
        glGetVertexAttribiv(n, GL_VERTEX_ATTRIB_ARRAY_SIZE, &size);
        glGetVertexAttribiv(n, GL_VERTEX_ATTRIB_ARRAY_TYPE, &type);
        glGetVertexAttribiv(n, GL_VERTEX_ATTRIB_ARRAY_NORMALIZED, &normalized);
        glGetVertexAttribiv(n, GL_VERTEX_ATTRIB_ARRAY_STRIDE, &stride);
        glGetVertexAttribiv(n, GL_VERTEX_ATTRIB_ARRAY_BUFFER_BINDING, &buffer);
        glGetVertexAttribiv(n, GL_VERTEX_ATTRIB_ARRAY_ENABLED, &enabled);
        glGetVertexAttribPointerv(n, GL_VERTEX_ATTRIB_ARRAY_POINTER, &pointer);
    }
    void restore(GLuint n) const {
        glBindBuffer(GL_ARRAY_BUFFER, buffer);
        glVertexAttribPointer(n, size, type, normalized, stride, pointer);
        if (enabled) glEnableVertexAttribArray(n); else glDisableVertexAttribArray(n);
    }
};
struct GLState {
    GLint program, active, texture0, texture3, buffer, unpack, viewport[4];
    GLint srcRGB, dstRGB, srcAlpha, dstAlpha, eqRGB, eqAlpha;
    GLboolean blend, depth, scissor, cull, stencil, mask[4];
    Attrib attrib[2];
    void save() {
        glGetIntegerv(GL_CURRENT_PROGRAM, &program);
        glGetIntegerv(GL_ACTIVE_TEXTURE, &active);
        glActiveTexture(GL_TEXTURE0); glGetIntegerv(GL_TEXTURE_BINDING_2D, &texture0);
        glActiveTexture(GL_TEXTURE3); glGetIntegerv(GL_TEXTURE_BINDING_2D, &texture3);
        glGetIntegerv(GL_ARRAY_BUFFER_BINDING, &buffer);
        glGetIntegerv(GL_UNPACK_ALIGNMENT, &unpack);
        glGetIntegerv(GL_VIEWPORT, viewport);
        glGetIntegerv(GL_BLEND_SRC_RGB, &srcRGB); glGetIntegerv(GL_BLEND_DST_RGB, &dstRGB);
        glGetIntegerv(GL_BLEND_SRC_ALPHA, &srcAlpha); glGetIntegerv(GL_BLEND_DST_ALPHA, &dstAlpha);
        glGetIntegerv(GL_BLEND_EQUATION_RGB, &eqRGB); glGetIntegerv(GL_BLEND_EQUATION_ALPHA, &eqAlpha);
        blend = glIsEnabled(GL_BLEND); depth = glIsEnabled(GL_DEPTH_TEST);
        scissor = glIsEnabled(GL_SCISSOR_TEST); cull = glIsEnabled(GL_CULL_FACE);
        stencil = glIsEnabled(GL_STENCIL_TEST); glGetBooleanv(GL_COLOR_WRITEMASK, mask);
        attrib[0].save(0); attrib[1].save(1);
        glActiveTexture(active);
    }
    void prepare(int w, int h) {
        glBindBuffer(GL_ARRAY_BUFFER, 0); glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
        glDisable(GL_DEPTH_TEST); glDisable(GL_SCISSOR_TEST); glDisable(GL_CULL_FACE); glDisable(GL_STENCIL_TEST);
        glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
        glBlendEquationSeparate(GL_FUNC_ADD, GL_FUNC_ADD);
        glViewport(0, 0, w, h);
    }
    static void toggle(GLenum v, GLboolean enabled) { if (enabled) glEnable(v); else glDisable(v); }
    void restore() {
        attrib[0].restore(0); attrib[1].restore(1);
        glBindBuffer(GL_ARRAY_BUFFER, buffer);
        glActiveTexture(GL_TEXTURE3); glBindTexture(GL_TEXTURE_2D, texture3);
        glActiveTexture(GL_TEXTURE0); glBindTexture(GL_TEXTURE_2D, texture0);
        glActiveTexture(active); glUseProgram(program); glPixelStorei(GL_UNPACK_ALIGNMENT, unpack);
        glBlendFuncSeparate(srcRGB, dstRGB, srcAlpha, dstAlpha);
        glBlendEquationSeparate(eqRGB, eqAlpha);
        toggle(GL_BLEND, blend); toggle(GL_DEPTH_TEST, depth); toggle(GL_SCISSOR_TEST, scissor);
        toggle(GL_CULL_FACE, cull); toggle(GL_STENCIL_TEST, stencil);
        glColorMask(mask[0], mask[1], mask[2], mask[3]);
        glViewport(viewport[0], viewport[1], viewport[2], viewport[3]);
    }
};
static pthread_mutex_t draw_lock = PTHREAD_MUTEX_INITIALIZER;
static EGLContext owner = EGL_NO_CONTEXT;
static int disabled;
typedef EGLBoolean (*Swap)(EGLDisplay, EGLSurface);
static Swap real_swap;

extern "C" EGLBoolean eglSwapBuffers(EGLDisplay display, EGLSurface surface) {
    if (!real_swap) {
        real_swap = (Swap)dlsym(RTLD_NEXT, "eglSwapBuffers");
        if (!real_swap) {
            void *lib = dlopen("libEGL.so.1", RTLD_NOW | RTLD_LOCAL);
            if (lib) real_swap = (Swap)dlsym(lib, "eglSwapBuffers");
        }
        if (!real_swap || real_swap == &eglSwapBuffers) {
            LOGE("cannot resolve original eglSwapBuffers");
            return EGL_FALSE;
        }
        LOG("V1.1 / 0.2.0 hooked existing stream-player; fuel is ESTIMATED; native speed limit enabled");
    }
    if (!disabled && pthread_mutex_trylock(&draw_lock) == 0) {
        EGLContext current = eglGetCurrentContext();
        GLint fb = 0;
        glGetIntegerv(GL_FRAMEBUFFER_BINDING, &fb);
        EGLint w = 0, h = 0;
        if (current != EGL_NO_CONTEXT && fb == 0 &&
            eglQuerySurface(display, surface, EGL_WIDTH, &w) &&
            eglQuerySurface(display, surface, EGL_HEIGHT, &h) && w >= 320 && w <= 2048 && h >= 120 && h <= 1024) {
            if (owner == EGL_NO_CONTEXT) owner = current;
            if (current == owner) {
                struct timespec ts;
                if (clock_gettime(CLOCK_MONOTONIC, &ts) == 0) {
                    GLState saved; saved.save(); saved.prepare(w, h);
                    uint64_t now=(uint64_t)ts.tv_sec * 1000000ULL + ts.tv_nsec / 1000ULL;
                    speed_overlay_draw(w, h, now);
                    speed_limit_overlay_draw(w, h, now);
                    saved.restore();
                }
            } else { disabled = 1; LOG("context changed, overlay disabled; map continues"); }
        }
        pthread_mutex_unlock(&draw_lock);
    }
    return real_swap(display, surface);
}
