/*
 * tr_scaler.c — Zero-CRT GPU-accelerated scaler DLL for Tenka Ran (RGSS3).
 *
 * Replaces CPU GDI StretchDIBits with hardware GPU scaling on an owned child window:
 *   1. Direct3D 9 (DXVK Vulkan on Proton/SteamOS, native D3D9 on Windows)
 *   2. OpenGL 1.2+ (WGL/GLX/EGL hardware fallback)
 *   3. Returns 0 so options.rb falls back cleanly to GDI StretchDIBits if no GPU is available.
 *
 * Imports only KERNEL32.dll, USER32.dll, GDI32.dll (d3d9.dll & opengl32.dll loaded dynamically).
 * Build: make (i686-w64-mingw32-gcc -O2 -Wall -Wextra -fno-ident -fno-builtin -shared -nostdlib)
 */

#define WIN32_LEAN_AND_MEAN
#define COBJMACROS
#include <windows.h>
#include <d3d9.h>
#include <GL/gl.h>
#include <stdint.h>

/* Keep transparency and dark colors. Only neutral near-blacks turn black. */
__declspec(dllexport) void WINAPI tr_oled(uint32_t *pixels, unsigned count) {
    if (!pixels) return;
    for (unsigned i = 0; i < count; ++i) {
        uint32_t px = pixels[i];
        if ((px & 255u) <= 12 && ((px >> 8) & 255u) <= 12 && ((px >> 16) & 255u) <= 12)
            pixels[i] = px & 0xff000000u;
    }
}

#ifndef GL_BGRA_EXT
#define GL_BGRA_EXT 0x80E1
#endif
#ifndef GL_CLAMP_TO_EDGE
#define GL_CLAMP_TO_EDGE 0x812F
#endif
#ifndef D3DCREATE_NOWINDOWCHANGES
#define D3DCREATE_NOWINDOWCHANGES 0x00000800L
#endif

/* =========================================================================
 * Zero-CRT helpers
 * ========================================================================= */
static void zero_mem(void *p, size_t n) {
    unsigned char *b = (unsigned char *)p;
    while (n--) *b++ = 0;
}

static void copy_u32(uint32_t *dst, const uint32_t *src, int n) {
    for (int i = 0; i < n; i++) dst[i] = src[i];
}

static int next_pow2(int v) {
    int p = 1;
    while (p < v && p < 16384) p <<= 1;
    return p;
}

static BOOL str_contains_ci(const char *hay, const char *needle) {
    if (!hay || !needle || !*needle) return FALSE;
    for (int i = 0; hay[i]; i++) {
        int j = 0;
        while (needle[j]) {
            char a = hay[i + j];
            char b = needle[j];
            if (!a) return FALSE;
            if (a >= 'A' && a <= 'Z') a = (char)(a + 32);
            if (b >= 'A' && b <= 'Z') b = (char)(b + 32);
            if (a != b) break;
            j++;
        }
        if (!needle[j]) return TRUE;
    }
    return FALSE;
}

/* =========================================================================
 * Owned Child Window (CS_OWNDC, black background, mouse-transparent)
 * ========================================================================= */
static const char SCALER_CLASS[] = "TRScalerWnd";
static BOOL g_class_reg = FALSE;
static HWND g_parent = NULL;
static HWND g_child = NULL;
static BOOL g_child_visible = FALSE;
static int g_child_w = 0;
static int g_child_h = 0;

static LRESULT CALLBACK scaler_wndproc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    if (msg == WM_ERASEBKGND) {
        return 1;
    }
    if (msg == WM_NCHITTEST) {
        return HTTRANSPARENT;
    }
    if (msg == WM_PAINT) {
        PAINTSTRUCT ps;
        BeginPaint(hwnd, &ps);
        EndPaint(hwnd, &ps);
        return 0;
    }
    return DefWindowProcA(hwnd, msg, wp, lp);
}

static void shutdown_backends(void);

static HWND ensure_child(HWND parent, int cw, int ch) {
    if (!parent || !IsWindow(parent)) return NULL;
    if (g_child && (g_parent != parent || !IsWindow(g_child))) {
        shutdown_backends();
        if (IsWindow(g_child)) DestroyWindow(g_child);
        g_child = NULL;
        g_parent = NULL;
        g_child_visible = FALSE;
        g_child_w = 0;
        g_child_h = 0;
    }

    if (!g_class_reg) {
        WNDCLASSA wc;
        zero_mem(&wc, sizeof(wc));
        wc.style = CS_OWNDC | CS_HREDRAW | CS_VREDRAW;
        wc.lpfnWndProc = scaler_wndproc;
        wc.hInstance = GetModuleHandleA(NULL);
        wc.hbrBackground = (HBRUSH)GetStockObject(BLACK_BRUSH);
        wc.lpszClassName = SCALER_CLASS;
        if (RegisterClassA(&wc) || GetLastError() == ERROR_CLASS_ALREADY_EXISTS) {
            g_class_reg = TRUE;
        } else {
            return NULL;
        }
    }

    if (!g_child) {
        LONG st = GetWindowLongA(parent, GWL_STYLE);
        if ((st & WS_CLIPCHILDREN) == 0) {
            SetWindowLongA(parent, GWL_STYLE, st | WS_CLIPCHILDREN);
        }
        g_child = CreateWindowExA(
            0, SCALER_CLASS, "",
            WS_CHILD | WS_DISABLED,
            0, 0, cw, ch,
            parent, NULL, GetModuleHandleA(NULL), NULL);
        if (!g_child) return NULL;
        g_parent = parent;
        g_child_visible = FALSE;
        g_child_w = cw;
        g_child_h = ch;
    }

    if (g_child_w != cw || g_child_h != ch) {
        MoveWindow(g_child, 0, 0, cw, ch, FALSE);
        g_child_w = cw;
        g_child_h = ch;
    }
    if (!g_child_visible) {
        ShowWindow(g_child, SW_SHOWNOACTIVATE);
        g_child_visible = TRUE;
    }
    return g_child;
}

