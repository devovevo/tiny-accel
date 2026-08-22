// main.c - Bare-metal hardware test program
#define LED_PORT (*(volatile unsigned int *)0x40000000)

void delay(volatile int count) {
    while (count > 0) {
        count--;
    }
}

int main(void) {
    int counter = 0;
    while (1) {
        LED_PORT = counter++;
        delay(100000);
    }
    return 0;
}
