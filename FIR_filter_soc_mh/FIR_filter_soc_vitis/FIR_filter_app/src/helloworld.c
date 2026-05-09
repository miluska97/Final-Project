#include "xparameters.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "unistd.h"
#include "stdlib.h"

#define FIR_BASE    0x43C00000
#define REG0_CONTROL     (FIR_BASE + 0x00)
#define REG1_INPUT       (FIR_BASE + 0x04)
#define REG2_READY       (FIR_BASE + 0x08)
#define REG3_OUTPUT      (FIR_BASE + 0x0C)
#define REG4_STATUS      (FIR_BASE + 0x10)

// Control bits
#define S_VALID          (1 << 0)
#define FILTER_SEL       (1 << 1)
#define R_READY          (1 << 0)

// Status bits
#define R_VALID_MASK     (1 << 0)
#define S_READY_MASK     (1 << 1)
#define OVERFLOW_MASK    (1 << 2)
#define STATE_SHIFT       3
#define STATE_MASK       (0x3 << STATE_SHIFT)

#define POLL_TIMEOUT     2000000


// LED State on ZYBO Z7-10
// LED0 (M14) = r_valid
// LED1 (M15) = s_ready
// LED2 (G14) = overflow
// LED3 (D18) = state_out[0]


void print_led_state(void) {
    u32 status = Xil_In32(REG4_STATUS);
    u32 state  = (status & STATE_MASK) >> STATE_SHIFT;
}
void print_menu(u8 current_mode) {

    xil_printf(" Current mode: %s\r\n",
        current_mode == 0 ? ">>> LOW-PASS  <<<" :
        current_mode == 1 ? ">>> HIGH-PASS <<<" :
                            ">>> BYPASS    <<<");
    xil_printf("--------------------------------------\r\n");
    xil_printf(" L - Low-pass  filter\r\n");
    xil_printf(" H - High-pass filter\r\n");
    xil_printf(" B - Bypass (no filter)\r\n");
    xil_printf(" Enter choice: ");
}

int send_sample(s16 sample) {
    u32 status;
    u32 ctrl    = Xil_In32(REG0_CONTROL);
    int timeout = POLL_TIMEOUT;

    // Step 1: Wait for s_ready (FSM in IDLE)
    xil_printf("\r\n[1] Waiting for filter ready");
    do {
        status = Xil_In32(REG4_STATUS);
        if (--timeout <= 0) {
            xil_printf(" TIMEOUT!\r\n");
            return -1;
        }
    } while (!(status & S_READY_MASK));
    xil_printf(" OK\r\n");
    xil_printf("    LED1(s_ready)=ON  - Filter is waiting\r\n");

    // Step 2: Write sample
    Xil_Out32(REG1_INPUT, (u32)(u16)sample);
    xil_printf("[2] Sent sample: 0x%04X (%d)\r\n", (u16)sample, (int)sample);

    // Step 3: Pulse s_valid
    Xil_Out32(REG0_CONTROL, ctrl | S_VALID);
    usleep(1);
    Xil_Out32(REG0_CONTROL, ctrl & ~S_VALID);
    xil_printf("[3] FSM: IDLE -> LOAD -> COMPUTE (8 taps)...\r\n");
    xil_printf("    LED1(s_ready)=OFF - Filter is busy\r\n");

    // Step 4: Wait for r_valid
    timeout = POLL_TIMEOUT;
    do {
        status = Xil_In32(REG4_STATUS);
        if (--timeout <= 0) {
            xil_printf("    TIMEOUT waiting for result!\r\n");
            return -1;
        }
    } while (!(status & R_VALID_MASK));

    // Step 5: Read result
    s16 result = (s16)(Xil_In32(REG3_OUTPUT) & 0xFFFF);
    xil_printf("[4] FSM: OUTPUT state\r\n");
    xil_printf("    LED0(r_valid)=ON  - Result is ready!\r\n");
    xil_printf("    Result: 0x%04X (%d)\r\n", (u16)result, (int)result);

    if (status & OVERFLOW_MASK)
        xil_printf("    LED2(overflow)=ON - WARNING: overflow!\r\n");

    // Step 6: Show LEDs
    print_led_state();

    // Step 7: Acknowledge result
    Xil_Out32(REG2_READY, R_READY);
    usleep(1);
    Xil_Out32(REG2_READY, 0x00);
    xil_printf("[5] Acknowledged. FSM back to IDLE\r\n");
    xil_printf("    LED0(r_valid)=OFF, LED1(s_ready)=ON\r\n");

    return (int)result;
}

int main(void) {
    char choice;
    u8   current_mode = 0; // 0=lowpass, 1=highpass, 2=bypas

    // Init: low-pass, all signals deasserted
    Xil_Out32(REG0_CONTROL, 0x00);
    Xil_Out32(REG1_INPUT,   0x00);
    Xil_Out32(REG2_READY,   0x00);
    xil_printf("[INIT] Low-pass mode, filter ready\r\n");
    print_led_state();

    while (1) {
        print_menu(current_mode);
        choice = inbyte();

        // Accept both upper and lower case
        if (choice >= 'a' && choice <= 'z')
            choice -= 32;

        xil_printf("%c\r\n", choice);

        switch (choice) {

            case 'L':
                current_mode = 0;
                Xil_Out32(REG0_CONTROL,
                    Xil_In32(REG0_CONTROL) & ~FILTER_SEL);
                xil_printf("\r\n[MODE] LOW-PASS selected\r\n");
                xil_printf("  filter_sel=0 written to REG0\r\n");
                xil_printf("  ROM will use coefficients:\r\n");
                xil_printf("  03D3 F910 0000 3B37 3B37 0000 F910 03D3\r\n");
                xil_printf("  Send a sample (S) to see LED changes\r\n");
                break;

            case 'H':
                current_mode = 1;
                Xil_Out32(REG0_CONTROL,
                    Xil_In32(REG0_CONTROL) | FILTER_SEL);
                xil_printf("\r\n[MODE] HIGH-PASS selected\r\n");
                xil_printf("  filter_sel=1 written to REG0\r\n");
                xil_printf("  ROM will use coefficients:\r\n");
                xil_printf("  FC2D 06F0 0000 C4C9 44C9 0000 06F0 FC2D\r\n");
                xil_printf("  Send a sample (S) to see LED changes\r\n");
                break;

            case 'B':
                current_mode = 2;
                xil_printf("\r\n[MODE] BYPASS selected\r\n");
                xil_printf("  Input passed directly, FSM not triggered\r\n");
                xil_printf("  LEDs stay in last state\r\n");
                break;

            case 'S':
                if (current_mode == 2) {
                    // Bypass: just echo a fixed sample
                    xil_printf("\r\n[BYPASS] Echoing 0x7FFF (no filter)\r\n");
                    xil_printf("  Result: 0x7FFF (32767)\r\n");
                    xil_printf("  LEDs unchanged (FSM not triggered)\r\n");
                } else {
                    xil_printf("\r\n[SEND] Sending impulse 0x7FFF through %s filter\r\n",
                        current_mode == 0 ? "LOW-PASS" : "HIGH-PASS");
                    send_sample(0x7FFF);
                }
                break;

            default:
                xil_printf("\r\n[?] Press L, H, B, or S\r\n");
                break;
        }
    }

    return 0;
}