static void compute_dest_rect(int sw, int sh, int cw, int ch, int keep_aspect,
                              int *ox, int *oy, int *ow, int *oh) {
    if (keep_aspect && sw > 0 && sh > 0) {
        int dw, dh;
        if (cw * sh <= ch * sw) {
            dw = cw;
            dh = (cw * sh) / sw;
        } else {
            dh = ch;
            dw = (ch * sw) / sh;
        }
        *ox = (cw - dw) / 2;
        *oy = (ch - dh) / 2;
        *ow = dw;
        *oh = dh;
    } else {
        *ox = 0;
        *oy = 0;
        *ow = cw;
        *oh = ch;
    }
}

/* =========================================================================
 * Backend 1: Direct3D 9 (DXVK Vulkan on Proton/SteamOS, native D3D9 on Windows)
 * ========================================================================= */
typedef IDirect3D9 *(WINAPI *PFN_Direct3DCreate9)(UINT sdk_ver);

typedef struct {
    float x, y, z, rhw;
    float u, v;
} QuadVertex;

static HMODULE            g_d3d_mod = NULL;
static IDirect3D9        *g_d3d = NULL;
static IDirect3DDevice9  *g_d3d_dev = NULL;
static IDirect3DTexture9 *g_d3d_tex = NULL;
static BOOL               g_d3d_unavailable = FALSE;
static BOOL               g_d3d_lost = FALSE;
static BOOL               g_d3d_npot = FALSE;
static int                g_d3d_w = 0;
static int                g_d3d_h = 0;
static int                g_d3d_tex_w = 0;
static int                g_d3d_tex_h = 0;

static void d3d_shutdown(void) {
    if (g_d3d_tex) { IDirect3DTexture9_Release(g_d3d_tex); g_d3d_tex = NULL; }
    if (g_d3d_dev) { IDirect3DDevice9_Release(g_d3d_dev); g_d3d_dev = NULL; }
    if (g_d3d)     { IDirect3D9_Release(g_d3d); g_d3d = NULL; }
    g_d3d_w = g_d3d_h = g_d3d_tex_w = g_d3d_tex_h = 0;
    g_d3d_lost = FALSE;
}

static void d3d_fill_pp(D3DPRESENT_PARAMETERS *pp, HWND hwnd, int cw, int ch) {
    zero_mem(pp, sizeof(*pp));
    pp->BackBufferWidth = (UINT)cw;
    pp->BackBufferHeight = (UINT)ch;
    pp->BackBufferFormat = D3DFMT_UNKNOWN;
    pp->BackBufferCount = 1;
    pp->SwapEffect = D3DSWAPEFFECT_DISCARD;
    pp->hDeviceWindow = hwnd;
    pp->Windowed = TRUE;
    pp->PresentationInterval = D3DPRESENT_INTERVAL_IMMEDIATE;
}

static BOOL d3d_ensure_texture(int sw, int sh) {
    int tw = g_d3d_npot ? sw : next_pow2(sw);
    int th = g_d3d_npot ? sh : next_pow2(sh);
    if (g_d3d_tex && g_d3d_tex_w == tw && g_d3d_tex_h == th) return TRUE;
    if (g_d3d_tex) { IDirect3DTexture9_Release(g_d3d_tex); g_d3d_tex = NULL; }
    HRESULT hr = IDirect3DDevice9_CreateTexture(
        g_d3d_dev, (UINT)tw, (UINT)th, 1,
        D3DUSAGE_DYNAMIC, D3DFMT_X8R8G8B8, D3DPOOL_DEFAULT,
        &g_d3d_tex, NULL);
    if (FAILED(hr) || !g_d3d_tex) {
        g_d3d_tex = NULL;
        g_d3d_tex_w = g_d3d_tex_h = 0;
        return FALSE;
    }
    g_d3d_tex_w = tw;
    g_d3d_tex_h = th;
    return TRUE;
}

static BOOL d3d_init(HWND hwnd, int cw, int ch) {
    if (g_d3d_unavailable) return FALSE;
    if (!g_d3d_mod) {
        g_d3d_mod = LoadLibraryA("d3d9.dll");
        if (!g_d3d_mod) { g_d3d_unavailable = TRUE; return FALSE; }
    }
    PFN_Direct3DCreate9 pCreate = (PFN_Direct3DCreate9)(void *)GetProcAddress(g_d3d_mod, "Direct3DCreate9");
    if (!pCreate) { g_d3d_unavailable = TRUE; return FALSE; }

    g_d3d = pCreate(D3D_SDK_VERSION);
    if (!g_d3d) { g_d3d_unavailable = TRUE; return FALSE; }

    D3DCAPS9 caps;
    zero_mem(&caps, sizeof(caps));
    if (SUCCEEDED(IDirect3D9_GetDeviceCaps(g_d3d, D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, &caps))) {
        g_d3d_npot = ((caps.TextureCaps & D3DPTEXTURECAPS_POW2) == 0);
    } else {
        g_d3d_npot = FALSE;
    }

    D3DPRESENT_PARAMETERS pp;
    d3d_fill_pp(&pp, hwnd, cw, ch);
    DWORD base_flags = D3DCREATE_FPU_PRESERVE | D3DCREATE_NOWINDOWCHANGES;
    HRESULT hr = IDirect3D9_CreateDevice(
        g_d3d, D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, hwnd,
        D3DCREATE_HARDWARE_VERTEXPROCESSING | base_flags, &pp, &g_d3d_dev);
    if (FAILED(hr) || !g_d3d_dev) {
        hr = IDirect3D9_CreateDevice(
            g_d3d, D3DADAPTER_DEFAULT, D3DDEVTYPE_HAL, hwnd,
            D3DCREATE_SOFTWARE_VERTEXPROCESSING | base_flags, &pp, &g_d3d_dev);
    }
    if (FAILED(hr) || !g_d3d_dev) {
        d3d_shutdown();
        g_d3d_unavailable = TRUE;
        return FALSE;
    }
    g_d3d_w = cw;
    g_d3d_h = ch;
    g_d3d_lost = FALSE;
    return TRUE;
}

