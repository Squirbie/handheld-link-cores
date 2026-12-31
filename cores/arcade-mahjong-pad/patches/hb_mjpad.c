/* hb_mjpad.c - Mahjong Pad: answers keyboard-only arcade mahjong keys from the gamepad (libretro wrapper core).
 * License: offered under the same terms as the core it wraps - the FinalBurn Neo license when built as fbneo_mj,
 * the MAME license when built as mame2003_plus_mj (both non-commercial). Part of handheld-link-cores. */
/* hb_mjpad — 마작 판 단추를 기기 패드로 (10/27)
 * 진짜 코어(FBNeo · MAME 2003-Plus)는 마작 키(A~N · 깡 · 퐁 · 치 · 리치 · 론)를 키보드로만 읽어서
 * 키보드가 없는 기기에서는 마작을 칠 수 없다. 이 감싸개는 진짜 코어를 dlopen 해 retro_* 를 모두 넘기고,
 * 진짜 코어가 키보드를 물으면 1P 패드로 만든 마작 키를 답한다. 고른 칸은 화면 아래 줄에 그린다.
 *   ←/→ 칸 옮기기(누르고 있으면 되풀이) · ↓ 맨 왼쪽(A) · ↑ 맨 오른쪽(N, 쯔모한 패)
 *   A 고른 칸 누르기(버리기 · 메뉴 고르기) · B 론(쯔모) · X 리치 · Y 퐁 · L 치 · R 깡 · R2 N 바로 · L2 줄 보이기/숨기기
 *   SELECT 동전 · START 시작 — 진짜 코어 그대로
 * 진짜 코어 자리: HB_MJ_REAL(컴파일 때) — 환경 값 HB_MJ_REAL 이 있으면 그것(시험용).
 * 조이스틱 마작(슈퍼 카네코 노바 · G-테이스트 · 작국지 등)처럼 키보드를 안 쓰는 게임이면 아무것도 안 하고 넘긴다.
 * MAME 2003-Plus 판은 마작이 아닌 다섯 게임(화면 두 개짜리 닌텐도 VS 기판 넷 · 브루트 포스)의 2P 버튼도 맡는다(아래 two 표). */
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "libretro.h"
#include <strings.h>

/* libretro can pass a bare filename, e.g. when launched from the ROM folder. */
static const char *rom_name(const char *path)
{
   const char *slash = path ? strrchr(path, '/') : NULL;
   return slash ? slash + 1 : path;
}

#ifndef HB_MJ_REAL
#define HB_MJ_REAL "/userdata/system/hanbang_cores/fbneo_libretro.so"
#endif

static void *h;
#define R(name) static __typeof__(&name) p_##name;
R(retro_set_environment) R(retro_set_video_refresh) R(retro_set_audio_sample)
R(retro_set_audio_sample_batch) R(retro_set_input_poll) R(retro_set_input_state)
R(retro_init) R(retro_deinit) R(retro_api_version) R(retro_get_system_info)
R(retro_get_system_av_info) R(retro_set_controller_port_device) R(retro_reset) R(retro_run)
R(retro_serialize_size) R(retro_serialize) R(retro_unserialize) R(retro_cheat_reset)
R(retro_cheat_set) R(retro_load_game) R(retro_load_game_special) R(retro_unload_game)
R(retro_get_region) R(retro_get_memory_data) R(retro_get_memory_size)

static void load_real(void)
{
   const char *p;
   if (h)
      return;
   p = getenv("HB_MJ_REAL");
   h = dlopen(p && *p ? p : HB_MJ_REAL, RTLD_NOW | RTLD_LOCAL);
   if (!h) {
      fprintf(stderr, "[hb_mjpad] 진짜 코어를 못 엶: %s\n", dlerror());
      abort();
   }
#define S(name) p_##name = (__typeof__(p_##name))dlsym(h, #name);
   S(retro_set_environment) S(retro_set_video_refresh) S(retro_set_audio_sample)
   S(retro_set_audio_sample_batch) S(retro_set_input_poll) S(retro_set_input_state)
   S(retro_init) S(retro_deinit) S(retro_api_version) S(retro_get_system_info)
   S(retro_get_system_av_info) S(retro_set_controller_port_device) S(retro_reset) S(retro_run)
   S(retro_serialize_size) S(retro_serialize) S(retro_unserialize) S(retro_cheat_reset)
   S(retro_cheat_set) S(retro_load_game) S(retro_load_game_special) S(retro_unload_game)
   S(retro_get_region) S(retro_get_memory_data) S(retro_get_memory_size)
}

/* 감싸개가 내려갈 때 진짜 코어도 내린다. 안 그러면 레트로아크가 코어를 내렸다 다시 올릴 때 진짜 코어에 옛 값이 남는다 */
__attribute__((destructor)) static void close_real(void)
{
   void *o = h;
   h = NULL;
   if (o)
      dlclose(o);
}

/* ---- 프런트엔드 콜백 ---- */
static retro_environment_t fe_env;
static retro_video_refresh_t fe_video;
static retro_input_poll_t fe_poll;
static retro_input_state_t fe_state;
static enum retro_pixel_format pixfmt = RETRO_PIXEL_FORMAT_0RGB1555;
/* 마작 키를 키보드로 읽는 게임일 때만 켬 — 진짜 코어가 처음 키보드를 물을 때 켜짐(FBNeo 는 마작 키 게임에서만 키보드를 물음).
 * MAME 2003-Plus 는 입력 방식 simultaneous 에서 늘 키보드를 물어 HB_MJ_ALWAYS 로 처음부터 켬(마작 게임에만 이 코어를 씀). */
