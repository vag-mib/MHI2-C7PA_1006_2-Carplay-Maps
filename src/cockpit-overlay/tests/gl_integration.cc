// GPL-3.0-only. Actual GLES2 shader and full player GL-state preservation.
#include "overlay_hook.cc"
#include <stdlib.h>
static int assertions;
static void check(const char *name, bool ok) {
    if (!ok) { fprintf(stderr,"FAIL %s EGL=%x GL=%x\n",name,eglGetError(),glGetError());exit(1); }
    assertions++;
}
static void put(const char *p, const char *s) { FILE *f=fopen(p,"w");check("open data",f!=NULL);fputs(s,f);fclose(f); }
int main() {
    typedef EGLDisplay (*PlatformDisplay)(EGLenum,void*,const EGLint*);
    PlatformDisplay getDisplay=(PlatformDisplay)eglGetProcAddress("eglGetPlatformDisplayEXT");
    check("platform entry",getDisplay!=NULL);
    EGLDisplay display=getDisplay(0x31dd,NULL,NULL); // Mesa surfaceless, isolated PC test
    check("initialize",eglInitialize(display,NULL,NULL)==EGL_TRUE);
    check("GLES",eglBindAPI(EGL_OPENGL_ES_API)==EGL_TRUE);
    EGLint cfg[]={EGL_SURFACE_TYPE,EGL_PBUFFER_BIT,EGL_RENDERABLE_TYPE,EGL_OPENGL_ES2_BIT,EGL_RED_SIZE,8,EGL_GREEN_SIZE,8,EGL_BLUE_SIZE,8,EGL_ALPHA_SIZE,8,EGL_NONE};
    EGLConfig config;EGLint count;
    check("choose config",eglChooseConfig(display,cfg,&config,1,&count)&&count==1);
    EGLint size[]={EGL_WIDTH,800,EGL_HEIGHT,298,EGL_NONE};
    EGLSurface surface=eglCreatePbufferSurface(display,config,size);check("surface",surface!=EGL_NO_SURFACE);
    EGLint ca[]={EGL_CONTEXT_CLIENT_VERSION,2,EGL_NONE};
    EGLContext context=eglCreateContext(display,config,EGL_NO_CONTEXT,ca);check("context",context!=EGL_NO_CONTEXT);
    check("current",eglMakeCurrent(display,surface,surface,context)==EGL_TRUE);
    glClearColor(.2f,.3f,.4f,1);glClear(GL_COLOR_BUFFER_BIT);
    GLuint tex[2];glGenTextures(2,tex);
    glActiveTexture(GL_TEXTURE0);glBindTexture(GL_TEXTURE_2D,tex[0]);
    glActiveTexture(GL_TEXTURE3);glBindTexture(GL_TEXTURE_2D,tex[1]);
    glActiveTexture(GL_TEXTURE2);
    GLuint buffer;glGenBuffers(1,&buffer);glBindBuffer(GL_ARRAY_BUFFER,buffer);glBufferData(GL_ARRAY_BUFFER,256,NULL,GL_STATIC_DRAW);
    glVertexAttribPointer(0,3,GL_FLOAT,GL_FALSE,24,(void*)8);glEnableVertexAttribArray(0);
    glVertexAttribPointer(1,2,GL_SHORT,GL_TRUE,12,(void*)16);glDisableVertexAttribArray(1);
    glEnable(GL_BLEND);glBlendFuncSeparate(GL_ONE,GL_ZERO,GL_DST_ALPHA,GL_ONE_MINUS_SRC_ALPHA);
    glBlendEquationSeparate(GL_FUNC_SUBTRACT,GL_FUNC_REVERSE_SUBTRACT);
    glEnable(GL_DEPTH_TEST);glEnable(GL_CULL_FACE);glEnable(GL_STENCIL_TEST);glEnable(GL_SCISSOR_TEST);glScissor(0,0,10,10);
    glColorMask(GL_FALSE,GL_TRUE,GL_FALSE,GL_TRUE);glViewport(17,23,100,90);glPixelStorei(GL_UNPACK_ALIGNMENT,8);
    put(SO_FILE,"45 1\n");put(SO_FUEL_FILE,"87 50 1\n");
    put(SL_FILE,"50 1 1\n");
    GLState before,after;memset(&before,0,sizeof(before));memset(&after,0,sizeof(after));before.save();
    check("original swap forwarded",eglSwapBuffers(display,surface)==EGL_TRUE);
    after.save();check("all modified GL state restored",memcmp(&before,&after,sizeof(before))==0);
    check("real GLSL linked",so_state==1&&glIsProgram(so_prog));
    check("both data boxes drawn",so_visible&&so_fvisible&&so_speed==45&&so_flit==50);
    check("native limit circle drawn",sl_visible&&sl_value==50&&sl_source==1);
    check("no GL errors",glGetError()==GL_NO_ERROR);
    unsigned char pixel[4];glReadPixels(183,20,1,1,GL_RGBA,GL_UNSIGNED_BYTE,pixel);
    check("box background rendered into actual surface",pixel[0]<40&&pixel[2]<60);
    glReadPixels(sl_left+3,298-sl_top-sl_size/2,1,1,GL_RGBA,GL_UNSIGNED_BYTE,pixel);
    check("actual red circular border",pixel[0]>150&&pixel[1]<80&&pixel[2]<80);
    unsigned char *pixels=(unsigned char*)malloc(800*298*4);
    glReadPixels(0,0,800,298,GL_RGBA,GL_UNSIGNED_BYTE,pixels);
    FILE *f=fopen("preview-gl.rgba","wb");check("preview file",f!=NULL);fwrite(pixels,1,800*298*4,f);fclose(f);free(pixels);
    put(SL_FILE,"-1 0 2\n");sl_check=0;
    check("invalid native limit swap forwarded",eglSwapBuffers(display,surface)==EGL_TRUE);
    check("invalid native data hides only circle",!sl_visible&&so_visible&&so_fvisible);
    put(SO_OFF,"");so_last_check=0;sl_check=0;
    check("off swap still forwarded",eglSwapBuffers(display,surface)==EGL_TRUE);
    check("off hides overlay",!so_visible&&!so_fvisible);
    check("off hides circle",!sl_visible);
    after.save();check("off frame preserves GL state",memcmp(&before,&after,sizeof(before))==0);
    printf("REAL_GLES_TESTS_PASSED=%d\n",assertions);
    return 0;
}