static BOOL d3d_present(HWND hwnd, const void *pixels, int sw, int sh,
                        int cw, int ch, int keep_aspect, int smooth) {
    if (!g_d3d_dev) {
        if (!d3d_init(hwnd, cw, ch)) return FALSE;
    }

    if (g_d3d_lost || g_d3d_w != cw || g_d3d_h != ch) {
        if (g_d3d_lost) {
            HRESULT coop = IDirect3DDevice9_TestCooperativeLevel(g_d3d_dev);
            if (coop == D3DERR_DEVICELOST) return TRUE;
        }
        if (g_d3d_tex) { IDirect3DTexture9_Release(g_d3d_tex); g_d3d_tex = NULL; }
        g_d3d_tex_w = g_d3d_tex_h = 0;
        D3DPRESENT_PARAMETERS pp;
        d3d_fill_pp(&pp, hwnd, cw, ch);
        HRESULT hr = IDirect3DDevice9_Reset(g_d3d_dev, &pp);
        if (FAILED(hr)) {
            if (hr == D3DERR_DEVICELOST) { g_d3d_lost = TRUE; return TRUE; }
            d3d_shutdown();
            g_d3d_unavailable = TRUE;
            return FALSE;
        }
        g_d3d_w = cw;
        g_d3d_h = ch;
        g_d3d_lost = FALSE;
    }

    if (pixels) {
        if (!d3d_ensure_texture(sw, sh)) {
            d3d_shutdown();
            g_d3d_unavailable = TRUE;
            return FALSE;
        }
        D3DLOCKED_RECT lr;
        if (SUCCEEDED(IDirect3DTexture9_LockRect(g_d3d_tex, 0, &lr, NULL, D3DLOCK_DISCARD))) {
            const uint32_t *src = (const uint32_t *)pixels;
            unsigned char *dst_bytes = (unsigned char *)lr.pBits;
            for (int y = 0; y < sh; y++) {
                uint32_t *row = (uint32_t *)(dst_bytes + (size_t)y * (size_t)lr.Pitch);
                const uint32_t *srow = src + (size_t)y * (size_t)sw;
                copy_u32(row, srow, sw);
                if (g_d3d_tex_w > sw) row[sw] = srow[sw - 1];
            }
            if (g_d3d_tex_h > sh) {
                uint32_t *pad_row = (uint32_t *)(dst_bytes + (size_t)sh * (size_t)lr.Pitch);
                const uint32_t *last_srow = src + (size_t)(sh - 1) * (size_t)sw;
                copy_u32(pad_row, last_srow, sw);
                if (g_d3d_tex_w > sw) pad_row[sw] = last_srow[sw - 1];
            }
            IDirect3DTexture9_UnlockRect(g_d3d_tex, 0);
        }
    }

    IDirect3DDevice9_Clear(g_d3d_dev, 0, NULL, D3DCLEAR_TARGET, 0xFF000000u, 1.0f, 0);

    if (pixels && SUCCEEDED(IDirect3DDevice9_BeginScene(g_d3d_dev))) {
        int dx, dy, dw, dh;
        compute_dest_rect(sw, sh, cw, ch, keep_aspect, &dx, &dy, &dw, &dh);

        /* RGSS3 bitmap pixels are bottom-up (row 0 = bottom); map v_top -> top of quad */
        float u1 = (float)sw / (float)g_d3d_tex_w;
        float v_top = (float)sh / (float)g_d3d_tex_h;
        float x0 = (float)dx - 0.5f;
        float y0 = (float)dy - 0.5f;
        float x1 = (float)(dx + dw) - 0.5f;
        float y1 = (float)(dy + dh) - 0.5f;
        QuadVertex verts[4] = {
            { x0, y0, 0.0f, 1.0f, 0.0f, v_top },
            { x1, y0, 0.0f, 1.0f, u1,   v_top },
            { x0, y1, 0.0f, 1.0f, 0.0f, 0.0f  },
            { x1, y1, 0.0f, 1.0f, u1,   0.0f  }
        };

        DWORD flt = smooth ? D3DTEXF_LINEAR : D3DTEXF_POINT;
        IDirect3DDevice9_SetRenderState(g_d3d_dev, D3DRS_ZENABLE, FALSE);
        IDirect3DDevice9_SetRenderState(g_d3d_dev, D3DRS_LIGHTING, FALSE);
        IDirect3DDevice9_SetRenderState(g_d3d_dev, D3DRS_CULLMODE, D3DCULL_NONE);
        IDirect3DDevice9_SetRenderState(g_d3d_dev, D3DRS_ALPHABLENDENABLE, FALSE);
        IDirect3DDevice9_SetTexture(g_d3d_dev, 0, (IDirect3DBaseTexture9 *)g_d3d_tex);
        IDirect3DDevice9_SetSamplerState(g_d3d_dev, 0, D3DSAMP_MAGFILTER, flt);
        IDirect3DDevice9_SetSamplerState(g_d3d_dev, 0, D3DSAMP_MINFILTER, flt);
        IDirect3DDevice9_SetSamplerState(g_d3d_dev, 0, D3DSAMP_ADDRESSU, D3DTADDRESS_CLAMP);
        IDirect3DDevice9_SetSamplerState(g_d3d_dev, 0, D3DSAMP_ADDRESSV, D3DTADDRESS_CLAMP);
        IDirect3DDevice9_SetFVF(g_d3d_dev, D3DFVF_XYZRHW | D3DFVF_TEX1);
        IDirect3DDevice9_DrawPrimitiveUP(g_d3d_dev, D3DPT_TRIANGLESTRIP, 2, verts, sizeof(QuadVertex));
        IDirect3DDevice9_EndScene(g_d3d_dev);
    }

    HRESULT phr = IDirect3DDevice9_Present(g_d3d_dev, NULL, NULL, NULL, NULL);
    if (phr == D3DERR_DEVICELOST) g_d3d_lost = TRUE;
    return TRUE;
}

/* =========================================================================
 * Backend 2: OpenGL 1.2+ (WGL/GLX/EGL hardware fallback)
 * ========================================================================= */
