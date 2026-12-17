// Minimal Atari 8-bit + VBXE harness for automated testing of Shadows of the Deep.
// Emulates: 64K RAM, XEX loading with INIT/RUN, VCOUNT timing (NTSC), PORTA
// joystick, TRIG0, keyboard (SKSTAT/KBCODE), and the VBXE subset the game uses:
// MEMAC-A window, palette registers, blitter (modes 0/1, AND/XOR), XDL rendering.
//
// usage: harness game.xex script.txt outdir
// script lines:  <frame> joy <mask>        (mask bits: 1 up 2 down 4 left 8 right)
//                <frame> key <kbcode>|none
//                <frame> shot             (save frame PNG-ready PPM)
//                <frame> dump             (print heroine state)
//                <frame> end
#include "mos6502.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <string>
#include <map>

static uint8_t ram[65536];
static uint8_t vram[512 * 1024];
static uint64_t cyc = 0;
static const int LINE_CYC = 114, LINES = 262;

// VBXE state
static uint32_t xdl_adr = 0, bl_adr = 0;
static uint8_t video_control = 0, csel = 0, psel = 0, cr = 0, cg = 0;
static uint8_t pal[4][256][3];
static uint8_t memac_ctrl = 0, memac_bank = 0;
static std::vector<uint8_t> cart; static int cart_bank = 0; static bool cart_on = false;
static void cart_access(uint16_t a) { if (cart.empty()) return; if (a < 0xD580) { cart_bank = a & 0x7F; cart_on = true; } else cart_on = false; }
static long blit_bytes_frame = 0, blit_bytes_max = 0;
static int blits_frame = 0;

// input
static uint8_t joy = 0;       // 1 up 2 down 4 left 8 right
static int key = -1;
static bool trig = false;
static int consol = 7;
static uint8_t portb = 0xFF;
static uint8_t xram[16][16384];        // Rambo-style extended RAM: PORTB bits 2,3,5,6
static int ext_bank(uint16_t a) {
    if (a < 0x4000 || a >= 0x8000 || (portb & 0x10)) return -1;
    return ((portb >> 2) & 3) | ((portb >> 3) & 12);
}

static bool memac_hit(uint16_t a, uint32_t &va) {
    if (!(memac_bank & 0x80) || !(memac_ctrl & 0x08)) return false;
    uint32_t size = 4096u << (memac_ctrl & 3);
    uint32_t base = (memac_ctrl & 0xF0) << 8;
    if (a < base || a >= base + size) return false;
    va = ((memac_bank & 0x7F) * size + (a - base)) & 0x7FFFF;
    return true;
}

static int vcount() { return (int)((cyc / LINE_CYC) % LINES) / 2; }

static uint32_t vw_lo = 1, vw_hi = 0;      // VWATCH=lo,hi (hex): report VRAM writes there
static int vw_n = 0;
static long vw_frame = 0;
static void vw_hit(uint32_t a, const char *who);
static uint64_t bl_busy_until = 0;
static int async_mode = 0, bl_pending = 0;
static uint32_t bl_pend_adr = 0;
static uint32_t bl_lo = 0, bl_hi = 0;
static int race_n = 0;
static void run_blitter() {
    uint32_t a = bl_adr & 0x7FFFF;
    long bytes0 = blit_bytes_frame; int n0 = 0;
    bl_lo = a;
    for (int guard = 0; guard < 4096; guard++) {
        uint8_t *b = &vram[a];
        uint32_t src = b[0] | b[1] << 8 | b[2] << 16;
        int sstepy = (int16_t)(b[3] | b[4] << 8);
        if (sstepy & 0x1000) sstepy |= ~0x1FFF; else sstepy &= 0x1FFF;
        int sstepx = (int8_t)b[5];
        uint32_t dst = b[6] | b[7] << 8 | b[8] << 16;
        int dstepy = (int16_t)(b[9] | b[10] << 8);
        if (dstepy & 0x1000) dstepy |= ~0x1FFF; else dstepy &= 0x1FFF;
        int dstepx = (int8_t)b[11];
        int w = ((b[12] | b[13] << 8) & 0x1FF) + 1;
        int h = b[14] + 1;
        uint8_t andm = b[15], xorm = b[16];
        uint8_t ctrl = b[20];
        int mode = ctrl & 7;
        for (int y = 0; y < h; y++) {
            for (int x = 0; x < w; x++) {
                uint32_t sa = (src + y * sstepy + x * sstepx) & 0x7FFFF;
                uint32_t da = (dst + y * dstepy + x * dstepx) & 0x7FFFF;
                uint8_t s = vram[sa];
                uint8_t v = (s & andm) ^ xorm;
                if (da >= vw_lo && da <= vw_hi) vw_hit(da, "blit");
                if (mode == 0) vram[da] = v;
                else if (mode == 1) { if (v) vram[da] = v; }   // real VBXE: transparency is tested after AND/XOR
                else { fprintf(stderr, "blit mode %d unsupported\n", mode); exit(1); }
            }
        }
        blit_bytes_frame += (long)w * h;
        blits_frame++;
        n0++;
        if (!(ctrl & 8)) { bl_hi = a + 21; bl_busy_until = cyc + (blit_bytes_frame - bytes0) / 4 + 10 * n0; return; }
        a = (a + 21) & 0x7FFFF;
    }
    fprintf(stderr, "blit list runaway\n");
    exit(1);
}