#ifdef HB_MJ_ALWAYS
static int mj_on = 1;
#else
static int mj_on = 0;
#endif

/* ---- 마작 패드 상태 ---- */
#define NCELL 14
static int cursor = NCELL - 1;        /* 처음엔 N(쯔모한 패) */
static int show_bar = 1;
static unsigned bar_timer;            /* 칸을 옮긴 뒤 줄을 또렷이 보이는 시간(장) */
static uint16_t pad, pad_prev;
static unsigned hold_l, hold_r;
static int key_cell = -1;             /* A 를 누르는 동안 누르는 칸 */

/* 게임을 열거나 리셋할 때, 그리고 아래 꼬리가 없는 옛 상태를 읽었을 때: 처음 자리(N) · 아무 버튼도 안 누른 것으로 */
static void mj_clear(void)
{
   cursor = NCELL - 1;
   key_cell = -1;
   pad = pad_prev = 0;
   hold_l = hold_r = 0;
   bar_timer = 0;
}

/* ---- 저장 상태의 꼬리(16바이트) ----
 * 고른 칸과 눌린 버튼도 게임 입력이라 상태와 함께 다녀야 한다. 없으면 상태를 불러오거나 되감은 뒤에
 * 게임은 그때로 돌아가는데 고른 칸은 지금 자리에 남아서, A 를 누르면 다른 패가 버려진다.
 * t[12] 는 마작 키를 켰는지(1 아직 · 2 켬 · 0 이 값이 없던 판). 막 들어온 쪽이 첫 장의 버튼을 놓치지 않게 한다. */
#define MJ_TAIL 16
static const uint8_t mj_mark[4] = { 'M', 'J', 'P', '1' };

static uint8_t hold_pack(unsigned h) { return (uint8_t)(h > 24 ? 19 + (h - 19) % 6 : h); }   /* 되풀이 박자는 그대로 */

static void mj_tail_write(uint8_t *t)
{
   memset(t, 0, MJ_TAIL);
   memcpy(t, mj_mark, 4);
   t[4] = (uint8_t)cursor;
   t[5] = (uint8_t)(key_cell + 1);
   t[6] = (uint8_t)show_bar;
   t[7] = (uint8_t)bar_timer;
   t[8] = (uint8_t)(pad & 0xff);
   t[9] = (uint8_t)(pad >> 8);
   t[10] = hold_pack(hold_l);
   t[11] = hold_pack(hold_r);
   t[12] = mj_on ? 2 : 1;
}

static void mj_tail_read(const uint8_t *t)
{
   cursor = t[4] < NCELL ? t[4] : NCELL - 1;
   key_cell = t[5] <= NCELL ? (int)t[5] - 1 : -1;
   show_bar = t[6] != 0;
   bar_timer = t[7];
   pad = pad_prev = (uint16_t)(t[8] | (t[9] << 8));
   hold_l = t[10];
   hold_r = t[11];
   if (t[12] == 1 || t[12] == 2)
      mj_on = t[12] - 1;
}

static int16_t pad_btn(unsigned id)
{
   return fe_state ? fe_state(0, RETRO_DEVICE_JOYPAD, 0, id) : 0;
}

#ifdef HB_MJ_ALWAYS
/* ---- 마작이 아닌 다섯 게임 ---- 2026-12-30
 * vstennis · vsbball · balonfgt · wrecking: 화면이 두 개인 닌텐도 VS 기판. 두 사람 대전은 오른쪽 화면이 "2 단추를 누르세요" 에 답해야
 *   시작되는데, 진짜 코어는 그 단추를 키보드 = 에만 이어 두었고(RETROK_PLUS 로 물음) 오른쪽 화면의 선수는 3P 패드로만 움직인다.
 *   그래서 패드 두 개로는 대전을 할 수 없다. 2P 패드를 3P 자리에도 이어 주고, 2P 의 START 를 = 로, 1P 나 2P 의 L 을 START3 으로 전한다.
 *   START3 은 VS 테니스에서 둘이 한편이 되어 컴퓨터와 겨루는 단추다. 동전은 왼쪽 것만 쓴다.
 *   키보드를 읽게 하려고 코어가 input_interface 를 물으면 simultaneous 라고 답한다.
 * brutforc: 2P · 3P 의 동전이 서로 바뀌어 있던 것은 우리 MAME 2003-Plus 가 bf21 부터 바로 한다(0027). 여기서는 동전 모양만 다듬는다.
 * coin: SELECT 를 누른 순간부터 정해 둔 모양으로만 누른 것으로 전한다(아래 자리부터 한 비트가 한 장).
 *   wrecking 은 다섯 장 넘게 눌린 동전을 걸린 것으로 보고, brutforc 는 동전을 한 장 걸러 읽어서 사람이 누르는 길이로는 놓칠 때가 있다. */