typedef HGLRC (WINAPI *PFN_wglCreateContext)(HDC);
typedef BOOL  (WINAPI *PFN_wglMakeCurrent)(HDC, HGLRC);
typedef BOOL  (WINAPI *PFN_wglDeleteContext)(HGLRC);
typedef PROC  (WINAPI *PFN_wglGetProcAddress)(LPCSTR);
typedef BOOL  (WINAPI *PFN_wglSwapIntervalEXT)(int);
typedef const GLubyte *(WINAPI *PFN_glGetString)(GLenum);
typedef void (WINAPI *PFN_glViewport)(GLint, GLint, GLsizei, GLsizei);
typedef void (WINAPI *PFN_glClearColor)(GLclampf, GLclampf, GLclampf, GLclampf);
typedef void (WINAPI *PFN_glClear)(GLbitfield);
typedef void (WINAPI *PFN_glEnable)(GLenum);
typedef void (WINAPI *PFN_glDisable)(GLenum);
typedef void (WINAPI *PFN_glGenTextures)(GLsizei, GLuint *);
typedef void (WINAPI *PFN_glBindTexture)(GLenum, GLuint);
typedef void (WINAPI *PFN_glDeleteTextures)(GLsizei, const GLuint *);
typedef void (WINAPI *PFN_glTexParameteri)(GLenum, GLenum, GLint);
typedef void (WINAPI *PFN_glTexImage2D)(GLenum, GLint, GLint, GLsizei, GLsizei, GLint, GLenum, GLenum, const GLvoid *);
typedef void (WINAPI *PFN_glTexSubImage2D)(GLenum, GLint, GLint, GLint, GLsizei, GLsizei, GLenum, GLenum, const GLvoid *);
typedef void (WINAPI *PFN_glPixelStorei)(GLenum, GLint);
typedef void (WINAPI *PFN_glMatrixMode)(GLenum);
typedef void (WINAPI *PFN_glLoadIdentity)(void);
typedef void (WINAPI *PFN_glOrtho)(GLdouble, GLdouble, GLdouble, GLdouble, GLdouble, GLdouble);
typedef void (WINAPI *PFN_glBegin)(GLenum);
typedef void (WINAPI *PFN_glEnd)(void);
typedef void (WINAPI *PFN_glTexCoord2f)(GLfloat, GLfloat);
typedef void (WINAPI *PFN_glVertex2f)(GLfloat, GLfloat);

static HMODULE g_gl_mod = NULL;
static HDC     g_gl_dc = NULL;
static HGLRC   g_gl_rc = NULL;
static GLuint  g_gl_tex = 0;
static BOOL    g_gl_unavailable = FALSE;
static BOOL    g_gl_npot = FALSE;
static int     g_gl_tex_w = 0;
static int     g_gl_tex_h = 0;

static PFN_wglCreateContext   p_wglCreateContext;
static PFN_wglMakeCurrent     p_wglMakeCurrent;
static PFN_wglDeleteContext   p_wglDeleteContext;
static PFN_wglGetProcAddress  p_wglGetProcAddress;
static PFN_glGetString        p_glGetString;
static PFN_glViewport         p_glViewport;
static PFN_glClearColor       p_glClearColor;
static PFN_glClear            p_glClear;
static PFN_glEnable           p_glEnable;
static PFN_glDisable          p_glDisable;
static PFN_glGenTextures      p_glGenTextures;
static PFN_glBindTexture      p_glBindTexture;
static PFN_glDeleteTextures   p_glDeleteTextures;
static PFN_glTexParameteri    p_glTexParameteri;
static PFN_glTexImage2D       p_glTexImage2D;
static PFN_glTexSubImage2D    p_glTexSubImage2D;
static PFN_glPixelStorei      p_glPixelStorei;
static PFN_glMatrixMode       p_glMatrixMode;
static PFN_glLoadIdentity     p_glLoadIdentity;
static PFN_glOrtho            p_glOrtho;
static PFN_glBegin            p_glBegin;
static PFN_glEnd              p_glEnd;
static PFN_glTexCoord2f       p_glTexCoord2f;
static PFN_glVertex2f         p_glVertex2f;

static void gl_shutdown(void) {
    if (g_gl_rc) {
        if (g_gl_dc && p_wglMakeCurrent) p_wglMakeCurrent(g_gl_dc, g_gl_rc);
        if (g_gl_tex && p_glDeleteTextures) {
            p_glDeleteTextures(1, &g_gl_tex);
            g_gl_tex = 0;
        }
        if (p_wglMakeCurrent) p_wglMakeCurrent(NULL, NULL);
        if (p_wglDeleteContext) p_wglDeleteContext(g_gl_rc);
        g_gl_rc = NULL;
    }
    if (g_gl_dc) {
        if (g_child) ReleaseDC(g_child, g_gl_dc);
        g_gl_dc = NULL;
    }
    g_gl_tex_w = g_gl_tex_h = 0;
}

static BOOL gl_load_procs(void) {
    if (p_wglCreateContext) return TRUE;
    g_gl_mod = LoadLibraryA("opengl32.dll");
    if (!g_gl_mod) return FALSE;
    #define LOAD_GL(fn) do { p_##fn = (PFN_##fn)(void *)GetProcAddress(g_gl_mod, #fn); if (!p_##fn) return FALSE; } while (0)
    LOAD_GL(wglCreateContext);
    LOAD_GL(wglMakeCurrent);
    LOAD_GL(wglDeleteContext);
    LOAD_GL(wglGetProcAddress);
    LOAD_GL(glGetString);
    LOAD_GL(glViewport);
    LOAD_GL(glClearColor);
    LOAD_GL(glClear);
    LOAD_GL(glEnable);
    LOAD_GL(glDisable);
    LOAD_GL(glGenTextures);
    LOAD_GL(glBindTexture);
    LOAD_GL(glDeleteTextures);
    LOAD_GL(glTexParameteri);
    LOAD_GL(glTexImage2D);
    LOAD_GL(glTexSubImage2D);
    LOAD_GL(glPixelStorei);
    LOAD_GL(glMatrixMode);
    LOAD_GL(glLoadIdentity);
    LOAD_GL(glOrtho);
    LOAD_GL(glBegin);
    LOAD_GL(glEnd);
    LOAD_GL(glTexCoord2f);
    LOAD_GL(glVertex2f);
    #undef LOAD_GL
    return TRUE;
}