static uint8_t bus_read(uint16_t a) {
    uint32_t va;
    if (memac_hit(a, va)) return vram[va];
    { int b = ext_bank(a); if (b >= 0) return xram[b][a - 0x4000]; }
    if (cart_on && a >= 0xA000 && a < 0xC000) return cart[cart_bank * 8192 + (a - 0xA000)];
    if (a >= 0xD500 && a < 0xD600) { cart_access(a); return 0xFF; }
    if (a >= 0xD000 && a < 0xD800) {
        switch (a) {
        case 0xD40B: return vcount();
        case 0xD300: return 0xF0 | ((~joy) & 0x0F);
        case 0xD010: return trig ? 0 : 1;
        case 0xD01F: return consol;
        case 0xD301: return portb;
        case 0xD20F: return key >= 0 ? 0xFB : 0xFF;
        case 0xD209: return key >= 0 ? key : 0xFF;
        case 0xD640: return 0x10;
        case 0xD641: return 0x26;
        case 0xD653: return (async_mode && (cyc < bl_busy_until || bl_pending)) ? 2 : 0;
        default: return 0xFF;
        }
    }
    return ram[a];
}

static mos6502 *cpu;
static void vw_hit(uint32_t a, const char *who) {
    if (vw_n++ < 2000000) fprintf(stderr, "VWRITE %05x by %s pc %04x frame %ld\n", a, who, cpu ? cpu->GetPC() : 0, vw_frame);
}
static void bus_write(uint16_t a, uint8_t v) {
    uint32_t va;
    static int ww = -2;
    if (ww == -2) ww = getenv("WATCHW") ? (int)strtol(getenv("WATCHW"), 0, 16) : -1;
    if (a == ww && v) fprintf(stderr, "write %04x=%02x at pc %04x\n", a, v, cpu->GetPC());
    if (memac_hit(a, va)) {
        if (va >= vw_lo && va <= vw_hi) vw_hit(va, "cpu");
        if (async_mode && cyc < bl_busy_until && va >= bl_lo && va < bl_hi && race_n++ < 50)
            fprintf(stderr, "RACE: cpu writes running blit list %05x at pc %04x frame %ld\n", va, cpu->GetPC(), vw_frame);
        vram[va] = v; return; }
    { int b = ext_bank(a); if (b >= 0) { xram[b][a - 0x4000] = v; return; } }
    if (a >= 0xD640 && a < 0xD680) {
        switch (a - 0xD640) {
        case 0x00: video_control = v; break;
        case 0x01: xdl_adr = (xdl_adr & 0xFFFF00) | v; break;
        case 0x02: xdl_adr = (xdl_adr & 0xFF00FF) | v << 8; break;
        case 0x03: xdl_adr = (xdl_adr & 0x00FFFF) | v << 16; break;
        case 0x04: csel = v; break;
        case 0x05: psel = v & 3; break;
        case 0x06: cr = v; break;
        case 0x07: cg = v; break;
        case 0x08: pal[psel][csel][0] = cr; pal[psel][csel][1] = cg; pal[psel][csel][2] = v; csel++; break;
        case 0x10: bl_adr = (bl_adr & 0xFFFF00) | v; break;
        case 0x11: bl_adr = (bl_adr & 0xFF00FF) | v << 8; break;
        case 0x12: bl_adr = (bl_adr & 0x00FFFF) | v << 16; break;
        case 0x13: if (v & 1) {
            if (async_mode && cyc < bl_busy_until && race_n++ < 50) fprintf(stderr, "RACE: blitter restarted while busy at pc %04x frame %ld\n", cpu->GetPC(), vw_frame);
            if (bl_pending) { bl_pending = 0; uint32_t sv = bl_adr; bl_adr = bl_pend_adr; run_blitter(); bl_adr = sv; }
            if (async_mode == 2) {           // estimate the time, run it when that time is up
                bl_pend_adr = bl_adr; bl_pending = 1;
                long by = 0; int nb = 0; uint32_t q = bl_adr & 0x7FFFF;
                for (int g = 0; g < 4096; g++) { uint8_t *b = &vram[q]; by += (long)(((b[12] | b[13] << 8) & 0x1FF) + 1) * (b[14] + 1); nb++; if (!(b[20] & 8)) break; q = (q + 21) & 0x7FFFF; }
                bl_busy_until = cyc + by / (getenv("BLSPEED") ? atoi(getenv("BLSPEED")) : 4) + 20 * nb;
            } else run_blitter();
          } break;
        case 0x1E: memac_ctrl = v; break;
        case 0x1F: memac_bank = v; break;
        }
        return;
    }
    if (a == 0xD301) { portb = v; return; }
    if (a >= 0xD500 && a < 0xD600) { cart_access(a); return; }
    if (cart_on && a >= 0xA000 && a < 0xC000) return;
    if (a >= 0xD000 && a < 0xD800) return;
    if (a >= 0xC000 && (portb & 1)) return;      // OS ROM switched in
    ram[a] = v;
}