#define PB(b) (1u << RETRO_DEVICE_ID_JOYPAD_##b)
static const struct { const char *g; uint8_t vs, coin; } two[] = {
   {"vstennis",1,0}, {"vsbball",1,0}, {"balonfgt",1,0}, {"wrecking",1,0x7}, {"brutforc",0,0x9} };
static int two_on, vs_on;
static unsigned coin_pat;
static uint8_t coin_t[4];      /* 동전을 누른 뒤 지난 장 수. 상태에 함께 담는다 */

static void two_set(const char *path)
{
   const char *b = rom_name(path);
   size_t i, n;
   two_on = vs_on = 0;
   coin_pat = 0;
   memset(coin_t, 0, sizeof(coin_t));
   for (i = 0; b && i < sizeof(two) / sizeof(two[0]); i++) {
      n = strlen(two[i].g);
      if (strncasecmp(b, two[i].g, n) || b[n] != '.')
         continue;
      two_on = 1;
      vs_on = two[i].vs;
      coin_pat = two[i].coin;
   }
   mj_on = !two_on;
}

static void coin_poll(void)
{
   unsigned p;
   if (!coin_pat || !fe_state)
      return;
   for (p = 0; p < 4; p++) {
      int now = fe_state(p, RETRO_DEVICE_JOYPAD, 0, RETRO_DEVICE_ID_JOYPAD_SELECT) != 0;
      if (coin_t[p] >= 12)
         coin_t[p] = now ? 12 : 0;      /* 뗄 때까지 다시 안 셈 */
      else if (coin_t[p] || now)
         coin_t[p]++;
   }
}

static int16_t two_state(unsigned port, unsigned device, unsigned index, unsigned id)
{
   unsigned from = port, set = 0, clr = 0;
   if (!fe_state)
      return 0;
   if ((device & RETRO_DEVICE_MASK) == RETRO_DEVICE_KEYBOARD)
      return vs_on && (id == RETROK_PLUS || id == RETROK_EQUALS) && fe_state(1, RETRO_DEVICE_JOYPAD, 0, RETRO_DEVICE_ID_JOYPAD_START);
   if ((device & RETRO_DEVICE_MASK) != RETRO_DEVICE_JOYPAD || port > 3)
      return fe_state(port, device, index, id);
   if (coin_pat) {
      clr = PB(SELECT);
      if (coin_t[port] && ((coin_pat >> (coin_t[port] - 1)) & 1))
         set = PB(SELECT);
   }
   if (vs_on && port == 2) {
      from = 1;
      clr = PB(START) | PB(SELECT);
      set = fe_state(0, RETRO_DEVICE_JOYPAD, 0, RETRO_DEVICE_ID_JOYPAD_L) || fe_state(1, RETRO_DEVICE_JOYPAD, 0, RETRO_DEVICE_ID_JOYPAD_L) ? PB(START) : 0;
   }
   if (id == RETRO_DEVICE_ID_JOYPAD_MASK)
      return (int16_t)(((uint16_t)fe_state(from, device, index, id) & ~clr) | set);
   if (id < 16 && (clr >> id & 1))
      return set >> id & 1;
   return fe_state(from, device, index, id);
}
#endif

static void mj_poll(void)
{
   unsigned i;
   uint16_t now = 0;
   if (fe_poll)
      fe_poll();
#ifdef HB_MJ_ALWAYS
   if (two_on)
      coin_poll();
#endif
   if (!mj_on)
      return;
   for (i = 0; i < 16; i++)
      if (pad_btn(i))
         now |= 1u << i;
   pad_prev = pad;
   pad = now;
#define DOWN(b)  (pad & (1u << (b)))
#define EDGE(b)  ((pad & (1u << (b))) && !(pad_prev & (1u << (b))))
   /* ←/→ : 누른 때 한 칸, 18장 뒤부터 6장마다 되풀이 */
   if (DOWN(RETRO_DEVICE_ID_JOYPAD_LEFT)) {
      hold_l++;
      if (hold_l == 1 || (hold_l > 18 && (hold_l - 18) % 6 == 0)) {
         if (cursor > 0) cursor--;
         bar_timer = 120;
      }
   } else
      hold_l = 0;
   if (DOWN(RETRO_DEVICE_ID_JOYPAD_RIGHT)) {
      hold_r++;
      if (hold_r == 1 || (hold_r > 18 && (hold_r - 18) % 6 == 0)) {
         if (cursor < NCELL - 1) cursor++;
         bar_timer = 120;
      }
   } else
      hold_r = 0;
   if (EDGE(RETRO_DEVICE_ID_JOYPAD_DOWN)) { cursor = 0; bar_timer = 120; }
   if (EDGE(RETRO_DEVICE_ID_JOYPAD_UP))   { cursor = NCELL - 1; bar_timer = 120; }
   if (EDGE(RETRO_DEVICE_ID_JOYPAD_L2))   show_bar = !show_bar;
   /* A: 누르는 동안 고른 칸의 키(누르기 시작한 칸을 붙잡음) */
   if (DOWN(RETRO_DEVICE_ID_JOYPAD_A)) {
      if (key_cell < 0)
         key_cell = cursor;
   } else
      key_cell = -1;
   if (bar_timer)
      bar_timer--;
}