static BOOL gl_init(HWND hwnd) {
    if (g_gl_unavailable) return FALSE;
    if (!gl_load_procs()) { g_gl_unavailable = TRUE; return FALSE; }

    g_gl_dc = GetDC(hwnd);
    if (!g_gl_dc) { g_gl_unavailable = TRUE; return FALSE; }

    PIXELFORMATDESCRIPTOR pfd;
    zero_mem(&pfd, sizeof(pfd));
    pfd.nSize = sizeof(pfd);
    pfd.nVersion = 1;
    pfd.dwFlags = PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER;
    pfd.iPixelType = PFD_TYPE_RGBA;
    pfd.cColorBits = 32;
    pfd.iLayerType = PFD_MAIN_PLANE;

    int pf = ChoosePixelFormat(g_gl_dc, &pfd);
    if (!pf || !SetPixelFormat(g_gl_dc, pf, &pfd)) {
        gl_shutdown();
        g_gl_unavailable = TRUE;
        return FALSE;
    }
    g_gl_rc = p_wglCreateContext(g_gl_dc);
    if (!g_gl_rc || !p_wglMakeCurrent(g_gl_dc, g_gl_rc)) {
        gl_shutdown();
        g_gl_unavailable = TRUE;
        return FALSE;
    }

    /* Skip Microsoft's legacy GL 1.1 software "GDI Generic" renderer (slower than GDI) */
    const char *renderer = (const char *)p_glGetString(GL_RENDERER);
    if (renderer && str_contains_ci(renderer, "GDI Generic")) {
        gl_shutdown();
        g_gl_unavailable = TRUE;
        return FALSE;
    }

    const char *ver = (const char *)p_glGetString(GL_VERSION);
    g_gl_npot = (ver && ver[0] >= '2');

    PFN_wglSwapIntervalEXT pSwapInt = (PFN_wglSwapIntervalEXT)(void *)p_wglGetProcAddress("wglSwapIntervalEXT");
    if (pSwapInt) pSwapInt(0);

    p_glDisable(GL_DEPTH_TEST);
    p_glDisable(GL_BLEND);
    p_glEnable(GL_TEXTURE_2D);
    p_glPixelStorei(GL_UNPACK_ALIGNMENT, 4);
    p_glGenTextures(1, &g_gl_tex);
    p_glBindTexture(GL_TEXTURE_2D, g_gl_tex);
    p_glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    p_glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    return TRUE;
}

static BOOL gl_present(HWND hwnd, const void *pixels, int sw, int sh,
                       int cw, int ch, int keep_aspect, int smooth) {
    if (!g_gl_rc) {
        if (!gl_init(hwnd)) return FALSE;
    }
    if (!p_wglMakeCurrent(g_gl_dc, g_gl_rc)) {
        gl_shutdown();
        if (!gl_init(hwnd) || !p_wglMakeCurrent(g_gl_dc, g_gl_rc)) {
            gl_shutdown();
            g_gl_unavailable = TRUE;
            return FALSE;
        }
    }

    p_glViewport(0, 0, cw, ch);
    p_glClearColor(0.0f, 0.0f, 0.0f, 1.0f);
    p_glClear(GL_COLOR_BUFFER_BIT);

    if (pixels) {
        int tw = g_gl_npot ? sw : next_pow2(sw);
        int th = g_gl_npot ? sh : next_pow2(sh);
        p_glBindTexture(GL_TEXTURE_2D, g_gl_tex);
        if (g_gl_tex_w != tw || g_gl_tex_h != th) {
            p_glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, tw, th, 0, GL_BGRA_EXT, GL_UNSIGNED_BYTE, NULL);
            g_gl_tex_w = tw;
            g_gl_tex_h = th;
        }
        /* Direct zero-copy upload: RGSS3 bitmaps are bottom-up BGRA, matching GL_BGRA_EXT */
        p_glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, sw, sh, GL_BGRA_EXT, GL_UNSIGNED_BYTE, pixels);
        GLint flt = smooth ? GL_LINEAR : GL_NEAREST;
        p_glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, flt);
        p_glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, flt);

        int dx, dy, dw, dh;
        compute_dest_rect(sw, sh, cw, ch, keep_aspect, &dx, &dy, &dw, &dh);
        p_glViewport(dx, ch - dy - dh, dw, dh);
        p_glMatrixMode(GL_PROJECTION);
        p_glLoadIdentity();
        p_glOrtho(0.0, 1.0, 0.0, 1.0, -1.0, 1.0);
        p_glMatrixMode(GL_MODELVIEW);
        p_glLoadIdentity();

        float u1 = (float)sw / (float)g_gl_tex_w;
        float v1 = (float)sh / (float)g_gl_tex_h;
        if (!g_gl_npot && smooth) {
            u1 = ((float)sw - 0.5f) / (float)g_gl_tex_w;
            v1 = ((float)sh - 0.5f) / (float)g_gl_tex_h;
        }
        p_glBegin(GL_QUADS);
        p_glTexCoord2f(0.0f, 0.0f); p_glVertex2f(0.0f, 0.0f);
        p_glTexCoord2f(u1,   0.0f); p_glVertex2f(1.0f, 0.0f);
        p_glTexCoord2f(u1,   v1);   p_glVertex2f(1.0f, 1.0f);
        p_glTexCoord2f(0.0f, v1);   p_glVertex2f(0.0f, 1.0f);
        p_glEnd();
    }

    SwapBuffers(g_gl_dc);
    return TRUE;
}

/* =========================================================================
 * Exported API
 * ========================================================================= */
static int g_active_backend = 0; /* 0=none, 1=D3D9, 2=OpenGL */

static void shutdown_backends(void) {
    d3d_shutdown();
    gl_shutdown();
    g_active_backend = 0;
}

