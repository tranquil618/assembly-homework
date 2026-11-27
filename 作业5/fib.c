#include <stdio.h>

#define LIMIT 100
#define DIGITS 21

static unsigned char values[LIMIT + 1][DIGITS] = {{0}, {1}};
static unsigned char ready[LIMIT + 1] = {1, 1};

static const unsigned char *fib(unsigned n)
{
    if (!ready[n]) {
        const unsigned char *left = fib(n - 1);
        const unsigned char *right = fib(n - 2);
        unsigned carry = 0;
        unsigned i;

        for (i = 0; i < DIGITS; ++i) {
            unsigned sum = left[i] + right[i] + carry;
            values[n][i] = (unsigned char)(sum % 10);
            carry = sum / 10;
        }
        ready[n] = 1;
    }
    return values[n];
}

static unsigned read_n(void)
{
    unsigned n = 0;
    unsigned count = 0;
    int ch;

    while ((ch = getchar()) != '\n' && ch != EOF) {
        if (ch < '0' || ch > '9' || ++count > 3)
            return 0;
        n = n * 10 + (unsigned)(ch - '0');
        if (n > LIMIT)
            return 0;
    }
    return n;
}

int main(void)
{
    unsigned n;
    const unsigned char *digits;
    int i = DIGITS - 1;

    fputs("Please input n (1-100): ", stdout);
    fflush(stdout);
    n = read_n();
    if (n == 0) {
        puts("Invalid input.");
        return 1;
    }

    digits = fib(n);
    while (i > 0 && digits[i] == 0)
        --i;
    for (; i >= 0; --i)
        putchar('0' + digits[i]);
    putchar('\n');
    return 0;
}