static void run_until_pc(uint16_t stop, uint64_t limit) {
    uint64_t start = cyc;
    while (cpu->GetPC() != stop) {
        uint64_t c = 0;
        cpu->Run(1, c, mos6502::INST_COUNT);
        cyc += c;
        if (bl_pending && cyc >= bl_busy_until) { bl_pending = 0; uint32_t sv = bl_adr; bl_adr = bl_pend_adr; run_blitter(); bl_adr = sv; }
        if (cyc - start > limit) { fprintf(stderr, "timeout at PC=%04x\n", cpu->GetPC()); exit(1); }
    }
}

static void call(uint16_t addr) {
    // push return address STOP-1 so RTS lands on STOP
    const uint16_t STOP = 0x0100 + 0x80; // unused stack area as a sentinel
    uint8_t s = cpu->GetS();
    ram[0x100 + s] = (STOP - 1) >> 8; s--;
    ram[0x100 + s] = (STOP - 1) & 0xFF; s--;
    cpu->SetS(s);
    cpu->SetPC(addr);
    run_until_pc(STOP, 400000000ULL);
}

static void render(const char *path) {
    const int W = 320, H = 240;   // scanlines 8..247
    std::vector<uint8_t> img(W * H * 3, 0);
    uint32_t p = xdl_adr & 0x7FFFF;
    int line = 0;
    bool gm = false;
    uint32_t ov = 0; int step = 0; int opal = 1;
    bool end = false;
    while (!end && line < H) {
        uint16_t f = vram[p] | vram[p + 1] << 8; p += 2;
        int rpt = 0;
        if (f & 0x0020) rpt = vram[p++];
        if (f & 0x0040) { ov = vram[p] | vram[p + 1] << 8 | vram[p + 2] << 16; step = vram[p + 3] | vram[p + 4] << 8; p += 5; }
        if (f & 0x0080) p += 2;
        if (f & 0x0100) p += 1;
        if (f & 0x0200) p += 5;
        if (f & 0x0400) p += 4;
        if (f & 0x0800) { opal = (vram[p] >> 4) & 3; p += 2; }
        if (f & 0x0004) gm = false;
        if (f & 0x0002) gm = true;
        if (f & 0x8000) end = true;
        for (int i = 0; i <= rpt && line < H; i++, line++) {
            if (gm) {
                for (int x = 0; x < W; x++) {
                    uint8_t c = vram[(ov + x) & 0x7FFFF];
                    memcpy(&img[(line * W + x) * 3], pal[opal][c], 3);
                }
                ov += step;
            }
        }
    }
    FILE *fp = fopen(path, "wb");
    fprintf(fp, "P6\n%d %d\n255\n", W, H);
    fwrite(img.data(), 1, img.size(), fp);
    fclose(fp);
}