static int16_t mj_key(unsigned id)
{
   if (id >= RETROK_a && id <= RETROK_n)
      return (key_cell == (int)(id - RETROK_a)) ||
             (id == RETROK_n && DOWN(RETRO_DEVICE_ID_JOYPAD_R2));
   switch (id) {
   case RETROK_z:      return DOWN(RETRO_DEVICE_ID_JOYPAD_B) ? 1 : 0;   /* 론 */
   case RETROK_LSHIFT: return DOWN(RETRO_DEVICE_ID_JOYPAD_X) ? 1 : 0;   /* 리치 */
   case RETROK_LALT:   return DOWN(RETRO_DEVICE_ID_JOYPAD_Y) ? 1 : 0;   /* 퐁 */
   case RETROK_SPACE:  return DOWN(RETRO_DEVICE_ID_JOYPAD_L) ? 1 : 0;   /* 치 */
   case RETROK_LCTRL:  return DOWN(RETRO_DEVICE_ID_JOYPAD_R) ? 1 : 0;   /* 깡 */
   default:            return 0;
   }
}

static int16_t my_state(unsigned port, unsigned device, unsigned index, unsigned id)
{
#ifdef HB_MJ_ALWAYS
   if (two_on)
      return two_state(port, device, index, id);
#endif
   if ((device & RETRO_DEVICE_MASK) == RETRO_DEVICE_KEYBOARD) {
      mj_on = 1;   /* 진짜 코어가 키보드를 물으면 마작 키 게임 — 이때부터 켬 */
      return mj_key(id);
   }
   return fe_state ? fe_state(port, device, index, id) : 0;
}

/* 12/31 패 옆에 A~N 을 스스로 적어 주는 게임(모두 29개): 아래 줄 대신 고른 패 바로 밑에만 표시한다.
 * w = 화면 너비(다르면 아래 줄을 그대로 씀) · x = A 패의 왼쪽 · step = 패 사이 · xn = N 패의 왼쪽
 * up = 화면 맨 아래에서 표시 윗줄까지 · h = 표시 높이(12 면 글자가 두 배, 7~11 이면 작은 글자). 모두 게임 화면의 점 */
static const struct place { const char *g; unsigned w, x, step, xn, up, h; } places[] = {
   {"/janjans1.", 336, 9, 22, 305, 12, 12}, {"/janjans2.", 336, 11, 22, 305, 12, 12}, {"/srmp4.", 336, 24, 21, 305, 14, 12}, {"/srmp4o.", 336, 24, 21, 305, 14, 12},
   {"/srmp7.", 336, 16, 20, 283, 18, 12},
   {"/cultures.", 384, 16, 24, 344, 13, 12}, {"/marukin.", 384, 16, 24, 336, 8, 8}, {"/mgakuen.", 384, 16, 24, 336, 8, 8}, {"/mgakuen2.", 384, 16, 24, 336, 8, 8},
   {"/mj4simai.", 384, 16, 25, 348, 16, 12}, {"/ejsakura.", 320, 18, 20, 286, 15, 12}, {"/ejanhs.", 320, 18, 20, 286, 15, 12}, {"/mirage.", 320, 15, 20, 285, 14, 12},
   {"/hotgmck.", 320, 9, 21, 290, 7, 7}, {"/hotgmcki.", 320, 9, 21, 290, 7, 7}, {"/hotgmck3.", 320, 9, 21, 290, 7, 7}, {"/hotgm4ev.", 320, 9, 21, 290, 7, 7}, {"/hgkairak.", 320, 9, 21, 290, 7, 7},
   {"/sjryuko.", 320, 48, 16, 272, 15, 12}, {"/mjnquest.", 320, 40, 16, 264, 13, 12}, {"/akiss.", 320, 31, 19, 285, 12, 12},
   {"/suchie2.", 320, 8, 20, 292, 7, 7}, {"/kirarast.", 320, 16, 20, 284, 8, 8}, {"/bnstars.", 320, 16, 20, 284, 12, 12},
   {"/mjkjidai.", 464, 56, 24, 368, 8, 8}, {"/vsmahjng.", 512, 8, 16, 221, 7, 7},
   {"/fromance.", 352, 8, 24, 320, 15, 12}, {"/fromanc2.", 352, 8, 24, 320, 15, 12}, {"/fromanc4.", 352, 8, 24, 320, 15, 12}, {"/fromancr.", 352, 8, 24, 320, 15, 12} };
static const struct place *place;
static void place_set(const char *path)
{
   const char *b = rom_name(path);
   size_t i;
   place = NULL;
   for (i = 0; b && i < sizeof(places) / sizeof(places[0]); i++)
      if (!strncasecmp(b, places[i].g + 1, strlen(places[i].g + 1)))
         place = &places[i];
}

/* ---- 화면 아래 줄(14칸 A~N · 고른 칸 노랑) ---- */
static uint8_t *fbuf;
static size_t fbuf_size;
/* 3x5 글꼴 A~N */
static const uint8_t font[NCELL][5] = {
   {2,5,7,5,5},{6,5,6,5,6},{3,4,4,4,3},{6,5,5,5,6},{7,4,6,4,7},{7,4,6,4,4},{3,4,5,5,3},
   {5,5,7,5,5},{7,2,2,2,7},{1,1,1,5,2},{5,5,6,5,5},{4,4,4,4,7},{5,7,7,5,5},{5,7,7,7,5} };

