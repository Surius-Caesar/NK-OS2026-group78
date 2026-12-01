
bin/kernel:     file format elf64-littleriscv


Disassembly of section .text:

ffffffffc0200000 <kern_entry>:
    .globl kern_entry
kern_entry:
    # a0: hartid
    # a1: dtb physical address
    # save hartid and dtb address
    la t0, boot_hartid
ffffffffc0200000:	0000b297          	auipc	t0,0xb
ffffffffc0200004:	00028293          	mv	t0,t0
    sd a0, 0(t0)
ffffffffc0200008:	00a2b023          	sd	a0,0(t0) # ffffffffc020b000 <boot_hartid>
    la t0, boot_dtb
ffffffffc020000c:	0000b297          	auipc	t0,0xb
ffffffffc0200010:	ffc28293          	addi	t0,t0,-4 # ffffffffc020b008 <boot_dtb>
    sd a1, 0(t0)
ffffffffc0200014:	00b2b023          	sd	a1,0(t0)
    # t0 := 三级页表的虚拟地址
    lui     t0, %hi(boot_page_table_sv39)
ffffffffc0200018:	c020a2b7          	lui	t0,0xc020a
    # t1 := 0xffffffff40000000 即虚实映射偏移量
    li      t1, 0xffffffffc0000000 - 0x80000000
ffffffffc020001c:	ffd0031b          	addiw	t1,zero,-3
ffffffffc0200020:	037a                	slli	t1,t1,0x1e
    # t0 减去虚实映射偏移量 0xffffffff40000000，变为三级页表的物理地址
    sub     t0, t0, t1
ffffffffc0200022:	406282b3          	sub	t0,t0,t1
    # t0 >>= 12，变为三级页表的物理页号
    srli    t0, t0, 12
ffffffffc0200026:	00c2d293          	srli	t0,t0,0xc

    # t1 := 8 << 60，设置 satp 的 MODE 字段为 Sv39
    li      t1, 8 << 60
ffffffffc020002a:	fff0031b          	addiw	t1,zero,-1
ffffffffc020002e:	137e                	slli	t1,t1,0x3f
    # 将刚才计算出的预设三级页表物理页号附加到 satp 中
    or      t0, t0, t1
ffffffffc0200030:	0062e2b3          	or	t0,t0,t1
    # 将算出的 t0(即新的MODE|页表基址物理页号) 覆盖到 satp 中
    csrw    satp, t0
ffffffffc0200034:	18029073          	csrw	satp,t0
    # 使用 sfence.vma 指令刷新 TLB
    sfence.vma
ffffffffc0200038:	12000073          	sfence.vma
    # 从此，我们给内核搭建出了一个完美的虚拟内存空间！
    #nop # 可能映射的位置有些bug。。插入一个nop
    
    # 我们在虚拟内存空间中：随意将 sp 设置为虚拟地址！
    lui sp, %hi(bootstacktop)
ffffffffc020003c:	c020a137          	lui	sp,0xc020a

    # 我们在虚拟内存空间中：随意跳转到虚拟地址！
    # 跳转到 kern_init
    lui t0, %hi(kern_init)
ffffffffc0200040:	c02002b7          	lui	t0,0xc0200
    addi t0, t0, %lo(kern_init)
ffffffffc0200044:	04a28293          	addi	t0,t0,74 # ffffffffc020004a <kern_init>
    jr t0
ffffffffc0200048:	8282                	jr	t0

ffffffffc020004a <kern_init>:
void grade_backtrace(void);

int kern_init(void)
{
    extern char edata[], end[];
    memset(edata, 0, end - edata);
ffffffffc020004a:	000a6517          	auipc	a0,0xa6
ffffffffc020004e:	30650513          	addi	a0,a0,774 # ffffffffc02a6350 <buf>
ffffffffc0200052:	000aa617          	auipc	a2,0xaa
ffffffffc0200056:	7aa60613          	addi	a2,a2,1962 # ffffffffc02aa7fc <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	6b8050ef          	jal	ra,ffffffffc020571a <memset>
    dtb_init();
ffffffffc0200066:	558000ef          	jal	ra,ffffffffc02005be <dtb_init>
    cons_init(); // init the console
ffffffffc020006a:	4e2000ef          	jal	ra,ffffffffc020054c <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006e:	00005597          	auipc	a1,0x5
ffffffffc0200072:	6da58593          	addi	a1,a1,1754 # ffffffffc0205748 <etext+0x4>
ffffffffc0200076:	00005517          	auipc	a0,0x5
ffffffffc020007a:	6f250513          	addi	a0,a0,1778 # ffffffffc0205768 <etext+0x24>
ffffffffc020007e:	116000ef          	jal	ra,ffffffffc0200194 <cprintf>

    print_kerninfo();
ffffffffc0200082:	15a000ef          	jal	ra,ffffffffc02001dc <print_kerninfo>

    // grade_backtrace();

    pmm_init(); // init physical memory management
ffffffffc0200086:	7c8020ef          	jal	ra,ffffffffc020284e <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	0f1000ef          	jal	ra,ffffffffc020097a <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	0ef000ef          	jal	ra,ffffffffc020097c <idt_init>

    vmm_init();  // init virtual memory management
ffffffffc0200092:	27d030ef          	jal	ra,ffffffffc0203b0e <vmm_init>
    proc_init(); // init process table
ffffffffc0200096:	3ac040ef          	jal	ra,ffffffffc0204442 <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009a:	460000ef          	jal	ra,ffffffffc02004fa <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc020009e:	0d1000ef          	jal	ra,ffffffffc020096e <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a2:	795040ef          	jal	ra,ffffffffc0205036 <cpu_idle>

ffffffffc02000a6 <readline>:
 * The readline() function returns the text of the line read. If some errors
 * are happened, NULL is returned. The return value is a global variable,
 * thus it should be copied before it is used.
 * */
char *
readline(const char *prompt) {
ffffffffc02000a6:	715d                	addi	sp,sp,-80
ffffffffc02000a8:	e486                	sd	ra,72(sp)
ffffffffc02000aa:	e0a6                	sd	s1,64(sp)
ffffffffc02000ac:	fc4a                	sd	s2,56(sp)
ffffffffc02000ae:	f84e                	sd	s3,48(sp)
ffffffffc02000b0:	f452                	sd	s4,40(sp)
ffffffffc02000b2:	f056                	sd	s5,32(sp)
ffffffffc02000b4:	ec5a                	sd	s6,24(sp)
ffffffffc02000b6:	e85e                	sd	s7,16(sp)
    if (prompt != NULL) {
ffffffffc02000b8:	c901                	beqz	a0,ffffffffc02000c8 <readline+0x22>
ffffffffc02000ba:	85aa                	mv	a1,a0
        cprintf("%s", prompt);
ffffffffc02000bc:	00005517          	auipc	a0,0x5
ffffffffc02000c0:	6b450513          	addi	a0,a0,1716 # ffffffffc0205770 <etext+0x2c>
ffffffffc02000c4:	0d0000ef          	jal	ra,ffffffffc0200194 <cprintf>
readline(const char *prompt) {
ffffffffc02000c8:	4481                	li	s1,0
    while (1) {
        c = getchar();
        if (c < 0) {
            return NULL;
        }
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000ca:	497d                	li	s2,31
            cputchar(c);
            buf[i ++] = c;
        }
        else if (c == '\b' && i > 0) {
ffffffffc02000cc:	49a1                	li	s3,8
            cputchar(c);
            i --;
        }
        else if (c == '\n' || c == '\r') {
ffffffffc02000ce:	4aa9                	li	s5,10
ffffffffc02000d0:	4b35                	li	s6,13
            buf[i ++] = c;
ffffffffc02000d2:	000a6b97          	auipc	s7,0xa6
ffffffffc02000d6:	27eb8b93          	addi	s7,s7,638 # ffffffffc02a6350 <buf>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000da:	3fe00a13          	li	s4,1022
        c = getchar();
ffffffffc02000de:	0ee000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000e2:	00054a63          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc02000e6:	00a95a63          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc02000ea:	029a5263          	bge	s4,s1,ffffffffc020010e <readline+0x68>
        c = getchar();
ffffffffc02000ee:	0de000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc02000f2:	fe055ae3          	bgez	a0,ffffffffc02000e6 <readline+0x40>
            return NULL;
ffffffffc02000f6:	4501                	li	a0,0
ffffffffc02000f8:	a091                	j	ffffffffc020013c <readline+0x96>
        else if (c == '\b' && i > 0) {
ffffffffc02000fa:	03351463          	bne	a0,s3,ffffffffc0200122 <readline+0x7c>
ffffffffc02000fe:	e8a9                	bnez	s1,ffffffffc0200150 <readline+0xaa>
        c = getchar();
ffffffffc0200100:	0cc000ef          	jal	ra,ffffffffc02001cc <getchar>
        if (c < 0) {
ffffffffc0200104:	fe0549e3          	bltz	a0,ffffffffc02000f6 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc0200108:	fea959e3          	bge	s2,a0,ffffffffc02000fa <readline+0x54>
ffffffffc020010c:	4481                	li	s1,0
            cputchar(c);
ffffffffc020010e:	e42a                	sd	a0,8(sp)
ffffffffc0200110:	0ba000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i ++] = c;
ffffffffc0200114:	6522                	ld	a0,8(sp)
ffffffffc0200116:	009b87b3          	add	a5,s7,s1
ffffffffc020011a:	2485                	addiw	s1,s1,1
ffffffffc020011c:	00a78023          	sb	a0,0(a5)
ffffffffc0200120:	bf7d                	j	ffffffffc02000de <readline+0x38>
        else if (c == '\n' || c == '\r') {
ffffffffc0200122:	01550463          	beq	a0,s5,ffffffffc020012a <readline+0x84>
ffffffffc0200126:	fb651ce3          	bne	a0,s6,ffffffffc02000de <readline+0x38>
            cputchar(c);
ffffffffc020012a:	0a0000ef          	jal	ra,ffffffffc02001ca <cputchar>
            buf[i] = '\0';
ffffffffc020012e:	000a6517          	auipc	a0,0xa6
ffffffffc0200132:	22250513          	addi	a0,a0,546 # ffffffffc02a6350 <buf>
ffffffffc0200136:	94aa                	add	s1,s1,a0
ffffffffc0200138:	00048023          	sb	zero,0(s1)
            return buf;
        }
    }
}
ffffffffc020013c:	60a6                	ld	ra,72(sp)
ffffffffc020013e:	6486                	ld	s1,64(sp)
ffffffffc0200140:	7962                	ld	s2,56(sp)
ffffffffc0200142:	79c2                	ld	s3,48(sp)
ffffffffc0200144:	7a22                	ld	s4,40(sp)
ffffffffc0200146:	7a82                	ld	s5,32(sp)
ffffffffc0200148:	6b62                	ld	s6,24(sp)
ffffffffc020014a:	6bc2                	ld	s7,16(sp)
ffffffffc020014c:	6161                	addi	sp,sp,80
ffffffffc020014e:	8082                	ret
            cputchar(c);
ffffffffc0200150:	4521                	li	a0,8
ffffffffc0200152:	078000ef          	jal	ra,ffffffffc02001ca <cputchar>
            i --;
ffffffffc0200156:	34fd                	addiw	s1,s1,-1
ffffffffc0200158:	b759                	j	ffffffffc02000de <readline+0x38>

ffffffffc020015a <cputch>:
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt)
{
ffffffffc020015a:	1141                	addi	sp,sp,-16
ffffffffc020015c:	e022                	sd	s0,0(sp)
ffffffffc020015e:	e406                	sd	ra,8(sp)
ffffffffc0200160:	842e                	mv	s0,a1
    cons_putc(c);
ffffffffc0200162:	3ec000ef          	jal	ra,ffffffffc020054e <cons_putc>
    (*cnt)++;
ffffffffc0200166:	401c                	lw	a5,0(s0)
}
ffffffffc0200168:	60a2                	ld	ra,8(sp)
    (*cnt)++;
ffffffffc020016a:	2785                	addiw	a5,a5,1
ffffffffc020016c:	c01c                	sw	a5,0(s0)
}
ffffffffc020016e:	6402                	ld	s0,0(sp)
ffffffffc0200170:	0141                	addi	sp,sp,16
ffffffffc0200172:	8082                	ret

ffffffffc0200174 <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int vcprintf(const char *fmt, va_list ap)
{
ffffffffc0200174:	1101                	addi	sp,sp,-32
ffffffffc0200176:	862a                	mv	a2,a0
ffffffffc0200178:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc020017a:	00000517          	auipc	a0,0x0
ffffffffc020017e:	fe050513          	addi	a0,a0,-32 # ffffffffc020015a <cputch>
ffffffffc0200182:	006c                	addi	a1,sp,12
{
ffffffffc0200184:	ec06                	sd	ra,24(sp)
    int cnt = 0;
ffffffffc0200186:	c602                	sw	zero,12(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc0200188:	16e050ef          	jal	ra,ffffffffc02052f6 <vprintfmt>
    return cnt;
}
ffffffffc020018c:	60e2                	ld	ra,24(sp)
ffffffffc020018e:	4532                	lw	a0,12(sp)
ffffffffc0200190:	6105                	addi	sp,sp,32
ffffffffc0200192:	8082                	ret

ffffffffc0200194 <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int cprintf(const char *fmt, ...)
{
ffffffffc0200194:	711d                	addi	sp,sp,-96
    va_list ap;
    int cnt;
    va_start(ap, fmt);
ffffffffc0200196:	02810313          	addi	t1,sp,40 # ffffffffc020a028 <boot_page_table_sv39+0x28>
{
ffffffffc020019a:	8e2a                	mv	t3,a0
ffffffffc020019c:	f42e                	sd	a1,40(sp)
ffffffffc020019e:	f832                	sd	a2,48(sp)
ffffffffc02001a0:	fc36                	sd	a3,56(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001a2:	00000517          	auipc	a0,0x0
ffffffffc02001a6:	fb850513          	addi	a0,a0,-72 # ffffffffc020015a <cputch>
ffffffffc02001aa:	004c                	addi	a1,sp,4
ffffffffc02001ac:	869a                	mv	a3,t1
ffffffffc02001ae:	8672                	mv	a2,t3
{
ffffffffc02001b0:	ec06                	sd	ra,24(sp)
ffffffffc02001b2:	e0ba                	sd	a4,64(sp)
ffffffffc02001b4:	e4be                	sd	a5,72(sp)
ffffffffc02001b6:	e8c2                	sd	a6,80(sp)
ffffffffc02001b8:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
ffffffffc02001ba:	e41a                	sd	t1,8(sp)
    int cnt = 0;
ffffffffc02001bc:	c202                	sw	zero,4(sp)
    vprintfmt((void *)cputch, &cnt, fmt, ap);
ffffffffc02001be:	138050ef          	jal	ra,ffffffffc02052f6 <vprintfmt>
    cnt = vcprintf(fmt, ap);
    va_end(ap);
    return cnt;
}
ffffffffc02001c2:	60e2                	ld	ra,24(sp)
ffffffffc02001c4:	4512                	lw	a0,4(sp)
ffffffffc02001c6:	6125                	addi	sp,sp,96
ffffffffc02001c8:	8082                	ret

ffffffffc02001ca <cputchar>:

/* cputchar - writes a single character to stdout */
void cputchar(int c)
{
    cons_putc(c);
ffffffffc02001ca:	a651                	j	ffffffffc020054e <cons_putc>

ffffffffc02001cc <getchar>:
    return cnt;
}

/* getchar - reads a single non-zero character from stdin */
int getchar(void)
{
ffffffffc02001cc:	1141                	addi	sp,sp,-16
ffffffffc02001ce:	e406                	sd	ra,8(sp)
    int c;
    while ((c = cons_getc()) == 0)
ffffffffc02001d0:	3b2000ef          	jal	ra,ffffffffc0200582 <cons_getc>
ffffffffc02001d4:	dd75                	beqz	a0,ffffffffc02001d0 <getchar+0x4>
        /* do nothing */;
    return c;
}
ffffffffc02001d6:	60a2                	ld	ra,8(sp)
ffffffffc02001d8:	0141                	addi	sp,sp,16
ffffffffc02001da:	8082                	ret

ffffffffc02001dc <print_kerninfo>:
 * print_kerninfo - print the information about kernel, including the location
 * of kernel entry, the start addresses of data and text segements, the start
 * address of free memory and how many memory that kernel has used.
 * */
void print_kerninfo(void)
{
ffffffffc02001dc:	1141                	addi	sp,sp,-16
    extern char etext[], edata[], end[], kern_init[];
    cprintf("Special kernel symbols:\n");
ffffffffc02001de:	00005517          	auipc	a0,0x5
ffffffffc02001e2:	59a50513          	addi	a0,a0,1434 # ffffffffc0205778 <etext+0x34>
{
ffffffffc02001e6:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001e8:	fadff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001ec:	00000597          	auipc	a1,0x0
ffffffffc02001f0:	e5e58593          	addi	a1,a1,-418 # ffffffffc020004a <kern_init>
ffffffffc02001f4:	00005517          	auipc	a0,0x5
ffffffffc02001f8:	5a450513          	addi	a0,a0,1444 # ffffffffc0205798 <etext+0x54>
ffffffffc02001fc:	f99ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc0200200:	00005597          	auipc	a1,0x5
ffffffffc0200204:	54458593          	addi	a1,a1,1348 # ffffffffc0205744 <etext>
ffffffffc0200208:	00005517          	auipc	a0,0x5
ffffffffc020020c:	5b050513          	addi	a0,a0,1456 # ffffffffc02057b8 <etext+0x74>
ffffffffc0200210:	f85ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc0200214:	000a6597          	auipc	a1,0xa6
ffffffffc0200218:	13c58593          	addi	a1,a1,316 # ffffffffc02a6350 <buf>
ffffffffc020021c:	00005517          	auipc	a0,0x5
ffffffffc0200220:	5bc50513          	addi	a0,a0,1468 # ffffffffc02057d8 <etext+0x94>
ffffffffc0200224:	f71ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc0200228:	000aa597          	auipc	a1,0xaa
ffffffffc020022c:	5d458593          	addi	a1,a1,1492 # ffffffffc02aa7fc <end>
ffffffffc0200230:	00005517          	auipc	a0,0x5
ffffffffc0200234:	5c850513          	addi	a0,a0,1480 # ffffffffc02057f8 <etext+0xb4>
ffffffffc0200238:	f5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc020023c:	000ab597          	auipc	a1,0xab
ffffffffc0200240:	9bf58593          	addi	a1,a1,-1601 # ffffffffc02aabfb <end+0x3ff>
ffffffffc0200244:	00000797          	auipc	a5,0x0
ffffffffc0200248:	e0678793          	addi	a5,a5,-506 # ffffffffc020004a <kern_init>
ffffffffc020024c:	40f587b3          	sub	a5,a1,a5
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200250:	43f7d593          	srai	a1,a5,0x3f
}
ffffffffc0200254:	60a2                	ld	ra,8(sp)
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200256:	3ff5f593          	andi	a1,a1,1023
ffffffffc020025a:	95be                	add	a1,a1,a5
ffffffffc020025c:	85a9                	srai	a1,a1,0xa
ffffffffc020025e:	00005517          	auipc	a0,0x5
ffffffffc0200262:	5ba50513          	addi	a0,a0,1466 # ffffffffc0205818 <etext+0xd4>
}
ffffffffc0200266:	0141                	addi	sp,sp,16
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc0200268:	b735                	j	ffffffffc0200194 <cprintf>

ffffffffc020026a <print_stackframe>:
 * jumping
 * to the kernel entry, the value of ebp has been set to zero, that's the
 * boundary.
 * */
void print_stackframe(void)
{
ffffffffc020026a:	1141                	addi	sp,sp,-16
    panic("Not Implemented!");
ffffffffc020026c:	00005617          	auipc	a2,0x5
ffffffffc0200270:	5dc60613          	addi	a2,a2,1500 # ffffffffc0205848 <etext+0x104>
ffffffffc0200274:	04f00593          	li	a1,79
ffffffffc0200278:	00005517          	auipc	a0,0x5
ffffffffc020027c:	5e850513          	addi	a0,a0,1512 # ffffffffc0205860 <etext+0x11c>
{
ffffffffc0200280:	e406                	sd	ra,8(sp)
    panic("Not Implemented!");
ffffffffc0200282:	1cc000ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200286 <mon_help>:
    }
}

/* mon_help - print the information about mon_* functions */
int mon_help(int argc, char **argv, struct trapframe *tf)
{
ffffffffc0200286:	1141                	addi	sp,sp,-16
    int i;
    for (i = 0; i < NCOMMANDS; i++)
    {
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc0200288:	00005617          	auipc	a2,0x5
ffffffffc020028c:	5f060613          	addi	a2,a2,1520 # ffffffffc0205878 <etext+0x134>
ffffffffc0200290:	00005597          	auipc	a1,0x5
ffffffffc0200294:	60858593          	addi	a1,a1,1544 # ffffffffc0205898 <etext+0x154>
ffffffffc0200298:	00005517          	auipc	a0,0x5
ffffffffc020029c:	60850513          	addi	a0,a0,1544 # ffffffffc02058a0 <etext+0x15c>
{
ffffffffc02002a0:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc02002a2:	ef3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002a6:	00005617          	auipc	a2,0x5
ffffffffc02002aa:	60a60613          	addi	a2,a2,1546 # ffffffffc02058b0 <etext+0x16c>
ffffffffc02002ae:	00005597          	auipc	a1,0x5
ffffffffc02002b2:	62a58593          	addi	a1,a1,1578 # ffffffffc02058d8 <etext+0x194>
ffffffffc02002b6:	00005517          	auipc	a0,0x5
ffffffffc02002ba:	5ea50513          	addi	a0,a0,1514 # ffffffffc02058a0 <etext+0x15c>
ffffffffc02002be:	ed7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002c2:	00005617          	auipc	a2,0x5
ffffffffc02002c6:	62660613          	addi	a2,a2,1574 # ffffffffc02058e8 <etext+0x1a4>
ffffffffc02002ca:	00005597          	auipc	a1,0x5
ffffffffc02002ce:	63e58593          	addi	a1,a1,1598 # ffffffffc0205908 <etext+0x1c4>
ffffffffc02002d2:	00005517          	auipc	a0,0x5
ffffffffc02002d6:	5ce50513          	addi	a0,a0,1486 # ffffffffc02058a0 <etext+0x15c>
ffffffffc02002da:	ebbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    return 0;
}
ffffffffc02002de:	60a2                	ld	ra,8(sp)
ffffffffc02002e0:	4501                	li	a0,0
ffffffffc02002e2:	0141                	addi	sp,sp,16
ffffffffc02002e4:	8082                	ret

ffffffffc02002e6 <mon_kerninfo>:
/* *
 * mon_kerninfo - call print_kerninfo in kern/debug/kdebug.c to
 * print the memory occupancy in kernel.
 * */
int mon_kerninfo(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002e6:	1141                	addi	sp,sp,-16
ffffffffc02002e8:	e406                	sd	ra,8(sp)
    print_kerninfo();
ffffffffc02002ea:	ef3ff0ef          	jal	ra,ffffffffc02001dc <print_kerninfo>
    return 0;
}
ffffffffc02002ee:	60a2                	ld	ra,8(sp)
ffffffffc02002f0:	4501                	li	a0,0
ffffffffc02002f2:	0141                	addi	sp,sp,16
ffffffffc02002f4:	8082                	ret

ffffffffc02002f6 <mon_backtrace>:
/* *
 * mon_backtrace - call print_stackframe in kern/debug/kdebug.c to
 * print a backtrace of the stack.
 * */
int mon_backtrace(int argc, char **argv, struct trapframe *tf)
{
ffffffffc02002f6:	1141                	addi	sp,sp,-16
ffffffffc02002f8:	e406                	sd	ra,8(sp)
    print_stackframe();
ffffffffc02002fa:	f71ff0ef          	jal	ra,ffffffffc020026a <print_stackframe>
    return 0;
}
ffffffffc02002fe:	60a2                	ld	ra,8(sp)
ffffffffc0200300:	4501                	li	a0,0
ffffffffc0200302:	0141                	addi	sp,sp,16
ffffffffc0200304:	8082                	ret

ffffffffc0200306 <kmonitor>:
{
ffffffffc0200306:	7115                	addi	sp,sp,-224
ffffffffc0200308:	ed5e                	sd	s7,152(sp)
ffffffffc020030a:	8baa                	mv	s7,a0
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020030c:	00005517          	auipc	a0,0x5
ffffffffc0200310:	60c50513          	addi	a0,a0,1548 # ffffffffc0205918 <etext+0x1d4>
{
ffffffffc0200314:	ed86                	sd	ra,216(sp)
ffffffffc0200316:	e9a2                	sd	s0,208(sp)
ffffffffc0200318:	e5a6                	sd	s1,200(sp)
ffffffffc020031a:	e1ca                	sd	s2,192(sp)
ffffffffc020031c:	fd4e                	sd	s3,184(sp)
ffffffffc020031e:	f952                	sd	s4,176(sp)
ffffffffc0200320:	f556                	sd	s5,168(sp)
ffffffffc0200322:	f15a                	sd	s6,160(sp)
ffffffffc0200324:	e962                	sd	s8,144(sp)
ffffffffc0200326:	e566                	sd	s9,136(sp)
ffffffffc0200328:	e16a                	sd	s10,128(sp)
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc020032a:	e6bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Type 'help' for a list of commands.\n");
ffffffffc020032e:	00005517          	auipc	a0,0x5
ffffffffc0200332:	61250513          	addi	a0,a0,1554 # ffffffffc0205940 <etext+0x1fc>
ffffffffc0200336:	e5fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (tf != NULL)
ffffffffc020033a:	000b8563          	beqz	s7,ffffffffc0200344 <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc020033e:	855e                	mv	a0,s7
ffffffffc0200340:	025000ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
ffffffffc0200344:	00005c17          	auipc	s8,0x5
ffffffffc0200348:	66cc0c13          	addi	s8,s8,1644 # ffffffffc02059b0 <commands>
        if ((buf = readline("K> ")) != NULL)
ffffffffc020034c:	00005917          	auipc	s2,0x5
ffffffffc0200350:	61c90913          	addi	s2,s2,1564 # ffffffffc0205968 <etext+0x224>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200354:	00005497          	auipc	s1,0x5
ffffffffc0200358:	61c48493          	addi	s1,s1,1564 # ffffffffc0205970 <etext+0x22c>
        if (argc == MAXARGS - 1)
ffffffffc020035c:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc020035e:	00005b17          	auipc	s6,0x5
ffffffffc0200362:	61ab0b13          	addi	s6,s6,1562 # ffffffffc0205978 <etext+0x234>
        argv[argc++] = buf;
ffffffffc0200366:	00005a17          	auipc	s4,0x5
ffffffffc020036a:	532a0a13          	addi	s4,s4,1330 # ffffffffc0205898 <etext+0x154>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc020036e:	4a8d                	li	s5,3
        if ((buf = readline("K> ")) != NULL)
ffffffffc0200370:	854a                	mv	a0,s2
ffffffffc0200372:	d35ff0ef          	jal	ra,ffffffffc02000a6 <readline>
ffffffffc0200376:	842a                	mv	s0,a0
ffffffffc0200378:	dd65                	beqz	a0,ffffffffc0200370 <kmonitor+0x6a>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc020037a:	00054583          	lbu	a1,0(a0)
    int argc = 0;
ffffffffc020037e:	4c81                	li	s9,0
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200380:	e1bd                	bnez	a1,ffffffffc02003e6 <kmonitor+0xe0>
    if (argc == 0)
ffffffffc0200382:	fe0c87e3          	beqz	s9,ffffffffc0200370 <kmonitor+0x6a>
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200386:	6582                	ld	a1,0(sp)
ffffffffc0200388:	00005d17          	auipc	s10,0x5
ffffffffc020038c:	628d0d13          	addi	s10,s10,1576 # ffffffffc02059b0 <commands>
        argv[argc++] = buf;
ffffffffc0200390:	8552                	mv	a0,s4
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc0200392:	4401                	li	s0,0
ffffffffc0200394:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200396:	32a050ef          	jal	ra,ffffffffc02056c0 <strcmp>
ffffffffc020039a:	c919                	beqz	a0,ffffffffc02003b0 <kmonitor+0xaa>
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc020039c:	2405                	addiw	s0,s0,1
ffffffffc020039e:	0b540063          	beq	s0,s5,ffffffffc020043e <kmonitor+0x138>
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc02003a2:	000d3503          	ld	a0,0(s10)
ffffffffc02003a6:	6582                	ld	a1,0(sp)
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc02003a8:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc02003aa:	316050ef          	jal	ra,ffffffffc02056c0 <strcmp>
ffffffffc02003ae:	f57d                	bnez	a0,ffffffffc020039c <kmonitor+0x96>
            return commands[i].func(argc - 1, argv + 1, tf);
ffffffffc02003b0:	00141793          	slli	a5,s0,0x1
ffffffffc02003b4:	97a2                	add	a5,a5,s0
ffffffffc02003b6:	078e                	slli	a5,a5,0x3
ffffffffc02003b8:	97e2                	add	a5,a5,s8
ffffffffc02003ba:	6b9c                	ld	a5,16(a5)
ffffffffc02003bc:	865e                	mv	a2,s7
ffffffffc02003be:	002c                	addi	a1,sp,8
ffffffffc02003c0:	fffc851b          	addiw	a0,s9,-1
ffffffffc02003c4:	9782                	jalr	a5
            if (runcmd(buf, tf) < 0)
ffffffffc02003c6:	fa0555e3          	bgez	a0,ffffffffc0200370 <kmonitor+0x6a>
}
ffffffffc02003ca:	60ee                	ld	ra,216(sp)
ffffffffc02003cc:	644e                	ld	s0,208(sp)
ffffffffc02003ce:	64ae                	ld	s1,200(sp)
ffffffffc02003d0:	690e                	ld	s2,192(sp)
ffffffffc02003d2:	79ea                	ld	s3,184(sp)
ffffffffc02003d4:	7a4a                	ld	s4,176(sp)
ffffffffc02003d6:	7aaa                	ld	s5,168(sp)
ffffffffc02003d8:	7b0a                	ld	s6,160(sp)
ffffffffc02003da:	6bea                	ld	s7,152(sp)
ffffffffc02003dc:	6c4a                	ld	s8,144(sp)
ffffffffc02003de:	6caa                	ld	s9,136(sp)
ffffffffc02003e0:	6d0a                	ld	s10,128(sp)
ffffffffc02003e2:	612d                	addi	sp,sp,224
ffffffffc02003e4:	8082                	ret
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003e6:	8526                	mv	a0,s1
ffffffffc02003e8:	31c050ef          	jal	ra,ffffffffc0205704 <strchr>
ffffffffc02003ec:	c901                	beqz	a0,ffffffffc02003fc <kmonitor+0xf6>
ffffffffc02003ee:	00144583          	lbu	a1,1(s0)
            *buf++ = '\0';
ffffffffc02003f2:	00040023          	sb	zero,0(s0)
ffffffffc02003f6:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc02003f8:	d5c9                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc02003fa:	b7f5                	j	ffffffffc02003e6 <kmonitor+0xe0>
        if (*buf == '\0')
ffffffffc02003fc:	00044783          	lbu	a5,0(s0)
ffffffffc0200400:	d3c9                	beqz	a5,ffffffffc0200382 <kmonitor+0x7c>
        if (argc == MAXARGS - 1)
ffffffffc0200402:	033c8963          	beq	s9,s3,ffffffffc0200434 <kmonitor+0x12e>
        argv[argc++] = buf;
ffffffffc0200406:	003c9793          	slli	a5,s9,0x3
ffffffffc020040a:	0118                	addi	a4,sp,128
ffffffffc020040c:	97ba                	add	a5,a5,a4
ffffffffc020040e:	f887b023          	sd	s0,-128(a5)
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200412:	00044583          	lbu	a1,0(s0)
        argv[argc++] = buf;
ffffffffc0200416:	2c85                	addiw	s9,s9,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200418:	e591                	bnez	a1,ffffffffc0200424 <kmonitor+0x11e>
ffffffffc020041a:	b7b5                	j	ffffffffc0200386 <kmonitor+0x80>
ffffffffc020041c:	00144583          	lbu	a1,1(s0)
            buf++;
ffffffffc0200420:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL)
ffffffffc0200422:	d1a5                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc0200424:	8526                	mv	a0,s1
ffffffffc0200426:	2de050ef          	jal	ra,ffffffffc0205704 <strchr>
ffffffffc020042a:	d96d                	beqz	a0,ffffffffc020041c <kmonitor+0x116>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc020042c:	00044583          	lbu	a1,0(s0)
ffffffffc0200430:	d9a9                	beqz	a1,ffffffffc0200382 <kmonitor+0x7c>
ffffffffc0200432:	bf55                	j	ffffffffc02003e6 <kmonitor+0xe0>
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc0200434:	45c1                	li	a1,16
ffffffffc0200436:	855a                	mv	a0,s6
ffffffffc0200438:	d5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc020043c:	b7e9                	j	ffffffffc0200406 <kmonitor+0x100>
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc020043e:	6582                	ld	a1,0(sp)
ffffffffc0200440:	00005517          	auipc	a0,0x5
ffffffffc0200444:	55850513          	addi	a0,a0,1368 # ffffffffc0205998 <etext+0x254>
ffffffffc0200448:	d4dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    return 0;
ffffffffc020044c:	b715                	j	ffffffffc0200370 <kmonitor+0x6a>

ffffffffc020044e <__panic>:
 * __panic - __panic is called on unresolvable fatal errors. it prints
 * "panic: 'message'", and then enters the kernel monitor.
 * */
void __panic(const char *file, int line, const char *fmt, ...)
{
    if (is_panic)
ffffffffc020044e:	000aa317          	auipc	t1,0xaa
ffffffffc0200452:	32a30313          	addi	t1,t1,810 # ffffffffc02aa778 <is_panic>
ffffffffc0200456:	00033e03          	ld	t3,0(t1)
{
ffffffffc020045a:	715d                	addi	sp,sp,-80
ffffffffc020045c:	ec06                	sd	ra,24(sp)
ffffffffc020045e:	e822                	sd	s0,16(sp)
ffffffffc0200460:	f436                	sd	a3,40(sp)
ffffffffc0200462:	f83a                	sd	a4,48(sp)
ffffffffc0200464:	fc3e                	sd	a5,56(sp)
ffffffffc0200466:	e0c2                	sd	a6,64(sp)
ffffffffc0200468:	e4c6                	sd	a7,72(sp)
    if (is_panic)
ffffffffc020046a:	020e1a63          	bnez	t3,ffffffffc020049e <__panic+0x50>
    {
        goto panic_dead;
    }
    is_panic = 1;
ffffffffc020046e:	4785                	li	a5,1
ffffffffc0200470:	00f33023          	sd	a5,0(t1)

    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
ffffffffc0200474:	8432                	mv	s0,a2
ffffffffc0200476:	103c                	addi	a5,sp,40
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200478:	862e                	mv	a2,a1
ffffffffc020047a:	85aa                	mv	a1,a0
ffffffffc020047c:	00005517          	auipc	a0,0x5
ffffffffc0200480:	57c50513          	addi	a0,a0,1404 # ffffffffc02059f8 <commands+0x48>
    va_start(ap, fmt);
ffffffffc0200484:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200486:	d0fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc020048a:	65a2                	ld	a1,8(sp)
ffffffffc020048c:	8522                	mv	a0,s0
ffffffffc020048e:	ce7ff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc0200492:	00006517          	auipc	a0,0x6
ffffffffc0200496:	5c650513          	addi	a0,a0,1478 # ffffffffc0206a58 <default_pmm_manager+0x5b0>
ffffffffc020049a:	cfbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
#endif
}

static inline void sbi_shutdown(void)
{
	SBI_CALL_0(SBI_SHUTDOWN);
ffffffffc020049e:	4501                	li	a0,0
ffffffffc02004a0:	4581                	li	a1,0
ffffffffc02004a2:	4601                	li	a2,0
ffffffffc02004a4:	48a1                	li	a7,8
ffffffffc02004a6:	00000073          	ecall
    va_end(ap);

panic_dead:
    // No debug monitor here
    sbi_shutdown();
    intr_disable();
ffffffffc02004aa:	4ca000ef          	jal	ra,ffffffffc0200974 <intr_disable>
    while (1)
    {
        kmonitor(NULL);
ffffffffc02004ae:	4501                	li	a0,0
ffffffffc02004b0:	e57ff0ef          	jal	ra,ffffffffc0200306 <kmonitor>
    while (1)
ffffffffc02004b4:	bfed                	j	ffffffffc02004ae <__panic+0x60>

ffffffffc02004b6 <__warn>:
    }
}

/* __warn - like panic, but don't */
void __warn(const char *file, int line, const char *fmt, ...)
{
ffffffffc02004b6:	715d                	addi	sp,sp,-80
ffffffffc02004b8:	832e                	mv	t1,a1
ffffffffc02004ba:	e822                	sd	s0,16(sp)
    va_list ap;
    va_start(ap, fmt);
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004bc:	85aa                	mv	a1,a0
{
ffffffffc02004be:	8432                	mv	s0,a2
ffffffffc02004c0:	fc3e                	sd	a5,56(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c2:	861a                	mv	a2,t1
    va_start(ap, fmt);
ffffffffc02004c4:	103c                	addi	a5,sp,40
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004c6:	00005517          	auipc	a0,0x5
ffffffffc02004ca:	55250513          	addi	a0,a0,1362 # ffffffffc0205a18 <commands+0x68>
{
ffffffffc02004ce:	ec06                	sd	ra,24(sp)
ffffffffc02004d0:	f436                	sd	a3,40(sp)
ffffffffc02004d2:	f83a                	sd	a4,48(sp)
ffffffffc02004d4:	e0c2                	sd	a6,64(sp)
ffffffffc02004d6:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc02004d8:	e43e                	sd	a5,8(sp)
    cprintf("kernel warning at %s:%d:\n    ", file, line);
ffffffffc02004da:	cbbff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc02004de:	65a2                	ld	a1,8(sp)
ffffffffc02004e0:	8522                	mv	a0,s0
ffffffffc02004e2:	c93ff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc02004e6:	00006517          	auipc	a0,0x6
ffffffffc02004ea:	57250513          	addi	a0,a0,1394 # ffffffffc0206a58 <default_pmm_manager+0x5b0>
ffffffffc02004ee:	ca7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    va_end(ap);
}
ffffffffc02004f2:	60e2                	ld	ra,24(sp)
ffffffffc02004f4:	6442                	ld	s0,16(sp)
ffffffffc02004f6:	6161                	addi	sp,sp,80
ffffffffc02004f8:	8082                	ret

ffffffffc02004fa <clock_init>:
 * and then enable IRQ_TIMER.
 * */
void clock_init(void) {
    // divided by 500 when using Spike(2MHz)
    // divided by 100 when using QEMU(10MHz)
    timebase = 1e7 / 100;
ffffffffc02004fa:	67e1                	lui	a5,0x18
ffffffffc02004fc:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_exit_out_size+0xd570>
ffffffffc0200500:	000aa717          	auipc	a4,0xaa
ffffffffc0200504:	28f73423          	sd	a5,648(a4) # ffffffffc02aa788 <timebase>
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200508:	c0102573          	rdtime	a0
	SBI_CALL_1(SBI_SET_TIMER, stime_value);
ffffffffc020050c:	4581                	li	a1,0
    ticks = 0;

    cprintf("++ setup timer interrupts\n");
}

void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc020050e:	953e                	add	a0,a0,a5
ffffffffc0200510:	4601                	li	a2,0
ffffffffc0200512:	4881                	li	a7,0
ffffffffc0200514:	00000073          	ecall
    set_csr(sie, MIP_STIP);
ffffffffc0200518:	02000793          	li	a5,32
ffffffffc020051c:	1047a7f3          	csrrs	a5,sie,a5
    cprintf("++ setup timer interrupts\n");
ffffffffc0200520:	00005517          	auipc	a0,0x5
ffffffffc0200524:	51850513          	addi	a0,a0,1304 # ffffffffc0205a38 <commands+0x88>
    ticks = 0;
ffffffffc0200528:	000aa797          	auipc	a5,0xaa
ffffffffc020052c:	2407bc23          	sd	zero,600(a5) # ffffffffc02aa780 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc0200530:	b195                	j	ffffffffc0200194 <cprintf>

ffffffffc0200532 <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200532:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200536:	000aa797          	auipc	a5,0xaa
ffffffffc020053a:	2527b783          	ld	a5,594(a5) # ffffffffc02aa788 <timebase>
ffffffffc020053e:	953e                	add	a0,a0,a5
ffffffffc0200540:	4581                	li	a1,0
ffffffffc0200542:	4601                	li	a2,0
ffffffffc0200544:	4881                	li	a7,0
ffffffffc0200546:	00000073          	ecall
ffffffffc020054a:	8082                	ret

ffffffffc020054c <cons_init>:

/* serial_intr - try to feed input characters from serial port */
void serial_intr(void) {}

/* cons_init - initializes the console devices */
void cons_init(void) {}
ffffffffc020054c:	8082                	ret

ffffffffc020054e <cons_putc>:
#include <riscv.h>
#include <assert.h>

static inline bool __intr_save(void)
{
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020054e:	100027f3          	csrr	a5,sstatus
ffffffffc0200552:	8b89                	andi	a5,a5,2
	SBI_CALL_1(SBI_CONSOLE_PUTCHAR, ch);
ffffffffc0200554:	0ff57513          	zext.b	a0,a0
ffffffffc0200558:	e799                	bnez	a5,ffffffffc0200566 <cons_putc+0x18>
ffffffffc020055a:	4581                	li	a1,0
ffffffffc020055c:	4601                	li	a2,0
ffffffffc020055e:	4885                	li	a7,1
ffffffffc0200560:	00000073          	ecall
    return 0;
}

static inline void __intr_restore(bool flag)
{
    if (flag)
ffffffffc0200564:	8082                	ret

/* cons_putc - print a single character @c to console devices */
void cons_putc(int c) {
ffffffffc0200566:	1101                	addi	sp,sp,-32
ffffffffc0200568:	ec06                	sd	ra,24(sp)
ffffffffc020056a:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020056c:	408000ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0200570:	6522                	ld	a0,8(sp)
ffffffffc0200572:	4581                	li	a1,0
ffffffffc0200574:	4601                	li	a2,0
ffffffffc0200576:	4885                	li	a7,1
ffffffffc0200578:	00000073          	ecall
    local_intr_save(intr_flag);
    {
        sbi_console_putchar((unsigned char)c);
    }
    local_intr_restore(intr_flag);
}
ffffffffc020057c:	60e2                	ld	ra,24(sp)
ffffffffc020057e:	6105                	addi	sp,sp,32
    {
        intr_enable();
ffffffffc0200580:	a6fd                	j	ffffffffc020096e <intr_enable>

ffffffffc0200582 <cons_getc>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0200582:	100027f3          	csrr	a5,sstatus
ffffffffc0200586:	8b89                	andi	a5,a5,2
ffffffffc0200588:	eb89                	bnez	a5,ffffffffc020059a <cons_getc+0x18>
	return SBI_CALL_0(SBI_CONSOLE_GETCHAR);
ffffffffc020058a:	4501                	li	a0,0
ffffffffc020058c:	4581                	li	a1,0
ffffffffc020058e:	4601                	li	a2,0
ffffffffc0200590:	4889                	li	a7,2
ffffffffc0200592:	00000073          	ecall
ffffffffc0200596:	2501                	sext.w	a0,a0
    {
        c = sbi_console_getchar();
    }
    local_intr_restore(intr_flag);
    return c;
}
ffffffffc0200598:	8082                	ret
int cons_getc(void) {
ffffffffc020059a:	1101                	addi	sp,sp,-32
ffffffffc020059c:	ec06                	sd	ra,24(sp)
        intr_disable();
ffffffffc020059e:	3d6000ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02005a2:	4501                	li	a0,0
ffffffffc02005a4:	4581                	li	a1,0
ffffffffc02005a6:	4601                	li	a2,0
ffffffffc02005a8:	4889                	li	a7,2
ffffffffc02005aa:	00000073          	ecall
ffffffffc02005ae:	2501                	sext.w	a0,a0
ffffffffc02005b0:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc02005b2:	3bc000ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc02005b6:	60e2                	ld	ra,24(sp)
ffffffffc02005b8:	6522                	ld	a0,8(sp)
ffffffffc02005ba:	6105                	addi	sp,sp,32
ffffffffc02005bc:	8082                	ret

ffffffffc02005be <dtb_init>:

// 保存解析出的系统物理内存信息
static uint64_t memory_base = 0;
static uint64_t memory_size = 0;

void dtb_init(void) {
ffffffffc02005be:	7119                	addi	sp,sp,-128
    cprintf("DTB Init\n");
ffffffffc02005c0:	00005517          	auipc	a0,0x5
ffffffffc02005c4:	49850513          	addi	a0,a0,1176 # ffffffffc0205a58 <commands+0xa8>
void dtb_init(void) {
ffffffffc02005c8:	fc86                	sd	ra,120(sp)
ffffffffc02005ca:	f8a2                	sd	s0,112(sp)
ffffffffc02005cc:	e8d2                	sd	s4,80(sp)
ffffffffc02005ce:	f4a6                	sd	s1,104(sp)
ffffffffc02005d0:	f0ca                	sd	s2,96(sp)
ffffffffc02005d2:	ecce                	sd	s3,88(sp)
ffffffffc02005d4:	e4d6                	sd	s5,72(sp)
ffffffffc02005d6:	e0da                	sd	s6,64(sp)
ffffffffc02005d8:	fc5e                	sd	s7,56(sp)
ffffffffc02005da:	f862                	sd	s8,48(sp)
ffffffffc02005dc:	f466                	sd	s9,40(sp)
ffffffffc02005de:	f06a                	sd	s10,32(sp)
ffffffffc02005e0:	ec6e                	sd	s11,24(sp)
    cprintf("DTB Init\n");
ffffffffc02005e2:	bb3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc02005e6:	0000b597          	auipc	a1,0xb
ffffffffc02005ea:	a1a5b583          	ld	a1,-1510(a1) # ffffffffc020b000 <boot_hartid>
ffffffffc02005ee:	00005517          	auipc	a0,0x5
ffffffffc02005f2:	47a50513          	addi	a0,a0,1146 # ffffffffc0205a68 <commands+0xb8>
ffffffffc02005f6:	b9fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005fa:	0000b417          	auipc	s0,0xb
ffffffffc02005fe:	a0e40413          	addi	s0,s0,-1522 # ffffffffc020b008 <boot_dtb>
ffffffffc0200602:	600c                	ld	a1,0(s0)
ffffffffc0200604:	00005517          	auipc	a0,0x5
ffffffffc0200608:	47450513          	addi	a0,a0,1140 # ffffffffc0205a78 <commands+0xc8>
ffffffffc020060c:	b89ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc0200610:	00043a03          	ld	s4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc0200614:	00005517          	auipc	a0,0x5
ffffffffc0200618:	47c50513          	addi	a0,a0,1148 # ffffffffc0205a90 <commands+0xe0>
    if (boot_dtb == 0) {
ffffffffc020061c:	120a0463          	beqz	s4,ffffffffc0200744 <dtb_init+0x186>
        return;
    }
    
    // 转换为虚拟地址
    uintptr_t dtb_vaddr = boot_dtb + PHYSICAL_MEMORY_OFFSET;
ffffffffc0200620:	57f5                	li	a5,-3
ffffffffc0200622:	07fa                	slli	a5,a5,0x1e
ffffffffc0200624:	00fa0733          	add	a4,s4,a5
    const struct fdt_header *header = (const struct fdt_header *)dtb_vaddr;
    
    // 验证DTB
    uint32_t magic = fdt32_to_cpu(header->magic);
ffffffffc0200628:	431c                	lw	a5,0(a4)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020062a:	00ff0637          	lui	a2,0xff0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020062e:	6b41                	lui	s6,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200630:	0087d59b          	srliw	a1,a5,0x8
ffffffffc0200634:	0187969b          	slliw	a3,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200638:	0187d51b          	srliw	a0,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020063c:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200640:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200644:	8df1                	and	a1,a1,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200646:	8ec9                	or	a3,a3,a0
ffffffffc0200648:	0087979b          	slliw	a5,a5,0x8
ffffffffc020064c:	1b7d                	addi	s6,s6,-1
ffffffffc020064e:	0167f7b3          	and	a5,a5,s6
ffffffffc0200652:	8dd5                	or	a1,a1,a3
ffffffffc0200654:	8ddd                	or	a1,a1,a5
    if (magic != 0xd00dfeed) {
ffffffffc0200656:	d00e07b7          	lui	a5,0xd00e0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020065a:	2581                	sext.w	a1,a1
    if (magic != 0xd00dfeed) {
ffffffffc020065c:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfe356f1>
ffffffffc0200660:	10f59163          	bne	a1,a5,ffffffffc0200762 <dtb_init+0x1a4>
        return;
    }
    
    // 提取内存信息
    uint64_t mem_base, mem_size;
    if (extract_memory_info(dtb_vaddr, header, &mem_base, &mem_size) == 0) {
ffffffffc0200664:	471c                	lw	a5,8(a4)
ffffffffc0200666:	4754                	lw	a3,12(a4)
    int in_memory_node = 0;
ffffffffc0200668:	4c81                	li	s9,0
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020066a:	0087d59b          	srliw	a1,a5,0x8
ffffffffc020066e:	0086d51b          	srliw	a0,a3,0x8
ffffffffc0200672:	0186941b          	slliw	s0,a3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200676:	0186d89b          	srliw	a7,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020067a:	01879a1b          	slliw	s4,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020067e:	0187d81b          	srliw	a6,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200682:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200686:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020068a:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020068e:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200692:	8d71                	and	a0,a0,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200694:	01146433          	or	s0,s0,a7
ffffffffc0200698:	0086969b          	slliw	a3,a3,0x8
ffffffffc020069c:	010a6a33          	or	s4,s4,a6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006a0:	8e6d                	and	a2,a2,a1
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006a2:	0087979b          	slliw	a5,a5,0x8
ffffffffc02006a6:	8c49                	or	s0,s0,a0
ffffffffc02006a8:	0166f6b3          	and	a3,a3,s6
ffffffffc02006ac:	00ca6a33          	or	s4,s4,a2
ffffffffc02006b0:	0167f7b3          	and	a5,a5,s6
ffffffffc02006b4:	8c55                	or	s0,s0,a3
ffffffffc02006b6:	00fa6a33          	or	s4,s4,a5
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006ba:	1402                	slli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006bc:	1a02                	slli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006be:	9001                	srli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006c0:	020a5a13          	srli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc02006c4:	943a                	add	s0,s0,a4
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc02006c6:	9a3a                	add	s4,s4,a4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006c8:	00ff0c37          	lui	s8,0xff0
        switch (token) {
ffffffffc02006cc:	4b8d                	li	s7,3
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02006ce:	00005917          	auipc	s2,0x5
ffffffffc02006d2:	41290913          	addi	s2,s2,1042 # ffffffffc0205ae0 <commands+0x130>
ffffffffc02006d6:	49bd                	li	s3,15
        switch (token) {
ffffffffc02006d8:	4d91                	li	s11,4
ffffffffc02006da:	4d05                	li	s10,1
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02006dc:	00005497          	auipc	s1,0x5
ffffffffc02006e0:	3fc48493          	addi	s1,s1,1020 # ffffffffc0205ad8 <commands+0x128>
        uint32_t token = fdt32_to_cpu(*struct_ptr++);
ffffffffc02006e4:	000a2703          	lw	a4,0(s4)
ffffffffc02006e8:	004a0a93          	addi	s5,s4,4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006ec:	0087569b          	srliw	a3,a4,0x8
ffffffffc02006f0:	0187179b          	slliw	a5,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006f4:	0187561b          	srliw	a2,a4,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006f8:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006fc:	0107571b          	srliw	a4,a4,0x10
ffffffffc0200700:	8fd1                	or	a5,a5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200702:	0186f6b3          	and	a3,a3,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200706:	0087171b          	slliw	a4,a4,0x8
ffffffffc020070a:	8fd5                	or	a5,a5,a3
ffffffffc020070c:	00eb7733          	and	a4,s6,a4
ffffffffc0200710:	8fd9                	or	a5,a5,a4
ffffffffc0200712:	2781                	sext.w	a5,a5
        switch (token) {
ffffffffc0200714:	09778c63          	beq	a5,s7,ffffffffc02007ac <dtb_init+0x1ee>
ffffffffc0200718:	00fbea63          	bltu	s7,a5,ffffffffc020072c <dtb_init+0x16e>
ffffffffc020071c:	07a78663          	beq	a5,s10,ffffffffc0200788 <dtb_init+0x1ca>
ffffffffc0200720:	4709                	li	a4,2
ffffffffc0200722:	00e79763          	bne	a5,a4,ffffffffc0200730 <dtb_init+0x172>
ffffffffc0200726:	4c81                	li	s9,0
ffffffffc0200728:	8a56                	mv	s4,s5
ffffffffc020072a:	bf6d                	j	ffffffffc02006e4 <dtb_init+0x126>
ffffffffc020072c:	ffb78ee3          	beq	a5,s11,ffffffffc0200728 <dtb_init+0x16a>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
        // 保存到全局变量，供 PMM 查询
        memory_base = mem_base;
        memory_size = mem_size;
    } else {
        cprintf("Warning: Could not extract memory info from DTB\n");
ffffffffc0200730:	00005517          	auipc	a0,0x5
ffffffffc0200734:	42850513          	addi	a0,a0,1064 # ffffffffc0205b58 <commands+0x1a8>
ffffffffc0200738:	a5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc020073c:	00005517          	auipc	a0,0x5
ffffffffc0200740:	45450513          	addi	a0,a0,1108 # ffffffffc0205b90 <commands+0x1e0>
}
ffffffffc0200744:	7446                	ld	s0,112(sp)
ffffffffc0200746:	70e6                	ld	ra,120(sp)
ffffffffc0200748:	74a6                	ld	s1,104(sp)
ffffffffc020074a:	7906                	ld	s2,96(sp)
ffffffffc020074c:	69e6                	ld	s3,88(sp)
ffffffffc020074e:	6a46                	ld	s4,80(sp)
ffffffffc0200750:	6aa6                	ld	s5,72(sp)
ffffffffc0200752:	6b06                	ld	s6,64(sp)
ffffffffc0200754:	7be2                	ld	s7,56(sp)
ffffffffc0200756:	7c42                	ld	s8,48(sp)
ffffffffc0200758:	7ca2                	ld	s9,40(sp)
ffffffffc020075a:	7d02                	ld	s10,32(sp)
ffffffffc020075c:	6de2                	ld	s11,24(sp)
ffffffffc020075e:	6109                	addi	sp,sp,128
    cprintf("DTB init completed\n");
ffffffffc0200760:	bc15                	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200762:	7446                	ld	s0,112(sp)
ffffffffc0200764:	70e6                	ld	ra,120(sp)
ffffffffc0200766:	74a6                	ld	s1,104(sp)
ffffffffc0200768:	7906                	ld	s2,96(sp)
ffffffffc020076a:	69e6                	ld	s3,88(sp)
ffffffffc020076c:	6a46                	ld	s4,80(sp)
ffffffffc020076e:	6aa6                	ld	s5,72(sp)
ffffffffc0200770:	6b06                	ld	s6,64(sp)
ffffffffc0200772:	7be2                	ld	s7,56(sp)
ffffffffc0200774:	7c42                	ld	s8,48(sp)
ffffffffc0200776:	7ca2                	ld	s9,40(sp)
ffffffffc0200778:	7d02                	ld	s10,32(sp)
ffffffffc020077a:	6de2                	ld	s11,24(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc020077c:	00005517          	auipc	a0,0x5
ffffffffc0200780:	33450513          	addi	a0,a0,820 # ffffffffc0205ab0 <commands+0x100>
}
ffffffffc0200784:	6109                	addi	sp,sp,128
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200786:	b439                	j	ffffffffc0200194 <cprintf>
                int name_len = strlen(name);
ffffffffc0200788:	8556                	mv	a0,s5
ffffffffc020078a:	6ef040ef          	jal	ra,ffffffffc0205678 <strlen>
ffffffffc020078e:	8a2a                	mv	s4,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200790:	4619                	li	a2,6
ffffffffc0200792:	85a6                	mv	a1,s1
ffffffffc0200794:	8556                	mv	a0,s5
                int name_len = strlen(name);
ffffffffc0200796:	2a01                	sext.w	s4,s4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200798:	747040ef          	jal	ra,ffffffffc02056de <strncmp>
ffffffffc020079c:	e111                	bnez	a0,ffffffffc02007a0 <dtb_init+0x1e2>
                    in_memory_node = 1;
ffffffffc020079e:	4c85                	li	s9,1
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc02007a0:	0a91                	addi	s5,s5,4
ffffffffc02007a2:	9ad2                	add	s5,s5,s4
ffffffffc02007a4:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007a8:	8a56                	mv	s4,s5
ffffffffc02007aa:	bf2d                	j	ffffffffc02006e4 <dtb_init+0x126>
                uint32_t prop_len = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007ac:	004a2783          	lw	a5,4(s4)
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007b0:	00ca0693          	addi	a3,s4,12
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007b4:	0087d71b          	srliw	a4,a5,0x8
ffffffffc02007b8:	01879a9b          	slliw	s5,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007bc:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007c0:	0107171b          	slliw	a4,a4,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007c4:	0107d79b          	srliw	a5,a5,0x10
ffffffffc02007c8:	00caeab3          	or	s5,s5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02007cc:	01877733          	and	a4,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02007d0:	0087979b          	slliw	a5,a5,0x8
ffffffffc02007d4:	00eaeab3          	or	s5,s5,a4
ffffffffc02007d8:	00fb77b3          	and	a5,s6,a5
ffffffffc02007dc:	00faeab3          	or	s5,s5,a5
ffffffffc02007e0:	2a81                	sext.w	s5,s5
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007e2:	000c9c63          	bnez	s9,ffffffffc02007fa <dtb_init+0x23c>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + prop_len + 3) & ~3);
ffffffffc02007e6:	1a82                	slli	s5,s5,0x20
ffffffffc02007e8:	00368793          	addi	a5,a3,3
ffffffffc02007ec:	020ada93          	srli	s5,s5,0x20
ffffffffc02007f0:	9abe                	add	s5,s5,a5
ffffffffc02007f2:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02007f6:	8a56                	mv	s4,s5
ffffffffc02007f8:	b5f5                	j	ffffffffc02006e4 <dtb_init+0x126>
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02007fa:	008a2783          	lw	a5,8(s4)
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02007fe:	85ca                	mv	a1,s2
ffffffffc0200800:	e436                	sd	a3,8(sp)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200802:	0087d51b          	srliw	a0,a5,0x8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200806:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020080a:	0187971b          	slliw	a4,a5,0x18
ffffffffc020080e:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200812:	0107d79b          	srliw	a5,a5,0x10
ffffffffc0200816:	8f51                	or	a4,a4,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200818:	01857533          	and	a0,a0,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020081c:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200820:	8d59                	or	a0,a0,a4
ffffffffc0200822:	00fb77b3          	and	a5,s6,a5
ffffffffc0200826:	8d5d                	or	a0,a0,a5
                const char *prop_name = strings_base + prop_nameoff;
ffffffffc0200828:	1502                	slli	a0,a0,0x20
ffffffffc020082a:	9101                	srli	a0,a0,0x20
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc020082c:	9522                	add	a0,a0,s0
ffffffffc020082e:	693040ef          	jal	ra,ffffffffc02056c0 <strcmp>
ffffffffc0200832:	66a2                	ld	a3,8(sp)
ffffffffc0200834:	f94d                	bnez	a0,ffffffffc02007e6 <dtb_init+0x228>
ffffffffc0200836:	fb59f8e3          	bgeu	s3,s5,ffffffffc02007e6 <dtb_init+0x228>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc020083a:	00ca3783          	ld	a5,12(s4)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc020083e:	014a3703          	ld	a4,20(s4)
        cprintf("Physical Memory from DTB:\n");
ffffffffc0200842:	00005517          	auipc	a0,0x5
ffffffffc0200846:	2a650513          	addi	a0,a0,678 # ffffffffc0205ae8 <commands+0x138>
           fdt32_to_cpu(x >> 32);
ffffffffc020084a:	4207d613          	srai	a2,a5,0x20
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020084e:	0087d31b          	srliw	t1,a5,0x8
           fdt32_to_cpu(x >> 32);
ffffffffc0200852:	42075593          	srai	a1,a4,0x20
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200856:	0187de1b          	srliw	t3,a5,0x18
ffffffffc020085a:	0186581b          	srliw	a6,a2,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020085e:	0187941b          	slliw	s0,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200862:	0107d89b          	srliw	a7,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200866:	0187d693          	srli	a3,a5,0x18
ffffffffc020086a:	01861f1b          	slliw	t5,a2,0x18
ffffffffc020086e:	0087579b          	srliw	a5,a4,0x8
ffffffffc0200872:	0103131b          	slliw	t1,t1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200876:	0106561b          	srliw	a2,a2,0x10
ffffffffc020087a:	010f6f33          	or	t5,t5,a6
ffffffffc020087e:	0187529b          	srliw	t0,a4,0x18
ffffffffc0200882:	0185df9b          	srliw	t6,a1,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200886:	01837333          	and	t1,t1,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020088a:	01c46433          	or	s0,s0,t3
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020088e:	0186f6b3          	and	a3,a3,s8
ffffffffc0200892:	01859e1b          	slliw	t3,a1,0x18
ffffffffc0200896:	01871e9b          	slliw	t4,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020089a:	0107581b          	srliw	a6,a4,0x10
ffffffffc020089e:	0086161b          	slliw	a2,a2,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008a2:	8361                	srli	a4,a4,0x18
ffffffffc02008a4:	0107979b          	slliw	a5,a5,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008a8:	0105d59b          	srliw	a1,a1,0x10
ffffffffc02008ac:	01e6e6b3          	or	a3,a3,t5
ffffffffc02008b0:	00cb7633          	and	a2,s6,a2
ffffffffc02008b4:	0088181b          	slliw	a6,a6,0x8
ffffffffc02008b8:	0085959b          	slliw	a1,a1,0x8
ffffffffc02008bc:	00646433          	or	s0,s0,t1
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008c0:	0187f7b3          	and	a5,a5,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008c4:	01fe6333          	or	t1,t3,t6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02008c8:	01877c33          	and	s8,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02008cc:	0088989b          	slliw	a7,a7,0x8
ffffffffc02008d0:	011b78b3          	and	a7,s6,a7
ffffffffc02008d4:	005eeeb3          	or	t4,t4,t0
ffffffffc02008d8:	00c6e733          	or	a4,a3,a2
ffffffffc02008dc:	006c6c33          	or	s8,s8,t1
ffffffffc02008e0:	010b76b3          	and	a3,s6,a6
ffffffffc02008e4:	00bb7b33          	and	s6,s6,a1
ffffffffc02008e8:	01d7e7b3          	or	a5,a5,t4
ffffffffc02008ec:	016c6b33          	or	s6,s8,s6
ffffffffc02008f0:	01146433          	or	s0,s0,a7
ffffffffc02008f4:	8fd5                	or	a5,a5,a3
           fdt32_to_cpu(x >> 32);
ffffffffc02008f6:	1702                	slli	a4,a4,0x20
ffffffffc02008f8:	1b02                	slli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008fa:	1782                	slli	a5,a5,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc02008fc:	9301                	srli	a4,a4,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02008fe:	1402                	slli	s0,s0,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc0200900:	020b5b13          	srli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc0200904:	0167eb33          	or	s6,a5,s6
ffffffffc0200908:	8c59                	or	s0,s0,a4
        cprintf("Physical Memory from DTB:\n");
ffffffffc020090a:	88bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Base: 0x%016lx\n", mem_base);
ffffffffc020090e:	85a2                	mv	a1,s0
ffffffffc0200910:	00005517          	auipc	a0,0x5
ffffffffc0200914:	1f850513          	addi	a0,a0,504 # ffffffffc0205b08 <commands+0x158>
ffffffffc0200918:	87dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc020091c:	014b5613          	srli	a2,s6,0x14
ffffffffc0200920:	85da                	mv	a1,s6
ffffffffc0200922:	00005517          	auipc	a0,0x5
ffffffffc0200926:	1fe50513          	addi	a0,a0,510 # ffffffffc0205b20 <commands+0x170>
ffffffffc020092a:	86bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc020092e:	008b05b3          	add	a1,s6,s0
ffffffffc0200932:	15fd                	addi	a1,a1,-1
ffffffffc0200934:	00005517          	auipc	a0,0x5
ffffffffc0200938:	20c50513          	addi	a0,a0,524 # ffffffffc0205b40 <commands+0x190>
ffffffffc020093c:	859ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB init completed\n");
ffffffffc0200940:	00005517          	auipc	a0,0x5
ffffffffc0200944:	25050513          	addi	a0,a0,592 # ffffffffc0205b90 <commands+0x1e0>
        memory_base = mem_base;
ffffffffc0200948:	000aa797          	auipc	a5,0xaa
ffffffffc020094c:	e487b423          	sd	s0,-440(a5) # ffffffffc02aa790 <memory_base>
        memory_size = mem_size;
ffffffffc0200950:	000aa797          	auipc	a5,0xaa
ffffffffc0200954:	e567b423          	sd	s6,-440(a5) # ffffffffc02aa798 <memory_size>
    cprintf("DTB init completed\n");
ffffffffc0200958:	b3f5                	j	ffffffffc0200744 <dtb_init+0x186>

ffffffffc020095a <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc020095a:	000aa517          	auipc	a0,0xaa
ffffffffc020095e:	e3653503          	ld	a0,-458(a0) # ffffffffc02aa790 <memory_base>
ffffffffc0200962:	8082                	ret

ffffffffc0200964 <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc0200964:	000aa517          	auipc	a0,0xaa
ffffffffc0200968:	e3453503          	ld	a0,-460(a0) # ffffffffc02aa798 <memory_size>
ffffffffc020096c:	8082                	ret

ffffffffc020096e <intr_enable>:
#include <intr.h>
#include <riscv.h>

/* intr_enable - enable irq interrupt */
void intr_enable(void) { set_csr(sstatus, SSTATUS_SIE); }
ffffffffc020096e:	100167f3          	csrrsi	a5,sstatus,2
ffffffffc0200972:	8082                	ret

ffffffffc0200974 <intr_disable>:

/* intr_disable - disable irq interrupt */
void intr_disable(void) { clear_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200974:	100177f3          	csrrci	a5,sstatus,2
ffffffffc0200978:	8082                	ret

ffffffffc020097a <pic_init>:
#include <picirq.h>

void pic_enable(unsigned int irq) {}

/* pic_init - initialize the 8259A interrupt controllers */
void pic_init(void) {}
ffffffffc020097a:	8082                	ret

ffffffffc020097c <idt_init>:
void idt_init(void)
{
    extern void __alltraps(void);
    /* Set sscratch register to 0, indicating to exception vector that we are
     * presently executing in the kernel */
    write_csr(sscratch, 0);
ffffffffc020097c:	14005073          	csrwi	sscratch,0
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
ffffffffc0200980:	00000797          	auipc	a5,0x0
ffffffffc0200984:	4bc78793          	addi	a5,a5,1212 # ffffffffc0200e3c <__alltraps>
ffffffffc0200988:	10579073          	csrw	stvec,a5
    /* Allow kernel to access user memory */
    set_csr(sstatus, SSTATUS_SUM);
ffffffffc020098c:	000407b7          	lui	a5,0x40
ffffffffc0200990:	1007a7f3          	csrrs	a5,sstatus,a5
}
ffffffffc0200994:	8082                	ret

ffffffffc0200996 <print_regs>:
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr)
{
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200996:	610c                	ld	a1,0(a0)
{
ffffffffc0200998:	1141                	addi	sp,sp,-16
ffffffffc020099a:	e022                	sd	s0,0(sp)
ffffffffc020099c:	842a                	mv	s0,a0
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc020099e:	00005517          	auipc	a0,0x5
ffffffffc02009a2:	20a50513          	addi	a0,a0,522 # ffffffffc0205ba8 <commands+0x1f8>
{
ffffffffc02009a6:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009a8:	fecff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc02009ac:	640c                	ld	a1,8(s0)
ffffffffc02009ae:	00005517          	auipc	a0,0x5
ffffffffc02009b2:	21250513          	addi	a0,a0,530 # ffffffffc0205bc0 <commands+0x210>
ffffffffc02009b6:	fdeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc02009ba:	680c                	ld	a1,16(s0)
ffffffffc02009bc:	00005517          	auipc	a0,0x5
ffffffffc02009c0:	21c50513          	addi	a0,a0,540 # ffffffffc0205bd8 <commands+0x228>
ffffffffc02009c4:	fd0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc02009c8:	6c0c                	ld	a1,24(s0)
ffffffffc02009ca:	00005517          	auipc	a0,0x5
ffffffffc02009ce:	22650513          	addi	a0,a0,550 # ffffffffc0205bf0 <commands+0x240>
ffffffffc02009d2:	fc2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc02009d6:	700c                	ld	a1,32(s0)
ffffffffc02009d8:	00005517          	auipc	a0,0x5
ffffffffc02009dc:	23050513          	addi	a0,a0,560 # ffffffffc0205c08 <commands+0x258>
ffffffffc02009e0:	fb4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc02009e4:	740c                	ld	a1,40(s0)
ffffffffc02009e6:	00005517          	auipc	a0,0x5
ffffffffc02009ea:	23a50513          	addi	a0,a0,570 # ffffffffc0205c20 <commands+0x270>
ffffffffc02009ee:	fa6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02009f2:	780c                	ld	a1,48(s0)
ffffffffc02009f4:	00005517          	auipc	a0,0x5
ffffffffc02009f8:	24450513          	addi	a0,a0,580 # ffffffffc0205c38 <commands+0x288>
ffffffffc02009fc:	f98ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc0200a00:	7c0c                	ld	a1,56(s0)
ffffffffc0200a02:	00005517          	auipc	a0,0x5
ffffffffc0200a06:	24e50513          	addi	a0,a0,590 # ffffffffc0205c50 <commands+0x2a0>
ffffffffc0200a0a:	f8aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc0200a0e:	602c                	ld	a1,64(s0)
ffffffffc0200a10:	00005517          	auipc	a0,0x5
ffffffffc0200a14:	25850513          	addi	a0,a0,600 # ffffffffc0205c68 <commands+0x2b8>
ffffffffc0200a18:	f7cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc0200a1c:	642c                	ld	a1,72(s0)
ffffffffc0200a1e:	00005517          	auipc	a0,0x5
ffffffffc0200a22:	26250513          	addi	a0,a0,610 # ffffffffc0205c80 <commands+0x2d0>
ffffffffc0200a26:	f6eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc0200a2a:	682c                	ld	a1,80(s0)
ffffffffc0200a2c:	00005517          	auipc	a0,0x5
ffffffffc0200a30:	26c50513          	addi	a0,a0,620 # ffffffffc0205c98 <commands+0x2e8>
ffffffffc0200a34:	f60ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc0200a38:	6c2c                	ld	a1,88(s0)
ffffffffc0200a3a:	00005517          	auipc	a0,0x5
ffffffffc0200a3e:	27650513          	addi	a0,a0,630 # ffffffffc0205cb0 <commands+0x300>
ffffffffc0200a42:	f52ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc0200a46:	702c                	ld	a1,96(s0)
ffffffffc0200a48:	00005517          	auipc	a0,0x5
ffffffffc0200a4c:	28050513          	addi	a0,a0,640 # ffffffffc0205cc8 <commands+0x318>
ffffffffc0200a50:	f44ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a54:	742c                	ld	a1,104(s0)
ffffffffc0200a56:	00005517          	auipc	a0,0x5
ffffffffc0200a5a:	28a50513          	addi	a0,a0,650 # ffffffffc0205ce0 <commands+0x330>
ffffffffc0200a5e:	f36ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a62:	782c                	ld	a1,112(s0)
ffffffffc0200a64:	00005517          	auipc	a0,0x5
ffffffffc0200a68:	29450513          	addi	a0,a0,660 # ffffffffc0205cf8 <commands+0x348>
ffffffffc0200a6c:	f28ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a70:	7c2c                	ld	a1,120(s0)
ffffffffc0200a72:	00005517          	auipc	a0,0x5
ffffffffc0200a76:	29e50513          	addi	a0,a0,670 # ffffffffc0205d10 <commands+0x360>
ffffffffc0200a7a:	f1aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200a7e:	604c                	ld	a1,128(s0)
ffffffffc0200a80:	00005517          	auipc	a0,0x5
ffffffffc0200a84:	2a850513          	addi	a0,a0,680 # ffffffffc0205d28 <commands+0x378>
ffffffffc0200a88:	f0cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200a8c:	644c                	ld	a1,136(s0)
ffffffffc0200a8e:	00005517          	auipc	a0,0x5
ffffffffc0200a92:	2b250513          	addi	a0,a0,690 # ffffffffc0205d40 <commands+0x390>
ffffffffc0200a96:	efeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200a9a:	684c                	ld	a1,144(s0)
ffffffffc0200a9c:	00005517          	auipc	a0,0x5
ffffffffc0200aa0:	2bc50513          	addi	a0,a0,700 # ffffffffc0205d58 <commands+0x3a8>
ffffffffc0200aa4:	ef0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200aa8:	6c4c                	ld	a1,152(s0)
ffffffffc0200aaa:	00005517          	auipc	a0,0x5
ffffffffc0200aae:	2c650513          	addi	a0,a0,710 # ffffffffc0205d70 <commands+0x3c0>
ffffffffc0200ab2:	ee2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200ab6:	704c                	ld	a1,160(s0)
ffffffffc0200ab8:	00005517          	auipc	a0,0x5
ffffffffc0200abc:	2d050513          	addi	a0,a0,720 # ffffffffc0205d88 <commands+0x3d8>
ffffffffc0200ac0:	ed4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200ac4:	744c                	ld	a1,168(s0)
ffffffffc0200ac6:	00005517          	auipc	a0,0x5
ffffffffc0200aca:	2da50513          	addi	a0,a0,730 # ffffffffc0205da0 <commands+0x3f0>
ffffffffc0200ace:	ec6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200ad2:	784c                	ld	a1,176(s0)
ffffffffc0200ad4:	00005517          	auipc	a0,0x5
ffffffffc0200ad8:	2e450513          	addi	a0,a0,740 # ffffffffc0205db8 <commands+0x408>
ffffffffc0200adc:	eb8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200ae0:	7c4c                	ld	a1,184(s0)
ffffffffc0200ae2:	00005517          	auipc	a0,0x5
ffffffffc0200ae6:	2ee50513          	addi	a0,a0,750 # ffffffffc0205dd0 <commands+0x420>
ffffffffc0200aea:	eaaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200aee:	606c                	ld	a1,192(s0)
ffffffffc0200af0:	00005517          	auipc	a0,0x5
ffffffffc0200af4:	2f850513          	addi	a0,a0,760 # ffffffffc0205de8 <commands+0x438>
ffffffffc0200af8:	e9cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200afc:	646c                	ld	a1,200(s0)
ffffffffc0200afe:	00005517          	auipc	a0,0x5
ffffffffc0200b02:	30250513          	addi	a0,a0,770 # ffffffffc0205e00 <commands+0x450>
ffffffffc0200b06:	e8eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200b0a:	686c                	ld	a1,208(s0)
ffffffffc0200b0c:	00005517          	auipc	a0,0x5
ffffffffc0200b10:	30c50513          	addi	a0,a0,780 # ffffffffc0205e18 <commands+0x468>
ffffffffc0200b14:	e80ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200b18:	6c6c                	ld	a1,216(s0)
ffffffffc0200b1a:	00005517          	auipc	a0,0x5
ffffffffc0200b1e:	31650513          	addi	a0,a0,790 # ffffffffc0205e30 <commands+0x480>
ffffffffc0200b22:	e72ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200b26:	706c                	ld	a1,224(s0)
ffffffffc0200b28:	00005517          	auipc	a0,0x5
ffffffffc0200b2c:	32050513          	addi	a0,a0,800 # ffffffffc0205e48 <commands+0x498>
ffffffffc0200b30:	e64ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200b34:	746c                	ld	a1,232(s0)
ffffffffc0200b36:	00005517          	auipc	a0,0x5
ffffffffc0200b3a:	32a50513          	addi	a0,a0,810 # ffffffffc0205e60 <commands+0x4b0>
ffffffffc0200b3e:	e56ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200b42:	786c                	ld	a1,240(s0)
ffffffffc0200b44:	00005517          	auipc	a0,0x5
ffffffffc0200b48:	33450513          	addi	a0,a0,820 # ffffffffc0205e78 <commands+0x4c8>
ffffffffc0200b4c:	e48ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b50:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b52:	6402                	ld	s0,0(sp)
ffffffffc0200b54:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b56:	00005517          	auipc	a0,0x5
ffffffffc0200b5a:	33a50513          	addi	a0,a0,826 # ffffffffc0205e90 <commands+0x4e0>
}
ffffffffc0200b5e:	0141                	addi	sp,sp,16
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b60:	e34ff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200b64 <print_trapframe>:
{
ffffffffc0200b64:	1141                	addi	sp,sp,-16
ffffffffc0200b66:	e022                	sd	s0,0(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b68:	85aa                	mv	a1,a0
{
ffffffffc0200b6a:	842a                	mv	s0,a0
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b6c:	00005517          	auipc	a0,0x5
ffffffffc0200b70:	33c50513          	addi	a0,a0,828 # ffffffffc0205ea8 <commands+0x4f8>
{
ffffffffc0200b74:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b76:	e1eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b7a:	8522                	mv	a0,s0
ffffffffc0200b7c:	e1bff0ef          	jal	ra,ffffffffc0200996 <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200b80:	10043583          	ld	a1,256(s0)
ffffffffc0200b84:	00005517          	auipc	a0,0x5
ffffffffc0200b88:	33c50513          	addi	a0,a0,828 # ffffffffc0205ec0 <commands+0x510>
ffffffffc0200b8c:	e08ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200b90:	10843583          	ld	a1,264(s0)
ffffffffc0200b94:	00005517          	auipc	a0,0x5
ffffffffc0200b98:	34450513          	addi	a0,a0,836 # ffffffffc0205ed8 <commands+0x528>
ffffffffc0200b9c:	df8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tval 0x%08x\n", tf->tval);
ffffffffc0200ba0:	11043583          	ld	a1,272(s0)
ffffffffc0200ba4:	00005517          	auipc	a0,0x5
ffffffffc0200ba8:	34c50513          	addi	a0,a0,844 # ffffffffc0205ef0 <commands+0x540>
ffffffffc0200bac:	de8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb0:	11843583          	ld	a1,280(s0)
}
ffffffffc0200bb4:	6402                	ld	s0,0(sp)
ffffffffc0200bb6:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb8:	00005517          	auipc	a0,0x5
ffffffffc0200bbc:	34850513          	addi	a0,a0,840 # ffffffffc0205f00 <commands+0x550>
}
ffffffffc0200bc0:	0141                	addi	sp,sp,16
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bc2:	dd2ff06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0200bc6 <interrupt_handler>:

//lab3 请补充你在lab3中的代码
void interrupt_handler(struct trapframe *tf)
{
    // scause 最高位表示中断，去掉它以取得中断原因编号。
    intptr_t cause = (tf->cause << 1) >> 1;
ffffffffc0200bc6:	11853583          	ld	a1,280(a0)
{
ffffffffc0200bca:	1141                	addi	sp,sp,-16
ffffffffc0200bcc:	e022                	sd	s0,0(sp)
    intptr_t cause = (tf->cause << 1) >> 1;
ffffffffc0200bce:	0586                	slli	a1,a1,0x1
{
ffffffffc0200bd0:	e406                	sd	ra,8(sp)
ffffffffc0200bd2:	47ad                	li	a5,11
    intptr_t cause = (tf->cause << 1) >> 1;
ffffffffc0200bd4:	8185                	srli	a1,a1,0x1
{
ffffffffc0200bd6:	842a                	mv	s0,a0
ffffffffc0200bd8:	00b7ec63          	bltu	a5,a1,ffffffffc0200bf0 <interrupt_handler+0x2a>
ffffffffc0200bdc:	00005697          	auipc	a3,0x5
ffffffffc0200be0:	46468693          	addi	a3,a3,1124 # ffffffffc0206040 <commands+0x690>
ffffffffc0200be4:	00259713          	slli	a4,a1,0x2
ffffffffc0200be8:	9736                	add	a4,a4,a3
ffffffffc0200bea:	431c                	lw	a5,0(a4)
ffffffffc0200bec:	97b6                	add	a5,a5,a3
ffffffffc0200bee:	8782                	jr	a5
        break;
    case IRQ_M_EXT:
        cprintf("Machine external interrupt\n");
        break;
    default:
        cprintf("Unknown interrupt: cause %d\n", (int)cause);
ffffffffc0200bf0:	2581                	sext.w	a1,a1
ffffffffc0200bf2:	00005517          	auipc	a0,0x5
ffffffffc0200bf6:	42e50513          	addi	a0,a0,1070 # ffffffffc0206020 <commands+0x670>
ffffffffc0200bfa:	d9aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        print_trapframe(tf);
ffffffffc0200bfe:	8522                	mv	a0,s0
        break;
    }
}
ffffffffc0200c00:	6402                	ld	s0,0(sp)
ffffffffc0200c02:	60a2                	ld	ra,8(sp)
ffffffffc0200c04:	0141                	addi	sp,sp,16
        print_trapframe(tf);
ffffffffc0200c06:	bfb9                	j	ffffffffc0200b64 <print_trapframe>
}
ffffffffc0200c08:	6402                	ld	s0,0(sp)
ffffffffc0200c0a:	60a2                	ld	ra,8(sp)
        cprintf("User software interrupt\n");
ffffffffc0200c0c:	00005517          	auipc	a0,0x5
ffffffffc0200c10:	31c50513          	addi	a0,a0,796 # ffffffffc0205f28 <commands+0x578>
}
ffffffffc0200c14:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c16:	d7eff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c1a:	6402                	ld	s0,0(sp)
ffffffffc0200c1c:	60a2                	ld	ra,8(sp)
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c1e:	00005517          	auipc	a0,0x5
ffffffffc0200c22:	32a50513          	addi	a0,a0,810 # ffffffffc0205f48 <commands+0x598>
}
ffffffffc0200c26:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c28:	d6cff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c2c:	6402                	ld	s0,0(sp)
ffffffffc0200c2e:	60a2                	ld	ra,8(sp)
        cprintf("Machine software interrupt\n");
ffffffffc0200c30:	00005517          	auipc	a0,0x5
ffffffffc0200c34:	33850513          	addi	a0,a0,824 # ffffffffc0205f68 <commands+0x5b8>
}
ffffffffc0200c38:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c3a:	d5aff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c3e:	6402                	ld	s0,0(sp)
ffffffffc0200c40:	60a2                	ld	ra,8(sp)
        cprintf("User timer interrupt\n");
ffffffffc0200c42:	00005517          	auipc	a0,0x5
ffffffffc0200c46:	34650513          	addi	a0,a0,838 # ffffffffc0205f88 <commands+0x5d8>
}
ffffffffc0200c4a:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c4c:	d48ff06f          	j	ffffffffc0200194 <cprintf>
        clock_set_next_event();
ffffffffc0200c50:	8e3ff0ef          	jal	ra,ffffffffc0200532 <clock_set_next_event>
        ticks++;
ffffffffc0200c54:	000aa797          	auipc	a5,0xaa
ffffffffc0200c58:	b2c78793          	addi	a5,a5,-1236 # ffffffffc02aa780 <ticks>
ffffffffc0200c5c:	6398                	ld	a4,0(a5)
ffffffffc0200c5e:	0705                	addi	a4,a4,1
ffffffffc0200c60:	e398                	sd	a4,0(a5)
        if (ticks % TICK_NUM == 0)
ffffffffc0200c62:	639c                	ld	a5,0(a5)
ffffffffc0200c64:	06400713          	li	a4,100
ffffffffc0200c68:	02e7f7b3          	remu	a5,a5,a4
ffffffffc0200c6c:	cfb9                	beqz	a5,ffffffffc0200cca <interrupt_handler+0x104>
}
ffffffffc0200c6e:	60a2                	ld	ra,8(sp)
ffffffffc0200c70:	6402                	ld	s0,0(sp)
        current->need_resched = 1;
ffffffffc0200c72:	000aa797          	auipc	a5,0xaa
ffffffffc0200c76:	b6e7b783          	ld	a5,-1170(a5) # ffffffffc02aa7e0 <current>
ffffffffc0200c7a:	4705                	li	a4,1
ffffffffc0200c7c:	ef98                	sd	a4,24(a5)
}
ffffffffc0200c7e:	0141                	addi	sp,sp,16
ffffffffc0200c80:	8082                	ret
ffffffffc0200c82:	6402                	ld	s0,0(sp)
ffffffffc0200c84:	60a2                	ld	ra,8(sp)
        cprintf("Machine timer interrupt\n");
ffffffffc0200c86:	00005517          	auipc	a0,0x5
ffffffffc0200c8a:	31a50513          	addi	a0,a0,794 # ffffffffc0205fa0 <commands+0x5f0>
}
ffffffffc0200c8e:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c90:	d04ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c94:	6402                	ld	s0,0(sp)
ffffffffc0200c96:	60a2                	ld	ra,8(sp)
        cprintf("User external interrupt\n");
ffffffffc0200c98:	00005517          	auipc	a0,0x5
ffffffffc0200c9c:	32850513          	addi	a0,a0,808 # ffffffffc0205fc0 <commands+0x610>
}
ffffffffc0200ca0:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200ca2:	cf2ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200ca6:	6402                	ld	s0,0(sp)
ffffffffc0200ca8:	60a2                	ld	ra,8(sp)
        cprintf("Supervisor external interrupt\n");
ffffffffc0200caa:	00005517          	auipc	a0,0x5
ffffffffc0200cae:	33650513          	addi	a0,a0,822 # ffffffffc0205fe0 <commands+0x630>
}
ffffffffc0200cb2:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200cb4:	ce0ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200cb8:	6402                	ld	s0,0(sp)
ffffffffc0200cba:	60a2                	ld	ra,8(sp)
        cprintf("Machine external interrupt\n");
ffffffffc0200cbc:	00005517          	auipc	a0,0x5
ffffffffc0200cc0:	34450513          	addi	a0,a0,836 # ffffffffc0206000 <commands+0x650>
}
ffffffffc0200cc4:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200cc6:	cceff06f          	j	ffffffffc0200194 <cprintf>
    cprintf("%d ticks\n", TICK_NUM);
ffffffffc0200cca:	06400593          	li	a1,100
ffffffffc0200cce:	00005517          	auipc	a0,0x5
ffffffffc0200cd2:	24a50513          	addi	a0,a0,586 # ffffffffc0205f18 <commands+0x568>
ffffffffc0200cd6:	cbeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0200cda:	bf51                	j	ffffffffc0200c6e <interrupt_handler+0xa8>

ffffffffc0200cdc <exception_handler>:

//lab5 function1 YOUR CODE update exception_handler
void exception_handler(struct trapframe *tf)
{
ffffffffc0200cdc:	1101                	addi	sp,sp,-32
ffffffffc0200cde:	e426                	sd	s1,8(sp)
    switch (tf->cause)
ffffffffc0200ce0:	11853483          	ld	s1,280(a0)
{
ffffffffc0200ce4:	e822                	sd	s0,16(sp)
ffffffffc0200ce6:	ec06                	sd	ra,24(sp)
ffffffffc0200ce8:	47bd                	li	a5,15
ffffffffc0200cea:	842a                	mv	s0,a0
ffffffffc0200cec:	0297e163          	bltu	a5,s1,ffffffffc0200d0e <exception_handler+0x32>
ffffffffc0200cf0:	00005697          	auipc	a3,0x5
ffffffffc0200cf4:	3b868693          	addi	a3,a3,952 # ffffffffc02060a8 <commands+0x6f8>
ffffffffc0200cf8:	00249713          	slli	a4,s1,0x2
ffffffffc0200cfc:	9736                	add	a4,a4,a3
ffffffffc0200cfe:	431c                	lw	a5,0(a4)
ffffffffc0200d00:	97b6                	add	a5,a5,a3
ffffffffc0200d02:	8782                	jr	a5
        break;
    case CAUSE_FETCH_PAGE_FAULT:
    case CAUSE_LOAD_PAGE_FAULT:
    case CAUSE_STORE_PAGE_FAULT:
        // 本实验没有实现按需分页：用户态非法访问直接终止该进程。
        if (current != NULL && !trap_in_kernel(tf))
ffffffffc0200d04:	000aa717          	auipc	a4,0xaa
ffffffffc0200d08:	adc73703          	ld	a4,-1316(a4) # ffffffffc02aa7e0 <current>
ffffffffc0200d0c:	e741                	bnez	a4,ffffffffc0200d94 <exception_handler+0xb8>
        {
            print_trapframe(tf);
        }
        break;
    default:
        print_trapframe(tf);
ffffffffc0200d0e:	8522                	mv	a0,s0
        break;
    }
}
ffffffffc0200d10:	6442                	ld	s0,16(sp)
ffffffffc0200d12:	60e2                	ld	ra,24(sp)
ffffffffc0200d14:	64a2                	ld	s1,8(sp)
ffffffffc0200d16:	6105                	addi	sp,sp,32
        print_trapframe(tf);
ffffffffc0200d18:	b5b1                	j	ffffffffc0200b64 <print_trapframe>
        tf->epc += 4;
ffffffffc0200d1a:	10853783          	ld	a5,264(a0)
}
ffffffffc0200d1e:	6442                	ld	s0,16(sp)
ffffffffc0200d20:	60e2                	ld	ra,24(sp)
ffffffffc0200d22:	64a2                	ld	s1,8(sp)
        tf->epc += 4;
ffffffffc0200d24:	0791                	addi	a5,a5,4
ffffffffc0200d26:	10f53423          	sd	a5,264(a0)
}
ffffffffc0200d2a:	6105                	addi	sp,sp,32
        syscall();
ffffffffc0200d2c:	4f20406f          	j	ffffffffc020521e <syscall>
        cprintf("Breakpoint at 0x%08x\n", tf->epc);
ffffffffc0200d30:	10853583          	ld	a1,264(a0)
ffffffffc0200d34:	00005517          	auipc	a0,0x5
ffffffffc0200d38:	35c50513          	addi	a0,a0,860 # ffffffffc0206090 <commands+0x6e0>
ffffffffc0200d3c:	c58ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        tf->epc += (*(const uint16_t *)tf->epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d40:	10843783          	ld	a5,264(s0)
ffffffffc0200d44:	460d                	li	a2,3
ffffffffc0200d46:	4691                	li	a3,4
ffffffffc0200d48:	0007d703          	lhu	a4,0(a5)
ffffffffc0200d4c:	8b0d                	andi	a4,a4,3
ffffffffc0200d4e:	00c70363          	beq	a4,a2,ffffffffc0200d54 <exception_handler+0x78>
ffffffffc0200d52:	4689                	li	a3,2
ffffffffc0200d54:	97b6                	add	a5,a5,a3
}
ffffffffc0200d56:	60e2                	ld	ra,24(sp)
        tf->epc += (*(const uint16_t *)tf->epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d58:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200d5c:	6442                	ld	s0,16(sp)
ffffffffc0200d5e:	64a2                	ld	s1,8(sp)
ffffffffc0200d60:	6105                	addi	sp,sp,32
ffffffffc0200d62:	8082                	ret
        cprintf("Illegal instruction at 0x%08x\n", tf->epc);
ffffffffc0200d64:	10853583          	ld	a1,264(a0)
ffffffffc0200d68:	00005517          	auipc	a0,0x5
ffffffffc0200d6c:	30850513          	addi	a0,a0,776 # ffffffffc0206070 <commands+0x6c0>
ffffffffc0200d70:	c24ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        tf->epc += (*(const uint16_t *)tf->epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d74:	10843783          	ld	a5,264(s0)
ffffffffc0200d78:	468d                	li	a3,3
ffffffffc0200d7a:	0007d703          	lhu	a4,0(a5)
ffffffffc0200d7e:	8b0d                	andi	a4,a4,3
ffffffffc0200d80:	02d70663          	beq	a4,a3,ffffffffc0200dac <exception_handler+0xd0>
ffffffffc0200d84:	97a6                	add	a5,a5,s1
ffffffffc0200d86:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200d8a:	60e2                	ld	ra,24(sp)
ffffffffc0200d8c:	6442                	ld	s0,16(sp)
ffffffffc0200d8e:	64a2                	ld	s1,8(sp)
ffffffffc0200d90:	6105                	addi	sp,sp,32
ffffffffc0200d92:	8082                	ret
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d94:	10053783          	ld	a5,256(a0)
ffffffffc0200d98:	1007f793          	andi	a5,a5,256
        if (current != NULL && !trap_in_kernel(tf))
ffffffffc0200d9c:	fbad                	bnez	a5,ffffffffc0200d0e <exception_handler+0x32>
            current->flags |= PF_EXITING;
ffffffffc0200d9e:	0b072783          	lw	a5,176(a4)
ffffffffc0200da2:	0017e793          	ori	a5,a5,1
ffffffffc0200da6:	0af72823          	sw	a5,176(a4)
ffffffffc0200daa:	b7c5                	j	ffffffffc0200d8a <exception_handler+0xae>
        tf->epc += (*(const uint16_t *)tf->epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200dac:	4491                	li	s1,4
ffffffffc0200dae:	bfd9                	j	ffffffffc0200d84 <exception_handler+0xa8>

ffffffffc0200db0 <trap>:
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
ffffffffc0200db0:	1101                	addi	sp,sp,-32
ffffffffc0200db2:	e822                	sd	s0,16(sp)
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
ffffffffc0200db4:	000aa417          	auipc	s0,0xaa
ffffffffc0200db8:	a2c40413          	addi	s0,s0,-1492 # ffffffffc02aa7e0 <current>
ffffffffc0200dbc:	6018                	ld	a4,0(s0)
{
ffffffffc0200dbe:	ec06                	sd	ra,24(sp)
ffffffffc0200dc0:	e426                	sd	s1,8(sp)
ffffffffc0200dc2:	e04a                	sd	s2,0(sp)
    if ((intptr_t)tf->cause < 0)
ffffffffc0200dc4:	11853683          	ld	a3,280(a0)
    if (current == NULL)
ffffffffc0200dc8:	cf1d                	beqz	a4,ffffffffc0200e06 <trap+0x56>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200dca:	10053483          	ld	s1,256(a0)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
ffffffffc0200dce:	0a073903          	ld	s2,160(a4)
        current->tf = tf;
ffffffffc0200dd2:	f348                	sd	a0,160(a4)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200dd4:	1004f493          	andi	s1,s1,256
    if ((intptr_t)tf->cause < 0)
ffffffffc0200dd8:	0206c463          	bltz	a3,ffffffffc0200e00 <trap+0x50>
        exception_handler(tf);
ffffffffc0200ddc:	f01ff0ef          	jal	ra,ffffffffc0200cdc <exception_handler>

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
ffffffffc0200de0:	601c                	ld	a5,0(s0)
ffffffffc0200de2:	0b27b023          	sd	s2,160(a5)
        if (!in_kernel)
ffffffffc0200de6:	e499                	bnez	s1,ffffffffc0200df4 <trap+0x44>
        {
            if (current->flags & PF_EXITING)
ffffffffc0200de8:	0b07a703          	lw	a4,176(a5)
ffffffffc0200dec:	8b05                	andi	a4,a4,1
ffffffffc0200dee:	e329                	bnez	a4,ffffffffc0200e30 <trap+0x80>
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
ffffffffc0200df0:	6f9c                	ld	a5,24(a5)
ffffffffc0200df2:	eb85                	bnez	a5,ffffffffc0200e22 <trap+0x72>
            {
                schedule();
            }
        }
    }
}
ffffffffc0200df4:	60e2                	ld	ra,24(sp)
ffffffffc0200df6:	6442                	ld	s0,16(sp)
ffffffffc0200df8:	64a2                	ld	s1,8(sp)
ffffffffc0200dfa:	6902                	ld	s2,0(sp)
ffffffffc0200dfc:	6105                	addi	sp,sp,32
ffffffffc0200dfe:	8082                	ret
        interrupt_handler(tf);
ffffffffc0200e00:	dc7ff0ef          	jal	ra,ffffffffc0200bc6 <interrupt_handler>
ffffffffc0200e04:	bff1                	j	ffffffffc0200de0 <trap+0x30>
    if ((intptr_t)tf->cause < 0)
ffffffffc0200e06:	0006c863          	bltz	a3,ffffffffc0200e16 <trap+0x66>
}
ffffffffc0200e0a:	6442                	ld	s0,16(sp)
ffffffffc0200e0c:	60e2                	ld	ra,24(sp)
ffffffffc0200e0e:	64a2                	ld	s1,8(sp)
ffffffffc0200e10:	6902                	ld	s2,0(sp)
ffffffffc0200e12:	6105                	addi	sp,sp,32
        exception_handler(tf);
ffffffffc0200e14:	b5e1                	j	ffffffffc0200cdc <exception_handler>
}
ffffffffc0200e16:	6442                	ld	s0,16(sp)
ffffffffc0200e18:	60e2                	ld	ra,24(sp)
ffffffffc0200e1a:	64a2                	ld	s1,8(sp)
ffffffffc0200e1c:	6902                	ld	s2,0(sp)
ffffffffc0200e1e:	6105                	addi	sp,sp,32
        interrupt_handler(tf);
ffffffffc0200e20:	b35d                	j	ffffffffc0200bc6 <interrupt_handler>
}
ffffffffc0200e22:	6442                	ld	s0,16(sp)
ffffffffc0200e24:	60e2                	ld	ra,24(sp)
ffffffffc0200e26:	64a2                	ld	s1,8(sp)
ffffffffc0200e28:	6902                	ld	s2,0(sp)
ffffffffc0200e2a:	6105                	addi	sp,sp,32
                schedule();
ffffffffc0200e2c:	30e0406f          	j	ffffffffc020513a <schedule>
                do_exit(-E_KILLED);
ffffffffc0200e30:	555d                	li	a0,-9
ffffffffc0200e32:	778030ef          	jal	ra,ffffffffc02045aa <do_exit>
            if (current->need_resched)
ffffffffc0200e36:	601c                	ld	a5,0(s0)
ffffffffc0200e38:	bf65                	j	ffffffffc0200df0 <trap+0x40>
	...

ffffffffc0200e3c <__alltraps>:
    LOAD x2, 2*REGBYTES(sp)
    .endm

    .globl __alltraps
__alltraps:
    SAVE_ALL
ffffffffc0200e3c:	14011173          	csrrw	sp,sscratch,sp
ffffffffc0200e40:	00011463          	bnez	sp,ffffffffc0200e48 <__alltraps+0xc>
ffffffffc0200e44:	14002173          	csrr	sp,sscratch
ffffffffc0200e48:	712d                	addi	sp,sp,-288
ffffffffc0200e4a:	e002                	sd	zero,0(sp)
ffffffffc0200e4c:	e406                	sd	ra,8(sp)
ffffffffc0200e4e:	ec0e                	sd	gp,24(sp)
ffffffffc0200e50:	f012                	sd	tp,32(sp)
ffffffffc0200e52:	f416                	sd	t0,40(sp)
ffffffffc0200e54:	f81a                	sd	t1,48(sp)
ffffffffc0200e56:	fc1e                	sd	t2,56(sp)
ffffffffc0200e58:	e0a2                	sd	s0,64(sp)
ffffffffc0200e5a:	e4a6                	sd	s1,72(sp)
ffffffffc0200e5c:	e8aa                	sd	a0,80(sp)
ffffffffc0200e5e:	ecae                	sd	a1,88(sp)
ffffffffc0200e60:	f0b2                	sd	a2,96(sp)
ffffffffc0200e62:	f4b6                	sd	a3,104(sp)
ffffffffc0200e64:	f8ba                	sd	a4,112(sp)
ffffffffc0200e66:	fcbe                	sd	a5,120(sp)
ffffffffc0200e68:	e142                	sd	a6,128(sp)
ffffffffc0200e6a:	e546                	sd	a7,136(sp)
ffffffffc0200e6c:	e94a                	sd	s2,144(sp)
ffffffffc0200e6e:	ed4e                	sd	s3,152(sp)
ffffffffc0200e70:	f152                	sd	s4,160(sp)
ffffffffc0200e72:	f556                	sd	s5,168(sp)
ffffffffc0200e74:	f95a                	sd	s6,176(sp)
ffffffffc0200e76:	fd5e                	sd	s7,184(sp)
ffffffffc0200e78:	e1e2                	sd	s8,192(sp)
ffffffffc0200e7a:	e5e6                	sd	s9,200(sp)
ffffffffc0200e7c:	e9ea                	sd	s10,208(sp)
ffffffffc0200e7e:	edee                	sd	s11,216(sp)
ffffffffc0200e80:	f1f2                	sd	t3,224(sp)
ffffffffc0200e82:	f5f6                	sd	t4,232(sp)
ffffffffc0200e84:	f9fa                	sd	t5,240(sp)
ffffffffc0200e86:	fdfe                	sd	t6,248(sp)
ffffffffc0200e88:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200e8c:	100024f3          	csrr	s1,sstatus
ffffffffc0200e90:	14102973          	csrr	s2,sepc
ffffffffc0200e94:	143029f3          	csrr	s3,stval
ffffffffc0200e98:	14202a73          	csrr	s4,scause
ffffffffc0200e9c:	e822                	sd	s0,16(sp)
ffffffffc0200e9e:	e226                	sd	s1,256(sp)
ffffffffc0200ea0:	e64a                	sd	s2,264(sp)
ffffffffc0200ea2:	ea4e                	sd	s3,272(sp)
ffffffffc0200ea4:	ee52                	sd	s4,280(sp)

    #lab3:填写你在lab3中实现的代码
    # 当前 sp 指向完整 trapframe，按调用约定作为 trap(tf) 的首参数。
    move a0, sp
ffffffffc0200ea6:	850a                	mv	a0,sp
    jal trap
ffffffffc0200ea8:	f09ff0ef          	jal	ra,ffffffffc0200db0 <trap>

ffffffffc0200eac <__trapret>:
    # sp should be the same as before "jal trap"

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200eac:	6492                	ld	s1,256(sp)
ffffffffc0200eae:	6932                	ld	s2,264(sp)
ffffffffc0200eb0:	1004f413          	andi	s0,s1,256
ffffffffc0200eb4:	e401                	bnez	s0,ffffffffc0200ebc <__trapret+0x10>
ffffffffc0200eb6:	1200                	addi	s0,sp,288
ffffffffc0200eb8:	14041073          	csrw	sscratch,s0
ffffffffc0200ebc:	10049073          	csrw	sstatus,s1
ffffffffc0200ec0:	14191073          	csrw	sepc,s2
ffffffffc0200ec4:	60a2                	ld	ra,8(sp)
ffffffffc0200ec6:	61e2                	ld	gp,24(sp)
ffffffffc0200ec8:	7202                	ld	tp,32(sp)
ffffffffc0200eca:	72a2                	ld	t0,40(sp)
ffffffffc0200ecc:	7342                	ld	t1,48(sp)
ffffffffc0200ece:	73e2                	ld	t2,56(sp)
ffffffffc0200ed0:	6406                	ld	s0,64(sp)
ffffffffc0200ed2:	64a6                	ld	s1,72(sp)
ffffffffc0200ed4:	6546                	ld	a0,80(sp)
ffffffffc0200ed6:	65e6                	ld	a1,88(sp)
ffffffffc0200ed8:	7606                	ld	a2,96(sp)
ffffffffc0200eda:	76a6                	ld	a3,104(sp)
ffffffffc0200edc:	7746                	ld	a4,112(sp)
ffffffffc0200ede:	77e6                	ld	a5,120(sp)
ffffffffc0200ee0:	680a                	ld	a6,128(sp)
ffffffffc0200ee2:	68aa                	ld	a7,136(sp)
ffffffffc0200ee4:	694a                	ld	s2,144(sp)
ffffffffc0200ee6:	69ea                	ld	s3,152(sp)
ffffffffc0200ee8:	7a0a                	ld	s4,160(sp)
ffffffffc0200eea:	7aaa                	ld	s5,168(sp)
ffffffffc0200eec:	7b4a                	ld	s6,176(sp)
ffffffffc0200eee:	7bea                	ld	s7,184(sp)
ffffffffc0200ef0:	6c0e                	ld	s8,192(sp)
ffffffffc0200ef2:	6cae                	ld	s9,200(sp)
ffffffffc0200ef4:	6d4e                	ld	s10,208(sp)
ffffffffc0200ef6:	6dee                	ld	s11,216(sp)
ffffffffc0200ef8:	7e0e                	ld	t3,224(sp)
ffffffffc0200efa:	7eae                	ld	t4,232(sp)
ffffffffc0200efc:	7f4e                	ld	t5,240(sp)
ffffffffc0200efe:	7fee                	ld	t6,248(sp)
ffffffffc0200f00:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200f02:	10200073          	sret

ffffffffc0200f06 <forkrets>:
 
    .globl forkrets
forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200f06:	812a                	mv	sp,a0
    j __trapret
ffffffffc0200f08:	b755                	j	ffffffffc0200eac <__trapret>

ffffffffc0200f0a <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0200f0a:	000a6797          	auipc	a5,0xa6
ffffffffc0200f0e:	84678793          	addi	a5,a5,-1978 # ffffffffc02a6750 <free_area>
ffffffffc0200f12:	e79c                	sd	a5,8(a5)
ffffffffc0200f14:	e39c                	sd	a5,0(a5)

static void
default_init(void)
{
    list_init(&free_list);
    nr_free = 0;
ffffffffc0200f16:	0007a823          	sw	zero,16(a5)
}
ffffffffc0200f1a:	8082                	ret

ffffffffc0200f1c <default_nr_free_pages>:

static size_t
default_nr_free_pages(void)
{
    return nr_free;
}
ffffffffc0200f1c:	000a6517          	auipc	a0,0xa6
ffffffffc0200f20:	84456503          	lwu	a0,-1980(a0) # ffffffffc02a6760 <free_area+0x10>
ffffffffc0200f24:	8082                	ret

ffffffffc0200f26 <default_check>:

// below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
ffffffffc0200f26:	715d                	addi	sp,sp,-80
ffffffffc0200f28:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0200f2a:	000a6417          	auipc	s0,0xa6
ffffffffc0200f2e:	82640413          	addi	s0,s0,-2010 # ffffffffc02a6750 <free_area>
ffffffffc0200f32:	641c                	ld	a5,8(s0)
ffffffffc0200f34:	e486                	sd	ra,72(sp)
ffffffffc0200f36:	fc26                	sd	s1,56(sp)
ffffffffc0200f38:	f84a                	sd	s2,48(sp)
ffffffffc0200f3a:	f44e                	sd	s3,40(sp)
ffffffffc0200f3c:	f052                	sd	s4,32(sp)
ffffffffc0200f3e:	ec56                	sd	s5,24(sp)
ffffffffc0200f40:	e85a                	sd	s6,16(sp)
ffffffffc0200f42:	e45e                	sd	s7,8(sp)
ffffffffc0200f44:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc0200f46:	2a878d63          	beq	a5,s0,ffffffffc0201200 <default_check+0x2da>
    int count = 0, total = 0;
ffffffffc0200f4a:	4481                	li	s1,0
ffffffffc0200f4c:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0200f4e:	ff07b703          	ld	a4,-16(a5)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0200f52:	8b09                	andi	a4,a4,2
ffffffffc0200f54:	2a070a63          	beqz	a4,ffffffffc0201208 <default_check+0x2e2>
        count++, total += p->property;
ffffffffc0200f58:	ff87a703          	lw	a4,-8(a5)
ffffffffc0200f5c:	679c                	ld	a5,8(a5)
ffffffffc0200f5e:	2905                	addiw	s2,s2,1
ffffffffc0200f60:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0200f62:	fe8796e3          	bne	a5,s0,ffffffffc0200f4e <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc0200f66:	89a6                	mv	s3,s1
ffffffffc0200f68:	655000ef          	jal	ra,ffffffffc0201dbc <nr_free_pages>
ffffffffc0200f6c:	6f351e63          	bne	a0,s3,ffffffffc0201668 <default_check+0x742>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200f70:	4505                	li	a0,1
ffffffffc0200f72:	5cd000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0200f76:	8aaa                	mv	s5,a0
ffffffffc0200f78:	42050863          	beqz	a0,ffffffffc02013a8 <default_check+0x482>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200f7c:	4505                	li	a0,1
ffffffffc0200f7e:	5c1000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0200f82:	89aa                	mv	s3,a0
ffffffffc0200f84:	70050263          	beqz	a0,ffffffffc0201688 <default_check+0x762>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200f88:	4505                	li	a0,1
ffffffffc0200f8a:	5b5000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0200f8e:	8a2a                	mv	s4,a0
ffffffffc0200f90:	48050c63          	beqz	a0,ffffffffc0201428 <default_check+0x502>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0200f94:	293a8a63          	beq	s5,s3,ffffffffc0201228 <default_check+0x302>
ffffffffc0200f98:	28aa8863          	beq	s5,a0,ffffffffc0201228 <default_check+0x302>
ffffffffc0200f9c:	28a98663          	beq	s3,a0,ffffffffc0201228 <default_check+0x302>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0200fa0:	000aa783          	lw	a5,0(s5)
ffffffffc0200fa4:	2a079263          	bnez	a5,ffffffffc0201248 <default_check+0x322>
ffffffffc0200fa8:	0009a783          	lw	a5,0(s3)
ffffffffc0200fac:	28079e63          	bnez	a5,ffffffffc0201248 <default_check+0x322>
ffffffffc0200fb0:	411c                	lw	a5,0(a0)
ffffffffc0200fb2:	28079b63          	bnez	a5,ffffffffc0201248 <default_check+0x322>
extern uint_t va_pa_offset;

static inline ppn_t
page2ppn(struct Page *page)
{
    return page - pages + nbase;
ffffffffc0200fb6:	000aa797          	auipc	a5,0xaa
ffffffffc0200fba:	80a7b783          	ld	a5,-2038(a5) # ffffffffc02aa7c0 <pages>
ffffffffc0200fbe:	40fa8733          	sub	a4,s5,a5
ffffffffc0200fc2:	00006617          	auipc	a2,0x6
ffffffffc0200fc6:	61e63603          	ld	a2,1566(a2) # ffffffffc02075e0 <nbase>
ffffffffc0200fca:	8719                	srai	a4,a4,0x6
ffffffffc0200fcc:	9732                	add	a4,a4,a2
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0200fce:	000a9697          	auipc	a3,0xa9
ffffffffc0200fd2:	7ea6b683          	ld	a3,2026(a3) # ffffffffc02aa7b8 <npage>
ffffffffc0200fd6:	06b2                	slli	a3,a3,0xc
}

static inline uintptr_t
page2pa(struct Page *page)
{
    return page2ppn(page) << PGSHIFT;
ffffffffc0200fd8:	0732                	slli	a4,a4,0xc
ffffffffc0200fda:	28d77763          	bgeu	a4,a3,ffffffffc0201268 <default_check+0x342>
    return page - pages + nbase;
ffffffffc0200fde:	40f98733          	sub	a4,s3,a5
ffffffffc0200fe2:	8719                	srai	a4,a4,0x6
ffffffffc0200fe4:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200fe6:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0200fe8:	4cd77063          	bgeu	a4,a3,ffffffffc02014a8 <default_check+0x582>
    return page - pages + nbase;
ffffffffc0200fec:	40f507b3          	sub	a5,a0,a5
ffffffffc0200ff0:	8799                	srai	a5,a5,0x6
ffffffffc0200ff2:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200ff4:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0200ff6:	30d7f963          	bgeu	a5,a3,ffffffffc0201308 <default_check+0x3e2>
    assert(alloc_page() == NULL);
ffffffffc0200ffa:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0200ffc:	00043c03          	ld	s8,0(s0)
ffffffffc0201000:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc0201004:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc0201008:	e400                	sd	s0,8(s0)
ffffffffc020100a:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc020100c:	000a5797          	auipc	a5,0xa5
ffffffffc0201010:	7407aa23          	sw	zero,1876(a5) # ffffffffc02a6760 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc0201014:	52b000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0201018:	2c051863          	bnez	a0,ffffffffc02012e8 <default_check+0x3c2>
    free_page(p0);
ffffffffc020101c:	4585                	li	a1,1
ffffffffc020101e:	8556                	mv	a0,s5
ffffffffc0201020:	55d000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    free_page(p1);
ffffffffc0201024:	4585                	li	a1,1
ffffffffc0201026:	854e                	mv	a0,s3
ffffffffc0201028:	555000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    free_page(p2);
ffffffffc020102c:	4585                	li	a1,1
ffffffffc020102e:	8552                	mv	a0,s4
ffffffffc0201030:	54d000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    assert(nr_free == 3);
ffffffffc0201034:	4818                	lw	a4,16(s0)
ffffffffc0201036:	478d                	li	a5,3
ffffffffc0201038:	28f71863          	bne	a4,a5,ffffffffc02012c8 <default_check+0x3a2>
    assert((p0 = alloc_page()) != NULL);
ffffffffc020103c:	4505                	li	a0,1
ffffffffc020103e:	501000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0201042:	89aa                	mv	s3,a0
ffffffffc0201044:	26050263          	beqz	a0,ffffffffc02012a8 <default_check+0x382>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201048:	4505                	li	a0,1
ffffffffc020104a:	4f5000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc020104e:	8aaa                	mv	s5,a0
ffffffffc0201050:	3a050c63          	beqz	a0,ffffffffc0201408 <default_check+0x4e2>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201054:	4505                	li	a0,1
ffffffffc0201056:	4e9000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc020105a:	8a2a                	mv	s4,a0
ffffffffc020105c:	38050663          	beqz	a0,ffffffffc02013e8 <default_check+0x4c2>
    assert(alloc_page() == NULL);
ffffffffc0201060:	4505                	li	a0,1
ffffffffc0201062:	4dd000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0201066:	36051163          	bnez	a0,ffffffffc02013c8 <default_check+0x4a2>
    free_page(p0);
ffffffffc020106a:	4585                	li	a1,1
ffffffffc020106c:	854e                	mv	a0,s3
ffffffffc020106e:	50f000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    assert(!list_empty(&free_list));
ffffffffc0201072:	641c                	ld	a5,8(s0)
ffffffffc0201074:	20878a63          	beq	a5,s0,ffffffffc0201288 <default_check+0x362>
    assert((p = alloc_page()) == p0);
ffffffffc0201078:	4505                	li	a0,1
ffffffffc020107a:	4c5000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc020107e:	30a99563          	bne	s3,a0,ffffffffc0201388 <default_check+0x462>
    assert(alloc_page() == NULL);
ffffffffc0201082:	4505                	li	a0,1
ffffffffc0201084:	4bb000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0201088:	2e051063          	bnez	a0,ffffffffc0201368 <default_check+0x442>
    assert(nr_free == 0);
ffffffffc020108c:	481c                	lw	a5,16(s0)
ffffffffc020108e:	2a079d63          	bnez	a5,ffffffffc0201348 <default_check+0x422>
    free_page(p);
ffffffffc0201092:	854e                	mv	a0,s3
ffffffffc0201094:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc0201096:	01843023          	sd	s8,0(s0)
ffffffffc020109a:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc020109e:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc02010a2:	4db000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    free_page(p1);
ffffffffc02010a6:	4585                	li	a1,1
ffffffffc02010a8:	8556                	mv	a0,s5
ffffffffc02010aa:	4d3000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    free_page(p2);
ffffffffc02010ae:	4585                	li	a1,1
ffffffffc02010b0:	8552                	mv	a0,s4
ffffffffc02010b2:	4cb000ef          	jal	ra,ffffffffc0201d7c <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc02010b6:	4515                	li	a0,5
ffffffffc02010b8:	487000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc02010bc:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc02010be:	26050563          	beqz	a0,ffffffffc0201328 <default_check+0x402>
ffffffffc02010c2:	651c                	ld	a5,8(a0)
ffffffffc02010c4:	8385                	srli	a5,a5,0x1
ffffffffc02010c6:	8b85                	andi	a5,a5,1
    assert(!PageProperty(p0));
ffffffffc02010c8:	54079063          	bnez	a5,ffffffffc0201608 <default_check+0x6e2>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc02010cc:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc02010ce:	00043b03          	ld	s6,0(s0)
ffffffffc02010d2:	00843a83          	ld	s5,8(s0)
ffffffffc02010d6:	e000                	sd	s0,0(s0)
ffffffffc02010d8:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc02010da:	465000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc02010de:	50051563          	bnez	a0,ffffffffc02015e8 <default_check+0x6c2>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc02010e2:	08098a13          	addi	s4,s3,128
ffffffffc02010e6:	8552                	mv	a0,s4
ffffffffc02010e8:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc02010ea:	01042b83          	lw	s7,16(s0)
    nr_free = 0;
ffffffffc02010ee:	000a5797          	auipc	a5,0xa5
ffffffffc02010f2:	6607a923          	sw	zero,1650(a5) # ffffffffc02a6760 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc02010f6:	487000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc02010fa:	4511                	li	a0,4
ffffffffc02010fc:	443000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0201100:	4c051463          	bnez	a0,ffffffffc02015c8 <default_check+0x6a2>
ffffffffc0201104:	0889b783          	ld	a5,136(s3)
ffffffffc0201108:	8385                	srli	a5,a5,0x1
ffffffffc020110a:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc020110c:	48078e63          	beqz	a5,ffffffffc02015a8 <default_check+0x682>
ffffffffc0201110:	0909a703          	lw	a4,144(s3)
ffffffffc0201114:	478d                	li	a5,3
ffffffffc0201116:	48f71963          	bne	a4,a5,ffffffffc02015a8 <default_check+0x682>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc020111a:	450d                	li	a0,3
ffffffffc020111c:	423000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0201120:	8c2a                	mv	s8,a0
ffffffffc0201122:	46050363          	beqz	a0,ffffffffc0201588 <default_check+0x662>
    assert(alloc_page() == NULL);
ffffffffc0201126:	4505                	li	a0,1
ffffffffc0201128:	417000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc020112c:	42051e63          	bnez	a0,ffffffffc0201568 <default_check+0x642>
    assert(p0 + 2 == p1);
ffffffffc0201130:	418a1c63          	bne	s4,s8,ffffffffc0201548 <default_check+0x622>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc0201134:	4585                	li	a1,1
ffffffffc0201136:	854e                	mv	a0,s3
ffffffffc0201138:	445000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    free_pages(p1, 3);
ffffffffc020113c:	458d                	li	a1,3
ffffffffc020113e:	8552                	mv	a0,s4
ffffffffc0201140:	43d000ef          	jal	ra,ffffffffc0201d7c <free_pages>
ffffffffc0201144:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc0201148:	04098c13          	addi	s8,s3,64
ffffffffc020114c:	8385                	srli	a5,a5,0x1
ffffffffc020114e:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201150:	3c078c63          	beqz	a5,ffffffffc0201528 <default_check+0x602>
ffffffffc0201154:	0109a703          	lw	a4,16(s3)
ffffffffc0201158:	4785                	li	a5,1
ffffffffc020115a:	3cf71763          	bne	a4,a5,ffffffffc0201528 <default_check+0x602>
ffffffffc020115e:	008a3783          	ld	a5,8(s4)
ffffffffc0201162:	8385                	srli	a5,a5,0x1
ffffffffc0201164:	8b85                	andi	a5,a5,1
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201166:	3a078163          	beqz	a5,ffffffffc0201508 <default_check+0x5e2>
ffffffffc020116a:	010a2703          	lw	a4,16(s4)
ffffffffc020116e:	478d                	li	a5,3
ffffffffc0201170:	38f71c63          	bne	a4,a5,ffffffffc0201508 <default_check+0x5e2>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201174:	4505                	li	a0,1
ffffffffc0201176:	3c9000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc020117a:	36a99763          	bne	s3,a0,ffffffffc02014e8 <default_check+0x5c2>
    free_page(p0);
ffffffffc020117e:	4585                	li	a1,1
ffffffffc0201180:	3fd000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0201184:	4509                	li	a0,2
ffffffffc0201186:	3b9000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc020118a:	32aa1f63          	bne	s4,a0,ffffffffc02014c8 <default_check+0x5a2>

    free_pages(p0, 2);
ffffffffc020118e:	4589                	li	a1,2
ffffffffc0201190:	3ed000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    free_page(p2);
ffffffffc0201194:	4585                	li	a1,1
ffffffffc0201196:	8562                	mv	a0,s8
ffffffffc0201198:	3e5000ef          	jal	ra,ffffffffc0201d7c <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc020119c:	4515                	li	a0,5
ffffffffc020119e:	3a1000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc02011a2:	89aa                	mv	s3,a0
ffffffffc02011a4:	48050263          	beqz	a0,ffffffffc0201628 <default_check+0x702>
    assert(alloc_page() == NULL);
ffffffffc02011a8:	4505                	li	a0,1
ffffffffc02011aa:	395000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc02011ae:	2c051d63          	bnez	a0,ffffffffc0201488 <default_check+0x562>

    assert(nr_free == 0);
ffffffffc02011b2:	481c                	lw	a5,16(s0)
ffffffffc02011b4:	2a079a63          	bnez	a5,ffffffffc0201468 <default_check+0x542>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc02011b8:	4595                	li	a1,5
ffffffffc02011ba:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc02011bc:	01742823          	sw	s7,16(s0)
    free_list = free_list_store;
ffffffffc02011c0:	01643023          	sd	s6,0(s0)
ffffffffc02011c4:	01543423          	sd	s5,8(s0)
    free_pages(p0, 5);
ffffffffc02011c8:	3b5000ef          	jal	ra,ffffffffc0201d7c <free_pages>
    return listelm->next;
ffffffffc02011cc:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc02011ce:	00878963          	beq	a5,s0,ffffffffc02011e0 <default_check+0x2ba>
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
ffffffffc02011d2:	ff87a703          	lw	a4,-8(a5)
ffffffffc02011d6:	679c                	ld	a5,8(a5)
ffffffffc02011d8:	397d                	addiw	s2,s2,-1
ffffffffc02011da:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc02011dc:	fe879be3          	bne	a5,s0,ffffffffc02011d2 <default_check+0x2ac>
    }
    assert(count == 0);
ffffffffc02011e0:	26091463          	bnez	s2,ffffffffc0201448 <default_check+0x522>
    assert(total == 0);
ffffffffc02011e4:	46049263          	bnez	s1,ffffffffc0201648 <default_check+0x722>
}
ffffffffc02011e8:	60a6                	ld	ra,72(sp)
ffffffffc02011ea:	6406                	ld	s0,64(sp)
ffffffffc02011ec:	74e2                	ld	s1,56(sp)
ffffffffc02011ee:	7942                	ld	s2,48(sp)
ffffffffc02011f0:	79a2                	ld	s3,40(sp)
ffffffffc02011f2:	7a02                	ld	s4,32(sp)
ffffffffc02011f4:	6ae2                	ld	s5,24(sp)
ffffffffc02011f6:	6b42                	ld	s6,16(sp)
ffffffffc02011f8:	6ba2                	ld	s7,8(sp)
ffffffffc02011fa:	6c02                	ld	s8,0(sp)
ffffffffc02011fc:	6161                	addi	sp,sp,80
ffffffffc02011fe:	8082                	ret
    while ((le = list_next(le)) != &free_list)
ffffffffc0201200:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc0201202:	4481                	li	s1,0
ffffffffc0201204:	4901                	li	s2,0
ffffffffc0201206:	b38d                	j	ffffffffc0200f68 <default_check+0x42>
        assert(PageProperty(p));
ffffffffc0201208:	00005697          	auipc	a3,0x5
ffffffffc020120c:	ee068693          	addi	a3,a3,-288 # ffffffffc02060e8 <commands+0x738>
ffffffffc0201210:	00005617          	auipc	a2,0x5
ffffffffc0201214:	ee860613          	addi	a2,a2,-280 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201218:	0c600593          	li	a1,198
ffffffffc020121c:	00005517          	auipc	a0,0x5
ffffffffc0201220:	ef450513          	addi	a0,a0,-268 # ffffffffc0206110 <commands+0x760>
ffffffffc0201224:	a2aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0201228:	00005697          	auipc	a3,0x5
ffffffffc020122c:	f8068693          	addi	a3,a3,-128 # ffffffffc02061a8 <commands+0x7f8>
ffffffffc0201230:	00005617          	auipc	a2,0x5
ffffffffc0201234:	ec860613          	addi	a2,a2,-312 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201238:	09100593          	li	a1,145
ffffffffc020123c:	00005517          	auipc	a0,0x5
ffffffffc0201240:	ed450513          	addi	a0,a0,-300 # ffffffffc0206110 <commands+0x760>
ffffffffc0201244:	a0aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0201248:	00005697          	auipc	a3,0x5
ffffffffc020124c:	f8868693          	addi	a3,a3,-120 # ffffffffc02061d0 <commands+0x820>
ffffffffc0201250:	00005617          	auipc	a2,0x5
ffffffffc0201254:	ea860613          	addi	a2,a2,-344 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201258:	09200593          	li	a1,146
ffffffffc020125c:	00005517          	auipc	a0,0x5
ffffffffc0201260:	eb450513          	addi	a0,a0,-332 # ffffffffc0206110 <commands+0x760>
ffffffffc0201264:	9eaff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0201268:	00005697          	auipc	a3,0x5
ffffffffc020126c:	fa868693          	addi	a3,a3,-88 # ffffffffc0206210 <commands+0x860>
ffffffffc0201270:	00005617          	auipc	a2,0x5
ffffffffc0201274:	e8860613          	addi	a2,a2,-376 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201278:	09400593          	li	a1,148
ffffffffc020127c:	00005517          	auipc	a0,0x5
ffffffffc0201280:	e9450513          	addi	a0,a0,-364 # ffffffffc0206110 <commands+0x760>
ffffffffc0201284:	9caff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!list_empty(&free_list));
ffffffffc0201288:	00005697          	auipc	a3,0x5
ffffffffc020128c:	01068693          	addi	a3,a3,16 # ffffffffc0206298 <commands+0x8e8>
ffffffffc0201290:	00005617          	auipc	a2,0x5
ffffffffc0201294:	e6860613          	addi	a2,a2,-408 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201298:	0ad00593          	li	a1,173
ffffffffc020129c:	00005517          	auipc	a0,0x5
ffffffffc02012a0:	e7450513          	addi	a0,a0,-396 # ffffffffc0206110 <commands+0x760>
ffffffffc02012a4:	9aaff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02012a8:	00005697          	auipc	a3,0x5
ffffffffc02012ac:	ea068693          	addi	a3,a3,-352 # ffffffffc0206148 <commands+0x798>
ffffffffc02012b0:	00005617          	auipc	a2,0x5
ffffffffc02012b4:	e4860613          	addi	a2,a2,-440 # ffffffffc02060f8 <commands+0x748>
ffffffffc02012b8:	0a600593          	li	a1,166
ffffffffc02012bc:	00005517          	auipc	a0,0x5
ffffffffc02012c0:	e5450513          	addi	a0,a0,-428 # ffffffffc0206110 <commands+0x760>
ffffffffc02012c4:	98aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 3);
ffffffffc02012c8:	00005697          	auipc	a3,0x5
ffffffffc02012cc:	fc068693          	addi	a3,a3,-64 # ffffffffc0206288 <commands+0x8d8>
ffffffffc02012d0:	00005617          	auipc	a2,0x5
ffffffffc02012d4:	e2860613          	addi	a2,a2,-472 # ffffffffc02060f8 <commands+0x748>
ffffffffc02012d8:	0a400593          	li	a1,164
ffffffffc02012dc:	00005517          	auipc	a0,0x5
ffffffffc02012e0:	e3450513          	addi	a0,a0,-460 # ffffffffc0206110 <commands+0x760>
ffffffffc02012e4:	96aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02012e8:	00005697          	auipc	a3,0x5
ffffffffc02012ec:	f8868693          	addi	a3,a3,-120 # ffffffffc0206270 <commands+0x8c0>
ffffffffc02012f0:	00005617          	auipc	a2,0x5
ffffffffc02012f4:	e0860613          	addi	a2,a2,-504 # ffffffffc02060f8 <commands+0x748>
ffffffffc02012f8:	09f00593          	li	a1,159
ffffffffc02012fc:	00005517          	auipc	a0,0x5
ffffffffc0201300:	e1450513          	addi	a0,a0,-492 # ffffffffc0206110 <commands+0x760>
ffffffffc0201304:	94aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0201308:	00005697          	auipc	a3,0x5
ffffffffc020130c:	f4868693          	addi	a3,a3,-184 # ffffffffc0206250 <commands+0x8a0>
ffffffffc0201310:	00005617          	auipc	a2,0x5
ffffffffc0201314:	de860613          	addi	a2,a2,-536 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201318:	09600593          	li	a1,150
ffffffffc020131c:	00005517          	auipc	a0,0x5
ffffffffc0201320:	df450513          	addi	a0,a0,-524 # ffffffffc0206110 <commands+0x760>
ffffffffc0201324:	92aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != NULL);
ffffffffc0201328:	00005697          	auipc	a3,0x5
ffffffffc020132c:	fb868693          	addi	a3,a3,-72 # ffffffffc02062e0 <commands+0x930>
ffffffffc0201330:	00005617          	auipc	a2,0x5
ffffffffc0201334:	dc860613          	addi	a2,a2,-568 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201338:	0ce00593          	li	a1,206
ffffffffc020133c:	00005517          	auipc	a0,0x5
ffffffffc0201340:	dd450513          	addi	a0,a0,-556 # ffffffffc0206110 <commands+0x760>
ffffffffc0201344:	90aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc0201348:	00005697          	auipc	a3,0x5
ffffffffc020134c:	f8868693          	addi	a3,a3,-120 # ffffffffc02062d0 <commands+0x920>
ffffffffc0201350:	00005617          	auipc	a2,0x5
ffffffffc0201354:	da860613          	addi	a2,a2,-600 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201358:	0b300593          	li	a1,179
ffffffffc020135c:	00005517          	auipc	a0,0x5
ffffffffc0201360:	db450513          	addi	a0,a0,-588 # ffffffffc0206110 <commands+0x760>
ffffffffc0201364:	8eaff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201368:	00005697          	auipc	a3,0x5
ffffffffc020136c:	f0868693          	addi	a3,a3,-248 # ffffffffc0206270 <commands+0x8c0>
ffffffffc0201370:	00005617          	auipc	a2,0x5
ffffffffc0201374:	d8860613          	addi	a2,a2,-632 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201378:	0b100593          	li	a1,177
ffffffffc020137c:	00005517          	auipc	a0,0x5
ffffffffc0201380:	d9450513          	addi	a0,a0,-620 # ffffffffc0206110 <commands+0x760>
ffffffffc0201384:	8caff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc0201388:	00005697          	auipc	a3,0x5
ffffffffc020138c:	f2868693          	addi	a3,a3,-216 # ffffffffc02062b0 <commands+0x900>
ffffffffc0201390:	00005617          	auipc	a2,0x5
ffffffffc0201394:	d6860613          	addi	a2,a2,-664 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201398:	0b000593          	li	a1,176
ffffffffc020139c:	00005517          	auipc	a0,0x5
ffffffffc02013a0:	d7450513          	addi	a0,a0,-652 # ffffffffc0206110 <commands+0x760>
ffffffffc02013a4:	8aaff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc02013a8:	00005697          	auipc	a3,0x5
ffffffffc02013ac:	da068693          	addi	a3,a3,-608 # ffffffffc0206148 <commands+0x798>
ffffffffc02013b0:	00005617          	auipc	a2,0x5
ffffffffc02013b4:	d4860613          	addi	a2,a2,-696 # ffffffffc02060f8 <commands+0x748>
ffffffffc02013b8:	08d00593          	li	a1,141
ffffffffc02013bc:	00005517          	auipc	a0,0x5
ffffffffc02013c0:	d5450513          	addi	a0,a0,-684 # ffffffffc0206110 <commands+0x760>
ffffffffc02013c4:	88aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02013c8:	00005697          	auipc	a3,0x5
ffffffffc02013cc:	ea868693          	addi	a3,a3,-344 # ffffffffc0206270 <commands+0x8c0>
ffffffffc02013d0:	00005617          	auipc	a2,0x5
ffffffffc02013d4:	d2860613          	addi	a2,a2,-728 # ffffffffc02060f8 <commands+0x748>
ffffffffc02013d8:	0aa00593          	li	a1,170
ffffffffc02013dc:	00005517          	auipc	a0,0x5
ffffffffc02013e0:	d3450513          	addi	a0,a0,-716 # ffffffffc0206110 <commands+0x760>
ffffffffc02013e4:	86aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc02013e8:	00005697          	auipc	a3,0x5
ffffffffc02013ec:	da068693          	addi	a3,a3,-608 # ffffffffc0206188 <commands+0x7d8>
ffffffffc02013f0:	00005617          	auipc	a2,0x5
ffffffffc02013f4:	d0860613          	addi	a2,a2,-760 # ffffffffc02060f8 <commands+0x748>
ffffffffc02013f8:	0a800593          	li	a1,168
ffffffffc02013fc:	00005517          	auipc	a0,0x5
ffffffffc0201400:	d1450513          	addi	a0,a0,-748 # ffffffffc0206110 <commands+0x760>
ffffffffc0201404:	84aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201408:	00005697          	auipc	a3,0x5
ffffffffc020140c:	d6068693          	addi	a3,a3,-672 # ffffffffc0206168 <commands+0x7b8>
ffffffffc0201410:	00005617          	auipc	a2,0x5
ffffffffc0201414:	ce860613          	addi	a2,a2,-792 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201418:	0a700593          	li	a1,167
ffffffffc020141c:	00005517          	auipc	a0,0x5
ffffffffc0201420:	cf450513          	addi	a0,a0,-780 # ffffffffc0206110 <commands+0x760>
ffffffffc0201424:	82aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201428:	00005697          	auipc	a3,0x5
ffffffffc020142c:	d6068693          	addi	a3,a3,-672 # ffffffffc0206188 <commands+0x7d8>
ffffffffc0201430:	00005617          	auipc	a2,0x5
ffffffffc0201434:	cc860613          	addi	a2,a2,-824 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201438:	08f00593          	li	a1,143
ffffffffc020143c:	00005517          	auipc	a0,0x5
ffffffffc0201440:	cd450513          	addi	a0,a0,-812 # ffffffffc0206110 <commands+0x760>
ffffffffc0201444:	80aff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(count == 0);
ffffffffc0201448:	00005697          	auipc	a3,0x5
ffffffffc020144c:	fe868693          	addi	a3,a3,-24 # ffffffffc0206430 <commands+0xa80>
ffffffffc0201450:	00005617          	auipc	a2,0x5
ffffffffc0201454:	ca860613          	addi	a2,a2,-856 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201458:	0fc00593          	li	a1,252
ffffffffc020145c:	00005517          	auipc	a0,0x5
ffffffffc0201460:	cb450513          	addi	a0,a0,-844 # ffffffffc0206110 <commands+0x760>
ffffffffc0201464:	febfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc0201468:	00005697          	auipc	a3,0x5
ffffffffc020146c:	e6868693          	addi	a3,a3,-408 # ffffffffc02062d0 <commands+0x920>
ffffffffc0201470:	00005617          	auipc	a2,0x5
ffffffffc0201474:	c8860613          	addi	a2,a2,-888 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201478:	0f000593          	li	a1,240
ffffffffc020147c:	00005517          	auipc	a0,0x5
ffffffffc0201480:	c9450513          	addi	a0,a0,-876 # ffffffffc0206110 <commands+0x760>
ffffffffc0201484:	fcbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201488:	00005697          	auipc	a3,0x5
ffffffffc020148c:	de868693          	addi	a3,a3,-536 # ffffffffc0206270 <commands+0x8c0>
ffffffffc0201490:	00005617          	auipc	a2,0x5
ffffffffc0201494:	c6860613          	addi	a2,a2,-920 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201498:	0ee00593          	li	a1,238
ffffffffc020149c:	00005517          	auipc	a0,0x5
ffffffffc02014a0:	c7450513          	addi	a0,a0,-908 # ffffffffc0206110 <commands+0x760>
ffffffffc02014a4:	fabfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc02014a8:	00005697          	auipc	a3,0x5
ffffffffc02014ac:	d8868693          	addi	a3,a3,-632 # ffffffffc0206230 <commands+0x880>
ffffffffc02014b0:	00005617          	auipc	a2,0x5
ffffffffc02014b4:	c4860613          	addi	a2,a2,-952 # ffffffffc02060f8 <commands+0x748>
ffffffffc02014b8:	09500593          	li	a1,149
ffffffffc02014bc:	00005517          	auipc	a0,0x5
ffffffffc02014c0:	c5450513          	addi	a0,a0,-940 # ffffffffc0206110 <commands+0x760>
ffffffffc02014c4:	f8bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc02014c8:	00005697          	auipc	a3,0x5
ffffffffc02014cc:	f2868693          	addi	a3,a3,-216 # ffffffffc02063f0 <commands+0xa40>
ffffffffc02014d0:	00005617          	auipc	a2,0x5
ffffffffc02014d4:	c2860613          	addi	a2,a2,-984 # ffffffffc02060f8 <commands+0x748>
ffffffffc02014d8:	0e800593          	li	a1,232
ffffffffc02014dc:	00005517          	auipc	a0,0x5
ffffffffc02014e0:	c3450513          	addi	a0,a0,-972 # ffffffffc0206110 <commands+0x760>
ffffffffc02014e4:	f6bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc02014e8:	00005697          	auipc	a3,0x5
ffffffffc02014ec:	ee868693          	addi	a3,a3,-280 # ffffffffc02063d0 <commands+0xa20>
ffffffffc02014f0:	00005617          	auipc	a2,0x5
ffffffffc02014f4:	c0860613          	addi	a2,a2,-1016 # ffffffffc02060f8 <commands+0x748>
ffffffffc02014f8:	0e600593          	li	a1,230
ffffffffc02014fc:	00005517          	auipc	a0,0x5
ffffffffc0201500:	c1450513          	addi	a0,a0,-1004 # ffffffffc0206110 <commands+0x760>
ffffffffc0201504:	f4bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201508:	00005697          	auipc	a3,0x5
ffffffffc020150c:	ea068693          	addi	a3,a3,-352 # ffffffffc02063a8 <commands+0x9f8>
ffffffffc0201510:	00005617          	auipc	a2,0x5
ffffffffc0201514:	be860613          	addi	a2,a2,-1048 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201518:	0e400593          	li	a1,228
ffffffffc020151c:	00005517          	auipc	a0,0x5
ffffffffc0201520:	bf450513          	addi	a0,a0,-1036 # ffffffffc0206110 <commands+0x760>
ffffffffc0201524:	f2bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201528:	00005697          	auipc	a3,0x5
ffffffffc020152c:	e5868693          	addi	a3,a3,-424 # ffffffffc0206380 <commands+0x9d0>
ffffffffc0201530:	00005617          	auipc	a2,0x5
ffffffffc0201534:	bc860613          	addi	a2,a2,-1080 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201538:	0e300593          	li	a1,227
ffffffffc020153c:	00005517          	auipc	a0,0x5
ffffffffc0201540:	bd450513          	addi	a0,a0,-1068 # ffffffffc0206110 <commands+0x760>
ffffffffc0201544:	f0bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 + 2 == p1);
ffffffffc0201548:	00005697          	auipc	a3,0x5
ffffffffc020154c:	e2868693          	addi	a3,a3,-472 # ffffffffc0206370 <commands+0x9c0>
ffffffffc0201550:	00005617          	auipc	a2,0x5
ffffffffc0201554:	ba860613          	addi	a2,a2,-1112 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201558:	0de00593          	li	a1,222
ffffffffc020155c:	00005517          	auipc	a0,0x5
ffffffffc0201560:	bb450513          	addi	a0,a0,-1100 # ffffffffc0206110 <commands+0x760>
ffffffffc0201564:	eebfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201568:	00005697          	auipc	a3,0x5
ffffffffc020156c:	d0868693          	addi	a3,a3,-760 # ffffffffc0206270 <commands+0x8c0>
ffffffffc0201570:	00005617          	auipc	a2,0x5
ffffffffc0201574:	b8860613          	addi	a2,a2,-1144 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201578:	0dd00593          	li	a1,221
ffffffffc020157c:	00005517          	auipc	a0,0x5
ffffffffc0201580:	b9450513          	addi	a0,a0,-1132 # ffffffffc0206110 <commands+0x760>
ffffffffc0201584:	ecbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0201588:	00005697          	auipc	a3,0x5
ffffffffc020158c:	dc868693          	addi	a3,a3,-568 # ffffffffc0206350 <commands+0x9a0>
ffffffffc0201590:	00005617          	auipc	a2,0x5
ffffffffc0201594:	b6860613          	addi	a2,a2,-1176 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201598:	0dc00593          	li	a1,220
ffffffffc020159c:	00005517          	auipc	a0,0x5
ffffffffc02015a0:	b7450513          	addi	a0,a0,-1164 # ffffffffc0206110 <commands+0x760>
ffffffffc02015a4:	eabfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc02015a8:	00005697          	auipc	a3,0x5
ffffffffc02015ac:	d7868693          	addi	a3,a3,-648 # ffffffffc0206320 <commands+0x970>
ffffffffc02015b0:	00005617          	auipc	a2,0x5
ffffffffc02015b4:	b4860613          	addi	a2,a2,-1208 # ffffffffc02060f8 <commands+0x748>
ffffffffc02015b8:	0db00593          	li	a1,219
ffffffffc02015bc:	00005517          	auipc	a0,0x5
ffffffffc02015c0:	b5450513          	addi	a0,a0,-1196 # ffffffffc0206110 <commands+0x760>
ffffffffc02015c4:	e8bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc02015c8:	00005697          	auipc	a3,0x5
ffffffffc02015cc:	d4068693          	addi	a3,a3,-704 # ffffffffc0206308 <commands+0x958>
ffffffffc02015d0:	00005617          	auipc	a2,0x5
ffffffffc02015d4:	b2860613          	addi	a2,a2,-1240 # ffffffffc02060f8 <commands+0x748>
ffffffffc02015d8:	0da00593          	li	a1,218
ffffffffc02015dc:	00005517          	auipc	a0,0x5
ffffffffc02015e0:	b3450513          	addi	a0,a0,-1228 # ffffffffc0206110 <commands+0x760>
ffffffffc02015e4:	e6bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc02015e8:	00005697          	auipc	a3,0x5
ffffffffc02015ec:	c8868693          	addi	a3,a3,-888 # ffffffffc0206270 <commands+0x8c0>
ffffffffc02015f0:	00005617          	auipc	a2,0x5
ffffffffc02015f4:	b0860613          	addi	a2,a2,-1272 # ffffffffc02060f8 <commands+0x748>
ffffffffc02015f8:	0d400593          	li	a1,212
ffffffffc02015fc:	00005517          	auipc	a0,0x5
ffffffffc0201600:	b1450513          	addi	a0,a0,-1260 # ffffffffc0206110 <commands+0x760>
ffffffffc0201604:	e4bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!PageProperty(p0));
ffffffffc0201608:	00005697          	auipc	a3,0x5
ffffffffc020160c:	ce868693          	addi	a3,a3,-792 # ffffffffc02062f0 <commands+0x940>
ffffffffc0201610:	00005617          	auipc	a2,0x5
ffffffffc0201614:	ae860613          	addi	a2,a2,-1304 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201618:	0cf00593          	li	a1,207
ffffffffc020161c:	00005517          	auipc	a0,0x5
ffffffffc0201620:	af450513          	addi	a0,a0,-1292 # ffffffffc0206110 <commands+0x760>
ffffffffc0201624:	e2bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0201628:	00005697          	auipc	a3,0x5
ffffffffc020162c:	de868693          	addi	a3,a3,-536 # ffffffffc0206410 <commands+0xa60>
ffffffffc0201630:	00005617          	auipc	a2,0x5
ffffffffc0201634:	ac860613          	addi	a2,a2,-1336 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201638:	0ed00593          	li	a1,237
ffffffffc020163c:	00005517          	auipc	a0,0x5
ffffffffc0201640:	ad450513          	addi	a0,a0,-1324 # ffffffffc0206110 <commands+0x760>
ffffffffc0201644:	e0bfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == 0);
ffffffffc0201648:	00005697          	auipc	a3,0x5
ffffffffc020164c:	df868693          	addi	a3,a3,-520 # ffffffffc0206440 <commands+0xa90>
ffffffffc0201650:	00005617          	auipc	a2,0x5
ffffffffc0201654:	aa860613          	addi	a2,a2,-1368 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201658:	0fd00593          	li	a1,253
ffffffffc020165c:	00005517          	auipc	a0,0x5
ffffffffc0201660:	ab450513          	addi	a0,a0,-1356 # ffffffffc0206110 <commands+0x760>
ffffffffc0201664:	debfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == nr_free_pages());
ffffffffc0201668:	00005697          	auipc	a3,0x5
ffffffffc020166c:	ac068693          	addi	a3,a3,-1344 # ffffffffc0206128 <commands+0x778>
ffffffffc0201670:	00005617          	auipc	a2,0x5
ffffffffc0201674:	a8860613          	addi	a2,a2,-1400 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201678:	0c900593          	li	a1,201
ffffffffc020167c:	00005517          	auipc	a0,0x5
ffffffffc0201680:	a9450513          	addi	a0,a0,-1388 # ffffffffc0206110 <commands+0x760>
ffffffffc0201684:	dcbfe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201688:	00005697          	auipc	a3,0x5
ffffffffc020168c:	ae068693          	addi	a3,a3,-1312 # ffffffffc0206168 <commands+0x7b8>
ffffffffc0201690:	00005617          	auipc	a2,0x5
ffffffffc0201694:	a6860613          	addi	a2,a2,-1432 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201698:	08e00593          	li	a1,142
ffffffffc020169c:	00005517          	auipc	a0,0x5
ffffffffc02016a0:	a7450513          	addi	a0,a0,-1420 # ffffffffc0206110 <commands+0x760>
ffffffffc02016a4:	dabfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02016a8 <default_free_pages>:
{
ffffffffc02016a8:	1141                	addi	sp,sp,-16
ffffffffc02016aa:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc02016ac:	10058363          	beqz	a1,ffffffffc02017b2 <default_free_pages+0x10a>
    for (; p != base + n; p++)
ffffffffc02016b0:	00659693          	slli	a3,a1,0x6
ffffffffc02016b4:	96aa                	add	a3,a3,a0
ffffffffc02016b6:	87aa                	mv	a5,a0
ffffffffc02016b8:	02d50063          	beq	a0,a3,ffffffffc02016d8 <default_free_pages+0x30>
ffffffffc02016bc:	6798                	ld	a4,8(a5)
ffffffffc02016be:	8b05                	andi	a4,a4,1
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc02016c0:	eb69                	bnez	a4,ffffffffc0201792 <default_free_pages+0xea>
ffffffffc02016c2:	6798                	ld	a4,8(a5)
ffffffffc02016c4:	8b09                	andi	a4,a4,2
ffffffffc02016c6:	e771                	bnez	a4,ffffffffc0201792 <default_free_pages+0xea>
        p->flags = 0;
ffffffffc02016c8:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc02016cc:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p++)
ffffffffc02016d0:	04078793          	addi	a5,a5,64
ffffffffc02016d4:	fed794e3          	bne	a5,a3,ffffffffc02016bc <default_free_pages+0x14>
    base->property = n;
ffffffffc02016d8:	2581                	sext.w	a1,a1
ffffffffc02016da:	c90c                	sw	a1,16(a0)
    SetPageProperty(base);
ffffffffc02016dc:	00850893          	addi	a7,a0,8
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02016e0:	4789                	li	a5,2
ffffffffc02016e2:	40f8b02f          	amoor.d	zero,a5,(a7)
    nr_free += n;
ffffffffc02016e6:	000a5717          	auipc	a4,0xa5
ffffffffc02016ea:	06a70713          	addi	a4,a4,106 # ffffffffc02a6750 <free_area>
ffffffffc02016ee:	4b10                	lw	a2,16(a4)
    list_entry_t *le = &free_list;
ffffffffc02016f0:	86ba                	mv	a3,a4
ffffffffc02016f2:	87ba                	mv	a5,a4
    nr_free += n;
ffffffffc02016f4:	9db1                	addw	a1,a1,a2
ffffffffc02016f6:	cb0c                	sw	a1,16(a4)
    while ((le = list_next(le)) != &free_list && le2page(le, page_link) < base)
ffffffffc02016f8:	a029                	j	ffffffffc0201702 <default_free_pages+0x5a>
ffffffffc02016fa:	fe878713          	addi	a4,a5,-24
ffffffffc02016fe:	00a77563          	bgeu	a4,a0,ffffffffc0201708 <default_free_pages+0x60>
ffffffffc0201702:	679c                	ld	a5,8(a5)
ffffffffc0201704:	fed79be3          	bne	a5,a3,ffffffffc02016fa <default_free_pages+0x52>
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201708:	6398                	ld	a4,0(a5)
    list_add_before(le, &(base->page_link));
ffffffffc020170a:	01850613          	addi	a2,a0,24
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc020170e:	e390                	sd	a2,0(a5)
ffffffffc0201710:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc0201712:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201714:	ed18                	sd	a4,24(a0)
    if (le != &free_list)
ffffffffc0201716:	00d70d63          	beq	a4,a3,ffffffffc0201730 <default_free_pages+0x88>
        if (p + p->property == base)
ffffffffc020171a:	ff872803          	lw	a6,-8(a4)
        p = le2page(le, page_link);
ffffffffc020171e:	fe870593          	addi	a1,a4,-24
        if (p + p->property == base)
ffffffffc0201722:	02081313          	slli	t1,a6,0x20
ffffffffc0201726:	01a35613          	srli	a2,t1,0x1a
ffffffffc020172a:	962e                	add	a2,a2,a1
ffffffffc020172c:	04c50163          	beq	a0,a2,ffffffffc020176e <default_free_pages+0xc6>
    if (le != &free_list)
ffffffffc0201730:	00d78c63          	beq	a5,a3,ffffffffc0201748 <default_free_pages+0xa0>
        if (base + base->property == p)
ffffffffc0201734:	4910                	lw	a2,16(a0)
        p = le2page(le, page_link);
ffffffffc0201736:	fe878693          	addi	a3,a5,-24
        if (base + base->property == p)
ffffffffc020173a:	02061593          	slli	a1,a2,0x20
ffffffffc020173e:	01a5d713          	srli	a4,a1,0x1a
ffffffffc0201742:	972a                	add	a4,a4,a0
ffffffffc0201744:	00e68563          	beq	a3,a4,ffffffffc020174e <default_free_pages+0xa6>
}
ffffffffc0201748:	60a2                	ld	ra,8(sp)
ffffffffc020174a:	0141                	addi	sp,sp,16
ffffffffc020174c:	8082                	ret
            base->property += p->property;
ffffffffc020174e:	ff87a703          	lw	a4,-8(a5)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0201752:	ff078693          	addi	a3,a5,-16
ffffffffc0201756:	9e39                	addw	a2,a2,a4
ffffffffc0201758:	c910                	sw	a2,16(a0)
ffffffffc020175a:	5775                	li	a4,-3
ffffffffc020175c:	60e6b02f          	amoand.d	zero,a4,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201760:	6398                	ld	a4,0(a5)
ffffffffc0201762:	679c                	ld	a5,8(a5)
}
ffffffffc0201764:	60a2                	ld	ra,8(sp)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc0201766:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0201768:	e398                	sd	a4,0(a5)
ffffffffc020176a:	0141                	addi	sp,sp,16
ffffffffc020176c:	8082                	ret
            p->property += base->property;
ffffffffc020176e:	491c                	lw	a5,16(a0)
ffffffffc0201770:	0107883b          	addw	a6,a5,a6
ffffffffc0201774:	ff072c23          	sw	a6,-8(a4)
ffffffffc0201778:	57f5                	li	a5,-3
ffffffffc020177a:	60f8b02f          	amoand.d	zero,a5,(a7)
    __list_del(listelm->prev, listelm->next);
ffffffffc020177e:	01853803          	ld	a6,24(a0)
ffffffffc0201782:	7110                	ld	a2,32(a0)
            base = p;
ffffffffc0201784:	852e                	mv	a0,a1
    prev->next = next;
ffffffffc0201786:	00c83423          	sd	a2,8(a6)
    return listelm->next;
ffffffffc020178a:	671c                	ld	a5,8(a4)
    next->prev = prev;
ffffffffc020178c:	01063023          	sd	a6,0(a2)
ffffffffc0201790:	b745                	j	ffffffffc0201730 <default_free_pages+0x88>
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201792:	00005697          	auipc	a3,0x5
ffffffffc0201796:	cc668693          	addi	a3,a3,-826 # ffffffffc0206458 <commands+0xaa8>
ffffffffc020179a:	00005617          	auipc	a2,0x5
ffffffffc020179e:	95e60613          	addi	a2,a2,-1698 # ffffffffc02060f8 <commands+0x748>
ffffffffc02017a2:	05900593          	li	a1,89
ffffffffc02017a6:	00005517          	auipc	a0,0x5
ffffffffc02017aa:	96a50513          	addi	a0,a0,-1686 # ffffffffc0206110 <commands+0x760>
ffffffffc02017ae:	ca1fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc02017b2:	00005697          	auipc	a3,0x5
ffffffffc02017b6:	c9e68693          	addi	a3,a3,-866 # ffffffffc0206450 <commands+0xaa0>
ffffffffc02017ba:	00005617          	auipc	a2,0x5
ffffffffc02017be:	93e60613          	addi	a2,a2,-1730 # ffffffffc02060f8 <commands+0x748>
ffffffffc02017c2:	05500593          	li	a1,85
ffffffffc02017c6:	00005517          	auipc	a0,0x5
ffffffffc02017ca:	94a50513          	addi	a0,a0,-1718 # ffffffffc0206110 <commands+0x760>
ffffffffc02017ce:	c81fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02017d2 <default_alloc_pages>:
    assert(n > 0);
ffffffffc02017d2:	c941                	beqz	a0,ffffffffc0201862 <default_alloc_pages+0x90>
    if (n > nr_free)
ffffffffc02017d4:	000a5597          	auipc	a1,0xa5
ffffffffc02017d8:	f7c58593          	addi	a1,a1,-132 # ffffffffc02a6750 <free_area>
ffffffffc02017dc:	0105a803          	lw	a6,16(a1)
ffffffffc02017e0:	872a                	mv	a4,a0
ffffffffc02017e2:	02081793          	slli	a5,a6,0x20
ffffffffc02017e6:	9381                	srli	a5,a5,0x20
ffffffffc02017e8:	00a7ee63          	bltu	a5,a0,ffffffffc0201804 <default_alloc_pages+0x32>
    list_entry_t *le = &free_list;
ffffffffc02017ec:	87ae                	mv	a5,a1
ffffffffc02017ee:	a801                	j	ffffffffc02017fe <default_alloc_pages+0x2c>
        if (p->property >= n)
ffffffffc02017f0:	ff87a683          	lw	a3,-8(a5)
ffffffffc02017f4:	02069613          	slli	a2,a3,0x20
ffffffffc02017f8:	9201                	srli	a2,a2,0x20
ffffffffc02017fa:	00e67763          	bgeu	a2,a4,ffffffffc0201808 <default_alloc_pages+0x36>
    return listelm->next;
ffffffffc02017fe:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list)
ffffffffc0201800:	feb798e3          	bne	a5,a1,ffffffffc02017f0 <default_alloc_pages+0x1e>
        return NULL;
ffffffffc0201804:	4501                	li	a0,0
}
ffffffffc0201806:	8082                	ret
    return listelm->prev;
ffffffffc0201808:	0007b883          	ld	a7,0(a5)
    __list_del(listelm->prev, listelm->next);
ffffffffc020180c:	0087b303          	ld	t1,8(a5)
        struct Page *p = le2page(le, page_link);
ffffffffc0201810:	fe878513          	addi	a0,a5,-24
            rest->property = page->property - n;
ffffffffc0201814:	00070e1b          	sext.w	t3,a4
    prev->next = next;
ffffffffc0201818:	0068b423          	sd	t1,8(a7)
    next->prev = prev;
ffffffffc020181c:	01133023          	sd	a7,0(t1)
        if (page->property > n)
ffffffffc0201820:	02c77863          	bgeu	a4,a2,ffffffffc0201850 <default_alloc_pages+0x7e>
            struct Page *rest = page + n;
ffffffffc0201824:	071a                	slli	a4,a4,0x6
ffffffffc0201826:	972a                	add	a4,a4,a0
            rest->property = page->property - n;
ffffffffc0201828:	41c686bb          	subw	a3,a3,t3
ffffffffc020182c:	cb14                	sw	a3,16(a4)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc020182e:	00870613          	addi	a2,a4,8
ffffffffc0201832:	4689                	li	a3,2
ffffffffc0201834:	40d6302f          	amoor.d	zero,a3,(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc0201838:	0088b683          	ld	a3,8(a7)
            list_add(prev, &(rest->page_link));
ffffffffc020183c:	01870613          	addi	a2,a4,24
        nr_free -= n;
ffffffffc0201840:	0105a803          	lw	a6,16(a1)
    prev->next = next->prev = elm;
ffffffffc0201844:	e290                	sd	a2,0(a3)
ffffffffc0201846:	00c8b423          	sd	a2,8(a7)
    elm->next = next;
ffffffffc020184a:	f314                	sd	a3,32(a4)
    elm->prev = prev;
ffffffffc020184c:	01173c23          	sd	a7,24(a4)
ffffffffc0201850:	41c8083b          	subw	a6,a6,t3
ffffffffc0201854:	0105a823          	sw	a6,16(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0201858:	5775                	li	a4,-3
ffffffffc020185a:	17c1                	addi	a5,a5,-16
ffffffffc020185c:	60e7b02f          	amoand.d	zero,a4,(a5)
}
ffffffffc0201860:	8082                	ret
{
ffffffffc0201862:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc0201864:	00005697          	auipc	a3,0x5
ffffffffc0201868:	bec68693          	addi	a3,a3,-1044 # ffffffffc0206450 <commands+0xaa0>
ffffffffc020186c:	00005617          	auipc	a2,0x5
ffffffffc0201870:	88c60613          	addi	a2,a2,-1908 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201874:	02e00593          	li	a1,46
ffffffffc0201878:	00005517          	auipc	a0,0x5
ffffffffc020187c:	89850513          	addi	a0,a0,-1896 # ffffffffc0206110 <commands+0x760>
{
ffffffffc0201880:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201882:	bcdfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201886 <default_init_memmap>:
{
ffffffffc0201886:	1141                	addi	sp,sp,-16
ffffffffc0201888:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc020188a:	c5c9                	beqz	a1,ffffffffc0201914 <default_init_memmap+0x8e>
    for (; p != base + n; p++)
ffffffffc020188c:	00659693          	slli	a3,a1,0x6
ffffffffc0201890:	96aa                	add	a3,a3,a0
ffffffffc0201892:	87aa                	mv	a5,a0
ffffffffc0201894:	00d50f63          	beq	a0,a3,ffffffffc02018b2 <default_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0201898:	6798                	ld	a4,8(a5)
ffffffffc020189a:	8b05                	andi	a4,a4,1
        assert(PageReserved(p));
ffffffffc020189c:	cf29                	beqz	a4,ffffffffc02018f6 <default_init_memmap+0x70>
        p->flags = p->property = 0;
ffffffffc020189e:	0007a823          	sw	zero,16(a5)
ffffffffc02018a2:	0007b423          	sd	zero,8(a5)
ffffffffc02018a6:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p++)
ffffffffc02018aa:	04078793          	addi	a5,a5,64
ffffffffc02018ae:	fef695e3          	bne	a3,a5,ffffffffc0201898 <default_init_memmap+0x12>
    base->property = n;
ffffffffc02018b2:	2581                	sext.w	a1,a1
ffffffffc02018b4:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02018b6:	4789                	li	a5,2
ffffffffc02018b8:	00850713          	addi	a4,a0,8
ffffffffc02018bc:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc02018c0:	000a5717          	auipc	a4,0xa5
ffffffffc02018c4:	e9070713          	addi	a4,a4,-368 # ffffffffc02a6750 <free_area>
ffffffffc02018c8:	4b10                	lw	a2,16(a4)
    list_entry_t *le = &free_list;
ffffffffc02018ca:	86ba                	mv	a3,a4
ffffffffc02018cc:	87ba                	mv	a5,a4
    nr_free += n;
ffffffffc02018ce:	9db1                	addw	a1,a1,a2
ffffffffc02018d0:	cb0c                	sw	a1,16(a4)
    while ((le = list_next(le)) != &free_list && le2page(le, page_link) < base)
ffffffffc02018d2:	a029                	j	ffffffffc02018dc <default_init_memmap+0x56>
ffffffffc02018d4:	fe878713          	addi	a4,a5,-24
ffffffffc02018d8:	00a77563          	bgeu	a4,a0,ffffffffc02018e2 <default_init_memmap+0x5c>
    return listelm->next;
ffffffffc02018dc:	679c                	ld	a5,8(a5)
ffffffffc02018de:	fed79be3          	bne	a5,a3,ffffffffc02018d4 <default_init_memmap+0x4e>
    __list_add(elm, listelm->prev, listelm);
ffffffffc02018e2:	6398                	ld	a4,0(a5)
    list_add_before(le, &(base->page_link));
ffffffffc02018e4:	01850693          	addi	a3,a0,24
    prev->next = next->prev = elm;
ffffffffc02018e8:	e394                	sd	a3,0(a5)
}
ffffffffc02018ea:	60a2                	ld	ra,8(sp)
ffffffffc02018ec:	e714                	sd	a3,8(a4)
    elm->next = next;
ffffffffc02018ee:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02018f0:	ed18                	sd	a4,24(a0)
ffffffffc02018f2:	0141                	addi	sp,sp,16
ffffffffc02018f4:	8082                	ret
        assert(PageReserved(p));
ffffffffc02018f6:	00005697          	auipc	a3,0x5
ffffffffc02018fa:	b8a68693          	addi	a3,a3,-1142 # ffffffffc0206480 <commands+0xad0>
ffffffffc02018fe:	00004617          	auipc	a2,0x4
ffffffffc0201902:	7fa60613          	addi	a2,a2,2042 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201906:	45ed                	li	a1,27
ffffffffc0201908:	00005517          	auipc	a0,0x5
ffffffffc020190c:	80850513          	addi	a0,a0,-2040 # ffffffffc0206110 <commands+0x760>
ffffffffc0201910:	b3ffe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc0201914:	00005697          	auipc	a3,0x5
ffffffffc0201918:	b3c68693          	addi	a3,a3,-1220 # ffffffffc0206450 <commands+0xaa0>
ffffffffc020191c:	00004617          	auipc	a2,0x4
ffffffffc0201920:	7dc60613          	addi	a2,a2,2012 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201924:	45dd                	li	a1,23
ffffffffc0201926:	00004517          	auipc	a0,0x4
ffffffffc020192a:	7ea50513          	addi	a0,a0,2026 # ffffffffc0206110 <commands+0x760>
ffffffffc020192e:	b21fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201932 <slob_free>:
static void slob_free(void *block, int size)
{
	slob_t *cur, *b = (slob_t *)block;
	unsigned long flags;

	if (!block)
ffffffffc0201932:	c94d                	beqz	a0,ffffffffc02019e4 <slob_free+0xb2>
{
ffffffffc0201934:	1141                	addi	sp,sp,-16
ffffffffc0201936:	e022                	sd	s0,0(sp)
ffffffffc0201938:	e406                	sd	ra,8(sp)
ffffffffc020193a:	842a                	mv	s0,a0
		return;

	if (size)
ffffffffc020193c:	e9c1                	bnez	a1,ffffffffc02019cc <slob_free+0x9a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020193e:	100027f3          	csrr	a5,sstatus
ffffffffc0201942:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0201944:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201946:	ebd9                	bnez	a5,ffffffffc02019dc <slob_free+0xaa>
		b->units = SLOB_UNITS(size);

	/* Find reinsertion point */
	spin_lock_irqsave(&slob_lock, flags);
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201948:	000a5617          	auipc	a2,0xa5
ffffffffc020194c:	9f860613          	addi	a2,a2,-1544 # ffffffffc02a6340 <slobfree>
ffffffffc0201950:	621c                	ld	a5,0(a2)
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0201952:	873e                	mv	a4,a5
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc0201954:	679c                	ld	a5,8(a5)
ffffffffc0201956:	02877a63          	bgeu	a4,s0,ffffffffc020198a <slob_free+0x58>
ffffffffc020195a:	00f46463          	bltu	s0,a5,ffffffffc0201962 <slob_free+0x30>
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc020195e:	fef76ae3          	bltu	a4,a5,ffffffffc0201952 <slob_free+0x20>
			break;

	if (b + b->units == cur->next)
ffffffffc0201962:	400c                	lw	a1,0(s0)
ffffffffc0201964:	00459693          	slli	a3,a1,0x4
ffffffffc0201968:	96a2                	add	a3,a3,s0
ffffffffc020196a:	02d78a63          	beq	a5,a3,ffffffffc020199e <slob_free+0x6c>
		b->next = cur->next->next;
	}
	else
		b->next = cur->next;

	if (cur + cur->units == b)
ffffffffc020196e:	4314                	lw	a3,0(a4)
		b->next = cur->next;
ffffffffc0201970:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc0201972:	00469793          	slli	a5,a3,0x4
ffffffffc0201976:	97ba                	add	a5,a5,a4
ffffffffc0201978:	02f40e63          	beq	s0,a5,ffffffffc02019b4 <slob_free+0x82>
	{
		cur->units += b->units;
		cur->next = b->next;
	}
	else
		cur->next = b;
ffffffffc020197c:	e700                	sd	s0,8(a4)

	slobfree = cur;
ffffffffc020197e:	e218                	sd	a4,0(a2)
    if (flag)
ffffffffc0201980:	e129                	bnez	a0,ffffffffc02019c2 <slob_free+0x90>

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc0201982:	60a2                	ld	ra,8(sp)
ffffffffc0201984:	6402                	ld	s0,0(sp)
ffffffffc0201986:	0141                	addi	sp,sp,16
ffffffffc0201988:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc020198a:	fcf764e3          	bltu	a4,a5,ffffffffc0201952 <slob_free+0x20>
ffffffffc020198e:	fcf472e3          	bgeu	s0,a5,ffffffffc0201952 <slob_free+0x20>
	if (b + b->units == cur->next)
ffffffffc0201992:	400c                	lw	a1,0(s0)
ffffffffc0201994:	00459693          	slli	a3,a1,0x4
ffffffffc0201998:	96a2                	add	a3,a3,s0
ffffffffc020199a:	fcd79ae3          	bne	a5,a3,ffffffffc020196e <slob_free+0x3c>
		b->units += cur->next->units;
ffffffffc020199e:	4394                	lw	a3,0(a5)
		b->next = cur->next->next;
ffffffffc02019a0:	679c                	ld	a5,8(a5)
		b->units += cur->next->units;
ffffffffc02019a2:	9db5                	addw	a1,a1,a3
ffffffffc02019a4:	c00c                	sw	a1,0(s0)
	if (cur + cur->units == b)
ffffffffc02019a6:	4314                	lw	a3,0(a4)
		b->next = cur->next->next;
ffffffffc02019a8:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc02019aa:	00469793          	slli	a5,a3,0x4
ffffffffc02019ae:	97ba                	add	a5,a5,a4
ffffffffc02019b0:	fcf416e3          	bne	s0,a5,ffffffffc020197c <slob_free+0x4a>
		cur->units += b->units;
ffffffffc02019b4:	401c                	lw	a5,0(s0)
		cur->next = b->next;
ffffffffc02019b6:	640c                	ld	a1,8(s0)
	slobfree = cur;
ffffffffc02019b8:	e218                	sd	a4,0(a2)
		cur->units += b->units;
ffffffffc02019ba:	9ebd                	addw	a3,a3,a5
ffffffffc02019bc:	c314                	sw	a3,0(a4)
		cur->next = b->next;
ffffffffc02019be:	e70c                	sd	a1,8(a4)
ffffffffc02019c0:	d169                	beqz	a0,ffffffffc0201982 <slob_free+0x50>
}
ffffffffc02019c2:	6402                	ld	s0,0(sp)
ffffffffc02019c4:	60a2                	ld	ra,8(sp)
ffffffffc02019c6:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc02019c8:	fa7fe06f          	j	ffffffffc020096e <intr_enable>
		b->units = SLOB_UNITS(size);
ffffffffc02019cc:	25bd                	addiw	a1,a1,15
ffffffffc02019ce:	8191                	srli	a1,a1,0x4
ffffffffc02019d0:	c10c                	sw	a1,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02019d2:	100027f3          	csrr	a5,sstatus
ffffffffc02019d6:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02019d8:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02019da:	d7bd                	beqz	a5,ffffffffc0201948 <slob_free+0x16>
        intr_disable();
ffffffffc02019dc:	f99fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02019e0:	4505                	li	a0,1
ffffffffc02019e2:	b79d                	j	ffffffffc0201948 <slob_free+0x16>
ffffffffc02019e4:	8082                	ret

ffffffffc02019e6 <__slob_get_free_pages.constprop.0>:
	struct Page *page = alloc_pages(1 << order);
ffffffffc02019e6:	4785                	li	a5,1
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc02019e8:	1141                	addi	sp,sp,-16
	struct Page *page = alloc_pages(1 << order);
ffffffffc02019ea:	00a7953b          	sllw	a0,a5,a0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc02019ee:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc02019f0:	34e000ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
	if (!page)
ffffffffc02019f4:	c91d                	beqz	a0,ffffffffc0201a2a <__slob_get_free_pages.constprop.0+0x44>
    return page - pages + nbase;
ffffffffc02019f6:	000a9697          	auipc	a3,0xa9
ffffffffc02019fa:	dca6b683          	ld	a3,-566(a3) # ffffffffc02aa7c0 <pages>
ffffffffc02019fe:	8d15                	sub	a0,a0,a3
ffffffffc0201a00:	8519                	srai	a0,a0,0x6
ffffffffc0201a02:	00006697          	auipc	a3,0x6
ffffffffc0201a06:	bde6b683          	ld	a3,-1058(a3) # ffffffffc02075e0 <nbase>
ffffffffc0201a0a:	9536                	add	a0,a0,a3
    return KADDR(page2pa(page));
ffffffffc0201a0c:	00c51793          	slli	a5,a0,0xc
ffffffffc0201a10:	83b1                	srli	a5,a5,0xc
ffffffffc0201a12:	000a9717          	auipc	a4,0xa9
ffffffffc0201a16:	da673703          	ld	a4,-602(a4) # ffffffffc02aa7b8 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0201a1a:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0201a1c:	00e7fa63          	bgeu	a5,a4,ffffffffc0201a30 <__slob_get_free_pages.constprop.0+0x4a>
ffffffffc0201a20:	000a9697          	auipc	a3,0xa9
ffffffffc0201a24:	db86b683          	ld	a3,-584(a3) # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc0201a28:	9536                	add	a0,a0,a3
}
ffffffffc0201a2a:	60a2                	ld	ra,8(sp)
ffffffffc0201a2c:	0141                	addi	sp,sp,16
ffffffffc0201a2e:	8082                	ret
ffffffffc0201a30:	86aa                	mv	a3,a0
ffffffffc0201a32:	00005617          	auipc	a2,0x5
ffffffffc0201a36:	aae60613          	addi	a2,a2,-1362 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0201a3a:	07100593          	li	a1,113
ffffffffc0201a3e:	00005517          	auipc	a0,0x5
ffffffffc0201a42:	aca50513          	addi	a0,a0,-1334 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0201a46:	a09fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201a4a <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc0201a4a:	1101                	addi	sp,sp,-32
ffffffffc0201a4c:	ec06                	sd	ra,24(sp)
ffffffffc0201a4e:	e822                	sd	s0,16(sp)
ffffffffc0201a50:	e426                	sd	s1,8(sp)
ffffffffc0201a52:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201a54:	01050713          	addi	a4,a0,16
ffffffffc0201a58:	6785                	lui	a5,0x1
ffffffffc0201a5a:	0cf77363          	bgeu	a4,a5,ffffffffc0201b20 <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc0201a5e:	00f50493          	addi	s1,a0,15
ffffffffc0201a62:	8091                	srli	s1,s1,0x4
ffffffffc0201a64:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201a66:	10002673          	csrr	a2,sstatus
ffffffffc0201a6a:	8a09                	andi	a2,a2,2
ffffffffc0201a6c:	e25d                	bnez	a2,ffffffffc0201b12 <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc0201a6e:	000a5917          	auipc	s2,0xa5
ffffffffc0201a72:	8d290913          	addi	s2,s2,-1838 # ffffffffc02a6340 <slobfree>
ffffffffc0201a76:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201a7a:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc0201a7c:	4398                	lw	a4,0(a5)
ffffffffc0201a7e:	08975e63          	bge	a4,s1,ffffffffc0201b1a <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc0201a82:	00f68b63          	beq	a3,a5,ffffffffc0201a98 <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201a86:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201a88:	4018                	lw	a4,0(s0)
ffffffffc0201a8a:	02975a63          	bge	a4,s1,ffffffffc0201abe <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc0201a8e:	00093683          	ld	a3,0(s2)
ffffffffc0201a92:	87a2                	mv	a5,s0
ffffffffc0201a94:	fef699e3          	bne	a3,a5,ffffffffc0201a86 <slob_alloc.constprop.0+0x3c>
    if (flag)
ffffffffc0201a98:	ee31                	bnez	a2,ffffffffc0201af4 <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc0201a9a:	4501                	li	a0,0
ffffffffc0201a9c:	f4bff0ef          	jal	ra,ffffffffc02019e6 <__slob_get_free_pages.constprop.0>
ffffffffc0201aa0:	842a                	mv	s0,a0
			if (!cur)
ffffffffc0201aa2:	cd05                	beqz	a0,ffffffffc0201ada <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc0201aa4:	6585                	lui	a1,0x1
ffffffffc0201aa6:	e8dff0ef          	jal	ra,ffffffffc0201932 <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201aaa:	10002673          	csrr	a2,sstatus
ffffffffc0201aae:	8a09                	andi	a2,a2,2
ffffffffc0201ab0:	ee05                	bnez	a2,ffffffffc0201ae8 <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc0201ab2:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0201ab6:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc0201ab8:	4018                	lw	a4,0(s0)
ffffffffc0201aba:	fc974ae3          	blt	a4,s1,ffffffffc0201a8e <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc0201abe:	04e48763          	beq	s1,a4,ffffffffc0201b0c <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc0201ac2:	00449693          	slli	a3,s1,0x4
ffffffffc0201ac6:	96a2                	add	a3,a3,s0
ffffffffc0201ac8:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc0201aca:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc0201acc:	9f05                	subw	a4,a4,s1
ffffffffc0201ace:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc0201ad0:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc0201ad2:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc0201ad4:	00f93023          	sd	a5,0(s2)
    if (flag)
ffffffffc0201ad8:	e20d                	bnez	a2,ffffffffc0201afa <slob_alloc.constprop.0+0xb0>
}
ffffffffc0201ada:	60e2                	ld	ra,24(sp)
ffffffffc0201adc:	8522                	mv	a0,s0
ffffffffc0201ade:	6442                	ld	s0,16(sp)
ffffffffc0201ae0:	64a2                	ld	s1,8(sp)
ffffffffc0201ae2:	6902                	ld	s2,0(sp)
ffffffffc0201ae4:	6105                	addi	sp,sp,32
ffffffffc0201ae6:	8082                	ret
        intr_disable();
ffffffffc0201ae8:	e8dfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
			cur = slobfree;
ffffffffc0201aec:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc0201af0:	4605                	li	a2,1
ffffffffc0201af2:	b7d1                	j	ffffffffc0201ab6 <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc0201af4:	e7bfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201af8:	b74d                	j	ffffffffc0201a9a <slob_alloc.constprop.0+0x50>
ffffffffc0201afa:	e75fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc0201afe:	60e2                	ld	ra,24(sp)
ffffffffc0201b00:	8522                	mv	a0,s0
ffffffffc0201b02:	6442                	ld	s0,16(sp)
ffffffffc0201b04:	64a2                	ld	s1,8(sp)
ffffffffc0201b06:	6902                	ld	s2,0(sp)
ffffffffc0201b08:	6105                	addi	sp,sp,32
ffffffffc0201b0a:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0201b0c:	6418                	ld	a4,8(s0)
ffffffffc0201b0e:	e798                	sd	a4,8(a5)
ffffffffc0201b10:	b7d1                	j	ffffffffc0201ad4 <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0201b12:	e63fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0201b16:	4605                	li	a2,1
ffffffffc0201b18:	bf99                	j	ffffffffc0201a6e <slob_alloc.constprop.0+0x24>
		if (cur->units >= units + delta)
ffffffffc0201b1a:	843e                	mv	s0,a5
ffffffffc0201b1c:	87b6                	mv	a5,a3
ffffffffc0201b1e:	b745                	j	ffffffffc0201abe <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0201b20:	00005697          	auipc	a3,0x5
ffffffffc0201b24:	9f868693          	addi	a3,a3,-1544 # ffffffffc0206518 <default_pmm_manager+0x70>
ffffffffc0201b28:	00004617          	auipc	a2,0x4
ffffffffc0201b2c:	5d060613          	addi	a2,a2,1488 # ffffffffc02060f8 <commands+0x748>
ffffffffc0201b30:	06300593          	li	a1,99
ffffffffc0201b34:	00005517          	auipc	a0,0x5
ffffffffc0201b38:	a0450513          	addi	a0,a0,-1532 # ffffffffc0206538 <default_pmm_manager+0x90>
ffffffffc0201b3c:	913fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201b40 <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0201b40:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0201b42:	00005517          	auipc	a0,0x5
ffffffffc0201b46:	a0e50513          	addi	a0,a0,-1522 # ffffffffc0206550 <default_pmm_manager+0xa8>
{
ffffffffc0201b4a:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0201b4c:	e48fe0ef          	jal	ra,ffffffffc0200194 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0201b50:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201b52:	00005517          	auipc	a0,0x5
ffffffffc0201b56:	a1650513          	addi	a0,a0,-1514 # ffffffffc0206568 <default_pmm_manager+0xc0>
}
ffffffffc0201b5a:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0201b5c:	e38fe06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0201b60 <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0201b60:	1101                	addi	sp,sp,-32
ffffffffc0201b62:	e04a                	sd	s2,0(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201b64:	6905                	lui	s2,0x1
{
ffffffffc0201b66:	e822                	sd	s0,16(sp)
ffffffffc0201b68:	ec06                	sd	ra,24(sp)
ffffffffc0201b6a:	e426                	sd	s1,8(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201b6c:	fef90793          	addi	a5,s2,-17 # fef <_binary_obj___user_faultread_out_size-0x8bc9>
{
ffffffffc0201b70:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0201b72:	04a7f963          	bgeu	a5,a0,ffffffffc0201bc4 <kmalloc+0x64>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc0201b76:	4561                	li	a0,24
ffffffffc0201b78:	ed3ff0ef          	jal	ra,ffffffffc0201a4a <slob_alloc.constprop.0>
ffffffffc0201b7c:	84aa                	mv	s1,a0
	if (!bb)
ffffffffc0201b7e:	c929                	beqz	a0,ffffffffc0201bd0 <kmalloc+0x70>
	bb->order = find_order(size);
ffffffffc0201b80:	0004079b          	sext.w	a5,s0
	int order = 0;
ffffffffc0201b84:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc0201b86:	00f95763          	bge	s2,a5,ffffffffc0201b94 <kmalloc+0x34>
ffffffffc0201b8a:	6705                	lui	a4,0x1
ffffffffc0201b8c:	8785                	srai	a5,a5,0x1
		order++;
ffffffffc0201b8e:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0201b90:	fef74ee3          	blt	a4,a5,ffffffffc0201b8c <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc0201b94:	c088                	sw	a0,0(s1)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc0201b96:	e51ff0ef          	jal	ra,ffffffffc02019e6 <__slob_get_free_pages.constprop.0>
ffffffffc0201b9a:	e488                	sd	a0,8(s1)
ffffffffc0201b9c:	842a                	mv	s0,a0
	if (bb->pages)
ffffffffc0201b9e:	c525                	beqz	a0,ffffffffc0201c06 <kmalloc+0xa6>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201ba0:	100027f3          	csrr	a5,sstatus
ffffffffc0201ba4:	8b89                	andi	a5,a5,2
ffffffffc0201ba6:	ef8d                	bnez	a5,ffffffffc0201be0 <kmalloc+0x80>
		bb->next = bigblocks;
ffffffffc0201ba8:	000a9797          	auipc	a5,0xa9
ffffffffc0201bac:	bf878793          	addi	a5,a5,-1032 # ffffffffc02aa7a0 <bigblocks>
ffffffffc0201bb0:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201bb2:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201bb4:	e898                	sd	a4,16(s1)
	return __kmalloc(size, 0);
}
ffffffffc0201bb6:	60e2                	ld	ra,24(sp)
ffffffffc0201bb8:	8522                	mv	a0,s0
ffffffffc0201bba:	6442                	ld	s0,16(sp)
ffffffffc0201bbc:	64a2                	ld	s1,8(sp)
ffffffffc0201bbe:	6902                	ld	s2,0(sp)
ffffffffc0201bc0:	6105                	addi	sp,sp,32
ffffffffc0201bc2:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc0201bc4:	0541                	addi	a0,a0,16
ffffffffc0201bc6:	e85ff0ef          	jal	ra,ffffffffc0201a4a <slob_alloc.constprop.0>
		return m ? (void *)(m + 1) : 0;
ffffffffc0201bca:	01050413          	addi	s0,a0,16
ffffffffc0201bce:	f565                	bnez	a0,ffffffffc0201bb6 <kmalloc+0x56>
ffffffffc0201bd0:	4401                	li	s0,0
}
ffffffffc0201bd2:	60e2                	ld	ra,24(sp)
ffffffffc0201bd4:	8522                	mv	a0,s0
ffffffffc0201bd6:	6442                	ld	s0,16(sp)
ffffffffc0201bd8:	64a2                	ld	s1,8(sp)
ffffffffc0201bda:	6902                	ld	s2,0(sp)
ffffffffc0201bdc:	6105                	addi	sp,sp,32
ffffffffc0201bde:	8082                	ret
        intr_disable();
ffffffffc0201be0:	d95fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		bb->next = bigblocks;
ffffffffc0201be4:	000a9797          	auipc	a5,0xa9
ffffffffc0201be8:	bbc78793          	addi	a5,a5,-1092 # ffffffffc02aa7a0 <bigblocks>
ffffffffc0201bec:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc0201bee:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc0201bf0:	e898                	sd	a4,16(s1)
        intr_enable();
ffffffffc0201bf2:	d7dfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
		return bb->pages;
ffffffffc0201bf6:	6480                	ld	s0,8(s1)
}
ffffffffc0201bf8:	60e2                	ld	ra,24(sp)
ffffffffc0201bfa:	64a2                	ld	s1,8(sp)
ffffffffc0201bfc:	8522                	mv	a0,s0
ffffffffc0201bfe:	6442                	ld	s0,16(sp)
ffffffffc0201c00:	6902                	ld	s2,0(sp)
ffffffffc0201c02:	6105                	addi	sp,sp,32
ffffffffc0201c04:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc0201c06:	45e1                	li	a1,24
ffffffffc0201c08:	8526                	mv	a0,s1
ffffffffc0201c0a:	d29ff0ef          	jal	ra,ffffffffc0201932 <slob_free>
	return __kmalloc(size, 0);
ffffffffc0201c0e:	b765                	j	ffffffffc0201bb6 <kmalloc+0x56>

ffffffffc0201c10 <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0201c10:	c169                	beqz	a0,ffffffffc0201cd2 <kfree+0xc2>
{
ffffffffc0201c12:	1101                	addi	sp,sp,-32
ffffffffc0201c14:	e822                	sd	s0,16(sp)
ffffffffc0201c16:	ec06                	sd	ra,24(sp)
ffffffffc0201c18:	e426                	sd	s1,8(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0201c1a:	03451793          	slli	a5,a0,0x34
ffffffffc0201c1e:	842a                	mv	s0,a0
ffffffffc0201c20:	e3d9                	bnez	a5,ffffffffc0201ca6 <kfree+0x96>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201c22:	100027f3          	csrr	a5,sstatus
ffffffffc0201c26:	8b89                	andi	a5,a5,2
ffffffffc0201c28:	e7d9                	bnez	a5,ffffffffc0201cb6 <kfree+0xa6>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201c2a:	000a9797          	auipc	a5,0xa9
ffffffffc0201c2e:	b767b783          	ld	a5,-1162(a5) # ffffffffc02aa7a0 <bigblocks>
    return 0;
ffffffffc0201c32:	4601                	li	a2,0
ffffffffc0201c34:	cbad                	beqz	a5,ffffffffc0201ca6 <kfree+0x96>
	bigblock_t *bb, **last = &bigblocks;
ffffffffc0201c36:	000a9697          	auipc	a3,0xa9
ffffffffc0201c3a:	b6a68693          	addi	a3,a3,-1174 # ffffffffc02aa7a0 <bigblocks>
ffffffffc0201c3e:	a021                	j	ffffffffc0201c46 <kfree+0x36>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201c40:	01048693          	addi	a3,s1,16
ffffffffc0201c44:	c3a5                	beqz	a5,ffffffffc0201ca4 <kfree+0x94>
		{
			if (bb->pages == block)
ffffffffc0201c46:	6798                	ld	a4,8(a5)
ffffffffc0201c48:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0201c4a:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0201c4c:	fe871ae3          	bne	a4,s0,ffffffffc0201c40 <kfree+0x30>
				*last = bb->next;
ffffffffc0201c50:	e29c                	sd	a5,0(a3)
    if (flag)
ffffffffc0201c52:	ee2d                	bnez	a2,ffffffffc0201ccc <kfree+0xbc>
    return pa2page(PADDR(kva));
ffffffffc0201c54:	c02007b7          	lui	a5,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages((unsigned long)block, bb->order);
ffffffffc0201c58:	4098                	lw	a4,0(s1)
ffffffffc0201c5a:	08f46963          	bltu	s0,a5,ffffffffc0201cec <kfree+0xdc>
ffffffffc0201c5e:	000a9697          	auipc	a3,0xa9
ffffffffc0201c62:	b7a6b683          	ld	a3,-1158(a3) # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc0201c66:	8c15                	sub	s0,s0,a3
    if (PPN(pa) >= npage)
ffffffffc0201c68:	8031                	srli	s0,s0,0xc
ffffffffc0201c6a:	000a9797          	auipc	a5,0xa9
ffffffffc0201c6e:	b4e7b783          	ld	a5,-1202(a5) # ffffffffc02aa7b8 <npage>
ffffffffc0201c72:	06f47163          	bgeu	s0,a5,ffffffffc0201cd4 <kfree+0xc4>
    return &pages[PPN(pa) - nbase];
ffffffffc0201c76:	00006517          	auipc	a0,0x6
ffffffffc0201c7a:	96a53503          	ld	a0,-1686(a0) # ffffffffc02075e0 <nbase>
ffffffffc0201c7e:	8c09                	sub	s0,s0,a0
ffffffffc0201c80:	041a                	slli	s0,s0,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc0201c82:	000a9517          	auipc	a0,0xa9
ffffffffc0201c86:	b3e53503          	ld	a0,-1218(a0) # ffffffffc02aa7c0 <pages>
ffffffffc0201c8a:	4585                	li	a1,1
ffffffffc0201c8c:	9522                	add	a0,a0,s0
ffffffffc0201c8e:	00e595bb          	sllw	a1,a1,a4
ffffffffc0201c92:	0ea000ef          	jal	ra,ffffffffc0201d7c <free_pages>
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc0201c96:	6442                	ld	s0,16(sp)
ffffffffc0201c98:	60e2                	ld	ra,24(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201c9a:	8526                	mv	a0,s1
}
ffffffffc0201c9c:	64a2                	ld	s1,8(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc0201c9e:	45e1                	li	a1,24
}
ffffffffc0201ca0:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201ca2:	b941                	j	ffffffffc0201932 <slob_free>
ffffffffc0201ca4:	e20d                	bnez	a2,ffffffffc0201cc6 <kfree+0xb6>
ffffffffc0201ca6:	ff040513          	addi	a0,s0,-16
}
ffffffffc0201caa:	6442                	ld	s0,16(sp)
ffffffffc0201cac:	60e2                	ld	ra,24(sp)
ffffffffc0201cae:	64a2                	ld	s1,8(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201cb0:	4581                	li	a1,0
}
ffffffffc0201cb2:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc0201cb4:	b9bd                	j	ffffffffc0201932 <slob_free>
        intr_disable();
ffffffffc0201cb6:	cbffe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0201cba:	000a9797          	auipc	a5,0xa9
ffffffffc0201cbe:	ae67b783          	ld	a5,-1306(a5) # ffffffffc02aa7a0 <bigblocks>
        return 1;
ffffffffc0201cc2:	4605                	li	a2,1
ffffffffc0201cc4:	fbad                	bnez	a5,ffffffffc0201c36 <kfree+0x26>
        intr_enable();
ffffffffc0201cc6:	ca9fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201cca:	bff1                	j	ffffffffc0201ca6 <kfree+0x96>
ffffffffc0201ccc:	ca3fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201cd0:	b751                	j	ffffffffc0201c54 <kfree+0x44>
ffffffffc0201cd2:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc0201cd4:	00005617          	auipc	a2,0x5
ffffffffc0201cd8:	8dc60613          	addi	a2,a2,-1828 # ffffffffc02065b0 <default_pmm_manager+0x108>
ffffffffc0201cdc:	06900593          	li	a1,105
ffffffffc0201ce0:	00005517          	auipc	a0,0x5
ffffffffc0201ce4:	82850513          	addi	a0,a0,-2008 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0201ce8:	f66fe0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc0201cec:	86a2                	mv	a3,s0
ffffffffc0201cee:	00005617          	auipc	a2,0x5
ffffffffc0201cf2:	89a60613          	addi	a2,a2,-1894 # ffffffffc0206588 <default_pmm_manager+0xe0>
ffffffffc0201cf6:	07700593          	li	a1,119
ffffffffc0201cfa:	00005517          	auipc	a0,0x5
ffffffffc0201cfe:	80e50513          	addi	a0,a0,-2034 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0201d02:	f4cfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201d06 <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0201d06:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0201d08:	00005617          	auipc	a2,0x5
ffffffffc0201d0c:	8a860613          	addi	a2,a2,-1880 # ffffffffc02065b0 <default_pmm_manager+0x108>
ffffffffc0201d10:	06900593          	li	a1,105
ffffffffc0201d14:	00004517          	auipc	a0,0x4
ffffffffc0201d18:	7f450513          	addi	a0,a0,2036 # ffffffffc0206508 <default_pmm_manager+0x60>
pa2page(uintptr_t pa)
ffffffffc0201d1c:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0201d1e:	f30fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201d22 <pte2page.part.0>:
pte2page(pte_t pte)
ffffffffc0201d22:	1141                	addi	sp,sp,-16
        panic("pte2page called with invalid pte");
ffffffffc0201d24:	00005617          	auipc	a2,0x5
ffffffffc0201d28:	8ac60613          	addi	a2,a2,-1876 # ffffffffc02065d0 <default_pmm_manager+0x128>
ffffffffc0201d2c:	07f00593          	li	a1,127
ffffffffc0201d30:	00004517          	auipc	a0,0x4
ffffffffc0201d34:	7d850513          	addi	a0,a0,2008 # ffffffffc0206508 <default_pmm_manager+0x60>
pte2page(pte_t pte)
ffffffffc0201d38:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0201d3a:	f14fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201d3e <alloc_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201d3e:	100027f3          	csrr	a5,sstatus
ffffffffc0201d42:	8b89                	andi	a5,a5,2
ffffffffc0201d44:	e799                	bnez	a5,ffffffffc0201d52 <alloc_pages+0x14>
{
    struct Page *page = NULL;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        page = pmm_manager->alloc_pages(n);
ffffffffc0201d46:	000a9797          	auipc	a5,0xa9
ffffffffc0201d4a:	a827b783          	ld	a5,-1406(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201d4e:	6f9c                	ld	a5,24(a5)
ffffffffc0201d50:	8782                	jr	a5
{
ffffffffc0201d52:	1141                	addi	sp,sp,-16
ffffffffc0201d54:	e406                	sd	ra,8(sp)
ffffffffc0201d56:	e022                	sd	s0,0(sp)
ffffffffc0201d58:	842a                	mv	s0,a0
        intr_disable();
ffffffffc0201d5a:	c1bfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201d5e:	000a9797          	auipc	a5,0xa9
ffffffffc0201d62:	a6a7b783          	ld	a5,-1430(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201d66:	6f9c                	ld	a5,24(a5)
ffffffffc0201d68:	8522                	mv	a0,s0
ffffffffc0201d6a:	9782                	jalr	a5
ffffffffc0201d6c:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201d6e:	c01fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return page;
}
ffffffffc0201d72:	60a2                	ld	ra,8(sp)
ffffffffc0201d74:	8522                	mv	a0,s0
ffffffffc0201d76:	6402                	ld	s0,0(sp)
ffffffffc0201d78:	0141                	addi	sp,sp,16
ffffffffc0201d7a:	8082                	ret

ffffffffc0201d7c <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201d7c:	100027f3          	csrr	a5,sstatus
ffffffffc0201d80:	8b89                	andi	a5,a5,2
ffffffffc0201d82:	e799                	bnez	a5,ffffffffc0201d90 <free_pages+0x14>
void free_pages(struct Page *base, size_t n)
{
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        pmm_manager->free_pages(base, n);
ffffffffc0201d84:	000a9797          	auipc	a5,0xa9
ffffffffc0201d88:	a447b783          	ld	a5,-1468(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201d8c:	739c                	ld	a5,32(a5)
ffffffffc0201d8e:	8782                	jr	a5
{
ffffffffc0201d90:	1101                	addi	sp,sp,-32
ffffffffc0201d92:	ec06                	sd	ra,24(sp)
ffffffffc0201d94:	e822                	sd	s0,16(sp)
ffffffffc0201d96:	e426                	sd	s1,8(sp)
ffffffffc0201d98:	842a                	mv	s0,a0
ffffffffc0201d9a:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc0201d9c:	bd9fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0201da0:	000a9797          	auipc	a5,0xa9
ffffffffc0201da4:	a287b783          	ld	a5,-1496(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201da8:	739c                	ld	a5,32(a5)
ffffffffc0201daa:	85a6                	mv	a1,s1
ffffffffc0201dac:	8522                	mv	a0,s0
ffffffffc0201dae:	9782                	jalr	a5
    }
    local_intr_restore(intr_flag);
}
ffffffffc0201db0:	6442                	ld	s0,16(sp)
ffffffffc0201db2:	60e2                	ld	ra,24(sp)
ffffffffc0201db4:	64a2                	ld	s1,8(sp)
ffffffffc0201db6:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0201db8:	bb7fe06f          	j	ffffffffc020096e <intr_enable>

ffffffffc0201dbc <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201dbc:	100027f3          	csrr	a5,sstatus
ffffffffc0201dc0:	8b89                	andi	a5,a5,2
ffffffffc0201dc2:	e799                	bnez	a5,ffffffffc0201dd0 <nr_free_pages+0x14>
{
    size_t ret;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        ret = pmm_manager->nr_free_pages();
ffffffffc0201dc4:	000a9797          	auipc	a5,0xa9
ffffffffc0201dc8:	a047b783          	ld	a5,-1532(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201dcc:	779c                	ld	a5,40(a5)
ffffffffc0201dce:	8782                	jr	a5
{
ffffffffc0201dd0:	1141                	addi	sp,sp,-16
ffffffffc0201dd2:	e406                	sd	ra,8(sp)
ffffffffc0201dd4:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc0201dd6:	b9ffe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0201dda:	000a9797          	auipc	a5,0xa9
ffffffffc0201dde:	9ee7b783          	ld	a5,-1554(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201de2:	779c                	ld	a5,40(a5)
ffffffffc0201de4:	9782                	jalr	a5
ffffffffc0201de6:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201de8:	b87fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc0201dec:	60a2                	ld	ra,8(sp)
ffffffffc0201dee:	8522                	mv	a0,s0
ffffffffc0201df0:	6402                	ld	s0,0(sp)
ffffffffc0201df2:	0141                	addi	sp,sp,16
ffffffffc0201df4:	8082                	ret

ffffffffc0201df6 <get_pte>:
//  la:     the linear address need to map
//  create: a logical value to decide if alloc a page for PT
// return vaule: the kernel virtual address of this pte
pte_t *get_pte(pde_t *pgdir, uintptr_t la, bool create)
{
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201df6:	01e5d793          	srli	a5,a1,0x1e
ffffffffc0201dfa:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0201dfe:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201e00:	078e                	slli	a5,a5,0x3
{
ffffffffc0201e02:	f426                	sd	s1,40(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0201e04:	00f504b3          	add	s1,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc0201e08:	6094                	ld	a3,0(s1)
{
ffffffffc0201e0a:	f04a                	sd	s2,32(sp)
ffffffffc0201e0c:	ec4e                	sd	s3,24(sp)
ffffffffc0201e0e:	e852                	sd	s4,16(sp)
ffffffffc0201e10:	fc06                	sd	ra,56(sp)
ffffffffc0201e12:	f822                	sd	s0,48(sp)
ffffffffc0201e14:	e456                	sd	s5,8(sp)
ffffffffc0201e16:	e05a                	sd	s6,0(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc0201e18:	0016f793          	andi	a5,a3,1
{
ffffffffc0201e1c:	892e                	mv	s2,a1
ffffffffc0201e1e:	8a32                	mv	s4,a2
ffffffffc0201e20:	000a9997          	auipc	s3,0xa9
ffffffffc0201e24:	99898993          	addi	s3,s3,-1640 # ffffffffc02aa7b8 <npage>
    if (!(*pdep1 & PTE_V))
ffffffffc0201e28:	efbd                	bnez	a5,ffffffffc0201ea6 <get_pte+0xb0>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201e2a:	14060c63          	beqz	a2,ffffffffc0201f82 <get_pte+0x18c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0201e2e:	100027f3          	csrr	a5,sstatus
ffffffffc0201e32:	8b89                	andi	a5,a5,2
ffffffffc0201e34:	14079963          	bnez	a5,ffffffffc0201f86 <get_pte+0x190>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201e38:	000a9797          	auipc	a5,0xa9
ffffffffc0201e3c:	9907b783          	ld	a5,-1648(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201e40:	6f9c                	ld	a5,24(a5)
ffffffffc0201e42:	4505                	li	a0,1
ffffffffc0201e44:	9782                	jalr	a5
ffffffffc0201e46:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201e48:	12040d63          	beqz	s0,ffffffffc0201f82 <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0201e4c:	000a9b17          	auipc	s6,0xa9
ffffffffc0201e50:	974b0b13          	addi	s6,s6,-1676 # ffffffffc02aa7c0 <pages>
ffffffffc0201e54:	000b3503          	ld	a0,0(s6)
ffffffffc0201e58:	00080ab7          	lui	s5,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201e5c:	000a9997          	auipc	s3,0xa9
ffffffffc0201e60:	95c98993          	addi	s3,s3,-1700 # ffffffffc02aa7b8 <npage>
ffffffffc0201e64:	40a40533          	sub	a0,s0,a0
ffffffffc0201e68:	8519                	srai	a0,a0,0x6
ffffffffc0201e6a:	9556                	add	a0,a0,s5
ffffffffc0201e6c:	0009b703          	ld	a4,0(s3)
ffffffffc0201e70:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201e74:	4685                	li	a3,1
ffffffffc0201e76:	c014                	sw	a3,0(s0)
ffffffffc0201e78:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201e7a:	0532                	slli	a0,a0,0xc
ffffffffc0201e7c:	16e7f763          	bgeu	a5,a4,ffffffffc0201fea <get_pte+0x1f4>
ffffffffc0201e80:	000a9797          	auipc	a5,0xa9
ffffffffc0201e84:	9587b783          	ld	a5,-1704(a5) # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc0201e88:	6605                	lui	a2,0x1
ffffffffc0201e8a:	4581                	li	a1,0
ffffffffc0201e8c:	953e                	add	a0,a0,a5
ffffffffc0201e8e:	08d030ef          	jal	ra,ffffffffc020571a <memset>
    return page - pages + nbase;
ffffffffc0201e92:	000b3683          	ld	a3,0(s6)
ffffffffc0201e96:	40d406b3          	sub	a3,s0,a3
ffffffffc0201e9a:	8699                	srai	a3,a3,0x6
ffffffffc0201e9c:	96d6                	add	a3,a3,s5
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201e9e:	06aa                	slli	a3,a3,0xa
ffffffffc0201ea0:	0116e693          	ori	a3,a3,17
        *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0201ea4:	e094                	sd	a3,0(s1)
    }

    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc0201ea6:	77fd                	lui	a5,0xfffff
ffffffffc0201ea8:	068a                	slli	a3,a3,0x2
ffffffffc0201eaa:	0009b703          	ld	a4,0(s3)
ffffffffc0201eae:	8efd                	and	a3,a3,a5
ffffffffc0201eb0:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201eb4:	10e7ff63          	bgeu	a5,a4,ffffffffc0201fd2 <get_pte+0x1dc>
ffffffffc0201eb8:	000a9a97          	auipc	s5,0xa9
ffffffffc0201ebc:	920a8a93          	addi	s5,s5,-1760 # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc0201ec0:	000ab403          	ld	s0,0(s5)
ffffffffc0201ec4:	01595793          	srli	a5,s2,0x15
ffffffffc0201ec8:	1ff7f793          	andi	a5,a5,511
ffffffffc0201ecc:	96a2                	add	a3,a3,s0
ffffffffc0201ece:	00379413          	slli	s0,a5,0x3
ffffffffc0201ed2:	9436                	add	s0,s0,a3
    if (!(*pdep0 & PTE_V))
ffffffffc0201ed4:	6014                	ld	a3,0(s0)
ffffffffc0201ed6:	0016f793          	andi	a5,a3,1
ffffffffc0201eda:	ebad                	bnez	a5,ffffffffc0201f4c <get_pte+0x156>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201edc:	0a0a0363          	beqz	s4,ffffffffc0201f82 <get_pte+0x18c>
ffffffffc0201ee0:	100027f3          	csrr	a5,sstatus
ffffffffc0201ee4:	8b89                	andi	a5,a5,2
ffffffffc0201ee6:	efcd                	bnez	a5,ffffffffc0201fa0 <get_pte+0x1aa>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201ee8:	000a9797          	auipc	a5,0xa9
ffffffffc0201eec:	8e07b783          	ld	a5,-1824(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201ef0:	6f9c                	ld	a5,24(a5)
ffffffffc0201ef2:	4505                	li	a0,1
ffffffffc0201ef4:	9782                	jalr	a5
ffffffffc0201ef6:	84aa                	mv	s1,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0201ef8:	c4c9                	beqz	s1,ffffffffc0201f82 <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0201efa:	000a9b17          	auipc	s6,0xa9
ffffffffc0201efe:	8c6b0b13          	addi	s6,s6,-1850 # ffffffffc02aa7c0 <pages>
ffffffffc0201f02:	000b3503          	ld	a0,0(s6)
ffffffffc0201f06:	00080a37          	lui	s4,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201f0a:	0009b703          	ld	a4,0(s3)
ffffffffc0201f0e:	40a48533          	sub	a0,s1,a0
ffffffffc0201f12:	8519                	srai	a0,a0,0x6
ffffffffc0201f14:	9552                	add	a0,a0,s4
ffffffffc0201f16:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0201f1a:	4685                	li	a3,1
ffffffffc0201f1c:	c094                	sw	a3,0(s1)
ffffffffc0201f1e:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0201f20:	0532                	slli	a0,a0,0xc
ffffffffc0201f22:	0ee7f163          	bgeu	a5,a4,ffffffffc0202004 <get_pte+0x20e>
ffffffffc0201f26:	000ab783          	ld	a5,0(s5)
ffffffffc0201f2a:	6605                	lui	a2,0x1
ffffffffc0201f2c:	4581                	li	a1,0
ffffffffc0201f2e:	953e                	add	a0,a0,a5
ffffffffc0201f30:	7ea030ef          	jal	ra,ffffffffc020571a <memset>
    return page - pages + nbase;
ffffffffc0201f34:	000b3683          	ld	a3,0(s6)
ffffffffc0201f38:	40d486b3          	sub	a3,s1,a3
ffffffffc0201f3c:	8699                	srai	a3,a3,0x6
ffffffffc0201f3e:	96d2                	add	a3,a3,s4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0201f40:	06aa                	slli	a3,a3,0xa
ffffffffc0201f42:	0116e693          	ori	a3,a3,17
        *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0201f46:	e014                	sd	a3,0(s0)
    }
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0201f48:	0009b703          	ld	a4,0(s3)
ffffffffc0201f4c:	068a                	slli	a3,a3,0x2
ffffffffc0201f4e:	757d                	lui	a0,0xfffff
ffffffffc0201f50:	8ee9                	and	a3,a3,a0
ffffffffc0201f52:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201f56:	06e7f263          	bgeu	a5,a4,ffffffffc0201fba <get_pte+0x1c4>
ffffffffc0201f5a:	000ab503          	ld	a0,0(s5)
ffffffffc0201f5e:	00c95913          	srli	s2,s2,0xc
ffffffffc0201f62:	1ff97913          	andi	s2,s2,511
ffffffffc0201f66:	96aa                	add	a3,a3,a0
ffffffffc0201f68:	00391513          	slli	a0,s2,0x3
ffffffffc0201f6c:	9536                	add	a0,a0,a3
}
ffffffffc0201f6e:	70e2                	ld	ra,56(sp)
ffffffffc0201f70:	7442                	ld	s0,48(sp)
ffffffffc0201f72:	74a2                	ld	s1,40(sp)
ffffffffc0201f74:	7902                	ld	s2,32(sp)
ffffffffc0201f76:	69e2                	ld	s3,24(sp)
ffffffffc0201f78:	6a42                	ld	s4,16(sp)
ffffffffc0201f7a:	6aa2                	ld	s5,8(sp)
ffffffffc0201f7c:	6b02                	ld	s6,0(sp)
ffffffffc0201f7e:	6121                	addi	sp,sp,64
ffffffffc0201f80:	8082                	ret
            return NULL;
ffffffffc0201f82:	4501                	li	a0,0
ffffffffc0201f84:	b7ed                	j	ffffffffc0201f6e <get_pte+0x178>
        intr_disable();
ffffffffc0201f86:	9effe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0201f8a:	000a9797          	auipc	a5,0xa9
ffffffffc0201f8e:	83e7b783          	ld	a5,-1986(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201f92:	6f9c                	ld	a5,24(a5)
ffffffffc0201f94:	4505                	li	a0,1
ffffffffc0201f96:	9782                	jalr	a5
ffffffffc0201f98:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201f9a:	9d5fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201f9e:	b56d                	j	ffffffffc0201e48 <get_pte+0x52>
        intr_disable();
ffffffffc0201fa0:	9d5fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0201fa4:	000a9797          	auipc	a5,0xa9
ffffffffc0201fa8:	8247b783          	ld	a5,-2012(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0201fac:	6f9c                	ld	a5,24(a5)
ffffffffc0201fae:	4505                	li	a0,1
ffffffffc0201fb0:	9782                	jalr	a5
ffffffffc0201fb2:	84aa                	mv	s1,a0
        intr_enable();
ffffffffc0201fb4:	9bbfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0201fb8:	b781                	j	ffffffffc0201ef8 <get_pte+0x102>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0201fba:	00004617          	auipc	a2,0x4
ffffffffc0201fbe:	52660613          	addi	a2,a2,1318 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0201fc2:	10f00593          	li	a1,271
ffffffffc0201fc6:	00004517          	auipc	a0,0x4
ffffffffc0201fca:	63250513          	addi	a0,a0,1586 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0201fce:	c80fe0ef          	jal	ra,ffffffffc020044e <__panic>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc0201fd2:	00004617          	auipc	a2,0x4
ffffffffc0201fd6:	50e60613          	addi	a2,a2,1294 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0201fda:	10200593          	li	a1,258
ffffffffc0201fde:	00004517          	auipc	a0,0x4
ffffffffc0201fe2:	61a50513          	addi	a0,a0,1562 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0201fe6:	c68fe0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0201fea:	86aa                	mv	a3,a0
ffffffffc0201fec:	00004617          	auipc	a2,0x4
ffffffffc0201ff0:	4f460613          	addi	a2,a2,1268 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0201ff4:	0fe00593          	li	a1,254
ffffffffc0201ff8:	00004517          	auipc	a0,0x4
ffffffffc0201ffc:	60050513          	addi	a0,a0,1536 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0202000:	c4efe0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202004:	86aa                	mv	a3,a0
ffffffffc0202006:	00004617          	auipc	a2,0x4
ffffffffc020200a:	4da60613          	addi	a2,a2,1242 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc020200e:	10c00593          	li	a1,268
ffffffffc0202012:	00004517          	auipc	a0,0x4
ffffffffc0202016:	5e650513          	addi	a0,a0,1510 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc020201a:	c34fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020201e <get_page>:

// get_page - get related Page struct for linear address la using PDT pgdir
struct Page *get_page(pde_t *pgdir, uintptr_t la, pte_t **ptep_store)
{
ffffffffc020201e:	1141                	addi	sp,sp,-16
ffffffffc0202020:	e022                	sd	s0,0(sp)
ffffffffc0202022:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202024:	4601                	li	a2,0
{
ffffffffc0202026:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202028:	dcfff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
    if (ptep_store != NULL)
ffffffffc020202c:	c011                	beqz	s0,ffffffffc0202030 <get_page+0x12>
    {
        *ptep_store = ptep;
ffffffffc020202e:	e008                	sd	a0,0(s0)
    }
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc0202030:	c511                	beqz	a0,ffffffffc020203c <get_page+0x1e>
ffffffffc0202032:	611c                	ld	a5,0(a0)
    {
        return pte2page(*ptep);
    }
    return NULL;
ffffffffc0202034:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc0202036:	0017f713          	andi	a4,a5,1
ffffffffc020203a:	e709                	bnez	a4,ffffffffc0202044 <get_page+0x26>
}
ffffffffc020203c:	60a2                	ld	ra,8(sp)
ffffffffc020203e:	6402                	ld	s0,0(sp)
ffffffffc0202040:	0141                	addi	sp,sp,16
ffffffffc0202042:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0202044:	078a                	slli	a5,a5,0x2
ffffffffc0202046:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202048:	000a8717          	auipc	a4,0xa8
ffffffffc020204c:	77073703          	ld	a4,1904(a4) # ffffffffc02aa7b8 <npage>
ffffffffc0202050:	00e7ff63          	bgeu	a5,a4,ffffffffc020206e <get_page+0x50>
ffffffffc0202054:	60a2                	ld	ra,8(sp)
ffffffffc0202056:	6402                	ld	s0,0(sp)
    return &pages[PPN(pa) - nbase];
ffffffffc0202058:	fff80537          	lui	a0,0xfff80
ffffffffc020205c:	97aa                	add	a5,a5,a0
ffffffffc020205e:	079a                	slli	a5,a5,0x6
ffffffffc0202060:	000a8517          	auipc	a0,0xa8
ffffffffc0202064:	76053503          	ld	a0,1888(a0) # ffffffffc02aa7c0 <pages>
ffffffffc0202068:	953e                	add	a0,a0,a5
ffffffffc020206a:	0141                	addi	sp,sp,16
ffffffffc020206c:	8082                	ret
ffffffffc020206e:	c99ff0ef          	jal	ra,ffffffffc0201d06 <pa2page.part.0>

ffffffffc0202072 <unmap_range>:
        tlb_invalidate(pgdir, la);
    }
}

void unmap_range(pde_t *pgdir, uintptr_t start, uintptr_t end)
{
ffffffffc0202072:	7159                	addi	sp,sp,-112
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202074:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202078:	f486                	sd	ra,104(sp)
ffffffffc020207a:	f0a2                	sd	s0,96(sp)
ffffffffc020207c:	eca6                	sd	s1,88(sp)
ffffffffc020207e:	e8ca                	sd	s2,80(sp)
ffffffffc0202080:	e4ce                	sd	s3,72(sp)
ffffffffc0202082:	e0d2                	sd	s4,64(sp)
ffffffffc0202084:	fc56                	sd	s5,56(sp)
ffffffffc0202086:	f85a                	sd	s6,48(sp)
ffffffffc0202088:	f45e                	sd	s7,40(sp)
ffffffffc020208a:	f062                	sd	s8,32(sp)
ffffffffc020208c:	ec66                	sd	s9,24(sp)
ffffffffc020208e:	e86a                	sd	s10,16(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202090:	17d2                	slli	a5,a5,0x34
ffffffffc0202092:	e3ed                	bnez	a5,ffffffffc0202174 <unmap_range+0x102>
    assert(USER_ACCESS(start, end));
ffffffffc0202094:	002007b7          	lui	a5,0x200
ffffffffc0202098:	842e                	mv	s0,a1
ffffffffc020209a:	0ef5ed63          	bltu	a1,a5,ffffffffc0202194 <unmap_range+0x122>
ffffffffc020209e:	8932                	mv	s2,a2
ffffffffc02020a0:	0ec5fa63          	bgeu	a1,a2,ffffffffc0202194 <unmap_range+0x122>
ffffffffc02020a4:	4785                	li	a5,1
ffffffffc02020a6:	07fe                	slli	a5,a5,0x1f
ffffffffc02020a8:	0ec7e663          	bltu	a5,a2,ffffffffc0202194 <unmap_range+0x122>
ffffffffc02020ac:	89aa                	mv	s3,a0
        }
        if (*ptep != 0)
        {
            page_remove_pte(pgdir, start, ptep);
        }
        start += PGSIZE;
ffffffffc02020ae:	6a05                	lui	s4,0x1
    if (PPN(pa) >= npage)
ffffffffc02020b0:	000a8c97          	auipc	s9,0xa8
ffffffffc02020b4:	708c8c93          	addi	s9,s9,1800 # ffffffffc02aa7b8 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc02020b8:	000a8c17          	auipc	s8,0xa8
ffffffffc02020bc:	708c0c13          	addi	s8,s8,1800 # ffffffffc02aa7c0 <pages>
ffffffffc02020c0:	fff80bb7          	lui	s7,0xfff80
        pmm_manager->free_pages(base, n);
ffffffffc02020c4:	000a8d17          	auipc	s10,0xa8
ffffffffc02020c8:	704d0d13          	addi	s10,s10,1796 # ffffffffc02aa7c8 <pmm_manager>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02020cc:	00200b37          	lui	s6,0x200
ffffffffc02020d0:	ffe00ab7          	lui	s5,0xffe00
        pte_t *ptep = get_pte(pgdir, start, 0);
ffffffffc02020d4:	4601                	li	a2,0
ffffffffc02020d6:	85a2                	mv	a1,s0
ffffffffc02020d8:	854e                	mv	a0,s3
ffffffffc02020da:	d1dff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
ffffffffc02020de:	84aa                	mv	s1,a0
        if (ptep == NULL)
ffffffffc02020e0:	cd29                	beqz	a0,ffffffffc020213a <unmap_range+0xc8>
        if (*ptep != 0)
ffffffffc02020e2:	611c                	ld	a5,0(a0)
ffffffffc02020e4:	e395                	bnez	a5,ffffffffc0202108 <unmap_range+0x96>
        start += PGSIZE;
ffffffffc02020e6:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc02020e8:	ff2466e3          	bltu	s0,s2,ffffffffc02020d4 <unmap_range+0x62>
}
ffffffffc02020ec:	70a6                	ld	ra,104(sp)
ffffffffc02020ee:	7406                	ld	s0,96(sp)
ffffffffc02020f0:	64e6                	ld	s1,88(sp)
ffffffffc02020f2:	6946                	ld	s2,80(sp)
ffffffffc02020f4:	69a6                	ld	s3,72(sp)
ffffffffc02020f6:	6a06                	ld	s4,64(sp)
ffffffffc02020f8:	7ae2                	ld	s5,56(sp)
ffffffffc02020fa:	7b42                	ld	s6,48(sp)
ffffffffc02020fc:	7ba2                	ld	s7,40(sp)
ffffffffc02020fe:	7c02                	ld	s8,32(sp)
ffffffffc0202100:	6ce2                	ld	s9,24(sp)
ffffffffc0202102:	6d42                	ld	s10,16(sp)
ffffffffc0202104:	6165                	addi	sp,sp,112
ffffffffc0202106:	8082                	ret
    if (*ptep & PTE_V)
ffffffffc0202108:	0017f713          	andi	a4,a5,1
ffffffffc020210c:	df69                	beqz	a4,ffffffffc02020e6 <unmap_range+0x74>
    if (PPN(pa) >= npage)
ffffffffc020210e:	000cb703          	ld	a4,0(s9)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202112:	078a                	slli	a5,a5,0x2
ffffffffc0202114:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202116:	08e7ff63          	bgeu	a5,a4,ffffffffc02021b4 <unmap_range+0x142>
    return &pages[PPN(pa) - nbase];
ffffffffc020211a:	000c3503          	ld	a0,0(s8)
ffffffffc020211e:	97de                	add	a5,a5,s7
ffffffffc0202120:	079a                	slli	a5,a5,0x6
ffffffffc0202122:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc0202124:	411c                	lw	a5,0(a0)
ffffffffc0202126:	fff7871b          	addiw	a4,a5,-1
ffffffffc020212a:	c118                	sw	a4,0(a0)
        if (page_ref(page) == 0)
ffffffffc020212c:	cf11                	beqz	a4,ffffffffc0202148 <unmap_range+0xd6>
        *ptep = 0;
ffffffffc020212e:	0004b023          	sd	zero,0(s1)

// invalidate a TLB entry, but only if the page tables being
// edited are the ones currently in use by the processor.
void tlb_invalidate(pde_t *pgdir, uintptr_t la)
{
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202132:	12040073          	sfence.vma	s0
        start += PGSIZE;
ffffffffc0202136:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc0202138:	bf45                	j	ffffffffc02020e8 <unmap_range+0x76>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc020213a:	945a                	add	s0,s0,s6
ffffffffc020213c:	01547433          	and	s0,s0,s5
    } while (start != 0 && start < end);
ffffffffc0202140:	d455                	beqz	s0,ffffffffc02020ec <unmap_range+0x7a>
ffffffffc0202142:	f92469e3          	bltu	s0,s2,ffffffffc02020d4 <unmap_range+0x62>
ffffffffc0202146:	b75d                	j	ffffffffc02020ec <unmap_range+0x7a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202148:	100027f3          	csrr	a5,sstatus
ffffffffc020214c:	8b89                	andi	a5,a5,2
ffffffffc020214e:	e799                	bnez	a5,ffffffffc020215c <unmap_range+0xea>
        pmm_manager->free_pages(base, n);
ffffffffc0202150:	000d3783          	ld	a5,0(s10)
ffffffffc0202154:	4585                	li	a1,1
ffffffffc0202156:	739c                	ld	a5,32(a5)
ffffffffc0202158:	9782                	jalr	a5
    if (flag)
ffffffffc020215a:	bfd1                	j	ffffffffc020212e <unmap_range+0xbc>
ffffffffc020215c:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020215e:	817fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202162:	000d3783          	ld	a5,0(s10)
ffffffffc0202166:	6522                	ld	a0,8(sp)
ffffffffc0202168:	4585                	li	a1,1
ffffffffc020216a:	739c                	ld	a5,32(a5)
ffffffffc020216c:	9782                	jalr	a5
        intr_enable();
ffffffffc020216e:	801fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202172:	bf75                	j	ffffffffc020212e <unmap_range+0xbc>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202174:	00004697          	auipc	a3,0x4
ffffffffc0202178:	49468693          	addi	a3,a3,1172 # ffffffffc0206608 <default_pmm_manager+0x160>
ffffffffc020217c:	00004617          	auipc	a2,0x4
ffffffffc0202180:	f7c60613          	addi	a2,a2,-132 # ffffffffc02060f8 <commands+0x748>
ffffffffc0202184:	13500593          	li	a1,309
ffffffffc0202188:	00004517          	auipc	a0,0x4
ffffffffc020218c:	47050513          	addi	a0,a0,1136 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0202190:	abefe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc0202194:	00004697          	auipc	a3,0x4
ffffffffc0202198:	4a468693          	addi	a3,a3,1188 # ffffffffc0206638 <default_pmm_manager+0x190>
ffffffffc020219c:	00004617          	auipc	a2,0x4
ffffffffc02021a0:	f5c60613          	addi	a2,a2,-164 # ffffffffc02060f8 <commands+0x748>
ffffffffc02021a4:	13600593          	li	a1,310
ffffffffc02021a8:	00004517          	auipc	a0,0x4
ffffffffc02021ac:	45050513          	addi	a0,a0,1104 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02021b0:	a9efe0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02021b4:	b53ff0ef          	jal	ra,ffffffffc0201d06 <pa2page.part.0>

ffffffffc02021b8 <exit_range>:
{
ffffffffc02021b8:	7119                	addi	sp,sp,-128
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02021ba:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc02021be:	fc86                	sd	ra,120(sp)
ffffffffc02021c0:	f8a2                	sd	s0,112(sp)
ffffffffc02021c2:	f4a6                	sd	s1,104(sp)
ffffffffc02021c4:	f0ca                	sd	s2,96(sp)
ffffffffc02021c6:	ecce                	sd	s3,88(sp)
ffffffffc02021c8:	e8d2                	sd	s4,80(sp)
ffffffffc02021ca:	e4d6                	sd	s5,72(sp)
ffffffffc02021cc:	e0da                	sd	s6,64(sp)
ffffffffc02021ce:	fc5e                	sd	s7,56(sp)
ffffffffc02021d0:	f862                	sd	s8,48(sp)
ffffffffc02021d2:	f466                	sd	s9,40(sp)
ffffffffc02021d4:	f06a                	sd	s10,32(sp)
ffffffffc02021d6:	ec6e                	sd	s11,24(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02021d8:	17d2                	slli	a5,a5,0x34
ffffffffc02021da:	20079a63          	bnez	a5,ffffffffc02023ee <exit_range+0x236>
    assert(USER_ACCESS(start, end));
ffffffffc02021de:	002007b7          	lui	a5,0x200
ffffffffc02021e2:	24f5e463          	bltu	a1,a5,ffffffffc020242a <exit_range+0x272>
ffffffffc02021e6:	8ab2                	mv	s5,a2
ffffffffc02021e8:	24c5f163          	bgeu	a1,a2,ffffffffc020242a <exit_range+0x272>
ffffffffc02021ec:	4785                	li	a5,1
ffffffffc02021ee:	07fe                	slli	a5,a5,0x1f
ffffffffc02021f0:	22c7ed63          	bltu	a5,a2,ffffffffc020242a <exit_range+0x272>
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc02021f4:	c00009b7          	lui	s3,0xc0000
ffffffffc02021f8:	0135f9b3          	and	s3,a1,s3
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc02021fc:	ffe00937          	lui	s2,0xffe00
ffffffffc0202200:	400007b7          	lui	a5,0x40000
    return KADDR(page2pa(page));
ffffffffc0202204:	5cfd                	li	s9,-1
ffffffffc0202206:	8c2a                	mv	s8,a0
ffffffffc0202208:	0125f933          	and	s2,a1,s2
ffffffffc020220c:	99be                	add	s3,s3,a5
    if (PPN(pa) >= npage)
ffffffffc020220e:	000a8d17          	auipc	s10,0xa8
ffffffffc0202212:	5aad0d13          	addi	s10,s10,1450 # ffffffffc02aa7b8 <npage>
    return KADDR(page2pa(page));
ffffffffc0202216:	00ccdc93          	srli	s9,s9,0xc
    return &pages[PPN(pa) - nbase];
ffffffffc020221a:	000a8717          	auipc	a4,0xa8
ffffffffc020221e:	5a670713          	addi	a4,a4,1446 # ffffffffc02aa7c0 <pages>
        pmm_manager->free_pages(base, n);
ffffffffc0202222:	000a8d97          	auipc	s11,0xa8
ffffffffc0202226:	5a6d8d93          	addi	s11,s11,1446 # ffffffffc02aa7c8 <pmm_manager>
        pde1 = pgdir[PDX1(d1start)];
ffffffffc020222a:	c0000437          	lui	s0,0xc0000
ffffffffc020222e:	944e                	add	s0,s0,s3
ffffffffc0202230:	8079                	srli	s0,s0,0x1e
ffffffffc0202232:	1ff47413          	andi	s0,s0,511
ffffffffc0202236:	040e                	slli	s0,s0,0x3
ffffffffc0202238:	9462                	add	s0,s0,s8
ffffffffc020223a:	00043a03          	ld	s4,0(s0) # ffffffffc0000000 <_binary_obj___user_exit_out_size+0xffffffffbfff4ed0>
        if (pde1 & PTE_V)
ffffffffc020223e:	001a7793          	andi	a5,s4,1
ffffffffc0202242:	eb99                	bnez	a5,ffffffffc0202258 <exit_range+0xa0>
    } while (d1start != 0 && d1start < end);
ffffffffc0202244:	12098463          	beqz	s3,ffffffffc020236c <exit_range+0x1b4>
ffffffffc0202248:	400007b7          	lui	a5,0x40000
ffffffffc020224c:	97ce                	add	a5,a5,s3
ffffffffc020224e:	894e                	mv	s2,s3
ffffffffc0202250:	1159fe63          	bgeu	s3,s5,ffffffffc020236c <exit_range+0x1b4>
ffffffffc0202254:	89be                	mv	s3,a5
ffffffffc0202256:	bfd1                	j	ffffffffc020222a <exit_range+0x72>
    if (PPN(pa) >= npage)
ffffffffc0202258:	000d3783          	ld	a5,0(s10)
    return pa2page(PDE_ADDR(pde));
ffffffffc020225c:	0a0a                	slli	s4,s4,0x2
ffffffffc020225e:	00ca5a13          	srli	s4,s4,0xc
    if (PPN(pa) >= npage)
ffffffffc0202262:	1cfa7263          	bgeu	s4,a5,ffffffffc0202426 <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202266:	fff80637          	lui	a2,0xfff80
ffffffffc020226a:	9652                	add	a2,a2,s4
    return page - pages + nbase;
ffffffffc020226c:	000806b7          	lui	a3,0x80
ffffffffc0202270:	96b2                	add	a3,a3,a2
    return KADDR(page2pa(page));
ffffffffc0202272:	0196f5b3          	and	a1,a3,s9
    return &pages[PPN(pa) - nbase];
ffffffffc0202276:	061a                	slli	a2,a2,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202278:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020227a:	18f5fa63          	bgeu	a1,a5,ffffffffc020240e <exit_range+0x256>
ffffffffc020227e:	000a8817          	auipc	a6,0xa8
ffffffffc0202282:	55a80813          	addi	a6,a6,1370 # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc0202286:	00083b03          	ld	s6,0(a6)
            free_pd0 = 1;
ffffffffc020228a:	4b85                	li	s7,1
    return &pages[PPN(pa) - nbase];
ffffffffc020228c:	fff80e37          	lui	t3,0xfff80
    return KADDR(page2pa(page));
ffffffffc0202290:	9b36                	add	s6,s6,a3
    return page - pages + nbase;
ffffffffc0202292:	00080337          	lui	t1,0x80
ffffffffc0202296:	6885                	lui	a7,0x1
ffffffffc0202298:	a819                	j	ffffffffc02022ae <exit_range+0xf6>
                    free_pd0 = 0;
ffffffffc020229a:	4b81                	li	s7,0
                d0start += PTSIZE;
ffffffffc020229c:	002007b7          	lui	a5,0x200
ffffffffc02022a0:	993e                	add	s2,s2,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc02022a2:	08090c63          	beqz	s2,ffffffffc020233a <exit_range+0x182>
ffffffffc02022a6:	09397a63          	bgeu	s2,s3,ffffffffc020233a <exit_range+0x182>
ffffffffc02022aa:	0f597063          	bgeu	s2,s5,ffffffffc020238a <exit_range+0x1d2>
                pde0 = pd0[PDX0(d0start)];
ffffffffc02022ae:	01595493          	srli	s1,s2,0x15
ffffffffc02022b2:	1ff4f493          	andi	s1,s1,511
ffffffffc02022b6:	048e                	slli	s1,s1,0x3
ffffffffc02022b8:	94da                	add	s1,s1,s6
ffffffffc02022ba:	609c                	ld	a5,0(s1)
                if (pde0 & PTE_V)
ffffffffc02022bc:	0017f693          	andi	a3,a5,1
ffffffffc02022c0:	dee9                	beqz	a3,ffffffffc020229a <exit_range+0xe2>
    if (PPN(pa) >= npage)
ffffffffc02022c2:	000d3583          	ld	a1,0(s10)
    return pa2page(PDE_ADDR(pde));
ffffffffc02022c6:	078a                	slli	a5,a5,0x2
ffffffffc02022c8:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02022ca:	14b7fe63          	bgeu	a5,a1,ffffffffc0202426 <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc02022ce:	97f2                	add	a5,a5,t3
    return page - pages + nbase;
ffffffffc02022d0:	006786b3          	add	a3,a5,t1
    return KADDR(page2pa(page));
ffffffffc02022d4:	0196feb3          	and	t4,a3,s9
    return &pages[PPN(pa) - nbase];
ffffffffc02022d8:	00679513          	slli	a0,a5,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc02022dc:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02022de:	12bef863          	bgeu	t4,a1,ffffffffc020240e <exit_range+0x256>
ffffffffc02022e2:	00083783          	ld	a5,0(a6)
ffffffffc02022e6:	96be                	add	a3,a3,a5
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc02022e8:	011685b3          	add	a1,a3,a7
                        if (pt[i] & PTE_V)
ffffffffc02022ec:	629c                	ld	a5,0(a3)
ffffffffc02022ee:	8b85                	andi	a5,a5,1
ffffffffc02022f0:	f7d5                	bnez	a5,ffffffffc020229c <exit_range+0xe4>
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc02022f2:	06a1                	addi	a3,a3,8
ffffffffc02022f4:	fed59ce3          	bne	a1,a3,ffffffffc02022ec <exit_range+0x134>
    return &pages[PPN(pa) - nbase];
ffffffffc02022f8:	631c                	ld	a5,0(a4)
ffffffffc02022fa:	953e                	add	a0,a0,a5
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02022fc:	100027f3          	csrr	a5,sstatus
ffffffffc0202300:	8b89                	andi	a5,a5,2
ffffffffc0202302:	e7d9                	bnez	a5,ffffffffc0202390 <exit_range+0x1d8>
        pmm_manager->free_pages(base, n);
ffffffffc0202304:	000db783          	ld	a5,0(s11)
ffffffffc0202308:	4585                	li	a1,1
ffffffffc020230a:	e032                	sd	a2,0(sp)
ffffffffc020230c:	739c                	ld	a5,32(a5)
ffffffffc020230e:	9782                	jalr	a5
    if (flag)
ffffffffc0202310:	6602                	ld	a2,0(sp)
ffffffffc0202312:	000a8817          	auipc	a6,0xa8
ffffffffc0202316:	4c680813          	addi	a6,a6,1222 # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc020231a:	fff80e37          	lui	t3,0xfff80
ffffffffc020231e:	00080337          	lui	t1,0x80
ffffffffc0202322:	6885                	lui	a7,0x1
ffffffffc0202324:	000a8717          	auipc	a4,0xa8
ffffffffc0202328:	49c70713          	addi	a4,a4,1180 # ffffffffc02aa7c0 <pages>
                        pd0[PDX0(d0start)] = 0;
ffffffffc020232c:	0004b023          	sd	zero,0(s1)
                d0start += PTSIZE;
ffffffffc0202330:	002007b7          	lui	a5,0x200
ffffffffc0202334:	993e                	add	s2,s2,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc0202336:	f60918e3          	bnez	s2,ffffffffc02022a6 <exit_range+0xee>
            if (free_pd0)
ffffffffc020233a:	f00b85e3          	beqz	s7,ffffffffc0202244 <exit_range+0x8c>
    if (PPN(pa) >= npage)
ffffffffc020233e:	000d3783          	ld	a5,0(s10)
ffffffffc0202342:	0efa7263          	bgeu	s4,a5,ffffffffc0202426 <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202346:	6308                	ld	a0,0(a4)
ffffffffc0202348:	9532                	add	a0,a0,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020234a:	100027f3          	csrr	a5,sstatus
ffffffffc020234e:	8b89                	andi	a5,a5,2
ffffffffc0202350:	efad                	bnez	a5,ffffffffc02023ca <exit_range+0x212>
        pmm_manager->free_pages(base, n);
ffffffffc0202352:	000db783          	ld	a5,0(s11)
ffffffffc0202356:	4585                	li	a1,1
ffffffffc0202358:	739c                	ld	a5,32(a5)
ffffffffc020235a:	9782                	jalr	a5
ffffffffc020235c:	000a8717          	auipc	a4,0xa8
ffffffffc0202360:	46470713          	addi	a4,a4,1124 # ffffffffc02aa7c0 <pages>
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202364:	00043023          	sd	zero,0(s0)
    } while (d1start != 0 && d1start < end);
ffffffffc0202368:	ee0990e3          	bnez	s3,ffffffffc0202248 <exit_range+0x90>
}
ffffffffc020236c:	70e6                	ld	ra,120(sp)
ffffffffc020236e:	7446                	ld	s0,112(sp)
ffffffffc0202370:	74a6                	ld	s1,104(sp)
ffffffffc0202372:	7906                	ld	s2,96(sp)
ffffffffc0202374:	69e6                	ld	s3,88(sp)
ffffffffc0202376:	6a46                	ld	s4,80(sp)
ffffffffc0202378:	6aa6                	ld	s5,72(sp)
ffffffffc020237a:	6b06                	ld	s6,64(sp)
ffffffffc020237c:	7be2                	ld	s7,56(sp)
ffffffffc020237e:	7c42                	ld	s8,48(sp)
ffffffffc0202380:	7ca2                	ld	s9,40(sp)
ffffffffc0202382:	7d02                	ld	s10,32(sp)
ffffffffc0202384:	6de2                	ld	s11,24(sp)
ffffffffc0202386:	6109                	addi	sp,sp,128
ffffffffc0202388:	8082                	ret
            if (free_pd0)
ffffffffc020238a:	ea0b8fe3          	beqz	s7,ffffffffc0202248 <exit_range+0x90>
ffffffffc020238e:	bf45                	j	ffffffffc020233e <exit_range+0x186>
ffffffffc0202390:	e032                	sd	a2,0(sp)
        intr_disable();
ffffffffc0202392:	e42a                	sd	a0,8(sp)
ffffffffc0202394:	de0fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202398:	000db783          	ld	a5,0(s11)
ffffffffc020239c:	6522                	ld	a0,8(sp)
ffffffffc020239e:	4585                	li	a1,1
ffffffffc02023a0:	739c                	ld	a5,32(a5)
ffffffffc02023a2:	9782                	jalr	a5
        intr_enable();
ffffffffc02023a4:	dcafe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02023a8:	6602                	ld	a2,0(sp)
ffffffffc02023aa:	000a8717          	auipc	a4,0xa8
ffffffffc02023ae:	41670713          	addi	a4,a4,1046 # ffffffffc02aa7c0 <pages>
ffffffffc02023b2:	6885                	lui	a7,0x1
ffffffffc02023b4:	00080337          	lui	t1,0x80
ffffffffc02023b8:	fff80e37          	lui	t3,0xfff80
ffffffffc02023bc:	000a8817          	auipc	a6,0xa8
ffffffffc02023c0:	41c80813          	addi	a6,a6,1052 # ffffffffc02aa7d8 <va_pa_offset>
                        pd0[PDX0(d0start)] = 0;
ffffffffc02023c4:	0004b023          	sd	zero,0(s1)
ffffffffc02023c8:	b7a5                	j	ffffffffc0202330 <exit_range+0x178>
ffffffffc02023ca:	e02a                	sd	a0,0(sp)
        intr_disable();
ffffffffc02023cc:	da8fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02023d0:	000db783          	ld	a5,0(s11)
ffffffffc02023d4:	6502                	ld	a0,0(sp)
ffffffffc02023d6:	4585                	li	a1,1
ffffffffc02023d8:	739c                	ld	a5,32(a5)
ffffffffc02023da:	9782                	jalr	a5
        intr_enable();
ffffffffc02023dc:	d92fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02023e0:	000a8717          	auipc	a4,0xa8
ffffffffc02023e4:	3e070713          	addi	a4,a4,992 # ffffffffc02aa7c0 <pages>
                pgdir[PDX1(d1start)] = 0;
ffffffffc02023e8:	00043023          	sd	zero,0(s0)
ffffffffc02023ec:	bfb5                	j	ffffffffc0202368 <exit_range+0x1b0>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02023ee:	00004697          	auipc	a3,0x4
ffffffffc02023f2:	21a68693          	addi	a3,a3,538 # ffffffffc0206608 <default_pmm_manager+0x160>
ffffffffc02023f6:	00004617          	auipc	a2,0x4
ffffffffc02023fa:	d0260613          	addi	a2,a2,-766 # ffffffffc02060f8 <commands+0x748>
ffffffffc02023fe:	14a00593          	li	a1,330
ffffffffc0202402:	00004517          	auipc	a0,0x4
ffffffffc0202406:	1f650513          	addi	a0,a0,502 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc020240a:	844fe0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc020240e:	00004617          	auipc	a2,0x4
ffffffffc0202412:	0d260613          	addi	a2,a2,210 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0202416:	07100593          	li	a1,113
ffffffffc020241a:	00004517          	auipc	a0,0x4
ffffffffc020241e:	0ee50513          	addi	a0,a0,238 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0202422:	82cfe0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202426:	8e1ff0ef          	jal	ra,ffffffffc0201d06 <pa2page.part.0>
    assert(USER_ACCESS(start, end));
ffffffffc020242a:	00004697          	auipc	a3,0x4
ffffffffc020242e:	20e68693          	addi	a3,a3,526 # ffffffffc0206638 <default_pmm_manager+0x190>
ffffffffc0202432:	00004617          	auipc	a2,0x4
ffffffffc0202436:	cc660613          	addi	a2,a2,-826 # ffffffffc02060f8 <commands+0x748>
ffffffffc020243a:	14b00593          	li	a1,331
ffffffffc020243e:	00004517          	auipc	a0,0x4
ffffffffc0202442:	1ba50513          	addi	a0,a0,442 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0202446:	808fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020244a <page_insert>:
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc020244a:	01e65793          	srli	a5,a2,0x1e
{
ffffffffc020244e:	7179                	addi	sp,sp,-48
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0202450:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0202454:	e44e                	sd	s3,8(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0202456:	078e                	slli	a5,a5,0x3
{
ffffffffc0202458:	89b2                	mv	s3,a2
ffffffffc020245a:	f022                	sd	s0,32(sp)
ffffffffc020245c:	e84a                	sd	s2,16(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc020245e:	00f50433          	add	s0,a0,a5
{
ffffffffc0202462:	892e                	mv	s2,a1
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202464:	4605                	li	a2,1
ffffffffc0202466:	85ce                	mv	a1,s3
{
ffffffffc0202468:	ec26                	sd	s1,24(sp)
ffffffffc020246a:	e052                	sd	s4,0(sp)
ffffffffc020246c:	f406                	sd	ra,40(sp)
    bool had_pdep1 = (*pdep1 & PTE_V) != 0;
ffffffffc020246e:	00043a03          	ld	s4,0(s0)
{
ffffffffc0202472:	84b6                	mv	s1,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202474:	983ff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
    if (ptep == NULL)
ffffffffc0202478:	cd4d                	beqz	a0,ffffffffc0202532 <page_insert+0xe8>
    if (*ptep & PTE_V)
ffffffffc020247a:	611c                	ld	a5,0(a0)
ffffffffc020247c:	0017f713          	andi	a4,a5,1
ffffffffc0202480:	ef29                	bnez	a4,ffffffffc02024da <page_insert+0x90>
    return &pages[PPN(pa) - nbase];
ffffffffc0202482:	000a8797          	auipc	a5,0xa8
ffffffffc0202486:	33e7b783          	ld	a5,830(a5) # ffffffffc02aa7c0 <pages>
    struct Page *old_page = NULL;
ffffffffc020248a:	4401                	li	s0,0
    if (old_page != page)
ffffffffc020248c:	01240763          	beq	s0,s2,ffffffffc020249a <page_insert+0x50>
    page->ref += 1;
ffffffffc0202490:	00092703          	lw	a4,0(s2) # ffffffffffe00000 <end+0x3fb55804>
ffffffffc0202494:	2705                	addiw	a4,a4,1
ffffffffc0202496:	00e92023          	sw	a4,0(s2)
    return page - pages + nbase;
ffffffffc020249a:	40f907b3          	sub	a5,s2,a5
ffffffffc020249e:	000806b7          	lui	a3,0x80
ffffffffc02024a2:	8799                	srai	a5,a5,0x6
ffffffffc02024a4:	97b6                	add	a5,a5,a3
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc02024a6:	07aa                	slli	a5,a5,0xa
ffffffffc02024a8:	0097e6b3          	or	a3,a5,s1
ffffffffc02024ac:	0016e693          	ori	a3,a3,1
    *ptep = pte_create(page2ppn(page), perm);
ffffffffc02024b0:	e114                	sd	a3,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02024b2:	12098073          	sfence.vma	s3
    if (old_page != NULL && old_page != page && page_ref_dec(old_page) == 0)
ffffffffc02024b6:	c801                	beqz	s0,ffffffffc02024c6 <page_insert+0x7c>
ffffffffc02024b8:	01240763          	beq	s0,s2,ffffffffc02024c6 <page_insert+0x7c>
    page->ref -= 1;
ffffffffc02024bc:	401c                	lw	a5,0(s0)
ffffffffc02024be:	fff7849b          	addiw	s1,a5,-1
ffffffffc02024c2:	c004                	sw	s1,0(s0)
ffffffffc02024c4:	cc8d                	beqz	s1,ffffffffc02024fe <page_insert+0xb4>
    return 0;
ffffffffc02024c6:	4481                	li	s1,0
}
ffffffffc02024c8:	70a2                	ld	ra,40(sp)
ffffffffc02024ca:	7402                	ld	s0,32(sp)
ffffffffc02024cc:	6942                	ld	s2,16(sp)
ffffffffc02024ce:	69a2                	ld	s3,8(sp)
ffffffffc02024d0:	6a02                	ld	s4,0(sp)
ffffffffc02024d2:	8526                	mv	a0,s1
ffffffffc02024d4:	64e2                	ld	s1,24(sp)
ffffffffc02024d6:	6145                	addi	sp,sp,48
ffffffffc02024d8:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02024da:	078a                	slli	a5,a5,0x2
ffffffffc02024dc:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02024de:	000a8717          	auipc	a4,0xa8
ffffffffc02024e2:	2da73703          	ld	a4,730(a4) # ffffffffc02aa7b8 <npage>
ffffffffc02024e6:	08e7fc63          	bgeu	a5,a4,ffffffffc020257e <page_insert+0x134>
    return &pages[PPN(pa) - nbase];
ffffffffc02024ea:	fff80437          	lui	s0,0xfff80
ffffffffc02024ee:	943e                	add	s0,s0,a5
ffffffffc02024f0:	041a                	slli	s0,s0,0x6
ffffffffc02024f2:	000a8797          	auipc	a5,0xa8
ffffffffc02024f6:	2ce7b783          	ld	a5,718(a5) # ffffffffc02aa7c0 <pages>
ffffffffc02024fa:	943e                	add	s0,s0,a5
ffffffffc02024fc:	bf41                	j	ffffffffc020248c <page_insert+0x42>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02024fe:	100027f3          	csrr	a5,sstatus
ffffffffc0202502:	8b89                	andi	a5,a5,2
ffffffffc0202504:	eb91                	bnez	a5,ffffffffc0202518 <page_insert+0xce>
        pmm_manager->free_pages(base, n);
ffffffffc0202506:	000a8797          	auipc	a5,0xa8
ffffffffc020250a:	2c27b783          	ld	a5,706(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc020250e:	739c                	ld	a5,32(a5)
ffffffffc0202510:	4585                	li	a1,1
ffffffffc0202512:	8522                	mv	a0,s0
ffffffffc0202514:	9782                	jalr	a5
    if (flag)
ffffffffc0202516:	bf4d                	j	ffffffffc02024c8 <page_insert+0x7e>
        intr_disable();
ffffffffc0202518:	c5cfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020251c:	000a8797          	auipc	a5,0xa8
ffffffffc0202520:	2ac7b783          	ld	a5,684(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0202524:	739c                	ld	a5,32(a5)
ffffffffc0202526:	4585                	li	a1,1
ffffffffc0202528:	8522                	mv	a0,s0
ffffffffc020252a:	9782                	jalr	a5
        intr_enable();
ffffffffc020252c:	c42fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202530:	bf61                	j	ffffffffc02024c8 <page_insert+0x7e>
    bool had_pdep1 = (*pdep1 & PTE_V) != 0;
ffffffffc0202532:	001a7a13          	andi	s4,s4,1
        if (!had_pdep1 && (*pdep1 & PTE_V))
ffffffffc0202536:	040a1263          	bnez	s4,ffffffffc020257a <page_insert+0x130>
ffffffffc020253a:	601c                	ld	a5,0(s0)
        return -E_NO_MEM;
ffffffffc020253c:	54f1                	li	s1,-4
        if (!had_pdep1 && (*pdep1 & PTE_V))
ffffffffc020253e:	0017f713          	andi	a4,a5,1
ffffffffc0202542:	d359                	beqz	a4,ffffffffc02024c8 <page_insert+0x7e>
    return pa2page(PDE_ADDR(pde));
ffffffffc0202544:	078a                	slli	a5,a5,0x2
ffffffffc0202546:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202548:	000a8717          	auipc	a4,0xa8
ffffffffc020254c:	27073703          	ld	a4,624(a4) # ffffffffc02aa7b8 <npage>
ffffffffc0202550:	02e7f763          	bgeu	a5,a4,ffffffffc020257e <page_insert+0x134>
    return &pages[PPN(pa) - nbase];
ffffffffc0202554:	fff80737          	lui	a4,0xfff80
ffffffffc0202558:	97ba                	add	a5,a5,a4
ffffffffc020255a:	000a8517          	auipc	a0,0xa8
ffffffffc020255e:	26653503          	ld	a0,614(a0) # ffffffffc02aa7c0 <pages>
ffffffffc0202562:	079a                	slli	a5,a5,0x6
ffffffffc0202564:	953e                	add	a0,a0,a5
            *pdep1 = 0;
ffffffffc0202566:	00043023          	sd	zero,0(s0) # fffffffffff80000 <end+0x3fcd5804>
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020256a:	12098073          	sfence.vma	s3
            free_page(table);
ffffffffc020256e:	4585                	li	a1,1
    page->ref = val;
ffffffffc0202570:	00052023          	sw	zero,0(a0)
ffffffffc0202574:	809ff0ef          	jal	ra,ffffffffc0201d7c <free_pages>
ffffffffc0202578:	bf81                	j	ffffffffc02024c8 <page_insert+0x7e>
        return -E_NO_MEM;
ffffffffc020257a:	54f1                	li	s1,-4
ffffffffc020257c:	b7b1                	j	ffffffffc02024c8 <page_insert+0x7e>
ffffffffc020257e:	f88ff0ef          	jal	ra,ffffffffc0201d06 <pa2page.part.0>

ffffffffc0202582 <copy_range>:
{
ffffffffc0202582:	7119                	addi	sp,sp,-128
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202584:	00d667b3          	or	a5,a2,a3
{
ffffffffc0202588:	fc86                	sd	ra,120(sp)
ffffffffc020258a:	f8a2                	sd	s0,112(sp)
ffffffffc020258c:	f4a6                	sd	s1,104(sp)
ffffffffc020258e:	f0ca                	sd	s2,96(sp)
ffffffffc0202590:	ecce                	sd	s3,88(sp)
ffffffffc0202592:	e8d2                	sd	s4,80(sp)
ffffffffc0202594:	e4d6                	sd	s5,72(sp)
ffffffffc0202596:	e0da                	sd	s6,64(sp)
ffffffffc0202598:	fc5e                	sd	s7,56(sp)
ffffffffc020259a:	f862                	sd	s8,48(sp)
ffffffffc020259c:	f466                	sd	s9,40(sp)
ffffffffc020259e:	f06a                	sd	s10,32(sp)
ffffffffc02025a0:	ec6e                	sd	s11,24(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02025a2:	17d2                	slli	a5,a5,0x34
ffffffffc02025a4:	1e079763          	bnez	a5,ffffffffc0202792 <copy_range+0x210>
    assert(USER_ACCESS(start, end));
ffffffffc02025a8:	002007b7          	lui	a5,0x200
ffffffffc02025ac:	8432                	mv	s0,a2
ffffffffc02025ae:	16f66c63          	bltu	a2,a5,ffffffffc0202726 <copy_range+0x1a4>
ffffffffc02025b2:	84b6                	mv	s1,a3
ffffffffc02025b4:	16d67963          	bgeu	a2,a3,ffffffffc0202726 <copy_range+0x1a4>
ffffffffc02025b8:	4785                	li	a5,1
ffffffffc02025ba:	07fe                	slli	a5,a5,0x1f
ffffffffc02025bc:	16d7e563          	bltu	a5,a3,ffffffffc0202726 <copy_range+0x1a4>
    return KADDR(page2pa(page));
ffffffffc02025c0:	5c7d                	li	s8,-1
ffffffffc02025c2:	00cc5793          	srli	a5,s8,0xc
ffffffffc02025c6:	8baa                	mv	s7,a0
ffffffffc02025c8:	892e                	mv	s2,a1
ffffffffc02025ca:	8b3a                	mv	s6,a4
        start += PGSIZE;
ffffffffc02025cc:	6985                	lui	s3,0x1
    if (PPN(pa) >= npage)
ffffffffc02025ce:	000a8a97          	auipc	s5,0xa8
ffffffffc02025d2:	1eaa8a93          	addi	s5,s5,490 # ffffffffc02aa7b8 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc02025d6:	000a8a17          	auipc	s4,0xa8
ffffffffc02025da:	1eaa0a13          	addi	s4,s4,490 # ffffffffc02aa7c0 <pages>
ffffffffc02025de:	fff80cb7          	lui	s9,0xfff80
    return KADDR(page2pa(page));
ffffffffc02025e2:	e03e                	sd	a5,0(sp)
        page = pmm_manager->alloc_pages(n);
ffffffffc02025e4:	000a8d17          	auipc	s10,0xa8
ffffffffc02025e8:	1e4d0d13          	addi	s10,s10,484 # ffffffffc02aa7c8 <pmm_manager>
        pte_t *ptep = get_pte(from, start, 0);
ffffffffc02025ec:	4601                	li	a2,0
ffffffffc02025ee:	85a2                	mv	a1,s0
ffffffffc02025f0:	854a                	mv	a0,s2
ffffffffc02025f2:	805ff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
        if (ptep == NULL)
ffffffffc02025f6:	c125                	beqz	a0,ffffffffc0202656 <copy_range+0xd4>
        if (*ptep & PTE_V)
ffffffffc02025f8:	6114                	ld	a3,0(a0)
ffffffffc02025fa:	0016f793          	andi	a5,a3,1
ffffffffc02025fe:	e785                	bnez	a5,ffffffffc0202626 <copy_range+0xa4>
        start += PGSIZE;
ffffffffc0202600:	944e                	add	s0,s0,s3
    } while (start != 0 && start < end);
ffffffffc0202602:	fe9465e3          	bltu	s0,s1,ffffffffc02025ec <copy_range+0x6a>
    return 0;
ffffffffc0202606:	4501                	li	a0,0
}
ffffffffc0202608:	70e6                	ld	ra,120(sp)
ffffffffc020260a:	7446                	ld	s0,112(sp)
ffffffffc020260c:	74a6                	ld	s1,104(sp)
ffffffffc020260e:	7906                	ld	s2,96(sp)
ffffffffc0202610:	69e6                	ld	s3,88(sp)
ffffffffc0202612:	6a46                	ld	s4,80(sp)
ffffffffc0202614:	6aa6                	ld	s5,72(sp)
ffffffffc0202616:	6b06                	ld	s6,64(sp)
ffffffffc0202618:	7be2                	ld	s7,56(sp)
ffffffffc020261a:	7c42                	ld	s8,48(sp)
ffffffffc020261c:	7ca2                	ld	s9,40(sp)
ffffffffc020261e:	7d02                	ld	s10,32(sp)
ffffffffc0202620:	6de2                	ld	s11,24(sp)
ffffffffc0202622:	6109                	addi	sp,sp,128
ffffffffc0202624:	8082                	ret
    if (PPN(pa) >= npage)
ffffffffc0202626:	000ab703          	ld	a4,0(s5)
    return pa2page(PTE_ADDR(pte));
ffffffffc020262a:	00269793          	slli	a5,a3,0x2
ffffffffc020262e:	83b1                	srli	a5,a5,0xc
            uint32_t perm = (*ptep & PTE_USER);
ffffffffc0202630:	01f6fc13          	andi	s8,a3,31
    if (PPN(pa) >= npage)
ffffffffc0202634:	14e7f363          	bgeu	a5,a4,ffffffffc020277a <copy_range+0x1f8>
    return &pages[PPN(pa) - nbase];
ffffffffc0202638:	000a3583          	ld	a1,0(s4)
ffffffffc020263c:	97e6                	add	a5,a5,s9
ffffffffc020263e:	079a                	slli	a5,a5,0x6
ffffffffc0202640:	95be                	add	a1,a1,a5
            if (share)
ffffffffc0202642:	020b0463          	beqz	s6,ffffffffc020266a <copy_range+0xe8>
                if (page_insert(to, page, start, perm) != 0)
ffffffffc0202646:	86e2                	mv	a3,s8
ffffffffc0202648:	8622                	mv	a2,s0
ffffffffc020264a:	855e                	mv	a0,s7
ffffffffc020264c:	dffff0ef          	jal	ra,ffffffffc020244a <page_insert>
ffffffffc0202650:	d945                	beqz	a0,ffffffffc0202600 <copy_range+0x7e>
                    return -E_NO_MEM;
ffffffffc0202652:	5571                	li	a0,-4
ffffffffc0202654:	bf55                	j	ffffffffc0202608 <copy_range+0x86>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202656:	00200637          	lui	a2,0x200
ffffffffc020265a:	9432                	add	s0,s0,a2
ffffffffc020265c:	ffe00637          	lui	a2,0xffe00
ffffffffc0202660:	8c71                	and	s0,s0,a2
    } while (start != 0 && start < end);
ffffffffc0202662:	d055                	beqz	s0,ffffffffc0202606 <copy_range+0x84>
ffffffffc0202664:	f89464e3          	bltu	s0,s1,ffffffffc02025ec <copy_range+0x6a>
ffffffffc0202668:	bf79                	j	ffffffffc0202606 <copy_range+0x84>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020266a:	10002773          	csrr	a4,sstatus
ffffffffc020266e:	8b09                	andi	a4,a4,2
ffffffffc0202670:	e42e                	sd	a1,8(sp)
ffffffffc0202672:	e351                	bnez	a4,ffffffffc02026f6 <copy_range+0x174>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202674:	000d3783          	ld	a5,0(s10)
ffffffffc0202678:	4505                	li	a0,1
ffffffffc020267a:	6f9c                	ld	a5,24(a5)
ffffffffc020267c:	9782                	jalr	a5
ffffffffc020267e:	65a2                	ld	a1,8(sp)
ffffffffc0202680:	8daa                	mv	s11,a0
                if ((npage = alloc_page()) == NULL)
ffffffffc0202682:	fc0d88e3          	beqz	s11,ffffffffc0202652 <copy_range+0xd0>
    return page - pages + nbase;
ffffffffc0202686:	000a3783          	ld	a5,0(s4)
    return KADDR(page2pa(page));
ffffffffc020268a:	6682                	ld	a3,0(sp)
    return page - pages + nbase;
ffffffffc020268c:	00080537          	lui	a0,0x80
ffffffffc0202690:	40fd8733          	sub	a4,s11,a5
ffffffffc0202694:	8719                	srai	a4,a4,0x6
    return KADDR(page2pa(page));
ffffffffc0202696:	000ab603          	ld	a2,0(s5)
    return page - pages + nbase;
ffffffffc020269a:	972a                	add	a4,a4,a0
    return KADDR(page2pa(page));
ffffffffc020269c:	00d778b3          	and	a7,a4,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc02026a0:	0732                	slli	a4,a4,0xc
    return KADDR(page2pa(page));
ffffffffc02026a2:	0ac8ff63          	bgeu	a7,a2,ffffffffc0202760 <copy_range+0x1de>
ffffffffc02026a6:	000a8697          	auipc	a3,0xa8
ffffffffc02026aa:	13268693          	addi	a3,a3,306 # ffffffffc02aa7d8 <va_pa_offset>
    return page - pages + nbase;
ffffffffc02026ae:	40f587b3          	sub	a5,a1,a5
    return KADDR(page2pa(page));
ffffffffc02026b2:	628c                	ld	a1,0(a3)
ffffffffc02026b4:	6682                	ld	a3,0(sp)
    return page - pages + nbase;
ffffffffc02026b6:	8799                	srai	a5,a5,0x6
ffffffffc02026b8:	97aa                	add	a5,a5,a0
    return KADDR(page2pa(page));
ffffffffc02026ba:	00d7f8b3          	and	a7,a5,a3
ffffffffc02026be:	00b70533          	add	a0,a4,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc02026c2:	07b2                	slli	a5,a5,0xc
    return KADDR(page2pa(page));
ffffffffc02026c4:	08c8f163          	bgeu	a7,a2,ffffffffc0202746 <copy_range+0x1c4>
                memcpy(page2kva(npage), page2kva(page), PGSIZE);
ffffffffc02026c8:	6605                	lui	a2,0x1
ffffffffc02026ca:	95be                	add	a1,a1,a5
ffffffffc02026cc:	060030ef          	jal	ra,ffffffffc020572c <memcpy>
                if (page_insert(to, npage, start, perm) != 0)
ffffffffc02026d0:	86e2                	mv	a3,s8
ffffffffc02026d2:	8622                	mv	a2,s0
ffffffffc02026d4:	85ee                	mv	a1,s11
ffffffffc02026d6:	855e                	mv	a0,s7
ffffffffc02026d8:	d73ff0ef          	jal	ra,ffffffffc020244a <page_insert>
ffffffffc02026dc:	d115                	beqz	a0,ffffffffc0202600 <copy_range+0x7e>
ffffffffc02026de:	100027f3          	csrr	a5,sstatus
ffffffffc02026e2:	8b89                	andi	a5,a5,2
ffffffffc02026e4:	e78d                	bnez	a5,ffffffffc020270e <copy_range+0x18c>
        pmm_manager->free_pages(base, n);
ffffffffc02026e6:	000d3783          	ld	a5,0(s10)
ffffffffc02026ea:	856e                	mv	a0,s11
ffffffffc02026ec:	4585                	li	a1,1
ffffffffc02026ee:	739c                	ld	a5,32(a5)
ffffffffc02026f0:	9782                	jalr	a5
                    return -E_NO_MEM;
ffffffffc02026f2:	5571                	li	a0,-4
ffffffffc02026f4:	bf11                	j	ffffffffc0202608 <copy_range+0x86>
        intr_disable();
ffffffffc02026f6:	a7efe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02026fa:	000d3783          	ld	a5,0(s10)
ffffffffc02026fe:	4505                	li	a0,1
ffffffffc0202700:	6f9c                	ld	a5,24(a5)
ffffffffc0202702:	9782                	jalr	a5
ffffffffc0202704:	8daa                	mv	s11,a0
        intr_enable();
ffffffffc0202706:	a68fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020270a:	65a2                	ld	a1,8(sp)
ffffffffc020270c:	bf9d                	j	ffffffffc0202682 <copy_range+0x100>
        intr_disable();
ffffffffc020270e:	a66fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202712:	000d3783          	ld	a5,0(s10)
ffffffffc0202716:	856e                	mv	a0,s11
ffffffffc0202718:	4585                	li	a1,1
ffffffffc020271a:	739c                	ld	a5,32(a5)
ffffffffc020271c:	9782                	jalr	a5
        intr_enable();
ffffffffc020271e:	a50fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
                    return -E_NO_MEM;
ffffffffc0202722:	5571                	li	a0,-4
ffffffffc0202724:	b5d5                	j	ffffffffc0202608 <copy_range+0x86>
    assert(USER_ACCESS(start, end));
ffffffffc0202726:	00004697          	auipc	a3,0x4
ffffffffc020272a:	f1268693          	addi	a3,a3,-238 # ffffffffc0206638 <default_pmm_manager+0x190>
ffffffffc020272e:	00004617          	auipc	a2,0x4
ffffffffc0202732:	9ca60613          	addi	a2,a2,-1590 # ffffffffc02060f8 <commands+0x748>
ffffffffc0202736:	18c00593          	li	a1,396
ffffffffc020273a:	00004517          	auipc	a0,0x4
ffffffffc020273e:	ebe50513          	addi	a0,a0,-322 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0202742:	d0dfd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202746:	86be                	mv	a3,a5
ffffffffc0202748:	00004617          	auipc	a2,0x4
ffffffffc020274c:	d9860613          	addi	a2,a2,-616 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0202750:	07100593          	li	a1,113
ffffffffc0202754:	00004517          	auipc	a0,0x4
ffffffffc0202758:	db450513          	addi	a0,a0,-588 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc020275c:	cf3fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202760:	86ba                	mv	a3,a4
ffffffffc0202762:	00004617          	auipc	a2,0x4
ffffffffc0202766:	d7e60613          	addi	a2,a2,-642 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc020276a:	07100593          	li	a1,113
ffffffffc020276e:	00004517          	auipc	a0,0x4
ffffffffc0202772:	d9a50513          	addi	a0,a0,-614 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0202776:	cd9fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc020277a:	00004617          	auipc	a2,0x4
ffffffffc020277e:	e3660613          	addi	a2,a2,-458 # ffffffffc02065b0 <default_pmm_manager+0x108>
ffffffffc0202782:	06900593          	li	a1,105
ffffffffc0202786:	00004517          	auipc	a0,0x4
ffffffffc020278a:	d8250513          	addi	a0,a0,-638 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc020278e:	cc1fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202792:	00004697          	auipc	a3,0x4
ffffffffc0202796:	e7668693          	addi	a3,a3,-394 # ffffffffc0206608 <default_pmm_manager+0x160>
ffffffffc020279a:	00004617          	auipc	a2,0x4
ffffffffc020279e:	95e60613          	addi	a2,a2,-1698 # ffffffffc02060f8 <commands+0x748>
ffffffffc02027a2:	18b00593          	li	a1,395
ffffffffc02027a6:	00004517          	auipc	a0,0x4
ffffffffc02027aa:	e5250513          	addi	a0,a0,-430 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02027ae:	ca1fd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02027b2 <page_remove>:
{
ffffffffc02027b2:	1101                	addi	sp,sp,-32
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02027b4:	4601                	li	a2,0
{
ffffffffc02027b6:	e426                	sd	s1,8(sp)
ffffffffc02027b8:	ec06                	sd	ra,24(sp)
ffffffffc02027ba:	e822                	sd	s0,16(sp)
ffffffffc02027bc:	84ae                	mv	s1,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc02027be:	e38ff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
    if (ptep == NULL || !(*ptep & PTE_V))
ffffffffc02027c2:	c509                	beqz	a0,ffffffffc02027cc <page_remove+0x1a>
ffffffffc02027c4:	611c                	ld	a5,0(a0)
ffffffffc02027c6:	0017f713          	andi	a4,a5,1
ffffffffc02027ca:	e711                	bnez	a4,ffffffffc02027d6 <page_remove+0x24>
}
ffffffffc02027cc:	60e2                	ld	ra,24(sp)
ffffffffc02027ce:	6442                	ld	s0,16(sp)
ffffffffc02027d0:	64a2                	ld	s1,8(sp)
ffffffffc02027d2:	6105                	addi	sp,sp,32
ffffffffc02027d4:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc02027d6:	078a                	slli	a5,a5,0x2
ffffffffc02027d8:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02027da:	000a8717          	auipc	a4,0xa8
ffffffffc02027de:	fde73703          	ld	a4,-34(a4) # ffffffffc02aa7b8 <npage>
ffffffffc02027e2:	06e7f463          	bgeu	a5,a4,ffffffffc020284a <page_remove+0x98>
    return &pages[PPN(pa) - nbase];
ffffffffc02027e6:	fff80737          	lui	a4,0xfff80
ffffffffc02027ea:	97ba                	add	a5,a5,a4
ffffffffc02027ec:	000a8417          	auipc	s0,0xa8
ffffffffc02027f0:	fd443403          	ld	s0,-44(s0) # ffffffffc02aa7c0 <pages>
ffffffffc02027f4:	079a                	slli	a5,a5,0x6
ffffffffc02027f6:	943e                	add	s0,s0,a5
    *ptep = 0;
ffffffffc02027f8:	00053023          	sd	zero,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc02027fc:	12048073          	sfence.vma	s1
    page->ref -= 1;
ffffffffc0202800:	401c                	lw	a5,0(s0)
ffffffffc0202802:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202806:	c018                	sw	a4,0(s0)
    if (page_ref_dec(page) == 0)
ffffffffc0202808:	f371                	bnez	a4,ffffffffc02027cc <page_remove+0x1a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020280a:	100027f3          	csrr	a5,sstatus
ffffffffc020280e:	8b89                	andi	a5,a5,2
ffffffffc0202810:	ef89                	bnez	a5,ffffffffc020282a <page_remove+0x78>
        pmm_manager->free_pages(base, n);
ffffffffc0202812:	000a8797          	auipc	a5,0xa8
ffffffffc0202816:	fb67b783          	ld	a5,-74(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc020281a:	8522                	mv	a0,s0
}
ffffffffc020281c:	6442                	ld	s0,16(sp)
ffffffffc020281e:	60e2                	ld	ra,24(sp)
ffffffffc0202820:	64a2                	ld	s1,8(sp)
        pmm_manager->free_pages(base, n);
ffffffffc0202822:	739c                	ld	a5,32(a5)
ffffffffc0202824:	4585                	li	a1,1
}
ffffffffc0202826:	6105                	addi	sp,sp,32
        pmm_manager->free_pages(base, n);
ffffffffc0202828:	8782                	jr	a5
        intr_disable();
ffffffffc020282a:	94afe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020282e:	000a8797          	auipc	a5,0xa8
ffffffffc0202832:	f9a7b783          	ld	a5,-102(a5) # ffffffffc02aa7c8 <pmm_manager>
ffffffffc0202836:	739c                	ld	a5,32(a5)
ffffffffc0202838:	8522                	mv	a0,s0
ffffffffc020283a:	4585                	li	a1,1
ffffffffc020283c:	9782                	jalr	a5
}
ffffffffc020283e:	6442                	ld	s0,16(sp)
ffffffffc0202840:	60e2                	ld	ra,24(sp)
ffffffffc0202842:	64a2                	ld	s1,8(sp)
ffffffffc0202844:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0202846:	928fe06f          	j	ffffffffc020096e <intr_enable>
ffffffffc020284a:	cbcff0ef          	jal	ra,ffffffffc0201d06 <pa2page.part.0>

ffffffffc020284e <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc020284e:	00004797          	auipc	a5,0x4
ffffffffc0202852:	c5a78793          	addi	a5,a5,-934 # ffffffffc02064a8 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202856:	638c                	ld	a1,0(a5)
{
ffffffffc0202858:	7159                	addi	sp,sp,-112
ffffffffc020285a:	f85a                	sd	s6,48(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc020285c:	00004517          	auipc	a0,0x4
ffffffffc0202860:	df450513          	addi	a0,a0,-524 # ffffffffc0206650 <default_pmm_manager+0x1a8>
    pmm_manager = &default_pmm_manager;
ffffffffc0202864:	000a8b17          	auipc	s6,0xa8
ffffffffc0202868:	f64b0b13          	addi	s6,s6,-156 # ffffffffc02aa7c8 <pmm_manager>
{
ffffffffc020286c:	f486                	sd	ra,104(sp)
ffffffffc020286e:	fc56                	sd	s5,56(sp)
ffffffffc0202870:	f0a2                	sd	s0,96(sp)
ffffffffc0202872:	eca6                	sd	s1,88(sp)
ffffffffc0202874:	e8ca                	sd	s2,80(sp)
ffffffffc0202876:	e4ce                	sd	s3,72(sp)
ffffffffc0202878:	e0d2                	sd	s4,64(sp)
ffffffffc020287a:	f45e                	sd	s7,40(sp)
ffffffffc020287c:	f062                	sd	s8,32(sp)
ffffffffc020287e:	ec66                	sd	s9,24(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc0202880:	00fb3023          	sd	a5,0(s6)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202884:	911fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    pmm_manager->init();
ffffffffc0202888:	000b3783          	ld	a5,0(s6)
ffffffffc020288c:	679c                	ld	a5,8(a5)
ffffffffc020288e:	9782                	jalr	a5
    uint64_t mem_base = get_memory_base();
ffffffffc0202890:	8cafe0ef          	jal	ra,ffffffffc020095a <get_memory_base>
ffffffffc0202894:	8aaa                	mv	s5,a0
    uint64_t mem_size = get_memory_size();
ffffffffc0202896:	8cefe0ef          	jal	ra,ffffffffc0200964 <get_memory_size>
    if (mem_base == 0 || mem_size == 0)
ffffffffc020289a:	0c0a84e3          	beqz	s5,ffffffffc0203162 <pmm_init+0x914>
ffffffffc020289e:	8a2a                	mv	s4,a0
ffffffffc02028a0:	0c0501e3          	beqz	a0,ffffffffc0203162 <pmm_init+0x914>
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02028a4:	57f5                	li	a5,-3
ffffffffc02028a6:	000a8997          	auipc	s3,0xa8
ffffffffc02028aa:	f3298993          	addi	s3,s3,-206 # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc02028ae:	07fa                	slli	a5,a5,0x1e
    if (mem_end > (KERNTOP - PHYSICAL_MEMORY_OFFSET))
ffffffffc02028b0:	4745                	li	a4,17
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc02028b2:	00f9b023          	sd	a5,0(s3)
    uint64_t mem_end = mem_base + mem_size;
ffffffffc02028b6:	00aa8c33          	add	s8,s5,a0
    if (mem_end > (KERNTOP - PHYSICAL_MEMORY_OFFSET))
ffffffffc02028ba:	076e                	slli	a4,a4,0x1b
ffffffffc02028bc:	57876663          	bltu	a4,s8,ffffffffc0202e28 <pmm_init+0x5da>
    if (mem_end <= DRAM_BASE)
ffffffffc02028c0:	4785                	li	a5,1
ffffffffc02028c2:	07fe                	slli	a5,a5,0x1f
ffffffffc02028c4:	0b87fbe3          	bgeu	a5,s8,ffffffffc020317a <pmm_init+0x92c>
    npage = PPN(mem_end);
ffffffffc02028c8:	777d                	lui	a4,0xfffff
ffffffffc02028ca:	000a9797          	auipc	a5,0xa9
ffffffffc02028ce:	f3178793          	addi	a5,a5,-207 # ffffffffc02ab7fb <end+0xfff>
ffffffffc02028d2:	8ff9                	and	a5,a5,a4
ffffffffc02028d4:	00cc5893          	srli	a7,s8,0xc
ffffffffc02028d8:	000a8917          	auipc	s2,0xa8
ffffffffc02028dc:	ee090913          	addi	s2,s2,-288 # ffffffffc02aa7b8 <npage>
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc02028e0:	000a8b97          	auipc	s7,0xa8
ffffffffc02028e4:	ee0b8b93          	addi	s7,s7,-288 # ffffffffc02aa7c0 <pages>
    size_t nr_pages = npage - nbase;
ffffffffc02028e8:	fff80737          	lui	a4,0xfff80
    npage = PPN(mem_end);
ffffffffc02028ec:	01193023          	sd	a7,0(s2)
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc02028f0:	00fbb023          	sd	a5,0(s7)
    size_t nr_pages = npage - nbase;
ffffffffc02028f4:	98ba                	add	a7,a7,a4
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc02028f6:	843e                	mv	s0,a5
    for (size_t i = 0; i < nr_pages; i++)
ffffffffc02028f8:	84e2                	mv	s1,s8
ffffffffc02028fa:	02088863          	beqz	a7,ffffffffc020292a <pmm_init+0xdc>
ffffffffc02028fe:	4701                	li	a4,0
ffffffffc0202900:	4685                	li	a3,1
ffffffffc0202902:	a019                	j	ffffffffc0202908 <pmm_init+0xba>
        pages[i].ref = 0;
ffffffffc0202904:	000bb783          	ld	a5,0(s7)
ffffffffc0202908:	00671813          	slli	a6,a4,0x6
ffffffffc020290c:	97c2                	add	a5,a5,a6
ffffffffc020290e:	0007a023          	sw	zero,0(a5)
        pages[i].property = 0;
ffffffffc0202912:	0007a823          	sw	zero,16(a5)
        pages[i].flags = 0;
ffffffffc0202916:	0007b423          	sd	zero,8(a5)
ffffffffc020291a:	07a1                	addi	a5,a5,8
ffffffffc020291c:	40d7b02f          	amoor.d	zero,a3,(a5)
    for (size_t i = 0; i < nr_pages; i++)
ffffffffc0202920:	0705                	addi	a4,a4,1
ffffffffc0202922:	ff1761e3          	bltu	a4,a7,ffffffffc0202904 <pmm_init+0xb6>
    uintptr_t pages_pa = PADDR(pages);
ffffffffc0202926:	000bb403          	ld	s0,0(s7)
ffffffffc020292a:	c02007b7          	lui	a5,0xc0200
ffffffffc020292e:	06f462e3          	bltu	s0,a5,ffffffffc0203192 <pmm_init+0x944>
        ROUNDUP(pages_pa + nr_pages * sizeof(struct Page), PGSIZE);
ffffffffc0202932:	0009b703          	ld	a4,0(s3)
ffffffffc0202936:	6785                	lui	a5,0x1
ffffffffc0202938:	17fd                	addi	a5,a5,-1
ffffffffc020293a:	8f99                	sub	a5,a5,a4
ffffffffc020293c:	943e                	add	s0,s0,a5
ffffffffc020293e:	089a                	slli	a7,a7,0x6
ffffffffc0202940:	9446                	add	s0,s0,a7
ffffffffc0202942:	77fd                	lui	a5,0xfffff
ffffffffc0202944:	8c7d                	and	s0,s0,a5
ffffffffc0202946:	01547363          	bgeu	s0,s5,ffffffffc020294c <pmm_init+0xfe>
ffffffffc020294a:	8456                	mv	s0,s5
    uintptr_t free_end = ROUNDDOWN(mem_end, PGSIZE);
ffffffffc020294c:	777d                	lui	a4,0xfffff
    cprintf("physical memory map:\n");
ffffffffc020294e:	00004517          	auipc	a0,0x4
ffffffffc0202952:	d8250513          	addi	a0,a0,-638 # ffffffffc02066d0 <default_pmm_manager+0x228>
    uintptr_t free_end = ROUNDDOWN(mem_end, PGSIZE);
ffffffffc0202956:	8cf9                	and	s1,s1,a4
    cprintf("physical memory map:\n");
ffffffffc0202958:	83dfd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  memory: 0x%016lx, [0x%016lx, 0x%016lx].\n", mem_size,
ffffffffc020295c:	fffc0693          	addi	a3,s8,-1
ffffffffc0202960:	8656                	mv	a2,s5
ffffffffc0202962:	85d2                	mv	a1,s4
ffffffffc0202964:	00004517          	auipc	a0,0x4
ffffffffc0202968:	d8450513          	addi	a0,a0,-636 # ffffffffc02066e8 <default_pmm_manager+0x240>
ffffffffc020296c:	829fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (free_end > free_start)
ffffffffc0202970:	4e946d63          	bltu	s0,s1,ffffffffc0202e6a <pmm_init+0x61c>
    return page;
}

static void check_alloc_page(void)
{
    pmm_manager->check();
ffffffffc0202974:	000b3783          	ld	a5,0(s6)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202978:	000a8497          	auipc	s1,0xa8
ffffffffc020297c:	e3848493          	addi	s1,s1,-456 # ffffffffc02aa7b0 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc0202980:	7b9c                	ld	a5,48(a5)
ffffffffc0202982:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc0202984:	00004517          	auipc	a0,0x4
ffffffffc0202988:	d9450513          	addi	a0,a0,-620 # ffffffffc0206718 <default_pmm_manager+0x270>
ffffffffc020298c:	809fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0202990:	00007697          	auipc	a3,0x7
ffffffffc0202994:	67068693          	addi	a3,a3,1648 # ffffffffc020a000 <boot_page_table_sv39>
ffffffffc0202998:	e094                	sd	a3,0(s1)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc020299a:	c02007b7          	lui	a5,0xc0200
ffffffffc020299e:	6af6e663          	bltu	a3,a5,ffffffffc020304a <pmm_init+0x7fc>
ffffffffc02029a2:	0009b783          	ld	a5,0(s3)
ffffffffc02029a6:	8e9d                	sub	a3,a3,a5
ffffffffc02029a8:	000a8797          	auipc	a5,0xa8
ffffffffc02029ac:	e0d7b023          	sd	a3,-512(a5) # ffffffffc02aa7a8 <boot_pgdir_pa>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02029b0:	100027f3          	csrr	a5,sstatus
ffffffffc02029b4:	8b89                	andi	a5,a5,2
ffffffffc02029b6:	4a079063          	bnez	a5,ffffffffc0202e56 <pmm_init+0x608>
        ret = pmm_manager->nr_free_pages();
ffffffffc02029ba:	000b3783          	ld	a5,0(s6)
ffffffffc02029be:	779c                	ld	a5,40(a5)
ffffffffc02029c0:	9782                	jalr	a5
ffffffffc02029c2:	842a                	mv	s0,a0
    // so npage is always larger than KMEMSIZE / PGSIZE
    size_t nr_free_store;

    nr_free_store = nr_free_pages();

    assert(npage <= KERNTOP / PGSIZE);
ffffffffc02029c4:	00093703          	ld	a4,0(s2)
ffffffffc02029c8:	c80007b7          	lui	a5,0xc8000
ffffffffc02029cc:	83b1                	srli	a5,a5,0xc
ffffffffc02029ce:	68e7ea63          	bltu	a5,a4,ffffffffc0203062 <pmm_init+0x814>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc02029d2:	6088                	ld	a0,0(s1)
ffffffffc02029d4:	6a050763          	beqz	a0,ffffffffc0203082 <pmm_init+0x834>
ffffffffc02029d8:	03451793          	slli	a5,a0,0x34
ffffffffc02029dc:	6a079363          	bnez	a5,ffffffffc0203082 <pmm_init+0x834>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc02029e0:	4601                	li	a2,0
ffffffffc02029e2:	4581                	li	a1,0
ffffffffc02029e4:	e3aff0ef          	jal	ra,ffffffffc020201e <get_page>
ffffffffc02029e8:	280517e3          	bnez	a0,ffffffffc0203476 <pmm_init+0xc28>
ffffffffc02029ec:	100027f3          	csrr	a5,sstatus
ffffffffc02029f0:	8b89                	andi	a5,a5,2
ffffffffc02029f2:	4a079c63          	bnez	a5,ffffffffc0202eaa <pmm_init+0x65c>
        page = pmm_manager->alloc_pages(n);
ffffffffc02029f6:	000b3783          	ld	a5,0(s6)
ffffffffc02029fa:	4505                	li	a0,1
ffffffffc02029fc:	6f9c                	ld	a5,24(a5)
ffffffffc02029fe:	9782                	jalr	a5
ffffffffc0202a00:	8a2a                	mv	s4,a0

    struct Page *p1, *p2;
    p1 = alloc_page();
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0202a02:	6088                	ld	a0,0(s1)
ffffffffc0202a04:	4681                	li	a3,0
ffffffffc0202a06:	4601                	li	a2,0
ffffffffc0202a08:	85d2                	mv	a1,s4
ffffffffc0202a0a:	a41ff0ef          	jal	ra,ffffffffc020244a <page_insert>
ffffffffc0202a0e:	280514e3          	bnez	a0,ffffffffc0203496 <pmm_init+0xc48>

    pte_t *ptep;
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0202a12:	6088                	ld	a0,0(s1)
ffffffffc0202a14:	4601                	li	a2,0
ffffffffc0202a16:	4581                	li	a1,0
ffffffffc0202a18:	bdeff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
ffffffffc0202a1c:	28050de3          	beqz	a0,ffffffffc02034b6 <pmm_init+0xc68>
    assert(pte2page(*ptep) == p1);
ffffffffc0202a20:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202a22:	0017f713          	andi	a4,a5,1
ffffffffc0202a26:	2a0708e3          	beqz	a4,ffffffffc02034d6 <pmm_init+0xc88>
    if (PPN(pa) >= npage)
ffffffffc0202a2a:	00093703          	ld	a4,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202a2e:	078a                	slli	a5,a5,0x2
ffffffffc0202a30:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202a32:	5ce7fa63          	bgeu	a5,a4,ffffffffc0203006 <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0202a36:	000bb683          	ld	a3,0(s7)
ffffffffc0202a3a:	fff80637          	lui	a2,0xfff80
ffffffffc0202a3e:	97b2                	add	a5,a5,a2
ffffffffc0202a40:	079a                	slli	a5,a5,0x6
ffffffffc0202a42:	97b6                	add	a5,a5,a3
ffffffffc0202a44:	00fa10e3          	bne	s4,a5,ffffffffc0203244 <pmm_init+0x9f6>
    assert(page_ref(p1) == 1);
ffffffffc0202a48:	000a2683          	lw	a3,0(s4)
ffffffffc0202a4c:	4785                	li	a5,1
ffffffffc0202a4e:	28f696e3          	bne	a3,a5,ffffffffc02034da <pmm_init+0xc8c>

    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc0202a52:	6088                	ld	a0,0(s1)
ffffffffc0202a54:	77fd                	lui	a5,0xfffff
ffffffffc0202a56:	6114                	ld	a3,0(a0)
ffffffffc0202a58:	068a                	slli	a3,a3,0x2
ffffffffc0202a5a:	8efd                	and	a3,a3,a5
ffffffffc0202a5c:	00c6d613          	srli	a2,a3,0xc
ffffffffc0202a60:	7ce67663          	bgeu	a2,a4,ffffffffc020322c <pmm_init+0x9de>
ffffffffc0202a64:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202a68:	96e2                	add	a3,a3,s8
ffffffffc0202a6a:	0006ba83          	ld	s5,0(a3)
ffffffffc0202a6e:	0a8a                	slli	s5,s5,0x2
ffffffffc0202a70:	00fafab3          	and	s5,s5,a5
ffffffffc0202a74:	00cad793          	srli	a5,s5,0xc
ffffffffc0202a78:	10e7f2e3          	bgeu	a5,a4,ffffffffc020337c <pmm_init+0xb2e>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202a7c:	4601                	li	a2,0
ffffffffc0202a7e:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202a80:	9ae2                	add	s5,s5,s8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202a82:	b74ff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0202a86:	0aa1                	addi	s5,s5,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0202a88:	115517e3          	bne	a0,s5,ffffffffc0203396 <pmm_init+0xb48>
ffffffffc0202a8c:	100027f3          	csrr	a5,sstatus
ffffffffc0202a90:	8b89                	andi	a5,a5,2
ffffffffc0202a92:	40079163          	bnez	a5,ffffffffc0202e94 <pmm_init+0x646>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202a96:	000b3783          	ld	a5,0(s6)
ffffffffc0202a9a:	4505                	li	a0,1
ffffffffc0202a9c:	6f9c                	ld	a5,24(a5)
ffffffffc0202a9e:	9782                	jalr	a5
ffffffffc0202aa0:	8c2a                	mv	s8,a0

    p2 = alloc_page();
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0202aa2:	6088                	ld	a0,0(s1)
ffffffffc0202aa4:	46d1                	li	a3,20
ffffffffc0202aa6:	6605                	lui	a2,0x1
ffffffffc0202aa8:	85e2                	mv	a1,s8
ffffffffc0202aaa:	9a1ff0ef          	jal	ra,ffffffffc020244a <page_insert>
ffffffffc0202aae:	100514e3          	bnez	a0,ffffffffc02033b6 <pmm_init+0xb68>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202ab2:	6088                	ld	a0,0(s1)
ffffffffc0202ab4:	4601                	li	a2,0
ffffffffc0202ab6:	6585                	lui	a1,0x1
ffffffffc0202ab8:	b3eff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
ffffffffc0202abc:	10050de3          	beqz	a0,ffffffffc02033d6 <pmm_init+0xb88>
    assert(*ptep & PTE_U);
ffffffffc0202ac0:	611c                	ld	a5,0(a0)
ffffffffc0202ac2:	0107f713          	andi	a4,a5,16
ffffffffc0202ac6:	120708e3          	beqz	a4,ffffffffc02033f6 <pmm_init+0xba8>
    assert(*ptep & PTE_W);
ffffffffc0202aca:	8b91                	andi	a5,a5,4
ffffffffc0202acc:	140785e3          	beqz	a5,ffffffffc0203416 <pmm_init+0xbc8>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0202ad0:	6088                	ld	a0,0(s1)
ffffffffc0202ad2:	611c                	ld	a5,0(a0)
ffffffffc0202ad4:	8bc1                	andi	a5,a5,16
ffffffffc0202ad6:	160780e3          	beqz	a5,ffffffffc0203436 <pmm_init+0xbe8>
    assert(page_ref(p2) == 1);
ffffffffc0202ada:	000c2703          	lw	a4,0(s8)
ffffffffc0202ade:	4785                	li	a5,1
ffffffffc0202ae0:	16f71be3          	bne	a4,a5,ffffffffc0203456 <pmm_init+0xc08>

    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0202ae4:	4681                	li	a3,0
ffffffffc0202ae6:	6605                	lui	a2,0x1
ffffffffc0202ae8:	85d2                	mv	a1,s4
ffffffffc0202aea:	961ff0ef          	jal	ra,ffffffffc020244a <page_insert>
ffffffffc0202aee:	78051b63          	bnez	a0,ffffffffc0203284 <pmm_init+0xa36>
    assert(page_ref(p1) == 2);
ffffffffc0202af2:	000a2703          	lw	a4,0(s4)
ffffffffc0202af6:	4789                	li	a5,2
ffffffffc0202af8:	7af71663          	bne	a4,a5,ffffffffc02032a4 <pmm_init+0xa56>
    assert(page_ref(p2) == 0);
ffffffffc0202afc:	000c2783          	lw	a5,0(s8)
ffffffffc0202b00:	7c079263          	bnez	a5,ffffffffc02032c4 <pmm_init+0xa76>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0202b04:	6088                	ld	a0,0(s1)
ffffffffc0202b06:	4601                	li	a2,0
ffffffffc0202b08:	6585                	lui	a1,0x1
ffffffffc0202b0a:	aecff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
ffffffffc0202b0e:	7c050b63          	beqz	a0,ffffffffc02032e4 <pmm_init+0xa96>
    assert(pte2page(*ptep) == p1);
ffffffffc0202b12:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc0202b14:	00177793          	andi	a5,a4,1
ffffffffc0202b18:	1a078fe3          	beqz	a5,ffffffffc02034d6 <pmm_init+0xc88>
    if (PPN(pa) >= npage)
ffffffffc0202b1c:	00093683          	ld	a3,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202b20:	00271793          	slli	a5,a4,0x2
ffffffffc0202b24:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202b26:	4ed7f063          	bgeu	a5,a3,ffffffffc0203006 <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0202b2a:	000bb683          	ld	a3,0(s7)
ffffffffc0202b2e:	fff80ab7          	lui	s5,0xfff80
ffffffffc0202b32:	97d6                	add	a5,a5,s5
ffffffffc0202b34:	079a                	slli	a5,a5,0x6
ffffffffc0202b36:	97b6                	add	a5,a5,a3
ffffffffc0202b38:	7cfa1663          	bne	s4,a5,ffffffffc0203304 <pmm_init+0xab6>
    assert((*ptep & PTE_U) == 0);
ffffffffc0202b3c:	8b41                	andi	a4,a4,16
ffffffffc0202b3e:	66071763          	bnez	a4,ffffffffc02031ac <pmm_init+0x95e>

    page_remove(boot_pgdir_va, 0x0);
ffffffffc0202b42:	6088                	ld	a0,0(s1)
ffffffffc0202b44:	4581                	li	a1,0
ffffffffc0202b46:	c6dff0ef          	jal	ra,ffffffffc02027b2 <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc0202b4a:	000a2c83          	lw	s9,0(s4)
ffffffffc0202b4e:	4785                	li	a5,1
ffffffffc0202b50:	66fc9e63          	bne	s9,a5,ffffffffc02031cc <pmm_init+0x97e>
    assert(page_ref(p2) == 0);
ffffffffc0202b54:	000c2783          	lw	a5,0(s8)
ffffffffc0202b58:	68079a63          	bnez	a5,ffffffffc02031ec <pmm_init+0x99e>

    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc0202b5c:	6088                	ld	a0,0(s1)
ffffffffc0202b5e:	6585                	lui	a1,0x1
ffffffffc0202b60:	c53ff0ef          	jal	ra,ffffffffc02027b2 <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc0202b64:	000a2783          	lw	a5,0(s4)
ffffffffc0202b68:	5a079d63          	bnez	a5,ffffffffc0203122 <pmm_init+0x8d4>
    assert(page_ref(p2) == 0);
ffffffffc0202b6c:	000c2783          	lw	a5,0(s8)
ffffffffc0202b70:	7a079a63          	bnez	a5,ffffffffc0203324 <pmm_init+0xad6>

    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0202b74:	0004ba03          	ld	s4,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0202b78:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202b7c:	000a3683          	ld	a3,0(s4)
ffffffffc0202b80:	068a                	slli	a3,a3,0x2
ffffffffc0202b82:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0202b84:	48e6f163          	bgeu	a3,a4,ffffffffc0203006 <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0202b88:	000bb503          	ld	a0,0(s7)
ffffffffc0202b8c:	96d6                	add	a3,a3,s5
ffffffffc0202b8e:	069a                	slli	a3,a3,0x6
    return page->ref;
ffffffffc0202b90:	00d507b3          	add	a5,a0,a3
ffffffffc0202b94:	439c                	lw	a5,0(a5)
ffffffffc0202b96:	7b979763          	bne	a5,s9,ffffffffc0203344 <pmm_init+0xaf6>
    return page - pages + nbase;
ffffffffc0202b9a:	8699                	srai	a3,a3,0x6
ffffffffc0202b9c:	000805b7          	lui	a1,0x80
ffffffffc0202ba0:	96ae                	add	a3,a3,a1
    return KADDR(page2pa(page));
ffffffffc0202ba2:	00c69613          	slli	a2,a3,0xc
ffffffffc0202ba6:	8231                	srli	a2,a2,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202ba8:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202baa:	7ae67d63          	bgeu	a2,a4,ffffffffc0203364 <pmm_init+0xb16>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
    free_page(pde2page(pd0[0]));
ffffffffc0202bae:	0009b603          	ld	a2,0(s3)
ffffffffc0202bb2:	96b2                	add	a3,a3,a2
    return pa2page(PDE_ADDR(pde));
ffffffffc0202bb4:	629c                	ld	a5,0(a3)
ffffffffc0202bb6:	078a                	slli	a5,a5,0x2
ffffffffc0202bb8:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202bba:	44e7f663          	bgeu	a5,a4,ffffffffc0203006 <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0202bbe:	8f8d                	sub	a5,a5,a1
ffffffffc0202bc0:	079a                	slli	a5,a5,0x6
ffffffffc0202bc2:	953e                	add	a0,a0,a5
ffffffffc0202bc4:	100027f3          	csrr	a5,sstatus
ffffffffc0202bc8:	8b89                	andi	a5,a5,2
ffffffffc0202bca:	32079a63          	bnez	a5,ffffffffc0202efe <pmm_init+0x6b0>
        pmm_manager->free_pages(base, n);
ffffffffc0202bce:	000b3783          	ld	a5,0(s6)
ffffffffc0202bd2:	4585                	li	a1,1
ffffffffc0202bd4:	739c                	ld	a5,32(a5)
ffffffffc0202bd6:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202bd8:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0202bdc:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202be0:	078a                	slli	a5,a5,0x2
ffffffffc0202be2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202be4:	42e7f163          	bgeu	a5,a4,ffffffffc0203006 <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0202be8:	000bb503          	ld	a0,0(s7)
ffffffffc0202bec:	fff80737          	lui	a4,0xfff80
ffffffffc0202bf0:	97ba                	add	a5,a5,a4
ffffffffc0202bf2:	079a                	slli	a5,a5,0x6
ffffffffc0202bf4:	953e                	add	a0,a0,a5
ffffffffc0202bf6:	100027f3          	csrr	a5,sstatus
ffffffffc0202bfa:	8b89                	andi	a5,a5,2
ffffffffc0202bfc:	2c079263          	bnez	a5,ffffffffc0202ec0 <pmm_init+0x672>
ffffffffc0202c00:	000b3783          	ld	a5,0(s6)
ffffffffc0202c04:	4585                	li	a1,1
ffffffffc0202c06:	739c                	ld	a5,32(a5)
ffffffffc0202c08:	9782                	jalr	a5
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202c0a:	609c                	ld	a5,0(s1)
ffffffffc0202c0c:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fd54804>
    asm volatile("sfence.vma");
ffffffffc0202c10:	12000073          	sfence.vma
ffffffffc0202c14:	100027f3          	csrr	a5,sstatus
ffffffffc0202c18:	8b89                	andi	a5,a5,2
ffffffffc0202c1a:	2c079863          	bnez	a5,ffffffffc0202eea <pmm_init+0x69c>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202c1e:	000b3783          	ld	a5,0(s6)
ffffffffc0202c22:	779c                	ld	a5,40(a5)
ffffffffc0202c24:	9782                	jalr	a5
ffffffffc0202c26:	8a2a                	mv	s4,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc0202c28:	63441e63          	bne	s0,s4,ffffffffc0203264 <pmm_init+0xa16>

    cprintf("check_pgdir() succeeded!\n");
ffffffffc0202c2c:	00004517          	auipc	a0,0x4
ffffffffc0202c30:	e1450513          	addi	a0,a0,-492 # ffffffffc0206a40 <default_pmm_manager+0x598>
ffffffffc0202c34:	d60fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc0202c38:	100027f3          	csrr	a5,sstatus
ffffffffc0202c3c:	8b89                	andi	a5,a5,2
ffffffffc0202c3e:	2c079c63          	bnez	a5,ffffffffc0202f16 <pmm_init+0x6c8>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202c42:	000b3783          	ld	a5,0(s6)
ffffffffc0202c46:	779c                	ld	a5,40(a5)
ffffffffc0202c48:	9782                	jalr	a5
ffffffffc0202c4a:	8c2a                	mv	s8,a0
    pte_t *ptep;
    int i;

    nr_free_store = nr_free_pages();

    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202c4c:	00093703          	ld	a4,0(s2)
ffffffffc0202c50:	c0200437          	lui	s0,0xc0200
    {
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202c54:	7afd                	lui	s5,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202c56:	00c71793          	slli	a5,a4,0xc
ffffffffc0202c5a:	6a05                	lui	s4,0x1
ffffffffc0202c5c:	02f47c63          	bgeu	s0,a5,ffffffffc0202c94 <pmm_init+0x446>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202c60:	00c45793          	srli	a5,s0,0xc
ffffffffc0202c64:	6088                	ld	a0,0(s1)
ffffffffc0202c66:	34e7f363          	bgeu	a5,a4,ffffffffc0202fac <pmm_init+0x75e>
ffffffffc0202c6a:	0009b583          	ld	a1,0(s3)
ffffffffc0202c6e:	4601                	li	a2,0
ffffffffc0202c70:	95a2                	add	a1,a1,s0
ffffffffc0202c72:	984ff0ef          	jal	ra,ffffffffc0201df6 <get_pte>
ffffffffc0202c76:	34050863          	beqz	a0,ffffffffc0202fc6 <pmm_init+0x778>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202c7a:	611c                	ld	a5,0(a0)
ffffffffc0202c7c:	078a                	slli	a5,a5,0x2
ffffffffc0202c7e:	0157f7b3          	and	a5,a5,s5
ffffffffc0202c82:	36879263          	bne	a5,s0,ffffffffc0202fe6 <pmm_init+0x798>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc0202c86:	00093703          	ld	a4,0(s2)
ffffffffc0202c8a:	9452                	add	s0,s0,s4
ffffffffc0202c8c:	00c71793          	slli	a5,a4,0xc
ffffffffc0202c90:	fcf468e3          	bltu	s0,a5,ffffffffc0202c60 <pmm_init+0x412>
    }

    assert(boot_pgdir_va[0] == 0);
ffffffffc0202c94:	609c                	ld	a5,0(s1)
ffffffffc0202c96:	639c                	ld	a5,0(a5)
ffffffffc0202c98:	56079a63          	bnez	a5,ffffffffc020320c <pmm_init+0x9be>
ffffffffc0202c9c:	100027f3          	csrr	a5,sstatus
ffffffffc0202ca0:	8b89                	andi	a5,a5,2
ffffffffc0202ca2:	28079463          	bnez	a5,ffffffffc0202f2a <pmm_init+0x6dc>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202ca6:	000b3783          	ld	a5,0(s6)
ffffffffc0202caa:	4505                	li	a0,1
ffffffffc0202cac:	6f9c                	ld	a5,24(a5)
ffffffffc0202cae:	9782                	jalr	a5
ffffffffc0202cb0:	8a2a                	mv	s4,a0

    struct Page *p;
    p = alloc_page();
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc0202cb2:	6088                	ld	a0,0(s1)
ffffffffc0202cb4:	4699                	li	a3,6
ffffffffc0202cb6:	10000613          	li	a2,256
ffffffffc0202cba:	85d2                	mv	a1,s4
ffffffffc0202cbc:	f8eff0ef          	jal	ra,ffffffffc020244a <page_insert>
ffffffffc0202cc0:	36051563          	bnez	a0,ffffffffc020302a <pmm_init+0x7dc>
    assert(page_ref(p) == 1);
ffffffffc0202cc4:	000a2703          	lw	a4,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x8bb8>
ffffffffc0202cc8:	4785                	li	a5,1
ffffffffc0202cca:	3cf71c63          	bne	a4,a5,ffffffffc02030a2 <pmm_init+0x854>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0202cce:	6088                	ld	a0,0(s1)
ffffffffc0202cd0:	6405                	lui	s0,0x1
ffffffffc0202cd2:	4699                	li	a3,6
ffffffffc0202cd4:	10040613          	addi	a2,s0,256 # 1100 <_binary_obj___user_faultread_out_size-0x8ab8>
ffffffffc0202cd8:	85d2                	mv	a1,s4
ffffffffc0202cda:	f70ff0ef          	jal	ra,ffffffffc020244a <page_insert>
ffffffffc0202cde:	3e051263          	bnez	a0,ffffffffc02030c2 <pmm_init+0x874>
    assert(page_ref(p) == 2);
ffffffffc0202ce2:	000a2703          	lw	a4,0(s4)
ffffffffc0202ce6:	4789                	li	a5,2
ffffffffc0202ce8:	3ef71d63          	bne	a4,a5,ffffffffc02030e2 <pmm_init+0x894>

    const char *str = "ucore: Hello world!!";
    strcpy((void *)0x100, str);
ffffffffc0202cec:	00004597          	auipc	a1,0x4
ffffffffc0202cf0:	e9c58593          	addi	a1,a1,-356 # ffffffffc0206b88 <default_pmm_manager+0x6e0>
ffffffffc0202cf4:	10000513          	li	a0,256
ffffffffc0202cf8:	1b7020ef          	jal	ra,ffffffffc02056ae <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0202cfc:	10040593          	addi	a1,s0,256
ffffffffc0202d00:	10000513          	li	a0,256
ffffffffc0202d04:	1bd020ef          	jal	ra,ffffffffc02056c0 <strcmp>
ffffffffc0202d08:	3e051d63          	bnez	a0,ffffffffc0203102 <pmm_init+0x8b4>
    return page - pages + nbase;
ffffffffc0202d0c:	000bb683          	ld	a3,0(s7)
ffffffffc0202d10:	00080737          	lui	a4,0x80
    return KADDR(page2pa(page));
ffffffffc0202d14:	547d                	li	s0,-1
    return page - pages + nbase;
ffffffffc0202d16:	40da06b3          	sub	a3,s4,a3
ffffffffc0202d1a:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0202d1c:	00093783          	ld	a5,0(s2)
    return page - pages + nbase;
ffffffffc0202d20:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc0202d22:	8031                	srli	s0,s0,0xc
ffffffffc0202d24:	0086f733          	and	a4,a3,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc0202d28:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202d2a:	62f77d63          	bgeu	a4,a5,ffffffffc0203364 <pmm_init+0xb16>

    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202d2e:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202d32:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc0202d36:	96be                	add	a3,a3,a5
ffffffffc0202d38:	10068023          	sb	zero,256(a3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc0202d3c:	13d020ef          	jal	ra,ffffffffc0205678 <strlen>
ffffffffc0202d40:	2c051563          	bnez	a0,ffffffffc020300a <pmm_init+0x7bc>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc0202d44:	0004ba83          	ld	s5,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0202d48:	00093783          	ld	a5,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202d4c:	000ab683          	ld	a3,0(s5) # fffffffffffff000 <end+0x3fd54804>
ffffffffc0202d50:	068a                	slli	a3,a3,0x2
ffffffffc0202d52:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0202d54:	2af6f963          	bgeu	a3,a5,ffffffffc0203006 <pmm_init+0x7b8>
    return KADDR(page2pa(page));
ffffffffc0202d58:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc0202d5a:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202d5c:	60f47463          	bgeu	s0,a5,ffffffffc0203364 <pmm_init+0xb16>
ffffffffc0202d60:	0009b403          	ld	s0,0(s3)
ffffffffc0202d64:	9436                	add	s0,s0,a3
ffffffffc0202d66:	100027f3          	csrr	a5,sstatus
ffffffffc0202d6a:	8b89                	andi	a5,a5,2
ffffffffc0202d6c:	1c079a63          	bnez	a5,ffffffffc0202f40 <pmm_init+0x6f2>
        pmm_manager->free_pages(base, n);
ffffffffc0202d70:	000b3783          	ld	a5,0(s6)
ffffffffc0202d74:	4585                	li	a1,1
ffffffffc0202d76:	8552                	mv	a0,s4
ffffffffc0202d78:	739c                	ld	a5,32(a5)
ffffffffc0202d7a:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202d7c:	601c                	ld	a5,0(s0)
    if (PPN(pa) >= npage)
ffffffffc0202d7e:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202d82:	078a                	slli	a5,a5,0x2
ffffffffc0202d84:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202d86:	28e7f063          	bgeu	a5,a4,ffffffffc0203006 <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0202d8a:	000bb503          	ld	a0,0(s7)
ffffffffc0202d8e:	fff80737          	lui	a4,0xfff80
ffffffffc0202d92:	97ba                	add	a5,a5,a4
ffffffffc0202d94:	079a                	slli	a5,a5,0x6
ffffffffc0202d96:	953e                	add	a0,a0,a5
ffffffffc0202d98:	100027f3          	csrr	a5,sstatus
ffffffffc0202d9c:	8b89                	andi	a5,a5,2
ffffffffc0202d9e:	1e079b63          	bnez	a5,ffffffffc0202f94 <pmm_init+0x746>
ffffffffc0202da2:	000b3783          	ld	a5,0(s6)
ffffffffc0202da6:	4585                	li	a1,1
ffffffffc0202da8:	739c                	ld	a5,32(a5)
ffffffffc0202daa:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0202dac:	000ab783          	ld	a5,0(s5)
    if (PPN(pa) >= npage)
ffffffffc0202db0:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202db4:	078a                	slli	a5,a5,0x2
ffffffffc0202db6:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202db8:	24e7f763          	bgeu	a5,a4,ffffffffc0203006 <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0202dbc:	000bb503          	ld	a0,0(s7)
ffffffffc0202dc0:	fff80737          	lui	a4,0xfff80
ffffffffc0202dc4:	97ba                	add	a5,a5,a4
ffffffffc0202dc6:	079a                	slli	a5,a5,0x6
ffffffffc0202dc8:	953e                	add	a0,a0,a5
ffffffffc0202dca:	100027f3          	csrr	a5,sstatus
ffffffffc0202dce:	8b89                	andi	a5,a5,2
ffffffffc0202dd0:	18079363          	bnez	a5,ffffffffc0202f56 <pmm_init+0x708>
ffffffffc0202dd4:	000b3783          	ld	a5,0(s6)
ffffffffc0202dd8:	4585                	li	a1,1
ffffffffc0202dda:	739c                	ld	a5,32(a5)
ffffffffc0202ddc:	9782                	jalr	a5
    free_page(p);
    free_page(pde2page(pd0[0]));
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0202dde:	609c                	ld	a5,0(s1)
ffffffffc0202de0:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc0202de4:	12000073          	sfence.vma
ffffffffc0202de8:	100027f3          	csrr	a5,sstatus
ffffffffc0202dec:	8b89                	andi	a5,a5,2
ffffffffc0202dee:	18079963          	bnez	a5,ffffffffc0202f80 <pmm_init+0x732>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202df2:	000b3783          	ld	a5,0(s6)
ffffffffc0202df6:	779c                	ld	a5,40(a5)
ffffffffc0202df8:	9782                	jalr	a5
ffffffffc0202dfa:	842a                	mv	s0,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc0202dfc:	348c1363          	bne	s8,s0,ffffffffc0203142 <pmm_init+0x8f4>

    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc0202e00:	00004517          	auipc	a0,0x4
ffffffffc0202e04:	e0050513          	addi	a0,a0,-512 # ffffffffc0206c00 <default_pmm_manager+0x758>
ffffffffc0202e08:	b8cfd0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0202e0c:	7406                	ld	s0,96(sp)
ffffffffc0202e0e:	70a6                	ld	ra,104(sp)
ffffffffc0202e10:	64e6                	ld	s1,88(sp)
ffffffffc0202e12:	6946                	ld	s2,80(sp)
ffffffffc0202e14:	69a6                	ld	s3,72(sp)
ffffffffc0202e16:	6a06                	ld	s4,64(sp)
ffffffffc0202e18:	7ae2                	ld	s5,56(sp)
ffffffffc0202e1a:	7b42                	ld	s6,48(sp)
ffffffffc0202e1c:	7ba2                	ld	s7,40(sp)
ffffffffc0202e1e:	7c02                	ld	s8,32(sp)
ffffffffc0202e20:	6ce2                	ld	s9,24(sp)
ffffffffc0202e22:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc0202e24:	d1dfe06f          	j	ffffffffc0201b40 <kmalloc_init>
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202e28:	76fd                	lui	a3,0xfffff
ffffffffc0202e2a:	000a9797          	auipc	a5,0xa9
ffffffffc0202e2e:	9d178793          	addi	a5,a5,-1583 # ffffffffc02ab7fb <end+0xfff>
ffffffffc0202e32:	8ff5                	and	a5,a5,a3
    npage = PPN(mem_end);
ffffffffc0202e34:	000a8917          	auipc	s2,0xa8
ffffffffc0202e38:	98490913          	addi	s2,s2,-1660 # ffffffffc02aa7b8 <npage>
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202e3c:	000a8b97          	auipc	s7,0xa8
ffffffffc0202e40:	984b8b93          	addi	s7,s7,-1660 # ffffffffc02aa7c0 <pages>
    npage = PPN(mem_end);
ffffffffc0202e44:	000886b7          	lui	a3,0x88
ffffffffc0202e48:	00d93023          	sd	a3,0(s2)
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0202e4c:	00fbb023          	sd	a5,0(s7)
    size_t nr_pages = npage - nbase;
ffffffffc0202e50:	68a1                	lui	a7,0x8
        mem_end = (KERNTOP - PHYSICAL_MEMORY_OFFSET);
ffffffffc0202e52:	84ba                	mv	s1,a4
ffffffffc0202e54:	b46d                	j	ffffffffc02028fe <pmm_init+0xb0>
        intr_disable();
ffffffffc0202e56:	b1ffd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202e5a:	000b3783          	ld	a5,0(s6)
ffffffffc0202e5e:	779c                	ld	a5,40(a5)
ffffffffc0202e60:	9782                	jalr	a5
ffffffffc0202e62:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202e64:	b0bfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202e68:	beb1                	j	ffffffffc02029c4 <pmm_init+0x176>
    if (PPN(pa) >= npage)
ffffffffc0202e6a:	00093703          	ld	a4,0(s2)
ffffffffc0202e6e:	00c45793          	srli	a5,s0,0xc
ffffffffc0202e72:	18e7fa63          	bgeu	a5,a4,ffffffffc0203006 <pmm_init+0x7b8>
    pmm_manager->init_memmap(base, n);
ffffffffc0202e76:	000b3703          	ld	a4,0(s6)
    return &pages[PPN(pa) - nbase];
ffffffffc0202e7a:	000bb503          	ld	a0,0(s7)
ffffffffc0202e7e:	fff806b7          	lui	a3,0xfff80
ffffffffc0202e82:	97b6                	add	a5,a5,a3
ffffffffc0202e84:	6b18                	ld	a4,16(a4)
        init_memmap(pa2page(free_start), (free_end - free_start) / PGSIZE);
ffffffffc0202e86:	408485b3          	sub	a1,s1,s0
ffffffffc0202e8a:	079a                	slli	a5,a5,0x6
    pmm_manager->init_memmap(base, n);
ffffffffc0202e8c:	81b1                	srli	a1,a1,0xc
ffffffffc0202e8e:	953e                	add	a0,a0,a5
ffffffffc0202e90:	9702                	jalr	a4
}
ffffffffc0202e92:	b4cd                	j	ffffffffc0202974 <pmm_init+0x126>
        intr_disable();
ffffffffc0202e94:	ae1fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202e98:	000b3783          	ld	a5,0(s6)
ffffffffc0202e9c:	4505                	li	a0,1
ffffffffc0202e9e:	6f9c                	ld	a5,24(a5)
ffffffffc0202ea0:	9782                	jalr	a5
ffffffffc0202ea2:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202ea4:	acbfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202ea8:	beed                	j	ffffffffc0202aa2 <pmm_init+0x254>
        intr_disable();
ffffffffc0202eaa:	acbfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202eae:	000b3783          	ld	a5,0(s6)
ffffffffc0202eb2:	4505                	li	a0,1
ffffffffc0202eb4:	6f9c                	ld	a5,24(a5)
ffffffffc0202eb6:	9782                	jalr	a5
ffffffffc0202eb8:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202eba:	ab5fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202ebe:	b691                	j	ffffffffc0202a02 <pmm_init+0x1b4>
ffffffffc0202ec0:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202ec2:	ab3fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202ec6:	000b3783          	ld	a5,0(s6)
ffffffffc0202eca:	6522                	ld	a0,8(sp)
ffffffffc0202ecc:	4585                	li	a1,1
ffffffffc0202ece:	739c                	ld	a5,32(a5)
ffffffffc0202ed0:	9782                	jalr	a5
        intr_enable();
ffffffffc0202ed2:	a9dfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
    boot_pgdir_va[0] = 0;
ffffffffc0202ed6:	609c                	ld	a5,0(s1)
ffffffffc0202ed8:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc0202edc:	12000073          	sfence.vma
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202ee0:	100027f3          	csrr	a5,sstatus
ffffffffc0202ee4:	8b89                	andi	a5,a5,2
ffffffffc0202ee6:	d2078ce3          	beqz	a5,ffffffffc0202c1e <pmm_init+0x3d0>
        intr_disable();
ffffffffc0202eea:	a8bfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202eee:	000b3783          	ld	a5,0(s6)
ffffffffc0202ef2:	779c                	ld	a5,40(a5)
ffffffffc0202ef4:	9782                	jalr	a5
ffffffffc0202ef6:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202ef8:	a77fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202efc:	b335                	j	ffffffffc0202c28 <pmm_init+0x3da>
ffffffffc0202efe:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202f00:	a75fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202f04:	000b3783          	ld	a5,0(s6)
ffffffffc0202f08:	6522                	ld	a0,8(sp)
ffffffffc0202f0a:	4585                	li	a1,1
ffffffffc0202f0c:	739c                	ld	a5,32(a5)
ffffffffc0202f0e:	9782                	jalr	a5
        intr_enable();
ffffffffc0202f10:	a5ffd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202f14:	b1d1                	j	ffffffffc0202bd8 <pmm_init+0x38a>
        intr_disable();
ffffffffc0202f16:	a5ffd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202f1a:	000b3783          	ld	a5,0(s6)
ffffffffc0202f1e:	779c                	ld	a5,40(a5)
ffffffffc0202f20:	9782                	jalr	a5
ffffffffc0202f22:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc0202f24:	a4bfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202f28:	b315                	j	ffffffffc0202c4c <pmm_init+0x3fe>
        intr_disable();
ffffffffc0202f2a:	a4bfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202f2e:	000b3783          	ld	a5,0(s6)
ffffffffc0202f32:	4505                	li	a0,1
ffffffffc0202f34:	6f9c                	ld	a5,24(a5)
ffffffffc0202f36:	9782                	jalr	a5
ffffffffc0202f38:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0202f3a:	a35fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202f3e:	bb95                	j	ffffffffc0202cb2 <pmm_init+0x464>
        intr_disable();
ffffffffc0202f40:	a35fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202f44:	000b3783          	ld	a5,0(s6)
ffffffffc0202f48:	4585                	li	a1,1
ffffffffc0202f4a:	8552                	mv	a0,s4
ffffffffc0202f4c:	739c                	ld	a5,32(a5)
ffffffffc0202f4e:	9782                	jalr	a5
        intr_enable();
ffffffffc0202f50:	a1ffd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202f54:	b525                	j	ffffffffc0202d7c <pmm_init+0x52e>
ffffffffc0202f56:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202f58:	a1dfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202f5c:	000b3783          	ld	a5,0(s6)
ffffffffc0202f60:	6522                	ld	a0,8(sp)
ffffffffc0202f62:	4585                	li	a1,1
ffffffffc0202f64:	739c                	ld	a5,32(a5)
ffffffffc0202f66:	9782                	jalr	a5
        intr_enable();
ffffffffc0202f68:	a07fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
    boot_pgdir_va[0] = 0;
ffffffffc0202f6c:	609c                	ld	a5,0(s1)
ffffffffc0202f6e:	0007b023          	sd	zero,0(a5)
ffffffffc0202f72:	12000073          	sfence.vma
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202f76:	100027f3          	csrr	a5,sstatus
ffffffffc0202f7a:	8b89                	andi	a5,a5,2
ffffffffc0202f7c:	e6078be3          	beqz	a5,ffffffffc0202df2 <pmm_init+0x5a4>
        intr_disable();
ffffffffc0202f80:	9f5fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0202f84:	000b3783          	ld	a5,0(s6)
ffffffffc0202f88:	779c                	ld	a5,40(a5)
ffffffffc0202f8a:	9782                	jalr	a5
ffffffffc0202f8c:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202f8e:	9e1fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202f92:	b5ad                	j	ffffffffc0202dfc <pmm_init+0x5ae>
ffffffffc0202f94:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202f96:	9dffd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202f9a:	000b3783          	ld	a5,0(s6)
ffffffffc0202f9e:	6522                	ld	a0,8(sp)
ffffffffc0202fa0:	4585                	li	a1,1
ffffffffc0202fa2:	739c                	ld	a5,32(a5)
ffffffffc0202fa4:	9782                	jalr	a5
        intr_enable();
ffffffffc0202fa6:	9c9fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202faa:	b509                	j	ffffffffc0202dac <pmm_init+0x55e>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0202fac:	86a2                	mv	a3,s0
ffffffffc0202fae:	00003617          	auipc	a2,0x3
ffffffffc0202fb2:	53260613          	addi	a2,a2,1330 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0202fb6:	26100593          	li	a1,609
ffffffffc0202fba:	00003517          	auipc	a0,0x3
ffffffffc0202fbe:	63e50513          	addi	a0,a0,1598 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0202fc2:	c8cfd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202fc6:	00004697          	auipc	a3,0x4
ffffffffc0202fca:	a9a68693          	addi	a3,a3,-1382 # ffffffffc0206a60 <default_pmm_manager+0x5b8>
ffffffffc0202fce:	00003617          	auipc	a2,0x3
ffffffffc0202fd2:	12a60613          	addi	a2,a2,298 # ffffffffc02060f8 <commands+0x748>
ffffffffc0202fd6:	26100593          	li	a1,609
ffffffffc0202fda:	00003517          	auipc	a0,0x3
ffffffffc0202fde:	61e50513          	addi	a0,a0,1566 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0202fe2:	c6cfd0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0202fe6:	00004697          	auipc	a3,0x4
ffffffffc0202fea:	aba68693          	addi	a3,a3,-1350 # ffffffffc0206aa0 <default_pmm_manager+0x5f8>
ffffffffc0202fee:	00003617          	auipc	a2,0x3
ffffffffc0202ff2:	10a60613          	addi	a2,a2,266 # ffffffffc02060f8 <commands+0x748>
ffffffffc0202ff6:	26200593          	li	a1,610
ffffffffc0202ffa:	00003517          	auipc	a0,0x3
ffffffffc0202ffe:	5fe50513          	addi	a0,a0,1534 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203002:	c4cfd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203006:	d01fe0ef          	jal	ra,ffffffffc0201d06 <pa2page.part.0>
    assert(strlen((const char *)0x100) == 0);
ffffffffc020300a:	00004697          	auipc	a3,0x4
ffffffffc020300e:	bce68693          	addi	a3,a3,-1074 # ffffffffc0206bd8 <default_pmm_manager+0x730>
ffffffffc0203012:	00003617          	auipc	a2,0x3
ffffffffc0203016:	0e660613          	addi	a2,a2,230 # ffffffffc02060f8 <commands+0x748>
ffffffffc020301a:	27300593          	li	a1,627
ffffffffc020301e:	00003517          	auipc	a0,0x3
ffffffffc0203022:	5da50513          	addi	a0,a0,1498 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203026:	c28fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc020302a:	00004697          	auipc	a3,0x4
ffffffffc020302e:	aa668693          	addi	a3,a3,-1370 # ffffffffc0206ad0 <default_pmm_manager+0x628>
ffffffffc0203032:	00003617          	auipc	a2,0x3
ffffffffc0203036:	0c660613          	addi	a2,a2,198 # ffffffffc02060f8 <commands+0x748>
ffffffffc020303a:	26900593          	li	a1,617
ffffffffc020303e:	00003517          	auipc	a0,0x3
ffffffffc0203042:	5ba50513          	addi	a0,a0,1466 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203046:	c08fd0ef          	jal	ra,ffffffffc020044e <__panic>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc020304a:	00003617          	auipc	a2,0x3
ffffffffc020304e:	53e60613          	addi	a2,a2,1342 # ffffffffc0206588 <default_pmm_manager+0xe0>
ffffffffc0203052:	0de00593          	li	a1,222
ffffffffc0203056:	00003517          	auipc	a0,0x3
ffffffffc020305a:	5a250513          	addi	a0,a0,1442 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc020305e:	bf0fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc0203062:	00003697          	auipc	a3,0x3
ffffffffc0203066:	6d668693          	addi	a3,a3,1750 # ffffffffc0206738 <default_pmm_manager+0x290>
ffffffffc020306a:	00003617          	auipc	a2,0x3
ffffffffc020306e:	08e60613          	addi	a2,a2,142 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203072:	22200593          	li	a1,546
ffffffffc0203076:	00003517          	auipc	a0,0x3
ffffffffc020307a:	58250513          	addi	a0,a0,1410 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc020307e:	bd0fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc0203082:	00003697          	auipc	a3,0x3
ffffffffc0203086:	6d668693          	addi	a3,a3,1750 # ffffffffc0206758 <default_pmm_manager+0x2b0>
ffffffffc020308a:	00003617          	auipc	a2,0x3
ffffffffc020308e:	06e60613          	addi	a2,a2,110 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203092:	22300593          	li	a1,547
ffffffffc0203096:	00003517          	auipc	a0,0x3
ffffffffc020309a:	56250513          	addi	a0,a0,1378 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc020309e:	bb0fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 1);
ffffffffc02030a2:	00004697          	auipc	a3,0x4
ffffffffc02030a6:	a6e68693          	addi	a3,a3,-1426 # ffffffffc0206b10 <default_pmm_manager+0x668>
ffffffffc02030aa:	00003617          	auipc	a2,0x3
ffffffffc02030ae:	04e60613          	addi	a2,a2,78 # ffffffffc02060f8 <commands+0x748>
ffffffffc02030b2:	26a00593          	li	a1,618
ffffffffc02030b6:	00003517          	auipc	a0,0x3
ffffffffc02030ba:	54250513          	addi	a0,a0,1346 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02030be:	b90fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc02030c2:	00004697          	auipc	a3,0x4
ffffffffc02030c6:	a6668693          	addi	a3,a3,-1434 # ffffffffc0206b28 <default_pmm_manager+0x680>
ffffffffc02030ca:	00003617          	auipc	a2,0x3
ffffffffc02030ce:	02e60613          	addi	a2,a2,46 # ffffffffc02060f8 <commands+0x748>
ffffffffc02030d2:	26b00593          	li	a1,619
ffffffffc02030d6:	00003517          	auipc	a0,0x3
ffffffffc02030da:	52250513          	addi	a0,a0,1314 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02030de:	b70fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 2);
ffffffffc02030e2:	00004697          	auipc	a3,0x4
ffffffffc02030e6:	a8e68693          	addi	a3,a3,-1394 # ffffffffc0206b70 <default_pmm_manager+0x6c8>
ffffffffc02030ea:	00003617          	auipc	a2,0x3
ffffffffc02030ee:	00e60613          	addi	a2,a2,14 # ffffffffc02060f8 <commands+0x748>
ffffffffc02030f2:	26c00593          	li	a1,620
ffffffffc02030f6:	00003517          	auipc	a0,0x3
ffffffffc02030fa:	50250513          	addi	a0,a0,1282 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02030fe:	b50fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc0203102:	00004697          	auipc	a3,0x4
ffffffffc0203106:	a9e68693          	addi	a3,a3,-1378 # ffffffffc0206ba0 <default_pmm_manager+0x6f8>
ffffffffc020310a:	00003617          	auipc	a2,0x3
ffffffffc020310e:	fee60613          	addi	a2,a2,-18 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203112:	27000593          	li	a1,624
ffffffffc0203116:	00003517          	auipc	a0,0x3
ffffffffc020311a:	4e250513          	addi	a0,a0,1250 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc020311e:	b30fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 0);
ffffffffc0203122:	00004697          	auipc	a3,0x4
ffffffffc0203126:	8ae68693          	addi	a3,a3,-1874 # ffffffffc02069d0 <default_pmm_manager+0x528>
ffffffffc020312a:	00003617          	auipc	a2,0x3
ffffffffc020312e:	fce60613          	addi	a2,a2,-50 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203132:	24700593          	li	a1,583
ffffffffc0203136:	00003517          	auipc	a0,0x3
ffffffffc020313a:	4c250513          	addi	a0,a0,1218 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc020313e:	b10fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0203142:	00004697          	auipc	a3,0x4
ffffffffc0203146:	8d668693          	addi	a3,a3,-1834 # ffffffffc0206a18 <default_pmm_manager+0x570>
ffffffffc020314a:	00003617          	auipc	a2,0x3
ffffffffc020314e:	fae60613          	addi	a2,a2,-82 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203152:	27c00593          	li	a1,636
ffffffffc0203156:	00003517          	auipc	a0,0x3
ffffffffc020315a:	4a250513          	addi	a0,a0,1186 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc020315e:	af0fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: invalid physical memory info from DTB");
ffffffffc0203162:	00003617          	auipc	a2,0x3
ffffffffc0203166:	50660613          	addi	a2,a2,1286 # ffffffffc0206668 <default_pmm_manager+0x1c0>
ffffffffc020316a:	06400593          	li	a1,100
ffffffffc020316e:	00003517          	auipc	a0,0x3
ffffffffc0203172:	48a50513          	addi	a0,a0,1162 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203176:	ad8fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: physical memory range is invalid");
ffffffffc020317a:	00003617          	auipc	a2,0x3
ffffffffc020317e:	52660613          	addi	a2,a2,1318 # ffffffffc02066a0 <default_pmm_manager+0x1f8>
ffffffffc0203182:	07200593          	li	a1,114
ffffffffc0203186:	00003517          	auipc	a0,0x3
ffffffffc020318a:	47250513          	addi	a0,a0,1138 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc020318e:	ac0fd0ef          	jal	ra,ffffffffc020044e <__panic>
    uintptr_t pages_pa = PADDR(pages);
ffffffffc0203192:	86a2                	mv	a3,s0
ffffffffc0203194:	00003617          	auipc	a2,0x3
ffffffffc0203198:	3f460613          	addi	a2,a2,1012 # ffffffffc0206588 <default_pmm_manager+0xe0>
ffffffffc020319c:	08700593          	li	a1,135
ffffffffc02031a0:	00003517          	auipc	a0,0x3
ffffffffc02031a4:	45850513          	addi	a0,a0,1112 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02031a8:	aa6fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc02031ac:	00004697          	auipc	a3,0x4
ffffffffc02031b0:	80c68693          	addi	a3,a3,-2036 # ffffffffc02069b8 <default_pmm_manager+0x510>
ffffffffc02031b4:	00003617          	auipc	a2,0x3
ffffffffc02031b8:	f4460613          	addi	a2,a2,-188 # ffffffffc02060f8 <commands+0x748>
ffffffffc02031bc:	24000593          	li	a1,576
ffffffffc02031c0:	00003517          	auipc	a0,0x3
ffffffffc02031c4:	43850513          	addi	a0,a0,1080 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02031c8:	a86fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 1);
ffffffffc02031cc:	00003697          	auipc	a3,0x3
ffffffffc02031d0:	67468693          	addi	a3,a3,1652 # ffffffffc0206840 <default_pmm_manager+0x398>
ffffffffc02031d4:	00003617          	auipc	a2,0x3
ffffffffc02031d8:	f2460613          	addi	a2,a2,-220 # ffffffffc02060f8 <commands+0x748>
ffffffffc02031dc:	24300593          	li	a1,579
ffffffffc02031e0:	00003517          	auipc	a0,0x3
ffffffffc02031e4:	41850513          	addi	a0,a0,1048 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02031e8:	a66fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02031ec:	00003697          	auipc	a3,0x3
ffffffffc02031f0:	7b468693          	addi	a3,a3,1972 # ffffffffc02069a0 <default_pmm_manager+0x4f8>
ffffffffc02031f4:	00003617          	auipc	a2,0x3
ffffffffc02031f8:	f0460613          	addi	a2,a2,-252 # ffffffffc02060f8 <commands+0x748>
ffffffffc02031fc:	24400593          	li	a1,580
ffffffffc0203200:	00003517          	auipc	a0,0x3
ffffffffc0203204:	3f850513          	addi	a0,a0,1016 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203208:	a46fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc020320c:	00004697          	auipc	a3,0x4
ffffffffc0203210:	8ac68693          	addi	a3,a3,-1876 # ffffffffc0206ab8 <default_pmm_manager+0x610>
ffffffffc0203214:	00003617          	auipc	a2,0x3
ffffffffc0203218:	ee460613          	addi	a2,a2,-284 # ffffffffc02060f8 <commands+0x748>
ffffffffc020321c:	26500593          	li	a1,613
ffffffffc0203220:	00003517          	auipc	a0,0x3
ffffffffc0203224:	3d850513          	addi	a0,a0,984 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203228:	a26fd0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc020322c:	00003617          	auipc	a2,0x3
ffffffffc0203230:	2b460613          	addi	a2,a2,692 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0203234:	22f00593          	li	a1,559
ffffffffc0203238:	00003517          	auipc	a0,0x3
ffffffffc020323c:	3c050513          	addi	a0,a0,960 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203240:	a0efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0203244:	00003697          	auipc	a3,0x3
ffffffffc0203248:	5e468693          	addi	a3,a3,1508 # ffffffffc0206828 <default_pmm_manager+0x380>
ffffffffc020324c:	00003617          	auipc	a2,0x3
ffffffffc0203250:	eac60613          	addi	a2,a2,-340 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203254:	22c00593          	li	a1,556
ffffffffc0203258:	00003517          	auipc	a0,0x3
ffffffffc020325c:	3a050513          	addi	a0,a0,928 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203260:	9eefd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0203264:	00003697          	auipc	a3,0x3
ffffffffc0203268:	7b468693          	addi	a3,a3,1972 # ffffffffc0206a18 <default_pmm_manager+0x570>
ffffffffc020326c:	00003617          	auipc	a2,0x3
ffffffffc0203270:	e8c60613          	addi	a2,a2,-372 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203274:	25200593          	li	a1,594
ffffffffc0203278:	00003517          	auipc	a0,0x3
ffffffffc020327c:	38050513          	addi	a0,a0,896 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203280:	9cefd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0203284:	00003697          	auipc	a3,0x3
ffffffffc0203288:	6d468693          	addi	a3,a3,1748 # ffffffffc0206958 <default_pmm_manager+0x4b0>
ffffffffc020328c:	00003617          	auipc	a2,0x3
ffffffffc0203290:	e6c60613          	addi	a2,a2,-404 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203294:	23b00593          	li	a1,571
ffffffffc0203298:	00003517          	auipc	a0,0x3
ffffffffc020329c:	36050513          	addi	a0,a0,864 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02032a0:	9aefd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 2);
ffffffffc02032a4:	00003697          	auipc	a3,0x3
ffffffffc02032a8:	6e468693          	addi	a3,a3,1764 # ffffffffc0206988 <default_pmm_manager+0x4e0>
ffffffffc02032ac:	00003617          	auipc	a2,0x3
ffffffffc02032b0:	e4c60613          	addi	a2,a2,-436 # ffffffffc02060f8 <commands+0x748>
ffffffffc02032b4:	23c00593          	li	a1,572
ffffffffc02032b8:	00003517          	auipc	a0,0x3
ffffffffc02032bc:	34050513          	addi	a0,a0,832 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02032c0:	98efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc02032c4:	00003697          	auipc	a3,0x3
ffffffffc02032c8:	6dc68693          	addi	a3,a3,1756 # ffffffffc02069a0 <default_pmm_manager+0x4f8>
ffffffffc02032cc:	00003617          	auipc	a2,0x3
ffffffffc02032d0:	e2c60613          	addi	a2,a2,-468 # ffffffffc02060f8 <commands+0x748>
ffffffffc02032d4:	23d00593          	li	a1,573
ffffffffc02032d8:	00003517          	auipc	a0,0x3
ffffffffc02032dc:	32050513          	addi	a0,a0,800 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02032e0:	96efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02032e4:	00003697          	auipc	a3,0x3
ffffffffc02032e8:	5e468693          	addi	a3,a3,1508 # ffffffffc02068c8 <default_pmm_manager+0x420>
ffffffffc02032ec:	00003617          	auipc	a2,0x3
ffffffffc02032f0:	e0c60613          	addi	a2,a2,-500 # ffffffffc02060f8 <commands+0x748>
ffffffffc02032f4:	23e00593          	li	a1,574
ffffffffc02032f8:	00003517          	auipc	a0,0x3
ffffffffc02032fc:	30050513          	addi	a0,a0,768 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203300:	94efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0203304:	00003697          	auipc	a3,0x3
ffffffffc0203308:	52468693          	addi	a3,a3,1316 # ffffffffc0206828 <default_pmm_manager+0x380>
ffffffffc020330c:	00003617          	auipc	a2,0x3
ffffffffc0203310:	dec60613          	addi	a2,a2,-532 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203314:	23f00593          	li	a1,575
ffffffffc0203318:	00003517          	auipc	a0,0x3
ffffffffc020331c:	2e050513          	addi	a0,a0,736 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203320:	92efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0203324:	00003697          	auipc	a3,0x3
ffffffffc0203328:	67c68693          	addi	a3,a3,1660 # ffffffffc02069a0 <default_pmm_manager+0x4f8>
ffffffffc020332c:	00003617          	auipc	a2,0x3
ffffffffc0203330:	dcc60613          	addi	a2,a2,-564 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203334:	24800593          	li	a1,584
ffffffffc0203338:	00003517          	auipc	a0,0x3
ffffffffc020333c:	2c050513          	addi	a0,a0,704 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203340:	90efd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0203344:	00003697          	auipc	a3,0x3
ffffffffc0203348:	6a468693          	addi	a3,a3,1700 # ffffffffc02069e8 <default_pmm_manager+0x540>
ffffffffc020334c:	00003617          	auipc	a2,0x3
ffffffffc0203350:	dac60613          	addi	a2,a2,-596 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203354:	24a00593          	li	a1,586
ffffffffc0203358:	00003517          	auipc	a0,0x3
ffffffffc020335c:	2a050513          	addi	a0,a0,672 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203360:	8eefd0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc0203364:	00003617          	auipc	a2,0x3
ffffffffc0203368:	17c60613          	addi	a2,a2,380 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc020336c:	07100593          	li	a1,113
ffffffffc0203370:	00003517          	auipc	a0,0x3
ffffffffc0203374:	19850513          	addi	a0,a0,408 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0203378:	8d6fd0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc020337c:	86d6                	mv	a3,s5
ffffffffc020337e:	00003617          	auipc	a2,0x3
ffffffffc0203382:	16260613          	addi	a2,a2,354 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0203386:	23000593          	li	a1,560
ffffffffc020338a:	00003517          	auipc	a0,0x3
ffffffffc020338e:	26e50513          	addi	a0,a0,622 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203392:	8bcfd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0203396:	00003697          	auipc	a3,0x3
ffffffffc020339a:	4c268693          	addi	a3,a3,1218 # ffffffffc0206858 <default_pmm_manager+0x3b0>
ffffffffc020339e:	00003617          	auipc	a2,0x3
ffffffffc02033a2:	d5a60613          	addi	a2,a2,-678 # ffffffffc02060f8 <commands+0x748>
ffffffffc02033a6:	23100593          	li	a1,561
ffffffffc02033aa:	00003517          	auipc	a0,0x3
ffffffffc02033ae:	24e50513          	addi	a0,a0,590 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02033b2:	89cfd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc02033b6:	00003697          	auipc	a3,0x3
ffffffffc02033ba:	4d268693          	addi	a3,a3,1234 # ffffffffc0206888 <default_pmm_manager+0x3e0>
ffffffffc02033be:	00003617          	auipc	a2,0x3
ffffffffc02033c2:	d3a60613          	addi	a2,a2,-710 # ffffffffc02060f8 <commands+0x748>
ffffffffc02033c6:	23400593          	li	a1,564
ffffffffc02033ca:	00003517          	auipc	a0,0x3
ffffffffc02033ce:	22e50513          	addi	a0,a0,558 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02033d2:	87cfd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02033d6:	00003697          	auipc	a3,0x3
ffffffffc02033da:	4f268693          	addi	a3,a3,1266 # ffffffffc02068c8 <default_pmm_manager+0x420>
ffffffffc02033de:	00003617          	auipc	a2,0x3
ffffffffc02033e2:	d1a60613          	addi	a2,a2,-742 # ffffffffc02060f8 <commands+0x748>
ffffffffc02033e6:	23500593          	li	a1,565
ffffffffc02033ea:	00003517          	auipc	a0,0x3
ffffffffc02033ee:	20e50513          	addi	a0,a0,526 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02033f2:	85cfd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_U);
ffffffffc02033f6:	00003697          	auipc	a3,0x3
ffffffffc02033fa:	50a68693          	addi	a3,a3,1290 # ffffffffc0206900 <default_pmm_manager+0x458>
ffffffffc02033fe:	00003617          	auipc	a2,0x3
ffffffffc0203402:	cfa60613          	addi	a2,a2,-774 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203406:	23600593          	li	a1,566
ffffffffc020340a:	00003517          	auipc	a0,0x3
ffffffffc020340e:	1ee50513          	addi	a0,a0,494 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203412:	83cfd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_W);
ffffffffc0203416:	00003697          	auipc	a3,0x3
ffffffffc020341a:	4fa68693          	addi	a3,a3,1274 # ffffffffc0206910 <default_pmm_manager+0x468>
ffffffffc020341e:	00003617          	auipc	a2,0x3
ffffffffc0203422:	cda60613          	addi	a2,a2,-806 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203426:	23700593          	li	a1,567
ffffffffc020342a:	00003517          	auipc	a0,0x3
ffffffffc020342e:	1ce50513          	addi	a0,a0,462 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203432:	81cfd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0203436:	00003697          	auipc	a3,0x3
ffffffffc020343a:	4ea68693          	addi	a3,a3,1258 # ffffffffc0206920 <default_pmm_manager+0x478>
ffffffffc020343e:	00003617          	auipc	a2,0x3
ffffffffc0203442:	cba60613          	addi	a2,a2,-838 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203446:	23800593          	li	a1,568
ffffffffc020344a:	00003517          	auipc	a0,0x3
ffffffffc020344e:	1ae50513          	addi	a0,a0,430 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203452:	ffdfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 1);
ffffffffc0203456:	00003697          	auipc	a3,0x3
ffffffffc020345a:	4ea68693          	addi	a3,a3,1258 # ffffffffc0206940 <default_pmm_manager+0x498>
ffffffffc020345e:	00003617          	auipc	a2,0x3
ffffffffc0203462:	c9a60613          	addi	a2,a2,-870 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203466:	23900593          	li	a1,569
ffffffffc020346a:	00003517          	auipc	a0,0x3
ffffffffc020346e:	18e50513          	addi	a0,a0,398 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203472:	fddfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0203476:	00003697          	auipc	a3,0x3
ffffffffc020347a:	32268693          	addi	a3,a3,802 # ffffffffc0206798 <default_pmm_manager+0x2f0>
ffffffffc020347e:	00003617          	auipc	a2,0x3
ffffffffc0203482:	c7a60613          	addi	a2,a2,-902 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203486:	22400593          	li	a1,548
ffffffffc020348a:	00003517          	auipc	a0,0x3
ffffffffc020348e:	16e50513          	addi	a0,a0,366 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203492:	fbdfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0203496:	00003697          	auipc	a3,0x3
ffffffffc020349a:	33268693          	addi	a3,a3,818 # ffffffffc02067c8 <default_pmm_manager+0x320>
ffffffffc020349e:	00003617          	auipc	a2,0x3
ffffffffc02034a2:	c5a60613          	addi	a2,a2,-934 # ffffffffc02060f8 <commands+0x748>
ffffffffc02034a6:	22800593          	li	a1,552
ffffffffc02034aa:	00003517          	auipc	a0,0x3
ffffffffc02034ae:	14e50513          	addi	a0,a0,334 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02034b2:	f9dfc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc02034b6:	00003697          	auipc	a3,0x3
ffffffffc02034ba:	34268693          	addi	a3,a3,834 # ffffffffc02067f8 <default_pmm_manager+0x350>
ffffffffc02034be:	00003617          	auipc	a2,0x3
ffffffffc02034c2:	c3a60613          	addi	a2,a2,-966 # ffffffffc02060f8 <commands+0x748>
ffffffffc02034c6:	22b00593          	li	a1,555
ffffffffc02034ca:	00003517          	auipc	a0,0x3
ffffffffc02034ce:	12e50513          	addi	a0,a0,302 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02034d2:	f7dfc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02034d6:	84dfe0ef          	jal	ra,ffffffffc0201d22 <pte2page.part.0>
    assert(page_ref(p1) == 1);
ffffffffc02034da:	00003697          	auipc	a3,0x3
ffffffffc02034de:	36668693          	addi	a3,a3,870 # ffffffffc0206840 <default_pmm_manager+0x398>
ffffffffc02034e2:	00003617          	auipc	a2,0x3
ffffffffc02034e6:	c1660613          	addi	a2,a2,-1002 # ffffffffc02060f8 <commands+0x748>
ffffffffc02034ea:	22d00593          	li	a1,557
ffffffffc02034ee:	00003517          	auipc	a0,0x3
ffffffffc02034f2:	10a50513          	addi	a0,a0,266 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02034f6:	f59fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02034fa <pgdir_alloc_page>:
{
ffffffffc02034fa:	7179                	addi	sp,sp,-48
ffffffffc02034fc:	ec26                	sd	s1,24(sp)
ffffffffc02034fe:	e84a                	sd	s2,16(sp)
ffffffffc0203500:	e052                	sd	s4,0(sp)
ffffffffc0203502:	f406                	sd	ra,40(sp)
ffffffffc0203504:	f022                	sd	s0,32(sp)
ffffffffc0203506:	e44e                	sd	s3,8(sp)
ffffffffc0203508:	8a2a                	mv	s4,a0
ffffffffc020350a:	84ae                	mv	s1,a1
ffffffffc020350c:	8932                	mv	s2,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020350e:	100027f3          	csrr	a5,sstatus
ffffffffc0203512:	8b89                	andi	a5,a5,2
        page = pmm_manager->alloc_pages(n);
ffffffffc0203514:	000a7997          	auipc	s3,0xa7
ffffffffc0203518:	2b498993          	addi	s3,s3,692 # ffffffffc02aa7c8 <pmm_manager>
ffffffffc020351c:	ef8d                	bnez	a5,ffffffffc0203556 <pgdir_alloc_page+0x5c>
ffffffffc020351e:	0009b783          	ld	a5,0(s3)
ffffffffc0203522:	4505                	li	a0,1
ffffffffc0203524:	6f9c                	ld	a5,24(a5)
ffffffffc0203526:	9782                	jalr	a5
ffffffffc0203528:	842a                	mv	s0,a0
    if (page != NULL)
ffffffffc020352a:	cc09                	beqz	s0,ffffffffc0203544 <pgdir_alloc_page+0x4a>
        if (page_insert(pgdir, page, la, perm) != 0)
ffffffffc020352c:	86ca                	mv	a3,s2
ffffffffc020352e:	8626                	mv	a2,s1
ffffffffc0203530:	85a2                	mv	a1,s0
ffffffffc0203532:	8552                	mv	a0,s4
ffffffffc0203534:	f17fe0ef          	jal	ra,ffffffffc020244a <page_insert>
ffffffffc0203538:	e915                	bnez	a0,ffffffffc020356c <pgdir_alloc_page+0x72>
        assert(page_ref(page) == 1);
ffffffffc020353a:	4018                	lw	a4,0(s0)
        page->pra_vaddr = la;
ffffffffc020353c:	fc04                	sd	s1,56(s0)
        assert(page_ref(page) == 1);
ffffffffc020353e:	4785                	li	a5,1
ffffffffc0203540:	04f71e63          	bne	a4,a5,ffffffffc020359c <pgdir_alloc_page+0xa2>
}
ffffffffc0203544:	70a2                	ld	ra,40(sp)
ffffffffc0203546:	8522                	mv	a0,s0
ffffffffc0203548:	7402                	ld	s0,32(sp)
ffffffffc020354a:	64e2                	ld	s1,24(sp)
ffffffffc020354c:	6942                	ld	s2,16(sp)
ffffffffc020354e:	69a2                	ld	s3,8(sp)
ffffffffc0203550:	6a02                	ld	s4,0(sp)
ffffffffc0203552:	6145                	addi	sp,sp,48
ffffffffc0203554:	8082                	ret
        intr_disable();
ffffffffc0203556:	c1efd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc020355a:	0009b783          	ld	a5,0(s3)
ffffffffc020355e:	4505                	li	a0,1
ffffffffc0203560:	6f9c                	ld	a5,24(a5)
ffffffffc0203562:	9782                	jalr	a5
ffffffffc0203564:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203566:	c08fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020356a:	b7c1                	j	ffffffffc020352a <pgdir_alloc_page+0x30>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020356c:	100027f3          	csrr	a5,sstatus
ffffffffc0203570:	8b89                	andi	a5,a5,2
ffffffffc0203572:	eb89                	bnez	a5,ffffffffc0203584 <pgdir_alloc_page+0x8a>
        pmm_manager->free_pages(base, n);
ffffffffc0203574:	0009b783          	ld	a5,0(s3)
ffffffffc0203578:	8522                	mv	a0,s0
ffffffffc020357a:	4585                	li	a1,1
ffffffffc020357c:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc020357e:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc0203580:	9782                	jalr	a5
    if (flag)
ffffffffc0203582:	b7c9                	j	ffffffffc0203544 <pgdir_alloc_page+0x4a>
        intr_disable();
ffffffffc0203584:	bf0fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0203588:	0009b783          	ld	a5,0(s3)
ffffffffc020358c:	8522                	mv	a0,s0
ffffffffc020358e:	4585                	li	a1,1
ffffffffc0203590:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc0203592:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc0203594:	9782                	jalr	a5
        intr_enable();
ffffffffc0203596:	bd8fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020359a:	b76d                	j	ffffffffc0203544 <pgdir_alloc_page+0x4a>
        assert(page_ref(page) == 1);
ffffffffc020359c:	00003697          	auipc	a3,0x3
ffffffffc02035a0:	68468693          	addi	a3,a3,1668 # ffffffffc0206c20 <default_pmm_manager+0x778>
ffffffffc02035a4:	00003617          	auipc	a2,0x3
ffffffffc02035a8:	b5460613          	addi	a2,a2,-1196 # ffffffffc02060f8 <commands+0x748>
ffffffffc02035ac:	20900593          	li	a1,521
ffffffffc02035b0:	00003517          	auipc	a0,0x3
ffffffffc02035b4:	04850513          	addi	a0,a0,72 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc02035b8:	e97fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02035bc <print_pgdir>:
    return 0;
}

// print_pgdir - 打印当前地址空间的有效映射区间与权限。
void print_pgdir(void)
{
ffffffffc02035bc:	711d                	addi	sp,sp,-96
    cprintf("-------------------- BEGIN --------------------\n");
ffffffffc02035be:	00003517          	auipc	a0,0x3
ffffffffc02035c2:	67a50513          	addi	a0,a0,1658 # ffffffffc0206c38 <default_pmm_manager+0x790>
{
ffffffffc02035c6:	f852                	sd	s4,48(sp)
ffffffffc02035c8:	ec86                	sd	ra,88(sp)
ffffffffc02035ca:	e8a2                	sd	s0,80(sp)
ffffffffc02035cc:	e4a6                	sd	s1,72(sp)
ffffffffc02035ce:	e0ca                	sd	s2,64(sp)
ffffffffc02035d0:	fc4e                	sd	s3,56(sp)
ffffffffc02035d2:	f456                	sd	s5,40(sp)
ffffffffc02035d4:	f05a                	sd	s6,32(sp)
ffffffffc02035d6:	ec5e                	sd	s7,24(sp)
ffffffffc02035d8:	e862                	sd	s8,16(sp)
ffffffffc02035da:	e466                	sd	s9,8(sp)
ffffffffc02035dc:	e06a                	sd	s10,0(sp)
    cprintf("-------------------- BEGIN --------------------\n");
ffffffffc02035de:	bb7fc0ef          	jal	ra,ffffffffc0200194 <cprintf>

    pde_t *pgdir = boot_pgdir_va;
    if (current != NULL && current->mm != NULL)
ffffffffc02035e2:	000a7797          	auipc	a5,0xa7
ffffffffc02035e6:	1fe7b783          	ld	a5,510(a5) # ffffffffc02aa7e0 <current>
    pde_t *pgdir = boot_pgdir_va;
ffffffffc02035ea:	000a7a17          	auipc	s4,0xa7
ffffffffc02035ee:	1c6a3a03          	ld	s4,454(s4) # ffffffffc02aa7b0 <boot_pgdir_va>
    if (current != NULL && current->mm != NULL)
ffffffffc02035f2:	c789                	beqz	a5,ffffffffc02035fc <print_pgdir+0x40>
ffffffffc02035f4:	779c                	ld	a5,40(a5)
ffffffffc02035f6:	c399                	beqz	a5,ffffffffc02035fc <print_pgdir+0x40>
    {
        pgdir = current->mm->pgdir;
ffffffffc02035f8:	0187ba03          	ld	s4,24(a5)
    }

    size_t left, right;
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc02035fc:	20100b13          	li	s6,513
{
ffffffffc0203600:	400009b7          	lui	s3,0x40000
    {
        if (!(pgdir[i] & PTE_V))
        {
            continue;
        }
        uintptr_t base = (uintptr_t)i << PDX1SHIFT;
ffffffffc0203604:	c0000bb7          	lui	s7,0xc0000
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc0203608:	0b7a                	slli	s6,s6,0x1e
{
ffffffffc020360a:	19fd                	addi	s3,s3,-1
        uintptr_t base = (uintptr_t)i << PDX1SHIFT;
ffffffffc020360c:	0b85                	addi	s7,s7,1
        while (start < right && (table[start] & PTE_USER) == perm)
ffffffffc020360e:	20000913          	li	s2,512
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc0203612:	1b7d                	addi	s6,s6,-1
ffffffffc0203614:	a08d                	j	ffffffffc0203676 <print_pgdir+0xba>
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc0203616:	0107f713          	andi	a4,a5,16
ffffffffc020361a:	07500693          	li	a3,117
        if (!PTE_TABLE(pgdir[i]))
        {
            // 一级页表项直接作为 1GB 大页使用。
            cprintf("  PDE %p-%p %s\n", base, base + PDSIZE - 1,
                    perm2str(pgdir[i] & PTE_USER));
ffffffffc020361e:	2781                	sext.w	a5,a5
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc0203620:	e319                	bnez	a4,ffffffffc0203626 <print_pgdir+0x6a>
ffffffffc0203622:	02d00693          	li	a3,45
ffffffffc0203626:	000a7717          	auipc	a4,0xa7
ffffffffc020362a:	1aa70713          	addi	a4,a4,426 # ffffffffc02aa7d0 <str.0>
ffffffffc020362e:	00d70023          	sb	a3,0(a4)
    str[1] = 'r';
ffffffffc0203632:	07200693          	li	a3,114
ffffffffc0203636:	00d700a3          	sb	a3,1(a4)
    str[2] = (perm & PTE_W) ? 'w' : '-';
ffffffffc020363a:	8b91                	andi	a5,a5,4
ffffffffc020363c:	07700813          	li	a6,119
ffffffffc0203640:	e399                	bnez	a5,ffffffffc0203646 <print_pgdir+0x8a>
ffffffffc0203642:	02d00813          	li	a6,45
            cprintf("  PDE %p-%p %s\n", base, base + PDSIZE - 1,
ffffffffc0203646:	000a7697          	auipc	a3,0xa7
ffffffffc020364a:	18a68693          	addi	a3,a3,394 # ffffffffc02aa7d0 <str.0>
ffffffffc020364e:	864e                	mv	a2,s3
ffffffffc0203650:	85e6                	mv	a1,s9
ffffffffc0203652:	00003517          	auipc	a0,0x3
ffffffffc0203656:	61e50513          	addi	a0,a0,1566 # ffffffffc0206c70 <default_pmm_manager+0x7c8>
    str[2] = (perm & PTE_W) ? 'w' : '-';
ffffffffc020365a:	01070123          	sb	a6,2(a4)
    str[3] = '\0';
ffffffffc020365e:	000a7797          	auipc	a5,0xa7
ffffffffc0203662:	16078aa3          	sb	zero,373(a5) # ffffffffc02aa7d3 <str.0+0x3>
            cprintf("  PDE %p-%p %s\n", base, base + PDSIZE - 1,
ffffffffc0203666:	b2ffc0ef          	jal	ra,ffffffffc0200194 <cprintf>
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc020366a:	400007b7          	lui	a5,0x40000
ffffffffc020366e:	99be                	add	s3,s3,a5
ffffffffc0203670:	0a21                	addi	s4,s4,8
ffffffffc0203672:	0f698463          	beq	s3,s6,ffffffffc020375a <print_pgdir+0x19e>
        if (!(pgdir[i] & PTE_V))
ffffffffc0203676:	000a3783          	ld	a5,0(s4)
ffffffffc020367a:	0017f713          	andi	a4,a5,1
ffffffffc020367e:	d775                	beqz	a4,ffffffffc020366a <print_pgdir+0xae>
        if (!PTE_TABLE(pgdir[i]))
ffffffffc0203680:	00f7f713          	andi	a4,a5,15
ffffffffc0203684:	4685                	li	a3,1
        uintptr_t base = (uintptr_t)i << PDX1SHIFT;
ffffffffc0203686:	01798cb3          	add	s9,s3,s7
        if (!PTE_TABLE(pgdir[i]))
ffffffffc020368a:	f8d716e3          	bne	a4,a3,ffffffffc0203616 <print_pgdir+0x5a>
            continue;
        }
        pte_t *pt = (pte_t *)KADDR(PDE_ADDR(pgdir[i]));
ffffffffc020368e:	078a                	slli	a5,a5,0x2
ffffffffc0203690:	76fd                	lui	a3,0xfffff
ffffffffc0203692:	8efd                	and	a3,a3,a5
ffffffffc0203694:	00c6d793          	srli	a5,a3,0xc
ffffffffc0203698:	000a7717          	auipc	a4,0xa7
ffffffffc020369c:	12073703          	ld	a4,288(a4) # ffffffffc02aa7b8 <npage>
ffffffffc02036a0:	0ee7f063          	bgeu	a5,a4,ffffffffc0203780 <print_pgdir+0x1c4>
ffffffffc02036a4:	000a7497          	auipc	s1,0xa7
ffffffffc02036a8:	1344b483          	ld	s1,308(s1) # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc02036ac:	94b6                	add	s1,s1,a3
        size_t j = 0;
ffffffffc02036ae:	4401                	li	s0,0
    while (start < right && !(table[start] & PTE_V))
ffffffffc02036b0:	1ff00c13          	li	s8,511
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc02036b4:	000a7d17          	auipc	s10,0xa7
ffffffffc02036b8:	11cd0d13          	addi	s10,s10,284 # ffffffffc02aa7d0 <str.0>
    str[1] = 'r';
ffffffffc02036bc:	07200a93          	li	s5,114
    while (start < right && !(table[start] & PTE_V))
ffffffffc02036c0:	00341793          	slli	a5,s0,0x3
ffffffffc02036c4:	97a6                	add	a5,a5,s1
ffffffffc02036c6:	a021                	j	ffffffffc02036ce <print_pgdir+0x112>
ffffffffc02036c8:	07a1                	addi	a5,a5,8
ffffffffc02036ca:	fa8c60e3          	bltu	s8,s0,ffffffffc020366a <print_pgdir+0xae>
ffffffffc02036ce:	6398                	ld	a4,0(a5)
ffffffffc02036d0:	85a2                	mv	a1,s0
        start++;
ffffffffc02036d2:	0405                	addi	s0,s0,1
    while (start < right && !(table[start] & PTE_V))
ffffffffc02036d4:	00177613          	andi	a2,a4,1
ffffffffc02036d8:	da65                	beqz	a2,ffffffffc02036c8 <print_pgdir+0x10c>
        int perm = (table[start++] & PTE_USER);
ffffffffc02036da:	0007051b          	sext.w	a0,a4
ffffffffc02036de:	8b7d                	andi	a4,a4,31
        while (start < right && (table[start] & PTE_USER) == perm)
ffffffffc02036e0:	008c6e63          	bltu	s8,s0,ffffffffc02036fc <print_pgdir+0x140>
ffffffffc02036e4:	00341693          	slli	a3,s0,0x3
ffffffffc02036e8:	96a6                	add	a3,a3,s1
ffffffffc02036ea:	a029                	j	ffffffffc02036f4 <print_pgdir+0x138>
            start++;
ffffffffc02036ec:	0405                	addi	s0,s0,1
        while (start < right && (table[start] & PTE_USER) == perm)
ffffffffc02036ee:	06a1                	addi	a3,a3,8
ffffffffc02036f0:	01240663          	beq	s0,s2,ffffffffc02036fc <print_pgdir+0x140>
ffffffffc02036f4:	629c                	ld	a5,0(a3)
ffffffffc02036f6:	8bfd                	andi	a5,a5,31
ffffffffc02036f8:	fee78ae3          	beq	a5,a4,ffffffffc02036ec <print_pgdir+0x130>
        while (j < NPTEENTRY)
        {
            int perm = get_pgtable_items(0, NPTEENTRY, j, pt, &left, &right);
            if (perm == 0)
ffffffffc02036fc:	d73d                	beqz	a4,ffffffffc020366a <print_pgdir+0xae>
            {
                break;
            }
            uintptr_t start = base | (left << PTXSHIFT);
            uintptr_t end = base | (right << PTXSHIFT);
ffffffffc02036fe:	00c41613          	slli	a2,s0,0xc
            uintptr_t start = base | (left << PTXSHIFT);
ffffffffc0203702:	05b2                	slli	a1,a1,0xc
            uintptr_t end = base | (right << PTXSHIFT);
ffffffffc0203704:	01966633          	or	a2,a2,s9
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc0203708:	01057793          	andi	a5,a0,16
            uintptr_t start = base | (left << PTXSHIFT);
ffffffffc020370c:	0195e5b3          	or	a1,a1,s9
            cprintf("  PTE %p-%p %s\n", start, end - 1, perm2str(perm));
ffffffffc0203710:	167d                	addi	a2,a2,-1
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc0203712:	07500713          	li	a4,117
ffffffffc0203716:	e399                	bnez	a5,ffffffffc020371c <print_pgdir+0x160>
ffffffffc0203718:	02d00713          	li	a4,45
ffffffffc020371c:	00ed0023          	sb	a4,0(s10)
    str[1] = 'r';
ffffffffc0203720:	015d00a3          	sb	s5,1(s10)
    str[2] = (perm & PTE_W) ? 'w' : '-';
ffffffffc0203724:	8911                	andi	a0,a0,4
ffffffffc0203726:	07700793          	li	a5,119
ffffffffc020372a:	e119                	bnez	a0,ffffffffc0203730 <print_pgdir+0x174>
ffffffffc020372c:	02d00793          	li	a5,45
            cprintf("  PTE %p-%p %s\n", start, end - 1, perm2str(perm));
ffffffffc0203730:	86ea                	mv	a3,s10
ffffffffc0203732:	00003517          	auipc	a0,0x3
ffffffffc0203736:	54e50513          	addi	a0,a0,1358 # ffffffffc0206c80 <default_pmm_manager+0x7d8>
    str[2] = (perm & PTE_W) ? 'w' : '-';
ffffffffc020373a:	00fd0123          	sb	a5,2(s10)
    str[3] = '\0';
ffffffffc020373e:	000a7797          	auipc	a5,0xa7
ffffffffc0203742:	08078aa3          	sb	zero,149(a5) # ffffffffc02aa7d3 <str.0+0x3>
            cprintf("  PTE %p-%p %s\n", start, end - 1, perm2str(perm));
ffffffffc0203746:	a4ffc0ef          	jal	ra,ffffffffc0200194 <cprintf>
        while (j < NPTEENTRY)
ffffffffc020374a:	f68c7be3          	bgeu	s8,s0,ffffffffc02036c0 <print_pgdir+0x104>
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc020374e:	400007b7          	lui	a5,0x40000
ffffffffc0203752:	99be                	add	s3,s3,a5
ffffffffc0203754:	0a21                	addi	s4,s4,8
ffffffffc0203756:	f36990e3          	bne	s3,s6,ffffffffc0203676 <print_pgdir+0xba>
            j = right;
        }
    }
    cprintf("-------------------- END --------------------\n");
}
ffffffffc020375a:	6446                	ld	s0,80(sp)
ffffffffc020375c:	60e6                	ld	ra,88(sp)
ffffffffc020375e:	64a6                	ld	s1,72(sp)
ffffffffc0203760:	6906                	ld	s2,64(sp)
ffffffffc0203762:	79e2                	ld	s3,56(sp)
ffffffffc0203764:	7a42                	ld	s4,48(sp)
ffffffffc0203766:	7aa2                	ld	s5,40(sp)
ffffffffc0203768:	7b02                	ld	s6,32(sp)
ffffffffc020376a:	6be2                	ld	s7,24(sp)
ffffffffc020376c:	6c42                	ld	s8,16(sp)
ffffffffc020376e:	6ca2                	ld	s9,8(sp)
ffffffffc0203770:	6d02                	ld	s10,0(sp)
    cprintf("-------------------- END --------------------\n");
ffffffffc0203772:	00003517          	auipc	a0,0x3
ffffffffc0203776:	51e50513          	addi	a0,a0,1310 # ffffffffc0206c90 <default_pmm_manager+0x7e8>
}
ffffffffc020377a:	6125                	addi	sp,sp,96
    cprintf("-------------------- END --------------------\n");
ffffffffc020377c:	a19fc06f          	j	ffffffffc0200194 <cprintf>
        pte_t *pt = (pte_t *)KADDR(PDE_ADDR(pgdir[i]));
ffffffffc0203780:	00003617          	auipc	a2,0x3
ffffffffc0203784:	d6060613          	addi	a2,a2,-672 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0203788:	2d300593          	li	a1,723
ffffffffc020378c:	00003517          	auipc	a0,0x3
ffffffffc0203790:	e6c50513          	addi	a0,a0,-404 # ffffffffc02065f8 <default_pmm_manager+0x150>
ffffffffc0203794:	cbbfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203798 <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc0203798:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc020379a:	00003697          	auipc	a3,0x3
ffffffffc020379e:	52668693          	addi	a3,a3,1318 # ffffffffc0206cc0 <default_pmm_manager+0x818>
ffffffffc02037a2:	00003617          	auipc	a2,0x3
ffffffffc02037a6:	95660613          	addi	a2,a2,-1706 # ffffffffc02060f8 <commands+0x748>
ffffffffc02037aa:	07400593          	li	a1,116
ffffffffc02037ae:	00003517          	auipc	a0,0x3
ffffffffc02037b2:	53250513          	addi	a0,a0,1330 # ffffffffc0206ce0 <default_pmm_manager+0x838>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc02037b6:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc02037b8:	c97fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02037bc <mm_create>:
{
ffffffffc02037bc:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc02037be:	04000513          	li	a0,64
{
ffffffffc02037c2:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc02037c4:	b9cfe0ef          	jal	ra,ffffffffc0201b60 <kmalloc>
    if (mm != NULL)
ffffffffc02037c8:	cd19                	beqz	a0,ffffffffc02037e6 <mm_create+0x2a>
    elm->prev = elm->next = elm;
ffffffffc02037ca:	e508                	sd	a0,8(a0)
ffffffffc02037cc:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc02037ce:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc02037d2:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc02037d6:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc02037da:	02053423          	sd	zero,40(a0)
}

static inline void
set_mm_count(struct mm_struct *mm, int val)
{
    mm->mm_count = val;
ffffffffc02037de:	02052823          	sw	zero,48(a0)
typedef volatile bool lock_t;

static inline void
lock_init(lock_t *lock)
{
    *lock = 0;
ffffffffc02037e2:	02053c23          	sd	zero,56(a0)
}
ffffffffc02037e6:	60a2                	ld	ra,8(sp)
ffffffffc02037e8:	0141                	addi	sp,sp,16
ffffffffc02037ea:	8082                	ret

ffffffffc02037ec <find_vma>:
{
ffffffffc02037ec:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc02037ee:	c505                	beqz	a0,ffffffffc0203816 <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc02037f0:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc02037f2:	c501                	beqz	a0,ffffffffc02037fa <find_vma+0xe>
ffffffffc02037f4:	651c                	ld	a5,8(a0)
ffffffffc02037f6:	02f5f263          	bgeu	a1,a5,ffffffffc020381a <find_vma+0x2e>
    return listelm->next;
ffffffffc02037fa:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc02037fc:	00f68d63          	beq	a3,a5,ffffffffc0203816 <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc0203800:	fe87b703          	ld	a4,-24(a5) # 3fffffe8 <_binary_obj___user_exit_out_size+0x3fff4eb8>
ffffffffc0203804:	00e5e663          	bltu	a1,a4,ffffffffc0203810 <find_vma+0x24>
ffffffffc0203808:	ff07b703          	ld	a4,-16(a5)
ffffffffc020380c:	00e5ec63          	bltu	a1,a4,ffffffffc0203824 <find_vma+0x38>
ffffffffc0203810:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc0203812:	fef697e3          	bne	a3,a5,ffffffffc0203800 <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc0203816:	4501                	li	a0,0
}
ffffffffc0203818:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc020381a:	691c                	ld	a5,16(a0)
ffffffffc020381c:	fcf5ffe3          	bgeu	a1,a5,ffffffffc02037fa <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc0203820:	ea88                	sd	a0,16(a3)
ffffffffc0203822:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc0203824:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc0203828:	ea88                	sd	a0,16(a3)
ffffffffc020382a:	8082                	ret

ffffffffc020382c <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc020382c:	6590                	ld	a2,8(a1)
ffffffffc020382e:	0105b803          	ld	a6,16(a1)
{
ffffffffc0203832:	1141                	addi	sp,sp,-16
ffffffffc0203834:	e406                	sd	ra,8(sp)
ffffffffc0203836:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203838:	01066763          	bltu	a2,a6,ffffffffc0203846 <insert_vma_struct+0x1a>
ffffffffc020383c:	a085                	j	ffffffffc020389c <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc020383e:	fe87b703          	ld	a4,-24(a5)
ffffffffc0203842:	04e66863          	bltu	a2,a4,ffffffffc0203892 <insert_vma_struct+0x66>
ffffffffc0203846:	86be                	mv	a3,a5
ffffffffc0203848:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc020384a:	fef51ae3          	bne	a0,a5,ffffffffc020383e <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc020384e:	02a68463          	beq	a3,a0,ffffffffc0203876 <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc0203852:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc0203856:	fe86b883          	ld	a7,-24(a3)
ffffffffc020385a:	08e8f163          	bgeu	a7,a4,ffffffffc02038dc <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc020385e:	04e66f63          	bltu	a2,a4,ffffffffc02038bc <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc0203862:	00f50a63          	beq	a0,a5,ffffffffc0203876 <insert_vma_struct+0x4a>
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203866:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc020386a:	05076963          	bltu	a4,a6,ffffffffc02038bc <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc020386e:	ff07b603          	ld	a2,-16(a5)
ffffffffc0203872:	02c77363          	bgeu	a4,a2,ffffffffc0203898 <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc0203876:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc0203878:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc020387a:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc020387e:	e390                	sd	a2,0(a5)
ffffffffc0203880:	e690                	sd	a2,8(a3)
}
ffffffffc0203882:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc0203884:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc0203886:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc0203888:	0017079b          	addiw	a5,a4,1
ffffffffc020388c:	d11c                	sw	a5,32(a0)
}
ffffffffc020388e:	0141                	addi	sp,sp,16
ffffffffc0203890:	8082                	ret
    if (le_prev != list)
ffffffffc0203892:	fca690e3          	bne	a3,a0,ffffffffc0203852 <insert_vma_struct+0x26>
ffffffffc0203896:	bfd1                	j	ffffffffc020386a <insert_vma_struct+0x3e>
ffffffffc0203898:	f01ff0ef          	jal	ra,ffffffffc0203798 <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc020389c:	00003697          	auipc	a3,0x3
ffffffffc02038a0:	45468693          	addi	a3,a3,1108 # ffffffffc0206cf0 <default_pmm_manager+0x848>
ffffffffc02038a4:	00003617          	auipc	a2,0x3
ffffffffc02038a8:	85460613          	addi	a2,a2,-1964 # ffffffffc02060f8 <commands+0x748>
ffffffffc02038ac:	07a00593          	li	a1,122
ffffffffc02038b0:	00003517          	auipc	a0,0x3
ffffffffc02038b4:	43050513          	addi	a0,a0,1072 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc02038b8:	b97fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc02038bc:	00003697          	auipc	a3,0x3
ffffffffc02038c0:	47468693          	addi	a3,a3,1140 # ffffffffc0206d30 <default_pmm_manager+0x888>
ffffffffc02038c4:	00003617          	auipc	a2,0x3
ffffffffc02038c8:	83460613          	addi	a2,a2,-1996 # ffffffffc02060f8 <commands+0x748>
ffffffffc02038cc:	07300593          	li	a1,115
ffffffffc02038d0:	00003517          	auipc	a0,0x3
ffffffffc02038d4:	41050513          	addi	a0,a0,1040 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc02038d8:	b77fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc02038dc:	00003697          	auipc	a3,0x3
ffffffffc02038e0:	43468693          	addi	a3,a3,1076 # ffffffffc0206d10 <default_pmm_manager+0x868>
ffffffffc02038e4:	00003617          	auipc	a2,0x3
ffffffffc02038e8:	81460613          	addi	a2,a2,-2028 # ffffffffc02060f8 <commands+0x748>
ffffffffc02038ec:	07200593          	li	a1,114
ffffffffc02038f0:	00003517          	auipc	a0,0x3
ffffffffc02038f4:	3f050513          	addi	a0,a0,1008 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc02038f8:	b57fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02038fc <mm_destroy>:

// mm_destroy - free mm and mm internal fields
void mm_destroy(struct mm_struct *mm)
{
    assert(mm_count(mm) == 0);
ffffffffc02038fc:	591c                	lw	a5,48(a0)
{
ffffffffc02038fe:	1141                	addi	sp,sp,-16
ffffffffc0203900:	e406                	sd	ra,8(sp)
ffffffffc0203902:	e022                	sd	s0,0(sp)
    assert(mm_count(mm) == 0);
ffffffffc0203904:	e78d                	bnez	a5,ffffffffc020392e <mm_destroy+0x32>
ffffffffc0203906:	842a                	mv	s0,a0
    return listelm->next;
ffffffffc0203908:	6508                	ld	a0,8(a0)

    list_entry_t *list = &(mm->mmap_list), *le;
    while ((le = list_next(list)) != list)
ffffffffc020390a:	00a40c63          	beq	s0,a0,ffffffffc0203922 <mm_destroy+0x26>
    __list_del(listelm->prev, listelm->next);
ffffffffc020390e:	6118                	ld	a4,0(a0)
ffffffffc0203910:	651c                	ld	a5,8(a0)
    {
        list_del(le);
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc0203912:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc0203914:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0203916:	e398                	sd	a4,0(a5)
ffffffffc0203918:	af8fe0ef          	jal	ra,ffffffffc0201c10 <kfree>
    return listelm->next;
ffffffffc020391c:	6408                	ld	a0,8(s0)
    while ((le = list_next(list)) != list)
ffffffffc020391e:	fea418e3          	bne	s0,a0,ffffffffc020390e <mm_destroy+0x12>
    }
    kfree(mm); // kfree mm
ffffffffc0203922:	8522                	mv	a0,s0
    mm = NULL;
}
ffffffffc0203924:	6402                	ld	s0,0(sp)
ffffffffc0203926:	60a2                	ld	ra,8(sp)
ffffffffc0203928:	0141                	addi	sp,sp,16
    kfree(mm); // kfree mm
ffffffffc020392a:	ae6fe06f          	j	ffffffffc0201c10 <kfree>
    assert(mm_count(mm) == 0);
ffffffffc020392e:	00003697          	auipc	a3,0x3
ffffffffc0203932:	42268693          	addi	a3,a3,1058 # ffffffffc0206d50 <default_pmm_manager+0x8a8>
ffffffffc0203936:	00002617          	auipc	a2,0x2
ffffffffc020393a:	7c260613          	addi	a2,a2,1986 # ffffffffc02060f8 <commands+0x748>
ffffffffc020393e:	09e00593          	li	a1,158
ffffffffc0203942:	00003517          	auipc	a0,0x3
ffffffffc0203946:	39e50513          	addi	a0,a0,926 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc020394a:	b05fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020394e <mm_map>:

int mm_map(struct mm_struct *mm, uintptr_t addr, size_t len, uint32_t vm_flags,
           struct vma_struct **vma_store)
{
ffffffffc020394e:	7139                	addi	sp,sp,-64
ffffffffc0203950:	f822                	sd	s0,48(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0203952:	6405                	lui	s0,0x1
ffffffffc0203954:	147d                	addi	s0,s0,-1
ffffffffc0203956:	77fd                	lui	a5,0xfffff
ffffffffc0203958:	9622                	add	a2,a2,s0
ffffffffc020395a:	962e                	add	a2,a2,a1
{
ffffffffc020395c:	f426                	sd	s1,40(sp)
ffffffffc020395e:	fc06                	sd	ra,56(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0203960:	00f5f4b3          	and	s1,a1,a5
{
ffffffffc0203964:	f04a                	sd	s2,32(sp)
ffffffffc0203966:	ec4e                	sd	s3,24(sp)
ffffffffc0203968:	e852                	sd	s4,16(sp)
ffffffffc020396a:	e456                	sd	s5,8(sp)
    if (!USER_ACCESS(start, end))
ffffffffc020396c:	002005b7          	lui	a1,0x200
ffffffffc0203970:	00f67433          	and	s0,a2,a5
ffffffffc0203974:	06b4e363          	bltu	s1,a1,ffffffffc02039da <mm_map+0x8c>
ffffffffc0203978:	0684f163          	bgeu	s1,s0,ffffffffc02039da <mm_map+0x8c>
ffffffffc020397c:	4785                	li	a5,1
ffffffffc020397e:	07fe                	slli	a5,a5,0x1f
ffffffffc0203980:	0487ed63          	bltu	a5,s0,ffffffffc02039da <mm_map+0x8c>
ffffffffc0203984:	89aa                	mv	s3,a0
    {
        return -E_INVAL;
    }

    assert(mm != NULL);
ffffffffc0203986:	cd21                	beqz	a0,ffffffffc02039de <mm_map+0x90>

    int ret = -E_INVAL;

    struct vma_struct *vma;
    if ((vma = find_vma(mm, start)) != NULL && end > vma->vm_start)
ffffffffc0203988:	85a6                	mv	a1,s1
ffffffffc020398a:	8ab6                	mv	s5,a3
ffffffffc020398c:	8a3a                	mv	s4,a4
ffffffffc020398e:	e5fff0ef          	jal	ra,ffffffffc02037ec <find_vma>
ffffffffc0203992:	c501                	beqz	a0,ffffffffc020399a <mm_map+0x4c>
ffffffffc0203994:	651c                	ld	a5,8(a0)
ffffffffc0203996:	0487e263          	bltu	a5,s0,ffffffffc02039da <mm_map+0x8c>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc020399a:	03000513          	li	a0,48
ffffffffc020399e:	9c2fe0ef          	jal	ra,ffffffffc0201b60 <kmalloc>
ffffffffc02039a2:	892a                	mv	s2,a0
    {
        goto out;
    }
    ret = -E_NO_MEM;
ffffffffc02039a4:	5571                	li	a0,-4
    if (vma != NULL)
ffffffffc02039a6:	02090163          	beqz	s2,ffffffffc02039c8 <mm_map+0x7a>

    if ((vma = vma_create(start, end, vm_flags)) == NULL)
    {
        goto out;
    }
    insert_vma_struct(mm, vma);
ffffffffc02039aa:	854e                	mv	a0,s3
        vma->vm_start = vm_start;
ffffffffc02039ac:	00993423          	sd	s1,8(s2)
        vma->vm_end = vm_end;
ffffffffc02039b0:	00893823          	sd	s0,16(s2)
        vma->vm_flags = vm_flags;
ffffffffc02039b4:	01592c23          	sw	s5,24(s2)
    insert_vma_struct(mm, vma);
ffffffffc02039b8:	85ca                	mv	a1,s2
ffffffffc02039ba:	e73ff0ef          	jal	ra,ffffffffc020382c <insert_vma_struct>
    if (vma_store != NULL)
    {
        *vma_store = vma;
    }
    ret = 0;
ffffffffc02039be:	4501                	li	a0,0
    if (vma_store != NULL)
ffffffffc02039c0:	000a0463          	beqz	s4,ffffffffc02039c8 <mm_map+0x7a>
        *vma_store = vma;
ffffffffc02039c4:	012a3023          	sd	s2,0(s4)

out:
    return ret;
}
ffffffffc02039c8:	70e2                	ld	ra,56(sp)
ffffffffc02039ca:	7442                	ld	s0,48(sp)
ffffffffc02039cc:	74a2                	ld	s1,40(sp)
ffffffffc02039ce:	7902                	ld	s2,32(sp)
ffffffffc02039d0:	69e2                	ld	s3,24(sp)
ffffffffc02039d2:	6a42                	ld	s4,16(sp)
ffffffffc02039d4:	6aa2                	ld	s5,8(sp)
ffffffffc02039d6:	6121                	addi	sp,sp,64
ffffffffc02039d8:	8082                	ret
        return -E_INVAL;
ffffffffc02039da:	5575                	li	a0,-3
ffffffffc02039dc:	b7f5                	j	ffffffffc02039c8 <mm_map+0x7a>
    assert(mm != NULL);
ffffffffc02039de:	00003697          	auipc	a3,0x3
ffffffffc02039e2:	38a68693          	addi	a3,a3,906 # ffffffffc0206d68 <default_pmm_manager+0x8c0>
ffffffffc02039e6:	00002617          	auipc	a2,0x2
ffffffffc02039ea:	71260613          	addi	a2,a2,1810 # ffffffffc02060f8 <commands+0x748>
ffffffffc02039ee:	0b300593          	li	a1,179
ffffffffc02039f2:	00003517          	auipc	a0,0x3
ffffffffc02039f6:	2ee50513          	addi	a0,a0,750 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc02039fa:	a55fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02039fe <dup_mmap>:

//lab5 function3 MY CODE:2413340
// dup_mmap - 按 vma 粒度把 from 的地址空间复制到 to，并逐页复制页表映射。
int dup_mmap(struct mm_struct *to, struct mm_struct *from)
{
ffffffffc02039fe:	7139                	addi	sp,sp,-64
ffffffffc0203a00:	fc06                	sd	ra,56(sp)
ffffffffc0203a02:	f822                	sd	s0,48(sp)
ffffffffc0203a04:	f426                	sd	s1,40(sp)
ffffffffc0203a06:	f04a                	sd	s2,32(sp)
ffffffffc0203a08:	ec4e                	sd	s3,24(sp)
ffffffffc0203a0a:	e852                	sd	s4,16(sp)
ffffffffc0203a0c:	e456                	sd	s5,8(sp)
    assert(to != NULL && from != NULL);
ffffffffc0203a0e:	c52d                	beqz	a0,ffffffffc0203a78 <dup_mmap+0x7a>
ffffffffc0203a10:	892a                	mv	s2,a0
ffffffffc0203a12:	84ae                	mv	s1,a1
    list_entry_t *list = &(from->mmap_list), *le = list;
ffffffffc0203a14:	842e                	mv	s0,a1
    assert(to != NULL && from != NULL);
ffffffffc0203a16:	e595                	bnez	a1,ffffffffc0203a42 <dup_mmap+0x44>
ffffffffc0203a18:	a085                	j	ffffffffc0203a78 <dup_mmap+0x7a>
        struct vma_struct *nvma = vma_create(vma->vm_start, vma->vm_end, vma->vm_flags);
        if (nvma == NULL)
        {
            return -E_NO_MEM;
        }
        insert_vma_struct(to, nvma);
ffffffffc0203a1a:	854a                	mv	a0,s2
        vma->vm_start = vm_start;
ffffffffc0203a1c:	0155b423          	sd	s5,8(a1) # 200008 <_binary_obj___user_exit_out_size+0x1f4ed8>
        vma->vm_end = vm_end;
ffffffffc0203a20:	0145b823          	sd	s4,16(a1)
        vma->vm_flags = vm_flags;
ffffffffc0203a24:	0135ac23          	sw	s3,24(a1)
        insert_vma_struct(to, nvma);
ffffffffc0203a28:	e05ff0ef          	jal	ra,ffffffffc020382c <insert_vma_struct>

        bool share = 0;
        int ret = copy_range(to->pgdir, from->pgdir, vma->vm_start, vma->vm_end, share);
ffffffffc0203a2c:	ff043683          	ld	a3,-16(s0) # ff0 <_binary_obj___user_faultread_out_size-0x8bc8>
ffffffffc0203a30:	fe843603          	ld	a2,-24(s0)
ffffffffc0203a34:	6c8c                	ld	a1,24(s1)
ffffffffc0203a36:	01893503          	ld	a0,24(s2)
ffffffffc0203a3a:	4701                	li	a4,0
ffffffffc0203a3c:	b47fe0ef          	jal	ra,ffffffffc0202582 <copy_range>
        if (ret != 0)
ffffffffc0203a40:	e10d                	bnez	a0,ffffffffc0203a62 <dup_mmap+0x64>
ffffffffc0203a42:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203a44:	02848863          	beq	s1,s0,ffffffffc0203a74 <dup_mmap+0x76>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203a48:	03000513          	li	a0,48
        struct vma_struct *nvma = vma_create(vma->vm_start, vma->vm_end, vma->vm_flags);
ffffffffc0203a4c:	fe843a83          	ld	s5,-24(s0)
ffffffffc0203a50:	ff043a03          	ld	s4,-16(s0)
ffffffffc0203a54:	ff842983          	lw	s3,-8(s0)
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203a58:	908fe0ef          	jal	ra,ffffffffc0201b60 <kmalloc>
ffffffffc0203a5c:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc0203a5e:	fd55                	bnez	a0,ffffffffc0203a1a <dup_mmap+0x1c>
            return -E_NO_MEM;
ffffffffc0203a60:	5571                	li	a0,-4
            // 调用者负责清理已经复制到目标地址空间的 VMA 和页面。
            return ret;
        }
    }
    return 0;
}
ffffffffc0203a62:	70e2                	ld	ra,56(sp)
ffffffffc0203a64:	7442                	ld	s0,48(sp)
ffffffffc0203a66:	74a2                	ld	s1,40(sp)
ffffffffc0203a68:	7902                	ld	s2,32(sp)
ffffffffc0203a6a:	69e2                	ld	s3,24(sp)
ffffffffc0203a6c:	6a42                	ld	s4,16(sp)
ffffffffc0203a6e:	6aa2                	ld	s5,8(sp)
ffffffffc0203a70:	6121                	addi	sp,sp,64
ffffffffc0203a72:	8082                	ret
    return 0;
ffffffffc0203a74:	4501                	li	a0,0
ffffffffc0203a76:	b7f5                	j	ffffffffc0203a62 <dup_mmap+0x64>
    assert(to != NULL && from != NULL);
ffffffffc0203a78:	00003697          	auipc	a3,0x3
ffffffffc0203a7c:	30068693          	addi	a3,a3,768 # ffffffffc0206d78 <default_pmm_manager+0x8d0>
ffffffffc0203a80:	00002617          	auipc	a2,0x2
ffffffffc0203a84:	67860613          	addi	a2,a2,1656 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203a88:	0d100593          	li	a1,209
ffffffffc0203a8c:	00003517          	auipc	a0,0x3
ffffffffc0203a90:	25450513          	addi	a0,a0,596 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203a94:	9bbfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203a98 <exit_mmap>:


void exit_mmap(struct mm_struct *mm)
{
ffffffffc0203a98:	1101                	addi	sp,sp,-32
ffffffffc0203a9a:	ec06                	sd	ra,24(sp)
ffffffffc0203a9c:	e822                	sd	s0,16(sp)
ffffffffc0203a9e:	e426                	sd	s1,8(sp)
ffffffffc0203aa0:	e04a                	sd	s2,0(sp)
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203aa2:	c531                	beqz	a0,ffffffffc0203aee <exit_mmap+0x56>
ffffffffc0203aa4:	591c                	lw	a5,48(a0)
ffffffffc0203aa6:	84aa                	mv	s1,a0
ffffffffc0203aa8:	e3b9                	bnez	a5,ffffffffc0203aee <exit_mmap+0x56>
ffffffffc0203aaa:	6500                	ld	s0,8(a0)
    pde_t *pgdir = mm->pgdir;
ffffffffc0203aac:	01853903          	ld	s2,24(a0)
    list_entry_t *list = &(mm->mmap_list), *le = list;
    while ((le = list_next(le)) != list)
ffffffffc0203ab0:	02850663          	beq	a0,s0,ffffffffc0203adc <exit_mmap+0x44>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        unmap_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203ab4:	ff043603          	ld	a2,-16(s0)
ffffffffc0203ab8:	fe843583          	ld	a1,-24(s0)
ffffffffc0203abc:	854a                	mv	a0,s2
ffffffffc0203abe:	db4fe0ef          	jal	ra,ffffffffc0202072 <unmap_range>
ffffffffc0203ac2:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203ac4:	fe8498e3          	bne	s1,s0,ffffffffc0203ab4 <exit_mmap+0x1c>
ffffffffc0203ac8:	6400                	ld	s0,8(s0)
    }
    while ((le = list_next(le)) != list)
ffffffffc0203aca:	00848c63          	beq	s1,s0,ffffffffc0203ae2 <exit_mmap+0x4a>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        exit_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0203ace:	ff043603          	ld	a2,-16(s0)
ffffffffc0203ad2:	fe843583          	ld	a1,-24(s0)
ffffffffc0203ad6:	854a                	mv	a0,s2
ffffffffc0203ad8:	ee0fe0ef          	jal	ra,ffffffffc02021b8 <exit_range>
ffffffffc0203adc:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0203ade:	fe8498e3          	bne	s1,s0,ffffffffc0203ace <exit_mmap+0x36>
    }
}
ffffffffc0203ae2:	60e2                	ld	ra,24(sp)
ffffffffc0203ae4:	6442                	ld	s0,16(sp)
ffffffffc0203ae6:	64a2                	ld	s1,8(sp)
ffffffffc0203ae8:	6902                	ld	s2,0(sp)
ffffffffc0203aea:	6105                	addi	sp,sp,32
ffffffffc0203aec:	8082                	ret
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0203aee:	00003697          	auipc	a3,0x3
ffffffffc0203af2:	2aa68693          	addi	a3,a3,682 # ffffffffc0206d98 <default_pmm_manager+0x8f0>
ffffffffc0203af6:	00002617          	auipc	a2,0x2
ffffffffc0203afa:	60260613          	addi	a2,a2,1538 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203afe:	0eb00593          	li	a1,235
ffffffffc0203b02:	00003517          	auipc	a0,0x3
ffffffffc0203b06:	1de50513          	addi	a0,a0,478 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203b0a:	945fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203b0e <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc0203b0e:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203b10:	04000513          	li	a0,64
{
ffffffffc0203b14:	fc06                	sd	ra,56(sp)
ffffffffc0203b16:	f822                	sd	s0,48(sp)
ffffffffc0203b18:	f426                	sd	s1,40(sp)
ffffffffc0203b1a:	f04a                	sd	s2,32(sp)
ffffffffc0203b1c:	ec4e                	sd	s3,24(sp)
ffffffffc0203b1e:	e852                	sd	s4,16(sp)
ffffffffc0203b20:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203b22:	83efe0ef          	jal	ra,ffffffffc0201b60 <kmalloc>
    if (mm != NULL)
ffffffffc0203b26:	2e050663          	beqz	a0,ffffffffc0203e12 <vmm_init+0x304>
ffffffffc0203b2a:	84aa                	mv	s1,a0
    elm->prev = elm->next = elm;
ffffffffc0203b2c:	e508                	sd	a0,8(a0)
ffffffffc0203b2e:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203b30:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203b34:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203b38:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203b3c:	02053423          	sd	zero,40(a0)
ffffffffc0203b40:	02052823          	sw	zero,48(a0)
ffffffffc0203b44:	02053c23          	sd	zero,56(a0)
ffffffffc0203b48:	03200413          	li	s0,50
ffffffffc0203b4c:	a811                	j	ffffffffc0203b60 <vmm_init+0x52>
        vma->vm_start = vm_start;
ffffffffc0203b4e:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203b50:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203b52:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc0203b56:	146d                	addi	s0,s0,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203b58:	8526                	mv	a0,s1
ffffffffc0203b5a:	cd3ff0ef          	jal	ra,ffffffffc020382c <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc0203b5e:	c80d                	beqz	s0,ffffffffc0203b90 <vmm_init+0x82>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203b60:	03000513          	li	a0,48
ffffffffc0203b64:	ffdfd0ef          	jal	ra,ffffffffc0201b60 <kmalloc>
ffffffffc0203b68:	85aa                	mv	a1,a0
ffffffffc0203b6a:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203b6e:	f165                	bnez	a0,ffffffffc0203b4e <vmm_init+0x40>
        assert(vma != NULL);
ffffffffc0203b70:	00003697          	auipc	a3,0x3
ffffffffc0203b74:	3c068693          	addi	a3,a3,960 # ffffffffc0206f30 <default_pmm_manager+0xa88>
ffffffffc0203b78:	00002617          	auipc	a2,0x2
ffffffffc0203b7c:	58060613          	addi	a2,a2,1408 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203b80:	12f00593          	li	a1,303
ffffffffc0203b84:	00003517          	auipc	a0,0x3
ffffffffc0203b88:	15c50513          	addi	a0,a0,348 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203b8c:	8c3fc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203b90:	03700413          	li	s0,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203b94:	1f900913          	li	s2,505
ffffffffc0203b98:	a819                	j	ffffffffc0203bae <vmm_init+0xa0>
        vma->vm_start = vm_start;
ffffffffc0203b9a:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0203b9c:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0203b9e:	00052c23          	sw	zero,24(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203ba2:	0415                	addi	s0,s0,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc0203ba4:	8526                	mv	a0,s1
ffffffffc0203ba6:	c87ff0ef          	jal	ra,ffffffffc020382c <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0203baa:	03240a63          	beq	s0,s2,ffffffffc0203bde <vmm_init+0xd0>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0203bae:	03000513          	li	a0,48
ffffffffc0203bb2:	faffd0ef          	jal	ra,ffffffffc0201b60 <kmalloc>
ffffffffc0203bb6:	85aa                	mv	a1,a0
ffffffffc0203bb8:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0203bbc:	fd79                	bnez	a0,ffffffffc0203b9a <vmm_init+0x8c>
        assert(vma != NULL);
ffffffffc0203bbe:	00003697          	auipc	a3,0x3
ffffffffc0203bc2:	37268693          	addi	a3,a3,882 # ffffffffc0206f30 <default_pmm_manager+0xa88>
ffffffffc0203bc6:	00002617          	auipc	a2,0x2
ffffffffc0203bca:	53260613          	addi	a2,a2,1330 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203bce:	13600593          	li	a1,310
ffffffffc0203bd2:	00003517          	auipc	a0,0x3
ffffffffc0203bd6:	10e50513          	addi	a0,a0,270 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203bda:	875fc0ef          	jal	ra,ffffffffc020044e <__panic>
    return listelm->next;
ffffffffc0203bde:	649c                	ld	a5,8(s1)
ffffffffc0203be0:	471d                	li	a4,7
    }

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
ffffffffc0203be2:	1fb00593          	li	a1,507
    {
        assert(le != &(mm->mmap_list));
ffffffffc0203be6:	16f48663          	beq	s1,a5,ffffffffc0203d52 <vmm_init+0x244>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203bea:	fe87b603          	ld	a2,-24(a5) # ffffffffffffefe8 <end+0x3fd547ec>
ffffffffc0203bee:	ffe70693          	addi	a3,a4,-2
ffffffffc0203bf2:	10d61063          	bne	a2,a3,ffffffffc0203cf2 <vmm_init+0x1e4>
ffffffffc0203bf6:	ff07b683          	ld	a3,-16(a5)
ffffffffc0203bfa:	0ed71c63          	bne	a4,a3,ffffffffc0203cf2 <vmm_init+0x1e4>
    for (i = 1; i <= step2; i++)
ffffffffc0203bfe:	0715                	addi	a4,a4,5
ffffffffc0203c00:	679c                	ld	a5,8(a5)
ffffffffc0203c02:	feb712e3          	bne	a4,a1,ffffffffc0203be6 <vmm_init+0xd8>
ffffffffc0203c06:	4a1d                	li	s4,7
ffffffffc0203c08:	4415                	li	s0,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203c0a:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0203c0e:	85a2                	mv	a1,s0
ffffffffc0203c10:	8526                	mv	a0,s1
ffffffffc0203c12:	bdbff0ef          	jal	ra,ffffffffc02037ec <find_vma>
ffffffffc0203c16:	892a                	mv	s2,a0
        assert(vma1 != NULL);
ffffffffc0203c18:	16050d63          	beqz	a0,ffffffffc0203d92 <vmm_init+0x284>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc0203c1c:	00140593          	addi	a1,s0,1
ffffffffc0203c20:	8526                	mv	a0,s1
ffffffffc0203c22:	bcbff0ef          	jal	ra,ffffffffc02037ec <find_vma>
ffffffffc0203c26:	89aa                	mv	s3,a0
        assert(vma2 != NULL);
ffffffffc0203c28:	14050563          	beqz	a0,ffffffffc0203d72 <vmm_init+0x264>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc0203c2c:	85d2                	mv	a1,s4
ffffffffc0203c2e:	8526                	mv	a0,s1
ffffffffc0203c30:	bbdff0ef          	jal	ra,ffffffffc02037ec <find_vma>
        assert(vma3 == NULL);
ffffffffc0203c34:	16051f63          	bnez	a0,ffffffffc0203db2 <vmm_init+0x2a4>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc0203c38:	00340593          	addi	a1,s0,3
ffffffffc0203c3c:	8526                	mv	a0,s1
ffffffffc0203c3e:	bafff0ef          	jal	ra,ffffffffc02037ec <find_vma>
        assert(vma4 == NULL);
ffffffffc0203c42:	1a051863          	bnez	a0,ffffffffc0203df2 <vmm_init+0x2e4>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc0203c46:	00440593          	addi	a1,s0,4
ffffffffc0203c4a:	8526                	mv	a0,s1
ffffffffc0203c4c:	ba1ff0ef          	jal	ra,ffffffffc02037ec <find_vma>
        assert(vma5 == NULL);
ffffffffc0203c50:	18051163          	bnez	a0,ffffffffc0203dd2 <vmm_init+0x2c4>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203c54:	00893783          	ld	a5,8(s2)
ffffffffc0203c58:	0a879d63          	bne	a5,s0,ffffffffc0203d12 <vmm_init+0x204>
ffffffffc0203c5c:	01093783          	ld	a5,16(s2)
ffffffffc0203c60:	0b479963          	bne	a5,s4,ffffffffc0203d12 <vmm_init+0x204>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203c64:	0089b783          	ld	a5,8(s3) # 40000008 <_binary_obj___user_exit_out_size+0x3fff4ed8>
ffffffffc0203c68:	0c879563          	bne	a5,s0,ffffffffc0203d32 <vmm_init+0x224>
ffffffffc0203c6c:	0109b783          	ld	a5,16(s3)
ffffffffc0203c70:	0d479163          	bne	a5,s4,ffffffffc0203d32 <vmm_init+0x224>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0203c74:	0415                	addi	s0,s0,5
ffffffffc0203c76:	0a15                	addi	s4,s4,5
ffffffffc0203c78:	f9541be3          	bne	s0,s5,ffffffffc0203c0e <vmm_init+0x100>
ffffffffc0203c7c:	4411                	li	s0,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0203c7e:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0203c80:	85a2                	mv	a1,s0
ffffffffc0203c82:	8526                	mv	a0,s1
ffffffffc0203c84:	b69ff0ef          	jal	ra,ffffffffc02037ec <find_vma>
ffffffffc0203c88:	0004059b          	sext.w	a1,s0
        if (vma_below_5 != NULL)
ffffffffc0203c8c:	c90d                	beqz	a0,ffffffffc0203cbe <vmm_init+0x1b0>
        {
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0203c8e:	6914                	ld	a3,16(a0)
ffffffffc0203c90:	6510                	ld	a2,8(a0)
ffffffffc0203c92:	00003517          	auipc	a0,0x3
ffffffffc0203c96:	22650513          	addi	a0,a0,550 # ffffffffc0206eb8 <default_pmm_manager+0xa10>
ffffffffc0203c9a:	cfafc0ef          	jal	ra,ffffffffc0200194 <cprintf>
        }
        assert(vma_below_5 == NULL);
ffffffffc0203c9e:	00003697          	auipc	a3,0x3
ffffffffc0203ca2:	24268693          	addi	a3,a3,578 # ffffffffc0206ee0 <default_pmm_manager+0xa38>
ffffffffc0203ca6:	00002617          	auipc	a2,0x2
ffffffffc0203caa:	45260613          	addi	a2,a2,1106 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203cae:	15c00593          	li	a1,348
ffffffffc0203cb2:	00003517          	auipc	a0,0x3
ffffffffc0203cb6:	02e50513          	addi	a0,a0,46 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203cba:	f94fc0ef          	jal	ra,ffffffffc020044e <__panic>
    for (i = 4; i >= 0; i--)
ffffffffc0203cbe:	147d                	addi	s0,s0,-1
ffffffffc0203cc0:	fd2410e3          	bne	s0,s2,ffffffffc0203c80 <vmm_init+0x172>
    }

    mm_destroy(mm);
ffffffffc0203cc4:	8526                	mv	a0,s1
ffffffffc0203cc6:	c37ff0ef          	jal	ra,ffffffffc02038fc <mm_destroy>

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0203cca:	00003517          	auipc	a0,0x3
ffffffffc0203cce:	22e50513          	addi	a0,a0,558 # ffffffffc0206ef8 <default_pmm_manager+0xa50>
ffffffffc0203cd2:	cc2fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0203cd6:	7442                	ld	s0,48(sp)
ffffffffc0203cd8:	70e2                	ld	ra,56(sp)
ffffffffc0203cda:	74a2                	ld	s1,40(sp)
ffffffffc0203cdc:	7902                	ld	s2,32(sp)
ffffffffc0203cde:	69e2                	ld	s3,24(sp)
ffffffffc0203ce0:	6a42                	ld	s4,16(sp)
ffffffffc0203ce2:	6aa2                	ld	s5,8(sp)
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203ce4:	00003517          	auipc	a0,0x3
ffffffffc0203ce8:	23450513          	addi	a0,a0,564 # ffffffffc0206f18 <default_pmm_manager+0xa70>
}
ffffffffc0203cec:	6121                	addi	sp,sp,64
    cprintf("check_vmm() succeeded.\n");
ffffffffc0203cee:	ca6fc06f          	j	ffffffffc0200194 <cprintf>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0203cf2:	00003697          	auipc	a3,0x3
ffffffffc0203cf6:	0de68693          	addi	a3,a3,222 # ffffffffc0206dd0 <default_pmm_manager+0x928>
ffffffffc0203cfa:	00002617          	auipc	a2,0x2
ffffffffc0203cfe:	3fe60613          	addi	a2,a2,1022 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203d02:	14000593          	li	a1,320
ffffffffc0203d06:	00003517          	auipc	a0,0x3
ffffffffc0203d0a:	fda50513          	addi	a0,a0,-38 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203d0e:	f40fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc0203d12:	00003697          	auipc	a3,0x3
ffffffffc0203d16:	14668693          	addi	a3,a3,326 # ffffffffc0206e58 <default_pmm_manager+0x9b0>
ffffffffc0203d1a:	00002617          	auipc	a2,0x2
ffffffffc0203d1e:	3de60613          	addi	a2,a2,990 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203d22:	15100593          	li	a1,337
ffffffffc0203d26:	00003517          	auipc	a0,0x3
ffffffffc0203d2a:	fba50513          	addi	a0,a0,-70 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203d2e:	f20fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc0203d32:	00003697          	auipc	a3,0x3
ffffffffc0203d36:	15668693          	addi	a3,a3,342 # ffffffffc0206e88 <default_pmm_manager+0x9e0>
ffffffffc0203d3a:	00002617          	auipc	a2,0x2
ffffffffc0203d3e:	3be60613          	addi	a2,a2,958 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203d42:	15200593          	li	a1,338
ffffffffc0203d46:	00003517          	auipc	a0,0x3
ffffffffc0203d4a:	f9a50513          	addi	a0,a0,-102 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203d4e:	f00fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc0203d52:	00003697          	auipc	a3,0x3
ffffffffc0203d56:	06668693          	addi	a3,a3,102 # ffffffffc0206db8 <default_pmm_manager+0x910>
ffffffffc0203d5a:	00002617          	auipc	a2,0x2
ffffffffc0203d5e:	39e60613          	addi	a2,a2,926 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203d62:	13e00593          	li	a1,318
ffffffffc0203d66:	00003517          	auipc	a0,0x3
ffffffffc0203d6a:	f7a50513          	addi	a0,a0,-134 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203d6e:	ee0fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2 != NULL);
ffffffffc0203d72:	00003697          	auipc	a3,0x3
ffffffffc0203d76:	0a668693          	addi	a3,a3,166 # ffffffffc0206e18 <default_pmm_manager+0x970>
ffffffffc0203d7a:	00002617          	auipc	a2,0x2
ffffffffc0203d7e:	37e60613          	addi	a2,a2,894 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203d82:	14900593          	li	a1,329
ffffffffc0203d86:	00003517          	auipc	a0,0x3
ffffffffc0203d8a:	f5a50513          	addi	a0,a0,-166 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203d8e:	ec0fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1 != NULL);
ffffffffc0203d92:	00003697          	auipc	a3,0x3
ffffffffc0203d96:	07668693          	addi	a3,a3,118 # ffffffffc0206e08 <default_pmm_manager+0x960>
ffffffffc0203d9a:	00002617          	auipc	a2,0x2
ffffffffc0203d9e:	35e60613          	addi	a2,a2,862 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203da2:	14700593          	li	a1,327
ffffffffc0203da6:	00003517          	auipc	a0,0x3
ffffffffc0203daa:	f3a50513          	addi	a0,a0,-198 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203dae:	ea0fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma3 == NULL);
ffffffffc0203db2:	00003697          	auipc	a3,0x3
ffffffffc0203db6:	07668693          	addi	a3,a3,118 # ffffffffc0206e28 <default_pmm_manager+0x980>
ffffffffc0203dba:	00002617          	auipc	a2,0x2
ffffffffc0203dbe:	33e60613          	addi	a2,a2,830 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203dc2:	14b00593          	li	a1,331
ffffffffc0203dc6:	00003517          	auipc	a0,0x3
ffffffffc0203dca:	f1a50513          	addi	a0,a0,-230 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203dce:	e80fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma5 == NULL);
ffffffffc0203dd2:	00003697          	auipc	a3,0x3
ffffffffc0203dd6:	07668693          	addi	a3,a3,118 # ffffffffc0206e48 <default_pmm_manager+0x9a0>
ffffffffc0203dda:	00002617          	auipc	a2,0x2
ffffffffc0203dde:	31e60613          	addi	a2,a2,798 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203de2:	14f00593          	li	a1,335
ffffffffc0203de6:	00003517          	auipc	a0,0x3
ffffffffc0203dea:	efa50513          	addi	a0,a0,-262 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203dee:	e60fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma4 == NULL);
ffffffffc0203df2:	00003697          	auipc	a3,0x3
ffffffffc0203df6:	04668693          	addi	a3,a3,70 # ffffffffc0206e38 <default_pmm_manager+0x990>
ffffffffc0203dfa:	00002617          	auipc	a2,0x2
ffffffffc0203dfe:	2fe60613          	addi	a2,a2,766 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203e02:	14d00593          	li	a1,333
ffffffffc0203e06:	00003517          	auipc	a0,0x3
ffffffffc0203e0a:	eda50513          	addi	a0,a0,-294 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203e0e:	e40fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(mm != NULL);
ffffffffc0203e12:	00003697          	auipc	a3,0x3
ffffffffc0203e16:	f5668693          	addi	a3,a3,-170 # ffffffffc0206d68 <default_pmm_manager+0x8c0>
ffffffffc0203e1a:	00002617          	auipc	a2,0x2
ffffffffc0203e1e:	2de60613          	addi	a2,a2,734 # ffffffffc02060f8 <commands+0x748>
ffffffffc0203e22:	12700593          	li	a1,295
ffffffffc0203e26:	00003517          	auipc	a0,0x3
ffffffffc0203e2a:	eba50513          	addi	a0,a0,-326 # ffffffffc0206ce0 <default_pmm_manager+0x838>
ffffffffc0203e2e:	e20fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203e32 <user_mem_check>:
}
bool user_mem_check(struct mm_struct *mm, uintptr_t addr, size_t len, bool write)
{
ffffffffc0203e32:	7179                	addi	sp,sp,-48
ffffffffc0203e34:	f022                	sd	s0,32(sp)
ffffffffc0203e36:	f406                	sd	ra,40(sp)
ffffffffc0203e38:	ec26                	sd	s1,24(sp)
ffffffffc0203e3a:	e84a                	sd	s2,16(sp)
ffffffffc0203e3c:	e44e                	sd	s3,8(sp)
ffffffffc0203e3e:	e052                	sd	s4,0(sp)
ffffffffc0203e40:	842e                	mv	s0,a1
    if (mm != NULL)
ffffffffc0203e42:	c135                	beqz	a0,ffffffffc0203ea6 <user_mem_check+0x74>
    {
        if (!USER_ACCESS(addr, addr + len))
ffffffffc0203e44:	002007b7          	lui	a5,0x200
ffffffffc0203e48:	04f5e663          	bltu	a1,a5,ffffffffc0203e94 <user_mem_check+0x62>
ffffffffc0203e4c:	00c584b3          	add	s1,a1,a2
ffffffffc0203e50:	0495f263          	bgeu	a1,s1,ffffffffc0203e94 <user_mem_check+0x62>
ffffffffc0203e54:	4785                	li	a5,1
ffffffffc0203e56:	07fe                	slli	a5,a5,0x1f
ffffffffc0203e58:	0297ee63          	bltu	a5,s1,ffffffffc0203e94 <user_mem_check+0x62>
ffffffffc0203e5c:	892a                	mv	s2,a0
ffffffffc0203e5e:	89b6                	mv	s3,a3
            {
                return 0;
            }
            if (write && (vma->vm_flags & VM_STACK))
            {
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203e60:	6a05                	lui	s4,0x1
ffffffffc0203e62:	a821                	j	ffffffffc0203e7a <user_mem_check+0x48>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e64:	0027f693          	andi	a3,a5,2
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203e68:	9752                	add	a4,a4,s4
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203e6a:	8ba1                	andi	a5,a5,8
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e6c:	c685                	beqz	a3,ffffffffc0203e94 <user_mem_check+0x62>
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc0203e6e:	c399                	beqz	a5,ffffffffc0203e74 <user_mem_check+0x42>
                if (start < vma->vm_start + PGSIZE)
ffffffffc0203e70:	02e46263          	bltu	s0,a4,ffffffffc0203e94 <user_mem_check+0x62>
                { // check stack start & size
                    return 0;
                }
            }
            start = vma->vm_end;
ffffffffc0203e74:	6900                	ld	s0,16(a0)
        while (start < end)
ffffffffc0203e76:	04947663          	bgeu	s0,s1,ffffffffc0203ec2 <user_mem_check+0x90>
            if ((vma = find_vma(mm, start)) == NULL || start < vma->vm_start)
ffffffffc0203e7a:	85a2                	mv	a1,s0
ffffffffc0203e7c:	854a                	mv	a0,s2
ffffffffc0203e7e:	96fff0ef          	jal	ra,ffffffffc02037ec <find_vma>
ffffffffc0203e82:	c909                	beqz	a0,ffffffffc0203e94 <user_mem_check+0x62>
ffffffffc0203e84:	6518                	ld	a4,8(a0)
ffffffffc0203e86:	00e46763          	bltu	s0,a4,ffffffffc0203e94 <user_mem_check+0x62>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0203e8a:	4d1c                	lw	a5,24(a0)
ffffffffc0203e8c:	fc099ce3          	bnez	s3,ffffffffc0203e64 <user_mem_check+0x32>
ffffffffc0203e90:	8b85                	andi	a5,a5,1
ffffffffc0203e92:	f3ed                	bnez	a5,ffffffffc0203e74 <user_mem_check+0x42>
            return 0;
ffffffffc0203e94:	4501                	li	a0,0
        }
        return 1;
    }
    return KERN_ACCESS(addr, addr + len);
}
ffffffffc0203e96:	70a2                	ld	ra,40(sp)
ffffffffc0203e98:	7402                	ld	s0,32(sp)
ffffffffc0203e9a:	64e2                	ld	s1,24(sp)
ffffffffc0203e9c:	6942                	ld	s2,16(sp)
ffffffffc0203e9e:	69a2                	ld	s3,8(sp)
ffffffffc0203ea0:	6a02                	ld	s4,0(sp)
ffffffffc0203ea2:	6145                	addi	sp,sp,48
ffffffffc0203ea4:	8082                	ret
    return KERN_ACCESS(addr, addr + len);
ffffffffc0203ea6:	c02007b7          	lui	a5,0xc0200
ffffffffc0203eaa:	4501                	li	a0,0
ffffffffc0203eac:	fef5e5e3          	bltu	a1,a5,ffffffffc0203e96 <user_mem_check+0x64>
ffffffffc0203eb0:	962e                	add	a2,a2,a1
ffffffffc0203eb2:	fec5f2e3          	bgeu	a1,a2,ffffffffc0203e96 <user_mem_check+0x64>
ffffffffc0203eb6:	c8000537          	lui	a0,0xc8000
ffffffffc0203eba:	0505                	addi	a0,a0,1
ffffffffc0203ebc:	00a63533          	sltu	a0,a2,a0
ffffffffc0203ec0:	bfd9                	j	ffffffffc0203e96 <user_mem_check+0x64>
        return 1;
ffffffffc0203ec2:	4505                	li	a0,1
ffffffffc0203ec4:	bfc9                	j	ffffffffc0203e96 <user_mem_check+0x64>

ffffffffc0203ec6 <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc0203ec6:	8526                	mv	a0,s1
	jalr s0
ffffffffc0203ec8:	9402                	jalr	s0

	jal do_exit
ffffffffc0203eca:	6e0000ef          	jal	ra,ffffffffc02045aa <do_exit>

ffffffffc0203ece <alloc_proc>:

//lab5 function2 MY CODE:2413340 更新 alloc_proc
// alloc_proc - 分配并初始化一个 PCB，所有字段先置于安全初值。
static struct proc_struct *
alloc_proc(void)
{
ffffffffc0203ece:	1141                	addi	sp,sp,-16
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203ed0:	10800513          	li	a0,264
{
ffffffffc0203ed4:	e022                	sd	s0,0(sp)
ffffffffc0203ed6:	e406                	sd	ra,8(sp)
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc0203ed8:	c89fd0ef          	jal	ra,ffffffffc0201b60 <kmalloc>
ffffffffc0203edc:	842a                	mv	s0,a0
    if (proc != NULL)
ffffffffc0203ede:	c921                	beqz	a0,ffffffffc0203f2e <alloc_proc+0x60>
    {
        memset(proc, 0, sizeof(struct proc_struct));
ffffffffc0203ee0:	10800613          	li	a2,264
ffffffffc0203ee4:	4581                	li	a1,0
ffffffffc0203ee6:	035010ef          	jal	ra,ffffffffc020571a <memset>
        proc->state = PROC_UNINIT;
ffffffffc0203eea:	57fd                	li	a5,-1
ffffffffc0203eec:	1782                	slli	a5,a5,0x20
ffffffffc0203eee:	e01c                	sd	a5,0(s0)
        proc->kstack = 0;
        proc->need_resched = 0;
        proc->parent = NULL;
        proc->mm = NULL;
        // 内核线程共享内核地址空间，因此初始页表指向内核页表。
        proc->pgdir = boot_pgdir_pa;
ffffffffc0203ef0:	000a7797          	auipc	a5,0xa7
ffffffffc0203ef4:	8b87b783          	ld	a5,-1864(a5) # ffffffffc02aa7a8 <boot_pgdir_pa>
        proc->runs = 0;
ffffffffc0203ef8:	00042423          	sw	zero,8(s0)
        proc->kstack = 0;
ffffffffc0203efc:	00043823          	sd	zero,16(s0)
        proc->need_resched = 0;
ffffffffc0203f00:	00043c23          	sd	zero,24(s0)
        proc->parent = NULL;
ffffffffc0203f04:	02043023          	sd	zero,32(s0)
        proc->mm = NULL;
ffffffffc0203f08:	02043423          	sd	zero,40(s0)
        proc->pgdir = boot_pgdir_pa;
ffffffffc0203f0c:	f45c                	sd	a5,168(s0)
        proc->tf = NULL;
ffffffffc0203f0e:	0a043023          	sd	zero,160(s0)
        proc->flags = 0;
ffffffffc0203f12:	0a042823          	sw	zero,176(s0)
        proc->exit_code = 0;
ffffffffc0203f16:	0e043423          	sd	zero,232(s0)
        proc->wait_state = 0;
        proc->cptr = proc->optr = proc->yptr = NULL;
ffffffffc0203f1a:	0e043823          	sd	zero,240(s0)
ffffffffc0203f1e:	0e043c23          	sd	zero,248(s0)
ffffffffc0203f22:	10043023          	sd	zero,256(s0)
        proc->context.ra = 0;
ffffffffc0203f26:	02043823          	sd	zero,48(s0)
        proc->context.sp = 0;
ffffffffc0203f2a:	02043c23          	sd	zero,56(s0)
    }
    return proc;
}
ffffffffc0203f2e:	60a2                	ld	ra,8(sp)
ffffffffc0203f30:	8522                	mv	a0,s0
ffffffffc0203f32:	6402                	ld	s0,0(sp)
ffffffffc0203f34:	0141                	addi	sp,sp,16
ffffffffc0203f36:	8082                	ret

ffffffffc0203f38 <forkret>:
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
ffffffffc0203f38:	000a7797          	auipc	a5,0xa7
ffffffffc0203f3c:	8a87b783          	ld	a5,-1880(a5) # ffffffffc02aa7e0 <current>
ffffffffc0203f40:	73c8                	ld	a0,160(a5)
ffffffffc0203f42:	fc5fc06f          	j	ffffffffc0200f06 <forkrets>

ffffffffc0203f46 <put_pgdir>:
    return pa2page(PADDR(kva));
ffffffffc0203f46:	6d14                	ld	a3,24(a0)
}

// put_pgdir - free the memory space of PDT
static void
put_pgdir(struct mm_struct *mm)
{
ffffffffc0203f48:	1141                	addi	sp,sp,-16
ffffffffc0203f4a:	e406                	sd	ra,8(sp)
ffffffffc0203f4c:	c02007b7          	lui	a5,0xc0200
ffffffffc0203f50:	02f6ee63          	bltu	a3,a5,ffffffffc0203f8c <put_pgdir+0x46>
ffffffffc0203f54:	000a7517          	auipc	a0,0xa7
ffffffffc0203f58:	88453503          	ld	a0,-1916(a0) # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc0203f5c:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc0203f5e:	82b1                	srli	a3,a3,0xc
ffffffffc0203f60:	000a7797          	auipc	a5,0xa7
ffffffffc0203f64:	8587b783          	ld	a5,-1960(a5) # ffffffffc02aa7b8 <npage>
ffffffffc0203f68:	02f6fe63          	bgeu	a3,a5,ffffffffc0203fa4 <put_pgdir+0x5e>
    return &pages[PPN(pa) - nbase];
ffffffffc0203f6c:	00003517          	auipc	a0,0x3
ffffffffc0203f70:	67453503          	ld	a0,1652(a0) # ffffffffc02075e0 <nbase>
    free_page(kva2page(mm->pgdir));
}
ffffffffc0203f74:	60a2                	ld	ra,8(sp)
ffffffffc0203f76:	8e89                	sub	a3,a3,a0
ffffffffc0203f78:	069a                	slli	a3,a3,0x6
    free_page(kva2page(mm->pgdir));
ffffffffc0203f7a:	000a7517          	auipc	a0,0xa7
ffffffffc0203f7e:	84653503          	ld	a0,-1978(a0) # ffffffffc02aa7c0 <pages>
ffffffffc0203f82:	4585                	li	a1,1
ffffffffc0203f84:	9536                	add	a0,a0,a3
}
ffffffffc0203f86:	0141                	addi	sp,sp,16
    free_page(kva2page(mm->pgdir));
ffffffffc0203f88:	df5fd06f          	j	ffffffffc0201d7c <free_pages>
    return pa2page(PADDR(kva));
ffffffffc0203f8c:	00002617          	auipc	a2,0x2
ffffffffc0203f90:	5fc60613          	addi	a2,a2,1532 # ffffffffc0206588 <default_pmm_manager+0xe0>
ffffffffc0203f94:	07700593          	li	a1,119
ffffffffc0203f98:	00002517          	auipc	a0,0x2
ffffffffc0203f9c:	57050513          	addi	a0,a0,1392 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0203fa0:	caefc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0203fa4:	00002617          	auipc	a2,0x2
ffffffffc0203fa8:	60c60613          	addi	a2,a2,1548 # ffffffffc02065b0 <default_pmm_manager+0x108>
ffffffffc0203fac:	06900593          	li	a1,105
ffffffffc0203fb0:	00002517          	auipc	a0,0x2
ffffffffc0203fb4:	55850513          	addi	a0,a0,1368 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0203fb8:	c96fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203fbc <do_fork>:


//lab5 function3 MY CODE:2413340
// do_fork - 基于当前进程创建新进程/线程。
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf)
{
ffffffffc0203fbc:	7119                	addi	sp,sp,-128
ffffffffc0203fbe:	f0ca                	sd	s2,96(sp)
    int ret = -E_NO_FREE_PROC;
    struct proc_struct *proc;

    if (nr_process >= MAX_PROCESS)
ffffffffc0203fc0:	000a7917          	auipc	s2,0xa7
ffffffffc0203fc4:	83890913          	addi	s2,s2,-1992 # ffffffffc02aa7f8 <nr_process>
ffffffffc0203fc8:	00092703          	lw	a4,0(s2)
{
ffffffffc0203fcc:	fc86                	sd	ra,120(sp)
ffffffffc0203fce:	f8a2                	sd	s0,112(sp)
ffffffffc0203fd0:	f4a6                	sd	s1,104(sp)
ffffffffc0203fd2:	ecce                	sd	s3,88(sp)
ffffffffc0203fd4:	e8d2                	sd	s4,80(sp)
ffffffffc0203fd6:	e4d6                	sd	s5,72(sp)
ffffffffc0203fd8:	e0da                	sd	s6,64(sp)
ffffffffc0203fda:	fc5e                	sd	s7,56(sp)
ffffffffc0203fdc:	f862                	sd	s8,48(sp)
ffffffffc0203fde:	f466                	sd	s9,40(sp)
ffffffffc0203fe0:	f06a                	sd	s10,32(sp)
ffffffffc0203fe2:	ec6e                	sd	s11,24(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0203fe4:	6785                	lui	a5,0x1
ffffffffc0203fe6:	34f75763          	bge	a4,a5,ffffffffc0204334 <do_fork+0x378>
ffffffffc0203fea:	8a2a                	mv	s4,a0
ffffffffc0203fec:	89ae                	mv	s3,a1
ffffffffc0203fee:	8432                	mv	s0,a2
    {
        goto fork_out;
    }

    ret = -E_NO_MEM;
    if ((proc = alloc_proc()) == NULL)
ffffffffc0203ff0:	edfff0ef          	jal	ra,ffffffffc0203ece <alloc_proc>
ffffffffc0203ff4:	84aa                	mv	s1,a0
ffffffffc0203ff6:	32050863          	beqz	a0,ffffffffc0204326 <do_fork+0x36a>
    {
        goto fork_out;
    }
    proc->parent = current;
ffffffffc0203ffa:	000a6c17          	auipc	s8,0xa6
ffffffffc0203ffe:	7e6c0c13          	addi	s8,s8,2022 # ffffffffc02aa7e0 <current>
ffffffffc0204002:	000c3783          	ld	a5,0(s8)
    assert(current->wait_state == 0);
ffffffffc0204006:	0ec7a703          	lw	a4,236(a5) # 10ec <_binary_obj___user_faultread_out_size-0x8acc>
    proc->parent = current;
ffffffffc020400a:	f11c                	sd	a5,32(a0)
    assert(current->wait_state == 0);
ffffffffc020400c:	36071163          	bnez	a4,ffffffffc020436e <do_fork+0x3b2>
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0204010:	4509                	li	a0,2
ffffffffc0204012:	d2dfd0ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
    if (page != NULL)
ffffffffc0204016:	30050563          	beqz	a0,ffffffffc0204320 <do_fork+0x364>
    return page - pages + nbase;
ffffffffc020401a:	000a6a97          	auipc	s5,0xa6
ffffffffc020401e:	7a6a8a93          	addi	s5,s5,1958 # ffffffffc02aa7c0 <pages>
ffffffffc0204022:	000ab683          	ld	a3,0(s5)
ffffffffc0204026:	00003b17          	auipc	s6,0x3
ffffffffc020402a:	5bab0b13          	addi	s6,s6,1466 # ffffffffc02075e0 <nbase>
ffffffffc020402e:	000b3783          	ld	a5,0(s6)
ffffffffc0204032:	40d506b3          	sub	a3,a0,a3
    return KADDR(page2pa(page));
ffffffffc0204036:	000a6b97          	auipc	s7,0xa6
ffffffffc020403a:	782b8b93          	addi	s7,s7,1922 # ffffffffc02aa7b8 <npage>
    return page - pages + nbase;
ffffffffc020403e:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0204040:	5d7d                	li	s10,-1
ffffffffc0204042:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc0204046:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc0204048:	00cd5d13          	srli	s10,s10,0xc
ffffffffc020404c:	01a6f633          	and	a2,a3,s10
    return page2ppn(page) << PGSHIFT;
ffffffffc0204050:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204052:	32e67e63          	bgeu	a2,a4,ffffffffc020438e <do_fork+0x3d2>
    struct mm_struct *mm, *oldmm = current->mm;
ffffffffc0204056:	000c3603          	ld	a2,0(s8)
ffffffffc020405a:	000a6c17          	auipc	s8,0xa6
ffffffffc020405e:	77ec0c13          	addi	s8,s8,1918 # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc0204062:	000c3703          	ld	a4,0(s8)
ffffffffc0204066:	02863d83          	ld	s11,40(a2)
ffffffffc020406a:	96ba                	add	a3,a3,a4
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc020406c:	e894                	sd	a3,16(s1)
    if (oldmm == NULL)
ffffffffc020406e:	020d8563          	beqz	s11,ffffffffc0204098 <do_fork+0xdc>
    if (clone_flags & CLONE_VM)
ffffffffc0204072:	100a7a13          	andi	s4,s4,256
ffffffffc0204076:	1c0a0163          	beqz	s4,ffffffffc0204238 <do_fork+0x27c>
}

static inline int
mm_count_inc(struct mm_struct *mm)
{
    mm->mm_count += 1;
ffffffffc020407a:	030da603          	lw	a2,48(s11)
        proc->pgdir = PADDR(mm->pgdir);
ffffffffc020407e:	018db783          	ld	a5,24(s11)
ffffffffc0204082:	c02005b7          	lui	a1,0xc0200
ffffffffc0204086:	2605                	addiw	a2,a2,1
ffffffffc0204088:	02cda823          	sw	a2,48(s11)
        proc->mm = mm;
ffffffffc020408c:	03b4b423          	sd	s11,40(s1)
        proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204090:	34b7e463          	bltu	a5,a1,ffffffffc02043d8 <do_fork+0x41c>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204094:	8f99                	sub	a5,a5,a4
ffffffffc0204096:	f4dc                	sd	a5,168(s1)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204098:	6789                	lui	a5,0x2
ffffffffc020409a:	ee078793          	addi	a5,a5,-288 # 1ee0 <_binary_obj___user_faultread_out_size-0x7cd8>
ffffffffc020409e:	96be                	add	a3,a3,a5
    *(proc->tf) = *tf;
ffffffffc02040a0:	8622                	mv	a2,s0
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02040a2:	f0d4                	sd	a3,160(s1)
    *(proc->tf) = *tf;
ffffffffc02040a4:	87b6                	mv	a5,a3
ffffffffc02040a6:	12040893          	addi	a7,s0,288
ffffffffc02040aa:	00063803          	ld	a6,0(a2)
ffffffffc02040ae:	6608                	ld	a0,8(a2)
ffffffffc02040b0:	6a0c                	ld	a1,16(a2)
ffffffffc02040b2:	6e18                	ld	a4,24(a2)
ffffffffc02040b4:	0107b023          	sd	a6,0(a5)
ffffffffc02040b8:	e788                	sd	a0,8(a5)
ffffffffc02040ba:	eb8c                	sd	a1,16(a5)
ffffffffc02040bc:	ef98                	sd	a4,24(a5)
ffffffffc02040be:	02060613          	addi	a2,a2,32
ffffffffc02040c2:	02078793          	addi	a5,a5,32
ffffffffc02040c6:	ff1612e3          	bne	a2,a7,ffffffffc02040aa <do_fork+0xee>
    proc->tf->gpr.a0 = 0;
ffffffffc02040ca:	0406b823          	sd	zero,80(a3)
    proc->tf->gpr.sp = (esp == 0) ? (uintptr_t)proc->tf : esp;
ffffffffc02040ce:	12098f63          	beqz	s3,ffffffffc020420c <do_fork+0x250>
ffffffffc02040d2:	0136b823          	sd	s3,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc02040d6:	00000797          	auipc	a5,0x0
ffffffffc02040da:	e6278793          	addi	a5,a5,-414 # ffffffffc0203f38 <forkret>
ffffffffc02040de:	f89c                	sd	a5,48(s1)
    proc->context.sp = (uintptr_t)proc->tf;
ffffffffc02040e0:	fc94                	sd	a3,56(s1)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02040e2:	100027f3          	csrr	a5,sstatus
ffffffffc02040e6:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02040e8:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02040ea:	14079063          	bnez	a5,ffffffffc020422a <do_fork+0x26e>
    if (++last_pid >= MAX_PID)
ffffffffc02040ee:	000a2817          	auipc	a6,0xa2
ffffffffc02040f2:	25a80813          	addi	a6,a6,602 # ffffffffc02a6348 <last_pid.1>
ffffffffc02040f6:	00082783          	lw	a5,0(a6)
ffffffffc02040fa:	6709                	lui	a4,0x2
ffffffffc02040fc:	0017851b          	addiw	a0,a5,1
ffffffffc0204100:	00a82023          	sw	a0,0(a6)
ffffffffc0204104:	08e55d63          	bge	a0,a4,ffffffffc020419e <do_fork+0x1e2>
    if (last_pid >= next_safe)
ffffffffc0204108:	000a2317          	auipc	t1,0xa2
ffffffffc020410c:	24430313          	addi	t1,t1,580 # ffffffffc02a634c <next_safe.0>
ffffffffc0204110:	00032783          	lw	a5,0(t1)
ffffffffc0204114:	000a6417          	auipc	s0,0xa6
ffffffffc0204118:	65440413          	addi	s0,s0,1620 # ffffffffc02aa768 <proc_list>
ffffffffc020411c:	08f55963          	bge	a0,a5,ffffffffc02041ae <do_fork+0x1f2>

    // 在关中断临界区内完成 PID 分配与进程树挂接，避免暴露中间状态。
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        proc->pid = get_pid();
ffffffffc0204120:	c0c8                	sw	a0,4(s1)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc0204122:	45a9                	li	a1,10
ffffffffc0204124:	2501                	sext.w	a0,a0
ffffffffc0204126:	14e010ef          	jal	ra,ffffffffc0205274 <hash32>
ffffffffc020412a:	02051793          	slli	a5,a0,0x20
ffffffffc020412e:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0204132:	000a2797          	auipc	a5,0xa2
ffffffffc0204136:	63678793          	addi	a5,a5,1590 # ffffffffc02a6768 <hash_list>
ffffffffc020413a:	953e                	add	a0,a0,a5
    __list_add(elm, listelm, listelm->next);
ffffffffc020413c:	650c                	ld	a1,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020413e:	7094                	ld	a3,32(s1)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc0204140:	0d848793          	addi	a5,s1,216
    prev->next = next->prev = elm;
ffffffffc0204144:	e19c                	sd	a5,0(a1)
    __list_add(elm, listelm, listelm->next);
ffffffffc0204146:	6410                	ld	a2,8(s0)
    prev->next = next->prev = elm;
ffffffffc0204148:	e51c                	sd	a5,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc020414a:	7af8                	ld	a4,240(a3)
    list_add(&proc_list, &(proc->list_link));
ffffffffc020414c:	0c848793          	addi	a5,s1,200
    elm->next = next;
ffffffffc0204150:	f0ec                	sd	a1,224(s1)
    elm->prev = prev;
ffffffffc0204152:	ece8                	sd	a0,216(s1)
    prev->next = next->prev = elm;
ffffffffc0204154:	e21c                	sd	a5,0(a2)
ffffffffc0204156:	e41c                	sd	a5,8(s0)
    elm->next = next;
ffffffffc0204158:	e8f0                	sd	a2,208(s1)
    elm->prev = prev;
ffffffffc020415a:	e4e0                	sd	s0,200(s1)
    proc->yptr = NULL;
ffffffffc020415c:	0e04bc23          	sd	zero,248(s1)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204160:	10e4b023          	sd	a4,256(s1)
ffffffffc0204164:	c311                	beqz	a4,ffffffffc0204168 <do_fork+0x1ac>
        proc->optr->yptr = proc;
ffffffffc0204166:	ff64                	sd	s1,248(a4)
    nr_process++;
ffffffffc0204168:	00092783          	lw	a5,0(s2)
    proc->parent->cptr = proc;
ffffffffc020416c:	fae4                	sd	s1,240(a3)
        hash_proc(proc);
        set_links(proc);
        // 子进程完整接入进程表后，才允许调度器选中它。
        wakeup_proc(proc);
ffffffffc020416e:	8526                	mv	a0,s1
    nr_process++;
ffffffffc0204170:	2785                	addiw	a5,a5,1
ffffffffc0204172:	00f92023          	sw	a5,0(s2)
        wakeup_proc(proc);
ffffffffc0204176:	745000ef          	jal	ra,ffffffffc02050ba <wakeup_proc>
    if (flag)
ffffffffc020417a:	0a099c63          	bnez	s3,ffffffffc0204232 <do_fork+0x276>
    }
    local_intr_restore(intr_flag);

    ret = proc->pid;
ffffffffc020417e:	40c8                	lw	a0,4(s1)
bad_fork_cleanup_kstack:
    put_kstack(proc);
bad_fork_cleanup_proc:
    kfree(proc);
    goto fork_out;
}
ffffffffc0204180:	70e6                	ld	ra,120(sp)
ffffffffc0204182:	7446                	ld	s0,112(sp)
ffffffffc0204184:	74a6                	ld	s1,104(sp)
ffffffffc0204186:	7906                	ld	s2,96(sp)
ffffffffc0204188:	69e6                	ld	s3,88(sp)
ffffffffc020418a:	6a46                	ld	s4,80(sp)
ffffffffc020418c:	6aa6                	ld	s5,72(sp)
ffffffffc020418e:	6b06                	ld	s6,64(sp)
ffffffffc0204190:	7be2                	ld	s7,56(sp)
ffffffffc0204192:	7c42                	ld	s8,48(sp)
ffffffffc0204194:	7ca2                	ld	s9,40(sp)
ffffffffc0204196:	7d02                	ld	s10,32(sp)
ffffffffc0204198:	6de2                	ld	s11,24(sp)
ffffffffc020419a:	6109                	addi	sp,sp,128
ffffffffc020419c:	8082                	ret
        last_pid = 1;
ffffffffc020419e:	4785                	li	a5,1
ffffffffc02041a0:	00f82023          	sw	a5,0(a6)
        goto inside;
ffffffffc02041a4:	4505                	li	a0,1
ffffffffc02041a6:	000a2317          	auipc	t1,0xa2
ffffffffc02041aa:	1a630313          	addi	t1,t1,422 # ffffffffc02a634c <next_safe.0>
    return listelm->next;
ffffffffc02041ae:	000a6417          	auipc	s0,0xa6
ffffffffc02041b2:	5ba40413          	addi	s0,s0,1466 # ffffffffc02aa768 <proc_list>
ffffffffc02041b6:	00843e03          	ld	t3,8(s0)
        next_safe = MAX_PID;
ffffffffc02041ba:	6789                	lui	a5,0x2
ffffffffc02041bc:	00f32023          	sw	a5,0(t1)
ffffffffc02041c0:	86aa                	mv	a3,a0
ffffffffc02041c2:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc02041c4:	6e89                	lui	t4,0x2
ffffffffc02041c6:	168e0263          	beq	t3,s0,ffffffffc020432a <do_fork+0x36e>
ffffffffc02041ca:	88ae                	mv	a7,a1
ffffffffc02041cc:	87f2                	mv	a5,t3
ffffffffc02041ce:	6609                	lui	a2,0x2
ffffffffc02041d0:	a811                	j	ffffffffc02041e4 <do_fork+0x228>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc02041d2:	00e6d663          	bge	a3,a4,ffffffffc02041de <do_fork+0x222>
ffffffffc02041d6:	00c75463          	bge	a4,a2,ffffffffc02041de <do_fork+0x222>
ffffffffc02041da:	863a                	mv	a2,a4
ffffffffc02041dc:	4885                	li	a7,1
ffffffffc02041de:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02041e0:	00878d63          	beq	a5,s0,ffffffffc02041fa <do_fork+0x23e>
            if (proc->pid == last_pid)
ffffffffc02041e4:	f3c7a703          	lw	a4,-196(a5) # 1f3c <_binary_obj___user_faultread_out_size-0x7c7c>
ffffffffc02041e8:	fed715e3          	bne	a4,a3,ffffffffc02041d2 <do_fork+0x216>
                if (++last_pid >= next_safe)
ffffffffc02041ec:	2685                	addiw	a3,a3,1
ffffffffc02041ee:	0ec6d363          	bge	a3,a2,ffffffffc02042d4 <do_fork+0x318>
ffffffffc02041f2:	679c                	ld	a5,8(a5)
ffffffffc02041f4:	4585                	li	a1,1
        while ((le = list_next(le)) != list)
ffffffffc02041f6:	fe8797e3          	bne	a5,s0,ffffffffc02041e4 <do_fork+0x228>
ffffffffc02041fa:	c581                	beqz	a1,ffffffffc0204202 <do_fork+0x246>
ffffffffc02041fc:	00d82023          	sw	a3,0(a6)
ffffffffc0204200:	8536                	mv	a0,a3
ffffffffc0204202:	f0088fe3          	beqz	a7,ffffffffc0204120 <do_fork+0x164>
ffffffffc0204206:	00c32023          	sw	a2,0(t1)
ffffffffc020420a:	bf19                	j	ffffffffc0204120 <do_fork+0x164>
    proc->tf->gpr.sp = (esp == 0) ? (uintptr_t)proc->tf : esp;
ffffffffc020420c:	89b6                	mv	s3,a3
ffffffffc020420e:	0136b823          	sd	s3,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc0204212:	00000797          	auipc	a5,0x0
ffffffffc0204216:	d2678793          	addi	a5,a5,-730 # ffffffffc0203f38 <forkret>
ffffffffc020421a:	f89c                	sd	a5,48(s1)
    proc->context.sp = (uintptr_t)proc->tf;
ffffffffc020421c:	fc94                	sd	a3,56(s1)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020421e:	100027f3          	csrr	a5,sstatus
ffffffffc0204222:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204224:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204226:	ec0784e3          	beqz	a5,ffffffffc02040ee <do_fork+0x132>
        intr_disable();
ffffffffc020422a:	f4afc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc020422e:	4985                	li	s3,1
ffffffffc0204230:	bd7d                	j	ffffffffc02040ee <do_fork+0x132>
        intr_enable();
ffffffffc0204232:	f3cfc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0204236:	b7a1                	j	ffffffffc020417e <do_fork+0x1c2>
ffffffffc0204238:	e43e                	sd	a5,8(sp)
    if ((mm = mm_create()) == NULL)
ffffffffc020423a:	d82ff0ef          	jal	ra,ffffffffc02037bc <mm_create>
ffffffffc020423e:	8caa                	mv	s9,a0
ffffffffc0204240:	c945                	beqz	a0,ffffffffc02042f0 <do_fork+0x334>
    if ((page = alloc_page()) == NULL)
ffffffffc0204242:	4505                	li	a0,1
ffffffffc0204244:	afbfd0ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0204248:	c14d                	beqz	a0,ffffffffc02042ea <do_fork+0x32e>
    return page - pages + nbase;
ffffffffc020424a:	000ab683          	ld	a3,0(s5)
ffffffffc020424e:	67a2                	ld	a5,8(sp)
    return KADDR(page2pa(page));
ffffffffc0204250:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc0204254:	40d506b3          	sub	a3,a0,a3
ffffffffc0204258:	8699                	srai	a3,a3,0x6
ffffffffc020425a:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc020425c:	01a6fd33          	and	s10,a3,s10
    return page2ppn(page) << PGSHIFT;
ffffffffc0204260:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204262:	12ed7663          	bgeu	s10,a4,ffffffffc020438e <do_fork+0x3d2>
ffffffffc0204266:	000c3a03          	ld	s4,0(s8)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc020426a:	6605                	lui	a2,0x1
ffffffffc020426c:	000a6597          	auipc	a1,0xa6
ffffffffc0204270:	5445b583          	ld	a1,1348(a1) # ffffffffc02aa7b0 <boot_pgdir_va>
ffffffffc0204274:	9a36                	add	s4,s4,a3
ffffffffc0204276:	8552                	mv	a0,s4
ffffffffc0204278:	4b4010ef          	jal	ra,ffffffffc020572c <memcpy>
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc020427c:	038d8d13          	addi	s10,s11,56
    mm->pgdir = pgdir;
ffffffffc0204280:	014cbc23          	sd	s4,24(s9) # fffffffffff80018 <end+0x3fcd581c>
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0204284:	4785                	li	a5,1
ffffffffc0204286:	40fd37af          	amoor.d	a5,a5,(s10)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc020428a:	8b85                	andi	a5,a5,1
ffffffffc020428c:	4a05                	li	s4,1
ffffffffc020428e:	c799                	beqz	a5,ffffffffc020429c <do_fork+0x2e0>
    {
        schedule();
ffffffffc0204290:	6ab000ef          	jal	ra,ffffffffc020513a <schedule>
ffffffffc0204294:	414d37af          	amoor.d	a5,s4,(s10)
    while (!try_lock(lock))
ffffffffc0204298:	8b85                	andi	a5,a5,1
ffffffffc020429a:	fbfd                	bnez	a5,ffffffffc0204290 <do_fork+0x2d4>
    int ret = dup_mmap(mm, oldmm);
ffffffffc020429c:	85ee                	mv	a1,s11
ffffffffc020429e:	8566                	mv	a0,s9
ffffffffc02042a0:	f5eff0ef          	jal	ra,ffffffffc02039fe <dup_mmap>
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc02042a4:	57f9                	li	a5,-2
ffffffffc02042a6:	038d8713          	addi	a4,s11,56
ffffffffc02042aa:	60f737af          	amoand.d	a5,a5,(a4)
ffffffffc02042ae:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc02042b0:	10078863          	beqz	a5,ffffffffc02043c0 <do_fork+0x404>
    if (ret != 0)
ffffffffc02042b4:	e50d                	bnez	a0,ffffffffc02042de <do_fork+0x322>
    mm->mm_count = val;
ffffffffc02042b6:	4705                	li	a4,1
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02042b8:	018cb783          	ld	a5,24(s9)
ffffffffc02042bc:	02eca823          	sw	a4,48(s9)
    proc->mm = mm;
ffffffffc02042c0:	0394b423          	sd	s9,40(s1)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02042c4:	c0200737          	lui	a4,0xc0200
ffffffffc02042c8:	0ce7ef63          	bltu	a5,a4,ffffffffc02043a6 <do_fork+0x3ea>
ffffffffc02042cc:	000c3703          	ld	a4,0(s8)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc02042d0:	6894                	ld	a3,16(s1)
ffffffffc02042d2:	b3c9                	j	ffffffffc0204094 <do_fork+0xd8>
                    if (last_pid >= MAX_PID)
ffffffffc02042d4:	01d6c363          	blt	a3,t4,ffffffffc02042da <do_fork+0x31e>
                        last_pid = 1;
ffffffffc02042d8:	4685                	li	a3,1
                    goto repeat;
ffffffffc02042da:	4585                	li	a1,1
ffffffffc02042dc:	b5ed                	j	ffffffffc02041c6 <do_fork+0x20a>
    exit_mmap(mm);
ffffffffc02042de:	8566                	mv	a0,s9
ffffffffc02042e0:	fb8ff0ef          	jal	ra,ffffffffc0203a98 <exit_mmap>
    put_pgdir(mm);
ffffffffc02042e4:	8566                	mv	a0,s9
ffffffffc02042e6:	c61ff0ef          	jal	ra,ffffffffc0203f46 <put_pgdir>
    mm_destroy(mm);
ffffffffc02042ea:	8566                	mv	a0,s9
ffffffffc02042ec:	e10ff0ef          	jal	ra,ffffffffc02038fc <mm_destroy>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc02042f0:	6894                	ld	a3,16(s1)
    return pa2page(PADDR(kva));
ffffffffc02042f2:	c02007b7          	lui	a5,0xc0200
ffffffffc02042f6:	06f6e063          	bltu	a3,a5,ffffffffc0204356 <do_fork+0x39a>
ffffffffc02042fa:	000c3783          	ld	a5,0(s8)
    if (PPN(pa) >= npage)
ffffffffc02042fe:	000bb703          	ld	a4,0(s7)
    return pa2page(PADDR(kva));
ffffffffc0204302:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc0204306:	83b1                	srli	a5,a5,0xc
ffffffffc0204308:	02e7fb63          	bgeu	a5,a4,ffffffffc020433e <do_fork+0x382>
    return &pages[PPN(pa) - nbase];
ffffffffc020430c:	000b3703          	ld	a4,0(s6)
ffffffffc0204310:	000ab503          	ld	a0,0(s5)
ffffffffc0204314:	4589                	li	a1,2
ffffffffc0204316:	8f99                	sub	a5,a5,a4
ffffffffc0204318:	079a                	slli	a5,a5,0x6
ffffffffc020431a:	953e                	add	a0,a0,a5
ffffffffc020431c:	a61fd0ef          	jal	ra,ffffffffc0201d7c <free_pages>
    kfree(proc);
ffffffffc0204320:	8526                	mv	a0,s1
ffffffffc0204322:	8effd0ef          	jal	ra,ffffffffc0201c10 <kfree>
    ret = -E_NO_MEM;
ffffffffc0204326:	5571                	li	a0,-4
    return ret;
ffffffffc0204328:	bda1                	j	ffffffffc0204180 <do_fork+0x1c4>
ffffffffc020432a:	c599                	beqz	a1,ffffffffc0204338 <do_fork+0x37c>
ffffffffc020432c:	00d82023          	sw	a3,0(a6)
    return last_pid;
ffffffffc0204330:	8536                	mv	a0,a3
ffffffffc0204332:	b3fd                	j	ffffffffc0204120 <do_fork+0x164>
    int ret = -E_NO_FREE_PROC;
ffffffffc0204334:	556d                	li	a0,-5
ffffffffc0204336:	b5a9                	j	ffffffffc0204180 <do_fork+0x1c4>
    return last_pid;
ffffffffc0204338:	00082503          	lw	a0,0(a6)
ffffffffc020433c:	b3d5                	j	ffffffffc0204120 <do_fork+0x164>
        panic("pa2page called with invalid pa");
ffffffffc020433e:	00002617          	auipc	a2,0x2
ffffffffc0204342:	27260613          	addi	a2,a2,626 # ffffffffc02065b0 <default_pmm_manager+0x108>
ffffffffc0204346:	06900593          	li	a1,105
ffffffffc020434a:	00002517          	auipc	a0,0x2
ffffffffc020434e:	1be50513          	addi	a0,a0,446 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0204352:	8fcfc0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc0204356:	00002617          	auipc	a2,0x2
ffffffffc020435a:	23260613          	addi	a2,a2,562 # ffffffffc0206588 <default_pmm_manager+0xe0>
ffffffffc020435e:	07700593          	li	a1,119
ffffffffc0204362:	00002517          	auipc	a0,0x2
ffffffffc0204366:	1a650513          	addi	a0,a0,422 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc020436a:	8e4fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(current->wait_state == 0);
ffffffffc020436e:	00003697          	auipc	a3,0x3
ffffffffc0204372:	bd268693          	addi	a3,a3,-1070 # ffffffffc0206f40 <default_pmm_manager+0xa98>
ffffffffc0204376:	00002617          	auipc	a2,0x2
ffffffffc020437a:	d8260613          	addi	a2,a2,-638 # ffffffffc02060f8 <commands+0x748>
ffffffffc020437e:	1ca00593          	li	a1,458
ffffffffc0204382:	00003517          	auipc	a0,0x3
ffffffffc0204386:	bde50513          	addi	a0,a0,-1058 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc020438a:	8c4fc0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc020438e:	00002617          	auipc	a2,0x2
ffffffffc0204392:	15260613          	addi	a2,a2,338 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0204396:	07100593          	li	a1,113
ffffffffc020439a:	00002517          	auipc	a0,0x2
ffffffffc020439e:	16e50513          	addi	a0,a0,366 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc02043a2:	8acfc0ef          	jal	ra,ffffffffc020044e <__panic>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc02043a6:	86be                	mv	a3,a5
ffffffffc02043a8:	00002617          	auipc	a2,0x2
ffffffffc02043ac:	1e060613          	addi	a2,a2,480 # ffffffffc0206588 <default_pmm_manager+0xe0>
ffffffffc02043b0:	19900593          	li	a1,409
ffffffffc02043b4:	00003517          	auipc	a0,0x3
ffffffffc02043b8:	bac50513          	addi	a0,a0,-1108 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc02043bc:	892fc0ef          	jal	ra,ffffffffc020044e <__panic>
    {
        panic("Unlock failed.\n");
ffffffffc02043c0:	00003617          	auipc	a2,0x3
ffffffffc02043c4:	bb860613          	addi	a2,a2,-1096 # ffffffffc0206f78 <default_pmm_manager+0xad0>
ffffffffc02043c8:	03f00593          	li	a1,63
ffffffffc02043cc:	00003517          	auipc	a0,0x3
ffffffffc02043d0:	bbc50513          	addi	a0,a0,-1092 # ffffffffc0206f88 <default_pmm_manager+0xae0>
ffffffffc02043d4:	87afc0ef          	jal	ra,ffffffffc020044e <__panic>
        proc->pgdir = PADDR(mm->pgdir);
ffffffffc02043d8:	86be                	mv	a3,a5
ffffffffc02043da:	00002617          	auipc	a2,0x2
ffffffffc02043de:	1ae60613          	addi	a2,a2,430 # ffffffffc0206588 <default_pmm_manager+0xe0>
ffffffffc02043e2:	18000593          	li	a1,384
ffffffffc02043e6:	00003517          	auipc	a0,0x3
ffffffffc02043ea:	b7a50513          	addi	a0,a0,-1158 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc02043ee:	860fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02043f2 <kernel_thread>:
{
ffffffffc02043f2:	7129                	addi	sp,sp,-320
ffffffffc02043f4:	fa22                	sd	s0,304(sp)
ffffffffc02043f6:	f626                	sd	s1,296(sp)
ffffffffc02043f8:	f24a                	sd	s2,288(sp)
ffffffffc02043fa:	84ae                	mv	s1,a1
ffffffffc02043fc:	892a                	mv	s2,a0
ffffffffc02043fe:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc0204400:	4581                	li	a1,0
ffffffffc0204402:	12000613          	li	a2,288
ffffffffc0204406:	850a                	mv	a0,sp
{
ffffffffc0204408:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc020440a:	310010ef          	jal	ra,ffffffffc020571a <memset>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc020440e:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc0204410:	e4a6                	sd	s1,72(sp)
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc0204412:	100027f3          	csrr	a5,sstatus
ffffffffc0204416:	edd7f793          	andi	a5,a5,-291
ffffffffc020441a:	1207e793          	ori	a5,a5,288
ffffffffc020441e:	e23e                	sd	a5,256(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204420:	860a                	mv	a2,sp
ffffffffc0204422:	10046513          	ori	a0,s0,256
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204426:	00000797          	auipc	a5,0x0
ffffffffc020442a:	aa078793          	addi	a5,a5,-1376 # ffffffffc0203ec6 <kernel_thread_entry>
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc020442e:	4581                	li	a1,0
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204430:	e63e                	sd	a5,264(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204432:	b8bff0ef          	jal	ra,ffffffffc0203fbc <do_fork>
}
ffffffffc0204436:	70f2                	ld	ra,312(sp)
ffffffffc0204438:	7452                	ld	s0,304(sp)
ffffffffc020443a:	74b2                	ld	s1,296(sp)
ffffffffc020443c:	7912                	ld	s2,288(sp)
ffffffffc020443e:	6131                	addi	sp,sp,320
ffffffffc0204440:	8082                	ret

ffffffffc0204442 <proc_init>:
{
ffffffffc0204442:	1101                	addi	sp,sp,-32
ffffffffc0204444:	e426                	sd	s1,8(sp)
    elm->prev = elm->next = elm;
ffffffffc0204446:	000a6797          	auipc	a5,0xa6
ffffffffc020444a:	32278793          	addi	a5,a5,802 # ffffffffc02aa768 <proc_list>
ffffffffc020444e:	ec06                	sd	ra,24(sp)
ffffffffc0204450:	e822                	sd	s0,16(sp)
ffffffffc0204452:	e04a                	sd	s2,0(sp)
ffffffffc0204454:	000a2497          	auipc	s1,0xa2
ffffffffc0204458:	31448493          	addi	s1,s1,788 # ffffffffc02a6768 <hash_list>
ffffffffc020445c:	e79c                	sd	a5,8(a5)
ffffffffc020445e:	e39c                	sd	a5,0(a5)
    for (i = 0; i < HASH_LIST_SIZE; i++)
ffffffffc0204460:	000a6717          	auipc	a4,0xa6
ffffffffc0204464:	30870713          	addi	a4,a4,776 # ffffffffc02aa768 <proc_list>
ffffffffc0204468:	87a6                	mv	a5,s1
ffffffffc020446a:	e79c                	sd	a5,8(a5)
ffffffffc020446c:	e39c                	sd	a5,0(a5)
ffffffffc020446e:	07c1                	addi	a5,a5,16
ffffffffc0204470:	fef71de3          	bne	a4,a5,ffffffffc020446a <proc_init+0x28>
    if ((idleproc = alloc_proc()) == NULL)
ffffffffc0204474:	a5bff0ef          	jal	ra,ffffffffc0203ece <alloc_proc>
ffffffffc0204478:	000a6417          	auipc	s0,0xa6
ffffffffc020447c:	37040413          	addi	s0,s0,880 # ffffffffc02aa7e8 <idleproc>
ffffffffc0204480:	e008                	sd	a0,0(s0)
ffffffffc0204482:	10050863          	beqz	a0,ffffffffc0204592 <proc_init+0x150>
    idleproc->state = PROC_RUNNABLE;
ffffffffc0204486:	4789                	li	a5,2
ffffffffc0204488:	e11c                	sd	a5,0(a0)
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc020448a:	00004797          	auipc	a5,0x4
ffffffffc020448e:	b7678793          	addi	a5,a5,-1162 # ffffffffc0208000 <bootstack>
ffffffffc0204492:	e91c                	sd	a5,16(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204494:	0b450913          	addi	s2,a0,180
    idleproc->need_resched = 1;
ffffffffc0204498:	4785                	li	a5,1
ffffffffc020449a:	ed1c                	sd	a5,24(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020449c:	4641                	li	a2,16
ffffffffc020449e:	4581                	li	a1,0
ffffffffc02044a0:	854a                	mv	a0,s2
ffffffffc02044a2:	278010ef          	jal	ra,ffffffffc020571a <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc02044a6:	463d                	li	a2,15
ffffffffc02044a8:	00003597          	auipc	a1,0x3
ffffffffc02044ac:	b1058593          	addi	a1,a1,-1264 # ffffffffc0206fb8 <default_pmm_manager+0xb10>
ffffffffc02044b0:	854a                	mv	a0,s2
ffffffffc02044b2:	27a010ef          	jal	ra,ffffffffc020572c <memcpy>
    nr_process++;
ffffffffc02044b6:	000a6717          	auipc	a4,0xa6
ffffffffc02044ba:	34270713          	addi	a4,a4,834 # ffffffffc02aa7f8 <nr_process>
ffffffffc02044be:	431c                	lw	a5,0(a4)
    current = idleproc;
ffffffffc02044c0:	6014                	ld	a3,0(s0)
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc02044c2:	4601                	li	a2,0
    nr_process++;
ffffffffc02044c4:	2785                	addiw	a5,a5,1
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc02044c6:	00003597          	auipc	a1,0x3
ffffffffc02044ca:	afa58593          	addi	a1,a1,-1286 # ffffffffc0206fc0 <default_pmm_manager+0xb18>
ffffffffc02044ce:	00000517          	auipc	a0,0x0
ffffffffc02044d2:	44650513          	addi	a0,a0,1094 # ffffffffc0204914 <init_main>
    current = idleproc;
ffffffffc02044d6:	000a6417          	auipc	s0,0xa6
ffffffffc02044da:	30d43523          	sd	a3,778(s0) # ffffffffc02aa7e0 <current>
    nr_process++;
ffffffffc02044de:	c31c                	sw	a5,0(a4)
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc02044e0:	f13ff0ef          	jal	ra,ffffffffc02043f2 <kernel_thread>
ffffffffc02044e4:	842a                	mv	s0,a0
    if (pid <= 0)
ffffffffc02044e6:	08a05a63          	blez	a0,ffffffffc020457a <proc_init+0x138>
    if (0 < pid && pid < MAX_PID)
ffffffffc02044ea:	6789                	lui	a5,0x2
ffffffffc02044ec:	fff5071b          	addiw	a4,a0,-1
ffffffffc02044f0:	17f9                	addi	a5,a5,-2
ffffffffc02044f2:	2501                	sext.w	a0,a0
ffffffffc02044f4:	02e7e363          	bltu	a5,a4,ffffffffc020451a <proc_init+0xd8>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc02044f8:	45a9                	li	a1,10
ffffffffc02044fa:	57b000ef          	jal	ra,ffffffffc0205274 <hash32>
ffffffffc02044fe:	02051793          	slli	a5,a0,0x20
ffffffffc0204502:	01c7d693          	srli	a3,a5,0x1c
ffffffffc0204506:	96a6                	add	a3,a3,s1
ffffffffc0204508:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc020450a:	a029                	j	ffffffffc0204514 <proc_init+0xd2>
            if (proc->pid == pid)
ffffffffc020450c:	f2c7a703          	lw	a4,-212(a5) # 1f2c <_binary_obj___user_faultread_out_size-0x7c8c>
ffffffffc0204510:	02870563          	beq	a4,s0,ffffffffc020453a <proc_init+0xf8>
    return listelm->next;
ffffffffc0204514:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204516:	fef69be3          	bne	a3,a5,ffffffffc020450c <proc_init+0xca>
        panic("cannot find initproc.\n");
ffffffffc020451a:	00003617          	auipc	a2,0x3
ffffffffc020451e:	ad660613          	addi	a2,a2,-1322 # ffffffffc0206ff0 <default_pmm_manager+0xb48>
ffffffffc0204522:	09b00593          	li	a1,155
ffffffffc0204526:	00003517          	auipc	a0,0x3
ffffffffc020452a:	a3a50513          	addi	a0,a0,-1478 # ffffffffc0206f60 <default_pmm_manager+0xab8>
    initproc = find_proc(pid);
ffffffffc020452e:	000a6797          	auipc	a5,0xa6
ffffffffc0204532:	2c07b123          	sd	zero,706(a5) # ffffffffc02aa7f0 <initproc>
        panic("cannot find initproc.\n");
ffffffffc0204536:	f19fb0ef          	jal	ra,ffffffffc020044e <__panic>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020453a:	fdc78413          	addi	s0,a5,-36
ffffffffc020453e:	4641                	li	a2,16
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0204540:	f2878793          	addi	a5,a5,-216
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204544:	4581                	li	a1,0
ffffffffc0204546:	8522                	mv	a0,s0
    initproc = find_proc(pid);
ffffffffc0204548:	000a6717          	auipc	a4,0xa6
ffffffffc020454c:	2af73423          	sd	a5,680(a4) # ffffffffc02aa7f0 <initproc>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204550:	1ca010ef          	jal	ra,ffffffffc020571a <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204554:	8522                	mv	a0,s0
ffffffffc0204556:	463d                	li	a2,15
ffffffffc0204558:	00003597          	auipc	a1,0x3
ffffffffc020455c:	ab058593          	addi	a1,a1,-1360 # ffffffffc0207008 <default_pmm_manager+0xb60>
ffffffffc0204560:	1cc010ef          	jal	ra,ffffffffc020572c <memcpy>
}
ffffffffc0204564:	6442                	ld	s0,16(sp)
ffffffffc0204566:	60e2                	ld	ra,24(sp)
ffffffffc0204568:	64a2                	ld	s1,8(sp)
ffffffffc020456a:	6902                	ld	s2,0(sp)
    cprintf("proc_init() succeeded!\n");
ffffffffc020456c:	00003517          	auipc	a0,0x3
ffffffffc0204570:	aa450513          	addi	a0,a0,-1372 # ffffffffc0207010 <default_pmm_manager+0xb68>
}
ffffffffc0204574:	6105                	addi	sp,sp,32
    cprintf("proc_init() succeeded!\n");
ffffffffc0204576:	c1ffb06f          	j	ffffffffc0200194 <cprintf>
        panic("create init_main failed.\n");
ffffffffc020457a:	00003617          	auipc	a2,0x3
ffffffffc020457e:	a5660613          	addi	a2,a2,-1450 # ffffffffc0206fd0 <default_pmm_manager+0xb28>
ffffffffc0204582:	09500593          	li	a1,149
ffffffffc0204586:	00003517          	auipc	a0,0x3
ffffffffc020458a:	9da50513          	addi	a0,a0,-1574 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc020458e:	ec1fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("cannot alloc idleproc.\n");
ffffffffc0204592:	00003617          	auipc	a2,0x3
ffffffffc0204596:	a0e60613          	addi	a2,a2,-1522 # ffffffffc0206fa0 <default_pmm_manager+0xaf8>
ffffffffc020459a:	08600593          	li	a1,134
ffffffffc020459e:	00003517          	auipc	a0,0x3
ffffffffc02045a2:	9c250513          	addi	a0,a0,-1598 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc02045a6:	ea9fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02045aa <do_exit>:


//lab5 function4 YOUR CODE:2413993
// do_exit - 结束当前进程：释放用户地址空间，转为僵尸态并通知父进程。
int do_exit(int error_code)
{
ffffffffc02045aa:	7179                	addi	sp,sp,-48
ffffffffc02045ac:	f022                	sd	s0,32(sp)
    if (current == idleproc)
ffffffffc02045ae:	000a6417          	auipc	s0,0xa6
ffffffffc02045b2:	23240413          	addi	s0,s0,562 # ffffffffc02aa7e0 <current>
ffffffffc02045b6:	601c                	ld	a5,0(s0)
{
ffffffffc02045b8:	f406                	sd	ra,40(sp)
ffffffffc02045ba:	ec26                	sd	s1,24(sp)
ffffffffc02045bc:	e84a                	sd	s2,16(sp)
ffffffffc02045be:	e44e                	sd	s3,8(sp)
ffffffffc02045c0:	e052                	sd	s4,0(sp)
    if (current == idleproc)
ffffffffc02045c2:	000a6717          	auipc	a4,0xa6
ffffffffc02045c6:	22673703          	ld	a4,550(a4) # ffffffffc02aa7e8 <idleproc>
ffffffffc02045ca:	0ee78663          	beq	a5,a4,ffffffffc02046b6 <do_exit+0x10c>
    {
        panic("idleproc exit.\n");
    }
    if (current == initproc)
ffffffffc02045ce:	000a6497          	auipc	s1,0xa6
ffffffffc02045d2:	22248493          	addi	s1,s1,546 # ffffffffc02aa7f0 <initproc>
ffffffffc02045d6:	6098                	ld	a4,0(s1)
ffffffffc02045d8:	10e78563          	beq	a5,a4,ffffffffc02046e2 <do_exit+0x138>
    {
        panic("initproc exit.\n");
    }

    struct mm_struct *mm = current->mm;
ffffffffc02045dc:	0287b983          	ld	s3,40(a5)
ffffffffc02045e0:	892a                	mv	s2,a0
    if (mm != NULL)
ffffffffc02045e2:	000a6a17          	auipc	s4,0xa6
ffffffffc02045e6:	1c6a0a13          	addi	s4,s4,454 # ffffffffc02aa7a8 <boot_pgdir_pa>
ffffffffc02045ea:	02098663          	beqz	s3,ffffffffc0204616 <do_exit+0x6c>
    {
        // 先切回内核页表，再销毁用户地址空间。
        write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc02045ee:	000a3783          	ld	a5,0(s4)
ffffffffc02045f2:	577d                	li	a4,-1
ffffffffc02045f4:	177e                	slli	a4,a4,0x3f
ffffffffc02045f6:	83b1                	srli	a5,a5,0xc
ffffffffc02045f8:	8fd9                	or	a5,a5,a4
ffffffffc02045fa:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc02045fe:	12000073          	sfence.vma
    mm->mm_count -= 1;
ffffffffc0204602:	0309a783          	lw	a5,48(s3)
ffffffffc0204606:	fff7871b          	addiw	a4,a5,-1
ffffffffc020460a:	02e9a823          	sw	a4,48(s3)
                            (boot_pgdir_pa >> RISCV_PGSHIFT));
        flush_tlb();
        if (mm_count_dec(mm) == 0)
ffffffffc020460e:	c361                	beqz	a4,ffffffffc02046ce <do_exit+0x124>
        {
            exit_mmap(mm);
            put_pgdir(mm);
            mm_destroy(mm);
        }
        current->mm = NULL;
ffffffffc0204610:	601c                	ld	a5,0(s0)
ffffffffc0204612:	0207b423          	sd	zero,40(a5)
    }
    current->pgdir = boot_pgdir_pa;
ffffffffc0204616:	601c                	ld	a5,0(s0)
ffffffffc0204618:	000a3703          	ld	a4,0(s4)
ffffffffc020461c:	f7d8                	sd	a4,168(a5)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020461e:	100027f3          	csrr	a5,sstatus
ffffffffc0204622:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204624:	4a01                	li	s4,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204626:	ebf1                	bnez	a5,ffffffffc02046fa <do_exit+0x150>
    bool intr_flag;
    struct proc_struct *proc;
    local_intr_save(intr_flag);
    {
        // 退出状态与父子关系一起发布，避免等待者观察到未完成的退出。
        current->exit_code = error_code;
ffffffffc0204628:	601c                	ld	a5,0(s0)
        current->state = PROC_ZOMBIE;
ffffffffc020462a:	470d                	li	a4,3
        // 唤醒正在等待子进程的父进程。
        proc = current->parent;
ffffffffc020462c:	7388                	ld	a0,32(a5)
        current->state = PROC_ZOMBIE;
ffffffffc020462e:	c398                	sw	a4,0(a5)
        current->exit_code = error_code;
ffffffffc0204630:	0f27a423          	sw	s2,232(a5)
        if (proc->wait_state == WT_CHILD)
ffffffffc0204634:	0ec52703          	lw	a4,236(a0)
ffffffffc0204638:	800007b7          	lui	a5,0x80000
ffffffffc020463c:	0785                	addi	a5,a5,1
ffffffffc020463e:	0cf70263          	beq	a4,a5,ffffffffc0204702 <do_exit+0x158>
        {
            wakeup_proc(proc);
        }
        // 把当前进程的子进程过继给 initproc，避免进程树出现无人管理的分支。
        while (current->cptr != NULL)
ffffffffc0204642:	6014                	ld	a3,0(s0)
            }
            proc->parent = initproc;
            initproc->cptr = proc;
            if (proc->state == PROC_ZOMBIE)
            {
                if (initproc->wait_state == WT_CHILD)
ffffffffc0204644:	800009b7          	lui	s3,0x80000
            if (proc->state == PROC_ZOMBIE)
ffffffffc0204648:	490d                	li	s2,3
        while (current->cptr != NULL)
ffffffffc020464a:	7afc                	ld	a5,240(a3)
                if (initproc->wait_state == WT_CHILD)
ffffffffc020464c:	0985                	addi	s3,s3,1
        while (current->cptr != NULL)
ffffffffc020464e:	e789                	bnez	a5,ffffffffc0204658 <do_exit+0xae>
ffffffffc0204650:	a835                	j	ffffffffc020468c <do_exit+0xe2>
ffffffffc0204652:	6014                	ld	a3,0(s0)
ffffffffc0204654:	7afc                	ld	a5,240(a3)
ffffffffc0204656:	cb9d                	beqz	a5,ffffffffc020468c <do_exit+0xe2>
            current->cptr = proc->optr;
ffffffffc0204658:	1007b703          	ld	a4,256(a5) # ffffffff80000100 <_binary_obj___user_exit_out_size+0xffffffff7fff4fd0>
ffffffffc020465c:	faf8                	sd	a4,240(a3)
            if (current->cptr != NULL)
ffffffffc020465e:	c319                	beqz	a4,ffffffffc0204664 <do_exit+0xba>
                current->cptr->yptr = NULL;
ffffffffc0204660:	0e073c23          	sd	zero,248(a4)
            if ((proc->optr = initproc->cptr) != NULL)
ffffffffc0204664:	6088                	ld	a0,0(s1)
            proc->yptr = NULL;
ffffffffc0204666:	0e07bc23          	sd	zero,248(a5)
            if ((proc->optr = initproc->cptr) != NULL)
ffffffffc020466a:	7978                	ld	a4,240(a0)
ffffffffc020466c:	10e7b023          	sd	a4,256(a5)
ffffffffc0204670:	c311                	beqz	a4,ffffffffc0204674 <do_exit+0xca>
                initproc->cptr->yptr = proc;
ffffffffc0204672:	ff7c                	sd	a5,248(a4)
            if (proc->state == PROC_ZOMBIE)
ffffffffc0204674:	4398                	lw	a4,0(a5)
            proc->parent = initproc;
ffffffffc0204676:	f388                	sd	a0,32(a5)
            initproc->cptr = proc;
ffffffffc0204678:	f97c                	sd	a5,240(a0)
            if (proc->state == PROC_ZOMBIE)
ffffffffc020467a:	fd271ce3          	bne	a4,s2,ffffffffc0204652 <do_exit+0xa8>
                if (initproc->wait_state == WT_CHILD)
ffffffffc020467e:	0ec52783          	lw	a5,236(a0)
ffffffffc0204682:	fd3798e3          	bne	a5,s3,ffffffffc0204652 <do_exit+0xa8>
                {
                    wakeup_proc(initproc);
ffffffffc0204686:	235000ef          	jal	ra,ffffffffc02050ba <wakeup_proc>
ffffffffc020468a:	b7e1                	j	ffffffffc0204652 <do_exit+0xa8>
    if (flag)
ffffffffc020468c:	020a1263          	bnez	s4,ffffffffc02046b0 <do_exit+0x106>
            }
        }
    }
    local_intr_restore(intr_flag);

    schedule();
ffffffffc0204690:	2ab000ef          	jal	ra,ffffffffc020513a <schedule>
    panic("do_exit will not return!! %d.\n", current->pid);
ffffffffc0204694:	601c                	ld	a5,0(s0)
ffffffffc0204696:	00003617          	auipc	a2,0x3
ffffffffc020469a:	9b260613          	addi	a2,a2,-1614 # ffffffffc0207048 <default_pmm_manager+0xba0>
ffffffffc020469e:	23600593          	li	a1,566
ffffffffc02046a2:	43d4                	lw	a3,4(a5)
ffffffffc02046a4:	00003517          	auipc	a0,0x3
ffffffffc02046a8:	8bc50513          	addi	a0,a0,-1860 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc02046ac:	da3fb0ef          	jal	ra,ffffffffc020044e <__panic>
        intr_enable();
ffffffffc02046b0:	abefc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02046b4:	bff1                	j	ffffffffc0204690 <do_exit+0xe6>
        panic("idleproc exit.\n");
ffffffffc02046b6:	00003617          	auipc	a2,0x3
ffffffffc02046ba:	97260613          	addi	a2,a2,-1678 # ffffffffc0207028 <default_pmm_manager+0xb80>
ffffffffc02046be:	1f500593          	li	a1,501
ffffffffc02046c2:	00003517          	auipc	a0,0x3
ffffffffc02046c6:	89e50513          	addi	a0,a0,-1890 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc02046ca:	d85fb0ef          	jal	ra,ffffffffc020044e <__panic>
            exit_mmap(mm);
ffffffffc02046ce:	854e                	mv	a0,s3
ffffffffc02046d0:	bc8ff0ef          	jal	ra,ffffffffc0203a98 <exit_mmap>
            put_pgdir(mm);
ffffffffc02046d4:	854e                	mv	a0,s3
ffffffffc02046d6:	871ff0ef          	jal	ra,ffffffffc0203f46 <put_pgdir>
            mm_destroy(mm);
ffffffffc02046da:	854e                	mv	a0,s3
ffffffffc02046dc:	a20ff0ef          	jal	ra,ffffffffc02038fc <mm_destroy>
ffffffffc02046e0:	bf05                	j	ffffffffc0204610 <do_exit+0x66>
        panic("initproc exit.\n");
ffffffffc02046e2:	00003617          	auipc	a2,0x3
ffffffffc02046e6:	95660613          	addi	a2,a2,-1706 # ffffffffc0207038 <default_pmm_manager+0xb90>
ffffffffc02046ea:	1f900593          	li	a1,505
ffffffffc02046ee:	00003517          	auipc	a0,0x3
ffffffffc02046f2:	87250513          	addi	a0,a0,-1934 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc02046f6:	d59fb0ef          	jal	ra,ffffffffc020044e <__panic>
        intr_disable();
ffffffffc02046fa:	a7afc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02046fe:	4a05                	li	s4,1
ffffffffc0204700:	b725                	j	ffffffffc0204628 <do_exit+0x7e>
            wakeup_proc(proc);
ffffffffc0204702:	1b9000ef          	jal	ra,ffffffffc02050ba <wakeup_proc>
ffffffffc0204706:	bf35                	j	ffffffffc0204642 <do_exit+0x98>

ffffffffc0204708 <do_wait.part.0>:
#endif
    panic("user_main execve failed.\n");
}

// do_wait - 等待指定子进程（pid 为 0 时等待任一子进程）并回收其资源。
int do_wait(int pid, int *code_store)
ffffffffc0204708:	711d                	addi	sp,sp,-96
ffffffffc020470a:	fc4e                	sd	s3,56(sp)
ffffffffc020470c:	f852                	sd	s4,48(sp)

    if (haskid)
    {
        // 有子进程但尚未退出：睡眠等待，被唤醒后重新检查。
        current->state = PROC_SLEEPING;
        current->wait_state = WT_CHILD;
ffffffffc020470e:	800009b7          	lui	s3,0x80000
    if (0 < pid && pid < MAX_PID)
ffffffffc0204712:	6a09                	lui	s4,0x2
int do_wait(int pid, int *code_store)
ffffffffc0204714:	e4a6                	sd	s1,72(sp)
ffffffffc0204716:	e0ca                	sd	s2,64(sp)
ffffffffc0204718:	f456                	sd	s5,40(sp)
ffffffffc020471a:	f05a                	sd	s6,32(sp)
ffffffffc020471c:	ec5e                	sd	s7,24(sp)
ffffffffc020471e:	ec86                	sd	ra,88(sp)
ffffffffc0204720:	e8a2                	sd	s0,80(sp)
ffffffffc0204722:	e862                	sd	s8,16(sp)
ffffffffc0204724:	84aa                	mv	s1,a0
ffffffffc0204726:	8aae                	mv	s5,a1
        proc = current->cptr;
ffffffffc0204728:	000a6917          	auipc	s2,0xa6
ffffffffc020472c:	0b890913          	addi	s2,s2,184 # ffffffffc02aa7e0 <current>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204730:	00050b9b          	sext.w	s7,a0
ffffffffc0204734:	fff50b1b          	addiw	s6,a0,-1
ffffffffc0204738:	1a79                	addi	s4,s4,-2
        current->wait_state = WT_CHILD;
ffffffffc020473a:	0985                	addi	s3,s3,1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020473c:	100027f3          	csrr	a5,sstatus
ffffffffc0204740:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204742:	4c01                	li	s8,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204744:	eba9                	bnez	a5,ffffffffc0204796 <do_wait.part.0+0x8e>
    if (pid != 0)
ffffffffc0204746:	cca1                	beqz	s1,ffffffffc020479e <do_wait.part.0+0x96>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204748:	036a6863          	bltu	s4,s6,ffffffffc0204778 <do_wait.part.0+0x70>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc020474c:	45a9                	li	a1,10
ffffffffc020474e:	855e                	mv	a0,s7
ffffffffc0204750:	325000ef          	jal	ra,ffffffffc0205274 <hash32>
ffffffffc0204754:	02051793          	slli	a5,a0,0x20
ffffffffc0204758:	01c7d513          	srli	a0,a5,0x1c
ffffffffc020475c:	000a2797          	auipc	a5,0xa2
ffffffffc0204760:	00c78793          	addi	a5,a5,12 # ffffffffc02a6768 <hash_list>
ffffffffc0204764:	953e                	add	a0,a0,a5
ffffffffc0204766:	842a                	mv	s0,a0
        while ((le = list_next(le)) != list)
ffffffffc0204768:	a029                	j	ffffffffc0204772 <do_wait.part.0+0x6a>
            if (proc->pid == pid)
ffffffffc020476a:	f2c42783          	lw	a5,-212(s0)
ffffffffc020476e:	0e978a63          	beq	a5,s1,ffffffffc0204862 <do_wait.part.0+0x15a>
ffffffffc0204772:	6400                	ld	s0,8(s0)
        while ((le = list_next(le)) != list)
ffffffffc0204774:	fe851be3          	bne	a0,s0,ffffffffc020476a <do_wait.part.0+0x62>
            do_exit(-E_KILLED);
        }
        goto repeat;
    }
    local_intr_restore(intr_flag);
    return -E_BAD_PROC;
ffffffffc0204778:	5579                	li	a0,-2
    if (flag)
ffffffffc020477a:	140c1463          	bnez	s8,ffffffffc02048c2 <do_wait.part.0+0x1ba>
    }
    local_intr_restore(intr_flag);
    put_kstack(proc);
    kfree(proc);
    return 0;
}
ffffffffc020477e:	60e6                	ld	ra,88(sp)
ffffffffc0204780:	6446                	ld	s0,80(sp)
ffffffffc0204782:	64a6                	ld	s1,72(sp)
ffffffffc0204784:	6906                	ld	s2,64(sp)
ffffffffc0204786:	79e2                	ld	s3,56(sp)
ffffffffc0204788:	7a42                	ld	s4,48(sp)
ffffffffc020478a:	7aa2                	ld	s5,40(sp)
ffffffffc020478c:	7b02                	ld	s6,32(sp)
ffffffffc020478e:	6be2                	ld	s7,24(sp)
ffffffffc0204790:	6c42                	ld	s8,16(sp)
ffffffffc0204792:	6125                	addi	sp,sp,96
ffffffffc0204794:	8082                	ret
        intr_disable();
ffffffffc0204796:	9defc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc020479a:	4c05                	li	s8,1
    if (pid != 0)
ffffffffc020479c:	f4d5                	bnez	s1,ffffffffc0204748 <do_wait.part.0+0x40>
        proc = current->cptr;
ffffffffc020479e:	00093683          	ld	a3,0(s2)
ffffffffc02047a2:	7ae0                	ld	s0,240(a3)
        for (; proc != NULL; proc = proc->optr)
ffffffffc02047a4:	d871                	beqz	s0,ffffffffc0204778 <do_wait.part.0+0x70>
            if (proc->state == PROC_ZOMBIE)
ffffffffc02047a6:	470d                	li	a4,3
ffffffffc02047a8:	a021                	j	ffffffffc02047b0 <do_wait.part.0+0xa8>
        for (; proc != NULL; proc = proc->optr)
ffffffffc02047aa:	10043403          	ld	s0,256(s0)
ffffffffc02047ae:	c469                	beqz	s0,ffffffffc0204878 <do_wait.part.0+0x170>
            if (proc->state == PROC_ZOMBIE)
ffffffffc02047b0:	401c                	lw	a5,0(s0)
ffffffffc02047b2:	fee79ce3          	bne	a5,a4,ffffffffc02047aa <do_wait.part.0+0xa2>
    if (flag)
ffffffffc02047b6:	0e0c1663          	bnez	s8,ffffffffc02048a2 <do_wait.part.0+0x19a>
    if (proc == idleproc || proc == initproc)
ffffffffc02047ba:	000a6797          	auipc	a5,0xa6
ffffffffc02047be:	02e7b783          	ld	a5,46(a5) # ffffffffc02aa7e8 <idleproc>
ffffffffc02047c2:	12878163          	beq	a5,s0,ffffffffc02048e4 <do_wait.part.0+0x1dc>
ffffffffc02047c6:	000a6797          	auipc	a5,0xa6
ffffffffc02047ca:	02a7b783          	ld	a5,42(a5) # ffffffffc02aa7f0 <initproc>
ffffffffc02047ce:	10f40b63          	beq	s0,a5,ffffffffc02048e4 <do_wait.part.0+0x1dc>
    if (code_store != NULL)
ffffffffc02047d2:	000a8663          	beqz	s5,ffffffffc02047de <do_wait.part.0+0xd6>
        *code_store = proc->exit_code;
ffffffffc02047d6:	0e842783          	lw	a5,232(s0)
ffffffffc02047da:	00faa023          	sw	a5,0(s5)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02047de:	100027f3          	csrr	a5,sstatus
ffffffffc02047e2:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02047e4:	4581                	li	a1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02047e6:	e7f9                	bnez	a5,ffffffffc02048b4 <do_wait.part.0+0x1ac>
    __list_del(listelm->prev, listelm->next);
ffffffffc02047e8:	6c70                	ld	a2,216(s0)
ffffffffc02047ea:	7074                	ld	a3,224(s0)
    if (proc->optr != NULL)
ffffffffc02047ec:	10043703          	ld	a4,256(s0)
        proc->optr->yptr = proc->yptr;
ffffffffc02047f0:	7c7c                	ld	a5,248(s0)
    prev->next = next;
ffffffffc02047f2:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc02047f4:	e290                	sd	a2,0(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc02047f6:	6470                	ld	a2,200(s0)
ffffffffc02047f8:	6874                	ld	a3,208(s0)
    prev->next = next;
ffffffffc02047fa:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc02047fc:	e290                	sd	a2,0(a3)
    if (proc->optr != NULL)
ffffffffc02047fe:	c319                	beqz	a4,ffffffffc0204804 <do_wait.part.0+0xfc>
        proc->optr->yptr = proc->yptr;
ffffffffc0204800:	ff7c                	sd	a5,248(a4)
    if (proc->yptr != NULL)
ffffffffc0204802:	7c7c                	ld	a5,248(s0)
ffffffffc0204804:	c7cd                	beqz	a5,ffffffffc02048ae <do_wait.part.0+0x1a6>
        proc->yptr->optr = proc->optr;
ffffffffc0204806:	10e7b023          	sd	a4,256(a5)
    nr_process--;
ffffffffc020480a:	000a6717          	auipc	a4,0xa6
ffffffffc020480e:	fee70713          	addi	a4,a4,-18 # ffffffffc02aa7f8 <nr_process>
ffffffffc0204812:	431c                	lw	a5,0(a4)
ffffffffc0204814:	37fd                	addiw	a5,a5,-1
ffffffffc0204816:	c31c                	sw	a5,0(a4)
    if (flag)
ffffffffc0204818:	e9c1                	bnez	a1,ffffffffc02048a8 <do_wait.part.0+0x1a0>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc020481a:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc020481c:	c02007b7          	lui	a5,0xc0200
ffffffffc0204820:	0af6e663          	bltu	a3,a5,ffffffffc02048cc <do_wait.part.0+0x1c4>
ffffffffc0204824:	000a6797          	auipc	a5,0xa6
ffffffffc0204828:	fb47b783          	ld	a5,-76(a5) # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc020482c:	8e9d                	sub	a3,a3,a5
    if (PPN(pa) >= npage)
ffffffffc020482e:	82b1                	srli	a3,a3,0xc
ffffffffc0204830:	000a6797          	auipc	a5,0xa6
ffffffffc0204834:	f887b783          	ld	a5,-120(a5) # ffffffffc02aa7b8 <npage>
ffffffffc0204838:	0cf6f263          	bgeu	a3,a5,ffffffffc02048fc <do_wait.part.0+0x1f4>
    return &pages[PPN(pa) - nbase];
ffffffffc020483c:	00003517          	auipc	a0,0x3
ffffffffc0204840:	da453503          	ld	a0,-604(a0) # ffffffffc02075e0 <nbase>
ffffffffc0204844:	8e89                	sub	a3,a3,a0
ffffffffc0204846:	069a                	slli	a3,a3,0x6
ffffffffc0204848:	000a6517          	auipc	a0,0xa6
ffffffffc020484c:	f7853503          	ld	a0,-136(a0) # ffffffffc02aa7c0 <pages>
ffffffffc0204850:	9536                	add	a0,a0,a3
ffffffffc0204852:	4589                	li	a1,2
ffffffffc0204854:	d28fd0ef          	jal	ra,ffffffffc0201d7c <free_pages>
    kfree(proc);
ffffffffc0204858:	8522                	mv	a0,s0
ffffffffc020485a:	bb6fd0ef          	jal	ra,ffffffffc0201c10 <kfree>
    return 0;
ffffffffc020485e:	4501                	li	a0,0
ffffffffc0204860:	bf39                	j	ffffffffc020477e <do_wait.part.0+0x76>
        if (proc != NULL && proc->parent == current)
ffffffffc0204862:	00093683          	ld	a3,0(s2)
ffffffffc0204866:	f4843783          	ld	a5,-184(s0)
ffffffffc020486a:	f0d797e3          	bne	a5,a3,ffffffffc0204778 <do_wait.part.0+0x70>
            if (proc->state == PROC_ZOMBIE)
ffffffffc020486e:	f2842703          	lw	a4,-216(s0)
ffffffffc0204872:	478d                	li	a5,3
ffffffffc0204874:	04f70463          	beq	a4,a5,ffffffffc02048bc <do_wait.part.0+0x1b4>
        current->state = PROC_SLEEPING;
ffffffffc0204878:	4785                	li	a5,1
ffffffffc020487a:	c29c                	sw	a5,0(a3)
        current->wait_state = WT_CHILD;
ffffffffc020487c:	0f36a623          	sw	s3,236(a3)
        schedule();
ffffffffc0204880:	0bb000ef          	jal	ra,ffffffffc020513a <schedule>
ffffffffc0204884:	000c1c63          	bnez	s8,ffffffffc020489c <do_wait.part.0+0x194>
        if (current->flags & PF_EXITING)
ffffffffc0204888:	00093783          	ld	a5,0(s2)
ffffffffc020488c:	0b07a783          	lw	a5,176(a5)
ffffffffc0204890:	8b85                	andi	a5,a5,1
ffffffffc0204892:	ea0785e3          	beqz	a5,ffffffffc020473c <do_wait.part.0+0x34>
            do_exit(-E_KILLED);
ffffffffc0204896:	555d                	li	a0,-9
ffffffffc0204898:	d13ff0ef          	jal	ra,ffffffffc02045aa <do_exit>
        intr_enable();
ffffffffc020489c:	8d2fc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02048a0:	b7e5                	j	ffffffffc0204888 <do_wait.part.0+0x180>
ffffffffc02048a2:	8ccfc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02048a6:	bf11                	j	ffffffffc02047ba <do_wait.part.0+0xb2>
ffffffffc02048a8:	8c6fc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02048ac:	b7bd                	j	ffffffffc020481a <do_wait.part.0+0x112>
        proc->parent->cptr = proc->optr;
ffffffffc02048ae:	701c                	ld	a5,32(s0)
ffffffffc02048b0:	fbf8                	sd	a4,240(a5)
ffffffffc02048b2:	bfa1                	j	ffffffffc020480a <do_wait.part.0+0x102>
        intr_disable();
ffffffffc02048b4:	8c0fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02048b8:	4585                	li	a1,1
ffffffffc02048ba:	b73d                	j	ffffffffc02047e8 <do_wait.part.0+0xe0>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc02048bc:	f2840413          	addi	s0,s0,-216
ffffffffc02048c0:	bddd                	j	ffffffffc02047b6 <do_wait.part.0+0xae>
ffffffffc02048c2:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc02048c4:	8aafc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02048c8:	6522                	ld	a0,8(sp)
ffffffffc02048ca:	bd55                	j	ffffffffc020477e <do_wait.part.0+0x76>
    return pa2page(PADDR(kva));
ffffffffc02048cc:	00002617          	auipc	a2,0x2
ffffffffc02048d0:	cbc60613          	addi	a2,a2,-836 # ffffffffc0206588 <default_pmm_manager+0xe0>
ffffffffc02048d4:	07700593          	li	a1,119
ffffffffc02048d8:	00002517          	auipc	a0,0x2
ffffffffc02048dc:	c3050513          	addi	a0,a0,-976 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc02048e0:	b6ffb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("wait idleproc or initproc.\n");
ffffffffc02048e4:	00002617          	auipc	a2,0x2
ffffffffc02048e8:	78460613          	addi	a2,a2,1924 # ffffffffc0207068 <default_pmm_manager+0xbc0>
ffffffffc02048ec:	39800593          	li	a1,920
ffffffffc02048f0:	00002517          	auipc	a0,0x2
ffffffffc02048f4:	67050513          	addi	a0,a0,1648 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc02048f8:	b57fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc02048fc:	00002617          	auipc	a2,0x2
ffffffffc0204900:	cb460613          	addi	a2,a2,-844 # ffffffffc02065b0 <default_pmm_manager+0x108>
ffffffffc0204904:	06900593          	li	a1,105
ffffffffc0204908:	00002517          	auipc	a0,0x2
ffffffffc020490c:	c0050513          	addi	a0,a0,-1024 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0204910:	b3ffb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204914 <init_main>:

// init_main - 启动用户进程，并在其退出后完成启动阶段收尾。
static int
init_main(void *arg)
{
ffffffffc0204914:	1141                	addi	sp,sp,-16
    int pid;
    if ((pid = kernel_thread(user_main, NULL, 0)) <= 0)
ffffffffc0204916:	4601                	li	a2,0
ffffffffc0204918:	4581                	li	a1,0
ffffffffc020491a:	00000517          	auipc	a0,0x0
ffffffffc020491e:	60050513          	addi	a0,a0,1536 # ffffffffc0204f1a <user_main>
{
ffffffffc0204922:	e406                	sd	ra,8(sp)
    if ((pid = kernel_thread(user_main, NULL, 0)) <= 0)
ffffffffc0204924:	acfff0ef          	jal	ra,ffffffffc02043f2 <kernel_thread>
ffffffffc0204928:	00a04563          	bgtz	a0,ffffffffc0204932 <init_main+0x1e>
ffffffffc020492c:	a03d                	j	ffffffffc020495a <init_main+0x46>
        panic("create user_main failed.\n");
    }

    while (do_wait(0, NULL) == 0)
    {
        schedule();
ffffffffc020492e:	00d000ef          	jal	ra,ffffffffc020513a <schedule>
    if (code_store != NULL)
ffffffffc0204932:	4581                	li	a1,0
ffffffffc0204934:	4501                	li	a0,0
ffffffffc0204936:	dd3ff0ef          	jal	ra,ffffffffc0204708 <do_wait.part.0>
    while (do_wait(0, NULL) == 0)
ffffffffc020493a:	d975                	beqz	a0,ffffffffc020492e <init_main+0x1a>
    }

    cprintf("all user-mode processes have quit.\n");
ffffffffc020493c:	00002517          	auipc	a0,0x2
ffffffffc0204940:	76c50513          	addi	a0,a0,1900 # ffffffffc02070a8 <default_pmm_manager+0xc00>
ffffffffc0204944:	851fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    // 输出初始化阶段的内存检查结果。
    cprintf("init check memory pass.\n");
ffffffffc0204948:	00002517          	auipc	a0,0x2
ffffffffc020494c:	78850513          	addi	a0,a0,1928 # ffffffffc02070d0 <default_pmm_manager+0xc28>
ffffffffc0204950:	845fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    // initproc 需持续运行，以便接管并回收后续出现的孤儿进程。
    for (;;)
    {
        schedule();
ffffffffc0204954:	7e6000ef          	jal	ra,ffffffffc020513a <schedule>
    for (;;)
ffffffffc0204958:	bff5                	j	ffffffffc0204954 <init_main+0x40>
        panic("create user_main failed.\n");
ffffffffc020495a:	00002617          	auipc	a2,0x2
ffffffffc020495e:	72e60613          	addi	a2,a2,1838 # ffffffffc0207088 <default_pmm_manager+0xbe0>
ffffffffc0204962:	3b000593          	li	a1,944
ffffffffc0204966:	00002517          	auipc	a0,0x2
ffffffffc020496a:	5fa50513          	addi	a0,a0,1530 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc020496e:	ae1fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204972 <do_yield>:
    current->need_resched = 1;
ffffffffc0204972:	000a6797          	auipc	a5,0xa6
ffffffffc0204976:	e6e7b783          	ld	a5,-402(a5) # ffffffffc02aa7e0 <current>
ffffffffc020497a:	4705                	li	a4,1
ffffffffc020497c:	ef98                	sd	a4,24(a5)
}
ffffffffc020497e:	4501                	li	a0,0
ffffffffc0204980:	8082                	ret

ffffffffc0204982 <do_kill>:
{
ffffffffc0204982:	7179                	addi	sp,sp,-48
ffffffffc0204984:	f022                	sd	s0,32(sp)
ffffffffc0204986:	f406                	sd	ra,40(sp)
ffffffffc0204988:	ec26                	sd	s1,24(sp)
ffffffffc020498a:	e84a                	sd	s2,16(sp)
ffffffffc020498c:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020498e:	100027f3          	csrr	a5,sstatus
ffffffffc0204992:	8b89                	andi	a5,a5,2
    if (0 < pid && pid < MAX_PID)
ffffffffc0204994:	2501                	sext.w	a0,a0
ffffffffc0204996:	fff4049b          	addiw	s1,s0,-1
ffffffffc020499a:	ebc9                	bnez	a5,ffffffffc0204a2c <do_kill+0xaa>
ffffffffc020499c:	6789                	lui	a5,0x2
ffffffffc020499e:	17f9                	addi	a5,a5,-2
    return 0;
ffffffffc02049a0:	4901                	li	s2,0
ffffffffc02049a2:	0697ed63          	bltu	a5,s1,ffffffffc0204a1c <do_kill+0x9a>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc02049a6:	45a9                	li	a1,10
ffffffffc02049a8:	0cd000ef          	jal	ra,ffffffffc0205274 <hash32>
ffffffffc02049ac:	02051793          	slli	a5,a0,0x20
ffffffffc02049b0:	01c7d513          	srli	a0,a5,0x1c
ffffffffc02049b4:	000a2797          	auipc	a5,0xa2
ffffffffc02049b8:	db478793          	addi	a5,a5,-588 # ffffffffc02a6768 <hash_list>
ffffffffc02049bc:	953e                	add	a0,a0,a5
ffffffffc02049be:	87aa                	mv	a5,a0
        while ((le = list_next(le)) != list)
ffffffffc02049c0:	a029                	j	ffffffffc02049ca <do_kill+0x48>
            if (proc->pid == pid)
ffffffffc02049c2:	f2c7a703          	lw	a4,-212(a5)
ffffffffc02049c6:	02870163          	beq	a4,s0,ffffffffc02049e8 <do_kill+0x66>
    return listelm->next;
ffffffffc02049ca:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc02049cc:	fef51be3          	bne	a0,a5,ffffffffc02049c2 <do_kill+0x40>
    int ret = -E_INVAL;
ffffffffc02049d0:	5475                	li	s0,-3
    if (flag)
ffffffffc02049d2:	00090463          	beqz	s2,ffffffffc02049da <do_kill+0x58>
        intr_enable();
ffffffffc02049d6:	f99fb0ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc02049da:	70a2                	ld	ra,40(sp)
ffffffffc02049dc:	8522                	mv	a0,s0
ffffffffc02049de:	7402                	ld	s0,32(sp)
ffffffffc02049e0:	64e2                	ld	s1,24(sp)
ffffffffc02049e2:	6942                	ld	s2,16(sp)
ffffffffc02049e4:	6145                	addi	sp,sp,48
ffffffffc02049e6:	8082                	ret
        if (!(proc->flags & PF_EXITING))
ffffffffc02049e8:	fd87a703          	lw	a4,-40(a5)
        ret = -E_KILLED;
ffffffffc02049ec:	545d                	li	s0,-9
        if (!(proc->flags & PF_EXITING))
ffffffffc02049ee:	00177693          	andi	a3,a4,1
ffffffffc02049f2:	f2e5                	bnez	a3,ffffffffc02049d2 <do_kill+0x50>
            if (proc->state == PROC_SLEEPING &&
ffffffffc02049f4:	f287a683          	lw	a3,-216(a5)
            proc->flags |= PF_EXITING;
ffffffffc02049f8:	00176713          	ori	a4,a4,1
ffffffffc02049fc:	fce7ac23          	sw	a4,-40(a5)
            if (proc->state == PROC_SLEEPING &&
ffffffffc0204a00:	4705                	li	a4,1
            ret = 0;
ffffffffc0204a02:	4401                	li	s0,0
            if (proc->state == PROC_SLEEPING &&
ffffffffc0204a04:	fce697e3          	bne	a3,a4,ffffffffc02049d2 <do_kill+0x50>
ffffffffc0204a08:	4bd8                	lw	a4,20(a5)
ffffffffc0204a0a:	fc0754e3          	bgez	a4,ffffffffc02049d2 <do_kill+0x50>
                wakeup_proc(proc);
ffffffffc0204a0e:	f2878513          	addi	a0,a5,-216
ffffffffc0204a12:	6a8000ef          	jal	ra,ffffffffc02050ba <wakeup_proc>
    if (flag)
ffffffffc0204a16:	fc0910e3          	bnez	s2,ffffffffc02049d6 <do_kill+0x54>
ffffffffc0204a1a:	b7c1                	j	ffffffffc02049da <do_kill+0x58>
    int ret = -E_INVAL;
ffffffffc0204a1c:	5475                	li	s0,-3
}
ffffffffc0204a1e:	70a2                	ld	ra,40(sp)
ffffffffc0204a20:	8522                	mv	a0,s0
ffffffffc0204a22:	7402                	ld	s0,32(sp)
ffffffffc0204a24:	64e2                	ld	s1,24(sp)
ffffffffc0204a26:	6942                	ld	s2,16(sp)
ffffffffc0204a28:	6145                	addi	sp,sp,48
ffffffffc0204a2a:	8082                	ret
ffffffffc0204a2c:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0204a2e:	f47fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    if (0 < pid && pid < MAX_PID)
ffffffffc0204a32:	6789                	lui	a5,0x2
ffffffffc0204a34:	17f9                	addi	a5,a5,-2
ffffffffc0204a36:	0097e563          	bltu	a5,s1,ffffffffc0204a40 <do_kill+0xbe>
        return 1;
ffffffffc0204a3a:	6522                	ld	a0,8(sp)
ffffffffc0204a3c:	4905                	li	s2,1
ffffffffc0204a3e:	b7a5                	j	ffffffffc02049a6 <do_kill+0x24>
    int ret = -E_INVAL;
ffffffffc0204a40:	5475                	li	s0,-3
ffffffffc0204a42:	bf51                	j	ffffffffc02049d6 <do_kill+0x54>

ffffffffc0204a44 <do_execve>:
    struct mm_struct *mm = current->mm;
ffffffffc0204a44:	000a6797          	auipc	a5,0xa6
ffffffffc0204a48:	d9c78793          	addi	a5,a5,-612 # ffffffffc02aa7e0 <current>
ffffffffc0204a4c:	639c                	ld	a5,0(a5)
{
ffffffffc0204a4e:	7135                	addi	sp,sp,-160
ffffffffc0204a50:	e14a                	sd	s2,128(sp)
ffffffffc0204a52:	ed06                	sd	ra,152(sp)
ffffffffc0204a54:	e922                	sd	s0,144(sp)
ffffffffc0204a56:	e526                	sd	s1,136(sp)
ffffffffc0204a58:	fcce                	sd	s3,120(sp)
ffffffffc0204a5a:	f8d2                	sd	s4,112(sp)
ffffffffc0204a5c:	f4d6                	sd	s5,104(sp)
ffffffffc0204a5e:	f0da                	sd	s6,96(sp)
ffffffffc0204a60:	ecde                	sd	s7,88(sp)
ffffffffc0204a62:	e8e2                	sd	s8,80(sp)
ffffffffc0204a64:	e4e6                	sd	s9,72(sp)
ffffffffc0204a66:	e0ea                	sd	s10,64(sp)
ffffffffc0204a68:	fc6e                	sd	s11,56(sp)
ffffffffc0204a6a:	e432                	sd	a2,8(sp)
ffffffffc0204a6c:	e836                	sd	a3,16(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0204a6e:	0287b903          	ld	s2,40(a5)
    if (name == NULL || len == 0 || len > PROC_NAME_LEN ||
ffffffffc0204a72:	3a050d63          	beqz	a0,ffffffffc0204e2c <do_execve+0x3e8>
ffffffffc0204a76:	fff58793          	addi	a5,a1,-1
ffffffffc0204a7a:	4739                	li	a4,14
ffffffffc0204a7c:	84ae                	mv	s1,a1
ffffffffc0204a7e:	3af76763          	bltu	a4,a5,ffffffffc0204e2c <do_execve+0x3e8>
ffffffffc0204a82:	842a                	mv	s0,a0
        !user_mem_check(mm, (uintptr_t)name, len, 0))
ffffffffc0204a84:	862e                	mv	a2,a1
ffffffffc0204a86:	4681                	li	a3,0
ffffffffc0204a88:	85aa                	mv	a1,a0
ffffffffc0204a8a:	854a                	mv	a0,s2
ffffffffc0204a8c:	ba6ff0ef          	jal	ra,ffffffffc0203e32 <user_mem_check>
    if (name == NULL || len == 0 || len > PROC_NAME_LEN ||
ffffffffc0204a90:	38050e63          	beqz	a0,ffffffffc0204e2c <do_execve+0x3e8>
    memset(local_name, 0, sizeof(local_name));
ffffffffc0204a94:	4641                	li	a2,16
ffffffffc0204a96:	4581                	li	a1,0
ffffffffc0204a98:	1008                	addi	a0,sp,32
ffffffffc0204a9a:	481000ef          	jal	ra,ffffffffc020571a <memset>
    memcpy(local_name, name, len);
ffffffffc0204a9e:	8626                	mv	a2,s1
ffffffffc0204aa0:	85a2                	mv	a1,s0
ffffffffc0204aa2:	1008                	addi	a0,sp,32
ffffffffc0204aa4:	489000ef          	jal	ra,ffffffffc020572c <memcpy>
    if (mm != NULL)
ffffffffc0204aa8:	2e090463          	beqz	s2,ffffffffc0204d90 <do_execve+0x34c>
        write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc0204aac:	000a6797          	auipc	a5,0xa6
ffffffffc0204ab0:	cfc7b783          	ld	a5,-772(a5) # ffffffffc02aa7a8 <boot_pgdir_pa>
ffffffffc0204ab4:	577d                	li	a4,-1
ffffffffc0204ab6:	177e                	slli	a4,a4,0x3f
ffffffffc0204ab8:	83b1                	srli	a5,a5,0xc
ffffffffc0204aba:	8fd9                	or	a5,a5,a4
ffffffffc0204abc:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204ac0:	12000073          	sfence.vma
ffffffffc0204ac4:	03092783          	lw	a5,48(s2)
ffffffffc0204ac8:	fff7871b          	addiw	a4,a5,-1
ffffffffc0204acc:	02e92823          	sw	a4,48(s2)
        if (mm_count_dec(mm) == 0)
ffffffffc0204ad0:	2a070663          	beqz	a4,ffffffffc0204d7c <do_execve+0x338>
        current->mm = NULL;
ffffffffc0204ad4:	000a6797          	auipc	a5,0xa6
ffffffffc0204ad8:	d0c78793          	addi	a5,a5,-756 # ffffffffc02aa7e0 <current>
ffffffffc0204adc:	639c                	ld	a5,0(a5)
ffffffffc0204ade:	0207b423          	sd	zero,40(a5)
    if (binary == NULL || size < sizeof(struct elfhdr))
ffffffffc0204ae2:	66a2                	ld	a3,8(sp)
ffffffffc0204ae4:	34068263          	beqz	a3,ffffffffc0204e28 <do_execve+0x3e4>
ffffffffc0204ae8:	6642                	ld	a2,16(sp)
ffffffffc0204aea:	03f00793          	li	a5,63
ffffffffc0204aee:	32c7fd63          	bgeu	a5,a2,ffffffffc0204e28 <do_execve+0x3e4>
    if (elf->e_magic != ELF_MAGIC ||
ffffffffc0204af2:	4298                	lw	a4,0(a3)
ffffffffc0204af4:	464c47b7          	lui	a5,0x464c4
ffffffffc0204af8:	57f78793          	addi	a5,a5,1407 # 464c457f <_binary_obj___user_exit_out_size+0x464b944f>
ffffffffc0204afc:	32f71663          	bne	a4,a5,ffffffffc0204e28 <do_execve+0x3e4>
ffffffffc0204b00:	0366d703          	lhu	a4,54(a3)
ffffffffc0204b04:	03800793          	li	a5,56
ffffffffc0204b08:	32f71063          	bne	a4,a5,ffffffffc0204e28 <do_execve+0x3e4>
        elf->e_phoff > size ||
ffffffffc0204b0c:	729c                	ld	a5,32(a3)
        elf->e_phentsize != sizeof(struct proghdr) ||
ffffffffc0204b0e:	30f66d63          	bltu	a2,a5,ffffffffc0204e28 <do_execve+0x3e4>
        elf->e_phnum > (size - elf->e_phoff) / sizeof(struct proghdr) ||
ffffffffc0204b12:	40f607b3          	sub	a5,a2,a5
ffffffffc0204b16:	02e7d7b3          	divu	a5,a5,a4
ffffffffc0204b1a:	0386d703          	lhu	a4,56(a3)
        elf->e_phoff > size ||
ffffffffc0204b1e:	30e7e563          	bltu	a5,a4,ffffffffc0204e28 <do_execve+0x3e4>
        !USER_ACCESS(elf->e_entry, elf->e_entry + 1))
ffffffffc0204b22:	6e94                	ld	a3,24(a3)
ffffffffc0204b24:	ffe007b7          	lui	a5,0xffe00
        elf->e_phnum > (size - elf->e_phoff) / sizeof(struct proghdr) ||
ffffffffc0204b28:	7fe00737          	lui	a4,0x7fe00
        !USER_ACCESS(elf->e_entry, elf->e_entry + 1))
ffffffffc0204b2c:	97b6                	add	a5,a5,a3
        elf->e_phnum > (size - elf->e_phoff) / sizeof(struct proghdr) ||
ffffffffc0204b2e:	2ee7fd63          	bgeu	a5,a4,ffffffffc0204e28 <do_execve+0x3e4>
    if ((mm = mm_create()) == NULL)
ffffffffc0204b32:	c8bfe0ef          	jal	ra,ffffffffc02037bc <mm_create>
ffffffffc0204b36:	842a                	mv	s0,a0
ffffffffc0204b38:	3c050363          	beqz	a0,ffffffffc0204efe <do_execve+0x4ba>
    if ((page = alloc_page()) == NULL)
ffffffffc0204b3c:	4505                	li	a0,1
ffffffffc0204b3e:	a00fd0ef          	jal	ra,ffffffffc0201d3e <alloc_pages>
ffffffffc0204b42:	3a050c63          	beqz	a0,ffffffffc0204efa <do_execve+0x4b6>
    return page - pages + nbase;
ffffffffc0204b46:	000a6b17          	auipc	s6,0xa6
ffffffffc0204b4a:	c7ab0b13          	addi	s6,s6,-902 # ffffffffc02aa7c0 <pages>
ffffffffc0204b4e:	000b3683          	ld	a3,0(s6)
ffffffffc0204b52:	00003a17          	auipc	s4,0x3
ffffffffc0204b56:	a8ea3a03          	ld	s4,-1394(s4) # ffffffffc02075e0 <nbase>
    return KADDR(page2pa(page));
ffffffffc0204b5a:	000a6a97          	auipc	s5,0xa6
ffffffffc0204b5e:	c5ea8a93          	addi	s5,s5,-930 # ffffffffc02aa7b8 <npage>
    return page - pages + nbase;
ffffffffc0204b62:	40d506b3          	sub	a3,a0,a3
ffffffffc0204b66:	8699                	srai	a3,a3,0x6
ffffffffc0204b68:	96d2                	add	a3,a3,s4
    return KADDR(page2pa(page));
ffffffffc0204b6a:	000ab703          	ld	a4,0(s5)
ffffffffc0204b6e:	00c69793          	slli	a5,a3,0xc
ffffffffc0204b72:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0204b74:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204b76:	34e7f663          	bgeu	a5,a4,ffffffffc0204ec2 <do_execve+0x47e>
ffffffffc0204b7a:	000a6997          	auipc	s3,0xa6
ffffffffc0204b7e:	c5e98993          	addi	s3,s3,-930 # ffffffffc02aa7d8 <va_pa_offset>
ffffffffc0204b82:	0009b483          	ld	s1,0(s3)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0204b86:	6605                	lui	a2,0x1
ffffffffc0204b88:	000a6597          	auipc	a1,0xa6
ffffffffc0204b8c:	c285b583          	ld	a1,-984(a1) # ffffffffc02aa7b0 <boot_pgdir_va>
ffffffffc0204b90:	94b6                	add	s1,s1,a3
ffffffffc0204b92:	8526                	mv	a0,s1
ffffffffc0204b94:	399000ef          	jal	ra,ffffffffc020572c <memcpy>
    for (int i = 0; i < elf->e_phnum; i++, ph++)
ffffffffc0204b98:	66a2                	ld	a3,8(sp)
ffffffffc0204b9a:	e002                	sd	zero,0(sp)
ffffffffc0204b9c:	0386d783          	lhu	a5,56(a3)
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
ffffffffc0204ba0:	0206b903          	ld	s2,32(a3)
    mm->pgdir = pgdir;
ffffffffc0204ba4:	ec04                	sd	s1,24(s0)
    for (int i = 0; i < elf->e_phnum; i++, ph++)
ffffffffc0204ba6:	873e                	mv	a4,a5
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
ffffffffc0204ba8:	9936                	add	s2,s2,a3
    for (int i = 0; i < elf->e_phnum; i++, ph++)
ffffffffc0204baa:	20078763          	beqz	a5,ffffffffc0204db8 <do_execve+0x374>
ffffffffc0204bae:	5bfd                	li	s7,-1
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc0204bb0:	6485                	lui	s1,0x1
ffffffffc0204bb2:	00cbdb93          	srli	s7,s7,0xc
ffffffffc0204bb6:	a819                	j	ffffffffc0204bcc <do_execve+0x188>
    for (int i = 0; i < elf->e_phnum; i++, ph++)
ffffffffc0204bb8:	6782                	ld	a5,0(sp)
ffffffffc0204bba:	03890913          	addi	s2,s2,56
ffffffffc0204bbe:	0017869b          	addiw	a3,a5,1
ffffffffc0204bc2:	e036                	sd	a3,0(sp)
ffffffffc0204bc4:	0007079b          	sext.w	a5,a4
ffffffffc0204bc8:	1ef6d863          	bge	a3,a5,ffffffffc0204db8 <do_execve+0x374>
        if (ph->p_type != ELF_PT_LOAD)
ffffffffc0204bcc:	00092783          	lw	a5,0(s2)
ffffffffc0204bd0:	4685                	li	a3,1
ffffffffc0204bd2:	fed793e3          	bne	a5,a3,ffffffffc0204bb8 <do_execve+0x174>
        if (ph->p_filesz > ph->p_memsz || ph->p_offset > size ||
ffffffffc0204bd6:	02093703          	ld	a4,32(s2)
ffffffffc0204bda:	02893603          	ld	a2,40(s2)
ffffffffc0204bde:	16e66663          	bltu	a2,a4,ffffffffc0204d4a <do_execve+0x306>
ffffffffc0204be2:	00893783          	ld	a5,8(s2)
ffffffffc0204be6:	66c2                	ld	a3,16(sp)
ffffffffc0204be8:	16f6e163          	bltu	a3,a5,ffffffffc0204d4a <do_execve+0x306>
            ph->p_filesz > size - ph->p_offset || ph->p_memsz == 0 ||
ffffffffc0204bec:	40f687b3          	sub	a5,a3,a5
        if (ph->p_filesz > ph->p_memsz || ph->p_offset > size ||
ffffffffc0204bf0:	14e7ed63          	bltu	a5,a4,ffffffffc0204d4a <do_execve+0x306>
            ph->p_filesz > size - ph->p_offset || ph->p_memsz == 0 ||
ffffffffc0204bf4:	14060b63          	beqz	a2,ffffffffc0204d4a <do_execve+0x306>
            ph->p_va > USERTOP || ph->p_memsz > USERTOP - ph->p_va ||
ffffffffc0204bf8:	01093583          	ld	a1,16(s2)
ffffffffc0204bfc:	4785                	li	a5,1
ffffffffc0204bfe:	01f79713          	slli	a4,a5,0x1f
ffffffffc0204c02:	40b707b3          	sub	a5,a4,a1
ffffffffc0204c06:	14c7e263          	bltu	a5,a2,ffffffffc0204d4a <do_execve+0x306>
ffffffffc0204c0a:	ffe007b7          	lui	a5,0xffe00
ffffffffc0204c0e:	97ae                	add	a5,a5,a1
ffffffffc0204c10:	7fe006b7          	lui	a3,0x7fe00
ffffffffc0204c14:	12f6eb63          	bltu	a3,a5,ffffffffc0204d4a <do_execve+0x306>
            !USER_ACCESS(ph->p_va, ph->p_va + ph->p_memsz))
ffffffffc0204c18:	00b607b3          	add	a5,a2,a1
ffffffffc0204c1c:	12f5f763          	bgeu	a1,a5,ffffffffc0204d4a <do_execve+0x306>
ffffffffc0204c20:	12f76563          	bltu	a4,a5,ffffffffc0204d4a <do_execve+0x306>
        if (ph->p_flags & ELF_PF_X)
ffffffffc0204c24:	00492783          	lw	a5,4(s2)
ffffffffc0204c28:	0017f693          	andi	a3,a5,1
        if (ph->p_flags & ELF_PF_W)
ffffffffc0204c2c:	0027f713          	andi	a4,a5,2
        if (ph->p_flags & ELF_PF_R)
ffffffffc0204c30:	8b91                	andi	a5,a5,4
        if (ph->p_flags & ELF_PF_X)
ffffffffc0204c32:	10068663          	beqz	a3,ffffffffc0204d3e <do_execve+0x2fa>
        if (ph->p_flags & ELF_PF_W)
ffffffffc0204c36:	12070763          	beqz	a4,ffffffffc0204d64 <do_execve+0x320>
            vm_flags |= VM_EXEC;
ffffffffc0204c3a:	4691                	li	a3,4
            vm_flags |= VM_READ;
ffffffffc0204c3c:	0036e693          	ori	a3,a3,3
        if ((ret = mm_map(mm, ph->p_va, ph->p_memsz, vm_flags, NULL)) != 0)
ffffffffc0204c40:	4701                	li	a4,0
ffffffffc0204c42:	8522                	mv	a0,s0
ffffffffc0204c44:	ec36                	sd	a3,24(sp)
ffffffffc0204c46:	d09fe0ef          	jal	ra,ffffffffc020394e <mm_map>
ffffffffc0204c4a:	66e2                	ld	a3,24(sp)
ffffffffc0204c4c:	8c2a                	mv	s8,a0
ffffffffc0204c4e:	0e051f63          	bnez	a0,ffffffffc0204d4c <do_execve+0x308>
        if (vm_flags & VM_WRITE) perm |= PTE_W;
ffffffffc0204c52:	4759                	li	a4,22
ffffffffc0204c54:	0026f793          	andi	a5,a3,2
ffffffffc0204c58:	8cba                	mv	s9,a4
ffffffffc0204c5a:	e399                	bnez	a5,ffffffffc0204c60 <do_execve+0x21c>
ffffffffc0204c5c:	47c9                	li	a5,18
ffffffffc0204c5e:	8cbe                	mv	s9,a5
        if (vm_flags & VM_EXEC) perm |= PTE_X;
ffffffffc0204c60:	8a91                	andi	a3,a3,4
ffffffffc0204c62:	c681                	beqz	a3,ffffffffc0204c6a <do_execve+0x226>
ffffffffc0204c64:	008ce793          	ori	a5,s9,8
ffffffffc0204c68:	8cbe                	mv	s9,a5
        uintptr_t seg_end = ph->p_va + ph->p_memsz;
ffffffffc0204c6a:	01093d03          	ld	s10,16(s2)
ffffffffc0204c6e:	02893c03          	ld	s8,40(s2)
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc0204c72:	77fd                	lui	a5,0xfffff
ffffffffc0204c74:	00fd7db3          	and	s11,s10,a5
        uintptr_t seg_end = ph->p_va + ph->p_memsz;
ffffffffc0204c78:	9c6a                	add	s8,s8,s10
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc0204c7a:	018de663          	bltu	s11,s8,ffffffffc0204c86 <do_execve+0x242>
ffffffffc0204c7e:	a889                	j	ffffffffc0204cd0 <do_execve+0x28c>
ffffffffc0204c80:	9da6                	add	s11,s11,s1
ffffffffc0204c82:	058df563          	bgeu	s11,s8,ffffffffc0204ccc <do_execve+0x288>
            if (get_page(mm->pgdir, va, NULL) == NULL)
ffffffffc0204c86:	6c08                	ld	a0,24(s0)
ffffffffc0204c88:	4601                	li	a2,0
ffffffffc0204c8a:	85ee                	mv	a1,s11
ffffffffc0204c8c:	b92fd0ef          	jal	ra,ffffffffc020201e <get_page>
ffffffffc0204c90:	f965                	bnez	a0,ffffffffc0204c80 <do_execve+0x23c>
                struct Page *page = pgdir_alloc_page(mm->pgdir, va, perm);
ffffffffc0204c92:	6c08                	ld	a0,24(s0)
ffffffffc0204c94:	8666                	mv	a2,s9
ffffffffc0204c96:	85ee                	mv	a1,s11
ffffffffc0204c98:	863fe0ef          	jal	ra,ffffffffc02034fa <pgdir_alloc_page>
                if (page == NULL)
ffffffffc0204c9c:	18050063          	beqz	a0,ffffffffc0204e1c <do_execve+0x3d8>
    return page - pages + nbase;
ffffffffc0204ca0:	000b3683          	ld	a3,0(s6)
    return KADDR(page2pa(page));
ffffffffc0204ca4:	000ab703          	ld	a4,0(s5)
    return page - pages + nbase;
ffffffffc0204ca8:	8d15                	sub	a0,a0,a3
ffffffffc0204caa:	8519                	srai	a0,a0,0x6
ffffffffc0204cac:	9552                	add	a0,a0,s4
    return KADDR(page2pa(page));
ffffffffc0204cae:	017576b3          	and	a3,a0,s7
    return page2ppn(page) << PGSHIFT;
ffffffffc0204cb2:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0204cb4:	20e6f663          	bgeu	a3,a4,ffffffffc0204ec0 <do_execve+0x47c>
ffffffffc0204cb8:	0009b703          	ld	a4,0(s3)
                memset(page2kva(page), 0, PGSIZE);
ffffffffc0204cbc:	6605                	lui	a2,0x1
ffffffffc0204cbe:	4581                	li	a1,0
ffffffffc0204cc0:	953a                	add	a0,a0,a4
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc0204cc2:	9da6                	add	s11,s11,s1
                memset(page2kva(page), 0, PGSIZE);
ffffffffc0204cc4:	257000ef          	jal	ra,ffffffffc020571a <memset>
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc0204cc8:	fb8defe3          	bltu	s11,s8,ffffffffc0204c86 <do_execve+0x242>
        uintptr_t dst = ph->p_va;
ffffffffc0204ccc:	01093d03          	ld	s10,16(s2)
        uintptr_t src = (uintptr_t)binary + ph->p_offset;
ffffffffc0204cd0:	00893c03          	ld	s8,8(s2)
ffffffffc0204cd4:	67a2                	ld	a5,8(sp)
        size_t left = ph->p_filesz;
ffffffffc0204cd6:	02093d83          	ld	s11,32(s2)
        uintptr_t src = (uintptr_t)binary + ph->p_offset;
ffffffffc0204cda:	9c3e                	add	s8,s8,a5
        while (left > 0)
ffffffffc0204cdc:	040d8e63          	beqz	s11,ffffffffc0204d38 <do_execve+0x2f4>
            struct Page *page = get_page(mm->pgdir, dst, NULL);
ffffffffc0204ce0:	6c08                	ld	a0,24(s0)
ffffffffc0204ce2:	4601                	li	a2,0
ffffffffc0204ce4:	85ea                	mv	a1,s10
ffffffffc0204ce6:	b38fd0ef          	jal	ra,ffffffffc020201e <get_page>
            assert(page != NULL);
ffffffffc0204cea:	1e050863          	beqz	a0,ffffffffc0204eda <do_execve+0x496>
            size_t off = dst % PGSIZE;
ffffffffc0204cee:	6785                	lui	a5,0x1
ffffffffc0204cf0:	17fd                	addi	a5,a5,-1
ffffffffc0204cf2:	00fd77b3          	and	a5,s10,a5
            size_t n = (PGSIZE - off) < left ? (PGSIZE - off) : left;
ffffffffc0204cf6:	40f48cb3          	sub	s9,s1,a5
ffffffffc0204cfa:	019df363          	bgeu	s11,s9,ffffffffc0204d00 <do_execve+0x2bc>
ffffffffc0204cfe:	8cee                	mv	s9,s11
    return page - pages + nbase;
ffffffffc0204d00:	000b3803          	ld	a6,0(s6)
    return KADDR(page2pa(page));
ffffffffc0204d04:	000ab583          	ld	a1,0(s5)
    return page - pages + nbase;
ffffffffc0204d08:	41050533          	sub	a0,a0,a6
ffffffffc0204d0c:	8519                	srai	a0,a0,0x6
ffffffffc0204d0e:	9552                	add	a0,a0,s4
    return KADDR(page2pa(page));
ffffffffc0204d10:	01757833          	and	a6,a0,s7
    return page2ppn(page) << PGSHIFT;
ffffffffc0204d14:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0204d16:	1ab87563          	bgeu	a6,a1,ffffffffc0204ec0 <do_execve+0x47c>
            memcpy((void *)((uintptr_t)page2kva(page) + off), (void *)src, n);
ffffffffc0204d1a:	0009b803          	ld	a6,0(s3)
ffffffffc0204d1e:	85e2                	mv	a1,s8
ffffffffc0204d20:	8666                	mv	a2,s9
ffffffffc0204d22:	97c2                	add	a5,a5,a6
ffffffffc0204d24:	953e                	add	a0,a0,a5
            left -= n;
ffffffffc0204d26:	419d8db3          	sub	s11,s11,s9
            memcpy((void *)((uintptr_t)page2kva(page) + off), (void *)src, n);
ffffffffc0204d2a:	203000ef          	jal	ra,ffffffffc020572c <memcpy>
            src += n;
ffffffffc0204d2e:	9c66                	add	s8,s8,s9
            dst += n;
ffffffffc0204d30:	9d66                	add	s10,s10,s9
        while (left > 0)
ffffffffc0204d32:	fa0d97e3          	bnez	s11,ffffffffc0204ce0 <do_execve+0x29c>
ffffffffc0204d36:	67a2                	ld	a5,8(sp)
ffffffffc0204d38:	0387d703          	lhu	a4,56(a5) # 1038 <_binary_obj___user_faultread_out_size-0x8b80>
ffffffffc0204d3c:	bdb5                	j	ffffffffc0204bb8 <do_execve+0x174>
        if (ph->p_flags & ELF_PF_W)
ffffffffc0204d3e:	ee071fe3          	bnez	a4,ffffffffc0204c3c <do_execve+0x1f8>
        if (ph->p_flags & ELF_PF_R)
ffffffffc0204d42:	c781                	beqz	a5,ffffffffc0204d4a <do_execve+0x306>
            vm_flags |= VM_READ;
ffffffffc0204d44:	00176693          	ori	a3,a4,1
        if ((ret = mm_map(mm, ph->p_va, ph->p_memsz, vm_flags, NULL)) != 0)
ffffffffc0204d48:	bde5                	j	ffffffffc0204c40 <do_execve+0x1fc>
            ret = -E_INVAL_ELF;
ffffffffc0204d4a:	5c61                	li	s8,-8
    exit_mmap(mm);
ffffffffc0204d4c:	8522                	mv	a0,s0
ffffffffc0204d4e:	d4bfe0ef          	jal	ra,ffffffffc0203a98 <exit_mmap>
    put_pgdir(mm);
ffffffffc0204d52:	8522                	mv	a0,s0
ffffffffc0204d54:	9f2ff0ef          	jal	ra,ffffffffc0203f46 <put_pgdir>
    mm_destroy(mm);
ffffffffc0204d58:	8522                	mv	a0,s0
ffffffffc0204d5a:	ba3fe0ef          	jal	ra,ffffffffc02038fc <mm_destroy>
    do_exit(ret);
ffffffffc0204d5e:	8562                	mv	a0,s8
ffffffffc0204d60:	84bff0ef          	jal	ra,ffffffffc02045aa <do_exit>
        if (ph->p_flags & ELF_PF_R)
ffffffffc0204d64:	efd5                	bnez	a5,ffffffffc0204e20 <do_execve+0x3dc>
        if ((ret = mm_map(mm, ph->p_va, ph->p_memsz, vm_flags, NULL)) != 0)
ffffffffc0204d66:	4701                	li	a4,0
ffffffffc0204d68:	4691                	li	a3,4
ffffffffc0204d6a:	8522                	mv	a0,s0
ffffffffc0204d6c:	be3fe0ef          	jal	ra,ffffffffc020394e <mm_map>
ffffffffc0204d70:	8c2a                	mv	s8,a0
ffffffffc0204d72:	fd69                	bnez	a0,ffffffffc0204d4c <do_execve+0x308>
        uint32_t perm = PTE_U;
ffffffffc0204d74:	47c1                	li	a5,16
            vm_flags |= VM_EXEC;
ffffffffc0204d76:	4691                	li	a3,4
        uint32_t perm = PTE_U;
ffffffffc0204d78:	8cbe                	mv	s9,a5
ffffffffc0204d7a:	b5dd                	j	ffffffffc0204c60 <do_execve+0x21c>
            exit_mmap(mm);
ffffffffc0204d7c:	854a                	mv	a0,s2
ffffffffc0204d7e:	d1bfe0ef          	jal	ra,ffffffffc0203a98 <exit_mmap>
            put_pgdir(mm);
ffffffffc0204d82:	854a                	mv	a0,s2
ffffffffc0204d84:	9c2ff0ef          	jal	ra,ffffffffc0203f46 <put_pgdir>
            mm_destroy(mm);
ffffffffc0204d88:	854a                	mv	a0,s2
ffffffffc0204d8a:	b73fe0ef          	jal	ra,ffffffffc02038fc <mm_destroy>
ffffffffc0204d8e:	b399                	j	ffffffffc0204ad4 <do_execve+0x90>
    if (current->mm != NULL)
ffffffffc0204d90:	000a6797          	auipc	a5,0xa6
ffffffffc0204d94:	a5078793          	addi	a5,a5,-1456 # ffffffffc02aa7e0 <current>
ffffffffc0204d98:	639c                	ld	a5,0(a5)
ffffffffc0204d9a:	779c                	ld	a5,40(a5)
ffffffffc0204d9c:	d40783e3          	beqz	a5,ffffffffc0204ae2 <do_execve+0x9e>
        panic("load_icode: current->mm must be empty.\n");
ffffffffc0204da0:	00002617          	auipc	a2,0x2
ffffffffc0204da4:	35060613          	addi	a2,a2,848 # ffffffffc02070f0 <default_pmm_manager+0xc48>
ffffffffc0204da8:	27600593          	li	a1,630
ffffffffc0204dac:	00002517          	auipc	a0,0x2
ffffffffc0204db0:	1b450513          	addi	a0,a0,436 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc0204db4:	e9afb0ef          	jal	ra,ffffffffc020044e <__panic>
    if ((ret = mm_map(mm, ustack_top - USTACKSIZE, USTACKSIZE,
ffffffffc0204db8:	4701                	li	a4,0
ffffffffc0204dba:	46ad                	li	a3,11
ffffffffc0204dbc:	00100637          	lui	a2,0x100
ffffffffc0204dc0:	7ff005b7          	lui	a1,0x7ff00
ffffffffc0204dc4:	8522                	mv	a0,s0
ffffffffc0204dc6:	b89fe0ef          	jal	ra,ffffffffc020394e <mm_map>
ffffffffc0204dca:	8c2a                	mv	s8,a0
ffffffffc0204dcc:	f141                	bnez	a0,ffffffffc0204d4c <do_execve+0x308>
ffffffffc0204dce:	54fd                	li	s1,-1
    for (uintptr_t va = ustack_top - USTACKSIZE; va < ustack_top; va += PGSIZE)
ffffffffc0204dd0:	4905                	li	s2,1
ffffffffc0204dd2:	7ff00d37          	lui	s10,0x7ff00
ffffffffc0204dd6:	00c4dc93          	srli	s9,s1,0xc
ffffffffc0204dda:	01f91b93          	slli	s7,s2,0x1f
ffffffffc0204dde:	a80d                	j	ffffffffc0204e10 <do_execve+0x3cc>
    return page - pages + nbase;
ffffffffc0204de0:	000b3683          	ld	a3,0(s6)
    return KADDR(page2pa(page));
ffffffffc0204de4:	000ab783          	ld	a5,0(s5)
    return page - pages + nbase;
ffffffffc0204de8:	40d506b3          	sub	a3,a0,a3
ffffffffc0204dec:	8699                	srai	a3,a3,0x6
ffffffffc0204dee:	96d2                	add	a3,a3,s4
    return KADDR(page2pa(page));
ffffffffc0204df0:	0196f733          	and	a4,a3,s9
    return page2ppn(page) << PGSHIFT;
ffffffffc0204df4:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204df6:	0cf77663          	bgeu	a4,a5,ffffffffc0204ec2 <do_execve+0x47e>
ffffffffc0204dfa:	0009b503          	ld	a0,0(s3)
        memset(page2kva(page), 0, PGSIZE);
ffffffffc0204dfe:	6605                	lui	a2,0x1
ffffffffc0204e00:	4581                	li	a1,0
ffffffffc0204e02:	9536                	add	a0,a0,a3
ffffffffc0204e04:	117000ef          	jal	ra,ffffffffc020571a <memset>
    for (uintptr_t va = ustack_top - USTACKSIZE; va < ustack_top; va += PGSIZE)
ffffffffc0204e08:	6785                	lui	a5,0x1
ffffffffc0204e0a:	9d3e                	add	s10,s10,a5
ffffffffc0204e0c:	057d0163          	beq	s10,s7,ffffffffc0204e4e <do_execve+0x40a>
        struct Page *page = pgdir_alloc_page(mm->pgdir, va, PTE_U | PTE_R | PTE_W);
ffffffffc0204e10:	6c08                	ld	a0,24(s0)
ffffffffc0204e12:	4659                	li	a2,22
ffffffffc0204e14:	85ea                	mv	a1,s10
ffffffffc0204e16:	ee4fe0ef          	jal	ra,ffffffffc02034fa <pgdir_alloc_page>
        if (page == NULL)
ffffffffc0204e1a:	f179                	bnez	a0,ffffffffc0204de0 <do_execve+0x39c>
                    ret = -E_NO_MEM;
ffffffffc0204e1c:	5c71                	li	s8,-4
ffffffffc0204e1e:	b73d                	j	ffffffffc0204d4c <do_execve+0x308>
            vm_flags |= VM_EXEC;
ffffffffc0204e20:	4711                	li	a4,4
            vm_flags |= VM_READ;
ffffffffc0204e22:	00176693          	ori	a3,a4,1
        if ((ret = mm_map(mm, ph->p_va, ph->p_memsz, vm_flags, NULL)) != 0)
ffffffffc0204e26:	bd29                	j	ffffffffc0204c40 <do_execve+0x1fc>
        return -E_INVAL_ELF;
ffffffffc0204e28:	5c61                	li	s8,-8
ffffffffc0204e2a:	bf15                	j	ffffffffc0204d5e <do_execve+0x31a>
        return -E_INVAL;
ffffffffc0204e2c:	5c75                	li	s8,-3
}
ffffffffc0204e2e:	60ea                	ld	ra,152(sp)
ffffffffc0204e30:	644a                	ld	s0,144(sp)
ffffffffc0204e32:	64aa                	ld	s1,136(sp)
ffffffffc0204e34:	690a                	ld	s2,128(sp)
ffffffffc0204e36:	79e6                	ld	s3,120(sp)
ffffffffc0204e38:	7a46                	ld	s4,112(sp)
ffffffffc0204e3a:	7aa6                	ld	s5,104(sp)
ffffffffc0204e3c:	7b06                	ld	s6,96(sp)
ffffffffc0204e3e:	6be6                	ld	s7,88(sp)
ffffffffc0204e40:	6ca6                	ld	s9,72(sp)
ffffffffc0204e42:	6d06                	ld	s10,64(sp)
ffffffffc0204e44:	7de2                	ld	s11,56(sp)
ffffffffc0204e46:	8562                	mv	a0,s8
ffffffffc0204e48:	6c46                	ld	s8,80(sp)
ffffffffc0204e4a:	610d                	addi	sp,sp,160
ffffffffc0204e4c:	8082                	ret
    current->mm = mm;
ffffffffc0204e4e:	000a6797          	auipc	a5,0xa6
ffffffffc0204e52:	99278793          	addi	a5,a5,-1646 # ffffffffc02aa7e0 <current>
ffffffffc0204e56:	6398                	ld	a4,0(a5)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204e58:	6c14                	ld	a3,24(s0)
ffffffffc0204e5a:	c02007b7          	lui	a5,0xc0200
    current->mm = mm;
ffffffffc0204e5e:	f700                	sd	s0,40(a4)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204e60:	0af6e163          	bltu	a3,a5,ffffffffc0204f02 <do_execve+0x4be>
ffffffffc0204e64:	0009b783          	ld	a5,0(s3)
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc0204e68:	14fe                	slli	s1,s1,0x3f
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204e6a:	8e9d                	sub	a3,a3,a5
ffffffffc0204e6c:	f754                	sd	a3,168(a4)
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc0204e6e:	82b1                	srli	a3,a3,0xc
ffffffffc0204e70:	8ec5                	or	a3,a3,s1
    mm->mm_count = val;
ffffffffc0204e72:	03242823          	sw	s2,48(s0)
ffffffffc0204e76:	18069073          	csrw	satp,a3
    asm volatile("sfence.vma");
ffffffffc0204e7a:	12000073          	sfence.vma
    current->tf->gpr.sp = ustack_top;
ffffffffc0204e7e:	000a6797          	auipc	a5,0xa6
ffffffffc0204e82:	96278793          	addi	a5,a5,-1694 # ffffffffc02aa7e0 <current>
ffffffffc0204e86:	6380                	ld	s0,0(a5)
    current->tf->epc = elf->e_entry;
ffffffffc0204e88:	67a2                	ld	a5,8(sp)
    current->tf->gpr.sp = ustack_top;
ffffffffc0204e8a:	7058                	ld	a4,160(s0)
    current->tf->epc = elf->e_entry;
ffffffffc0204e8c:	6f9c                	ld	a5,24(a5)
    current->tf->gpr.sp = ustack_top;
ffffffffc0204e8e:	01a73823          	sd	s10,16(a4) # 7fe00010 <_binary_obj___user_exit_out_size+0x7fdf4ee0>
    current->tf->epc = elf->e_entry;
ffffffffc0204e92:	10f73423          	sd	a5,264(a4)
    current->tf->status = (read_csr(sstatus) & ~SSTATUS_SPP) | SSTATUS_SPIE;
ffffffffc0204e96:	100027f3          	csrr	a5,sstatus
ffffffffc0204e9a:	edf7f793          	andi	a5,a5,-289
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204e9e:	0b440413          	addi	s0,s0,180
    current->tf->status = (read_csr(sstatus) & ~SSTATUS_SPP) | SSTATUS_SPIE;
ffffffffc0204ea2:	0207e793          	ori	a5,a5,32
ffffffffc0204ea6:	10f73023          	sd	a5,256(a4)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204eaa:	4641                	li	a2,16
ffffffffc0204eac:	4581                	li	a1,0
ffffffffc0204eae:	8522                	mv	a0,s0
ffffffffc0204eb0:	06b000ef          	jal	ra,ffffffffc020571a <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204eb4:	463d                	li	a2,15
ffffffffc0204eb6:	100c                	addi	a1,sp,32
ffffffffc0204eb8:	8522                	mv	a0,s0
ffffffffc0204eba:	073000ef          	jal	ra,ffffffffc020572c <memcpy>
ffffffffc0204ebe:	bf85                	j	ffffffffc0204e2e <do_execve+0x3ea>
    return KADDR(page2pa(page));
ffffffffc0204ec0:	86aa                	mv	a3,a0
ffffffffc0204ec2:	00001617          	auipc	a2,0x1
ffffffffc0204ec6:	61e60613          	addi	a2,a2,1566 # ffffffffc02064e0 <default_pmm_manager+0x38>
ffffffffc0204eca:	07100593          	li	a1,113
ffffffffc0204ece:	00001517          	auipc	a0,0x1
ffffffffc0204ed2:	63a50513          	addi	a0,a0,1594 # ffffffffc0206508 <default_pmm_manager+0x60>
ffffffffc0204ed6:	d78fb0ef          	jal	ra,ffffffffc020044e <__panic>
            assert(page != NULL);
ffffffffc0204eda:	00002697          	auipc	a3,0x2
ffffffffc0204ede:	23e68693          	addi	a3,a3,574 # ffffffffc0207118 <default_pmm_manager+0xc70>
ffffffffc0204ee2:	00001617          	auipc	a2,0x1
ffffffffc0204ee6:	21660613          	addi	a2,a2,534 # ffffffffc02060f8 <commands+0x748>
ffffffffc0204eea:	2d600593          	li	a1,726
ffffffffc0204eee:	00002517          	auipc	a0,0x2
ffffffffc0204ef2:	07250513          	addi	a0,a0,114 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc0204ef6:	d58fb0ef          	jal	ra,ffffffffc020044e <__panic>
    int ret = -E_NO_MEM;
ffffffffc0204efa:	5c71                	li	s8,-4
ffffffffc0204efc:	bdb1                	j	ffffffffc0204d58 <do_execve+0x314>
ffffffffc0204efe:	5c71                	li	s8,-4
ffffffffc0204f00:	bdb9                	j	ffffffffc0204d5e <do_execve+0x31a>
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0204f02:	00001617          	auipc	a2,0x1
ffffffffc0204f06:	68660613          	addi	a2,a2,1670 # ffffffffc0206588 <default_pmm_manager+0xe0>
ffffffffc0204f0a:	2f400593          	li	a1,756
ffffffffc0204f0e:	00002517          	auipc	a0,0x2
ffffffffc0204f12:	05250513          	addi	a0,a0,82 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc0204f16:	d38fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204f1a <user_main>:
{
ffffffffc0204f1a:	1141                	addi	sp,sp,-16
ffffffffc0204f1c:	e022                	sd	s0,0(sp)
    KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc0204f1e:	000a6417          	auipc	s0,0xa6
ffffffffc0204f22:	8c240413          	addi	s0,s0,-1854 # ffffffffc02aa7e0 <current>
ffffffffc0204f26:	601c                	ld	a5,0(s0)
ffffffffc0204f28:	00002617          	auipc	a2,0x2
ffffffffc0204f2c:	20060613          	addi	a2,a2,512 # ffffffffc0207128 <default_pmm_manager+0xc80>
ffffffffc0204f30:	00002517          	auipc	a0,0x2
ffffffffc0204f34:	20050513          	addi	a0,a0,512 # ffffffffc0207130 <default_pmm_manager+0xc88>
ffffffffc0204f38:	43cc                	lw	a1,4(a5)
{
ffffffffc0204f3a:	e406                	sd	ra,8(sp)
    KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc0204f3c:	a58fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    int64_t ret = 0, len = strlen(name);
ffffffffc0204f40:	00002517          	auipc	a0,0x2
ffffffffc0204f44:	1e850513          	addi	a0,a0,488 # ffffffffc0207128 <default_pmm_manager+0xc80>
ffffffffc0204f48:	730000ef          	jal	ra,ffffffffc0205678 <strlen>
ffffffffc0204f4c:	85aa                	mv	a1,a0
    ret = do_execve(name, len, binary, size);
ffffffffc0204f4e:	3fe06697          	auipc	a3,0x3fe06
ffffffffc0204f52:	1e268693          	addi	a3,a3,482 # b130 <_binary_obj___user_exit_out_size>
ffffffffc0204f56:	00025617          	auipc	a2,0x25
ffffffffc0204f5a:	5ea60613          	addi	a2,a2,1514 # ffffffffc022a540 <_binary_obj___user_exit_out_start>
ffffffffc0204f5e:	00002517          	auipc	a0,0x2
ffffffffc0204f62:	1ca50513          	addi	a0,a0,458 # ffffffffc0207128 <default_pmm_manager+0xc80>
ffffffffc0204f66:	adfff0ef          	jal	ra,ffffffffc0204a44 <do_execve>
    if (ret < 0)
ffffffffc0204f6a:	00054763          	bltz	a0,ffffffffc0204f78 <user_main+0x5e>
        : "r"(current->tf)
ffffffffc0204f6e:	601c                	ld	a5,0(s0)
    asm volatile(
ffffffffc0204f70:	73dc                	ld	a5,160(a5)
ffffffffc0204f72:	813e                	mv	sp,a5
ffffffffc0204f74:	f39fb06f          	j	ffffffffc0200eac <__trapret>
    panic("user_main execve failed.\n");
ffffffffc0204f78:	00002617          	auipc	a2,0x2
ffffffffc0204f7c:	1e060613          	addi	a2,a2,480 # ffffffffc0207158 <default_pmm_manager+0xcb0>
ffffffffc0204f80:	35600593          	li	a1,854
ffffffffc0204f84:	00002517          	auipc	a0,0x2
ffffffffc0204f88:	fdc50513          	addi	a0,a0,-36 # ffffffffc0206f60 <default_pmm_manager+0xab8>
ffffffffc0204f8c:	cc2fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204f90 <do_wait>:
{
ffffffffc0204f90:	1101                	addi	sp,sp,-32
ffffffffc0204f92:	e822                	sd	s0,16(sp)
ffffffffc0204f94:	e426                	sd	s1,8(sp)
ffffffffc0204f96:	ec06                	sd	ra,24(sp)
ffffffffc0204f98:	842e                	mv	s0,a1
ffffffffc0204f9a:	84aa                	mv	s1,a0
    if (code_store != NULL)
ffffffffc0204f9c:	c999                	beqz	a1,ffffffffc0204fb2 <do_wait+0x22>
    struct mm_struct *mm = current->mm;
ffffffffc0204f9e:	000a6797          	auipc	a5,0xa6
ffffffffc0204fa2:	8427b783          	ld	a5,-1982(a5) # ffffffffc02aa7e0 <current>
        if (!user_mem_check(mm, (uintptr_t)code_store, sizeof(int), 1))
ffffffffc0204fa6:	7788                	ld	a0,40(a5)
ffffffffc0204fa8:	4685                	li	a3,1
ffffffffc0204faa:	4611                	li	a2,4
ffffffffc0204fac:	e87fe0ef          	jal	ra,ffffffffc0203e32 <user_mem_check>
ffffffffc0204fb0:	c909                	beqz	a0,ffffffffc0204fc2 <do_wait+0x32>
ffffffffc0204fb2:	85a2                	mv	a1,s0
}
ffffffffc0204fb4:	6442                	ld	s0,16(sp)
ffffffffc0204fb6:	60e2                	ld	ra,24(sp)
ffffffffc0204fb8:	8526                	mv	a0,s1
ffffffffc0204fba:	64a2                	ld	s1,8(sp)
ffffffffc0204fbc:	6105                	addi	sp,sp,32
ffffffffc0204fbe:	f4aff06f          	j	ffffffffc0204708 <do_wait.part.0>
ffffffffc0204fc2:	60e2                	ld	ra,24(sp)
ffffffffc0204fc4:	6442                	ld	s0,16(sp)
ffffffffc0204fc6:	64a2                	ld	s1,8(sp)
ffffffffc0204fc8:	5575                	li	a0,-3
ffffffffc0204fca:	6105                	addi	sp,sp,32
ffffffffc0204fcc:	8082                	ret

ffffffffc0204fce <proc_run>:
    }
}

// 进程调度与切换（Lab4 遗留代码，在 Lab5 中继续使用）。
void proc_run(struct proc_struct *proc)
{
ffffffffc0204fce:	7179                	addi	sp,sp,-48
ffffffffc0204fd0:	f026                	sd	s1,32(sp)
    if (proc == current)
ffffffffc0204fd2:	000a6497          	auipc	s1,0xa6
ffffffffc0204fd6:	80e48493          	addi	s1,s1,-2034 # ffffffffc02aa7e0 <current>
ffffffffc0204fda:	6094                	ld	a3,0(s1)
{
ffffffffc0204fdc:	f406                	sd	ra,40(sp)
ffffffffc0204fde:	ec4a                	sd	s2,24(sp)
    if (proc == current)
ffffffffc0204fe0:	02a68963          	beq	a3,a0,ffffffffc0205012 <proc_run+0x44>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204fe4:	100027f3          	csrr	a5,sstatus
ffffffffc0204fe8:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204fea:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204fec:	ef95                	bnez	a5,ffffffffc0205028 <proc_run+0x5a>

    struct proc_struct *prev = current;
    current = proc;

    uint64_t satp = ((uint64_t)SATP_MODE_SV39 << 60) |
                    (proc->pgdir >> RISCV_PGSHIFT);
ffffffffc0204fee:	755c                	ld	a5,168(a0)
    uint64_t satp = ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc0204ff0:	577d                	li	a4,-1
ffffffffc0204ff2:	177e                	slli	a4,a4,0x3f
                    (proc->pgdir >> RISCV_PGSHIFT);
ffffffffc0204ff4:	83b1                	srli	a5,a5,0xc
    current = proc;
ffffffffc0204ff6:	e088                	sd	a0,0(s1)
    uint64_t satp = ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc0204ff8:	8fd9                	or	a5,a5,a4
    write_csr(satp, satp);
ffffffffc0204ffa:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0204ffe:	12000073          	sfence.vma
    flush_tlb();
    switch_to(&prev->context, &proc->context);
ffffffffc0205002:	03050593          	addi	a1,a0,48
ffffffffc0205006:	03068513          	addi	a0,a3,48
ffffffffc020500a:	046000ef          	jal	ra,ffffffffc0205050 <switch_to>
    if (flag)
ffffffffc020500e:	00091763          	bnez	s2,ffffffffc020501c <proc_run+0x4e>

    local_intr_restore(intr_flag);
}
ffffffffc0205012:	70a2                	ld	ra,40(sp)
ffffffffc0205014:	7482                	ld	s1,32(sp)
ffffffffc0205016:	6962                	ld	s2,24(sp)
ffffffffc0205018:	6145                	addi	sp,sp,48
ffffffffc020501a:	8082                	ret
ffffffffc020501c:	70a2                	ld	ra,40(sp)
ffffffffc020501e:	7482                	ld	s1,32(sp)
ffffffffc0205020:	6962                	ld	s2,24(sp)
ffffffffc0205022:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc0205024:	94bfb06f          	j	ffffffffc020096e <intr_enable>
ffffffffc0205028:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020502a:	94bfb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    struct proc_struct *prev = current;
ffffffffc020502e:	6094                	ld	a3,0(s1)
        return 1;
ffffffffc0205030:	6522                	ld	a0,8(sp)
ffffffffc0205032:	4905                	li	s2,1
ffffffffc0205034:	bf6d                	j	ffffffffc0204fee <proc_run+0x20>

ffffffffc0205036 <cpu_idle>:

void cpu_idle(void)
{
ffffffffc0205036:	1141                	addi	sp,sp,-16
ffffffffc0205038:	e022                	sd	s0,0(sp)
ffffffffc020503a:	e406                	sd	ra,8(sp)
ffffffffc020503c:	000a5417          	auipc	s0,0xa5
ffffffffc0205040:	7a440413          	addi	s0,s0,1956 # ffffffffc02aa7e0 <current>
    for (;;)
    {
        if (current->need_resched)
ffffffffc0205044:	6018                	ld	a4,0(s0)
ffffffffc0205046:	6f1c                	ld	a5,24(a4)
ffffffffc0205048:	dffd                	beqz	a5,ffffffffc0205046 <cpu_idle+0x10>
        {
            schedule();
ffffffffc020504a:	0f0000ef          	jal	ra,ffffffffc020513a <schedule>
ffffffffc020504e:	bfdd                	j	ffffffffc0205044 <cpu_idle+0xe>

ffffffffc0205050 <switch_to>:
    .text
    .align 2
    .globl switch_to
    .type switch_to, @function
switch_to:
    sd ra, 0(a0)
ffffffffc0205050:	00153023          	sd	ra,0(a0)
    sd sp, 8(a0)
ffffffffc0205054:	00253423          	sd	sp,8(a0)
    sd s0, 16(a0)
ffffffffc0205058:	e900                	sd	s0,16(a0)
    sd s1, 24(a0)
ffffffffc020505a:	ed04                	sd	s1,24(a0)
    sd s2, 32(a0)
ffffffffc020505c:	03253023          	sd	s2,32(a0)
    sd s3, 40(a0)
ffffffffc0205060:	03353423          	sd	s3,40(a0)
    sd s4, 48(a0)
ffffffffc0205064:	03453823          	sd	s4,48(a0)
    sd s5, 56(a0)
ffffffffc0205068:	03553c23          	sd	s5,56(a0)
    sd s6, 64(a0)
ffffffffc020506c:	05653023          	sd	s6,64(a0)
    sd s7, 72(a0)
ffffffffc0205070:	05753423          	sd	s7,72(a0)
    sd s8, 80(a0)
ffffffffc0205074:	05853823          	sd	s8,80(a0)
    sd s9, 88(a0)
ffffffffc0205078:	05953c23          	sd	s9,88(a0)
    sd s10, 96(a0)
ffffffffc020507c:	07a53023          	sd	s10,96(a0)
    sd s11, 104(a0)
ffffffffc0205080:	07b53423          	sd	s11,104(a0)

    ld ra, 0(a1)
ffffffffc0205084:	0005b083          	ld	ra,0(a1) # 7ff00000 <_binary_obj___user_exit_out_size+0x7fef4ed0>
    ld sp, 8(a1)
ffffffffc0205088:	0085b103          	ld	sp,8(a1)
    ld s0, 16(a1)
ffffffffc020508c:	6980                	ld	s0,16(a1)
    ld s1, 24(a1)
ffffffffc020508e:	6d84                	ld	s1,24(a1)
    ld s2, 32(a1)
ffffffffc0205090:	0205b903          	ld	s2,32(a1)
    ld s3, 40(a1)
ffffffffc0205094:	0285b983          	ld	s3,40(a1)
    ld s4, 48(a1)
ffffffffc0205098:	0305ba03          	ld	s4,48(a1)
    ld s5, 56(a1)
ffffffffc020509c:	0385ba83          	ld	s5,56(a1)
    ld s6, 64(a1)
ffffffffc02050a0:	0405bb03          	ld	s6,64(a1)
    ld s7, 72(a1)
ffffffffc02050a4:	0485bb83          	ld	s7,72(a1)
    ld s8, 80(a1)
ffffffffc02050a8:	0505bc03          	ld	s8,80(a1)
    ld s9, 88(a1)
ffffffffc02050ac:	0585bc83          	ld	s9,88(a1)
    ld s10, 96(a1)
ffffffffc02050b0:	0605bd03          	ld	s10,96(a1)
    ld s11, 104(a1)
ffffffffc02050b4:	0685bd83          	ld	s11,104(a1)
    ret
ffffffffc02050b8:	8082                	ret

ffffffffc02050ba <wakeup_proc>:
#include <sched.h>
#include <assert.h>

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
ffffffffc02050ba:	4118                	lw	a4,0(a0)
{
ffffffffc02050bc:	1101                	addi	sp,sp,-32
ffffffffc02050be:	ec06                	sd	ra,24(sp)
ffffffffc02050c0:	e822                	sd	s0,16(sp)
ffffffffc02050c2:	e426                	sd	s1,8(sp)
    assert(proc->state != PROC_ZOMBIE);
ffffffffc02050c4:	478d                	li	a5,3
ffffffffc02050c6:	04f70b63          	beq	a4,a5,ffffffffc020511c <wakeup_proc+0x62>
ffffffffc02050ca:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02050cc:	100027f3          	csrr	a5,sstatus
ffffffffc02050d0:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02050d2:	4481                	li	s1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02050d4:	ef9d                	bnez	a5,ffffffffc0205112 <wakeup_proc+0x58>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
ffffffffc02050d6:	4789                	li	a5,2
ffffffffc02050d8:	02f70163          	beq	a4,a5,ffffffffc02050fa <wakeup_proc+0x40>
        {
            proc->state = PROC_RUNNABLE;
ffffffffc02050dc:	c01c                	sw	a5,0(s0)
            proc->wait_state = 0;
ffffffffc02050de:	0e042623          	sw	zero,236(s0)
    if (flag)
ffffffffc02050e2:	e491                	bnez	s1,ffffffffc02050ee <wakeup_proc+0x34>
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc02050e4:	60e2                	ld	ra,24(sp)
ffffffffc02050e6:	6442                	ld	s0,16(sp)
ffffffffc02050e8:	64a2                	ld	s1,8(sp)
ffffffffc02050ea:	6105                	addi	sp,sp,32
ffffffffc02050ec:	8082                	ret
ffffffffc02050ee:	6442                	ld	s0,16(sp)
ffffffffc02050f0:	60e2                	ld	ra,24(sp)
ffffffffc02050f2:	64a2                	ld	s1,8(sp)
ffffffffc02050f4:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc02050f6:	879fb06f          	j	ffffffffc020096e <intr_enable>
            warn("wakeup runnable process.\n");
ffffffffc02050fa:	00002617          	auipc	a2,0x2
ffffffffc02050fe:	0b660613          	addi	a2,a2,182 # ffffffffc02071b0 <default_pmm_manager+0xd08>
ffffffffc0205102:	45d1                	li	a1,20
ffffffffc0205104:	00002517          	auipc	a0,0x2
ffffffffc0205108:	09450513          	addi	a0,a0,148 # ffffffffc0207198 <default_pmm_manager+0xcf0>
ffffffffc020510c:	baafb0ef          	jal	ra,ffffffffc02004b6 <__warn>
ffffffffc0205110:	bfc9                	j	ffffffffc02050e2 <wakeup_proc+0x28>
        intr_disable();
ffffffffc0205112:	863fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        if (proc->state != PROC_RUNNABLE)
ffffffffc0205116:	4018                	lw	a4,0(s0)
        return 1;
ffffffffc0205118:	4485                	li	s1,1
ffffffffc020511a:	bf75                	j	ffffffffc02050d6 <wakeup_proc+0x1c>
    assert(proc->state != PROC_ZOMBIE);
ffffffffc020511c:	00002697          	auipc	a3,0x2
ffffffffc0205120:	05c68693          	addi	a3,a3,92 # ffffffffc0207178 <default_pmm_manager+0xcd0>
ffffffffc0205124:	00001617          	auipc	a2,0x1
ffffffffc0205128:	fd460613          	addi	a2,a2,-44 # ffffffffc02060f8 <commands+0x748>
ffffffffc020512c:	45a5                	li	a1,9
ffffffffc020512e:	00002517          	auipc	a0,0x2
ffffffffc0205132:	06a50513          	addi	a0,a0,106 # ffffffffc0207198 <default_pmm_manager+0xcf0>
ffffffffc0205136:	b18fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020513a <schedule>:

//lab4 请补充你在lab4中的代码
void schedule(void)
{
ffffffffc020513a:	1141                	addi	sp,sp,-16
ffffffffc020513c:	e406                	sd	ra,8(sp)
ffffffffc020513e:	e022                	sd	s0,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205140:	100027f3          	csrr	a5,sstatus
ffffffffc0205144:	8b89                	andi	a5,a5,2
ffffffffc0205146:	4401                	li	s0,0
ffffffffc0205148:	e7ad                	bnez	a5,ffffffffc02051b2 <schedule+0x78>
    bool intr_flag;
    local_intr_save(intr_flag);

    struct proc_struct *prev = current;
ffffffffc020514a:	000a5817          	auipc	a6,0xa5
ffffffffc020514e:	69683803          	ld	a6,1686(a6) # ffffffffc02aa7e0 <current>
    prev->need_resched = 0;
ffffffffc0205152:	00083c23          	sd	zero,24(a6)

    list_entry_t *head = &proc_list;
    // 从当前进程的下一个开始扫描；idleproc 不在 proc_list 中，从表头开始。
    list_entry_t *start = (prev == idleproc) ? head : &prev->list_link;
ffffffffc0205156:	000a5517          	auipc	a0,0xa5
ffffffffc020515a:	69253503          	ld	a0,1682(a0) # ffffffffc02aa7e8 <idleproc>
ffffffffc020515e:	000a5697          	auipc	a3,0xa5
ffffffffc0205162:	60a68693          	addi	a3,a3,1546 # ffffffffc02aa768 <proc_list>
ffffffffc0205166:	01050463          	beq	a0,a6,ffffffffc020516e <schedule+0x34>
ffffffffc020516a:	0c880693          	addi	a3,a6,200
    list_entry_t *le = start;
ffffffffc020516e:	87b6                	mv	a5,a3
    struct proc_struct *next = idleproc;

    while ((le = list_next(le)) != start)
    {
        if (le == head)
ffffffffc0205170:	000a5617          	auipc	a2,0xa5
ffffffffc0205174:	5f860613          	addi	a2,a2,1528 # ffffffffc02aa768 <proc_list>
        {
            continue;
        }
        struct proc_struct *proc = le2proc(le, list_link);
        if (proc->state == PROC_RUNNABLE)
ffffffffc0205178:	4589                	li	a1,2
ffffffffc020517a:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != start)
ffffffffc020517c:	00f68a63          	beq	a3,a5,ffffffffc0205190 <schedule+0x56>
        if (le == head)
ffffffffc0205180:	fec78de3          	beq	a5,a2,ffffffffc020517a <schedule+0x40>
        if (proc->state == PROC_RUNNABLE)
ffffffffc0205184:	f387a703          	lw	a4,-200(a5)
ffffffffc0205188:	feb719e3          	bne	a4,a1,ffffffffc020517a <schedule+0x40>
        struct proc_struct *proc = le2proc(le, list_link);
ffffffffc020518c:	f3878513          	addi	a0,a5,-200
            next = proc;
            break;
        }
    }

    next->runs++;
ffffffffc0205190:	451c                	lw	a5,8(a0)
ffffffffc0205192:	2785                	addiw	a5,a5,1
ffffffffc0205194:	c51c                	sw	a5,8(a0)
    if (next != prev)
ffffffffc0205196:	01050463          	beq	a0,a6,ffffffffc020519e <schedule+0x64>
    {
        proc_run(next);
ffffffffc020519a:	e35ff0ef          	jal	ra,ffffffffc0204fce <proc_run>
    if (flag)
ffffffffc020519e:	e409                	bnez	s0,ffffffffc02051a8 <schedule+0x6e>
    }

    local_intr_restore(intr_flag);
}
ffffffffc02051a0:	60a2                	ld	ra,8(sp)
ffffffffc02051a2:	6402                	ld	s0,0(sp)
ffffffffc02051a4:	0141                	addi	sp,sp,16
ffffffffc02051a6:	8082                	ret
ffffffffc02051a8:	6402                	ld	s0,0(sp)
ffffffffc02051aa:	60a2                	ld	ra,8(sp)
ffffffffc02051ac:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc02051ae:	fc0fb06f          	j	ffffffffc020096e <intr_enable>
        intr_disable();
ffffffffc02051b2:	fc2fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02051b6:	4405                	li	s0,1
ffffffffc02051b8:	bf49                	j	ffffffffc020514a <schedule+0x10>

ffffffffc02051ba <sys_getpid>:
    return do_kill(pid);
}

static int sys_getpid(uint64_t arg[])
{
    return current->pid;
ffffffffc02051ba:	000a5797          	auipc	a5,0xa5
ffffffffc02051be:	6267b783          	ld	a5,1574(a5) # ffffffffc02aa7e0 <current>
}
ffffffffc02051c2:	43c8                	lw	a0,4(a5)
ffffffffc02051c4:	8082                	ret

ffffffffc02051c6 <sys_pgdir>:
    cputchar(c);
    return 0;
}

static int sys_pgdir(uint64_t arg[])
{
ffffffffc02051c6:	1141                	addi	sp,sp,-16
ffffffffc02051c8:	e406                	sd	ra,8(sp)
    print_pgdir();
ffffffffc02051ca:	bf2fe0ef          	jal	ra,ffffffffc02035bc <print_pgdir>
    return 0;
}
ffffffffc02051ce:	60a2                	ld	ra,8(sp)
ffffffffc02051d0:	4501                	li	a0,0
ffffffffc02051d2:	0141                	addi	sp,sp,16
ffffffffc02051d4:	8082                	ret

ffffffffc02051d6 <sys_putc>:
    cputchar(c);
ffffffffc02051d6:	4108                	lw	a0,0(a0)
{
ffffffffc02051d8:	1141                	addi	sp,sp,-16
ffffffffc02051da:	e406                	sd	ra,8(sp)
    cputchar(c);
ffffffffc02051dc:	feffa0ef          	jal	ra,ffffffffc02001ca <cputchar>
}
ffffffffc02051e0:	60a2                	ld	ra,8(sp)
ffffffffc02051e2:	4501                	li	a0,0
ffffffffc02051e4:	0141                	addi	sp,sp,16
ffffffffc02051e6:	8082                	ret

ffffffffc02051e8 <sys_kill>:
    return do_kill(pid);
ffffffffc02051e8:	4108                	lw	a0,0(a0)
ffffffffc02051ea:	f98ff06f          	j	ffffffffc0204982 <do_kill>

ffffffffc02051ee <sys_yield>:
    return do_yield();
ffffffffc02051ee:	f84ff06f          	j	ffffffffc0204972 <do_yield>

ffffffffc02051f2 <sys_exec>:
    return do_execve(name, len, binary, size);
ffffffffc02051f2:	6d14                	ld	a3,24(a0)
ffffffffc02051f4:	6910                	ld	a2,16(a0)
ffffffffc02051f6:	650c                	ld	a1,8(a0)
ffffffffc02051f8:	6108                	ld	a0,0(a0)
ffffffffc02051fa:	84bff06f          	j	ffffffffc0204a44 <do_execve>

ffffffffc02051fe <sys_wait>:
    return do_wait(pid, store);
ffffffffc02051fe:	650c                	ld	a1,8(a0)
ffffffffc0205200:	4108                	lw	a0,0(a0)
ffffffffc0205202:	d8fff06f          	j	ffffffffc0204f90 <do_wait>

ffffffffc0205206 <sys_fork>:
    struct trapframe *tf = current->tf;
ffffffffc0205206:	000a5797          	auipc	a5,0xa5
ffffffffc020520a:	5da7b783          	ld	a5,1498(a5) # ffffffffc02aa7e0 <current>
ffffffffc020520e:	73d0                	ld	a2,160(a5)
    return do_fork(0, stack, tf);
ffffffffc0205210:	4501                	li	a0,0
ffffffffc0205212:	6a0c                	ld	a1,16(a2)
ffffffffc0205214:	da9fe06f          	j	ffffffffc0203fbc <do_fork>

ffffffffc0205218 <sys_exit>:
    return do_exit(error_code);
ffffffffc0205218:	4108                	lw	a0,0(a0)
ffffffffc020521a:	b90ff06f          	j	ffffffffc02045aa <do_exit>

ffffffffc020521e <syscall>:

// syscall - 从当前进程的 trapframe 取出系统调用号和参数并分发。
void syscall(void)
{
ffffffffc020521e:	7139                	addi	sp,sp,-64
    struct trapframe *tf = current->tf;
ffffffffc0205220:	000a5797          	auipc	a5,0xa5
ffffffffc0205224:	5c07b783          	ld	a5,1472(a5) # ffffffffc02aa7e0 <current>
{
ffffffffc0205228:	f822                	sd	s0,48(sp)
    struct trapframe *tf = current->tf;
ffffffffc020522a:	73c0                	ld	s0,160(a5)
{
ffffffffc020522c:	fc06                	sd	ra,56(sp)
    uint64_t arg[5];
    int num = tf->gpr.a0;

    if (num >= 0 && num < NUM_SYSCALLS && syscalls[num] != NULL)
ffffffffc020522e:	477d                	li	a4,31
ffffffffc0205230:	483c                	lw	a5,80(s0)
ffffffffc0205232:	02f76b63          	bltu	a4,a5,ffffffffc0205268 <syscall+0x4a>
ffffffffc0205236:	078e                	slli	a5,a5,0x3
ffffffffc0205238:	00002717          	auipc	a4,0x2
ffffffffc020523c:	f9870713          	addi	a4,a4,-104 # ffffffffc02071d0 <syscalls>
ffffffffc0205240:	97ba                	add	a5,a5,a4
ffffffffc0205242:	639c                	ld	a5,0(a5)
ffffffffc0205244:	c395                	beqz	a5,ffffffffc0205268 <syscall+0x4a>
    {
        arg[0] = tf->gpr.a1;
ffffffffc0205246:	6c28                	ld	a0,88(s0)
        arg[1] = tf->gpr.a2;
ffffffffc0205248:	702c                	ld	a1,96(s0)
        arg[2] = tf->gpr.a3;
ffffffffc020524a:	7430                	ld	a2,104(s0)
        arg[3] = tf->gpr.a4;
ffffffffc020524c:	7834                	ld	a3,112(s0)
        arg[4] = tf->gpr.a5;
ffffffffc020524e:	7c38                	ld	a4,120(s0)
        arg[0] = tf->gpr.a1;
ffffffffc0205250:	e42a                	sd	a0,8(sp)
        arg[1] = tf->gpr.a2;
ffffffffc0205252:	e82e                	sd	a1,16(sp)
        arg[2] = tf->gpr.a3;
ffffffffc0205254:	ec32                	sd	a2,24(sp)
        arg[3] = tf->gpr.a4;
ffffffffc0205256:	f036                	sd	a3,32(sp)
        arg[4] = tf->gpr.a5;
ffffffffc0205258:	f43a                	sd	a4,40(sp)
        // 返回值写回 a0，异常返回后用户程序从 a0 读取结果。
        tf->gpr.a0 = syscalls[num](arg);
ffffffffc020525a:	0028                	addi	a0,sp,8
ffffffffc020525c:	9782                	jalr	a5
        return;
    }
    // 非法或未实现的系统调用号统一返回 -E_INVAL。
    tf->gpr.a0 = -E_INVAL;
}
ffffffffc020525e:	70e2                	ld	ra,56(sp)
        tf->gpr.a0 = syscalls[num](arg);
ffffffffc0205260:	e828                	sd	a0,80(s0)
}
ffffffffc0205262:	7442                	ld	s0,48(sp)
ffffffffc0205264:	6121                	addi	sp,sp,64
ffffffffc0205266:	8082                	ret
    tf->gpr.a0 = -E_INVAL;
ffffffffc0205268:	57f5                	li	a5,-3
}
ffffffffc020526a:	70e2                	ld	ra,56(sp)
    tf->gpr.a0 = -E_INVAL;
ffffffffc020526c:	e83c                	sd	a5,80(s0)
}
ffffffffc020526e:	7442                	ld	s0,48(sp)
ffffffffc0205270:	6121                	addi	sp,sp,64
ffffffffc0205272:	8082                	ret

ffffffffc0205274 <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc0205274:	9e3707b7          	lui	a5,0x9e370
ffffffffc0205278:	2785                	addiw	a5,a5,1
ffffffffc020527a:	02a7853b          	mulw	a0,a5,a0
    return (hash >> (32 - bits));
ffffffffc020527e:	02000793          	li	a5,32
ffffffffc0205282:	9f8d                	subw	a5,a5,a1
}
ffffffffc0205284:	00f5553b          	srlw	a0,a0,a5
ffffffffc0205288:	8082                	ret

ffffffffc020528a <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc020528a:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc020528e:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc0205290:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205294:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc0205296:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc020529a:	f022                	sd	s0,32(sp)
ffffffffc020529c:	ec26                	sd	s1,24(sp)
ffffffffc020529e:	e84a                	sd	s2,16(sp)
ffffffffc02052a0:	f406                	sd	ra,40(sp)
ffffffffc02052a2:	e44e                	sd	s3,8(sp)
ffffffffc02052a4:	84aa                	mv	s1,a0
ffffffffc02052a6:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc02052a8:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc02052ac:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc02052ae:	03067e63          	bgeu	a2,a6,ffffffffc02052ea <printnum+0x60>
ffffffffc02052b2:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc02052b4:	00805763          	blez	s0,ffffffffc02052c2 <printnum+0x38>
ffffffffc02052b8:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc02052ba:	85ca                	mv	a1,s2
ffffffffc02052bc:	854e                	mv	a0,s3
ffffffffc02052be:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc02052c0:	fc65                	bnez	s0,ffffffffc02052b8 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02052c2:	1a02                	slli	s4,s4,0x20
ffffffffc02052c4:	00002797          	auipc	a5,0x2
ffffffffc02052c8:	00c78793          	addi	a5,a5,12 # ffffffffc02072d0 <syscalls+0x100>
ffffffffc02052cc:	020a5a13          	srli	s4,s4,0x20
ffffffffc02052d0:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
ffffffffc02052d2:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02052d4:	000a4503          	lbu	a0,0(s4)
}
ffffffffc02052d8:	70a2                	ld	ra,40(sp)
ffffffffc02052da:	69a2                	ld	s3,8(sp)
ffffffffc02052dc:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02052de:	85ca                	mv	a1,s2
ffffffffc02052e0:	87a6                	mv	a5,s1
}
ffffffffc02052e2:	6942                	ld	s2,16(sp)
ffffffffc02052e4:	64e2                	ld	s1,24(sp)
ffffffffc02052e6:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc02052e8:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc02052ea:	03065633          	divu	a2,a2,a6
ffffffffc02052ee:	8722                	mv	a4,s0
ffffffffc02052f0:	f9bff0ef          	jal	ra,ffffffffc020528a <printnum>
ffffffffc02052f4:	b7f9                	j	ffffffffc02052c2 <printnum+0x38>

ffffffffc02052f6 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc02052f6:	7119                	addi	sp,sp,-128
ffffffffc02052f8:	f4a6                	sd	s1,104(sp)
ffffffffc02052fa:	f0ca                	sd	s2,96(sp)
ffffffffc02052fc:	ecce                	sd	s3,88(sp)
ffffffffc02052fe:	e8d2                	sd	s4,80(sp)
ffffffffc0205300:	e4d6                	sd	s5,72(sp)
ffffffffc0205302:	e0da                	sd	s6,64(sp)
ffffffffc0205304:	fc5e                	sd	s7,56(sp)
ffffffffc0205306:	f06a                	sd	s10,32(sp)
ffffffffc0205308:	fc86                	sd	ra,120(sp)
ffffffffc020530a:	f8a2                	sd	s0,112(sp)
ffffffffc020530c:	f862                	sd	s8,48(sp)
ffffffffc020530e:	f466                	sd	s9,40(sp)
ffffffffc0205310:	ec6e                	sd	s11,24(sp)
ffffffffc0205312:	892a                	mv	s2,a0
ffffffffc0205314:	84ae                	mv	s1,a1
ffffffffc0205316:	8d32                	mv	s10,a2
ffffffffc0205318:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc020531a:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
ffffffffc020531e:	5b7d                	li	s6,-1
ffffffffc0205320:	00002a97          	auipc	s5,0x2
ffffffffc0205324:	fdca8a93          	addi	s5,s5,-36 # ffffffffc02072fc <syscalls+0x12c>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205328:	00002b97          	auipc	s7,0x2
ffffffffc020532c:	1f0b8b93          	addi	s7,s7,496 # ffffffffc0207518 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205330:	000d4503          	lbu	a0,0(s10) # 7ff00000 <_binary_obj___user_exit_out_size+0x7fef4ed0>
ffffffffc0205334:	001d0413          	addi	s0,s10,1
ffffffffc0205338:	01350a63          	beq	a0,s3,ffffffffc020534c <vprintfmt+0x56>
            if (ch == '\0') {
ffffffffc020533c:	c121                	beqz	a0,ffffffffc020537c <vprintfmt+0x86>
            putch(ch, putdat);
ffffffffc020533e:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205340:	0405                	addi	s0,s0,1
            putch(ch, putdat);
ffffffffc0205342:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205344:	fff44503          	lbu	a0,-1(s0)
ffffffffc0205348:	ff351ae3          	bne	a0,s3,ffffffffc020533c <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020534c:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
ffffffffc0205350:	02000793          	li	a5,32
        lflag = altflag = 0;
ffffffffc0205354:	4c81                	li	s9,0
ffffffffc0205356:	4881                	li	a7,0
        width = precision = -1;
ffffffffc0205358:	5c7d                	li	s8,-1
ffffffffc020535a:	5dfd                	li	s11,-1
ffffffffc020535c:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
ffffffffc0205360:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205362:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205366:	0ff5f593          	zext.b	a1,a1
ffffffffc020536a:	00140d13          	addi	s10,s0,1
ffffffffc020536e:	04b56263          	bltu	a0,a1,ffffffffc02053b2 <vprintfmt+0xbc>
ffffffffc0205372:	058a                	slli	a1,a1,0x2
ffffffffc0205374:	95d6                	add	a1,a1,s5
ffffffffc0205376:	4194                	lw	a3,0(a1)
ffffffffc0205378:	96d6                	add	a3,a3,s5
ffffffffc020537a:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc020537c:	70e6                	ld	ra,120(sp)
ffffffffc020537e:	7446                	ld	s0,112(sp)
ffffffffc0205380:	74a6                	ld	s1,104(sp)
ffffffffc0205382:	7906                	ld	s2,96(sp)
ffffffffc0205384:	69e6                	ld	s3,88(sp)
ffffffffc0205386:	6a46                	ld	s4,80(sp)
ffffffffc0205388:	6aa6                	ld	s5,72(sp)
ffffffffc020538a:	6b06                	ld	s6,64(sp)
ffffffffc020538c:	7be2                	ld	s7,56(sp)
ffffffffc020538e:	7c42                	ld	s8,48(sp)
ffffffffc0205390:	7ca2                	ld	s9,40(sp)
ffffffffc0205392:	7d02                	ld	s10,32(sp)
ffffffffc0205394:	6de2                	ld	s11,24(sp)
ffffffffc0205396:	6109                	addi	sp,sp,128
ffffffffc0205398:	8082                	ret
            padc = '0';
ffffffffc020539a:	87b2                	mv	a5,a2
            goto reswitch;
ffffffffc020539c:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02053a0:	846a                	mv	s0,s10
ffffffffc02053a2:	00140d13          	addi	s10,s0,1
ffffffffc02053a6:	fdd6059b          	addiw	a1,a2,-35
ffffffffc02053aa:	0ff5f593          	zext.b	a1,a1
ffffffffc02053ae:	fcb572e3          	bgeu	a0,a1,ffffffffc0205372 <vprintfmt+0x7c>
            putch('%', putdat);
ffffffffc02053b2:	85a6                	mv	a1,s1
ffffffffc02053b4:	02500513          	li	a0,37
ffffffffc02053b8:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc02053ba:	fff44783          	lbu	a5,-1(s0)
ffffffffc02053be:	8d22                	mv	s10,s0
ffffffffc02053c0:	f73788e3          	beq	a5,s3,ffffffffc0205330 <vprintfmt+0x3a>
ffffffffc02053c4:	ffed4783          	lbu	a5,-2(s10)
ffffffffc02053c8:	1d7d                	addi	s10,s10,-1
ffffffffc02053ca:	ff379de3          	bne	a5,s3,ffffffffc02053c4 <vprintfmt+0xce>
ffffffffc02053ce:	b78d                	j	ffffffffc0205330 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
ffffffffc02053d0:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
ffffffffc02053d4:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc02053d8:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
ffffffffc02053da:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
ffffffffc02053de:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc02053e2:	02d86463          	bltu	a6,a3,ffffffffc020540a <vprintfmt+0x114>
                ch = *fmt;
ffffffffc02053e6:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc02053ea:	002c169b          	slliw	a3,s8,0x2
ffffffffc02053ee:	0186873b          	addw	a4,a3,s8
ffffffffc02053f2:	0017171b          	slliw	a4,a4,0x1
ffffffffc02053f6:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
ffffffffc02053f8:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc02053fc:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc02053fe:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
ffffffffc0205402:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0205406:	fed870e3          	bgeu	a6,a3,ffffffffc02053e6 <vprintfmt+0xf0>
            if (width < 0)
ffffffffc020540a:	f40ddce3          	bgez	s11,ffffffffc0205362 <vprintfmt+0x6c>
                width = precision, precision = -1;
ffffffffc020540e:	8de2                	mv	s11,s8
ffffffffc0205410:	5c7d                	li	s8,-1
ffffffffc0205412:	bf81                	j	ffffffffc0205362 <vprintfmt+0x6c>
            if (width < 0)
ffffffffc0205414:	fffdc693          	not	a3,s11
ffffffffc0205418:	96fd                	srai	a3,a3,0x3f
ffffffffc020541a:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020541e:	00144603          	lbu	a2,1(s0)
ffffffffc0205422:	2d81                	sext.w	s11,s11
ffffffffc0205424:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205426:	bf35                	j	ffffffffc0205362 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
ffffffffc0205428:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020542c:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
ffffffffc0205430:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205432:	846a                	mv	s0,s10
            goto process_precision;
ffffffffc0205434:	bfd9                	j	ffffffffc020540a <vprintfmt+0x114>
    if (lflag >= 2) {
ffffffffc0205436:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205438:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc020543c:	01174463          	blt	a4,a7,ffffffffc0205444 <vprintfmt+0x14e>
    else if (lflag) {
ffffffffc0205440:	1a088e63          	beqz	a7,ffffffffc02055fc <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
ffffffffc0205444:	000a3603          	ld	a2,0(s4)
ffffffffc0205448:	46c1                	li	a3,16
ffffffffc020544a:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
ffffffffc020544c:	2781                	sext.w	a5,a5
ffffffffc020544e:	876e                	mv	a4,s11
ffffffffc0205450:	85a6                	mv	a1,s1
ffffffffc0205452:	854a                	mv	a0,s2
ffffffffc0205454:	e37ff0ef          	jal	ra,ffffffffc020528a <printnum>
            break;
ffffffffc0205458:	bde1                	j	ffffffffc0205330 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
ffffffffc020545a:	000a2503          	lw	a0,0(s4)
ffffffffc020545e:	85a6                	mv	a1,s1
ffffffffc0205460:	0a21                	addi	s4,s4,8
ffffffffc0205462:	9902                	jalr	s2
            break;
ffffffffc0205464:	b5f1                	j	ffffffffc0205330 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205466:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205468:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc020546c:	01174463          	blt	a4,a7,ffffffffc0205474 <vprintfmt+0x17e>
    else if (lflag) {
ffffffffc0205470:	18088163          	beqz	a7,ffffffffc02055f2 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
ffffffffc0205474:	000a3603          	ld	a2,0(s4)
ffffffffc0205478:	46a9                	li	a3,10
ffffffffc020547a:	8a2e                	mv	s4,a1
ffffffffc020547c:	bfc1                	j	ffffffffc020544c <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc020547e:	00144603          	lbu	a2,1(s0)
            altflag = 1;
ffffffffc0205482:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205484:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205486:	bdf1                	j	ffffffffc0205362 <vprintfmt+0x6c>
            putch(ch, putdat);
ffffffffc0205488:	85a6                	mv	a1,s1
ffffffffc020548a:	02500513          	li	a0,37
ffffffffc020548e:	9902                	jalr	s2
            break;
ffffffffc0205490:	b545                	j	ffffffffc0205330 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205492:	00144603          	lbu	a2,1(s0)
            lflag ++;
ffffffffc0205496:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205498:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc020549a:	b5e1                	j	ffffffffc0205362 <vprintfmt+0x6c>
    if (lflag >= 2) {
ffffffffc020549c:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc020549e:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc02054a2:	01174463          	blt	a4,a7,ffffffffc02054aa <vprintfmt+0x1b4>
    else if (lflag) {
ffffffffc02054a6:	14088163          	beqz	a7,ffffffffc02055e8 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
ffffffffc02054aa:	000a3603          	ld	a2,0(s4)
ffffffffc02054ae:	46a1                	li	a3,8
ffffffffc02054b0:	8a2e                	mv	s4,a1
ffffffffc02054b2:	bf69                	j	ffffffffc020544c <vprintfmt+0x156>
            putch('0', putdat);
ffffffffc02054b4:	03000513          	li	a0,48
ffffffffc02054b8:	85a6                	mv	a1,s1
ffffffffc02054ba:	e03e                	sd	a5,0(sp)
ffffffffc02054bc:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc02054be:	85a6                	mv	a1,s1
ffffffffc02054c0:	07800513          	li	a0,120
ffffffffc02054c4:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc02054c6:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc02054c8:	6782                	ld	a5,0(sp)
ffffffffc02054ca:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc02054cc:	ff8a3603          	ld	a2,-8(s4)
            goto number;
ffffffffc02054d0:	bfb5                	j	ffffffffc020544c <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc02054d2:	000a3403          	ld	s0,0(s4)
ffffffffc02054d6:	008a0713          	addi	a4,s4,8
ffffffffc02054da:	e03a                	sd	a4,0(sp)
ffffffffc02054dc:	14040263          	beqz	s0,ffffffffc0205620 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
ffffffffc02054e0:	0fb05763          	blez	s11,ffffffffc02055ce <vprintfmt+0x2d8>
ffffffffc02054e4:	02d00693          	li	a3,45
ffffffffc02054e8:	0cd79163          	bne	a5,a3,ffffffffc02055aa <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02054ec:	00044783          	lbu	a5,0(s0)
ffffffffc02054f0:	0007851b          	sext.w	a0,a5
ffffffffc02054f4:	cf85                	beqz	a5,ffffffffc020552c <vprintfmt+0x236>
ffffffffc02054f6:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02054fa:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02054fe:	000c4563          	bltz	s8,ffffffffc0205508 <vprintfmt+0x212>
ffffffffc0205502:	3c7d                	addiw	s8,s8,-1
ffffffffc0205504:	036c0263          	beq	s8,s6,ffffffffc0205528 <vprintfmt+0x232>
                    putch('?', putdat);
ffffffffc0205508:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc020550a:	0e0c8e63          	beqz	s9,ffffffffc0205606 <vprintfmt+0x310>
ffffffffc020550e:	3781                	addiw	a5,a5,-32
ffffffffc0205510:	0ef47b63          	bgeu	s0,a5,ffffffffc0205606 <vprintfmt+0x310>
                    putch('?', putdat);
ffffffffc0205514:	03f00513          	li	a0,63
ffffffffc0205518:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc020551a:	000a4783          	lbu	a5,0(s4)
ffffffffc020551e:	3dfd                	addiw	s11,s11,-1
ffffffffc0205520:	0a05                	addi	s4,s4,1
ffffffffc0205522:	0007851b          	sext.w	a0,a5
ffffffffc0205526:	ffe1                	bnez	a5,ffffffffc02054fe <vprintfmt+0x208>
            for (; width > 0; width --) {
ffffffffc0205528:	01b05963          	blez	s11,ffffffffc020553a <vprintfmt+0x244>
ffffffffc020552c:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
ffffffffc020552e:	85a6                	mv	a1,s1
ffffffffc0205530:	02000513          	li	a0,32
ffffffffc0205534:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc0205536:	fe0d9be3          	bnez	s11,ffffffffc020552c <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc020553a:	6a02                	ld	s4,0(sp)
ffffffffc020553c:	bbd5                	j	ffffffffc0205330 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc020553e:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205540:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
ffffffffc0205544:	01174463          	blt	a4,a7,ffffffffc020554c <vprintfmt+0x256>
    else if (lflag) {
ffffffffc0205548:	08088d63          	beqz	a7,ffffffffc02055e2 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
ffffffffc020554c:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc0205550:	0a044d63          	bltz	s0,ffffffffc020560a <vprintfmt+0x314>
            num = getint(&ap, lflag);
ffffffffc0205554:	8622                	mv	a2,s0
ffffffffc0205556:	8a66                	mv	s4,s9
ffffffffc0205558:	46a9                	li	a3,10
ffffffffc020555a:	bdcd                	j	ffffffffc020544c <vprintfmt+0x156>
            err = va_arg(ap, int);
ffffffffc020555c:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205560:	4761                	li	a4,24
            err = va_arg(ap, int);
ffffffffc0205562:	0a21                	addi	s4,s4,8
            if (err < 0) {
ffffffffc0205564:	41f7d69b          	sraiw	a3,a5,0x1f
ffffffffc0205568:	8fb5                	xor	a5,a5,a3
ffffffffc020556a:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc020556e:	02d74163          	blt	a4,a3,ffffffffc0205590 <vprintfmt+0x29a>
ffffffffc0205572:	00369793          	slli	a5,a3,0x3
ffffffffc0205576:	97de                	add	a5,a5,s7
ffffffffc0205578:	639c                	ld	a5,0(a5)
ffffffffc020557a:	cb99                	beqz	a5,ffffffffc0205590 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
ffffffffc020557c:	86be                	mv	a3,a5
ffffffffc020557e:	00000617          	auipc	a2,0x0
ffffffffc0205582:	1f260613          	addi	a2,a2,498 # ffffffffc0205770 <etext+0x2c>
ffffffffc0205586:	85a6                	mv	a1,s1
ffffffffc0205588:	854a                	mv	a0,s2
ffffffffc020558a:	0ce000ef          	jal	ra,ffffffffc0205658 <printfmt>
ffffffffc020558e:	b34d                	j	ffffffffc0205330 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
ffffffffc0205590:	00002617          	auipc	a2,0x2
ffffffffc0205594:	d6060613          	addi	a2,a2,-672 # ffffffffc02072f0 <syscalls+0x120>
ffffffffc0205598:	85a6                	mv	a1,s1
ffffffffc020559a:	854a                	mv	a0,s2
ffffffffc020559c:	0bc000ef          	jal	ra,ffffffffc0205658 <printfmt>
ffffffffc02055a0:	bb41                	j	ffffffffc0205330 <vprintfmt+0x3a>
                p = "(null)";
ffffffffc02055a2:	00002417          	auipc	s0,0x2
ffffffffc02055a6:	d4640413          	addi	s0,s0,-698 # ffffffffc02072e8 <syscalls+0x118>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02055aa:	85e2                	mv	a1,s8
ffffffffc02055ac:	8522                	mv	a0,s0
ffffffffc02055ae:	e43e                	sd	a5,8(sp)
ffffffffc02055b0:	0e2000ef          	jal	ra,ffffffffc0205692 <strnlen>
ffffffffc02055b4:	40ad8dbb          	subw	s11,s11,a0
ffffffffc02055b8:	01b05b63          	blez	s11,ffffffffc02055ce <vprintfmt+0x2d8>
                    putch(padc, putdat);
ffffffffc02055bc:	67a2                	ld	a5,8(sp)
ffffffffc02055be:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02055c2:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
ffffffffc02055c4:	85a6                	mv	a1,s1
ffffffffc02055c6:	8552                	mv	a0,s4
ffffffffc02055c8:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02055ca:	fe0d9ce3          	bnez	s11,ffffffffc02055c2 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02055ce:	00044783          	lbu	a5,0(s0)
ffffffffc02055d2:	00140a13          	addi	s4,s0,1
ffffffffc02055d6:	0007851b          	sext.w	a0,a5
ffffffffc02055da:	d3a5                	beqz	a5,ffffffffc020553a <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02055dc:	05e00413          	li	s0,94
ffffffffc02055e0:	bf39                	j	ffffffffc02054fe <vprintfmt+0x208>
        return va_arg(*ap, int);
ffffffffc02055e2:	000a2403          	lw	s0,0(s4)
ffffffffc02055e6:	b7ad                	j	ffffffffc0205550 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
ffffffffc02055e8:	000a6603          	lwu	a2,0(s4)
ffffffffc02055ec:	46a1                	li	a3,8
ffffffffc02055ee:	8a2e                	mv	s4,a1
ffffffffc02055f0:	bdb1                	j	ffffffffc020544c <vprintfmt+0x156>
ffffffffc02055f2:	000a6603          	lwu	a2,0(s4)
ffffffffc02055f6:	46a9                	li	a3,10
ffffffffc02055f8:	8a2e                	mv	s4,a1
ffffffffc02055fa:	bd89                	j	ffffffffc020544c <vprintfmt+0x156>
ffffffffc02055fc:	000a6603          	lwu	a2,0(s4)
ffffffffc0205600:	46c1                	li	a3,16
ffffffffc0205602:	8a2e                	mv	s4,a1
ffffffffc0205604:	b5a1                	j	ffffffffc020544c <vprintfmt+0x156>
                    putch(ch, putdat);
ffffffffc0205606:	9902                	jalr	s2
ffffffffc0205608:	bf09                	j	ffffffffc020551a <vprintfmt+0x224>
                putch('-', putdat);
ffffffffc020560a:	85a6                	mv	a1,s1
ffffffffc020560c:	02d00513          	li	a0,45
ffffffffc0205610:	e03e                	sd	a5,0(sp)
ffffffffc0205612:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc0205614:	6782                	ld	a5,0(sp)
ffffffffc0205616:	8a66                	mv	s4,s9
ffffffffc0205618:	40800633          	neg	a2,s0
ffffffffc020561c:	46a9                	li	a3,10
ffffffffc020561e:	b53d                	j	ffffffffc020544c <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
ffffffffc0205620:	03b05163          	blez	s11,ffffffffc0205642 <vprintfmt+0x34c>
ffffffffc0205624:	02d00693          	li	a3,45
ffffffffc0205628:	f6d79de3          	bne	a5,a3,ffffffffc02055a2 <vprintfmt+0x2ac>
                p = "(null)";
ffffffffc020562c:	00002417          	auipc	s0,0x2
ffffffffc0205630:	cbc40413          	addi	s0,s0,-836 # ffffffffc02072e8 <syscalls+0x118>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205634:	02800793          	li	a5,40
ffffffffc0205638:	02800513          	li	a0,40
ffffffffc020563c:	00140a13          	addi	s4,s0,1
ffffffffc0205640:	bd6d                	j	ffffffffc02054fa <vprintfmt+0x204>
ffffffffc0205642:	00002a17          	auipc	s4,0x2
ffffffffc0205646:	ca7a0a13          	addi	s4,s4,-857 # ffffffffc02072e9 <syscalls+0x119>
ffffffffc020564a:	02800513          	li	a0,40
ffffffffc020564e:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0205652:	05e00413          	li	s0,94
ffffffffc0205656:	b565                	j	ffffffffc02054fe <vprintfmt+0x208>

ffffffffc0205658 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205658:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc020565a:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc020565e:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0205660:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0205662:	ec06                	sd	ra,24(sp)
ffffffffc0205664:	f83a                	sd	a4,48(sp)
ffffffffc0205666:	fc3e                	sd	a5,56(sp)
ffffffffc0205668:	e0c2                	sd	a6,64(sp)
ffffffffc020566a:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc020566c:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc020566e:	c89ff0ef          	jal	ra,ffffffffc02052f6 <vprintfmt>
}
ffffffffc0205672:	60e2                	ld	ra,24(sp)
ffffffffc0205674:	6161                	addi	sp,sp,80
ffffffffc0205676:	8082                	ret

ffffffffc0205678 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0205678:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc020567c:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc020567e:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc0205680:	cb81                	beqz	a5,ffffffffc0205690 <strlen+0x18>
        cnt ++;
ffffffffc0205682:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc0205684:	00a707b3          	add	a5,a4,a0
ffffffffc0205688:	0007c783          	lbu	a5,0(a5)
ffffffffc020568c:	fbfd                	bnez	a5,ffffffffc0205682 <strlen+0xa>
ffffffffc020568e:	8082                	ret
    }
    return cnt;
}
ffffffffc0205690:	8082                	ret

ffffffffc0205692 <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc0205692:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc0205694:	e589                	bnez	a1,ffffffffc020569e <strnlen+0xc>
ffffffffc0205696:	a811                	j	ffffffffc02056aa <strnlen+0x18>
        cnt ++;
ffffffffc0205698:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc020569a:	00f58863          	beq	a1,a5,ffffffffc02056aa <strnlen+0x18>
ffffffffc020569e:	00f50733          	add	a4,a0,a5
ffffffffc02056a2:	00074703          	lbu	a4,0(a4)
ffffffffc02056a6:	fb6d                	bnez	a4,ffffffffc0205698 <strnlen+0x6>
ffffffffc02056a8:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc02056aa:	852e                	mv	a0,a1
ffffffffc02056ac:	8082                	ret

ffffffffc02056ae <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc02056ae:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc02056b0:	0005c703          	lbu	a4,0(a1)
ffffffffc02056b4:	0785                	addi	a5,a5,1
ffffffffc02056b6:	0585                	addi	a1,a1,1
ffffffffc02056b8:	fee78fa3          	sb	a4,-1(a5)
ffffffffc02056bc:	fb75                	bnez	a4,ffffffffc02056b0 <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc02056be:	8082                	ret

ffffffffc02056c0 <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc02056c0:	00054783          	lbu	a5,0(a0)
        s1 ++, s2 ++;
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02056c4:	0005c703          	lbu	a4,0(a1)
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc02056c8:	cb89                	beqz	a5,ffffffffc02056da <strcmp+0x1a>
        s1 ++, s2 ++;
ffffffffc02056ca:	0505                	addi	a0,a0,1
ffffffffc02056cc:	0585                	addi	a1,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc02056ce:	fee789e3          	beq	a5,a4,ffffffffc02056c0 <strcmp>
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02056d2:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc02056d6:	9d19                	subw	a0,a0,a4
ffffffffc02056d8:	8082                	ret
ffffffffc02056da:	4501                	li	a0,0
ffffffffc02056dc:	bfed                	j	ffffffffc02056d6 <strcmp+0x16>

ffffffffc02056de <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02056de:	c20d                	beqz	a2,ffffffffc0205700 <strncmp+0x22>
ffffffffc02056e0:	962e                	add	a2,a2,a1
ffffffffc02056e2:	a031                	j	ffffffffc02056ee <strncmp+0x10>
        n --, s1 ++, s2 ++;
ffffffffc02056e4:	0505                	addi	a0,a0,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02056e6:	00e79a63          	bne	a5,a4,ffffffffc02056fa <strncmp+0x1c>
ffffffffc02056ea:	00b60b63          	beq	a2,a1,ffffffffc0205700 <strncmp+0x22>
ffffffffc02056ee:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc02056f2:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02056f4:	fff5c703          	lbu	a4,-1(a1)
ffffffffc02056f8:	f7f5                	bnez	a5,ffffffffc02056e4 <strncmp+0x6>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02056fa:	40e7853b          	subw	a0,a5,a4
}
ffffffffc02056fe:	8082                	ret
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0205700:	4501                	li	a0,0
ffffffffc0205702:	8082                	ret

ffffffffc0205704 <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc0205704:	00054783          	lbu	a5,0(a0)
ffffffffc0205708:	c799                	beqz	a5,ffffffffc0205716 <strchr+0x12>
        if (*s == c) {
ffffffffc020570a:	00f58763          	beq	a1,a5,ffffffffc0205718 <strchr+0x14>
    while (*s != '\0') {
ffffffffc020570e:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc0205712:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc0205714:	fbfd                	bnez	a5,ffffffffc020570a <strchr+0x6>
    }
    return NULL;
ffffffffc0205716:	4501                	li	a0,0
}
ffffffffc0205718:	8082                	ret

ffffffffc020571a <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc020571a:	ca01                	beqz	a2,ffffffffc020572a <memset+0x10>
ffffffffc020571c:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc020571e:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc0205720:	0785                	addi	a5,a5,1
ffffffffc0205722:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc0205726:	fec79de3          	bne	a5,a2,ffffffffc0205720 <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc020572a:	8082                	ret

ffffffffc020572c <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc020572c:	ca19                	beqz	a2,ffffffffc0205742 <memcpy+0x16>
ffffffffc020572e:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc0205730:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc0205732:	0005c703          	lbu	a4,0(a1)
ffffffffc0205736:	0585                	addi	a1,a1,1
ffffffffc0205738:	0785                	addi	a5,a5,1
ffffffffc020573a:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc020573e:	fec59ae3          	bne	a1,a2,ffffffffc0205732 <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc0205742:	8082                	ret