__declspec(dllexport) int WINAPI tr_scaler_present(
    HWND parent, const void *pixels,
    int sw, int sh, int cw, int ch,
    int keep_aspect, int smooth)
{
    if (!parent || cw <= 0 || ch <= 0 || sw <= 0 || sh <= 0) return 0;
    if (g_d3d_unavailable && g_gl_unavailable) {
        if (g_child && g_child_visible && IsWindow(g_child)) {
            ShowWindow(g_child, SW_HIDE);
            g_child_visible = FALSE;
        }
        g_active_backend = 0;
        return 0;
    }
    HWND child = ensure_child(parent, cw, ch);
    if (!child) return 0;

    if (!g_d3d_unavailable && (g_active_backend == 0 || g_active_backend == 1)) {
        if (d3d_present(child, pixels, sw, sh, cw, ch, keep_aspect, smooth)) {
            g_active_backend = 1;
            return 1;
        }
        /* D3D9 failed on this child HWND; recreate a fresh HWND before trying OpenGL */
        d3d_shutdown();
        g_active_backend = 0;
        if (g_child && IsWindow(g_child)) DestroyWindow(g_child);
        g_child = NULL;
        g_child_visible = FALSE;
        g_child_w = g_child_h = 0;
        if (g_gl_unavailable) return 0;
        child = ensure_child(parent, cw, ch);
        if (!child) return 0;
    }
    if (!g_gl_unavailable && (g_active_backend == 0 || g_active_backend == 2)) {
        if (gl_present(child, pixels, sw, sh, cw, ch, keep_aspect, smooth)) {
            g_active_backend = 2;
            return 2;
        }
    }
    /* No GPU backend available: hide our owned window so Ruby GDI fallback can paint cleanly */
    if (g_child && g_child_visible) {
        ShowWindow(g_child, SW_HIDE);
        g_child_visible = FALSE;
    }
    g_active_backend = 0;
    return 0;
}

__declspec(dllexport) void WINAPI tr_scaler_hide(void) {
    if (g_child && g_child_visible && IsWindow(g_child)) {
        ShowWindow(g_child, SW_HIDE);
        g_child_visible = FALSE;
    }
}

__declspec(dllexport) void WINAPI tr_scaler_shutdown(void) {
    shutdown_backends();
    if (g_child && IsWindow(g_child)) {
        DestroyWindow(g_child);
    }
    g_child = NULL;
    g_parent = NULL;
    g_child_visible = FALSE;
    g_child_w = g_child_h = 0;
}

__declspec(dllexport) int WINAPI tr_scaler_backend(void) {
    return g_active_backend;
}

/* =========================================================================
 * XInput Gamepad Poller (loaded dynamically: xinput1_4 -> 1_3 -> 9_1_0)
 * Returns 32-bit mask:
 *   bit 31      : 1 if an XInput controller is connected
 *   bits 0..15  : standard XInput wButtons (DPAD, Start, Back, L3, R3, LB, RB, A, B, X, Y)
 *   bit 16      : LT (> 60)
 *   bit 17      : RT (> 60)
 *   bits 18..21 : Left Stick digital directions (UP, DOWN, LEFT, RIGHT)
 * ========================================================================= */
typedef struct {
    WORD  wButtons;
    BYTE  bLeftTrigger;
    BYTE  bRightTrigger;
    SHORT sThumbLX;
    SHORT sThumbLY;
    SHORT sThumbRX;
    SHORT sThumbRY;
} TR_XI_GAMEPAD;

typedef struct {
    DWORD         dwPacketNumber;
    TR_XI_GAMEPAD Gamepad;
} TR_XI_STATE;

typedef DWORD (WINAPI *PFN_TR_XInputGetState)(DWORD, TR_XI_STATE *);

static PFN_TR_XInputGetState g_xi_get = NULL;
static BOOL  g_xi_checked = FALSE;
static unsigned int g_xi_slots_mask = 0u;
static DWORD g_xi_rescan_tick = 0;

__declspec(dllexport) unsigned int WINAPI tr_gamepad_poll(void) {
    if (!g_xi_checked) {
        g_xi_checked = TRUE;
        HMODULE hm = LoadLibraryA("xinput1_4.dll");
        if (!hm) hm = LoadLibraryA("xinput1_3.dll");
        if (!hm) hm = LoadLibraryA("xinput9_1_0.dll");
        if (hm) g_xi_get = (PFN_TR_XInputGetState)(void *)GetProcAddress(hm, "XInputGetState");
    }
    if (!g_xi_get) return 0u;

    DWORD now = GetTickCount();
    BOOL rescan = (g_xi_rescan_tick == 0u || (now - g_xi_rescan_tick) >= 250u);
    if (rescan) g_xi_rescan_tick = now;

    unsigned int mask = 0u;
    for (int i = 0; i < 4; i++) {
        unsigned int bit = (1u << i);
        if (!rescan && (g_xi_slots_mask & bit) == 0u) continue;
        TR_XI_STATE st;
        if (g_xi_get((DWORD)i, &st) == 0u) {
            g_xi_slots_mask |= bit;
            mask |= 0x80000000u | (unsigned int)st.Gamepad.wButtons;
            if (st.Gamepad.bLeftTrigger > 60)  mask |= 0x00010000u;
            if (st.Gamepad.bRightTrigger > 60) mask |= 0x00020000u;
            int lx = (int)st.Gamepad.sThumbLX;
            int ly = (int)st.Gamepad.sThumbLY;
            if (ly >  14000) mask |= 0x00040000u;
            if (ly < -14000) mask |= 0x00080000u;
            if (lx < -14000) mask |= 0x00100000u;
            if (lx >  14000) mask |= 0x00200000u;
        } else {
            g_xi_slots_mask &= ~bit;
        }
    }
    return mask;
}

static HINSTANCE g_hinst = NULL;

/* =========================================================================
 * RGSS301.dll transparent proxy + drag-and-drop script loader
 *
 * When Game.ini sets `library =tr_scaler.dll`, Game.exe loads this DLL
 * directly (no WINEDLLOVERRIDES needed on Proton/Wine/SteamOS). We forward
 * all 27 RGSS301.dll exports to the untouched `System\RGSS301.dll` and hook
 * `Kernel#rgss_main` right before `RGSSGameMain` so `tr_options.rb` loads
 * immediately before `SceneManager.run` without modifying Scripts.rvdata2.
 * ========================================================================= */
typedef int  (__cdecl *PFN_RGSSSetupRTP)(uintptr_t, uintptr_t, uintptr_t);
typedef void (__cdecl *PFN_RGSSSetupFonts)(void);
typedef void (__cdecl *PFN_RGSSInitialize3)(HMODULE);
typedef int  (__cdecl *PFN_RGSSEval)(const char *);
typedef void (__cdecl *PFN_RGSSGameMain)(HWND, const wchar_t *, const wchar_t *);
typedef void (__cdecl *PFN_RGSSFinalize)(void);