static void put(uint8_t *row, unsigned x, uint32_t rgb)
{
   if (pixfmt == RETRO_PIXEL_FORMAT_XRGB8888)
      ((uint32_t *)row)[x] = rgb;
   else if (pixfmt == RETRO_PIXEL_FORMAT_RGB565)
      ((uint16_t *)row)[x] = (uint16_t)(((rgb >> 8) & 0xf800) | ((rgb >> 5) & 0x07e0) | ((rgb >> 3) & 0x1f));
   else
      ((uint16_t *)row)[x] = (uint16_t)(((rgb >> 9) & 0x7c00) | ((rgb >> 6) & 0x03e0) | ((rgb >> 3) & 0x1f));
}

/* 게임 화면을 3/8 밝기로(고르지 않은 칸 — 패가 비쳐 보이게) */
static void dim(uint8_t *row, unsigned x)
{
   if (pixfmt == RETRO_PIXEL_FORMAT_XRGB8888) {
      uint32_t c = ((uint32_t *)row)[x];
      ((uint32_t *)row)[x] = ((c >> 2) & 0x3f3f3f) + ((c >> 3) & 0x1f1f1f);
   } else if (pixfmt == RETRO_PIXEL_FORMAT_RGB565) {
      uint16_t c = ((uint16_t *)row)[x];
      ((uint16_t *)row)[x] = (uint16_t)(((c >> 2) & 0x39e7) + ((c >> 3) & 0x18e3));
   } else {
      uint16_t c = ((uint16_t *)row)[x];
      ((uint16_t *)row)[x] = (uint16_t)(((c >> 2) & 0x1ce7) + ((c >> 3) & 0x0c63));
   }
}

static void my_video(const void *data, unsigned w, unsigned hgt, size_t pitch)
{
   unsigned y, x, c, bh = 7;
   if (!fe_video)
      return;
   if (!mj_on || !data || data == RETRO_HW_FRAME_BUFFER_VALID || !show_bar || hgt < 40 || w < NCELL * 5) {
      fe_video(data, w, hgt, pitch);
      return;
   }
   size_t row_bytes = (size_t)w * (pixfmt == RETRO_PIXEL_FORMAT_XRGB8888 ? 4 : 2);
   if (pitch < row_bytes || pitch > SIZE_MAX / hgt) {
      fe_video(data, w, hgt, pitch);
      return;
   }
   if (fbuf_size < pitch * hgt) {
      free(fbuf);
      fbuf_size = pitch * hgt;
      fbuf = (uint8_t *)malloc(fbuf_size);
      if (!fbuf) { fbuf_size = 0; fe_video(data, w, hgt, pitch); return; }
   }
   /* A cropped screen can start partway into a row. No padding is
    * guaranteed after the last visible pixel. */
   memcpy(fbuf, data, pitch * (hgt - 1) + row_bytes);
   if (place && place->w == w) {   /* 고른 패 바로 밑의 노란 칸 */
      int big = place->h >= 12;
      unsigned x0 = cursor == NCELL - 1 ? place->xn : place->x + place->step * (unsigned)cursor;
      unsigned gx = x0 + place->step / 2 - (big ? 3 : 1), gy = big ? 1 : (place->h - 5) / 2;
      for (y = 0; y < place->h; y++) {
         uint8_t *row = fbuf + pitch * (hgt - place->up + y);
         unsigned r = y - gy;   /* 글자의 몇째 줄인지(위쪽 빈 줄이면 아주 큰 수) */
         for (x = x0; x < x0 + place->step && x < w; x++) {
            unsigned c1 = x - gx;
            int ink;
            if (!big)
               ink = r < 5 && c1 < 3 && (font[cursor][r] & (4 >> c1));
            else if (cursor == NCELL - 1)   /* N 은 작은 글꼴을 키우면 M 처럼 보여서 따로 그린다 */
               ink = r < 10 && c1 < 7 && (c1 < 2 || c1 > 4 || r / 3 == c1 - 2);
            else
               ink = r < 10 && c1 < 6 && (font[cursor][r / 2] & (4 >> (c1 / 2)));
            put(row, x, ink ? 0x0e0404 : 0xfeb713);
         }
      }
      fe_video(fbuf, w, hgt, pitch);
      return;
   }
   for (c = 0; c < NCELL; c++) {
      unsigned x0 = c * w / NCELL, x1 = (c + 1) * w / NCELL;
      int sel = (int)c == cursor;
      uint32_t bg = sel ? 0xfeb713 : 0x0e0404, fg = sel ? 0x0e0404 : (bar_timer ? 0xfef4e6 : 0x9a8f80);
      for (y = hgt - bh; y < hgt; y++) {
         uint8_t *row = fbuf + pitch * y;
         for (x = x0; x < x1; x++) {
            if (x == x0)
               put(row, x, 0x0e0404);
            else if (sel)
               put(row, x, bg);
            else
               dim(row, x);
         }
      }
      {  /* 글자: 칸 가운데 3x5 */
         unsigned gx = x0 + (x1 - x0) / 2 - 1, gy = hgt - bh + 1, r, b;
         for (r = 0; r < 5; r++)
            for (b = 0; b < 3; b++)
               if (font[c][r] & (4 >> b))
                  put(fbuf + pitch * (gy + r), gx + b, fg);
      }
   }
   fe_video(fbuf, w, hgt, pitch);
}

