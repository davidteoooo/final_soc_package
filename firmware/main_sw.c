#include <stdint.h>

#define IMAGE_W   5u
#define IMAGE_H   5u
#define OUT_BASE  0x00000100u

static inline int32_t iabs32(int32_t v) {
    return (v < 0) ? -v : v;
}

int main(void) {
    volatile uint32_t *img = (volatile uint32_t *)0x00000000u;
    volatile uint32_t *out = (volatile uint32_t *)OUT_BASE;

    // Clear the whole 5x5 output frame first.
    for (uint32_t i = 0; i < IMAGE_W * IMAGE_H; ++i) {
        out[i] = 0;
    }

    // Sobel output is written into the top-left 3x3 region
    // of the 5x5 output frame (same layout as the accelerator).
    uint32_t top = 0;
    uint32_t out_idx = 0;

    for (uint32_t y = 1; y < (IMAGE_H - 1); ++y) {
        uint32_t mid = top + IMAGE_W;
        uint32_t bot = mid + IMAGE_W;

        for (uint32_t x = 1; x < (IMAGE_W - 1); ++x) {
            int32_t p00 = (int32_t)(img[top + 0] & 0xFFu);
            int32_t p01 = (int32_t)(img[top + 1] & 0xFFu);
            int32_t p02 = (int32_t)(img[top + 2] & 0xFFu);

            int32_t p10 = (int32_t)(img[mid + 0] & 0xFFu);
            int32_t p11 = (int32_t)(img[mid + 1] & 0xFFu);
            int32_t p12 = (int32_t)(img[mid + 2] & 0xFFu);

            int32_t p20 = (int32_t)(img[bot + 0] & 0xFFu);
            int32_t p21 = (int32_t)(img[bot + 1] & 0xFFu);
            int32_t p22 = (int32_t)(img[bot + 2] & 0xFFu);

            int32_t gx = (p02 + (p12 << 1) + p22) - (p00 + (p10 << 1) + p20);
            int32_t gy = (p20 + (p21 << 1) + p22) - (p00 + (p01 << 1) + p02);

            out[out_idx++] = (uint32_t)(iabs32(gx) + iabs32(gy));

            top++;
            mid++;
            bot++;
        }

        // Skip the two border positions at the end of each 5-wide frame row.
        out_idx += 2;
        top += 2;
    }

    for (;;) {
        // done
    }
}
