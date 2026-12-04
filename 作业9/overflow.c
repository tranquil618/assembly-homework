#include <stdio.h>
#include <dos.h>

/* 中断处理程序只记录事件，回到主程序后再输出。 */
static volatile unsigned overflow_count = 0;
static void (__interrupt __far *old_int4)(void);

/* __interrupt 让编译器保存现场，并以 IRET 返回。 */
static void __interrupt __far overflow_handler(void)
{
    ++overflow_count;
}

/* 运算在汇编里进行，避免执行 C 的有符号溢出表达式。
   ADD 与 INTO 必须相邻，防止 OF 被其他指令改写。 */
static unsigned char add_and_check(unsigned char left, unsigned char right)
{
    unsigned char result;
    __asm {
        mov al, left
        add al, right
        into
        mov result, al
    }
    return result;
}

static int run_case(const char *name, unsigned char left,
                    unsigned char right, unsigned expected_result,
                    unsigned expected_interrupts)
{
    unsigned before = overflow_count;
    unsigned result = add_and_check(left, right);
    unsigned events = overflow_count - before;
    int ok = result == expected_result && events == expected_interrupts;

    printf("%s: result=%u, INT4=%u, %s\n",
           name, result, events, ok ? "PASS" : "FAIL");
    return ok;
}

int main(void)
{
    int ok = 1;
    int restored;

    old_int4 = _dos_getvect(4);
    _dos_setvect(4, overflow_handler);

    puts("8-bit signed addition / INTO demonstration");
    /* 使用按位与，而非短路逻辑，确保每个案例都执行。 */
    ok &= run_case("100 + 20", 100, 20, 120, 0);
    ok &= run_case("127 + 1", 127, 1, 128, 1);
    ok &= run_case("-128 + (-1)", 128, 255, 127, 1);
    ok &= run_case("-1 + 1", 255, 1, 0, 0);

    /* 恢复向量后才能退出，避免它指向已经释放的程序内存。 */
    _dos_setvect(4, old_int4);
    restored = _dos_getvect(4) == old_int4;
    printf("Overflow reports: %u\n", overflow_count);
    printf("Original INT4 vector restored: %s\n", restored ? "YES" : "NO");
    return ok && restored ? 0 : 1;
}