/* ---- 상태를 진짜 코어에 넘기는 자리 ---- */
#ifdef HB_MJ_ALWAYS
/* MAME 2003-Plus 는 잘린 상태를 스스로 거절한다 */
#define core_size    p_retro_serialize_size
#define core_save    p_retro_serialize
/* MAME accepts extra bytes after the payload. Without a complete wrapper
 * marker a partial tail would be mistaken for a plain state and clear
 * the tile selection or coin counters. Older payloads may be smaller. */
static bool core_load(const void *d, size_t s)
{
   size_t n = core_size();
   return d && s && n && s <= n && p_retro_unserialize(d, s);
}
#else
/* 옛 FBNeo 는 받은 크기를 보지 않는다. 잘린 상태를 넘기면 거절한다고 답하면서도 앞부분은 이미 게임에 들어가 있어서, 곧 죽거나 멈춘다.
 * 그래서 크기부터 보고, 맞는 것이 없으면 진짜 코어에 아무것도 넘기지 않는다. 하던 게임은 그대로 이어진다.
 * 받아 주는 크기: 이번 게임에서 지금 상황에 알려 준 크기(되감기와 넷플레이는 처음 물은 크기를 끝까지 쓴다) · 지금 크기 · 다른 상황의 크기.
 * 상황은 0 보통 · 1과 2 미리 돌리기 · 3 넷플레이이고, 상황마다 상태의 길이가 다른 게임이 있다. 다른 상황의 크기와 맞으면 그 한 번만
 * 코어에 그 상황이라고 답해서, 넷플레이 중에 저장한 상태를 혼자서도 연다. 3 을 물으면 코어가 최고 점수 저장을 끄므로 맨 마지막에 묻고,
 * 물은 뒤에는 옵션을 다시 읽게 해서 되돌린다. 이 저장소의 새 FBNeo(-hlc)는 스스로 거르고 옛 상태도 알아보므로 그대로 넘긴다. */
#define NTOLD 16
static struct { size_t n; int c; } told[NTOLD];
static unsigned told_n;
static int st_force = -1;     /* 0 이상이면 저장 상황을 그 값으로 답함 */
static int st_reread;         /* 1 이면 옵션이 바뀌었다고 한 번 답함 */
static int st_self = -1;      /* 진짜 코어가 스스로 거르는가(-1 아직 안 물음) */

static void st_forget(void)
{
   memset(told, 0, sizeof(told));
   told_n = 0;
   st_force = st_self = -1;
   st_reread = 0;
}

static int st_context(void)
{
   int c = 0;
   return fe_env && fe_env(RETRO_ENVIRONMENT_GET_SAVESTATE_CONTEXT, &c) && c >= 0 && c < 4 ? c : -1;
}

static int was_told(size_t n, int c)
{
   int i;
   for (i = 0; i < NTOLD; i++)
      if (told[i].n == n && told[i].c == c)
         return n != 0;
   return 0;
}

static size_t core_size(void)
{
   size_t n = p_retro_serialize_size();
   int c = st_context();
   if (n && !was_told(n, c)) {
      told[told_n % NTOLD].n = n;
      told[told_n++ % NTOLD].c = c;
   }
   return n;
}

static int core_checks(void)
{
   if (st_self < 0) {
      struct retro_system_info i;
      memset(&i, 0, sizeof(i));
      p_retro_get_system_info(&i);
      st_self = i.library_version && strstr(i.library_version, "-hlc");
   }
   return st_self;
}

/* 저장할 자리가 모자라면 자리 밖에 쓰지 않게 막음 */
static bool core_save(void *d, size_t s)
{
   if (!d || !s || (!core_checks() && s < core_size()))
      return false;
   return p_retro_serialize(d, s);
}

static bool core_load(const void *d, size_t s)
{
   size_t n, n0 = 0;
   int c, i;
   bool ok;
   if (core_checks())
      return p_retro_unserialize(d, s);
   if (!d || !s)
      return false;
   c = st_context();
   if (was_told(s, c) || core_size() == s)
      return p_retro_unserialize(d, s);
   for (i = 0; i < 4; i++) {
      if (i == c || (i == 3 && s < n0))      /* 3 의 크기가 0 보다 작은 게임은 없었다 */
         continue;
      st_force = i;
      n = p_retro_serialize_size();
      if (i == 0)
         n0 = n;
      ok = n == s && p_retro_unserialize(d, s);
      st_force = -1;
      if (i == 3)
         st_reread = 1;
      if (n == s)
         return ok;
   }
   p_retro_serialize_size();      /* 코어를 지금 상황으로 되돌려 둠 */
   fprintf(stderr, "[hb_mjpad] 크기가 안 맞는 상태(%lu바이트)라 읽지 않음\n", (unsigned long)s);
   return false;
}
#endif