static HMODULE g_rgss3 = NULL;
static PFN_RGSSSetupRTP    p_RGSSSetupRTP    = NULL;
static PFN_RGSSSetupFonts  p_RGSSSetupFonts  = NULL;
static PFN_RGSSInitialize3 p_RGSSInitialize3 = NULL;
static PFN_RGSSEval        p_RGSSEval        = NULL;
static PFN_RGSSGameMain    p_RGSSGameMain    = NULL;
static PFN_RGSSFinalize    p_RGSSFinalize    = NULL;

static FARPROC p_RGSSAddRTPPath      = NULL;
static FARPROC p_RGSSAudioFinalize   = NULL;
static FARPROC p_RGSSAudioInitialize = NULL;
static FARPROC p_RGSSClearRTPPath    = NULL;
static FARPROC p_RGSSErrorMessage    = NULL;
static FARPROC p_RGSSErrorType       = NULL;
static FARPROC p_RGSSGC              = NULL;
static FARPROC p_RGSSGetBool         = NULL;
static FARPROC p_RGSSGetDouble       = NULL;
static FARPROC p_RGSSGetInt          = NULL;
static FARPROC p_RGSSGetPathWithRTP  = NULL;
static FARPROC p_RGSSGetRTPPath      = NULL;
static FARPROC p_RGSSGetStringACP    = NULL;
static FARPROC p_RGSSGetStringUTF16  = NULL;
static FARPROC p_RGSSGetStringUTF8   = NULL;
static FARPROC p_RGSSGetSymbol       = NULL;
static FARPROC p_RGSSGetTable        = NULL;
static FARPROC p_RGSSSetString       = NULL;
static FARPROC p_RGSSSetStringACP    = NULL;
static FARPROC p_RGSSSetStringUTF16  = NULL;
static FARPROC p_RGSSSetStringUTF8   = NULL;

static HMODULE __cdecl ensure_rgss3(void) __attribute__((noinline, used));
static HMODULE __cdecl ensure_rgss3(void) {
    if (g_rgss3) return g_rgss3;
    if (g_hinst) {
        wchar_t path[MAX_PATH + 32];
        DWORD n = GetModuleFileNameW(g_hinst, path, MAX_PATH);
        if (n > 0 && n < MAX_PATH) {
            int slash = -1;
            for (DWORD i = 0; i < n; i++) {
                if (path[i] == L'\\' || path[i] == L'/') slash = (int)i;
            }
            if (slash >= 0) {
                const wchar_t *sub = L"System\\RGSS301.dll";
                int k = slash + 1;
                for (int j = 0; sub[j] && k < (int)(sizeof(path) / sizeof(path[0])) - 1; j++) {
                    path[k++] = sub[j];
                }
                path[k] = L'\0';
                HMODULE h = LoadLibraryW(path);
                if (h == g_hinst) { FreeLibrary(h); h = NULL; }
                g_rgss3 = h;
            }
        }
    }
    if (!g_rgss3) {
        HMODULE h = LoadLibraryW(L"System\\RGSS301.dll");
        if (h == g_hinst) { FreeLibrary(h); h = NULL; }
        g_rgss3 = h;
    }
    if (!g_rgss3) {
        HMODULE h = LoadLibraryW(L"RGSS301.dll");
        if (h == g_hinst) { FreeLibrary(h); h = NULL; }
        g_rgss3 = h;
    }
    if (!g_rgss3) return NULL;

    p_RGSSSetupRTP        = (PFN_RGSSSetupRTP)(void *)GetProcAddress(g_rgss3, "RGSSSetupRTP");
    p_RGSSSetupFonts      = (PFN_RGSSSetupFonts)(void *)GetProcAddress(g_rgss3, "RGSSSetupFonts");
    p_RGSSInitialize3     = (PFN_RGSSInitialize3)(void *)GetProcAddress(g_rgss3, "RGSSInitialize3");
    p_RGSSEval            = (PFN_RGSSEval)(void *)GetProcAddress(g_rgss3, "RGSSEval");
    p_RGSSGameMain        = (PFN_RGSSGameMain)(void *)GetProcAddress(g_rgss3, "RGSSGameMain");
    p_RGSSFinalize        = (PFN_RGSSFinalize)(void *)GetProcAddress(g_rgss3, "RGSSFinalize");

    p_RGSSAddRTPPath      = GetProcAddress(g_rgss3, "RGSSAddRTPPath");
    p_RGSSAudioFinalize   = GetProcAddress(g_rgss3, "RGSSAudioFinalize");
    p_RGSSAudioInitialize = GetProcAddress(g_rgss3, "RGSSAudioInitialize");
    p_RGSSClearRTPPath    = GetProcAddress(g_rgss3, "RGSSClearRTPPath");
    p_RGSSErrorMessage    = GetProcAddress(g_rgss3, "RGSSErrorMessage");
    p_RGSSErrorType       = GetProcAddress(g_rgss3, "RGSSErrorType");
    p_RGSSGC              = GetProcAddress(g_rgss3, "RGSSGC");
    p_RGSSGetBool         = GetProcAddress(g_rgss3, "RGSSGetBool");
    p_RGSSGetDouble       = GetProcAddress(g_rgss3, "RGSSGetDouble");
    p_RGSSGetInt          = GetProcAddress(g_rgss3, "RGSSGetInt");
    p_RGSSGetPathWithRTP  = GetProcAddress(g_rgss3, "RGSSGetPathWithRTP");
    p_RGSSGetRTPPath      = GetProcAddress(g_rgss3, "RGSSGetRTPPath");
    p_RGSSGetStringACP    = GetProcAddress(g_rgss3, "RGSSGetStringACP");
    p_RGSSGetStringUTF16  = GetProcAddress(g_rgss3, "RGSSGetStringUTF16");
    p_RGSSGetStringUTF8   = GetProcAddress(g_rgss3, "RGSSGetStringUTF8");
    p_RGSSGetSymbol       = GetProcAddress(g_rgss3, "RGSSGetSymbol");
    p_RGSSGetTable        = GetProcAddress(g_rgss3, "RGSSGetTable");
    p_RGSSSetString       = GetProcAddress(g_rgss3, "RGSSSetString");
    p_RGSSSetStringACP    = GetProcAddress(g_rgss3, "RGSSSetStringACP");
    p_RGSSSetStringUTF16  = GetProcAddress(g_rgss3, "RGSSSetStringUTF16");
    p_RGSSSetStringUTF8   = GetProcAddress(g_rgss3, "RGSSSetStringUTF8");
    return g_rgss3;
}

