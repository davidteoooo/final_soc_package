#include <stdint.h>

#define ACC_BASE   0x20000000u
#define OUT_BASE   0x00000100u

static inline volatile uint32_t *acc_regs(void) {
    return (volatile uint32_t *)ACC_BASE;
}

int main(void) {
    volatile uint32_t *acc = acc_regs();

    // MMIO:
    // 0x00 control/start
    // 0x04 input base
    // 0x08 output base
    // 0x0C status (busy/done)
    acc[1] = 0x00000000u;
    acc[2] = OUT_BASE;

    // start accelerator
    acc[0] = 1u;

    // wait for busy to go high, then low
    while ((acc[3] & 0x2u) == 0u) {
        // wait start accepted
    }
    while ((acc[3] & 0x2u) != 0u) {
        // wait finish
    }

    for (;;) {
        // done
    }
}