/* ---- mjkjidai 의 세이브 램 ----
 * FBNeo 의 mjkjidai 는 세이브 램(0xd000 번지, 4096바이트)을 상태에 담지 않는다. 게임이 거기에 적은 것을 다시 읽어 쓰므로
 * 상태를 불러오거나 중간에 들어오면 두 쪽의 게임이 서로 달라진다. 그래서 감싸개가 상태 뒤에 함께 담는다.
 * 이 램은 retro_get_memory_data 로 받는 램(0x2800바이트) 바로 앞에 있다. 배치가 다른 코어일 수도 있어서, 게임을 켠 바로 뒤
 * 그 자리의 내용이 롬에 든 처음 값(default.nv, CRC eccc0263)과 같을 때만 쓴다. */
#define NV_LEN 0x1000
#define NV_TAIL (NV_LEN + 4)
static const uint8_t nv_mark[4] = { 'N', 'V', 'R', '1' };
static uint8_t *nv_ram;

#ifndef HB_MJ_ALWAYS
static uint32_t crc32_of(const uint8_t *d, size_t n)
{
   uint32_t c = ~0u;
   int k;
   while (n--)
      for (c ^= *d++, k = 0; k < 8; k++)
         c = c >> 1 ^ (c & 1 ? 0xedb88320u : 0);
   return ~c;
}

/* The libretro RAM pointer alone does not guarantee a preceding page.
 * Only inspect the adjacent range when the OS reports a readable, writable mapping. */
static int nv_mapped(const uint8_t *p)
{
#if defined(__linux__)
   FILE *maps;
   char line[512], mode[5];
   unsigned long addr = (unsigned long)p, lo, hi;
   if (addr < NV_LEN || !(maps = fopen("/proc/self/maps", "r")))
      return 0;
   while (fgets(line, sizeof(line), maps)) {
      if (sscanf(line, "%lx-%lx %4s", &lo, &hi, mode) == 3 && mode[0] == 'r' && mode[1] == 'w' &&
          lo <= addr - NV_LEN && addr < hi) {
         fclose(maps);
         return 1;
      }
   }
   fclose(maps);
#else
   (void)p;
#endif
   return 0;
}

static void nv_find(const char *path)
{
   const char *b = rom_name(path);
   uint8_t *p;
   if (!b || strncasecmp(b, "mjkjidai.", 9) || p_retro_get_memory_size(RETRO_MEMORY_SYSTEM_RAM) != 0x2800)
      return;
   p = (uint8_t *)p_retro_get_memory_data(RETRO_MEMORY_SYSTEM_RAM);
   if (p && nv_mapped(p) && crc32_of(p - NV_LEN, NV_LEN) == 0xeccc0263)
      nv_ram = p - NV_LEN;
}
#endif

static bool my_env(unsigned cmd, void *data)
{
   bool ok;
#ifdef HB_MJ_ALWAYS
   if (vs_on && cmd == RETRO_ENVIRONMENT_GET_VARIABLE && data) {
      struct retro_variable *v = (struct retro_variable *)data;
      if (v->key && strstr(v->key, "input_interface")) {
         v->value = "simultaneous";
         return true;
      }
   }
#else
   if (cmd == RETRO_ENVIRONMENT_GET_SAVESTATE_CONTEXT && st_force >= 0) {
      if (data)
         *(int *)data = st_force;
      return true;
   }
   if (cmd == RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE && st_reread && data) {
      st_reread = 0;
      *(bool *)data = true;
      return true;
   }
#endif
   ok = fe_env ? fe_env(cmd, data) : false;
   if (cmd == RETRO_ENVIRONMENT_SET_PIXEL_FORMAT && ok && data)
      pixfmt = *(const enum retro_pixel_format *)data;
   return ok;
}