int main(int argc, char **argv) {
    if (getenv("RANDRAM")) {   // power-on garbage, like real hardware / Altirra
        unsigned x = atoi(getenv("RANDRAM")) * 2654435761u + 1;
        int rlo = getenv("RLO") ? strtol(getenv("RLO"), 0, 16) : 0, rhi = getenv("RHI") ? strtol(getenv("RHI"), 0, 16) : 0x10000;
        bool rv = !getenv("NOVRAM");
        for (int i = 0; i < 65536; i++) { x = x * 1103515245u + 12345u; if ((i < 0xD000 || i >= 0xD800) && i >= rlo && i < rhi) ram[i] = x >> 16; }
        if (rv) for (int i = 0; i < 512 * 1024; i++) { x = x * 1103515245u + 12345u; vram[i] = x >> 16; }
    }
    if (argc < 4) { fprintf(stderr, "usage\n"); return 1; }
    FILE *f = fopen(argv[1], "rb");
    std::vector<uint8_t> x;
    { int c; while ((c = fgetc(f)) != EOF) x.push_back(c); fclose(f); }
    // script
    std::multimap<int, std::string> script;
    FILE *sf = fopen(argv[2], "r");
    char buf[256];
    while (fgets(buf, sizeof buf, sf)) {
        int fr; char rest[200];
        if (sscanf(buf, "%d %199[^\n]", &fr, rest) == 2) script.insert({fr, rest});
    }
    fclose(sf);
    std::string outdir = argv[3];

    if (getenv("ASYNC")) async_mode = atoi(getenv("ASYNC"));
    if (getenv("VWATCH")) sscanf(getenv("VWATCH"), "%x,%x", &vw_lo, &vw_hi);
    cpu = new mos6502(bus_read, bus_write);
    cpu->Reset();
    cpu->SetS(0xFF);
    // load
    size_t i = 0;
    uint16_t runad = 0;
    std::string fn = argv[1];
    if (fn.size() > 4 && (fn.substr(fn.size() - 4) == ".car" || fn.substr(fn.size() - 4) == ".CAR")) {
        // cartridge: bank 0, start at RUN ($BFFA) and stop when the game's main is reached
        cart.assign(x.begin() + 16, x.end());
        cart_on = true; cart_bank = 0;
        runad = cart[0x1FF8] | cart[0x1FF9] << 8;
        uint16_t crun = cart[0x1FFA] | cart[0x1FFB] << 8;
        cpu->SetPC(crun);
        run_until_pc(runad, 4000000000ULL);
        i = x.size();
    }
    while (i < x.size()) {
        if (x[i] == 0xFF && x[i + 1] == 0xFF) i += 2;
        uint16_t s = x[i] | x[i + 1] << 8, e = x[i + 2] | x[i + 3] << 8; i += 4;
        ram[0x2E2] = ram[0x2E3] = 0;
        for (uint32_t a = s; a <= e; a++) {
            int b = ext_bank(a);
            if (b >= 0) xram[b][a - 0x4000] = x[i++]; else ram[a] = x[i++];
        }
        uint16_t ini = ram[0x2E2] | ram[0x2E3] << 8;
        if (ini) { call(ini); }
        if (s <= 0x2E0 && e >= 0x2E1) runad = ram[0x2E0] | ram[0x2E1] << 8;
    }
    fprintf(stderr, "loaded, RUNAD=%04x, cycles=%llu\n", runad, (unsigned long long)cyc);
    // align to a frame start, then start main
    cyc = 0;
    {
        uint8_t s = cpu->GetS();
        ram[0x100 + s] = 0x01; s--; ram[0x100 + s] = 0x7F; s--;   // RTS -> $0180
        cpu->SetS(s);
        cpu->SetPC(runad);
    }
    const uint64_t FRAME = (uint64_t)LINE_CYC * LINES;
    uint16_t watch = getenv("WATCH") ? (uint16_t)strtol(getenv("WATCH"), 0, 16) : 0;
    int maxbusy = 0; uint64_t lastwatch = 0; int overruns = 0;
    static uint64_t prof[65536];
    int prof_a = 0, prof_b = -1; bool prof_on = false;
    if (getenv("PROF")) { sscanf(getenv("PROF"), "%d,%d", &prof_a, &prof_b); prof_on = true; }
    int frame = 0;
    uint64_t next_frame = FRAME;
    while (true) {
        if (cpu->GetPC() == 0x0180) { fprintf(stderr, "program returned at frame %d\n", frame); break; }
        if (watch && cpu->GetPC() == watch + 3) lastwatch = cyc;      // wait_safe returned
        if (watch && cpu->GetPC() == watch && lastwatch && frame > 5) {   // back at the loop top
            int busy = (int)(cyc - lastwatch);
            if (busy > maxbusy) maxbusy = busy;
            if (getenv("ALLF")) printf("f%d %d\n", frame, busy);
            if (busy > (int)FRAME - 2000) { overruns++; if (getenv("VERBOSE")) printf("overrun frame %d: %d\n", frame, busy); }
        }
        uint64_t c = 0;
        uint16_t pcb = cpu->GetPC();
        static uint16_t ring[64]; static int rp = 0; static int brk_done = 0;
        ring[rp++ & 63] = pcb;
        if (getenv("BREAK") && !brk_done && pcb == (uint16_t)strtol(getenv("BREAK"), 0, 16)) {
            brk_done = 1; printf("break at frame %d, last PCs:", frame);
            for (int j = 0; j < 64; j++) printf(" %04x", ring[(rp + j) & 63]); printf("\n");
        }
        cpu->Run(1, c, mos6502::INST_COUNT);
        cyc += c;
        if (bl_pending && cyc >= bl_busy_until) { bl_pending = 0; uint32_t sv = bl_adr; bl_adr = bl_pend_adr; run_blitter(); bl_adr = sv; }
        if (prof_on && frame >= prof_a && frame <= prof_b) prof[pcb] += c;
        if (cyc >= next_frame) {
            next_frame += FRAME;
            if (blit_bytes_frame > blit_bytes_max && frame > 30) blit_bytes_max = blit_bytes_frame;
            blit_bytes_frame = 0; blits_frame = 0;
            frame++; vw_frame = frame;
            auto rng = script.equal_range(frame);
            bool stop = false;
            for (auto it = rng.first; it != rng.second; ++it) {
                const std::string &cmd = it->second;
                if (cmd.rfind("consol", 0) == 0) consol = (int)strtol(cmd.c_str() + 7, 0, 0);
                else if (cmd.rfind("trig", 0) == 0) trig = cmd.c_str()[5] == '1';
                else if (cmd.rfind("joy", 0) == 0) joy = (uint8_t)strtol(cmd.c_str() + 4, 0, 0);
                else if (cmd.rfind("key", 0) == 0) {
                    if (cmd.find("none") != std::string::npos) key = -1;
                    else key = (int)strtol(cmd.c_str() + 4, 0, 0);
                } else if (cmd.rfind("shot", 0) == 0) {
                    char p[512]; snprintf(p, sizeof p, "%s/f%05d.ppm", outdir.c_str(), frame);
                    render(p);
                } else if (cmd.rfind("dump", 0) == 0) {
                    printf("frame %d hx=%d hy=%d dir=%d hframe=%d hst=%d cam=%d,%d hp=%d mp=%d pc=%04x\n", frame,
                           ram[0x93] | ram[0x94] << 8, ram[0x95] | ram[0x96] << 8, ram[0x98], ram[0x9B], ram[0xDB],
                           ram[0xA8], ram[0xA9], ram[0xD0], ram[0xD2], cpu->GetPC());
                } else if (cmd.rfind("peek", 0) == 0) {
                    unsigned a, n; char lab[64] = ""; sscanf(cmd.c_str() + 5, "%x %u %63s", &a, &n, lab);
                    printf("frame %d %s:", frame, lab);
                    for (unsigned j = 0; j < n; j++) printf(" %d", ram[(a + j) & 0xFFFF]);
                    printf("\n");
                } else if (cmd.rfind("poke", 0) == 0) {
                    unsigned a, v; sscanf(cmd.c_str() + 5, "%x %x", &a, &v); ram[a & 0xFFFF] = v;
                } else if (cmd.rfind("end", 0) == 0) stop = true;
            }
            if (stop) break;
        }
    }
    printf("max blitter bytes in a frame: %ld\n", blit_bytes_max);
    if (prof_on) { FILE *pf = fopen("prof.txt", "w"); for (int i = 0; i < 65536; i++) if (prof[i]) fprintf(pf, "%04x %llu\n", i, (unsigned long long)prof[i]); fclose(pf); }
    if (watch) printf("max loop period %d cycles (frame %d), overruns %d\n", maxbusy, (int)FRAME, overruns);
    return 0;
}