static const char TR_BOOTSTRAP_RUBY[] =
    "unless defined?($__tr_dnd_hooked)\n"
    "  $__tr_dnd_hooked = true\n"
    "  $__tr_dnd_in_wrap = false\n"
    "  $__tr_dnd_loaded = false\n"
    "  $__tr_dnd_gen = 0\n"
    "  module ::SceneManager\n"
    "    def self.singleton_method_added(name)\n"
    "      return unless name == :run && !$__tr_dnd_in_wrap && !$__tr_dnd_loaded\n"
    "      $__tr_dnd_in_wrap = true\n"
    "      gen = ($__tr_dnd_gen += 1)\n"
    "      prev = \"__tr_dnd_prev_run_#{gen}\"\n"
    "      (class << self; self; end).class_eval(<<-RUBY)\n"
    "        alias #{prev} run\n"
    "        def run(*args, &blk)\n"
    "          unless $__tr_dnd_loaded\n"
    "            $__tr_dnd_loaded = true\n"
    "            (class << self; self; end).class_eval(\"alias run #{prev}\")\n"
    "            unless defined?(TROptions)\n"
    "              p = File.exist?('tr_options.rb') ? 'tr_options.rb' : 'options.rb'\n"
    "              if File.exist?(p)\n"
    "                s = File.open(p, 'rb') { |f| f.read }\n"
    "                s.force_encoding('UTF-8') if s.respond_to?(:force_encoding)\n"
    "                eval(s, TOPLEVEL_BINDING, p, 1)\n"
    "              end\n"
    "            end\n"
    "            return self.run(*args, &blk)\n"
    "          end\n"
    "          #{prev}(*args, &blk)\n"
    "        end\n"
    "      RUBY\n"
    "      $__tr_dnd_in_wrap = false\n"
    "    end\n"
    "  end\n"
    "end\n";

__declspec(dllexport) int __cdecl RGSSSetupRTP(uintptr_t a, uintptr_t b, uintptr_t c) {
    if (!ensure_rgss3() || !p_RGSSSetupRTP) return 0;
    return p_RGSSSetupRTP(a, b, c);
}

__declspec(dllexport) void __cdecl RGSSSetupFonts(void) {
    if (ensure_rgss3() && p_RGSSSetupFonts) p_RGSSSetupFonts();
}

__declspec(dllexport) void __cdecl RGSSInitialize3(HMODULE hDll) {
    (void)hDll;
    HMODULE real = ensure_rgss3();
    if (real && p_RGSSInitialize3) p_RGSSInitialize3(real);
}

__declspec(dllexport) int __cdecl RGSSEval(const char *code) {
    if (!ensure_rgss3() || !p_RGSSEval) return -1;
    return p_RGSSEval(code);
}

__declspec(dllexport) void __cdecl RGSSGameMain(HWND hWnd, const wchar_t *scripts, const wchar_t *rgssad) {
    if (!ensure_rgss3() || !p_RGSSGameMain) return;
    if (p_RGSSEval) p_RGSSEval(TR_BOOTSTRAP_RUBY);
    p_RGSSGameMain(hWnd, scripts, rgssad);
}

__declspec(dllexport) void __cdecl RGSSFinalize(void) {
    tr_scaler_shutdown();
    if (ensure_rgss3() && p_RGSSFinalize) p_RGSSFinalize();
}

#define DEFINE_RGSS_FWD(name) \
    __declspec(dllexport) __attribute__((naked)) void __cdecl name(void) { \
        __asm__ __volatile__( \
            "movl %0, %%eax\n\t" \
            "testl %%eax, %%eax\n\t" \
            "jnz 1f\n\t" \
            "call %P1\n\t" \
            "movl %0, %%eax\n\t" \
            "testl %%eax, %%eax\n\t" \
            "jz 2f\n\t" \
            "1:\n\t" \
            "jmp *%%eax\n\t" \
            "2:\n\t" \
            "xorl %%eax, %%eax\n\t" \
            "ret\n\t" \
            : : "m"(p_##name), "i"(ensure_rgss3) \
        ); \
    }

DEFINE_RGSS_FWD(RGSSAddRTPPath)
DEFINE_RGSS_FWD(RGSSAudioFinalize)
DEFINE_RGSS_FWD(RGSSAudioInitialize)
DEFINE_RGSS_FWD(RGSSClearRTPPath)
DEFINE_RGSS_FWD(RGSSErrorMessage)
DEFINE_RGSS_FWD(RGSSErrorType)
DEFINE_RGSS_FWD(RGSSGC)
DEFINE_RGSS_FWD(RGSSGetBool)
DEFINE_RGSS_FWD(RGSSGetDouble)
DEFINE_RGSS_FWD(RGSSGetInt)
DEFINE_RGSS_FWD(RGSSGetPathWithRTP)
DEFINE_RGSS_FWD(RGSSGetRTPPath)
DEFINE_RGSS_FWD(RGSSGetStringACP)
DEFINE_RGSS_FWD(RGSSGetStringUTF16)
DEFINE_RGSS_FWD(RGSSGetStringUTF8)
DEFINE_RGSS_FWD(RGSSGetSymbol)
DEFINE_RGSS_FWD(RGSSGetTable)
DEFINE_RGSS_FWD(RGSSSetString)
DEFINE_RGSS_FWD(RGSSSetStringACP)
DEFINE_RGSS_FWD(RGSSSetStringUTF16)
DEFINE_RGSS_FWD(RGSSSetStringUTF8)

BOOL WINAPI DllMain(HINSTANCE hinst, DWORD reason, LPVOID reserved) {
    if (reason == DLL_PROCESS_ATTACH) {
        g_hinst = hinst;
    } else if (reason == DLL_PROCESS_DETACH && reserved == NULL) {
        shutdown_backends();
    }
    return TRUE;
}