/* ---- libretro 겉 ---- */
RETRO_API void retro_set_environment(retro_environment_t cb) { load_real(); fe_env = cb; p_retro_set_environment(my_env); }
RETRO_API void retro_set_video_refresh(retro_video_refresh_t cb) { load_real(); fe_video = cb; p_retro_set_video_refresh(my_video); }
RETRO_API void retro_set_audio_sample(retro_audio_sample_t cb) { load_real(); p_retro_set_audio_sample(cb); }
RETRO_API void retro_set_audio_sample_batch(retro_audio_sample_batch_t cb) { load_real(); p_retro_set_audio_sample_batch(cb); }
RETRO_API void retro_set_input_poll(retro_input_poll_t cb) { load_real(); fe_poll = cb; p_retro_set_input_poll(mj_poll); }
RETRO_API void retro_set_input_state(retro_input_state_t cb) { load_real(); fe_state = cb; p_retro_set_input_state(my_state); }
RETRO_API void retro_init(void) { load_real(); p_retro_init(); }
RETRO_API void retro_deinit(void) { p_retro_deinit(); free(fbuf); fbuf = NULL; fbuf_size = 0; }
RETRO_API unsigned retro_api_version(void) { load_real(); return p_retro_api_version(); }
RETRO_API void retro_get_system_info(struct retro_system_info *info) { load_real(); p_retro_get_system_info(info); }
RETRO_API void retro_get_system_av_info(struct retro_system_av_info *info) { p_retro_get_system_av_info(info); }
RETRO_API void retro_set_controller_port_device(unsigned port, unsigned device) { p_retro_set_controller_port_device(port, device); }
RETRO_API void retro_reset(void)
{
#ifdef HB_MJ_ALWAYS
   memset(coin_t, 0, sizeof(coin_t));
#endif
   mj_clear();
   p_retro_reset();
}
RETRO_API void retro_run(void) { p_retro_run(); }
#ifdef HB_MJ_ALWAYS
/* 마작이 아닌 다섯 게임의 상태 = 진짜 코어의 상태 + 8바이트("TAPE" + 동전을 누른 장 수). 꼬리가 없는 상태는 진짜 코어로 저장한 것이라 그대로 넘긴다 */
#define TWO_TAIL 8
static const uint8_t two_mark[4] = { 'T', 'A', 'P', 'E' };
static bool two_save(uint8_t *d, size_t s)
{
   if (s <= TWO_TAIL || !core_save(d, s - TWO_TAIL))
      return false;
   memcpy(d + s - 8, two_mark, 4);
   memcpy(d + s - 4, coin_t, 4);
   return true;
}
static bool two_load(const uint8_t *d, size_t s)
{
   unsigned i;
   if (s < TWO_TAIL || memcmp(d + s - 8, two_mark, 4)) {
      if (!core_load(d, s)) return false;
      memset(coin_t, 0, sizeof(coin_t));
      return true;
   }
   if (coin_pat)
      for (i = 0; i < 4; i++)
         if (d[s - 4 + i] > 12) return false;
   if (s == TWO_TAIL || !core_load(d, s - TWO_TAIL))
      return false;
   if (coin_pat)
      memcpy(coin_t, d + s - 4, 4);
   return true;
}
#endif
/* 상태 = 진짜 코어의 상태 + (mjkjidai 만) 세이브 램 + 꼬리 */
RETRO_API size_t retro_serialize_size(void)
{
   size_t n = core_size();
#ifdef HB_MJ_ALWAYS
   if (two_on)
      return n ? n + TWO_TAIL : 0;
#endif
   return n ? n + (nv_ram ? NV_TAIL : 0) + MJ_TAIL : 0;
}
RETRO_API bool retro_serialize(void *data, size_t size)
{
   if (!data || !size) return false;
   uint8_t *t = data && size >= MJ_TAIL ? (uint8_t *)data + size - MJ_TAIL : NULL;
   size_t more = (nv_ram ? NV_TAIL : 0) + MJ_TAIL;
#ifdef HB_MJ_ALWAYS
   if (two_on)
      return two_save((uint8_t *)data, size);
#endif
   if (size <= more || !core_save(data, size - more))
      return false;
   if (nv_ram) {
      memcpy(t - NV_TAIL, nv_ram, NV_LEN);
      memcpy(t - 4, nv_mark, 4);
   }
   mj_tail_write(t);
   return true;
}
RETRO_API bool retro_unserialize(const void *data, size_t size)
{
   if (!data || !size) return false;
   const uint8_t *t = data && size >= MJ_TAIL ? (const uint8_t *)data + size - MJ_TAIL : NULL;
   const uint8_t *nv = NULL;
#ifdef HB_MJ_ALWAYS
   if (two_on)
      return two_load((const uint8_t *)data, size);
#endif
   if (size < MJ_TAIL || memcmp(t, mj_mark, 4)) {   /* 꼬리가 없던 판이나 진짜 코어로 저장한 상태 */
      if (!core_load(data, size))
         return false;
      mj_clear();
      return true;
   }
   size -= MJ_TAIL;
   if (nv_ram && size > NV_TAIL && !memcmp(t - 4, nv_mark, 4)) {
      nv = t - NV_TAIL;
      size -= NV_TAIL;
   }
   if (size >= MJ_TAIL && !memcmp((const uint8_t *)data + size - MJ_TAIL, mj_mark, 4))
      return false;      /* 꼬리가 또 있으면 우리가 만든 상태가 아니다 */
   if (!size || !core_load(data, size))
      return false;
   if (nv && nv_ram)
      memcpy(nv_ram, nv, NV_LEN);
   mj_tail_read(t);
   return true;
}
RETRO_API void retro_cheat_reset(void) { p_retro_cheat_reset(); }
RETRO_API void retro_cheat_set(unsigned index, bool enabled, const char *code) { p_retro_cheat_set(index, enabled, code); }
RETRO_API bool retro_load_game(const struct retro_game_info *game)
{
   show_bar = 1;
#ifdef HB_MJ_ALWAYS
   mj_on = 1;
#else
   mj_on = 0;
#endif
   mj_clear();
   nv_ram = NULL;
#ifdef HB_MJ_ALWAYS
   two_set(game ? game->path : NULL);
   place_set(game ? game->path : NULL);
   return p_retro_load_game(game);
#else
   st_forget();
   place_set(game ? game->path : NULL);
   if (!p_retro_load_game(game))
      return false;
   nv_find(game ? game->path : NULL);
   return true;
#endif
}
RETRO_API bool retro_load_game_special(unsigned type, const struct retro_game_info *info, size_t num) { return p_retro_load_game_special(type, info, num); }
RETRO_API void retro_unload_game(void) { nv_ram = NULL; p_retro_unload_game(); }
RETRO_API unsigned retro_get_region(void) { return p_retro_get_region(); }
RETRO_API void *retro_get_memory_data(unsigned id) { return p_retro_get_memory_data(id); }
RETRO_API size_t retro_get_memory_size(unsigned id) { return p_retro_get_memory_size(id); }
