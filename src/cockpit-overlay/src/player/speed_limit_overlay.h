/* SPDX-License-Identifier: GPL-3.0-only
 * V1.1 native-metric speed limit. Uses the existing guarded overlay shader/unit 3.
 * No source record => no sign; complete invalid input clears the old sign.
 */
#pragma once
#define SL_FILE "/tmp/c7pa_overlay_limit"
#define SL_OFF "/tmp/c7pa-speedlimit-off"
static GLuint sl_tex;
static int sl_value=-1, sl_source=0, sl_left=175, sl_top=12, sl_size=56;
static bool sl_enabled=true, sl_visible=false, sl_initialized=false;
static uint64_t sl_check=0;
static so_life sl_life={-1,0,false};
static uint8_t sl_pixels[64*64*4];
static int sl_logs=0;

static void sl_config() {
    FILE *f=fopen(SO_CONF,"r"); if(!f)return;
    char line[80];
    while(fgets(line,sizeof(line),f)) {
        int n;
        if(strncmp(line,"limit=off",9)==0)sl_enabled=false;
        else if(strncmp(line,"limit=on",8)==0)sl_enabled=true;
        else if(sscanf(line,"limit_left=%d",&n)==1 && n>=0 && n<=2000)sl_left=n;
        else if(sscanf(line,"limit_top=%d",&n)==1 && n>=0 && n<=1000)sl_top=n;
        else if(sscanf(line,"limit_size=%d",&n)==1 && n>=32 && n<=96)sl_size=n;
    }
    fclose(f);
}
static void sl_rasterize(int value) {
    // 4x4 coverage sampling keeps the circular edge and red/white border smooth.
    memset(sl_pixels,0,sizeof(sl_pixels));
    for(int y=0;y<64;y++)for(int x=0;x<64;x++) {
        int inner=0,ring=0;
        for(int sy=0;sy<4;sy++)for(int sx=0;sx<4;sx++) {
            float dx=x+(sx+.5f)/4-32,dy=y+(sy+.5f)/4-32,d=dx*dx+dy*dy;
            if(d<=25*25)inner++;else if(d<=31*31)ring++;
        }
        int total=inner+ring;if(!total)continue;
        uint8_t *p=&sl_pixels[(y*64+x)*4];
        p[0]=(inner*255+ring*215)/total;p[1]=(inner*255+ring*25)/total;p[2]=(inner*255+ring*25)/total;p[3]=total*255/16;
    }
    char text[8];snprintf(text,sizeof(text),"%d",value);
    enum{GW=120};uint8_t glyph[GW*SO_DIG_H];memset(glyph,0,sizeof(glyph));
    int offset=0,x0=GW,y0=SO_DIG_H,x1=0,y1=0;
    for(const char *s=text;*s;s++) {
        int d=*s-'0',w=so_dig_w[d];const uint8_t *src=&so_dig_px[so_dig_off[d]];
        for(int y=0;y<SO_DIG_H;y++)for(int x=0;x<w && x+offset<GW;x++) {
            int a=src[y*w+x];if(!a)continue;int xx=x+offset;
            if(a>glyph[y*GW+xx])glyph[y*GW+xx]=a;
            if(xx<x0)x0=xx;if(xx+1>x1)x1=xx+1;if(y<y0)y0=y;if(y+1>y1)y1=y+1;
        }
        offset+=w-4;
    }
    if(x1>x0 && y1>y0) {
        int width=x1-x0,height=y1-y0;
        float scale=40.f/width;if(28.f/height<scale)scale=28.f/height;
        int dw=(int)(width*scale+.5f),dh=(int)(height*scale+.5f);
        int left=(64-dw)/2,top=(64-dh)/2;
        for(int y=0;y<dh;y++)for(int x=0;x<dw;x++) {
            int gx=x0+x*width/dw,gy=y0+y*height/dh,a=glyph[gy*GW+gx];
            uint8_t *p=&sl_pixels[((top+y)*64+left+x)*4];
            p[0]=p[0]*(255-a)/255;p[1]=p[1]*(255-a)/255;p[2]=p[2]*(255-a)/255;
        }
    }
    glActiveTexture(GL_TEXTURE3);glBindTexture(GL_TEXTURE_2D,sl_tex);
    glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA,64,64,0,GL_RGBA,GL_UNSIGNED_BYTE,sl_pixels);
    glActiveTexture(GL_TEXTURE0);
}
static void speed_limit_overlay_draw(int width,int height,uint64_t now) {
    if(so_state!=1)return;
    if(!sl_initialized) {
        sl_config();glActiveTexture(GL_TEXTURE3);so_texture(&sl_tex);glActiveTexture(GL_TEXTURE0);sl_initialized=true;
    }
    if(sl_check==0 || now-sl_check>=300000ULL) {
        sl_check=now;
        long v[3];time_t mt=0;int n=so_read_ints(SL_FILE,v,3,&mt);
        so_alive(&sl_life,n,3,n==3?v[2]:0,mt,now);
        if(n==3) {
            int value=v[0]>=5 && v[0]<=300 && v[0]!=255 && (v[1]==1 || v[1]==2)?(int)v[0]:-1;
            sl_source=value>=0?(int)v[1]:0;
            if(value!=sl_value) {sl_value=value;if(value>=0)sl_rasterize(value);}
        }
        struct stat st;
        bool visible=sl_enabled && sl_life.fresh && sl_value>=0 && stat(SO_OFF,&st)!=0 && stat(SL_OFF,&st)!=0;
        if(visible!=sl_visible && sl_logs++<40) LOG("native limit sign %s value=%d source=%d",visible?"shown":"hidden",sl_value,sl_source);
        sl_visible=visible;
    }
    if(!sl_visible || width<=0 || height<=0)return;
    int size=sl_size;if(size>width)size=width;if(size>height)size=height;
    int left=sl_left,top=sl_top;if(left>width-size)left=width-size;if(top>height-size)top=height-size;
    float l=(float)left/width*2-1,r=(float)(left+size)/width*2-1;
    float t=1-(float)top/height*2,b=1-(float)(top+size)/height*2;
    GLfloat pos[8]={l,t,r,t,r,b,l,b},uv[8]={0,0,1,0,1,1,0,1};
    glUseProgram(so_prog);glActiveTexture(GL_TEXTURE3);glUniform1i(so_smp,3);
    glBindTexture(GL_TEXTURE_2D,sl_tex);glEnable(GL_BLEND);glBlendFunc(GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA);
    glEnableVertexAttribArray(so_pos);glEnableVertexAttribArray(so_uv);
    glVertexAttribPointer(so_pos,2,GL_FLOAT,GL_FALSE,0,pos);glVertexAttribPointer(so_uv,2,GL_FLOAT,GL_FALSE,0,uv);
    glDrawArrays(GL_TRIANGLE_FAN,0,4);
    glDisableVertexAttribArray(so_pos);glDisableVertexAttribArray(so_uv);glDisable(GL_BLEND);glActiveTexture(GL_TEXTURE0);
}
