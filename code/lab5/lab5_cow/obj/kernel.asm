
bin/kernel:     file format elf64-littleriscv


Disassembly of section .text:

ffffffffc0200000 <kern_entry>:
    .globl kern_entry
kern_entry:
    # a0: hartid
    # a1: dtb physical address
    # save hartid and dtb address
    la t0, boot_hartid
ffffffffc0200000:	0000c297          	auipc	t0,0xc
ffffffffc0200004:	00028293          	mv	t0,t0
    sd a0, 0(t0)
ffffffffc0200008:	00a2b023          	sd	a0,0(t0) # ffffffffc020c000 <boot_hartid>
    la t0, boot_dtb
ffffffffc020000c:	0000c297          	auipc	t0,0xc
ffffffffc0200010:	ffc28293          	addi	t0,t0,-4 # ffffffffc020c008 <boot_dtb>
    sd a1, 0(t0)
ffffffffc0200014:	00b2b023          	sd	a1,0(t0)
    # t0 := 三级页表的虚拟地址
    lui     t0, %hi(boot_page_table_sv39)
ffffffffc0200018:	c020b2b7          	lui	t0,0xc020b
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
ffffffffc020003c:	c020b137          	lui	sp,0xc020b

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
ffffffffc020004a:	000b4517          	auipc	a0,0xb4
ffffffffc020004e:	d0e50513          	addi	a0,a0,-754 # ffffffffc02b3d58 <buf>
ffffffffc0200052:	000b8617          	auipc	a2,0xb8
ffffffffc0200056:	1b260613          	addi	a2,a2,434 # ffffffffc02b8204 <end>
{
ffffffffc020005a:	1141                	addi	sp,sp,-16
    memset(edata, 0, end - edata);
ffffffffc020005c:	8e09                	sub	a2,a2,a0
ffffffffc020005e:	4581                	li	a1,0
{
ffffffffc0200060:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc0200062:	1c0060ef          	jal	ra,ffffffffc0206222 <memset>
    dtb_init();
ffffffffc0200066:	558000ef          	jal	ra,ffffffffc02005be <dtb_init>
    cons_init(); // init the console
ffffffffc020006a:	4e2000ef          	jal	ra,ffffffffc020054c <cons_init>

    const char *message = "(THU.CST) os is loading ...";
    cprintf("%s\n\n", message);
ffffffffc020006e:	00006597          	auipc	a1,0x6
ffffffffc0200072:	1e258593          	addi	a1,a1,482 # ffffffffc0206250 <etext+0x4>
ffffffffc0200076:	00006517          	auipc	a0,0x6
ffffffffc020007a:	1fa50513          	addi	a0,a0,506 # ffffffffc0206270 <etext+0x24>
ffffffffc020007e:	116000ef          	jal	ra,ffffffffc0200194 <cprintf>

    print_kerninfo();
ffffffffc0200082:	15a000ef          	jal	ra,ffffffffc02001dc <print_kerninfo>

    // grade_backtrace();

    pmm_init(); // init physical memory management
ffffffffc0200086:	771020ef          	jal	ra,ffffffffc0202ff6 <pmm_init>

    pic_init(); // init interrupt controller
ffffffffc020008a:	0f1000ef          	jal	ra,ffffffffc020097a <pic_init>
    idt_init(); // init interrupt descriptor table
ffffffffc020008e:	0ef000ef          	jal	ra,ffffffffc020097c <idt_init>

    vmm_init();  // init virtual memory management
ffffffffc0200092:	402040ef          	jal	ra,ffffffffc0204494 <vmm_init>
    proc_init(); // init process table
ffffffffc0200096:	6c9040ef          	jal	ra,ffffffffc0204f5e <proc_init>

    clock_init();  // init clock interrupt
ffffffffc020009a:	460000ef          	jal	ra,ffffffffc02004fa <clock_init>
    intr_enable(); // enable irq interrupt
ffffffffc020009e:	0d1000ef          	jal	ra,ffffffffc020096e <intr_enable>

    cpu_idle(); // run idle process
ffffffffc02000a2:	29b050ef          	jal	ra,ffffffffc0205b3c <cpu_idle>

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
ffffffffc02000bc:	00006517          	auipc	a0,0x6
ffffffffc02000c0:	1bc50513          	addi	a0,a0,444 # ffffffffc0206278 <etext+0x2c>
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
ffffffffc02000d2:	000b4b97          	auipc	s7,0xb4
ffffffffc02000d6:	c86b8b93          	addi	s7,s7,-890 # ffffffffc02b3d58 <buf>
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
ffffffffc020012e:	000b4517          	auipc	a0,0xb4
ffffffffc0200132:	c2a50513          	addi	a0,a0,-982 # ffffffffc02b3d58 <buf>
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
ffffffffc0200188:	477050ef          	jal	ra,ffffffffc0205dfe <vprintfmt>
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
ffffffffc0200196:	02810313          	addi	t1,sp,40 # ffffffffc020b028 <boot_page_table_sv39+0x28>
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
ffffffffc02001be:	441050ef          	jal	ra,ffffffffc0205dfe <vprintfmt>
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
ffffffffc02001de:	00006517          	auipc	a0,0x6
ffffffffc02001e2:	0a250513          	addi	a0,a0,162 # ffffffffc0206280 <etext+0x34>
{
ffffffffc02001e6:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc02001e8:	fadff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  entry  0x%08x (virtual)\n", kern_init);
ffffffffc02001ec:	00000597          	auipc	a1,0x0
ffffffffc02001f0:	e5e58593          	addi	a1,a1,-418 # ffffffffc020004a <kern_init>
ffffffffc02001f4:	00006517          	auipc	a0,0x6
ffffffffc02001f8:	0ac50513          	addi	a0,a0,172 # ffffffffc02062a0 <etext+0x54>
ffffffffc02001fc:	f99ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  etext  0x%08x (virtual)\n", etext);
ffffffffc0200200:	00006597          	auipc	a1,0x6
ffffffffc0200204:	04c58593          	addi	a1,a1,76 # ffffffffc020624c <etext>
ffffffffc0200208:	00006517          	auipc	a0,0x6
ffffffffc020020c:	0b850513          	addi	a0,a0,184 # ffffffffc02062c0 <etext+0x74>
ffffffffc0200210:	f85ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  edata  0x%08x (virtual)\n", edata);
ffffffffc0200214:	000b4597          	auipc	a1,0xb4
ffffffffc0200218:	b4458593          	addi	a1,a1,-1212 # ffffffffc02b3d58 <buf>
ffffffffc020021c:	00006517          	auipc	a0,0x6
ffffffffc0200220:	0c450513          	addi	a0,a0,196 # ffffffffc02062e0 <etext+0x94>
ffffffffc0200224:	f71ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  end    0x%08x (virtual)\n", end);
ffffffffc0200228:	000b8597          	auipc	a1,0xb8
ffffffffc020022c:	fdc58593          	addi	a1,a1,-36 # ffffffffc02b8204 <end>
ffffffffc0200230:	00006517          	auipc	a0,0x6
ffffffffc0200234:	0d050513          	addi	a0,a0,208 # ffffffffc0206300 <etext+0xb4>
ffffffffc0200238:	f5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc020023c:	000b8597          	auipc	a1,0xb8
ffffffffc0200240:	3c758593          	addi	a1,a1,967 # ffffffffc02b8603 <end+0x3ff>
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
ffffffffc020025e:	00006517          	auipc	a0,0x6
ffffffffc0200262:	0c250513          	addi	a0,a0,194 # ffffffffc0206320 <etext+0xd4>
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
ffffffffc020026c:	00006617          	auipc	a2,0x6
ffffffffc0200270:	0e460613          	addi	a2,a2,228 # ffffffffc0206350 <etext+0x104>
ffffffffc0200274:	04f00593          	li	a1,79
ffffffffc0200278:	00006517          	auipc	a0,0x6
ffffffffc020027c:	0f050513          	addi	a0,a0,240 # ffffffffc0206368 <etext+0x11c>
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
ffffffffc0200288:	00006617          	auipc	a2,0x6
ffffffffc020028c:	0f860613          	addi	a2,a2,248 # ffffffffc0206380 <etext+0x134>
ffffffffc0200290:	00006597          	auipc	a1,0x6
ffffffffc0200294:	11058593          	addi	a1,a1,272 # ffffffffc02063a0 <etext+0x154>
ffffffffc0200298:	00006517          	auipc	a0,0x6
ffffffffc020029c:	11050513          	addi	a0,a0,272 # ffffffffc02063a8 <etext+0x15c>
{
ffffffffc02002a0:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc02002a2:	ef3ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002a6:	00006617          	auipc	a2,0x6
ffffffffc02002aa:	11260613          	addi	a2,a2,274 # ffffffffc02063b8 <etext+0x16c>
ffffffffc02002ae:	00006597          	auipc	a1,0x6
ffffffffc02002b2:	13258593          	addi	a1,a1,306 # ffffffffc02063e0 <etext+0x194>
ffffffffc02002b6:	00006517          	auipc	a0,0x6
ffffffffc02002ba:	0f250513          	addi	a0,a0,242 # ffffffffc02063a8 <etext+0x15c>
ffffffffc02002be:	ed7ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02002c2:	00006617          	auipc	a2,0x6
ffffffffc02002c6:	12e60613          	addi	a2,a2,302 # ffffffffc02063f0 <etext+0x1a4>
ffffffffc02002ca:	00006597          	auipc	a1,0x6
ffffffffc02002ce:	14658593          	addi	a1,a1,326 # ffffffffc0206410 <etext+0x1c4>
ffffffffc02002d2:	00006517          	auipc	a0,0x6
ffffffffc02002d6:	0d650513          	addi	a0,a0,214 # ffffffffc02063a8 <etext+0x15c>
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
ffffffffc020030c:	00006517          	auipc	a0,0x6
ffffffffc0200310:	11450513          	addi	a0,a0,276 # ffffffffc0206420 <etext+0x1d4>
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
ffffffffc020032e:	00006517          	auipc	a0,0x6
ffffffffc0200332:	11a50513          	addi	a0,a0,282 # ffffffffc0206448 <etext+0x1fc>
ffffffffc0200336:	e5fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (tf != NULL)
ffffffffc020033a:	000b8563          	beqz	s7,ffffffffc0200344 <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc020033e:	855e                	mv	a0,s7
ffffffffc0200340:	025000ef          	jal	ra,ffffffffc0200b64 <print_trapframe>
ffffffffc0200344:	00006c17          	auipc	s8,0x6
ffffffffc0200348:	174c0c13          	addi	s8,s8,372 # ffffffffc02064b8 <commands>
        if ((buf = readline("K> ")) != NULL)
ffffffffc020034c:	00006917          	auipc	s2,0x6
ffffffffc0200350:	12490913          	addi	s2,s2,292 # ffffffffc0206470 <etext+0x224>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL)
ffffffffc0200354:	00006497          	auipc	s1,0x6
ffffffffc0200358:	12448493          	addi	s1,s1,292 # ffffffffc0206478 <etext+0x22c>
        if (argc == MAXARGS - 1)
ffffffffc020035c:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc020035e:	00006b17          	auipc	s6,0x6
ffffffffc0200362:	122b0b13          	addi	s6,s6,290 # ffffffffc0206480 <etext+0x234>
        argv[argc++] = buf;
ffffffffc0200366:	00006a17          	auipc	s4,0x6
ffffffffc020036a:	03aa0a13          	addi	s4,s4,58 # ffffffffc02063a0 <etext+0x154>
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
ffffffffc0200388:	00006d17          	auipc	s10,0x6
ffffffffc020038c:	130d0d13          	addi	s10,s10,304 # ffffffffc02064b8 <commands>
        argv[argc++] = buf;
ffffffffc0200390:	8552                	mv	a0,s4
    for (i = 0; i < NCOMMANDS; i++)
ffffffffc0200392:	4401                	li	s0,0
ffffffffc0200394:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0)
ffffffffc0200396:	633050ef          	jal	ra,ffffffffc02061c8 <strcmp>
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
ffffffffc02003aa:	61f050ef          	jal	ra,ffffffffc02061c8 <strcmp>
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
ffffffffc02003e8:	625050ef          	jal	ra,ffffffffc020620c <strchr>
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
ffffffffc0200426:	5e7050ef          	jal	ra,ffffffffc020620c <strchr>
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
ffffffffc0200440:	00006517          	auipc	a0,0x6
ffffffffc0200444:	06050513          	addi	a0,a0,96 # ffffffffc02064a0 <etext+0x254>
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
ffffffffc020044e:	000b8317          	auipc	t1,0xb8
ffffffffc0200452:	d3230313          	addi	t1,t1,-718 # ffffffffc02b8180 <is_panic>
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
ffffffffc020047c:	00006517          	auipc	a0,0x6
ffffffffc0200480:	08450513          	addi	a0,a0,132 # ffffffffc0206500 <commands+0x48>
    va_start(ap, fmt);
ffffffffc0200484:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200486:	d0fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    vcprintf(fmt, ap);
ffffffffc020048a:	65a2                	ld	a1,8(sp)
ffffffffc020048c:	8522                	mv	a0,s0
ffffffffc020048e:	ce7ff0ef          	jal	ra,ffffffffc0200174 <vcprintf>
    cprintf("\n");
ffffffffc0200492:	00007517          	auipc	a0,0x7
ffffffffc0200496:	5ee50513          	addi	a0,a0,1518 # ffffffffc0207a80 <default_pmm_manager+0x508>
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
ffffffffc02004c6:	00006517          	auipc	a0,0x6
ffffffffc02004ca:	05a50513          	addi	a0,a0,90 # ffffffffc0206520 <commands+0x68>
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
ffffffffc02004e6:	00007517          	auipc	a0,0x7
ffffffffc02004ea:	59a50513          	addi	a0,a0,1434 # ffffffffc0207a80 <default_pmm_manager+0x508>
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
ffffffffc02004fc:	6a078793          	addi	a5,a5,1696 # 186a0 <_binary_obj___user_cowtest_out_size+0xbc98>
ffffffffc0200500:	000b8717          	auipc	a4,0xb8
ffffffffc0200504:	c8f73823          	sd	a5,-880(a4) # ffffffffc02b8190 <timebase>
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
ffffffffc0200520:	00006517          	auipc	a0,0x6
ffffffffc0200524:	02050513          	addi	a0,a0,32 # ffffffffc0206540 <commands+0x88>
    ticks = 0;
ffffffffc0200528:	000b8797          	auipc	a5,0xb8
ffffffffc020052c:	c607b023          	sd	zero,-928(a5) # ffffffffc02b8188 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc0200530:	b195                	j	ffffffffc0200194 <cprintf>

ffffffffc0200532 <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200532:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200536:	000b8797          	auipc	a5,0xb8
ffffffffc020053a:	c5a7b783          	ld	a5,-934(a5) # ffffffffc02b8190 <timebase>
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
ffffffffc02005c0:	00006517          	auipc	a0,0x6
ffffffffc02005c4:	fa050513          	addi	a0,a0,-96 # ffffffffc0206560 <commands+0xa8>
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
ffffffffc02005e6:	0000c597          	auipc	a1,0xc
ffffffffc02005ea:	a1a5b583          	ld	a1,-1510(a1) # ffffffffc020c000 <boot_hartid>
ffffffffc02005ee:	00006517          	auipc	a0,0x6
ffffffffc02005f2:	f8250513          	addi	a0,a0,-126 # ffffffffc0206570 <commands+0xb8>
ffffffffc02005f6:	b9fff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02005fa:	0000c417          	auipc	s0,0xc
ffffffffc02005fe:	a0e40413          	addi	s0,s0,-1522 # ffffffffc020c008 <boot_dtb>
ffffffffc0200602:	600c                	ld	a1,0(s0)
ffffffffc0200604:	00006517          	auipc	a0,0x6
ffffffffc0200608:	f7c50513          	addi	a0,a0,-132 # ffffffffc0206580 <commands+0xc8>
ffffffffc020060c:	b89ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc0200610:	00043a03          	ld	s4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc0200614:	00006517          	auipc	a0,0x6
ffffffffc0200618:	f8450513          	addi	a0,a0,-124 # ffffffffc0206598 <commands+0xe0>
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
ffffffffc020065c:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfe27ce9>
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
ffffffffc02006ce:	00006917          	auipc	s2,0x6
ffffffffc02006d2:	f1a90913          	addi	s2,s2,-230 # ffffffffc02065e8 <commands+0x130>
ffffffffc02006d6:	49bd                	li	s3,15
        switch (token) {
ffffffffc02006d8:	4d91                	li	s11,4
ffffffffc02006da:	4d05                	li	s10,1
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02006dc:	00006497          	auipc	s1,0x6
ffffffffc02006e0:	f0448493          	addi	s1,s1,-252 # ffffffffc02065e0 <commands+0x128>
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
ffffffffc0200730:	00006517          	auipc	a0,0x6
ffffffffc0200734:	f3050513          	addi	a0,a0,-208 # ffffffffc0206660 <commands+0x1a8>
ffffffffc0200738:	a5dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc020073c:	00006517          	auipc	a0,0x6
ffffffffc0200740:	f5c50513          	addi	a0,a0,-164 # ffffffffc0206698 <commands+0x1e0>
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
ffffffffc020077c:	00006517          	auipc	a0,0x6
ffffffffc0200780:	e3c50513          	addi	a0,a0,-452 # ffffffffc02065b8 <commands+0x100>
}
ffffffffc0200784:	6109                	addi	sp,sp,128
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200786:	b439                	j	ffffffffc0200194 <cprintf>
                int name_len = strlen(name);
ffffffffc0200788:	8556                	mv	a0,s5
ffffffffc020078a:	1f7050ef          	jal	ra,ffffffffc0206180 <strlen>
ffffffffc020078e:	8a2a                	mv	s4,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200790:	4619                	li	a2,6
ffffffffc0200792:	85a6                	mv	a1,s1
ffffffffc0200794:	8556                	mv	a0,s5
                int name_len = strlen(name);
ffffffffc0200796:	2a01                	sext.w	s4,s4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200798:	24f050ef          	jal	ra,ffffffffc02061e6 <strncmp>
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
ffffffffc020082e:	19b050ef          	jal	ra,ffffffffc02061c8 <strcmp>
ffffffffc0200832:	66a2                	ld	a3,8(sp)
ffffffffc0200834:	f94d                	bnez	a0,ffffffffc02007e6 <dtb_init+0x228>
ffffffffc0200836:	fb59f8e3          	bgeu	s3,s5,ffffffffc02007e6 <dtb_init+0x228>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc020083a:	00ca3783          	ld	a5,12(s4)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc020083e:	014a3703          	ld	a4,20(s4)
        cprintf("Physical Memory from DTB:\n");
ffffffffc0200842:	00006517          	auipc	a0,0x6
ffffffffc0200846:	dae50513          	addi	a0,a0,-594 # ffffffffc02065f0 <commands+0x138>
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
ffffffffc0200910:	00006517          	auipc	a0,0x6
ffffffffc0200914:	d0050513          	addi	a0,a0,-768 # ffffffffc0206610 <commands+0x158>
ffffffffc0200918:	87dff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc020091c:	014b5613          	srli	a2,s6,0x14
ffffffffc0200920:	85da                	mv	a1,s6
ffffffffc0200922:	00006517          	auipc	a0,0x6
ffffffffc0200926:	d0650513          	addi	a0,a0,-762 # ffffffffc0206628 <commands+0x170>
ffffffffc020092a:	86bff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc020092e:	008b05b3          	add	a1,s6,s0
ffffffffc0200932:	15fd                	addi	a1,a1,-1
ffffffffc0200934:	00006517          	auipc	a0,0x6
ffffffffc0200938:	d1450513          	addi	a0,a0,-748 # ffffffffc0206648 <commands+0x190>
ffffffffc020093c:	859ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("DTB init completed\n");
ffffffffc0200940:	00006517          	auipc	a0,0x6
ffffffffc0200944:	d5850513          	addi	a0,a0,-680 # ffffffffc0206698 <commands+0x1e0>
        memory_base = mem_base;
ffffffffc0200948:	000b8797          	auipc	a5,0xb8
ffffffffc020094c:	8487b823          	sd	s0,-1968(a5) # ffffffffc02b8198 <memory_base>
        memory_size = mem_size;
ffffffffc0200950:	000b8797          	auipc	a5,0xb8
ffffffffc0200954:	8567b823          	sd	s6,-1968(a5) # ffffffffc02b81a0 <memory_size>
    cprintf("DTB init completed\n");
ffffffffc0200958:	b3f5                	j	ffffffffc0200744 <dtb_init+0x186>

ffffffffc020095a <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc020095a:	000b8517          	auipc	a0,0xb8
ffffffffc020095e:	83e53503          	ld	a0,-1986(a0) # ffffffffc02b8198 <memory_base>
ffffffffc0200962:	8082                	ret

ffffffffc0200964 <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc0200964:	000b8517          	auipc	a0,0xb8
ffffffffc0200968:	83c53503          	ld	a0,-1988(a0) # ffffffffc02b81a0 <memory_size>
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
ffffffffc0200984:	4dc78793          	addi	a5,a5,1244 # ffffffffc0200e5c <__alltraps>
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
ffffffffc020099e:	00006517          	auipc	a0,0x6
ffffffffc02009a2:	d1250513          	addi	a0,a0,-750 # ffffffffc02066b0 <commands+0x1f8>
{
ffffffffc02009a6:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc02009a8:	fecff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc02009ac:	640c                	ld	a1,8(s0)
ffffffffc02009ae:	00006517          	auipc	a0,0x6
ffffffffc02009b2:	d1a50513          	addi	a0,a0,-742 # ffffffffc02066c8 <commands+0x210>
ffffffffc02009b6:	fdeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc02009ba:	680c                	ld	a1,16(s0)
ffffffffc02009bc:	00006517          	auipc	a0,0x6
ffffffffc02009c0:	d2450513          	addi	a0,a0,-732 # ffffffffc02066e0 <commands+0x228>
ffffffffc02009c4:	fd0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc02009c8:	6c0c                	ld	a1,24(s0)
ffffffffc02009ca:	00006517          	auipc	a0,0x6
ffffffffc02009ce:	d2e50513          	addi	a0,a0,-722 # ffffffffc02066f8 <commands+0x240>
ffffffffc02009d2:	fc2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc02009d6:	700c                	ld	a1,32(s0)
ffffffffc02009d8:	00006517          	auipc	a0,0x6
ffffffffc02009dc:	d3850513          	addi	a0,a0,-712 # ffffffffc0206710 <commands+0x258>
ffffffffc02009e0:	fb4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc02009e4:	740c                	ld	a1,40(s0)
ffffffffc02009e6:	00006517          	auipc	a0,0x6
ffffffffc02009ea:	d4250513          	addi	a0,a0,-702 # ffffffffc0206728 <commands+0x270>
ffffffffc02009ee:	fa6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02009f2:	780c                	ld	a1,48(s0)
ffffffffc02009f4:	00006517          	auipc	a0,0x6
ffffffffc02009f8:	d4c50513          	addi	a0,a0,-692 # ffffffffc0206740 <commands+0x288>
ffffffffc02009fc:	f98ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc0200a00:	7c0c                	ld	a1,56(s0)
ffffffffc0200a02:	00006517          	auipc	a0,0x6
ffffffffc0200a06:	d5650513          	addi	a0,a0,-682 # ffffffffc0206758 <commands+0x2a0>
ffffffffc0200a0a:	f8aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc0200a0e:	602c                	ld	a1,64(s0)
ffffffffc0200a10:	00006517          	auipc	a0,0x6
ffffffffc0200a14:	d6050513          	addi	a0,a0,-672 # ffffffffc0206770 <commands+0x2b8>
ffffffffc0200a18:	f7cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc0200a1c:	642c                	ld	a1,72(s0)
ffffffffc0200a1e:	00006517          	auipc	a0,0x6
ffffffffc0200a22:	d6a50513          	addi	a0,a0,-662 # ffffffffc0206788 <commands+0x2d0>
ffffffffc0200a26:	f6eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc0200a2a:	682c                	ld	a1,80(s0)
ffffffffc0200a2c:	00006517          	auipc	a0,0x6
ffffffffc0200a30:	d7450513          	addi	a0,a0,-652 # ffffffffc02067a0 <commands+0x2e8>
ffffffffc0200a34:	f60ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc0200a38:	6c2c                	ld	a1,88(s0)
ffffffffc0200a3a:	00006517          	auipc	a0,0x6
ffffffffc0200a3e:	d7e50513          	addi	a0,a0,-642 # ffffffffc02067b8 <commands+0x300>
ffffffffc0200a42:	f52ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc0200a46:	702c                	ld	a1,96(s0)
ffffffffc0200a48:	00006517          	auipc	a0,0x6
ffffffffc0200a4c:	d8850513          	addi	a0,a0,-632 # ffffffffc02067d0 <commands+0x318>
ffffffffc0200a50:	f44ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc0200a54:	742c                	ld	a1,104(s0)
ffffffffc0200a56:	00006517          	auipc	a0,0x6
ffffffffc0200a5a:	d9250513          	addi	a0,a0,-622 # ffffffffc02067e8 <commands+0x330>
ffffffffc0200a5e:	f36ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc0200a62:	782c                	ld	a1,112(s0)
ffffffffc0200a64:	00006517          	auipc	a0,0x6
ffffffffc0200a68:	d9c50513          	addi	a0,a0,-612 # ffffffffc0206800 <commands+0x348>
ffffffffc0200a6c:	f28ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc0200a70:	7c2c                	ld	a1,120(s0)
ffffffffc0200a72:	00006517          	auipc	a0,0x6
ffffffffc0200a76:	da650513          	addi	a0,a0,-602 # ffffffffc0206818 <commands+0x360>
ffffffffc0200a7a:	f1aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200a7e:	604c                	ld	a1,128(s0)
ffffffffc0200a80:	00006517          	auipc	a0,0x6
ffffffffc0200a84:	db050513          	addi	a0,a0,-592 # ffffffffc0206830 <commands+0x378>
ffffffffc0200a88:	f0cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200a8c:	644c                	ld	a1,136(s0)
ffffffffc0200a8e:	00006517          	auipc	a0,0x6
ffffffffc0200a92:	dba50513          	addi	a0,a0,-582 # ffffffffc0206848 <commands+0x390>
ffffffffc0200a96:	efeff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200a9a:	684c                	ld	a1,144(s0)
ffffffffc0200a9c:	00006517          	auipc	a0,0x6
ffffffffc0200aa0:	dc450513          	addi	a0,a0,-572 # ffffffffc0206860 <commands+0x3a8>
ffffffffc0200aa4:	ef0ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200aa8:	6c4c                	ld	a1,152(s0)
ffffffffc0200aaa:	00006517          	auipc	a0,0x6
ffffffffc0200aae:	dce50513          	addi	a0,a0,-562 # ffffffffc0206878 <commands+0x3c0>
ffffffffc0200ab2:	ee2ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200ab6:	704c                	ld	a1,160(s0)
ffffffffc0200ab8:	00006517          	auipc	a0,0x6
ffffffffc0200abc:	dd850513          	addi	a0,a0,-552 # ffffffffc0206890 <commands+0x3d8>
ffffffffc0200ac0:	ed4ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc0200ac4:	744c                	ld	a1,168(s0)
ffffffffc0200ac6:	00006517          	auipc	a0,0x6
ffffffffc0200aca:	de250513          	addi	a0,a0,-542 # ffffffffc02068a8 <commands+0x3f0>
ffffffffc0200ace:	ec6ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc0200ad2:	784c                	ld	a1,176(s0)
ffffffffc0200ad4:	00006517          	auipc	a0,0x6
ffffffffc0200ad8:	dec50513          	addi	a0,a0,-532 # ffffffffc02068c0 <commands+0x408>
ffffffffc0200adc:	eb8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc0200ae0:	7c4c                	ld	a1,184(s0)
ffffffffc0200ae2:	00006517          	auipc	a0,0x6
ffffffffc0200ae6:	df650513          	addi	a0,a0,-522 # ffffffffc02068d8 <commands+0x420>
ffffffffc0200aea:	eaaff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc0200aee:	606c                	ld	a1,192(s0)
ffffffffc0200af0:	00006517          	auipc	a0,0x6
ffffffffc0200af4:	e0050513          	addi	a0,a0,-512 # ffffffffc02068f0 <commands+0x438>
ffffffffc0200af8:	e9cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc0200afc:	646c                	ld	a1,200(s0)
ffffffffc0200afe:	00006517          	auipc	a0,0x6
ffffffffc0200b02:	e0a50513          	addi	a0,a0,-502 # ffffffffc0206908 <commands+0x450>
ffffffffc0200b06:	e8eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc0200b0a:	686c                	ld	a1,208(s0)
ffffffffc0200b0c:	00006517          	auipc	a0,0x6
ffffffffc0200b10:	e1450513          	addi	a0,a0,-492 # ffffffffc0206920 <commands+0x468>
ffffffffc0200b14:	e80ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc0200b18:	6c6c                	ld	a1,216(s0)
ffffffffc0200b1a:	00006517          	auipc	a0,0x6
ffffffffc0200b1e:	e1e50513          	addi	a0,a0,-482 # ffffffffc0206938 <commands+0x480>
ffffffffc0200b22:	e72ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc0200b26:	706c                	ld	a1,224(s0)
ffffffffc0200b28:	00006517          	auipc	a0,0x6
ffffffffc0200b2c:	e2850513          	addi	a0,a0,-472 # ffffffffc0206950 <commands+0x498>
ffffffffc0200b30:	e64ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc0200b34:	746c                	ld	a1,232(s0)
ffffffffc0200b36:	00006517          	auipc	a0,0x6
ffffffffc0200b3a:	e3250513          	addi	a0,a0,-462 # ffffffffc0206968 <commands+0x4b0>
ffffffffc0200b3e:	e56ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc0200b42:	786c                	ld	a1,240(s0)
ffffffffc0200b44:	00006517          	auipc	a0,0x6
ffffffffc0200b48:	e3c50513          	addi	a0,a0,-452 # ffffffffc0206980 <commands+0x4c8>
ffffffffc0200b4c:	e48ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b50:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200b52:	6402                	ld	s0,0(sp)
ffffffffc0200b54:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200b56:	00006517          	auipc	a0,0x6
ffffffffc0200b5a:	e4250513          	addi	a0,a0,-446 # ffffffffc0206998 <commands+0x4e0>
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
ffffffffc0200b6c:	00006517          	auipc	a0,0x6
ffffffffc0200b70:	e4450513          	addi	a0,a0,-444 # ffffffffc02069b0 <commands+0x4f8>
{
ffffffffc0200b74:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200b76:	e1eff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200b7a:	8522                	mv	a0,s0
ffffffffc0200b7c:	e1bff0ef          	jal	ra,ffffffffc0200996 <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200b80:	10043583          	ld	a1,256(s0)
ffffffffc0200b84:	00006517          	auipc	a0,0x6
ffffffffc0200b88:	e4450513          	addi	a0,a0,-444 # ffffffffc02069c8 <commands+0x510>
ffffffffc0200b8c:	e08ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200b90:	10843583          	ld	a1,264(s0)
ffffffffc0200b94:	00006517          	auipc	a0,0x6
ffffffffc0200b98:	e4c50513          	addi	a0,a0,-436 # ffffffffc02069e0 <commands+0x528>
ffffffffc0200b9c:	df8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  tval 0x%08x\n", tf->tval);
ffffffffc0200ba0:	11043583          	ld	a1,272(s0)
ffffffffc0200ba4:	00006517          	auipc	a0,0x6
ffffffffc0200ba8:	e5450513          	addi	a0,a0,-428 # ffffffffc02069f8 <commands+0x540>
ffffffffc0200bac:	de8ff0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb0:	11843583          	ld	a1,280(s0)
}
ffffffffc0200bb4:	6402                	ld	s0,0(sp)
ffffffffc0200bb6:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200bb8:	00006517          	auipc	a0,0x6
ffffffffc0200bbc:	e5050513          	addi	a0,a0,-432 # ffffffffc0206a08 <commands+0x550>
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
ffffffffc0200bdc:	00006697          	auipc	a3,0x6
ffffffffc0200be0:	f6c68693          	addi	a3,a3,-148 # ffffffffc0206b48 <commands+0x690>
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
ffffffffc0200bf2:	00006517          	auipc	a0,0x6
ffffffffc0200bf6:	f3650513          	addi	a0,a0,-202 # ffffffffc0206b28 <commands+0x670>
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
ffffffffc0200c0c:	00006517          	auipc	a0,0x6
ffffffffc0200c10:	e2450513          	addi	a0,a0,-476 # ffffffffc0206a30 <commands+0x578>
}
ffffffffc0200c14:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c16:	d7eff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c1a:	6402                	ld	s0,0(sp)
ffffffffc0200c1c:	60a2                	ld	ra,8(sp)
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c1e:	00006517          	auipc	a0,0x6
ffffffffc0200c22:	e3250513          	addi	a0,a0,-462 # ffffffffc0206a50 <commands+0x598>
}
ffffffffc0200c26:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c28:	d6cff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c2c:	6402                	ld	s0,0(sp)
ffffffffc0200c2e:	60a2                	ld	ra,8(sp)
        cprintf("Machine software interrupt\n");
ffffffffc0200c30:	00006517          	auipc	a0,0x6
ffffffffc0200c34:	e4050513          	addi	a0,a0,-448 # ffffffffc0206a70 <commands+0x5b8>
}
ffffffffc0200c38:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c3a:	d5aff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c3e:	6402                	ld	s0,0(sp)
ffffffffc0200c40:	60a2                	ld	ra,8(sp)
        cprintf("User timer interrupt\n");
ffffffffc0200c42:	00006517          	auipc	a0,0x6
ffffffffc0200c46:	e4e50513          	addi	a0,a0,-434 # ffffffffc0206a90 <commands+0x5d8>
}
ffffffffc0200c4a:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c4c:	d48ff06f          	j	ffffffffc0200194 <cprintf>
        clock_set_next_event();
ffffffffc0200c50:	8e3ff0ef          	jal	ra,ffffffffc0200532 <clock_set_next_event>
        ticks++;
ffffffffc0200c54:	000b7797          	auipc	a5,0xb7
ffffffffc0200c58:	53478793          	addi	a5,a5,1332 # ffffffffc02b8188 <ticks>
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
ffffffffc0200c72:	000b7797          	auipc	a5,0xb7
ffffffffc0200c76:	5767b783          	ld	a5,1398(a5) # ffffffffc02b81e8 <current>
ffffffffc0200c7a:	4705                	li	a4,1
ffffffffc0200c7c:	ef98                	sd	a4,24(a5)
}
ffffffffc0200c7e:	0141                	addi	sp,sp,16
ffffffffc0200c80:	8082                	ret
ffffffffc0200c82:	6402                	ld	s0,0(sp)
ffffffffc0200c84:	60a2                	ld	ra,8(sp)
        cprintf("Machine timer interrupt\n");
ffffffffc0200c86:	00006517          	auipc	a0,0x6
ffffffffc0200c8a:	e2250513          	addi	a0,a0,-478 # ffffffffc0206aa8 <commands+0x5f0>
}
ffffffffc0200c8e:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200c90:	d04ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200c94:	6402                	ld	s0,0(sp)
ffffffffc0200c96:	60a2                	ld	ra,8(sp)
        cprintf("User external interrupt\n");
ffffffffc0200c98:	00006517          	auipc	a0,0x6
ffffffffc0200c9c:	e3050513          	addi	a0,a0,-464 # ffffffffc0206ac8 <commands+0x610>
}
ffffffffc0200ca0:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200ca2:	cf2ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200ca6:	6402                	ld	s0,0(sp)
ffffffffc0200ca8:	60a2                	ld	ra,8(sp)
        cprintf("Supervisor external interrupt\n");
ffffffffc0200caa:	00006517          	auipc	a0,0x6
ffffffffc0200cae:	e3e50513          	addi	a0,a0,-450 # ffffffffc0206ae8 <commands+0x630>
}
ffffffffc0200cb2:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200cb4:	ce0ff06f          	j	ffffffffc0200194 <cprintf>
}
ffffffffc0200cb8:	6402                	ld	s0,0(sp)
ffffffffc0200cba:	60a2                	ld	ra,8(sp)
        cprintf("Machine external interrupt\n");
ffffffffc0200cbc:	00006517          	auipc	a0,0x6
ffffffffc0200cc0:	e4c50513          	addi	a0,a0,-436 # ffffffffc0206b08 <commands+0x650>
}
ffffffffc0200cc4:	0141                	addi	sp,sp,16
        cprintf("Supervisor software interrupt\n");
ffffffffc0200cc6:	cceff06f          	j	ffffffffc0200194 <cprintf>
    cprintf("%d ticks\n", TICK_NUM);
ffffffffc0200cca:	06400593          	li	a1,100
ffffffffc0200cce:	00006517          	auipc	a0,0x6
ffffffffc0200cd2:	d5250513          	addi	a0,a0,-686 # ffffffffc0206a20 <commands+0x568>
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
ffffffffc0200cec:	0097ec63          	bltu	a5,s1,ffffffffc0200d04 <exception_handler+0x28>
ffffffffc0200cf0:	00006697          	auipc	a3,0x6
ffffffffc0200cf4:	ec068693          	addi	a3,a3,-320 # ffffffffc0206bb0 <commands+0x6f8>
ffffffffc0200cf8:	00249713          	slli	a4,s1,0x2
ffffffffc0200cfc:	9736                	add	a4,a4,a3
ffffffffc0200cfe:	431c                	lw	a5,0(a4)
ffffffffc0200d00:	97b6                	add	a5,a5,a3
ffffffffc0200d02:	8782                	jr	a5
            current->flags |= PF_EXITING;
        else
            print_trapframe(tf);
        break;
    default:
        print_trapframe(tf);
ffffffffc0200d04:	8522                	mv	a0,s0
        break;
    }
}
ffffffffc0200d06:	6442                	ld	s0,16(sp)
ffffffffc0200d08:	60e2                	ld	ra,24(sp)
ffffffffc0200d0a:	64a2                	ld	s1,8(sp)
ffffffffc0200d0c:	6105                	addi	sp,sp,32
        print_trapframe(tf);
ffffffffc0200d0e:	bd99                	j	ffffffffc0200b64 <print_trapframe>
ffffffffc0200d10:	000b7497          	auipc	s1,0xb7
ffffffffc0200d14:	4d848493          	addi	s1,s1,1240 # ffffffffc02b81e8 <current>
        if (current != NULL && !trap_in_kernel(tf))
ffffffffc0200d18:	6098                	ld	a4,0(s1)
ffffffffc0200d1a:	d76d                	beqz	a4,ffffffffc0200d04 <exception_handler+0x28>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200d1c:	10043783          	ld	a5,256(s0)
ffffffffc0200d20:	1007f793          	andi	a5,a5,256
        if (current != NULL && !trap_in_kernel(tf))
ffffffffc0200d24:	f3e5                	bnez	a5,ffffffffc0200d04 <exception_handler+0x28>
            current->flags |= PF_EXITING;
ffffffffc0200d26:	0b072783          	lw	a5,176(a4)
ffffffffc0200d2a:	0017e793          	ori	a5,a5,1
ffffffffc0200d2e:	0af72823          	sw	a5,176(a4)
}
ffffffffc0200d32:	60e2                	ld	ra,24(sp)
ffffffffc0200d34:	6442                	ld	s0,16(sp)
ffffffffc0200d36:	64a2                	ld	s1,8(sp)
ffffffffc0200d38:	6105                	addi	sp,sp,32
ffffffffc0200d3a:	8082                	ret
        cprintf("Illegal instruction at 0x%08x\n", tf->epc);
ffffffffc0200d3c:	10853583          	ld	a1,264(a0)
ffffffffc0200d40:	00006517          	auipc	a0,0x6
ffffffffc0200d44:	e3850513          	addi	a0,a0,-456 # ffffffffc0206b78 <commands+0x6c0>
ffffffffc0200d48:	c4cff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        tf->epc += (*(const uint16_t *)tf->epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d4c:	10843783          	ld	a5,264(s0)
ffffffffc0200d50:	468d                	li	a3,3
ffffffffc0200d52:	0007d703          	lhu	a4,0(a5)
ffffffffc0200d56:	8b0d                	andi	a4,a4,3
ffffffffc0200d58:	00d71363          	bne	a4,a3,ffffffffc0200d5e <exception_handler+0x82>
ffffffffc0200d5c:	4491                	li	s1,4
ffffffffc0200d5e:	97a6                	add	a5,a5,s1
}
ffffffffc0200d60:	60e2                	ld	ra,24(sp)
        tf->epc += (*(const uint16_t *)tf->epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d62:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200d66:	6442                	ld	s0,16(sp)
ffffffffc0200d68:	64a2                	ld	s1,8(sp)
ffffffffc0200d6a:	6105                	addi	sp,sp,32
ffffffffc0200d6c:	8082                	ret
        cprintf("Breakpoint at 0x%08x\n", tf->epc);
ffffffffc0200d6e:	10853583          	ld	a1,264(a0)
ffffffffc0200d72:	00006517          	auipc	a0,0x6
ffffffffc0200d76:	e2650513          	addi	a0,a0,-474 # ffffffffc0206b98 <commands+0x6e0>
ffffffffc0200d7a:	c1aff0ef          	jal	ra,ffffffffc0200194 <cprintf>
        tf->epc += (*(const uint16_t *)tf->epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d7e:	10843783          	ld	a5,264(s0)
ffffffffc0200d82:	460d                	li	a2,3
ffffffffc0200d84:	4691                	li	a3,4
ffffffffc0200d86:	0007d703          	lhu	a4,0(a5)
ffffffffc0200d8a:	8b0d                	andi	a4,a4,3
ffffffffc0200d8c:	00c70363          	beq	a4,a2,ffffffffc0200d92 <exception_handler+0xb6>
ffffffffc0200d90:	4689                	li	a3,2
ffffffffc0200d92:	97b6                	add	a5,a5,a3
}
ffffffffc0200d94:	60e2                	ld	ra,24(sp)
        tf->epc += (*(const uint16_t *)tf->epc & 0x3) == 0x3 ? 4 : 2;
ffffffffc0200d96:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200d9a:	6442                	ld	s0,16(sp)
ffffffffc0200d9c:	64a2                	ld	s1,8(sp)
ffffffffc0200d9e:	6105                	addi	sp,sp,32
ffffffffc0200da0:	8082                	ret
        tf->epc += 4;
ffffffffc0200da2:	10853783          	ld	a5,264(a0)
}
ffffffffc0200da6:	6442                	ld	s0,16(sp)
ffffffffc0200da8:	60e2                	ld	ra,24(sp)
ffffffffc0200daa:	64a2                	ld	s1,8(sp)
        tf->epc += 4;
ffffffffc0200dac:	0791                	addi	a5,a5,4
ffffffffc0200dae:	10f53423          	sd	a5,264(a0)
}
ffffffffc0200db2:	6105                	addi	sp,sp,32
        syscall();
ffffffffc0200db4:	7730406f          	j	ffffffffc0205d26 <syscall>
        if (current != NULL && cow_resolve(current->mm, tf->tval) == 0)
ffffffffc0200db8:	000b7497          	auipc	s1,0xb7
ffffffffc0200dbc:	43048493          	addi	s1,s1,1072 # ffffffffc02b81e8 <current>
ffffffffc0200dc0:	609c                	ld	a5,0(s1)
ffffffffc0200dc2:	d3a9                	beqz	a5,ffffffffc0200d04 <exception_handler+0x28>
ffffffffc0200dc4:	11053583          	ld	a1,272(a0)
ffffffffc0200dc8:	7788                	ld	a0,40(a5)
ffffffffc0200dca:	4ec030ef          	jal	ra,ffffffffc02042b6 <cow_resolve>
ffffffffc0200dce:	d135                	beqz	a0,ffffffffc0200d32 <exception_handler+0x56>
ffffffffc0200dd0:	b7a1                	j	ffffffffc0200d18 <exception_handler+0x3c>

ffffffffc0200dd2 <trap>:
 * trap - handles or dispatches an exception/interrupt. if and when trap() returns,
 * the code in kern/trap/trapentry.S restores the old CPU state saved in the
 * trapframe and then uses the iret instruction to return from the exception.
 * */
void trap(struct trapframe *tf)
{
ffffffffc0200dd2:	1101                	addi	sp,sp,-32
ffffffffc0200dd4:	e822                	sd	s0,16(sp)
    // dispatch based on what type of trap occurred
    //    cputs("some trap");
    if (current == NULL)
ffffffffc0200dd6:	000b7417          	auipc	s0,0xb7
ffffffffc0200dda:	41240413          	addi	s0,s0,1042 # ffffffffc02b81e8 <current>
ffffffffc0200dde:	6018                	ld	a4,0(s0)
{
ffffffffc0200de0:	ec06                	sd	ra,24(sp)
ffffffffc0200de2:	e426                	sd	s1,8(sp)
ffffffffc0200de4:	e04a                	sd	s2,0(sp)
    if ((intptr_t)tf->cause < 0)
ffffffffc0200de6:	11853683          	ld	a3,280(a0)
    if (current == NULL)
ffffffffc0200dea:	cf1d                	beqz	a4,ffffffffc0200e28 <trap+0x56>
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200dec:	10053483          	ld	s1,256(a0)
    {
        trap_dispatch(tf);
    }
    else
    {
        struct trapframe *otf = current->tf;
ffffffffc0200df0:	0a073903          	ld	s2,160(a4)
        current->tf = tf;
ffffffffc0200df4:	f348                	sd	a0,160(a4)
    return (tf->status & SSTATUS_SPP) != 0;
ffffffffc0200df6:	1004f493          	andi	s1,s1,256
    if ((intptr_t)tf->cause < 0)
ffffffffc0200dfa:	0206c463          	bltz	a3,ffffffffc0200e22 <trap+0x50>
        exception_handler(tf);
ffffffffc0200dfe:	edfff0ef          	jal	ra,ffffffffc0200cdc <exception_handler>

        bool in_kernel = trap_in_kernel(tf);

        trap_dispatch(tf);

        current->tf = otf;
ffffffffc0200e02:	601c                	ld	a5,0(s0)
ffffffffc0200e04:	0b27b023          	sd	s2,160(a5)
        if (!in_kernel)
ffffffffc0200e08:	e499                	bnez	s1,ffffffffc0200e16 <trap+0x44>
        {
            if (current->flags & PF_EXITING)
ffffffffc0200e0a:	0b07a703          	lw	a4,176(a5)
ffffffffc0200e0e:	8b05                	andi	a4,a4,1
ffffffffc0200e10:	e329                	bnez	a4,ffffffffc0200e52 <trap+0x80>
            {
                do_exit(-E_KILLED);
            }
            if (current->need_resched)
ffffffffc0200e12:	6f9c                	ld	a5,24(a5)
ffffffffc0200e14:	eb85                	bnez	a5,ffffffffc0200e44 <trap+0x72>
            {
                schedule();
            }
        }
    }
}
ffffffffc0200e16:	60e2                	ld	ra,24(sp)
ffffffffc0200e18:	6442                	ld	s0,16(sp)
ffffffffc0200e1a:	64a2                	ld	s1,8(sp)
ffffffffc0200e1c:	6902                	ld	s2,0(sp)
ffffffffc0200e1e:	6105                	addi	sp,sp,32
ffffffffc0200e20:	8082                	ret
        interrupt_handler(tf);
ffffffffc0200e22:	da5ff0ef          	jal	ra,ffffffffc0200bc6 <interrupt_handler>
ffffffffc0200e26:	bff1                	j	ffffffffc0200e02 <trap+0x30>
    if ((intptr_t)tf->cause < 0)
ffffffffc0200e28:	0006c863          	bltz	a3,ffffffffc0200e38 <trap+0x66>
}
ffffffffc0200e2c:	6442                	ld	s0,16(sp)
ffffffffc0200e2e:	60e2                	ld	ra,24(sp)
ffffffffc0200e30:	64a2                	ld	s1,8(sp)
ffffffffc0200e32:	6902                	ld	s2,0(sp)
ffffffffc0200e34:	6105                	addi	sp,sp,32
        exception_handler(tf);
ffffffffc0200e36:	b55d                	j	ffffffffc0200cdc <exception_handler>
}
ffffffffc0200e38:	6442                	ld	s0,16(sp)
ffffffffc0200e3a:	60e2                	ld	ra,24(sp)
ffffffffc0200e3c:	64a2                	ld	s1,8(sp)
ffffffffc0200e3e:	6902                	ld	s2,0(sp)
ffffffffc0200e40:	6105                	addi	sp,sp,32
        interrupt_handler(tf);
ffffffffc0200e42:	b351                	j	ffffffffc0200bc6 <interrupt_handler>
}
ffffffffc0200e44:	6442                	ld	s0,16(sp)
ffffffffc0200e46:	60e2                	ld	ra,24(sp)
ffffffffc0200e48:	64a2                	ld	s1,8(sp)
ffffffffc0200e4a:	6902                	ld	s2,0(sp)
ffffffffc0200e4c:	6105                	addi	sp,sp,32
                schedule();
ffffffffc0200e4e:	5f50406f          	j	ffffffffc0205c42 <schedule>
                do_exit(-E_KILLED);
ffffffffc0200e52:	555d                	li	a0,-9
ffffffffc0200e54:	272040ef          	jal	ra,ffffffffc02050c6 <do_exit>
            if (current->need_resched)
ffffffffc0200e58:	601c                	ld	a5,0(s0)
ffffffffc0200e5a:	bf65                	j	ffffffffc0200e12 <trap+0x40>

ffffffffc0200e5c <__alltraps>:
    LOAD x2, 2*REGBYTES(sp)
    .endm

    .globl __alltraps
__alltraps:
    SAVE_ALL
ffffffffc0200e5c:	14011173          	csrrw	sp,sscratch,sp
ffffffffc0200e60:	00011463          	bnez	sp,ffffffffc0200e68 <__alltraps+0xc>
ffffffffc0200e64:	14002173          	csrr	sp,sscratch
ffffffffc0200e68:	712d                	addi	sp,sp,-288
ffffffffc0200e6a:	e002                	sd	zero,0(sp)
ffffffffc0200e6c:	e406                	sd	ra,8(sp)
ffffffffc0200e6e:	ec0e                	sd	gp,24(sp)
ffffffffc0200e70:	f012                	sd	tp,32(sp)
ffffffffc0200e72:	f416                	sd	t0,40(sp)
ffffffffc0200e74:	f81a                	sd	t1,48(sp)
ffffffffc0200e76:	fc1e                	sd	t2,56(sp)
ffffffffc0200e78:	e0a2                	sd	s0,64(sp)
ffffffffc0200e7a:	e4a6                	sd	s1,72(sp)
ffffffffc0200e7c:	e8aa                	sd	a0,80(sp)
ffffffffc0200e7e:	ecae                	sd	a1,88(sp)
ffffffffc0200e80:	f0b2                	sd	a2,96(sp)
ffffffffc0200e82:	f4b6                	sd	a3,104(sp)
ffffffffc0200e84:	f8ba                	sd	a4,112(sp)
ffffffffc0200e86:	fcbe                	sd	a5,120(sp)
ffffffffc0200e88:	e142                	sd	a6,128(sp)
ffffffffc0200e8a:	e546                	sd	a7,136(sp)
ffffffffc0200e8c:	e94a                	sd	s2,144(sp)
ffffffffc0200e8e:	ed4e                	sd	s3,152(sp)
ffffffffc0200e90:	f152                	sd	s4,160(sp)
ffffffffc0200e92:	f556                	sd	s5,168(sp)
ffffffffc0200e94:	f95a                	sd	s6,176(sp)
ffffffffc0200e96:	fd5e                	sd	s7,184(sp)
ffffffffc0200e98:	e1e2                	sd	s8,192(sp)
ffffffffc0200e9a:	e5e6                	sd	s9,200(sp)
ffffffffc0200e9c:	e9ea                	sd	s10,208(sp)
ffffffffc0200e9e:	edee                	sd	s11,216(sp)
ffffffffc0200ea0:	f1f2                	sd	t3,224(sp)
ffffffffc0200ea2:	f5f6                	sd	t4,232(sp)
ffffffffc0200ea4:	f9fa                	sd	t5,240(sp)
ffffffffc0200ea6:	fdfe                	sd	t6,248(sp)
ffffffffc0200ea8:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200eac:	100024f3          	csrr	s1,sstatus
ffffffffc0200eb0:	14102973          	csrr	s2,sepc
ffffffffc0200eb4:	143029f3          	csrr	s3,stval
ffffffffc0200eb8:	14202a73          	csrr	s4,scause
ffffffffc0200ebc:	e822                	sd	s0,16(sp)
ffffffffc0200ebe:	e226                	sd	s1,256(sp)
ffffffffc0200ec0:	e64a                	sd	s2,264(sp)
ffffffffc0200ec2:	ea4e                	sd	s3,272(sp)
ffffffffc0200ec4:	ee52                	sd	s4,280(sp)

    #lab3:填写你在lab3中实现的代码
    # 当前 sp 指向完整 trapframe，按调用约定作为 trap(tf) 的首参数。
    move a0, sp
ffffffffc0200ec6:	850a                	mv	a0,sp
    jal trap
ffffffffc0200ec8:	f0bff0ef          	jal	ra,ffffffffc0200dd2 <trap>

ffffffffc0200ecc <__trapret>:
    # sp should be the same as before "jal trap"

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200ecc:	6492                	ld	s1,256(sp)
ffffffffc0200ece:	6932                	ld	s2,264(sp)
ffffffffc0200ed0:	1004f413          	andi	s0,s1,256
ffffffffc0200ed4:	e401                	bnez	s0,ffffffffc0200edc <__trapret+0x10>
ffffffffc0200ed6:	1200                	addi	s0,sp,288
ffffffffc0200ed8:	14041073          	csrw	sscratch,s0
ffffffffc0200edc:	10049073          	csrw	sstatus,s1
ffffffffc0200ee0:	14191073          	csrw	sepc,s2
ffffffffc0200ee4:	60a2                	ld	ra,8(sp)
ffffffffc0200ee6:	61e2                	ld	gp,24(sp)
ffffffffc0200ee8:	7202                	ld	tp,32(sp)
ffffffffc0200eea:	72a2                	ld	t0,40(sp)
ffffffffc0200eec:	7342                	ld	t1,48(sp)
ffffffffc0200eee:	73e2                	ld	t2,56(sp)
ffffffffc0200ef0:	6406                	ld	s0,64(sp)
ffffffffc0200ef2:	64a6                	ld	s1,72(sp)
ffffffffc0200ef4:	6546                	ld	a0,80(sp)
ffffffffc0200ef6:	65e6                	ld	a1,88(sp)
ffffffffc0200ef8:	7606                	ld	a2,96(sp)
ffffffffc0200efa:	76a6                	ld	a3,104(sp)
ffffffffc0200efc:	7746                	ld	a4,112(sp)
ffffffffc0200efe:	77e6                	ld	a5,120(sp)
ffffffffc0200f00:	680a                	ld	a6,128(sp)
ffffffffc0200f02:	68aa                	ld	a7,136(sp)
ffffffffc0200f04:	694a                	ld	s2,144(sp)
ffffffffc0200f06:	69ea                	ld	s3,152(sp)
ffffffffc0200f08:	7a0a                	ld	s4,160(sp)
ffffffffc0200f0a:	7aaa                	ld	s5,168(sp)
ffffffffc0200f0c:	7b4a                	ld	s6,176(sp)
ffffffffc0200f0e:	7bea                	ld	s7,184(sp)
ffffffffc0200f10:	6c0e                	ld	s8,192(sp)
ffffffffc0200f12:	6cae                	ld	s9,200(sp)
ffffffffc0200f14:	6d4e                	ld	s10,208(sp)
ffffffffc0200f16:	6dee                	ld	s11,216(sp)
ffffffffc0200f18:	7e0e                	ld	t3,224(sp)
ffffffffc0200f1a:	7eae                	ld	t4,232(sp)
ffffffffc0200f1c:	7f4e                	ld	t5,240(sp)
ffffffffc0200f1e:	7fee                	ld	t6,248(sp)
ffffffffc0200f20:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200f22:	10200073          	sret

ffffffffc0200f26 <forkrets>:
 
    .globl forkrets
forkrets:
    # set stack to this new process's trapframe
    move sp, a0
ffffffffc0200f26:	812a                	mv	sp,a0
    j __trapret
ffffffffc0200f28:	b755                	j	ffffffffc0200ecc <__trapret>

ffffffffc0200f2a <pa2page.part.0>:
{
    return page2ppn(page) << PGSHIFT;
}

static inline struct Page *
pa2page(uintptr_t pa)
ffffffffc0200f2a:	1141                	addi	sp,sp,-16
{
    if (PPN(pa) >= npage)
    {
        panic("pa2page called with invalid pa");
ffffffffc0200f2c:	00006617          	auipc	a2,0x6
ffffffffc0200f30:	cc460613          	addi	a2,a2,-828 # ffffffffc0206bf0 <commands+0x738>
ffffffffc0200f34:	06900593          	li	a1,105
ffffffffc0200f38:	00006517          	auipc	a0,0x6
ffffffffc0200f3c:	cd850513          	addi	a0,a0,-808 # ffffffffc0206c10 <commands+0x758>
pa2page(uintptr_t pa)
ffffffffc0200f40:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0200f42:	d0cff0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200f46 <drop_mm>:
    assert(mm_map(mm, UTEXT, PGSIZE, VM_READ | VM_WRITE, NULL) == 0);
    assert(mm_map(mm, UTEXT + PGSIZE, PGSIZE, VM_READ, NULL) == 0);
    return mm;
}
static void drop_mm(struct mm_struct *mm)
{
ffffffffc0200f46:	1141                	addi	sp,sp,-16
ffffffffc0200f48:	e022                	sd	s0,0(sp)
ffffffffc0200f4a:	e406                	sd	ra,8(sp)
ffffffffc0200f4c:	842a                	mv	s0,a0
    exit_mmap(mm);
ffffffffc0200f4e:	2f2030ef          	jal	ra,ffffffffc0204240 <exit_mmap>
}

static inline struct Page *
kva2page(void *kva)
{
    return pa2page(PADDR(kva));
ffffffffc0200f52:	6c14                	ld	a3,24(s0)
ffffffffc0200f54:	c02007b7          	lui	a5,0xc0200
ffffffffc0200f58:	04f6e263          	bltu	a3,a5,ffffffffc0200f9c <drop_mm+0x56>
ffffffffc0200f5c:	000b7517          	auipc	a0,0xb7
ffffffffc0200f60:	28453503          	ld	a0,644(a0) # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0200f64:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc0200f66:	82b1                	srli	a3,a3,0xc
ffffffffc0200f68:	000b7797          	auipc	a5,0xb7
ffffffffc0200f6c:	2587b783          	ld	a5,600(a5) # ffffffffc02b81c0 <npage>
ffffffffc0200f70:	04f6f263          	bgeu	a3,a5,ffffffffc0200fb4 <drop_mm+0x6e>
    return &pages[PPN(pa) - nbase];
ffffffffc0200f74:	00007517          	auipc	a0,0x7
ffffffffc0200f78:	69453503          	ld	a0,1684(a0) # ffffffffc0208608 <nbase>
ffffffffc0200f7c:	8e89                	sub	a3,a3,a0
ffffffffc0200f7e:	069a                	slli	a3,a3,0x6
    free_page(kva2page(mm->pgdir));
ffffffffc0200f80:	000b7517          	auipc	a0,0xb7
ffffffffc0200f84:	24853503          	ld	a0,584(a0) # ffffffffc02b81c8 <pages>
ffffffffc0200f88:	9536                	add	a0,a0,a3
ffffffffc0200f8a:	4585                	li	a1,1
ffffffffc0200f8c:	5fa010ef          	jal	ra,ffffffffc0202586 <free_pages>
    mm_destroy(mm);
ffffffffc0200f90:	8522                	mv	a0,s0
}
ffffffffc0200f92:	6402                	ld	s0,0(sp)
ffffffffc0200f94:	60a2                	ld	ra,8(sp)
ffffffffc0200f96:	0141                	addi	sp,sp,16
    mm_destroy(mm);
ffffffffc0200f98:	10c0306f          	j	ffffffffc02040a4 <mm_destroy>
    return pa2page(PADDR(kva));
ffffffffc0200f9c:	00006617          	auipc	a2,0x6
ffffffffc0200fa0:	c8460613          	addi	a2,a2,-892 # ffffffffc0206c20 <commands+0x768>
ffffffffc0200fa4:	07700593          	li	a1,119
ffffffffc0200fa8:	00006517          	auipc	a0,0x6
ffffffffc0200fac:	c6850513          	addi	a0,a0,-920 # ffffffffc0206c10 <commands+0x758>
ffffffffc0200fb0:	c9eff0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0200fb4:	f77ff0ef          	jal	ra,ffffffffc0200f2a <pa2page.part.0>

ffffffffc0200fb8 <pte2page.part.0>:
}

static inline struct Page *
pte2page(pte_t pte)
ffffffffc0200fb8:	1141                	addi	sp,sp,-16
{
    if (!(pte & PTE_V))
    {
        panic("pte2page called with invalid pte");
ffffffffc0200fba:	00006617          	auipc	a2,0x6
ffffffffc0200fbe:	c8e60613          	addi	a2,a2,-882 # ffffffffc0206c48 <commands+0x790>
ffffffffc0200fc2:	07f00593          	li	a1,127
ffffffffc0200fc6:	00006517          	auipc	a0,0x6
ffffffffc0200fca:	c4a50513          	addi	a0,a0,-950 # ffffffffc0206c10 <commands+0x758>
pte2page(pte_t pte)
ffffffffc0200fce:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0200fd0:	c7eff0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0200fd4 <test_mm>:
{
ffffffffc0200fd4:	1141                	addi	sp,sp,-16
ffffffffc0200fd6:	e022                	sd	s0,0(sp)
ffffffffc0200fd8:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = mm_create();
ffffffffc0200fda:	78b020ef          	jal	ra,ffffffffc0203f64 <mm_create>
ffffffffc0200fde:	842a                	mv	s0,a0
    struct Page *root = alloc_page();
ffffffffc0200fe0:	4505                	li	a0,1
ffffffffc0200fe2:	566010ef          	jal	ra,ffffffffc0202548 <alloc_pages>
    assert(mm != NULL && root != NULL);
ffffffffc0200fe6:	cc25                	beqz	s0,ffffffffc020105e <test_mm+0x8a>
ffffffffc0200fe8:	c93d                	beqz	a0,ffffffffc020105e <test_mm+0x8a>
    return page - pages + nbase;
ffffffffc0200fea:	000b7697          	auipc	a3,0xb7
ffffffffc0200fee:	1de6b683          	ld	a3,478(a3) # ffffffffc02b81c8 <pages>
ffffffffc0200ff2:	40d506b3          	sub	a3,a0,a3
ffffffffc0200ff6:	8699                	srai	a3,a3,0x6
ffffffffc0200ff8:	00007517          	auipc	a0,0x7
ffffffffc0200ffc:	61053503          	ld	a0,1552(a0) # ffffffffc0208608 <nbase>
ffffffffc0201000:	96aa                	add	a3,a3,a0
    return KADDR(page2pa(page));
ffffffffc0201002:	00c69793          	slli	a5,a3,0xc
ffffffffc0201006:	83b1                	srli	a5,a5,0xc
ffffffffc0201008:	000b7717          	auipc	a4,0xb7
ffffffffc020100c:	1b873703          	ld	a4,440(a4) # ffffffffc02b81c0 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0201010:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0201012:	0ae7f363          	bgeu	a5,a4,ffffffffc02010b8 <test_mm+0xe4>
ffffffffc0201016:	000b7517          	auipc	a0,0xb7
ffffffffc020101a:	1ca53503          	ld	a0,458(a0) # ffffffffc02b81e0 <va_pa_offset>
ffffffffc020101e:	9536                	add	a0,a0,a3
    memcpy(mm->pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0201020:	6605                	lui	a2,0x1
ffffffffc0201022:	000b7597          	auipc	a1,0xb7
ffffffffc0201026:	1965b583          	ld	a1,406(a1) # ffffffffc02b81b8 <boot_pgdir_va>
    mm->pgdir = page2kva(root);
ffffffffc020102a:	ec08                	sd	a0,24(s0)
    memcpy(mm->pgdir, boot_pgdir_va, PGSIZE);
ffffffffc020102c:	208050ef          	jal	ra,ffffffffc0206234 <memcpy>
    assert(mm_map(mm, UTEXT, PGSIZE, VM_READ | VM_WRITE, NULL) == 0);
ffffffffc0201030:	4701                	li	a4,0
ffffffffc0201032:	468d                	li	a3,3
ffffffffc0201034:	6605                	lui	a2,0x1
ffffffffc0201036:	008005b7          	lui	a1,0x800
ffffffffc020103a:	8522                	mv	a0,s0
ffffffffc020103c:	0ba030ef          	jal	ra,ffffffffc02040f6 <mm_map>
ffffffffc0201040:	ed29                	bnez	a0,ffffffffc020109a <test_mm+0xc6>
    assert(mm_map(mm, UTEXT + PGSIZE, PGSIZE, VM_READ, NULL) == 0);
ffffffffc0201042:	4701                	li	a4,0
ffffffffc0201044:	4685                	li	a3,1
ffffffffc0201046:	6605                	lui	a2,0x1
ffffffffc0201048:	008015b7          	lui	a1,0x801
ffffffffc020104c:	8522                	mv	a0,s0
ffffffffc020104e:	0a8030ef          	jal	ra,ffffffffc02040f6 <mm_map>
ffffffffc0201052:	e50d                	bnez	a0,ffffffffc020107c <test_mm+0xa8>
}
ffffffffc0201054:	60a2                	ld	ra,8(sp)
ffffffffc0201056:	8522                	mv	a0,s0
ffffffffc0201058:	6402                	ld	s0,0(sp)
ffffffffc020105a:	0141                	addi	sp,sp,16
ffffffffc020105c:	8082                	ret
    assert(mm != NULL && root != NULL);
ffffffffc020105e:	00006697          	auipc	a3,0x6
ffffffffc0201062:	c1268693          	addi	a3,a3,-1006 # ffffffffc0206c70 <commands+0x7b8>
ffffffffc0201066:	00006617          	auipc	a2,0x6
ffffffffc020106a:	c2a60613          	addi	a2,a2,-982 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020106e:	45b5                	li	a1,13
ffffffffc0201070:	00006517          	auipc	a0,0x6
ffffffffc0201074:	c3850513          	addi	a0,a0,-968 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc0201078:	bd6ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(mm_map(mm, UTEXT + PGSIZE, PGSIZE, VM_READ, NULL) == 0);
ffffffffc020107c:	00006697          	auipc	a3,0x6
ffffffffc0201080:	cac68693          	addi	a3,a3,-852 # ffffffffc0206d28 <commands+0x870>
ffffffffc0201084:	00006617          	auipc	a2,0x6
ffffffffc0201088:	c0c60613          	addi	a2,a2,-1012 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020108c:	45c5                	li	a1,17
ffffffffc020108e:	00006517          	auipc	a0,0x6
ffffffffc0201092:	c1a50513          	addi	a0,a0,-998 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc0201096:	bb8ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(mm_map(mm, UTEXT, PGSIZE, VM_READ | VM_WRITE, NULL) == 0);
ffffffffc020109a:	00006697          	auipc	a3,0x6
ffffffffc020109e:	c4e68693          	addi	a3,a3,-946 # ffffffffc0206ce8 <commands+0x830>
ffffffffc02010a2:	00006617          	auipc	a2,0x6
ffffffffc02010a6:	bee60613          	addi	a2,a2,-1042 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02010aa:	45c1                	li	a1,16
ffffffffc02010ac:	00006517          	auipc	a0,0x6
ffffffffc02010b0:	bfc50513          	addi	a0,a0,-1028 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02010b4:	b9aff0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02010b8:	00006617          	auipc	a2,0x6
ffffffffc02010bc:	c0860613          	addi	a2,a2,-1016 # ffffffffc0206cc0 <commands+0x808>
ffffffffc02010c0:	07100593          	li	a1,113
ffffffffc02010c4:	00006517          	auipc	a0,0x6
ffffffffc02010c8:	b4c50513          	addi	a0,a0,-1204 # ffffffffc0206c10 <commands+0x758>
ffffffffc02010cc:	b82ff0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02010d0 <cow_check>:
void cow_check(void)
{
ffffffffc02010d0:	7159                	addi	sp,sp,-112
ffffffffc02010d2:	f486                	sd	ra,104(sp)
ffffffffc02010d4:	eca6                	sd	s1,88(sp)
ffffffffc02010d6:	e8ca                	sd	s2,80(sp)
ffffffffc02010d8:	e4ce                	sd	s3,72(sp)
ffffffffc02010da:	f0a2                	sd	s0,96(sp)
ffffffffc02010dc:	e0d2                	sd	s4,64(sp)
ffffffffc02010de:	fc56                	sd	s5,56(sp)
ffffffffc02010e0:	f85a                	sd	s6,48(sp)
ffffffffc02010e2:	f45e                	sd	s7,40(sp)
ffffffffc02010e4:	f062                	sd	s8,32(sp)
ffffffffc02010e6:	ec66                	sd	s9,24(sp)
    struct mm_struct *a = test_mm(), *b = test_mm();
ffffffffc02010e8:	eedff0ef          	jal	ra,ffffffffc0200fd4 <test_mm>
ffffffffc02010ec:	89aa                	mv	s3,a0
ffffffffc02010ee:	ee7ff0ef          	jal	ra,ffffffffc0200fd4 <test_mm>
ffffffffc02010f2:	84aa                	mv	s1,a0
    struct Page *original = alloc_page(), *ro = alloc_page();
ffffffffc02010f4:	4505                	li	a0,1
ffffffffc02010f6:	452010ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc02010fa:	892a                	mv	s2,a0
ffffffffc02010fc:	4505                	li	a0,1
ffffffffc02010fe:	44a010ef          	jal	ra,ffffffffc0202548 <alloc_pages>
    assert(original != NULL && ro != NULL);
ffffffffc0201102:	36090863          	beqz	s2,ffffffffc0201472 <cow_check+0x3a2>
ffffffffc0201106:	8a2a                	mv	s4,a0
ffffffffc0201108:	36050563          	beqz	a0,ffffffffc0201472 <cow_check+0x3a2>
    return page - pages + nbase;
ffffffffc020110c:	000b7c17          	auipc	s8,0xb7
ffffffffc0201110:	0bcc0c13          	addi	s8,s8,188 # ffffffffc02b81c8 <pages>
ffffffffc0201114:	000c3683          	ld	a3,0(s8)
ffffffffc0201118:	00007417          	auipc	s0,0x7
ffffffffc020111c:	4f043403          	ld	s0,1264(s0) # ffffffffc0208608 <nbase>
    return KADDR(page2pa(page));
ffffffffc0201120:	000b7b17          	auipc	s6,0xb7
ffffffffc0201124:	0a0b0b13          	addi	s6,s6,160 # ffffffffc02b81c0 <npage>
    return page - pages + nbase;
ffffffffc0201128:	40d906b3          	sub	a3,s2,a3
ffffffffc020112c:	8699                	srai	a3,a3,0x6
ffffffffc020112e:	96a2                	add	a3,a3,s0
    return KADDR(page2pa(page));
ffffffffc0201130:	000b3703          	ld	a4,0(s6)
ffffffffc0201134:	00c69793          	slli	a5,a3,0xc
ffffffffc0201138:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc020113a:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020113c:	2ee7ff63          	bgeu	a5,a4,ffffffffc020143a <cow_check+0x36a>
ffffffffc0201140:	000b7b97          	auipc	s7,0xb7
ffffffffc0201144:	0a0b8b93          	addi	s7,s7,160 # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0201148:	000bb503          	ld	a0,0(s7)
    memset(page2kva(original), 'A', PGSIZE);
ffffffffc020114c:	6605                	lui	a2,0x1
ffffffffc020114e:	04100593          	li	a1,65
ffffffffc0201152:	9536                	add	a0,a0,a3
ffffffffc0201154:	0ce050ef          	jal	ra,ffffffffc0206222 <memset>
    assert(page_insert(a->pgdir, original, UTEXT, PTE_U | PTE_R | PTE_W) == 0);
ffffffffc0201158:	0189b503          	ld	a0,24(s3)
ffffffffc020115c:	46d9                	li	a3,22
ffffffffc020115e:	00800637          	lui	a2,0x800
ffffffffc0201162:	85ca                	mv	a1,s2
ffffffffc0201164:	2f1010ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc0201168:	3a051463          	bnez	a0,ffffffffc0201510 <cow_check+0x440>
    assert(page_insert(a->pgdir, ro, UTEXT + PGSIZE, PTE_U | PTE_R) == 0);
ffffffffc020116c:	0189b503          	ld	a0,24(s3)
ffffffffc0201170:	46c9                	li	a3,18
ffffffffc0201172:	00801637          	lui	a2,0x801
ffffffffc0201176:	85d2                	mv	a1,s4
ffffffffc0201178:	2dd010ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc020117c:	56051a63          	bnez	a0,ffffffffc02016f0 <cow_check+0x620>
    assert(copy_range(b->pgdir, a->pgdir, UTEXT, UTEXT + 2 * PGSIZE, 0) == 0);
ffffffffc0201180:	0189b583          	ld	a1,24(s3)
ffffffffc0201184:	6c88                	ld	a0,24(s1)
ffffffffc0201186:	4701                	li	a4,0
ffffffffc0201188:	008026b7          	lui	a3,0x802
ffffffffc020118c:	00800637          	lui	a2,0x800
ffffffffc0201190:	3fd010ef          	jal	ra,ffffffffc0202d8c <copy_range>
ffffffffc0201194:	52051e63          	bnez	a0,ffffffffc02016d0 <cow_check+0x600>
    pte_t *pa = get_pte(a->pgdir, UTEXT, 0), *pb = get_pte(b->pgdir, UTEXT, 0);
ffffffffc0201198:	0189b503          	ld	a0,24(s3)
ffffffffc020119c:	4601                	li	a2,0
ffffffffc020119e:	008005b7          	lui	a1,0x800
ffffffffc02011a2:	45e010ef          	jal	ra,ffffffffc0202600 <get_pte>
ffffffffc02011a6:	8a2a                	mv	s4,a0
ffffffffc02011a8:	6c88                	ld	a0,24(s1)
ffffffffc02011aa:	4601                	li	a2,0
ffffffffc02011ac:	008005b7          	lui	a1,0x800
ffffffffc02011b0:	450010ef          	jal	ra,ffffffffc0202600 <get_pte>
    assert(pte2page(*pa) == pte2page(*pb) && page_ref(original) == 2);
ffffffffc02011b4:	000a3683          	ld	a3,0(s4)
    pte_t *pa = get_pte(a->pgdir, UTEXT, 0), *pb = get_pte(b->pgdir, UTEXT, 0);
ffffffffc02011b8:	8aaa                	mv	s5,a0
    if (!(pte & PTE_V))
ffffffffc02011ba:	0016f793          	andi	a5,a3,1
ffffffffc02011be:	26078a63          	beqz	a5,ffffffffc0201432 <cow_check+0x362>
    if (PPN(pa) >= npage)
ffffffffc02011c2:	000b3583          	ld	a1,0(s6)
    }
    return pa2page(PTE_ADDR(pte));
ffffffffc02011c6:	00269793          	slli	a5,a3,0x2
ffffffffc02011ca:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02011cc:	26b7f563          	bgeu	a5,a1,ffffffffc0201436 <cow_check+0x366>
    assert(pte2page(*pa) == pte2page(*pb) && page_ref(original) == 2);
ffffffffc02011d0:	6110                	ld	a2,0(a0)
    return &pages[PPN(pa) - nbase];
ffffffffc02011d2:	8f81                	sub	a5,a5,s0
ffffffffc02011d4:	079a                	slli	a5,a5,0x6
    if (!(pte & PTE_V))
ffffffffc02011d6:	00167713          	andi	a4,a2,1
ffffffffc02011da:	24070c63          	beqz	a4,ffffffffc0201432 <cow_check+0x362>
    return pa2page(PTE_ADDR(pte));
ffffffffc02011de:	00261713          	slli	a4,a2,0x2
ffffffffc02011e2:	8331                	srli	a4,a4,0xc
    if (PPN(pa) >= npage)
ffffffffc02011e4:	24b77963          	bgeu	a4,a1,ffffffffc0201436 <cow_check+0x366>
    return &pages[PPN(pa) - nbase];
ffffffffc02011e8:	8f01                	sub	a4,a4,s0
ffffffffc02011ea:	071a                	slli	a4,a4,0x6
ffffffffc02011ec:	26e79363          	bne	a5,a4,ffffffffc0201452 <cow_check+0x382>
ffffffffc02011f0:	00092703          	lw	a4,0(s2)
ffffffffc02011f4:	4789                	li	a5,2
ffffffffc02011f6:	24f71e63          	bne	a4,a5,ffffffffc0201452 <cow_check+0x382>
    assert((*pa & PTE_COW) && !(*pa & PTE_W));
ffffffffc02011fa:	1046f693          	andi	a3,a3,260
ffffffffc02011fe:	10000793          	li	a5,256
ffffffffc0201202:	4af69763          	bne	a3,a5,ffffffffc02016b0 <cow_check+0x5e0>
    assert((*pb & PTE_COW) && !(*pb & PTE_W));
ffffffffc0201206:	10467613          	andi	a2,a2,260
ffffffffc020120a:	48d61363          	bne	a2,a3,ffffffffc0201690 <cow_check+0x5c0>
    assert(cow_resolve(b, UTEXT + PGSIZE) == -E_INVAL);
ffffffffc020120e:	008015b7          	lui	a1,0x801
ffffffffc0201212:	8526                	mv	a0,s1
ffffffffc0201214:	0a2030ef          	jal	ra,ffffffffc02042b6 <cow_resolve>
ffffffffc0201218:	57f5                	li	a5,-3
ffffffffc020121a:	44f51b63          	bne	a0,a5,ffffffffc0201670 <cow_check+0x5a0>
    assert(!(*get_pte(b->pgdir, UTEXT + PGSIZE, 0) & PTE_COW));
ffffffffc020121e:	6c88                	ld	a0,24(s1)
ffffffffc0201220:	4601                	li	a2,0
ffffffffc0201222:	008015b7          	lui	a1,0x801
ffffffffc0201226:	3da010ef          	jal	ra,ffffffffc0202600 <get_pte>
ffffffffc020122a:	611c                	ld	a5,0(a0)
ffffffffc020122c:	1007f793          	andi	a5,a5,256
ffffffffc0201230:	42079063          	bnez	a5,ffffffffc0201650 <cow_check+0x580>
    cprintf("COW share/readonly PASS\n");
ffffffffc0201234:	00006517          	auipc	a0,0x6
ffffffffc0201238:	d1450513          	addi	a0,a0,-748 # ffffffffc0206f48 <commands+0xa90>
ffffffffc020123c:	f59fe0ef          	jal	ra,ffffffffc0200194 <cprintf>

    size_t before = nr_free_pages();
ffffffffc0201240:	386010ef          	jal	ra,ffffffffc02025c6 <nr_free_pages>
ffffffffc0201244:	8caa                	mv	s9,a0
    assert(cow_resolve(b, UTEXT) == 0);
ffffffffc0201246:	008005b7          	lui	a1,0x800
ffffffffc020124a:	8526                	mv	a0,s1
ffffffffc020124c:	06a030ef          	jal	ra,ffffffffc02042b6 <cow_resolve>
ffffffffc0201250:	3e051063          	bnez	a0,ffffffffc0201630 <cow_check+0x560>
    assert(nr_free_pages() + 1 == before);
ffffffffc0201254:	372010ef          	jal	ra,ffffffffc02025c6 <nr_free_pages>
ffffffffc0201258:	0505                	addi	a0,a0,1
ffffffffc020125a:	3b951b63          	bne	a0,s9,ffffffffc0201610 <cow_check+0x540>
    assert(pte2page(*pa) != pte2page(*pb) && page_ref(original) == 1);
ffffffffc020125e:	000a3783          	ld	a5,0(s4)
    if (!(pte & PTE_V))
ffffffffc0201262:	0017f713          	andi	a4,a5,1
ffffffffc0201266:	1c070663          	beqz	a4,ffffffffc0201432 <cow_check+0x362>
    if (PPN(pa) >= npage)
ffffffffc020126a:	000b3603          	ld	a2,0(s6)
    return pa2page(PTE_ADDR(pte));
ffffffffc020126e:	078a                	slli	a5,a5,0x2
ffffffffc0201270:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0201272:	1cc7f263          	bgeu	a5,a2,ffffffffc0201436 <cow_check+0x366>
ffffffffc0201276:	000ab683          	ld	a3,0(s5)
    return &pages[PPN(pa) - nbase];
ffffffffc020127a:	8f81                	sub	a5,a5,s0
ffffffffc020127c:	079a                	slli	a5,a5,0x6
    if (!(pte & PTE_V))
ffffffffc020127e:	0016f713          	andi	a4,a3,1
ffffffffc0201282:	1a070863          	beqz	a4,ffffffffc0201432 <cow_check+0x362>
    return pa2page(PTE_ADDR(pte));
ffffffffc0201286:	00269713          	slli	a4,a3,0x2
ffffffffc020128a:	8331                	srli	a4,a4,0xc
    if (PPN(pa) >= npage)
ffffffffc020128c:	1ac77563          	bgeu	a4,a2,ffffffffc0201436 <cow_check+0x366>
    return &pages[PPN(pa) - nbase];
ffffffffc0201290:	8f01                	sub	a4,a4,s0
ffffffffc0201292:	071a                	slli	a4,a4,0x6
ffffffffc0201294:	20e78e63          	beq	a5,a4,ffffffffc02014b0 <cow_check+0x3e0>
ffffffffc0201298:	00092703          	lw	a4,0(s2)
ffffffffc020129c:	4785                	li	a5,1
ffffffffc020129e:	20f71963          	bne	a4,a5,ffffffffc02014b0 <cow_check+0x3e0>
    assert((*pb & PTE_W) && !(*pb & PTE_COW));
ffffffffc02012a2:	1046f693          	andi	a3,a3,260
ffffffffc02012a6:	4791                	li	a5,4
ffffffffc02012a8:	28f69463          	bne	a3,a5,ffffffffc0201530 <cow_check+0x460>
    cprintf("COW split PASS\n");
ffffffffc02012ac:	00006517          	auipc	a0,0x6
ffffffffc02012b0:	d6450513          	addi	a0,a0,-668 # ffffffffc0207010 <commands+0xb58>
ffffffffc02012b4:	ee1fe0ef          	jal	ra,ffffffffc0200194 <cprintf>

    // Model: completed COW -> discard private page -> refault original page.
    assert(page_insert(b->pgdir, original, UTEXT, PTE_U | PTE_R | PTE_COW) == 0);
ffffffffc02012b8:	6c88                	ld	a0,24(s1)
ffffffffc02012ba:	11200693          	li	a3,274
ffffffffc02012be:	00800637          	lui	a2,0x800
ffffffffc02012c2:	85ca                	mv	a1,s2
ffffffffc02012c4:	191010ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc02012c8:	2a051463          	bnez	a0,ffffffffc0201570 <cow_check+0x4a0>
    assert(pte2page(*pa) == pte2page(*pb));
ffffffffc02012cc:	000a3783          	ld	a5,0(s4)
    if (!(pte & PTE_V))
ffffffffc02012d0:	0017f713          	andi	a4,a5,1
ffffffffc02012d4:	14070f63          	beqz	a4,ffffffffc0201432 <cow_check+0x362>
    if (PPN(pa) >= npage)
ffffffffc02012d8:	000b3603          	ld	a2,0(s6)
    return pa2page(PTE_ADDR(pte));
ffffffffc02012dc:	078a                	slli	a5,a5,0x2
ffffffffc02012de:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02012e0:	14c7fb63          	bgeu	a5,a2,ffffffffc0201436 <cow_check+0x366>
ffffffffc02012e4:	000ab683          	ld	a3,0(s5)
    return &pages[PPN(pa) - nbase];
ffffffffc02012e8:	8f81                	sub	a5,a5,s0
ffffffffc02012ea:	079a                	slli	a5,a5,0x6
    if (!(pte & PTE_V))
ffffffffc02012ec:	0016f713          	andi	a4,a3,1
ffffffffc02012f0:	14070163          	beqz	a4,ffffffffc0201432 <cow_check+0x362>
    return pa2page(PTE_ADDR(pte));
ffffffffc02012f4:	00269713          	slli	a4,a3,0x2
ffffffffc02012f8:	8331                	srli	a4,a4,0xc
    if (PPN(pa) >= npage)
ffffffffc02012fa:	12c77e63          	bgeu	a4,a2,ffffffffc0201436 <cow_check+0x366>
    return &pages[PPN(pa) - nbase];
ffffffffc02012fe:	8f01                	sub	a4,a4,s0
ffffffffc0201300:	071a                	slli	a4,a4,0x6
ffffffffc0201302:	24e79763          	bne	a5,a4,ffffffffc0201550 <cow_check+0x480>
    assert((*pb & PTE_COW) && !(*pb & PTE_W));
ffffffffc0201306:	1046f693          	andi	a3,a3,260
ffffffffc020130a:	10000793          	li	a5,256
ffffffffc020130e:	2ef69163          	bne	a3,a5,ffffffffc02015f0 <cow_check+0x520>
    char value = 'B';
ffffffffc0201312:	04200793          	li	a5,66
    assert(copy_to_user(b, (void *)UTEXT, &value, 1));
ffffffffc0201316:	4685                	li	a3,1
ffffffffc0201318:	00f10613          	addi	a2,sp,15
ffffffffc020131c:	008005b7          	lui	a1,0x800
ffffffffc0201320:	8526                	mv	a0,s1
    char value = 'B';
ffffffffc0201322:	00f107a3          	sb	a5,15(sp)
    assert(copy_to_user(b, (void *)UTEXT, &value, 1));
ffffffffc0201326:	52a030ef          	jal	ra,ffffffffc0204850 <copy_to_user>
ffffffffc020132a:	2a050363          	beqz	a0,ffffffffc02015d0 <cow_check+0x500>
    assert(*(char *)page2kva(pte2page(*pa)) == 'A');
ffffffffc020132e:	000a3683          	ld	a3,0(s4)
    if (!(pte & PTE_V))
ffffffffc0201332:	0016f793          	andi	a5,a3,1
ffffffffc0201336:	0e078e63          	beqz	a5,ffffffffc0201432 <cow_check+0x362>
    if (PPN(pa) >= npage)
ffffffffc020133a:	000b3603          	ld	a2,0(s6)
    return pa2page(PTE_ADDR(pte));
ffffffffc020133e:	068a                	slli	a3,a3,0x2
ffffffffc0201340:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc0201342:	0ec6fa63          	bgeu	a3,a2,ffffffffc0201436 <cow_check+0x366>
    return &pages[PPN(pa) - nbase];
ffffffffc0201346:	8e81                	sub	a3,a3,s0
ffffffffc0201348:	069a                	slli	a3,a3,0x6
    return page - pages + nbase;
ffffffffc020134a:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc020134c:	577d                	li	a4,-1
    return page - pages + nbase;
ffffffffc020134e:	96a2                	add	a3,a3,s0
    return KADDR(page2pa(page));
ffffffffc0201350:	8331                	srli	a4,a4,0xc
ffffffffc0201352:	00e6f7b3          	and	a5,a3,a4
    return page2ppn(page) << PGSHIFT;
ffffffffc0201356:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0201358:	0ec7f163          	bgeu	a5,a2,ffffffffc020143a <cow_check+0x36a>
ffffffffc020135c:	000bb583          	ld	a1,0(s7)
ffffffffc0201360:	04100793          	li	a5,65
ffffffffc0201364:	96ae                	add	a3,a3,a1
ffffffffc0201366:	0006c683          	lbu	a3,0(a3) # 802000 <_binary_obj___user_cowtest_out_size+0x7f55f8>
ffffffffc020136a:	24f69363          	bne	a3,a5,ffffffffc02015b0 <cow_check+0x4e0>
    assert(*(char *)page2kva(pte2page(*pb)) == 'B');
ffffffffc020136e:	000ab783          	ld	a5,0(s5)
    if (!(pte & PTE_V))
ffffffffc0201372:	0017f693          	andi	a3,a5,1
ffffffffc0201376:	ced5                	beqz	a3,ffffffffc0201432 <cow_check+0x362>
    return pa2page(PTE_ADDR(pte));
ffffffffc0201378:	078a                	slli	a5,a5,0x2
ffffffffc020137a:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020137c:	0ac7fd63          	bgeu	a5,a2,ffffffffc0201436 <cow_check+0x366>
    return &pages[PPN(pa) - nbase];
ffffffffc0201380:	408786b3          	sub	a3,a5,s0
ffffffffc0201384:	069a                	slli	a3,a3,0x6
    return page - pages + nbase;
ffffffffc0201386:	8699                	srai	a3,a3,0x6
ffffffffc0201388:	96a2                	add	a3,a3,s0
    return KADDR(page2pa(page));
ffffffffc020138a:	8f75                	and	a4,a4,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc020138c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc020138e:	0ac77663          	bgeu	a4,a2,ffffffffc020143a <cow_check+0x36a>
ffffffffc0201392:	96ae                	add	a3,a3,a1
ffffffffc0201394:	0006c703          	lbu	a4,0(a3)
ffffffffc0201398:	04200793          	li	a5,66
ffffffffc020139c:	1ef71a63          	bne	a4,a5,ffffffffc0201590 <cow_check+0x4c0>
    assert(!copy_to_user(b, (void *)(UTEXT + PGSIZE), &value, 1));
ffffffffc02013a0:	4685                	li	a3,1
ffffffffc02013a2:	00f10613          	addi	a2,sp,15
ffffffffc02013a6:	008015b7          	lui	a1,0x801
ffffffffc02013aa:	8526                	mv	a0,s1
ffffffffc02013ac:	4a4030ef          	jal	ra,ffffffffc0204850 <copy_to_user>
ffffffffc02013b0:	14051063          	bnez	a0,ffffffffc02014f0 <cow_check+0x420>
    cprintf("COW remap/write isolation PASS\n");
ffffffffc02013b4:	00006517          	auipc	a0,0x6
ffffffffc02013b8:	d8c50513          	addi	a0,a0,-628 # ffffffffc0207140 <commands+0xc88>
ffffffffc02013bc:	dd9fe0ef          	jal	ra,ffffffffc0200194 <cprintf>

    before = nr_free_pages();
ffffffffc02013c0:	206010ef          	jal	ra,ffffffffc02025c6 <nr_free_pages>
ffffffffc02013c4:	8aaa                	mv	s5,a0
    assert(cow_resolve(a, UTEXT) == 0);
ffffffffc02013c6:	008005b7          	lui	a1,0x800
ffffffffc02013ca:	854e                	mv	a0,s3
ffffffffc02013cc:	6eb020ef          	jal	ra,ffffffffc02042b6 <cow_resolve>
ffffffffc02013d0:	10051063          	bnez	a0,ffffffffc02014d0 <cow_check+0x400>
    assert(nr_free_pages() == before && pte2page(*pa) == original);
ffffffffc02013d4:	1f2010ef          	jal	ra,ffffffffc02025c6 <nr_free_pages>
ffffffffc02013d8:	0b551c63          	bne	a0,s5,ffffffffc0201490 <cow_check+0x3c0>
ffffffffc02013dc:	000a3783          	ld	a5,0(s4)
    if (!(pte & PTE_V))
ffffffffc02013e0:	0017f713          	andi	a4,a5,1
ffffffffc02013e4:	c739                	beqz	a4,ffffffffc0201432 <cow_check+0x362>
    if (PPN(pa) >= npage)
ffffffffc02013e6:	000b3703          	ld	a4,0(s6)
    return pa2page(PTE_ADDR(pte));
ffffffffc02013ea:	078a                	slli	a5,a5,0x2
ffffffffc02013ec:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02013ee:	04e7f463          	bgeu	a5,a4,ffffffffc0201436 <cow_check+0x366>
    return &pages[PPN(pa) - nbase];
ffffffffc02013f2:	000c3703          	ld	a4,0(s8)
ffffffffc02013f6:	8f81                	sub	a5,a5,s0
ffffffffc02013f8:	079a                	slli	a5,a5,0x6
ffffffffc02013fa:	97ba                	add	a5,a5,a4
ffffffffc02013fc:	08f91a63          	bne	s2,a5,ffffffffc0201490 <cow_check+0x3c0>
    cprintf("COW sole-owner PASS\n");
ffffffffc0201400:	00006517          	auipc	a0,0x6
ffffffffc0201404:	db850513          	addi	a0,a0,-584 # ffffffffc02071b8 <commands+0xd00>
ffffffffc0201408:	d8dfe0ef          	jal	ra,ffffffffc0200194 <cprintf>
    drop_mm(b);
ffffffffc020140c:	8526                	mv	a0,s1
ffffffffc020140e:	b39ff0ef          	jal	ra,ffffffffc0200f46 <drop_mm>
    drop_mm(a);
ffffffffc0201412:	854e                	mv	a0,s3
ffffffffc0201414:	b33ff0ef          	jal	ra,ffffffffc0200f46 <drop_mm>
}
ffffffffc0201418:	70a6                	ld	ra,104(sp)
ffffffffc020141a:	7406                	ld	s0,96(sp)
ffffffffc020141c:	64e6                	ld	s1,88(sp)
ffffffffc020141e:	6946                	ld	s2,80(sp)
ffffffffc0201420:	69a6                	ld	s3,72(sp)
ffffffffc0201422:	6a06                	ld	s4,64(sp)
ffffffffc0201424:	7ae2                	ld	s5,56(sp)
ffffffffc0201426:	7b42                	ld	s6,48(sp)
ffffffffc0201428:	7ba2                	ld	s7,40(sp)
ffffffffc020142a:	7c02                	ld	s8,32(sp)
ffffffffc020142c:	6ce2                	ld	s9,24(sp)
ffffffffc020142e:	6165                	addi	sp,sp,112
ffffffffc0201430:	8082                	ret
ffffffffc0201432:	b87ff0ef          	jal	ra,ffffffffc0200fb8 <pte2page.part.0>
ffffffffc0201436:	af5ff0ef          	jal	ra,ffffffffc0200f2a <pa2page.part.0>
    return KADDR(page2pa(page));
ffffffffc020143a:	00006617          	auipc	a2,0x6
ffffffffc020143e:	88660613          	addi	a2,a2,-1914 # ffffffffc0206cc0 <commands+0x808>
ffffffffc0201442:	07100593          	li	a1,113
ffffffffc0201446:	00005517          	auipc	a0,0x5
ffffffffc020144a:	7ca50513          	addi	a0,a0,1994 # ffffffffc0206c10 <commands+0x758>
ffffffffc020144e:	800ff0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*pa) == pte2page(*pb) && page_ref(original) == 2);
ffffffffc0201452:	00006697          	auipc	a3,0x6
ffffffffc0201456:	9fe68693          	addi	a3,a3,-1538 # ffffffffc0206e50 <commands+0x998>
ffffffffc020145a:	00006617          	auipc	a2,0x6
ffffffffc020145e:	83660613          	addi	a2,a2,-1994 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201462:	02400593          	li	a1,36
ffffffffc0201466:	00006517          	auipc	a0,0x6
ffffffffc020146a:	84250513          	addi	a0,a0,-1982 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020146e:	fe1fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(original != NULL && ro != NULL);
ffffffffc0201472:	00006697          	auipc	a3,0x6
ffffffffc0201476:	8ee68693          	addi	a3,a3,-1810 # ffffffffc0206d60 <commands+0x8a8>
ffffffffc020147a:	00006617          	auipc	a2,0x6
ffffffffc020147e:	81660613          	addi	a2,a2,-2026 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201482:	45f9                	li	a1,30
ffffffffc0201484:	00006517          	auipc	a0,0x6
ffffffffc0201488:	82450513          	addi	a0,a0,-2012 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020148c:	fc3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_pages() == before && pte2page(*pa) == original);
ffffffffc0201490:	00006697          	auipc	a3,0x6
ffffffffc0201494:	cf068693          	addi	a3,a3,-784 # ffffffffc0207180 <commands+0xcc8>
ffffffffc0201498:	00005617          	auipc	a2,0x5
ffffffffc020149c:	7f860613          	addi	a2,a2,2040 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02014a0:	03f00593          	li	a1,63
ffffffffc02014a4:	00006517          	auipc	a0,0x6
ffffffffc02014a8:	80450513          	addi	a0,a0,-2044 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02014ac:	fa3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*pa) != pte2page(*pb) && page_ref(original) == 1);
ffffffffc02014b0:	00006697          	auipc	a3,0x6
ffffffffc02014b4:	af868693          	addi	a3,a3,-1288 # ffffffffc0206fa8 <commands+0xaf0>
ffffffffc02014b8:	00005617          	auipc	a2,0x5
ffffffffc02014bc:	7d860613          	addi	a2,a2,2008 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02014c0:	02e00593          	li	a1,46
ffffffffc02014c4:	00005517          	auipc	a0,0x5
ffffffffc02014c8:	7e450513          	addi	a0,a0,2020 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02014cc:	f83fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(cow_resolve(a, UTEXT) == 0);
ffffffffc02014d0:	00006697          	auipc	a3,0x6
ffffffffc02014d4:	c9068693          	addi	a3,a3,-880 # ffffffffc0207160 <commands+0xca8>
ffffffffc02014d8:	00005617          	auipc	a2,0x5
ffffffffc02014dc:	7b860613          	addi	a2,a2,1976 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02014e0:	03e00593          	li	a1,62
ffffffffc02014e4:	00005517          	auipc	a0,0x5
ffffffffc02014e8:	7c450513          	addi	a0,a0,1988 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02014ec:	f63fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!copy_to_user(b, (void *)(UTEXT + PGSIZE), &value, 1));
ffffffffc02014f0:	00006697          	auipc	a3,0x6
ffffffffc02014f4:	c1868693          	addi	a3,a3,-1000 # ffffffffc0207108 <commands+0xc50>
ffffffffc02014f8:	00005617          	auipc	a2,0x5
ffffffffc02014fc:	79860613          	addi	a2,a2,1944 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201500:	03a00593          	li	a1,58
ffffffffc0201504:	00005517          	auipc	a0,0x5
ffffffffc0201508:	7a450513          	addi	a0,a0,1956 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020150c:	f43fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(a->pgdir, original, UTEXT, PTE_U | PTE_R | PTE_W) == 0);
ffffffffc0201510:	00006697          	auipc	a3,0x6
ffffffffc0201514:	87068693          	addi	a3,a3,-1936 # ffffffffc0206d80 <commands+0x8c8>
ffffffffc0201518:	00005617          	auipc	a2,0x5
ffffffffc020151c:	77860613          	addi	a2,a2,1912 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201520:	02000593          	li	a1,32
ffffffffc0201524:	00005517          	auipc	a0,0x5
ffffffffc0201528:	78450513          	addi	a0,a0,1924 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020152c:	f23fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*pb & PTE_W) && !(*pb & PTE_COW));
ffffffffc0201530:	00006697          	auipc	a3,0x6
ffffffffc0201534:	ab868693          	addi	a3,a3,-1352 # ffffffffc0206fe8 <commands+0xb30>
ffffffffc0201538:	00005617          	auipc	a2,0x5
ffffffffc020153c:	75860613          	addi	a2,a2,1880 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201540:	02f00593          	li	a1,47
ffffffffc0201544:	00005517          	auipc	a0,0x5
ffffffffc0201548:	76450513          	addi	a0,a0,1892 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020154c:	f03fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*pa) == pte2page(*pb));
ffffffffc0201550:	00006697          	auipc	a3,0x6
ffffffffc0201554:	b1868693          	addi	a3,a3,-1256 # ffffffffc0207068 <commands+0xbb0>
ffffffffc0201558:	00005617          	auipc	a2,0x5
ffffffffc020155c:	73860613          	addi	a2,a2,1848 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201560:	03400593          	li	a1,52
ffffffffc0201564:	00005517          	auipc	a0,0x5
ffffffffc0201568:	74450513          	addi	a0,a0,1860 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020156c:	ee3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(b->pgdir, original, UTEXT, PTE_U | PTE_R | PTE_COW) == 0);
ffffffffc0201570:	00006697          	auipc	a3,0x6
ffffffffc0201574:	ab068693          	addi	a3,a3,-1360 # ffffffffc0207020 <commands+0xb68>
ffffffffc0201578:	00005617          	auipc	a2,0x5
ffffffffc020157c:	71860613          	addi	a2,a2,1816 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201580:	03300593          	li	a1,51
ffffffffc0201584:	00005517          	auipc	a0,0x5
ffffffffc0201588:	72450513          	addi	a0,a0,1828 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020158c:	ec3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*(char *)page2kva(pte2page(*pb)) == 'B');
ffffffffc0201590:	00006697          	auipc	a3,0x6
ffffffffc0201594:	b5068693          	addi	a3,a3,-1200 # ffffffffc02070e0 <commands+0xc28>
ffffffffc0201598:	00005617          	auipc	a2,0x5
ffffffffc020159c:	6f860613          	addi	a2,a2,1784 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02015a0:	03900593          	li	a1,57
ffffffffc02015a4:	00005517          	auipc	a0,0x5
ffffffffc02015a8:	70450513          	addi	a0,a0,1796 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02015ac:	ea3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*(char *)page2kva(pte2page(*pa)) == 'A');
ffffffffc02015b0:	00006697          	auipc	a3,0x6
ffffffffc02015b4:	b0868693          	addi	a3,a3,-1272 # ffffffffc02070b8 <commands+0xc00>
ffffffffc02015b8:	00005617          	auipc	a2,0x5
ffffffffc02015bc:	6d860613          	addi	a2,a2,1752 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02015c0:	03800593          	li	a1,56
ffffffffc02015c4:	00005517          	auipc	a0,0x5
ffffffffc02015c8:	6e450513          	addi	a0,a0,1764 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02015cc:	e83fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(copy_to_user(b, (void *)UTEXT, &value, 1));
ffffffffc02015d0:	00006697          	auipc	a3,0x6
ffffffffc02015d4:	ab868693          	addi	a3,a3,-1352 # ffffffffc0207088 <commands+0xbd0>
ffffffffc02015d8:	00005617          	auipc	a2,0x5
ffffffffc02015dc:	6b860613          	addi	a2,a2,1720 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02015e0:	03700593          	li	a1,55
ffffffffc02015e4:	00005517          	auipc	a0,0x5
ffffffffc02015e8:	6c450513          	addi	a0,a0,1732 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02015ec:	e63fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*pb & PTE_COW) && !(*pb & PTE_W));
ffffffffc02015f0:	00006697          	auipc	a3,0x6
ffffffffc02015f4:	8c868693          	addi	a3,a3,-1848 # ffffffffc0206eb8 <commands+0xa00>
ffffffffc02015f8:	00005617          	auipc	a2,0x5
ffffffffc02015fc:	69860613          	addi	a2,a2,1688 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201600:	03500593          	li	a1,53
ffffffffc0201604:	00005517          	auipc	a0,0x5
ffffffffc0201608:	6a450513          	addi	a0,a0,1700 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020160c:	e43fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_pages() + 1 == before);
ffffffffc0201610:	00006697          	auipc	a3,0x6
ffffffffc0201614:	97868693          	addi	a3,a3,-1672 # ffffffffc0206f88 <commands+0xad0>
ffffffffc0201618:	00005617          	auipc	a2,0x5
ffffffffc020161c:	67860613          	addi	a2,a2,1656 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201620:	02d00593          	li	a1,45
ffffffffc0201624:	00005517          	auipc	a0,0x5
ffffffffc0201628:	68450513          	addi	a0,a0,1668 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020162c:	e23fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(cow_resolve(b, UTEXT) == 0);
ffffffffc0201630:	00006697          	auipc	a3,0x6
ffffffffc0201634:	93868693          	addi	a3,a3,-1736 # ffffffffc0206f68 <commands+0xab0>
ffffffffc0201638:	00005617          	auipc	a2,0x5
ffffffffc020163c:	65860613          	addi	a2,a2,1624 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201640:	02c00593          	li	a1,44
ffffffffc0201644:	00005517          	auipc	a0,0x5
ffffffffc0201648:	66450513          	addi	a0,a0,1636 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020164c:	e03fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!(*get_pte(b->pgdir, UTEXT + PGSIZE, 0) & PTE_COW));
ffffffffc0201650:	00006697          	auipc	a3,0x6
ffffffffc0201654:	8c068693          	addi	a3,a3,-1856 # ffffffffc0206f10 <commands+0xa58>
ffffffffc0201658:	00005617          	auipc	a2,0x5
ffffffffc020165c:	63860613          	addi	a2,a2,1592 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201660:	02800593          	li	a1,40
ffffffffc0201664:	00005517          	auipc	a0,0x5
ffffffffc0201668:	64450513          	addi	a0,a0,1604 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020166c:	de3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(cow_resolve(b, UTEXT + PGSIZE) == -E_INVAL);
ffffffffc0201670:	00006697          	auipc	a3,0x6
ffffffffc0201674:	87068693          	addi	a3,a3,-1936 # ffffffffc0206ee0 <commands+0xa28>
ffffffffc0201678:	00005617          	auipc	a2,0x5
ffffffffc020167c:	61860613          	addi	a2,a2,1560 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201680:	02700593          	li	a1,39
ffffffffc0201684:	00005517          	auipc	a0,0x5
ffffffffc0201688:	62450513          	addi	a0,a0,1572 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020168c:	dc3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*pb & PTE_COW) && !(*pb & PTE_W));
ffffffffc0201690:	00006697          	auipc	a3,0x6
ffffffffc0201694:	82868693          	addi	a3,a3,-2008 # ffffffffc0206eb8 <commands+0xa00>
ffffffffc0201698:	00005617          	auipc	a2,0x5
ffffffffc020169c:	5f860613          	addi	a2,a2,1528 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02016a0:	02600593          	li	a1,38
ffffffffc02016a4:	00005517          	auipc	a0,0x5
ffffffffc02016a8:	60450513          	addi	a0,a0,1540 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02016ac:	da3fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*pa & PTE_COW) && !(*pa & PTE_W));
ffffffffc02016b0:	00005697          	auipc	a3,0x5
ffffffffc02016b4:	7e068693          	addi	a3,a3,2016 # ffffffffc0206e90 <commands+0x9d8>
ffffffffc02016b8:	00005617          	auipc	a2,0x5
ffffffffc02016bc:	5d860613          	addi	a2,a2,1496 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02016c0:	02500593          	li	a1,37
ffffffffc02016c4:	00005517          	auipc	a0,0x5
ffffffffc02016c8:	5e450513          	addi	a0,a0,1508 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02016cc:	d83fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(copy_range(b->pgdir, a->pgdir, UTEXT, UTEXT + 2 * PGSIZE, 0) == 0);
ffffffffc02016d0:	00005697          	auipc	a3,0x5
ffffffffc02016d4:	73868693          	addi	a3,a3,1848 # ffffffffc0206e08 <commands+0x950>
ffffffffc02016d8:	00005617          	auipc	a2,0x5
ffffffffc02016dc:	5b860613          	addi	a2,a2,1464 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02016e0:	02200593          	li	a1,34
ffffffffc02016e4:	00005517          	auipc	a0,0x5
ffffffffc02016e8:	5c450513          	addi	a0,a0,1476 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc02016ec:	d63fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(a->pgdir, ro, UTEXT + PGSIZE, PTE_U | PTE_R) == 0);
ffffffffc02016f0:	00005697          	auipc	a3,0x5
ffffffffc02016f4:	6d868693          	addi	a3,a3,1752 # ffffffffc0206dc8 <commands+0x910>
ffffffffc02016f8:	00005617          	auipc	a2,0x5
ffffffffc02016fc:	59860613          	addi	a2,a2,1432 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201700:	02100593          	li	a1,33
ffffffffc0201704:	00005517          	auipc	a0,0x5
ffffffffc0201708:	5a450513          	addi	a0,a0,1444 # ffffffffc0206ca8 <commands+0x7f0>
ffffffffc020170c:	d43fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201710 <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0201710:	000b3797          	auipc	a5,0xb3
ffffffffc0201714:	a4878793          	addi	a5,a5,-1464 # ffffffffc02b4158 <free_area>
ffffffffc0201718:	e79c                	sd	a5,8(a5)
ffffffffc020171a:	e39c                	sd	a5,0(a5)

static void
default_init(void)
{
    list_init(&free_list);
    nr_free = 0;
ffffffffc020171c:	0007a823          	sw	zero,16(a5)
}
ffffffffc0201720:	8082                	ret

ffffffffc0201722 <default_nr_free_pages>:

static size_t
default_nr_free_pages(void)
{
    return nr_free;
}
ffffffffc0201722:	000b3517          	auipc	a0,0xb3
ffffffffc0201726:	a4656503          	lwu	a0,-1466(a0) # ffffffffc02b4168 <free_area+0x10>
ffffffffc020172a:	8082                	ret

ffffffffc020172c <default_check>:

// below code is used to check the first fit allocation algorithm (your EXERCISE 1)
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void)
{
ffffffffc020172c:	715d                	addi	sp,sp,-80
ffffffffc020172e:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0201730:	000b3417          	auipc	s0,0xb3
ffffffffc0201734:	a2840413          	addi	s0,s0,-1496 # ffffffffc02b4158 <free_area>
ffffffffc0201738:	641c                	ld	a5,8(s0)
ffffffffc020173a:	e486                	sd	ra,72(sp)
ffffffffc020173c:	fc26                	sd	s1,56(sp)
ffffffffc020173e:	f84a                	sd	s2,48(sp)
ffffffffc0201740:	f44e                	sd	s3,40(sp)
ffffffffc0201742:	f052                	sd	s4,32(sp)
ffffffffc0201744:	ec56                	sd	s5,24(sp)
ffffffffc0201746:	e85a                	sd	s6,16(sp)
ffffffffc0201748:	e45e                	sd	s7,8(sp)
ffffffffc020174a:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc020174c:	2a878d63          	beq	a5,s0,ffffffffc0201a06 <default_check+0x2da>
    int count = 0, total = 0;
ffffffffc0201750:	4481                	li	s1,0
ffffffffc0201752:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0201754:	ff07b703          	ld	a4,-16(a5)
    {
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0201758:	8b09                	andi	a4,a4,2
ffffffffc020175a:	2a070a63          	beqz	a4,ffffffffc0201a0e <default_check+0x2e2>
        count++, total += p->property;
ffffffffc020175e:	ff87a703          	lw	a4,-8(a5)
ffffffffc0201762:	679c                	ld	a5,8(a5)
ffffffffc0201764:	2905                	addiw	s2,s2,1
ffffffffc0201766:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc0201768:	fe8796e3          	bne	a5,s0,ffffffffc0201754 <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc020176c:	89a6                	mv	s3,s1
ffffffffc020176e:	659000ef          	jal	ra,ffffffffc02025c6 <nr_free_pages>
ffffffffc0201772:	6f351e63          	bne	a0,s3,ffffffffc0201e6e <default_check+0x742>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201776:	4505                	li	a0,1
ffffffffc0201778:	5d1000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc020177c:	8aaa                	mv	s5,a0
ffffffffc020177e:	42050863          	beqz	a0,ffffffffc0201bae <default_check+0x482>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201782:	4505                	li	a0,1
ffffffffc0201784:	5c5000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201788:	89aa                	mv	s3,a0
ffffffffc020178a:	70050263          	beqz	a0,ffffffffc0201e8e <default_check+0x762>
    assert((p2 = alloc_page()) != NULL);
ffffffffc020178e:	4505                	li	a0,1
ffffffffc0201790:	5b9000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201794:	8a2a                	mv	s4,a0
ffffffffc0201796:	48050c63          	beqz	a0,ffffffffc0201c2e <default_check+0x502>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc020179a:	293a8a63          	beq	s5,s3,ffffffffc0201a2e <default_check+0x302>
ffffffffc020179e:	28aa8863          	beq	s5,a0,ffffffffc0201a2e <default_check+0x302>
ffffffffc02017a2:	28a98663          	beq	s3,a0,ffffffffc0201a2e <default_check+0x302>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc02017a6:	000aa783          	lw	a5,0(s5)
ffffffffc02017aa:	2a079263          	bnez	a5,ffffffffc0201a4e <default_check+0x322>
ffffffffc02017ae:	0009a783          	lw	a5,0(s3)
ffffffffc02017b2:	28079e63          	bnez	a5,ffffffffc0201a4e <default_check+0x322>
ffffffffc02017b6:	411c                	lw	a5,0(a0)
ffffffffc02017b8:	28079b63          	bnez	a5,ffffffffc0201a4e <default_check+0x322>
    return page - pages + nbase;
ffffffffc02017bc:	000b7797          	auipc	a5,0xb7
ffffffffc02017c0:	a0c7b783          	ld	a5,-1524(a5) # ffffffffc02b81c8 <pages>
ffffffffc02017c4:	40fa8733          	sub	a4,s5,a5
ffffffffc02017c8:	00007617          	auipc	a2,0x7
ffffffffc02017cc:	e4063603          	ld	a2,-448(a2) # ffffffffc0208608 <nbase>
ffffffffc02017d0:	8719                	srai	a4,a4,0x6
ffffffffc02017d2:	9732                	add	a4,a4,a2
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc02017d4:	000b7697          	auipc	a3,0xb7
ffffffffc02017d8:	9ec6b683          	ld	a3,-1556(a3) # ffffffffc02b81c0 <npage>
ffffffffc02017dc:	06b2                	slli	a3,a3,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc02017de:	0732                	slli	a4,a4,0xc
ffffffffc02017e0:	28d77763          	bgeu	a4,a3,ffffffffc0201a6e <default_check+0x342>
    return page - pages + nbase;
ffffffffc02017e4:	40f98733          	sub	a4,s3,a5
ffffffffc02017e8:	8719                	srai	a4,a4,0x6
ffffffffc02017ea:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc02017ec:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc02017ee:	4cd77063          	bgeu	a4,a3,ffffffffc0201cae <default_check+0x582>
    return page - pages + nbase;
ffffffffc02017f2:	40f507b3          	sub	a5,a0,a5
ffffffffc02017f6:	8799                	srai	a5,a5,0x6
ffffffffc02017f8:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc02017fa:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc02017fc:	30d7f963          	bgeu	a5,a3,ffffffffc0201b0e <default_check+0x3e2>
    assert(alloc_page() == NULL);
ffffffffc0201800:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0201802:	00043c03          	ld	s8,0(s0)
ffffffffc0201806:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc020180a:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc020180e:	e400                	sd	s0,8(s0)
ffffffffc0201810:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc0201812:	000b3797          	auipc	a5,0xb3
ffffffffc0201816:	9407ab23          	sw	zero,-1706(a5) # ffffffffc02b4168 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc020181a:	52f000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc020181e:	2c051863          	bnez	a0,ffffffffc0201aee <default_check+0x3c2>
    free_page(p0);
ffffffffc0201822:	4585                	li	a1,1
ffffffffc0201824:	8556                	mv	a0,s5
ffffffffc0201826:	561000ef          	jal	ra,ffffffffc0202586 <free_pages>
    free_page(p1);
ffffffffc020182a:	4585                	li	a1,1
ffffffffc020182c:	854e                	mv	a0,s3
ffffffffc020182e:	559000ef          	jal	ra,ffffffffc0202586 <free_pages>
    free_page(p2);
ffffffffc0201832:	4585                	li	a1,1
ffffffffc0201834:	8552                	mv	a0,s4
ffffffffc0201836:	551000ef          	jal	ra,ffffffffc0202586 <free_pages>
    assert(nr_free == 3);
ffffffffc020183a:	4818                	lw	a4,16(s0)
ffffffffc020183c:	478d                	li	a5,3
ffffffffc020183e:	28f71863          	bne	a4,a5,ffffffffc0201ace <default_check+0x3a2>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201842:	4505                	li	a0,1
ffffffffc0201844:	505000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201848:	89aa                	mv	s3,a0
ffffffffc020184a:	26050263          	beqz	a0,ffffffffc0201aae <default_check+0x382>
    assert((p1 = alloc_page()) != NULL);
ffffffffc020184e:	4505                	li	a0,1
ffffffffc0201850:	4f9000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201854:	8aaa                	mv	s5,a0
ffffffffc0201856:	3a050c63          	beqz	a0,ffffffffc0201c0e <default_check+0x4e2>
    assert((p2 = alloc_page()) != NULL);
ffffffffc020185a:	4505                	li	a0,1
ffffffffc020185c:	4ed000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201860:	8a2a                	mv	s4,a0
ffffffffc0201862:	38050663          	beqz	a0,ffffffffc0201bee <default_check+0x4c2>
    assert(alloc_page() == NULL);
ffffffffc0201866:	4505                	li	a0,1
ffffffffc0201868:	4e1000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc020186c:	36051163          	bnez	a0,ffffffffc0201bce <default_check+0x4a2>
    free_page(p0);
ffffffffc0201870:	4585                	li	a1,1
ffffffffc0201872:	854e                	mv	a0,s3
ffffffffc0201874:	513000ef          	jal	ra,ffffffffc0202586 <free_pages>
    assert(!list_empty(&free_list));
ffffffffc0201878:	641c                	ld	a5,8(s0)
ffffffffc020187a:	20878a63          	beq	a5,s0,ffffffffc0201a8e <default_check+0x362>
    assert((p = alloc_page()) == p0);
ffffffffc020187e:	4505                	li	a0,1
ffffffffc0201880:	4c9000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201884:	30a99563          	bne	s3,a0,ffffffffc0201b8e <default_check+0x462>
    assert(alloc_page() == NULL);
ffffffffc0201888:	4505                	li	a0,1
ffffffffc020188a:	4bf000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc020188e:	2e051063          	bnez	a0,ffffffffc0201b6e <default_check+0x442>
    assert(nr_free == 0);
ffffffffc0201892:	481c                	lw	a5,16(s0)
ffffffffc0201894:	2a079d63          	bnez	a5,ffffffffc0201b4e <default_check+0x422>
    free_page(p);
ffffffffc0201898:	854e                	mv	a0,s3
ffffffffc020189a:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc020189c:	01843023          	sd	s8,0(s0)
ffffffffc02018a0:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc02018a4:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc02018a8:	4df000ef          	jal	ra,ffffffffc0202586 <free_pages>
    free_page(p1);
ffffffffc02018ac:	4585                	li	a1,1
ffffffffc02018ae:	8556                	mv	a0,s5
ffffffffc02018b0:	4d7000ef          	jal	ra,ffffffffc0202586 <free_pages>
    free_page(p2);
ffffffffc02018b4:	4585                	li	a1,1
ffffffffc02018b6:	8552                	mv	a0,s4
ffffffffc02018b8:	4cf000ef          	jal	ra,ffffffffc0202586 <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc02018bc:	4515                	li	a0,5
ffffffffc02018be:	48b000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc02018c2:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc02018c4:	26050563          	beqz	a0,ffffffffc0201b2e <default_check+0x402>
ffffffffc02018c8:	651c                	ld	a5,8(a0)
ffffffffc02018ca:	8385                	srli	a5,a5,0x1
ffffffffc02018cc:	8b85                	andi	a5,a5,1
    assert(!PageProperty(p0));
ffffffffc02018ce:	54079063          	bnez	a5,ffffffffc0201e0e <default_check+0x6e2>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc02018d2:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc02018d4:	00043b03          	ld	s6,0(s0)
ffffffffc02018d8:	00843a83          	ld	s5,8(s0)
ffffffffc02018dc:	e000                	sd	s0,0(s0)
ffffffffc02018de:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc02018e0:	469000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc02018e4:	50051563          	bnez	a0,ffffffffc0201dee <default_check+0x6c2>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc02018e8:	08098a13          	addi	s4,s3,128
ffffffffc02018ec:	8552                	mv	a0,s4
ffffffffc02018ee:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc02018f0:	01042b83          	lw	s7,16(s0)
    nr_free = 0;
ffffffffc02018f4:	000b3797          	auipc	a5,0xb3
ffffffffc02018f8:	8607aa23          	sw	zero,-1932(a5) # ffffffffc02b4168 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc02018fc:	48b000ef          	jal	ra,ffffffffc0202586 <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc0201900:	4511                	li	a0,4
ffffffffc0201902:	447000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201906:	4c051463          	bnez	a0,ffffffffc0201dce <default_check+0x6a2>
ffffffffc020190a:	0889b783          	ld	a5,136(s3)
ffffffffc020190e:	8385                	srli	a5,a5,0x1
ffffffffc0201910:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0201912:	48078e63          	beqz	a5,ffffffffc0201dae <default_check+0x682>
ffffffffc0201916:	0909a703          	lw	a4,144(s3)
ffffffffc020191a:	478d                	li	a5,3
ffffffffc020191c:	48f71963          	bne	a4,a5,ffffffffc0201dae <default_check+0x682>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0201920:	450d                	li	a0,3
ffffffffc0201922:	427000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201926:	8c2a                	mv	s8,a0
ffffffffc0201928:	46050363          	beqz	a0,ffffffffc0201d8e <default_check+0x662>
    assert(alloc_page() == NULL);
ffffffffc020192c:	4505                	li	a0,1
ffffffffc020192e:	41b000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201932:	42051e63          	bnez	a0,ffffffffc0201d6e <default_check+0x642>
    assert(p0 + 2 == p1);
ffffffffc0201936:	418a1c63          	bne	s4,s8,ffffffffc0201d4e <default_check+0x622>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc020193a:	4585                	li	a1,1
ffffffffc020193c:	854e                	mv	a0,s3
ffffffffc020193e:	449000ef          	jal	ra,ffffffffc0202586 <free_pages>
    free_pages(p1, 3);
ffffffffc0201942:	458d                	li	a1,3
ffffffffc0201944:	8552                	mv	a0,s4
ffffffffc0201946:	441000ef          	jal	ra,ffffffffc0202586 <free_pages>
ffffffffc020194a:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc020194e:	04098c13          	addi	s8,s3,64
ffffffffc0201952:	8385                	srli	a5,a5,0x1
ffffffffc0201954:	8b85                	andi	a5,a5,1
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201956:	3c078c63          	beqz	a5,ffffffffc0201d2e <default_check+0x602>
ffffffffc020195a:	0109a703          	lw	a4,16(s3)
ffffffffc020195e:	4785                	li	a5,1
ffffffffc0201960:	3cf71763          	bne	a4,a5,ffffffffc0201d2e <default_check+0x602>
ffffffffc0201964:	008a3783          	ld	a5,8(s4)
ffffffffc0201968:	8385                	srli	a5,a5,0x1
ffffffffc020196a:	8b85                	andi	a5,a5,1
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc020196c:	3a078163          	beqz	a5,ffffffffc0201d0e <default_check+0x5e2>
ffffffffc0201970:	010a2703          	lw	a4,16(s4)
ffffffffc0201974:	478d                	li	a5,3
ffffffffc0201976:	38f71c63          	bne	a4,a5,ffffffffc0201d0e <default_check+0x5e2>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc020197a:	4505                	li	a0,1
ffffffffc020197c:	3cd000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201980:	36a99763          	bne	s3,a0,ffffffffc0201cee <default_check+0x5c2>
    free_page(p0);
ffffffffc0201984:	4585                	li	a1,1
ffffffffc0201986:	401000ef          	jal	ra,ffffffffc0202586 <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc020198a:	4509                	li	a0,2
ffffffffc020198c:	3bd000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0201990:	32aa1f63          	bne	s4,a0,ffffffffc0201cce <default_check+0x5a2>

    free_pages(p0, 2);
ffffffffc0201994:	4589                	li	a1,2
ffffffffc0201996:	3f1000ef          	jal	ra,ffffffffc0202586 <free_pages>
    free_page(p2);
ffffffffc020199a:	4585                	li	a1,1
ffffffffc020199c:	8562                	mv	a0,s8
ffffffffc020199e:	3e9000ef          	jal	ra,ffffffffc0202586 <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc02019a2:	4515                	li	a0,5
ffffffffc02019a4:	3a5000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc02019a8:	89aa                	mv	s3,a0
ffffffffc02019aa:	48050263          	beqz	a0,ffffffffc0201e2e <default_check+0x702>
    assert(alloc_page() == NULL);
ffffffffc02019ae:	4505                	li	a0,1
ffffffffc02019b0:	399000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc02019b4:	2c051d63          	bnez	a0,ffffffffc0201c8e <default_check+0x562>

    assert(nr_free == 0);
ffffffffc02019b8:	481c                	lw	a5,16(s0)
ffffffffc02019ba:	2a079a63          	bnez	a5,ffffffffc0201c6e <default_check+0x542>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc02019be:	4595                	li	a1,5
ffffffffc02019c0:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc02019c2:	01742823          	sw	s7,16(s0)
    free_list = free_list_store;
ffffffffc02019c6:	01643023          	sd	s6,0(s0)
ffffffffc02019ca:	01543423          	sd	s5,8(s0)
    free_pages(p0, 5);
ffffffffc02019ce:	3b9000ef          	jal	ra,ffffffffc0202586 <free_pages>
    return listelm->next;
ffffffffc02019d2:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list)
ffffffffc02019d4:	00878963          	beq	a5,s0,ffffffffc02019e6 <default_check+0x2ba>
    {
        struct Page *p = le2page(le, page_link);
        count--, total -= p->property;
ffffffffc02019d8:	ff87a703          	lw	a4,-8(a5)
ffffffffc02019dc:	679c                	ld	a5,8(a5)
ffffffffc02019de:	397d                	addiw	s2,s2,-1
ffffffffc02019e0:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list)
ffffffffc02019e2:	fe879be3          	bne	a5,s0,ffffffffc02019d8 <default_check+0x2ac>
    }
    assert(count == 0);
ffffffffc02019e6:	26091463          	bnez	s2,ffffffffc0201c4e <default_check+0x522>
    assert(total == 0);
ffffffffc02019ea:	46049263          	bnez	s1,ffffffffc0201e4e <default_check+0x722>
}
ffffffffc02019ee:	60a6                	ld	ra,72(sp)
ffffffffc02019f0:	6406                	ld	s0,64(sp)
ffffffffc02019f2:	74e2                	ld	s1,56(sp)
ffffffffc02019f4:	7942                	ld	s2,48(sp)
ffffffffc02019f6:	79a2                	ld	s3,40(sp)
ffffffffc02019f8:	7a02                	ld	s4,32(sp)
ffffffffc02019fa:	6ae2                	ld	s5,24(sp)
ffffffffc02019fc:	6b42                	ld	s6,16(sp)
ffffffffc02019fe:	6ba2                	ld	s7,8(sp)
ffffffffc0201a00:	6c02                	ld	s8,0(sp)
ffffffffc0201a02:	6161                	addi	sp,sp,80
ffffffffc0201a04:	8082                	ret
    while ((le = list_next(le)) != &free_list)
ffffffffc0201a06:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc0201a08:	4481                	li	s1,0
ffffffffc0201a0a:	4901                	li	s2,0
ffffffffc0201a0c:	b38d                	j	ffffffffc020176e <default_check+0x42>
        assert(PageProperty(p));
ffffffffc0201a0e:	00005697          	auipc	a3,0x5
ffffffffc0201a12:	7c268693          	addi	a3,a3,1986 # ffffffffc02071d0 <commands+0xd18>
ffffffffc0201a16:	00005617          	auipc	a2,0x5
ffffffffc0201a1a:	27a60613          	addi	a2,a2,634 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201a1e:	0c600593          	li	a1,198
ffffffffc0201a22:	00005517          	auipc	a0,0x5
ffffffffc0201a26:	7be50513          	addi	a0,a0,1982 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201a2a:	a25fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0201a2e:	00006697          	auipc	a3,0x6
ffffffffc0201a32:	84a68693          	addi	a3,a3,-1974 # ffffffffc0207278 <commands+0xdc0>
ffffffffc0201a36:	00005617          	auipc	a2,0x5
ffffffffc0201a3a:	25a60613          	addi	a2,a2,602 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201a3e:	09100593          	li	a1,145
ffffffffc0201a42:	00005517          	auipc	a0,0x5
ffffffffc0201a46:	79e50513          	addi	a0,a0,1950 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201a4a:	a05fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0201a4e:	00006697          	auipc	a3,0x6
ffffffffc0201a52:	85268693          	addi	a3,a3,-1966 # ffffffffc02072a0 <commands+0xde8>
ffffffffc0201a56:	00005617          	auipc	a2,0x5
ffffffffc0201a5a:	23a60613          	addi	a2,a2,570 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201a5e:	09200593          	li	a1,146
ffffffffc0201a62:	00005517          	auipc	a0,0x5
ffffffffc0201a66:	77e50513          	addi	a0,a0,1918 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201a6a:	9e5fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0201a6e:	00006697          	auipc	a3,0x6
ffffffffc0201a72:	87268693          	addi	a3,a3,-1934 # ffffffffc02072e0 <commands+0xe28>
ffffffffc0201a76:	00005617          	auipc	a2,0x5
ffffffffc0201a7a:	21a60613          	addi	a2,a2,538 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201a7e:	09400593          	li	a1,148
ffffffffc0201a82:	00005517          	auipc	a0,0x5
ffffffffc0201a86:	75e50513          	addi	a0,a0,1886 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201a8a:	9c5fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!list_empty(&free_list));
ffffffffc0201a8e:	00006697          	auipc	a3,0x6
ffffffffc0201a92:	8da68693          	addi	a3,a3,-1830 # ffffffffc0207368 <commands+0xeb0>
ffffffffc0201a96:	00005617          	auipc	a2,0x5
ffffffffc0201a9a:	1fa60613          	addi	a2,a2,506 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201a9e:	0ad00593          	li	a1,173
ffffffffc0201aa2:	00005517          	auipc	a0,0x5
ffffffffc0201aa6:	73e50513          	addi	a0,a0,1854 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201aaa:	9a5fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201aae:	00005697          	auipc	a3,0x5
ffffffffc0201ab2:	76a68693          	addi	a3,a3,1898 # ffffffffc0207218 <commands+0xd60>
ffffffffc0201ab6:	00005617          	auipc	a2,0x5
ffffffffc0201aba:	1da60613          	addi	a2,a2,474 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201abe:	0a600593          	li	a1,166
ffffffffc0201ac2:	00005517          	auipc	a0,0x5
ffffffffc0201ac6:	71e50513          	addi	a0,a0,1822 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201aca:	985fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 3);
ffffffffc0201ace:	00006697          	auipc	a3,0x6
ffffffffc0201ad2:	88a68693          	addi	a3,a3,-1910 # ffffffffc0207358 <commands+0xea0>
ffffffffc0201ad6:	00005617          	auipc	a2,0x5
ffffffffc0201ada:	1ba60613          	addi	a2,a2,442 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201ade:	0a400593          	li	a1,164
ffffffffc0201ae2:	00005517          	auipc	a0,0x5
ffffffffc0201ae6:	6fe50513          	addi	a0,a0,1790 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201aea:	965fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201aee:	00006697          	auipc	a3,0x6
ffffffffc0201af2:	85268693          	addi	a3,a3,-1966 # ffffffffc0207340 <commands+0xe88>
ffffffffc0201af6:	00005617          	auipc	a2,0x5
ffffffffc0201afa:	19a60613          	addi	a2,a2,410 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201afe:	09f00593          	li	a1,159
ffffffffc0201b02:	00005517          	auipc	a0,0x5
ffffffffc0201b06:	6de50513          	addi	a0,a0,1758 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201b0a:	945fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0201b0e:	00006697          	auipc	a3,0x6
ffffffffc0201b12:	81268693          	addi	a3,a3,-2030 # ffffffffc0207320 <commands+0xe68>
ffffffffc0201b16:	00005617          	auipc	a2,0x5
ffffffffc0201b1a:	17a60613          	addi	a2,a2,378 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201b1e:	09600593          	li	a1,150
ffffffffc0201b22:	00005517          	auipc	a0,0x5
ffffffffc0201b26:	6be50513          	addi	a0,a0,1726 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201b2a:	925fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 != NULL);
ffffffffc0201b2e:	00006697          	auipc	a3,0x6
ffffffffc0201b32:	88268693          	addi	a3,a3,-1918 # ffffffffc02073b0 <commands+0xef8>
ffffffffc0201b36:	00005617          	auipc	a2,0x5
ffffffffc0201b3a:	15a60613          	addi	a2,a2,346 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201b3e:	0ce00593          	li	a1,206
ffffffffc0201b42:	00005517          	auipc	a0,0x5
ffffffffc0201b46:	69e50513          	addi	a0,a0,1694 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201b4a:	905fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc0201b4e:	00006697          	auipc	a3,0x6
ffffffffc0201b52:	85268693          	addi	a3,a3,-1966 # ffffffffc02073a0 <commands+0xee8>
ffffffffc0201b56:	00005617          	auipc	a2,0x5
ffffffffc0201b5a:	13a60613          	addi	a2,a2,314 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201b5e:	0b300593          	li	a1,179
ffffffffc0201b62:	00005517          	auipc	a0,0x5
ffffffffc0201b66:	67e50513          	addi	a0,a0,1662 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201b6a:	8e5fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201b6e:	00005697          	auipc	a3,0x5
ffffffffc0201b72:	7d268693          	addi	a3,a3,2002 # ffffffffc0207340 <commands+0xe88>
ffffffffc0201b76:	00005617          	auipc	a2,0x5
ffffffffc0201b7a:	11a60613          	addi	a2,a2,282 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201b7e:	0b100593          	li	a1,177
ffffffffc0201b82:	00005517          	auipc	a0,0x5
ffffffffc0201b86:	65e50513          	addi	a0,a0,1630 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201b8a:	8c5fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc0201b8e:	00005697          	auipc	a3,0x5
ffffffffc0201b92:	7f268693          	addi	a3,a3,2034 # ffffffffc0207380 <commands+0xec8>
ffffffffc0201b96:	00005617          	auipc	a2,0x5
ffffffffc0201b9a:	0fa60613          	addi	a2,a2,250 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201b9e:	0b000593          	li	a1,176
ffffffffc0201ba2:	00005517          	auipc	a0,0x5
ffffffffc0201ba6:	63e50513          	addi	a0,a0,1598 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201baa:	8a5fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201bae:	00005697          	auipc	a3,0x5
ffffffffc0201bb2:	66a68693          	addi	a3,a3,1642 # ffffffffc0207218 <commands+0xd60>
ffffffffc0201bb6:	00005617          	auipc	a2,0x5
ffffffffc0201bba:	0da60613          	addi	a2,a2,218 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201bbe:	08d00593          	li	a1,141
ffffffffc0201bc2:	00005517          	auipc	a0,0x5
ffffffffc0201bc6:	61e50513          	addi	a0,a0,1566 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201bca:	885fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201bce:	00005697          	auipc	a3,0x5
ffffffffc0201bd2:	77268693          	addi	a3,a3,1906 # ffffffffc0207340 <commands+0xe88>
ffffffffc0201bd6:	00005617          	auipc	a2,0x5
ffffffffc0201bda:	0ba60613          	addi	a2,a2,186 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201bde:	0aa00593          	li	a1,170
ffffffffc0201be2:	00005517          	auipc	a0,0x5
ffffffffc0201be6:	5fe50513          	addi	a0,a0,1534 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201bea:	865fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201bee:	00005697          	auipc	a3,0x5
ffffffffc0201bf2:	66a68693          	addi	a3,a3,1642 # ffffffffc0207258 <commands+0xda0>
ffffffffc0201bf6:	00005617          	auipc	a2,0x5
ffffffffc0201bfa:	09a60613          	addi	a2,a2,154 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201bfe:	0a800593          	li	a1,168
ffffffffc0201c02:	00005517          	auipc	a0,0x5
ffffffffc0201c06:	5de50513          	addi	a0,a0,1502 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201c0a:	845fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201c0e:	00005697          	auipc	a3,0x5
ffffffffc0201c12:	62a68693          	addi	a3,a3,1578 # ffffffffc0207238 <commands+0xd80>
ffffffffc0201c16:	00005617          	auipc	a2,0x5
ffffffffc0201c1a:	07a60613          	addi	a2,a2,122 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201c1e:	0a700593          	li	a1,167
ffffffffc0201c22:	00005517          	auipc	a0,0x5
ffffffffc0201c26:	5be50513          	addi	a0,a0,1470 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201c2a:	825fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201c2e:	00005697          	auipc	a3,0x5
ffffffffc0201c32:	62a68693          	addi	a3,a3,1578 # ffffffffc0207258 <commands+0xda0>
ffffffffc0201c36:	00005617          	auipc	a2,0x5
ffffffffc0201c3a:	05a60613          	addi	a2,a2,90 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201c3e:	08f00593          	li	a1,143
ffffffffc0201c42:	00005517          	auipc	a0,0x5
ffffffffc0201c46:	59e50513          	addi	a0,a0,1438 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201c4a:	805fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(count == 0);
ffffffffc0201c4e:	00006697          	auipc	a3,0x6
ffffffffc0201c52:	8b268693          	addi	a3,a3,-1870 # ffffffffc0207500 <commands+0x1048>
ffffffffc0201c56:	00005617          	auipc	a2,0x5
ffffffffc0201c5a:	03a60613          	addi	a2,a2,58 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201c5e:	0fc00593          	li	a1,252
ffffffffc0201c62:	00005517          	auipc	a0,0x5
ffffffffc0201c66:	57e50513          	addi	a0,a0,1406 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201c6a:	fe4fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free == 0);
ffffffffc0201c6e:	00005697          	auipc	a3,0x5
ffffffffc0201c72:	73268693          	addi	a3,a3,1842 # ffffffffc02073a0 <commands+0xee8>
ffffffffc0201c76:	00005617          	auipc	a2,0x5
ffffffffc0201c7a:	01a60613          	addi	a2,a2,26 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201c7e:	0f000593          	li	a1,240
ffffffffc0201c82:	00005517          	auipc	a0,0x5
ffffffffc0201c86:	55e50513          	addi	a0,a0,1374 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201c8a:	fc4fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201c8e:	00005697          	auipc	a3,0x5
ffffffffc0201c92:	6b268693          	addi	a3,a3,1714 # ffffffffc0207340 <commands+0xe88>
ffffffffc0201c96:	00005617          	auipc	a2,0x5
ffffffffc0201c9a:	ffa60613          	addi	a2,a2,-6 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201c9e:	0ee00593          	li	a1,238
ffffffffc0201ca2:	00005517          	auipc	a0,0x5
ffffffffc0201ca6:	53e50513          	addi	a0,a0,1342 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201caa:	fa4fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0201cae:	00005697          	auipc	a3,0x5
ffffffffc0201cb2:	65268693          	addi	a3,a3,1618 # ffffffffc0207300 <commands+0xe48>
ffffffffc0201cb6:	00005617          	auipc	a2,0x5
ffffffffc0201cba:	fda60613          	addi	a2,a2,-38 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201cbe:	09500593          	li	a1,149
ffffffffc0201cc2:	00005517          	auipc	a0,0x5
ffffffffc0201cc6:	51e50513          	addi	a0,a0,1310 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201cca:	f84fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0201cce:	00005697          	auipc	a3,0x5
ffffffffc0201cd2:	7f268693          	addi	a3,a3,2034 # ffffffffc02074c0 <commands+0x1008>
ffffffffc0201cd6:	00005617          	auipc	a2,0x5
ffffffffc0201cda:	fba60613          	addi	a2,a2,-70 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201cde:	0e800593          	li	a1,232
ffffffffc0201ce2:	00005517          	auipc	a0,0x5
ffffffffc0201ce6:	4fe50513          	addi	a0,a0,1278 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201cea:	f64fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201cee:	00005697          	auipc	a3,0x5
ffffffffc0201cf2:	7b268693          	addi	a3,a3,1970 # ffffffffc02074a0 <commands+0xfe8>
ffffffffc0201cf6:	00005617          	auipc	a2,0x5
ffffffffc0201cfa:	f9a60613          	addi	a2,a2,-102 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201cfe:	0e600593          	li	a1,230
ffffffffc0201d02:	00005517          	auipc	a0,0x5
ffffffffc0201d06:	4de50513          	addi	a0,a0,1246 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201d0a:	f44fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201d0e:	00005697          	auipc	a3,0x5
ffffffffc0201d12:	76a68693          	addi	a3,a3,1898 # ffffffffc0207478 <commands+0xfc0>
ffffffffc0201d16:	00005617          	auipc	a2,0x5
ffffffffc0201d1a:	f7a60613          	addi	a2,a2,-134 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201d1e:	0e400593          	li	a1,228
ffffffffc0201d22:	00005517          	auipc	a0,0x5
ffffffffc0201d26:	4be50513          	addi	a0,a0,1214 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201d2a:	f24fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0201d2e:	00005697          	auipc	a3,0x5
ffffffffc0201d32:	72268693          	addi	a3,a3,1826 # ffffffffc0207450 <commands+0xf98>
ffffffffc0201d36:	00005617          	auipc	a2,0x5
ffffffffc0201d3a:	f5a60613          	addi	a2,a2,-166 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201d3e:	0e300593          	li	a1,227
ffffffffc0201d42:	00005517          	auipc	a0,0x5
ffffffffc0201d46:	49e50513          	addi	a0,a0,1182 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201d4a:	f04fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(p0 + 2 == p1);
ffffffffc0201d4e:	00005697          	auipc	a3,0x5
ffffffffc0201d52:	6f268693          	addi	a3,a3,1778 # ffffffffc0207440 <commands+0xf88>
ffffffffc0201d56:	00005617          	auipc	a2,0x5
ffffffffc0201d5a:	f3a60613          	addi	a2,a2,-198 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201d5e:	0de00593          	li	a1,222
ffffffffc0201d62:	00005517          	auipc	a0,0x5
ffffffffc0201d66:	47e50513          	addi	a0,a0,1150 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201d6a:	ee4fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201d6e:	00005697          	auipc	a3,0x5
ffffffffc0201d72:	5d268693          	addi	a3,a3,1490 # ffffffffc0207340 <commands+0xe88>
ffffffffc0201d76:	00005617          	auipc	a2,0x5
ffffffffc0201d7a:	f1a60613          	addi	a2,a2,-230 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201d7e:	0dd00593          	li	a1,221
ffffffffc0201d82:	00005517          	auipc	a0,0x5
ffffffffc0201d86:	45e50513          	addi	a0,a0,1118 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201d8a:	ec4fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0201d8e:	00005697          	auipc	a3,0x5
ffffffffc0201d92:	69268693          	addi	a3,a3,1682 # ffffffffc0207420 <commands+0xf68>
ffffffffc0201d96:	00005617          	auipc	a2,0x5
ffffffffc0201d9a:	efa60613          	addi	a2,a2,-262 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201d9e:	0dc00593          	li	a1,220
ffffffffc0201da2:	00005517          	auipc	a0,0x5
ffffffffc0201da6:	43e50513          	addi	a0,a0,1086 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201daa:	ea4fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0201dae:	00005697          	auipc	a3,0x5
ffffffffc0201db2:	64268693          	addi	a3,a3,1602 # ffffffffc02073f0 <commands+0xf38>
ffffffffc0201db6:	00005617          	auipc	a2,0x5
ffffffffc0201dba:	eda60613          	addi	a2,a2,-294 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201dbe:	0db00593          	li	a1,219
ffffffffc0201dc2:	00005517          	auipc	a0,0x5
ffffffffc0201dc6:	41e50513          	addi	a0,a0,1054 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201dca:	e84fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc0201dce:	00005697          	auipc	a3,0x5
ffffffffc0201dd2:	60a68693          	addi	a3,a3,1546 # ffffffffc02073d8 <commands+0xf20>
ffffffffc0201dd6:	00005617          	auipc	a2,0x5
ffffffffc0201dda:	eba60613          	addi	a2,a2,-326 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201dde:	0da00593          	li	a1,218
ffffffffc0201de2:	00005517          	auipc	a0,0x5
ffffffffc0201de6:	3fe50513          	addi	a0,a0,1022 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201dea:	e64fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201dee:	00005697          	auipc	a3,0x5
ffffffffc0201df2:	55268693          	addi	a3,a3,1362 # ffffffffc0207340 <commands+0xe88>
ffffffffc0201df6:	00005617          	auipc	a2,0x5
ffffffffc0201dfa:	e9a60613          	addi	a2,a2,-358 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201dfe:	0d400593          	li	a1,212
ffffffffc0201e02:	00005517          	auipc	a0,0x5
ffffffffc0201e06:	3de50513          	addi	a0,a0,990 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201e0a:	e44fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(!PageProperty(p0));
ffffffffc0201e0e:	00005697          	auipc	a3,0x5
ffffffffc0201e12:	5b268693          	addi	a3,a3,1458 # ffffffffc02073c0 <commands+0xf08>
ffffffffc0201e16:	00005617          	auipc	a2,0x5
ffffffffc0201e1a:	e7a60613          	addi	a2,a2,-390 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201e1e:	0cf00593          	li	a1,207
ffffffffc0201e22:	00005517          	auipc	a0,0x5
ffffffffc0201e26:	3be50513          	addi	a0,a0,958 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201e2a:	e24fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0201e2e:	00005697          	auipc	a3,0x5
ffffffffc0201e32:	6b268693          	addi	a3,a3,1714 # ffffffffc02074e0 <commands+0x1028>
ffffffffc0201e36:	00005617          	auipc	a2,0x5
ffffffffc0201e3a:	e5a60613          	addi	a2,a2,-422 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201e3e:	0ed00593          	li	a1,237
ffffffffc0201e42:	00005517          	auipc	a0,0x5
ffffffffc0201e46:	39e50513          	addi	a0,a0,926 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201e4a:	e04fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == 0);
ffffffffc0201e4e:	00005697          	auipc	a3,0x5
ffffffffc0201e52:	6c268693          	addi	a3,a3,1730 # ffffffffc0207510 <commands+0x1058>
ffffffffc0201e56:	00005617          	auipc	a2,0x5
ffffffffc0201e5a:	e3a60613          	addi	a2,a2,-454 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201e5e:	0fd00593          	li	a1,253
ffffffffc0201e62:	00005517          	auipc	a0,0x5
ffffffffc0201e66:	37e50513          	addi	a0,a0,894 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201e6a:	de4fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(total == nr_free_pages());
ffffffffc0201e6e:	00005697          	auipc	a3,0x5
ffffffffc0201e72:	38a68693          	addi	a3,a3,906 # ffffffffc02071f8 <commands+0xd40>
ffffffffc0201e76:	00005617          	auipc	a2,0x5
ffffffffc0201e7a:	e1a60613          	addi	a2,a2,-486 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201e7e:	0c900593          	li	a1,201
ffffffffc0201e82:	00005517          	auipc	a0,0x5
ffffffffc0201e86:	35e50513          	addi	a0,a0,862 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201e8a:	dc4fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201e8e:	00005697          	auipc	a3,0x5
ffffffffc0201e92:	3aa68693          	addi	a3,a3,938 # ffffffffc0207238 <commands+0xd80>
ffffffffc0201e96:	00005617          	auipc	a2,0x5
ffffffffc0201e9a:	dfa60613          	addi	a2,a2,-518 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201e9e:	08e00593          	li	a1,142
ffffffffc0201ea2:	00005517          	auipc	a0,0x5
ffffffffc0201ea6:	33e50513          	addi	a0,a0,830 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201eaa:	da4fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201eae <default_free_pages>:
{
ffffffffc0201eae:	1141                	addi	sp,sp,-16
ffffffffc0201eb0:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201eb2:	10058363          	beqz	a1,ffffffffc0201fb8 <default_free_pages+0x10a>
    for (; p != base + n; p++)
ffffffffc0201eb6:	00659693          	slli	a3,a1,0x6
ffffffffc0201eba:	96aa                	add	a3,a3,a0
ffffffffc0201ebc:	87aa                	mv	a5,a0
ffffffffc0201ebe:	02d50063          	beq	a0,a3,ffffffffc0201ede <default_free_pages+0x30>
ffffffffc0201ec2:	6798                	ld	a4,8(a5)
ffffffffc0201ec4:	8b05                	andi	a4,a4,1
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201ec6:	eb69                	bnez	a4,ffffffffc0201f98 <default_free_pages+0xea>
ffffffffc0201ec8:	6798                	ld	a4,8(a5)
ffffffffc0201eca:	8b09                	andi	a4,a4,2
ffffffffc0201ecc:	e771                	bnez	a4,ffffffffc0201f98 <default_free_pages+0xea>
        p->flags = 0;
ffffffffc0201ece:	0007b423          	sd	zero,8(a5)
}

static inline void
set_page_ref(struct Page *page, int val)
{
    page->ref = val;
ffffffffc0201ed2:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p++)
ffffffffc0201ed6:	04078793          	addi	a5,a5,64
ffffffffc0201eda:	fed794e3          	bne	a5,a3,ffffffffc0201ec2 <default_free_pages+0x14>
    base->property = n;
ffffffffc0201ede:	2581                	sext.w	a1,a1
ffffffffc0201ee0:	c90c                	sw	a1,16(a0)
    SetPageProperty(base);
ffffffffc0201ee2:	00850893          	addi	a7,a0,8
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201ee6:	4789                	li	a5,2
ffffffffc0201ee8:	40f8b02f          	amoor.d	zero,a5,(a7)
    nr_free += n;
ffffffffc0201eec:	000b2717          	auipc	a4,0xb2
ffffffffc0201ef0:	26c70713          	addi	a4,a4,620 # ffffffffc02b4158 <free_area>
ffffffffc0201ef4:	4b10                	lw	a2,16(a4)
    list_entry_t *le = &free_list;
ffffffffc0201ef6:	86ba                	mv	a3,a4
ffffffffc0201ef8:	87ba                	mv	a5,a4
    nr_free += n;
ffffffffc0201efa:	9db1                	addw	a1,a1,a2
ffffffffc0201efc:	cb0c                	sw	a1,16(a4)
    while ((le = list_next(le)) != &free_list && le2page(le, page_link) < base)
ffffffffc0201efe:	a029                	j	ffffffffc0201f08 <default_free_pages+0x5a>
ffffffffc0201f00:	fe878713          	addi	a4,a5,-24
ffffffffc0201f04:	00a77563          	bgeu	a4,a0,ffffffffc0201f0e <default_free_pages+0x60>
ffffffffc0201f08:	679c                	ld	a5,8(a5)
ffffffffc0201f0a:	fed79be3          	bne	a5,a3,ffffffffc0201f00 <default_free_pages+0x52>
    __list_add(elm, listelm->prev, listelm);
ffffffffc0201f0e:	6398                	ld	a4,0(a5)
    list_add_before(le, &(base->page_link));
ffffffffc0201f10:	01850613          	addi	a2,a0,24
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc0201f14:	e390                	sd	a2,0(a5)
ffffffffc0201f16:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc0201f18:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201f1a:	ed18                	sd	a4,24(a0)
    if (le != &free_list)
ffffffffc0201f1c:	00d70d63          	beq	a4,a3,ffffffffc0201f36 <default_free_pages+0x88>
        if (p + p->property == base)
ffffffffc0201f20:	ff872803          	lw	a6,-8(a4)
        p = le2page(le, page_link);
ffffffffc0201f24:	fe870593          	addi	a1,a4,-24
        if (p + p->property == base)
ffffffffc0201f28:	02081313          	slli	t1,a6,0x20
ffffffffc0201f2c:	01a35613          	srli	a2,t1,0x1a
ffffffffc0201f30:	962e                	add	a2,a2,a1
ffffffffc0201f32:	04c50163          	beq	a0,a2,ffffffffc0201f74 <default_free_pages+0xc6>
    if (le != &free_list)
ffffffffc0201f36:	00d78c63          	beq	a5,a3,ffffffffc0201f4e <default_free_pages+0xa0>
        if (base + base->property == p)
ffffffffc0201f3a:	4910                	lw	a2,16(a0)
        p = le2page(le, page_link);
ffffffffc0201f3c:	fe878693          	addi	a3,a5,-24
        if (base + base->property == p)
ffffffffc0201f40:	02061593          	slli	a1,a2,0x20
ffffffffc0201f44:	01a5d713          	srli	a4,a1,0x1a
ffffffffc0201f48:	972a                	add	a4,a4,a0
ffffffffc0201f4a:	00e68563          	beq	a3,a4,ffffffffc0201f54 <default_free_pages+0xa6>
}
ffffffffc0201f4e:	60a2                	ld	ra,8(sp)
ffffffffc0201f50:	0141                	addi	sp,sp,16
ffffffffc0201f52:	8082                	ret
            base->property += p->property;
ffffffffc0201f54:	ff87a703          	lw	a4,-8(a5)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0201f58:	ff078693          	addi	a3,a5,-16
ffffffffc0201f5c:	9e39                	addw	a2,a2,a4
ffffffffc0201f5e:	c910                	sw	a2,16(a0)
ffffffffc0201f60:	5775                	li	a4,-3
ffffffffc0201f62:	60e6b02f          	amoand.d	zero,a4,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201f66:	6398                	ld	a4,0(a5)
ffffffffc0201f68:	679c                	ld	a5,8(a5)
}
ffffffffc0201f6a:	60a2                	ld	ra,8(sp)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc0201f6c:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc0201f6e:	e398                	sd	a4,0(a5)
ffffffffc0201f70:	0141                	addi	sp,sp,16
ffffffffc0201f72:	8082                	ret
            p->property += base->property;
ffffffffc0201f74:	491c                	lw	a5,16(a0)
ffffffffc0201f76:	0107883b          	addw	a6,a5,a6
ffffffffc0201f7a:	ff072c23          	sw	a6,-8(a4)
ffffffffc0201f7e:	57f5                	li	a5,-3
ffffffffc0201f80:	60f8b02f          	amoand.d	zero,a5,(a7)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201f84:	01853803          	ld	a6,24(a0)
ffffffffc0201f88:	7110                	ld	a2,32(a0)
            base = p;
ffffffffc0201f8a:	852e                	mv	a0,a1
    prev->next = next;
ffffffffc0201f8c:	00c83423          	sd	a2,8(a6)
    return listelm->next;
ffffffffc0201f90:	671c                	ld	a5,8(a4)
    next->prev = prev;
ffffffffc0201f92:	01063023          	sd	a6,0(a2)
ffffffffc0201f96:	b745                	j	ffffffffc0201f36 <default_free_pages+0x88>
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201f98:	00005697          	auipc	a3,0x5
ffffffffc0201f9c:	59068693          	addi	a3,a3,1424 # ffffffffc0207528 <commands+0x1070>
ffffffffc0201fa0:	00005617          	auipc	a2,0x5
ffffffffc0201fa4:	cf060613          	addi	a2,a2,-784 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201fa8:	05900593          	li	a1,89
ffffffffc0201fac:	00005517          	auipc	a0,0x5
ffffffffc0201fb0:	23450513          	addi	a0,a0,564 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201fb4:	c9afe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc0201fb8:	00005697          	auipc	a3,0x5
ffffffffc0201fbc:	56868693          	addi	a3,a3,1384 # ffffffffc0207520 <commands+0x1068>
ffffffffc0201fc0:	00005617          	auipc	a2,0x5
ffffffffc0201fc4:	cd060613          	addi	a2,a2,-816 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0201fc8:	05500593          	li	a1,85
ffffffffc0201fcc:	00005517          	auipc	a0,0x5
ffffffffc0201fd0:	21450513          	addi	a0,a0,532 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0201fd4:	c7afe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0201fd8 <default_alloc_pages>:
    assert(n > 0);
ffffffffc0201fd8:	c941                	beqz	a0,ffffffffc0202068 <default_alloc_pages+0x90>
    if (n > nr_free)
ffffffffc0201fda:	000b2597          	auipc	a1,0xb2
ffffffffc0201fde:	17e58593          	addi	a1,a1,382 # ffffffffc02b4158 <free_area>
ffffffffc0201fe2:	0105a803          	lw	a6,16(a1)
ffffffffc0201fe6:	872a                	mv	a4,a0
ffffffffc0201fe8:	02081793          	slli	a5,a6,0x20
ffffffffc0201fec:	9381                	srli	a5,a5,0x20
ffffffffc0201fee:	00a7ee63          	bltu	a5,a0,ffffffffc020200a <default_alloc_pages+0x32>
    list_entry_t *le = &free_list;
ffffffffc0201ff2:	87ae                	mv	a5,a1
ffffffffc0201ff4:	a801                	j	ffffffffc0202004 <default_alloc_pages+0x2c>
        if (p->property >= n)
ffffffffc0201ff6:	ff87a683          	lw	a3,-8(a5)
ffffffffc0201ffa:	02069613          	slli	a2,a3,0x20
ffffffffc0201ffe:	9201                	srli	a2,a2,0x20
ffffffffc0202000:	00e67763          	bgeu	a2,a4,ffffffffc020200e <default_alloc_pages+0x36>
    return listelm->next;
ffffffffc0202004:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list)
ffffffffc0202006:	feb798e3          	bne	a5,a1,ffffffffc0201ff6 <default_alloc_pages+0x1e>
        return NULL;
ffffffffc020200a:	4501                	li	a0,0
}
ffffffffc020200c:	8082                	ret
    return listelm->prev;
ffffffffc020200e:	0007b883          	ld	a7,0(a5)
    __list_del(listelm->prev, listelm->next);
ffffffffc0202012:	0087b303          	ld	t1,8(a5)
        struct Page *p = le2page(le, page_link);
ffffffffc0202016:	fe878513          	addi	a0,a5,-24
            rest->property = page->property - n;
ffffffffc020201a:	00070e1b          	sext.w	t3,a4
    prev->next = next;
ffffffffc020201e:	0068b423          	sd	t1,8(a7)
    next->prev = prev;
ffffffffc0202022:	01133023          	sd	a7,0(t1)
        if (page->property > n)
ffffffffc0202026:	02c77863          	bgeu	a4,a2,ffffffffc0202056 <default_alloc_pages+0x7e>
            struct Page *rest = page + n;
ffffffffc020202a:	071a                	slli	a4,a4,0x6
ffffffffc020202c:	972a                	add	a4,a4,a0
            rest->property = page->property - n;
ffffffffc020202e:	41c686bb          	subw	a3,a3,t3
ffffffffc0202032:	cb14                	sw	a3,16(a4)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0202034:	00870613          	addi	a2,a4,8
ffffffffc0202038:	4689                	li	a3,2
ffffffffc020203a:	40d6302f          	amoor.d	zero,a3,(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc020203e:	0088b683          	ld	a3,8(a7)
            list_add(prev, &(rest->page_link));
ffffffffc0202042:	01870613          	addi	a2,a4,24
        nr_free -= n;
ffffffffc0202046:	0105a803          	lw	a6,16(a1)
    prev->next = next->prev = elm;
ffffffffc020204a:	e290                	sd	a2,0(a3)
ffffffffc020204c:	00c8b423          	sd	a2,8(a7)
    elm->next = next;
ffffffffc0202050:	f314                	sd	a3,32(a4)
    elm->prev = prev;
ffffffffc0202052:	01173c23          	sd	a7,24(a4)
ffffffffc0202056:	41c8083b          	subw	a6,a6,t3
ffffffffc020205a:	0105a823          	sw	a6,16(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc020205e:	5775                	li	a4,-3
ffffffffc0202060:	17c1                	addi	a5,a5,-16
ffffffffc0202062:	60e7b02f          	amoand.d	zero,a4,(a5)
}
ffffffffc0202066:	8082                	ret
{
ffffffffc0202068:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc020206a:	00005697          	auipc	a3,0x5
ffffffffc020206e:	4b668693          	addi	a3,a3,1206 # ffffffffc0207520 <commands+0x1068>
ffffffffc0202072:	00005617          	auipc	a2,0x5
ffffffffc0202076:	c1e60613          	addi	a2,a2,-994 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020207a:	02e00593          	li	a1,46
ffffffffc020207e:	00005517          	auipc	a0,0x5
ffffffffc0202082:	16250513          	addi	a0,a0,354 # ffffffffc02071e0 <commands+0xd28>
{
ffffffffc0202086:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0202088:	bc6fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020208c <default_init_memmap>:
{
ffffffffc020208c:	1141                	addi	sp,sp,-16
ffffffffc020208e:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0202090:	c5c9                	beqz	a1,ffffffffc020211a <default_init_memmap+0x8e>
    for (; p != base + n; p++)
ffffffffc0202092:	00659693          	slli	a3,a1,0x6
ffffffffc0202096:	96aa                	add	a3,a3,a0
ffffffffc0202098:	87aa                	mv	a5,a0
ffffffffc020209a:	00d50f63          	beq	a0,a3,ffffffffc02020b8 <default_init_memmap+0x2c>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc020209e:	6798                	ld	a4,8(a5)
ffffffffc02020a0:	8b05                	andi	a4,a4,1
        assert(PageReserved(p));
ffffffffc02020a2:	cf29                	beqz	a4,ffffffffc02020fc <default_init_memmap+0x70>
        p->flags = p->property = 0;
ffffffffc02020a4:	0007a823          	sw	zero,16(a5)
ffffffffc02020a8:	0007b423          	sd	zero,8(a5)
ffffffffc02020ac:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p++)
ffffffffc02020b0:	04078793          	addi	a5,a5,64
ffffffffc02020b4:	fef695e3          	bne	a3,a5,ffffffffc020209e <default_init_memmap+0x12>
    base->property = n;
ffffffffc02020b8:	2581                	sext.w	a1,a1
ffffffffc02020ba:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc02020bc:	4789                	li	a5,2
ffffffffc02020be:	00850713          	addi	a4,a0,8
ffffffffc02020c2:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc02020c6:	000b2717          	auipc	a4,0xb2
ffffffffc02020ca:	09270713          	addi	a4,a4,146 # ffffffffc02b4158 <free_area>
ffffffffc02020ce:	4b10                	lw	a2,16(a4)
    list_entry_t *le = &free_list;
ffffffffc02020d0:	86ba                	mv	a3,a4
ffffffffc02020d2:	87ba                	mv	a5,a4
    nr_free += n;
ffffffffc02020d4:	9db1                	addw	a1,a1,a2
ffffffffc02020d6:	cb0c                	sw	a1,16(a4)
    while ((le = list_next(le)) != &free_list && le2page(le, page_link) < base)
ffffffffc02020d8:	a029                	j	ffffffffc02020e2 <default_init_memmap+0x56>
ffffffffc02020da:	fe878713          	addi	a4,a5,-24
ffffffffc02020de:	00a77563          	bgeu	a4,a0,ffffffffc02020e8 <default_init_memmap+0x5c>
    return listelm->next;
ffffffffc02020e2:	679c                	ld	a5,8(a5)
ffffffffc02020e4:	fed79be3          	bne	a5,a3,ffffffffc02020da <default_init_memmap+0x4e>
    __list_add(elm, listelm->prev, listelm);
ffffffffc02020e8:	6398                	ld	a4,0(a5)
    list_add_before(le, &(base->page_link));
ffffffffc02020ea:	01850693          	addi	a3,a0,24
    prev->next = next->prev = elm;
ffffffffc02020ee:	e394                	sd	a3,0(a5)
}
ffffffffc02020f0:	60a2                	ld	ra,8(sp)
ffffffffc02020f2:	e714                	sd	a3,8(a4)
    elm->next = next;
ffffffffc02020f4:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02020f6:	ed18                	sd	a4,24(a0)
ffffffffc02020f8:	0141                	addi	sp,sp,16
ffffffffc02020fa:	8082                	ret
        assert(PageReserved(p));
ffffffffc02020fc:	00005697          	auipc	a3,0x5
ffffffffc0202100:	45468693          	addi	a3,a3,1108 # ffffffffc0207550 <commands+0x1098>
ffffffffc0202104:	00005617          	auipc	a2,0x5
ffffffffc0202108:	b8c60613          	addi	a2,a2,-1140 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020210c:	45ed                	li	a1,27
ffffffffc020210e:	00005517          	auipc	a0,0x5
ffffffffc0202112:	0d250513          	addi	a0,a0,210 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0202116:	b38fe0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(n > 0);
ffffffffc020211a:	00005697          	auipc	a3,0x5
ffffffffc020211e:	40668693          	addi	a3,a3,1030 # ffffffffc0207520 <commands+0x1068>
ffffffffc0202122:	00005617          	auipc	a2,0x5
ffffffffc0202126:	b6e60613          	addi	a2,a2,-1170 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020212a:	45dd                	li	a1,23
ffffffffc020212c:	00005517          	auipc	a0,0x5
ffffffffc0202130:	0b450513          	addi	a0,a0,180 # ffffffffc02071e0 <commands+0xd28>
ffffffffc0202134:	b1afe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202138 <slob_free>:
static void slob_free(void *block, int size)
{
	slob_t *cur, *b = (slob_t *)block;
	unsigned long flags;

	if (!block)
ffffffffc0202138:	c94d                	beqz	a0,ffffffffc02021ea <slob_free+0xb2>
{
ffffffffc020213a:	1141                	addi	sp,sp,-16
ffffffffc020213c:	e022                	sd	s0,0(sp)
ffffffffc020213e:	e406                	sd	ra,8(sp)
ffffffffc0202140:	842a                	mv	s0,a0
		return;

	if (size)
ffffffffc0202142:	e9c1                	bnez	a1,ffffffffc02021d2 <slob_free+0x9a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202144:	100027f3          	csrr	a5,sstatus
ffffffffc0202148:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc020214a:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020214c:	ebd9                	bnez	a5,ffffffffc02021e2 <slob_free+0xaa>
		b->units = SLOB_UNITS(size);

	/* Find reinsertion point */
	spin_lock_irqsave(&slob_lock, flags);
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc020214e:	000b2617          	auipc	a2,0xb2
ffffffffc0202152:	bfa60613          	addi	a2,a2,-1030 # ffffffffc02b3d48 <slobfree>
ffffffffc0202156:	621c                	ld	a5,0(a2)
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0202158:	873e                	mv	a4,a5
	for (cur = slobfree; !(b > cur && b < cur->next); cur = cur->next)
ffffffffc020215a:	679c                	ld	a5,8(a5)
ffffffffc020215c:	02877a63          	bgeu	a4,s0,ffffffffc0202190 <slob_free+0x58>
ffffffffc0202160:	00f46463          	bltu	s0,a5,ffffffffc0202168 <slob_free+0x30>
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0202164:	fef76ae3          	bltu	a4,a5,ffffffffc0202158 <slob_free+0x20>
			break;

	if (b + b->units == cur->next)
ffffffffc0202168:	400c                	lw	a1,0(s0)
ffffffffc020216a:	00459693          	slli	a3,a1,0x4
ffffffffc020216e:	96a2                	add	a3,a3,s0
ffffffffc0202170:	02d78a63          	beq	a5,a3,ffffffffc02021a4 <slob_free+0x6c>
		b->next = cur->next->next;
	}
	else
		b->next = cur->next;

	if (cur + cur->units == b)
ffffffffc0202174:	4314                	lw	a3,0(a4)
		b->next = cur->next;
ffffffffc0202176:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc0202178:	00469793          	slli	a5,a3,0x4
ffffffffc020217c:	97ba                	add	a5,a5,a4
ffffffffc020217e:	02f40e63          	beq	s0,a5,ffffffffc02021ba <slob_free+0x82>
	{
		cur->units += b->units;
		cur->next = b->next;
	}
	else
		cur->next = b;
ffffffffc0202182:	e700                	sd	s0,8(a4)

	slobfree = cur;
ffffffffc0202184:	e218                	sd	a4,0(a2)
    if (flag)
ffffffffc0202186:	e129                	bnez	a0,ffffffffc02021c8 <slob_free+0x90>

	spin_unlock_irqrestore(&slob_lock, flags);
}
ffffffffc0202188:	60a2                	ld	ra,8(sp)
ffffffffc020218a:	6402                	ld	s0,0(sp)
ffffffffc020218c:	0141                	addi	sp,sp,16
ffffffffc020218e:	8082                	ret
		if (cur >= cur->next && (b > cur || b < cur->next))
ffffffffc0202190:	fcf764e3          	bltu	a4,a5,ffffffffc0202158 <slob_free+0x20>
ffffffffc0202194:	fcf472e3          	bgeu	s0,a5,ffffffffc0202158 <slob_free+0x20>
	if (b + b->units == cur->next)
ffffffffc0202198:	400c                	lw	a1,0(s0)
ffffffffc020219a:	00459693          	slli	a3,a1,0x4
ffffffffc020219e:	96a2                	add	a3,a3,s0
ffffffffc02021a0:	fcd79ae3          	bne	a5,a3,ffffffffc0202174 <slob_free+0x3c>
		b->units += cur->next->units;
ffffffffc02021a4:	4394                	lw	a3,0(a5)
		b->next = cur->next->next;
ffffffffc02021a6:	679c                	ld	a5,8(a5)
		b->units += cur->next->units;
ffffffffc02021a8:	9db5                	addw	a1,a1,a3
ffffffffc02021aa:	c00c                	sw	a1,0(s0)
	if (cur + cur->units == b)
ffffffffc02021ac:	4314                	lw	a3,0(a4)
		b->next = cur->next->next;
ffffffffc02021ae:	e41c                	sd	a5,8(s0)
	if (cur + cur->units == b)
ffffffffc02021b0:	00469793          	slli	a5,a3,0x4
ffffffffc02021b4:	97ba                	add	a5,a5,a4
ffffffffc02021b6:	fcf416e3          	bne	s0,a5,ffffffffc0202182 <slob_free+0x4a>
		cur->units += b->units;
ffffffffc02021ba:	401c                	lw	a5,0(s0)
		cur->next = b->next;
ffffffffc02021bc:	640c                	ld	a1,8(s0)
	slobfree = cur;
ffffffffc02021be:	e218                	sd	a4,0(a2)
		cur->units += b->units;
ffffffffc02021c0:	9ebd                	addw	a3,a3,a5
ffffffffc02021c2:	c314                	sw	a3,0(a4)
		cur->next = b->next;
ffffffffc02021c4:	e70c                	sd	a1,8(a4)
ffffffffc02021c6:	d169                	beqz	a0,ffffffffc0202188 <slob_free+0x50>
}
ffffffffc02021c8:	6402                	ld	s0,0(sp)
ffffffffc02021ca:	60a2                	ld	ra,8(sp)
ffffffffc02021cc:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc02021ce:	fa0fe06f          	j	ffffffffc020096e <intr_enable>
		b->units = SLOB_UNITS(size);
ffffffffc02021d2:	25bd                	addiw	a1,a1,15
ffffffffc02021d4:	8191                	srli	a1,a1,0x4
ffffffffc02021d6:	c10c                	sw	a1,0(a0)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02021d8:	100027f3          	csrr	a5,sstatus
ffffffffc02021dc:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc02021de:	4501                	li	a0,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02021e0:	d7bd                	beqz	a5,ffffffffc020214e <slob_free+0x16>
        intr_disable();
ffffffffc02021e2:	f92fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02021e6:	4505                	li	a0,1
ffffffffc02021e8:	b79d                	j	ffffffffc020214e <slob_free+0x16>
ffffffffc02021ea:	8082                	ret

ffffffffc02021ec <__slob_get_free_pages.constprop.0>:
	struct Page *page = alloc_pages(1 << order);
ffffffffc02021ec:	4785                	li	a5,1
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc02021ee:	1141                	addi	sp,sp,-16
	struct Page *page = alloc_pages(1 << order);
ffffffffc02021f0:	00a7953b          	sllw	a0,a5,a0
static void *__slob_get_free_pages(gfp_t gfp, int order)
ffffffffc02021f4:	e406                	sd	ra,8(sp)
	struct Page *page = alloc_pages(1 << order);
ffffffffc02021f6:	352000ef          	jal	ra,ffffffffc0202548 <alloc_pages>
	if (!page)
ffffffffc02021fa:	c91d                	beqz	a0,ffffffffc0202230 <__slob_get_free_pages.constprop.0+0x44>
    return page - pages + nbase;
ffffffffc02021fc:	000b6697          	auipc	a3,0xb6
ffffffffc0202200:	fcc6b683          	ld	a3,-52(a3) # ffffffffc02b81c8 <pages>
ffffffffc0202204:	8d15                	sub	a0,a0,a3
ffffffffc0202206:	8519                	srai	a0,a0,0x6
ffffffffc0202208:	00006697          	auipc	a3,0x6
ffffffffc020220c:	4006b683          	ld	a3,1024(a3) # ffffffffc0208608 <nbase>
ffffffffc0202210:	9536                	add	a0,a0,a3
    return KADDR(page2pa(page));
ffffffffc0202212:	00c51793          	slli	a5,a0,0xc
ffffffffc0202216:	83b1                	srli	a5,a5,0xc
ffffffffc0202218:	000b6717          	auipc	a4,0xb6
ffffffffc020221c:	fa873703          	ld	a4,-88(a4) # ffffffffc02b81c0 <npage>
    return page2ppn(page) << PGSHIFT;
ffffffffc0202220:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0202222:	00e7fa63          	bgeu	a5,a4,ffffffffc0202236 <__slob_get_free_pages.constprop.0+0x4a>
ffffffffc0202226:	000b6697          	auipc	a3,0xb6
ffffffffc020222a:	fba6b683          	ld	a3,-70(a3) # ffffffffc02b81e0 <va_pa_offset>
ffffffffc020222e:	9536                	add	a0,a0,a3
}
ffffffffc0202230:	60a2                	ld	ra,8(sp)
ffffffffc0202232:	0141                	addi	sp,sp,16
ffffffffc0202234:	8082                	ret
ffffffffc0202236:	86aa                	mv	a3,a0
ffffffffc0202238:	00005617          	auipc	a2,0x5
ffffffffc020223c:	a8860613          	addi	a2,a2,-1400 # ffffffffc0206cc0 <commands+0x808>
ffffffffc0202240:	07100593          	li	a1,113
ffffffffc0202244:	00005517          	auipc	a0,0x5
ffffffffc0202248:	9cc50513          	addi	a0,a0,-1588 # ffffffffc0206c10 <commands+0x758>
ffffffffc020224c:	a02fe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202250 <slob_alloc.constprop.0>:
static void *slob_alloc(size_t size, gfp_t gfp, int align)
ffffffffc0202250:	1101                	addi	sp,sp,-32
ffffffffc0202252:	ec06                	sd	ra,24(sp)
ffffffffc0202254:	e822                	sd	s0,16(sp)
ffffffffc0202256:	e426                	sd	s1,8(sp)
ffffffffc0202258:	e04a                	sd	s2,0(sp)
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc020225a:	01050713          	addi	a4,a0,16
ffffffffc020225e:	6785                	lui	a5,0x1
ffffffffc0202260:	0cf77363          	bgeu	a4,a5,ffffffffc0202326 <slob_alloc.constprop.0+0xd6>
	int delta = 0, units = SLOB_UNITS(size);
ffffffffc0202264:	00f50493          	addi	s1,a0,15
ffffffffc0202268:	8091                	srli	s1,s1,0x4
ffffffffc020226a:	2481                	sext.w	s1,s1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020226c:	10002673          	csrr	a2,sstatus
ffffffffc0202270:	8a09                	andi	a2,a2,2
ffffffffc0202272:	e25d                	bnez	a2,ffffffffc0202318 <slob_alloc.constprop.0+0xc8>
	prev = slobfree;
ffffffffc0202274:	000b2917          	auipc	s2,0xb2
ffffffffc0202278:	ad490913          	addi	s2,s2,-1324 # ffffffffc02b3d48 <slobfree>
ffffffffc020227c:	00093683          	ld	a3,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc0202280:	669c                	ld	a5,8(a3)
		if (cur->units >= units + delta)
ffffffffc0202282:	4398                	lw	a4,0(a5)
ffffffffc0202284:	08975e63          	bge	a4,s1,ffffffffc0202320 <slob_alloc.constprop.0+0xd0>
		if (cur == slobfree)
ffffffffc0202288:	00f68b63          	beq	a3,a5,ffffffffc020229e <slob_alloc.constprop.0+0x4e>
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc020228c:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc020228e:	4018                	lw	a4,0(s0)
ffffffffc0202290:	02975a63          	bge	a4,s1,ffffffffc02022c4 <slob_alloc.constprop.0+0x74>
		if (cur == slobfree)
ffffffffc0202294:	00093683          	ld	a3,0(s2)
ffffffffc0202298:	87a2                	mv	a5,s0
ffffffffc020229a:	fef699e3          	bne	a3,a5,ffffffffc020228c <slob_alloc.constprop.0+0x3c>
    if (flag)
ffffffffc020229e:	ee31                	bnez	a2,ffffffffc02022fa <slob_alloc.constprop.0+0xaa>
			cur = (slob_t *)__slob_get_free_page(gfp);
ffffffffc02022a0:	4501                	li	a0,0
ffffffffc02022a2:	f4bff0ef          	jal	ra,ffffffffc02021ec <__slob_get_free_pages.constprop.0>
ffffffffc02022a6:	842a                	mv	s0,a0
			if (!cur)
ffffffffc02022a8:	cd05                	beqz	a0,ffffffffc02022e0 <slob_alloc.constprop.0+0x90>
			slob_free(cur, PAGE_SIZE);
ffffffffc02022aa:	6585                	lui	a1,0x1
ffffffffc02022ac:	e8dff0ef          	jal	ra,ffffffffc0202138 <slob_free>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02022b0:	10002673          	csrr	a2,sstatus
ffffffffc02022b4:	8a09                	andi	a2,a2,2
ffffffffc02022b6:	ee05                	bnez	a2,ffffffffc02022ee <slob_alloc.constprop.0+0x9e>
			cur = slobfree;
ffffffffc02022b8:	00093783          	ld	a5,0(s2)
	for (cur = prev->next;; prev = cur, cur = cur->next)
ffffffffc02022bc:	6780                	ld	s0,8(a5)
		if (cur->units >= units + delta)
ffffffffc02022be:	4018                	lw	a4,0(s0)
ffffffffc02022c0:	fc974ae3          	blt	a4,s1,ffffffffc0202294 <slob_alloc.constprop.0+0x44>
			if (cur->units == units)	/* exact fit? */
ffffffffc02022c4:	04e48763          	beq	s1,a4,ffffffffc0202312 <slob_alloc.constprop.0+0xc2>
				prev->next = cur + units;
ffffffffc02022c8:	00449693          	slli	a3,s1,0x4
ffffffffc02022cc:	96a2                	add	a3,a3,s0
ffffffffc02022ce:	e794                	sd	a3,8(a5)
				prev->next->next = cur->next;
ffffffffc02022d0:	640c                	ld	a1,8(s0)
				prev->next->units = cur->units - units;
ffffffffc02022d2:	9f05                	subw	a4,a4,s1
ffffffffc02022d4:	c298                	sw	a4,0(a3)
				prev->next->next = cur->next;
ffffffffc02022d6:	e68c                	sd	a1,8(a3)
				cur->units = units;
ffffffffc02022d8:	c004                	sw	s1,0(s0)
			slobfree = prev;
ffffffffc02022da:	00f93023          	sd	a5,0(s2)
    if (flag)
ffffffffc02022de:	e20d                	bnez	a2,ffffffffc0202300 <slob_alloc.constprop.0+0xb0>
}
ffffffffc02022e0:	60e2                	ld	ra,24(sp)
ffffffffc02022e2:	8522                	mv	a0,s0
ffffffffc02022e4:	6442                	ld	s0,16(sp)
ffffffffc02022e6:	64a2                	ld	s1,8(sp)
ffffffffc02022e8:	6902                	ld	s2,0(sp)
ffffffffc02022ea:	6105                	addi	sp,sp,32
ffffffffc02022ec:	8082                	ret
        intr_disable();
ffffffffc02022ee:	e86fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
			cur = slobfree;
ffffffffc02022f2:	00093783          	ld	a5,0(s2)
        return 1;
ffffffffc02022f6:	4605                	li	a2,1
ffffffffc02022f8:	b7d1                	j	ffffffffc02022bc <slob_alloc.constprop.0+0x6c>
        intr_enable();
ffffffffc02022fa:	e74fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02022fe:	b74d                	j	ffffffffc02022a0 <slob_alloc.constprop.0+0x50>
ffffffffc0202300:	e6efe0ef          	jal	ra,ffffffffc020096e <intr_enable>
}
ffffffffc0202304:	60e2                	ld	ra,24(sp)
ffffffffc0202306:	8522                	mv	a0,s0
ffffffffc0202308:	6442                	ld	s0,16(sp)
ffffffffc020230a:	64a2                	ld	s1,8(sp)
ffffffffc020230c:	6902                	ld	s2,0(sp)
ffffffffc020230e:	6105                	addi	sp,sp,32
ffffffffc0202310:	8082                	ret
				prev->next = cur->next; /* unlink */
ffffffffc0202312:	6418                	ld	a4,8(s0)
ffffffffc0202314:	e798                	sd	a4,8(a5)
ffffffffc0202316:	b7d1                	j	ffffffffc02022da <slob_alloc.constprop.0+0x8a>
        intr_disable();
ffffffffc0202318:	e5cfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc020231c:	4605                	li	a2,1
ffffffffc020231e:	bf99                	j	ffffffffc0202274 <slob_alloc.constprop.0+0x24>
		if (cur->units >= units + delta)
ffffffffc0202320:	843e                	mv	s0,a5
ffffffffc0202322:	87b6                	mv	a5,a3
ffffffffc0202324:	b745                	j	ffffffffc02022c4 <slob_alloc.constprop.0+0x74>
	assert((size + SLOB_UNIT) < PAGE_SIZE);
ffffffffc0202326:	00005697          	auipc	a3,0x5
ffffffffc020232a:	28a68693          	addi	a3,a3,650 # ffffffffc02075b0 <default_pmm_manager+0x38>
ffffffffc020232e:	00005617          	auipc	a2,0x5
ffffffffc0202332:	96260613          	addi	a2,a2,-1694 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0202336:	06300593          	li	a1,99
ffffffffc020233a:	00005517          	auipc	a0,0x5
ffffffffc020233e:	29650513          	addi	a0,a0,662 # ffffffffc02075d0 <default_pmm_manager+0x58>
ffffffffc0202342:	90cfe0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202346 <kmalloc_init>:
	cprintf("use SLOB allocator\n");
}

inline void
kmalloc_init(void)
{
ffffffffc0202346:	1141                	addi	sp,sp,-16
	cprintf("use SLOB allocator\n");
ffffffffc0202348:	00005517          	auipc	a0,0x5
ffffffffc020234c:	2a050513          	addi	a0,a0,672 # ffffffffc02075e8 <default_pmm_manager+0x70>
{
ffffffffc0202350:	e406                	sd	ra,8(sp)
	cprintf("use SLOB allocator\n");
ffffffffc0202352:	e43fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
	slob_init();
	cprintf("kmalloc_init() succeeded!\n");
}
ffffffffc0202356:	60a2                	ld	ra,8(sp)
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0202358:	00005517          	auipc	a0,0x5
ffffffffc020235c:	2a850513          	addi	a0,a0,680 # ffffffffc0207600 <default_pmm_manager+0x88>
}
ffffffffc0202360:	0141                	addi	sp,sp,16
	cprintf("kmalloc_init() succeeded!\n");
ffffffffc0202362:	e33fd06f          	j	ffffffffc0200194 <cprintf>

ffffffffc0202366 <kmalloc>:
	return 0;
}

void *
kmalloc(size_t size)
{
ffffffffc0202366:	1101                	addi	sp,sp,-32
ffffffffc0202368:	e04a                	sd	s2,0(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc020236a:	6905                	lui	s2,0x1
{
ffffffffc020236c:	e822                	sd	s0,16(sp)
ffffffffc020236e:	ec06                	sd	ra,24(sp)
ffffffffc0202370:	e426                	sd	s1,8(sp)
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0202372:	fef90793          	addi	a5,s2,-17 # fef <_binary_obj___user_faultread_out_size-0x8bc9>
{
ffffffffc0202376:	842a                	mv	s0,a0
	if (size < PAGE_SIZE - SLOB_UNIT)
ffffffffc0202378:	04a7f963          	bgeu	a5,a0,ffffffffc02023ca <kmalloc+0x64>
	bb = slob_alloc(sizeof(bigblock_t), gfp, 0);
ffffffffc020237c:	4561                	li	a0,24
ffffffffc020237e:	ed3ff0ef          	jal	ra,ffffffffc0202250 <slob_alloc.constprop.0>
ffffffffc0202382:	84aa                	mv	s1,a0
	if (!bb)
ffffffffc0202384:	c929                	beqz	a0,ffffffffc02023d6 <kmalloc+0x70>
	bb->order = find_order(size);
ffffffffc0202386:	0004079b          	sext.w	a5,s0
	int order = 0;
ffffffffc020238a:	4501                	li	a0,0
	for (; size > 4096; size >>= 1)
ffffffffc020238c:	00f95763          	bge	s2,a5,ffffffffc020239a <kmalloc+0x34>
ffffffffc0202390:	6705                	lui	a4,0x1
ffffffffc0202392:	8785                	srai	a5,a5,0x1
		order++;
ffffffffc0202394:	2505                	addiw	a0,a0,1
	for (; size > 4096; size >>= 1)
ffffffffc0202396:	fef74ee3          	blt	a4,a5,ffffffffc0202392 <kmalloc+0x2c>
	bb->order = find_order(size);
ffffffffc020239a:	c088                	sw	a0,0(s1)
	bb->pages = (void *)__slob_get_free_pages(gfp, bb->order);
ffffffffc020239c:	e51ff0ef          	jal	ra,ffffffffc02021ec <__slob_get_free_pages.constprop.0>
ffffffffc02023a0:	e488                	sd	a0,8(s1)
ffffffffc02023a2:	842a                	mv	s0,a0
	if (bb->pages)
ffffffffc02023a4:	c525                	beqz	a0,ffffffffc020240c <kmalloc+0xa6>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02023a6:	100027f3          	csrr	a5,sstatus
ffffffffc02023aa:	8b89                	andi	a5,a5,2
ffffffffc02023ac:	ef8d                	bnez	a5,ffffffffc02023e6 <kmalloc+0x80>
		bb->next = bigblocks;
ffffffffc02023ae:	000b6797          	auipc	a5,0xb6
ffffffffc02023b2:	dfa78793          	addi	a5,a5,-518 # ffffffffc02b81a8 <bigblocks>
ffffffffc02023b6:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc02023b8:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc02023ba:	e898                	sd	a4,16(s1)
	return __kmalloc(size, 0);
}
ffffffffc02023bc:	60e2                	ld	ra,24(sp)
ffffffffc02023be:	8522                	mv	a0,s0
ffffffffc02023c0:	6442                	ld	s0,16(sp)
ffffffffc02023c2:	64a2                	ld	s1,8(sp)
ffffffffc02023c4:	6902                	ld	s2,0(sp)
ffffffffc02023c6:	6105                	addi	sp,sp,32
ffffffffc02023c8:	8082                	ret
		m = slob_alloc(size + SLOB_UNIT, gfp, 0);
ffffffffc02023ca:	0541                	addi	a0,a0,16
ffffffffc02023cc:	e85ff0ef          	jal	ra,ffffffffc0202250 <slob_alloc.constprop.0>
		return m ? (void *)(m + 1) : 0;
ffffffffc02023d0:	01050413          	addi	s0,a0,16
ffffffffc02023d4:	f565                	bnez	a0,ffffffffc02023bc <kmalloc+0x56>
ffffffffc02023d6:	4401                	li	s0,0
}
ffffffffc02023d8:	60e2                	ld	ra,24(sp)
ffffffffc02023da:	8522                	mv	a0,s0
ffffffffc02023dc:	6442                	ld	s0,16(sp)
ffffffffc02023de:	64a2                	ld	s1,8(sp)
ffffffffc02023e0:	6902                	ld	s2,0(sp)
ffffffffc02023e2:	6105                	addi	sp,sp,32
ffffffffc02023e4:	8082                	ret
        intr_disable();
ffffffffc02023e6:	d8efe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		bb->next = bigblocks;
ffffffffc02023ea:	000b6797          	auipc	a5,0xb6
ffffffffc02023ee:	dbe78793          	addi	a5,a5,-578 # ffffffffc02b81a8 <bigblocks>
ffffffffc02023f2:	6398                	ld	a4,0(a5)
		bigblocks = bb;
ffffffffc02023f4:	e384                	sd	s1,0(a5)
		bb->next = bigblocks;
ffffffffc02023f6:	e898                	sd	a4,16(s1)
        intr_enable();
ffffffffc02023f8:	d76fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
		return bb->pages;
ffffffffc02023fc:	6480                	ld	s0,8(s1)
}
ffffffffc02023fe:	60e2                	ld	ra,24(sp)
ffffffffc0202400:	64a2                	ld	s1,8(sp)
ffffffffc0202402:	8522                	mv	a0,s0
ffffffffc0202404:	6442                	ld	s0,16(sp)
ffffffffc0202406:	6902                	ld	s2,0(sp)
ffffffffc0202408:	6105                	addi	sp,sp,32
ffffffffc020240a:	8082                	ret
	slob_free(bb, sizeof(bigblock_t));
ffffffffc020240c:	45e1                	li	a1,24
ffffffffc020240e:	8526                	mv	a0,s1
ffffffffc0202410:	d29ff0ef          	jal	ra,ffffffffc0202138 <slob_free>
	return __kmalloc(size, 0);
ffffffffc0202414:	b765                	j	ffffffffc02023bc <kmalloc+0x56>

ffffffffc0202416 <kfree>:
void kfree(void *block)
{
	bigblock_t *bb, **last = &bigblocks;
	unsigned long flags;

	if (!block)
ffffffffc0202416:	c179                	beqz	a0,ffffffffc02024dc <kfree+0xc6>
{
ffffffffc0202418:	1101                	addi	sp,sp,-32
ffffffffc020241a:	e822                	sd	s0,16(sp)
ffffffffc020241c:	ec06                	sd	ra,24(sp)
ffffffffc020241e:	e426                	sd	s1,8(sp)
		return;

	if (!((unsigned long)block & (PAGE_SIZE - 1)))
ffffffffc0202420:	03451793          	slli	a5,a0,0x34
ffffffffc0202424:	842a                	mv	s0,a0
ffffffffc0202426:	e7c1                	bnez	a5,ffffffffc02024ae <kfree+0x98>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202428:	100027f3          	csrr	a5,sstatus
ffffffffc020242c:	8b89                	andi	a5,a5,2
ffffffffc020242e:	ebc9                	bnez	a5,ffffffffc02024c0 <kfree+0xaa>
	{
		/* might be on the big block list */
		spin_lock_irqsave(&block_lock, flags);
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0202430:	000b6797          	auipc	a5,0xb6
ffffffffc0202434:	d787b783          	ld	a5,-648(a5) # ffffffffc02b81a8 <bigblocks>
    return 0;
ffffffffc0202438:	4601                	li	a2,0
ffffffffc020243a:	cbb5                	beqz	a5,ffffffffc02024ae <kfree+0x98>
	bigblock_t *bb, **last = &bigblocks;
ffffffffc020243c:	000b6697          	auipc	a3,0xb6
ffffffffc0202440:	d6c68693          	addi	a3,a3,-660 # ffffffffc02b81a8 <bigblocks>
ffffffffc0202444:	a021                	j	ffffffffc020244c <kfree+0x36>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc0202446:	01048693          	addi	a3,s1,16
ffffffffc020244a:	c3ad                	beqz	a5,ffffffffc02024ac <kfree+0x96>
		{
			if (bb->pages == block)
ffffffffc020244c:	6798                	ld	a4,8(a5)
ffffffffc020244e:	84be                	mv	s1,a5
			{
				*last = bb->next;
ffffffffc0202450:	6b9c                	ld	a5,16(a5)
			if (bb->pages == block)
ffffffffc0202452:	fe871ae3          	bne	a4,s0,ffffffffc0202446 <kfree+0x30>
				*last = bb->next;
ffffffffc0202456:	e29c                	sd	a5,0(a3)
    if (flag)
ffffffffc0202458:	ee3d                	bnez	a2,ffffffffc02024d6 <kfree+0xc0>
    return pa2page(PADDR(kva));
ffffffffc020245a:	c02007b7          	lui	a5,0xc0200
				spin_unlock_irqrestore(&block_lock, flags);
				__slob_free_pages((unsigned long)block, bb->order);
ffffffffc020245e:	4098                	lw	a4,0(s1)
ffffffffc0202460:	08f46b63          	bltu	s0,a5,ffffffffc02024f6 <kfree+0xe0>
ffffffffc0202464:	000b6697          	auipc	a3,0xb6
ffffffffc0202468:	d7c6b683          	ld	a3,-644(a3) # ffffffffc02b81e0 <va_pa_offset>
ffffffffc020246c:	8c15                	sub	s0,s0,a3
    if (PPN(pa) >= npage)
ffffffffc020246e:	8031                	srli	s0,s0,0xc
ffffffffc0202470:	000b6797          	auipc	a5,0xb6
ffffffffc0202474:	d507b783          	ld	a5,-688(a5) # ffffffffc02b81c0 <npage>
ffffffffc0202478:	06f47363          	bgeu	s0,a5,ffffffffc02024de <kfree+0xc8>
    return &pages[PPN(pa) - nbase];
ffffffffc020247c:	00006517          	auipc	a0,0x6
ffffffffc0202480:	18c53503          	ld	a0,396(a0) # ffffffffc0208608 <nbase>
ffffffffc0202484:	8c09                	sub	s0,s0,a0
ffffffffc0202486:	041a                	slli	s0,s0,0x6
	free_pages(kva2page(kva), 1 << order);
ffffffffc0202488:	000b6517          	auipc	a0,0xb6
ffffffffc020248c:	d4053503          	ld	a0,-704(a0) # ffffffffc02b81c8 <pages>
ffffffffc0202490:	4585                	li	a1,1
ffffffffc0202492:	9522                	add	a0,a0,s0
ffffffffc0202494:	00e595bb          	sllw	a1,a1,a4
ffffffffc0202498:	0ee000ef          	jal	ra,ffffffffc0202586 <free_pages>
		spin_unlock_irqrestore(&block_lock, flags);
	}

	slob_free((slob_t *)block - 1, 0);
	return;
}
ffffffffc020249c:	6442                	ld	s0,16(sp)
ffffffffc020249e:	60e2                	ld	ra,24(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc02024a0:	8526                	mv	a0,s1
}
ffffffffc02024a2:	64a2                	ld	s1,8(sp)
				slob_free(bb, sizeof(bigblock_t));
ffffffffc02024a4:	45e1                	li	a1,24
}
ffffffffc02024a6:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc02024a8:	c91ff06f          	j	ffffffffc0202138 <slob_free>
ffffffffc02024ac:	e215                	bnez	a2,ffffffffc02024d0 <kfree+0xba>
ffffffffc02024ae:	ff040513          	addi	a0,s0,-16
}
ffffffffc02024b2:	6442                	ld	s0,16(sp)
ffffffffc02024b4:	60e2                	ld	ra,24(sp)
ffffffffc02024b6:	64a2                	ld	s1,8(sp)
	slob_free((slob_t *)block - 1, 0);
ffffffffc02024b8:	4581                	li	a1,0
}
ffffffffc02024ba:	6105                	addi	sp,sp,32
	slob_free((slob_t *)block - 1, 0);
ffffffffc02024bc:	c7dff06f          	j	ffffffffc0202138 <slob_free>
        intr_disable();
ffffffffc02024c0:	cb4fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
		for (bb = bigblocks; bb; last = &bb->next, bb = bb->next)
ffffffffc02024c4:	000b6797          	auipc	a5,0xb6
ffffffffc02024c8:	ce47b783          	ld	a5,-796(a5) # ffffffffc02b81a8 <bigblocks>
        return 1;
ffffffffc02024cc:	4605                	li	a2,1
ffffffffc02024ce:	f7bd                	bnez	a5,ffffffffc020243c <kfree+0x26>
        intr_enable();
ffffffffc02024d0:	c9efe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02024d4:	bfe9                	j	ffffffffc02024ae <kfree+0x98>
ffffffffc02024d6:	c98fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02024da:	b741                	j	ffffffffc020245a <kfree+0x44>
ffffffffc02024dc:	8082                	ret
        panic("pa2page called with invalid pa");
ffffffffc02024de:	00004617          	auipc	a2,0x4
ffffffffc02024e2:	71260613          	addi	a2,a2,1810 # ffffffffc0206bf0 <commands+0x738>
ffffffffc02024e6:	06900593          	li	a1,105
ffffffffc02024ea:	00004517          	auipc	a0,0x4
ffffffffc02024ee:	72650513          	addi	a0,a0,1830 # ffffffffc0206c10 <commands+0x758>
ffffffffc02024f2:	f5dfd0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc02024f6:	86a2                	mv	a3,s0
ffffffffc02024f8:	00004617          	auipc	a2,0x4
ffffffffc02024fc:	72860613          	addi	a2,a2,1832 # ffffffffc0206c20 <commands+0x768>
ffffffffc0202500:	07700593          	li	a1,119
ffffffffc0202504:	00004517          	auipc	a0,0x4
ffffffffc0202508:	70c50513          	addi	a0,a0,1804 # ffffffffc0206c10 <commands+0x758>
ffffffffc020250c:	f43fd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202510 <pa2page.part.0>:
pa2page(uintptr_t pa)
ffffffffc0202510:	1141                	addi	sp,sp,-16
        panic("pa2page called with invalid pa");
ffffffffc0202512:	00004617          	auipc	a2,0x4
ffffffffc0202516:	6de60613          	addi	a2,a2,1758 # ffffffffc0206bf0 <commands+0x738>
ffffffffc020251a:	06900593          	li	a1,105
ffffffffc020251e:	00004517          	auipc	a0,0x4
ffffffffc0202522:	6f250513          	addi	a0,a0,1778 # ffffffffc0206c10 <commands+0x758>
pa2page(uintptr_t pa)
ffffffffc0202526:	e406                	sd	ra,8(sp)
        panic("pa2page called with invalid pa");
ffffffffc0202528:	f27fd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc020252c <pte2page.part.0>:
pte2page(pte_t pte)
ffffffffc020252c:	1141                	addi	sp,sp,-16
        panic("pte2page called with invalid pte");
ffffffffc020252e:	00004617          	auipc	a2,0x4
ffffffffc0202532:	71a60613          	addi	a2,a2,1818 # ffffffffc0206c48 <commands+0x790>
ffffffffc0202536:	07f00593          	li	a1,127
ffffffffc020253a:	00004517          	auipc	a0,0x4
ffffffffc020253e:	6d650513          	addi	a0,a0,1750 # ffffffffc0206c10 <commands+0x758>
pte2page(pte_t pte)
ffffffffc0202542:	e406                	sd	ra,8(sp)
        panic("pte2page called with invalid pte");
ffffffffc0202544:	f0bfd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202548 <alloc_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202548:	100027f3          	csrr	a5,sstatus
ffffffffc020254c:	8b89                	andi	a5,a5,2
ffffffffc020254e:	e799                	bnez	a5,ffffffffc020255c <alloc_pages+0x14>
{
    struct Page *page = NULL;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        page = pmm_manager->alloc_pages(n);
ffffffffc0202550:	000b6797          	auipc	a5,0xb6
ffffffffc0202554:	c807b783          	ld	a5,-896(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc0202558:	6f9c                	ld	a5,24(a5)
ffffffffc020255a:	8782                	jr	a5
{
ffffffffc020255c:	1141                	addi	sp,sp,-16
ffffffffc020255e:	e406                	sd	ra,8(sp)
ffffffffc0202560:	e022                	sd	s0,0(sp)
ffffffffc0202562:	842a                	mv	s0,a0
        intr_disable();
ffffffffc0202564:	c10fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202568:	000b6797          	auipc	a5,0xb6
ffffffffc020256c:	c687b783          	ld	a5,-920(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc0202570:	6f9c                	ld	a5,24(a5)
ffffffffc0202572:	8522                	mv	a0,s0
ffffffffc0202574:	9782                	jalr	a5
ffffffffc0202576:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0202578:	bf6fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return page;
}
ffffffffc020257c:	60a2                	ld	ra,8(sp)
ffffffffc020257e:	8522                	mv	a0,s0
ffffffffc0202580:	6402                	ld	s0,0(sp)
ffffffffc0202582:	0141                	addi	sp,sp,16
ffffffffc0202584:	8082                	ret

ffffffffc0202586 <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202586:	100027f3          	csrr	a5,sstatus
ffffffffc020258a:	8b89                	andi	a5,a5,2
ffffffffc020258c:	e799                	bnez	a5,ffffffffc020259a <free_pages+0x14>
void free_pages(struct Page *base, size_t n)
{
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        pmm_manager->free_pages(base, n);
ffffffffc020258e:	000b6797          	auipc	a5,0xb6
ffffffffc0202592:	c427b783          	ld	a5,-958(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc0202596:	739c                	ld	a5,32(a5)
ffffffffc0202598:	8782                	jr	a5
{
ffffffffc020259a:	1101                	addi	sp,sp,-32
ffffffffc020259c:	ec06                	sd	ra,24(sp)
ffffffffc020259e:	e822                	sd	s0,16(sp)
ffffffffc02025a0:	e426                	sd	s1,8(sp)
ffffffffc02025a2:	842a                	mv	s0,a0
ffffffffc02025a4:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc02025a6:	bcefe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02025aa:	000b6797          	auipc	a5,0xb6
ffffffffc02025ae:	c267b783          	ld	a5,-986(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc02025b2:	739c                	ld	a5,32(a5)
ffffffffc02025b4:	85a6                	mv	a1,s1
ffffffffc02025b6:	8522                	mv	a0,s0
ffffffffc02025b8:	9782                	jalr	a5
    }
    local_intr_restore(intr_flag);
}
ffffffffc02025ba:	6442                	ld	s0,16(sp)
ffffffffc02025bc:	60e2                	ld	ra,24(sp)
ffffffffc02025be:	64a2                	ld	s1,8(sp)
ffffffffc02025c0:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc02025c2:	bacfe06f          	j	ffffffffc020096e <intr_enable>

ffffffffc02025c6 <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02025c6:	100027f3          	csrr	a5,sstatus
ffffffffc02025ca:	8b89                	andi	a5,a5,2
ffffffffc02025cc:	e799                	bnez	a5,ffffffffc02025da <nr_free_pages+0x14>
{
    size_t ret;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        ret = pmm_manager->nr_free_pages();
ffffffffc02025ce:	000b6797          	auipc	a5,0xb6
ffffffffc02025d2:	c027b783          	ld	a5,-1022(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc02025d6:	779c                	ld	a5,40(a5)
ffffffffc02025d8:	8782                	jr	a5
{
ffffffffc02025da:	1141                	addi	sp,sp,-16
ffffffffc02025dc:	e406                	sd	ra,8(sp)
ffffffffc02025de:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc02025e0:	b94fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc02025e4:	000b6797          	auipc	a5,0xb6
ffffffffc02025e8:	bec7b783          	ld	a5,-1044(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc02025ec:	779c                	ld	a5,40(a5)
ffffffffc02025ee:	9782                	jalr	a5
ffffffffc02025f0:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02025f2:	b7cfe0ef          	jal	ra,ffffffffc020096e <intr_enable>
    }
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc02025f6:	60a2                	ld	ra,8(sp)
ffffffffc02025f8:	8522                	mv	a0,s0
ffffffffc02025fa:	6402                	ld	s0,0(sp)
ffffffffc02025fc:	0141                	addi	sp,sp,16
ffffffffc02025fe:	8082                	ret

ffffffffc0202600 <get_pte>:
//  la:     the linear address need to map
//  create: a logical value to decide if alloc a page for PT
// return vaule: the kernel virtual address of this pte
pte_t *get_pte(pde_t *pgdir, uintptr_t la, bool create)
{
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0202600:	01e5d793          	srli	a5,a1,0x1e
ffffffffc0202604:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0202608:	7139                	addi	sp,sp,-64
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc020260a:	078e                	slli	a5,a5,0x3
{
ffffffffc020260c:	f426                	sd	s1,40(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc020260e:	00f504b3          	add	s1,a0,a5
    if (!(*pdep1 & PTE_V))
ffffffffc0202612:	6094                	ld	a3,0(s1)
{
ffffffffc0202614:	f04a                	sd	s2,32(sp)
ffffffffc0202616:	ec4e                	sd	s3,24(sp)
ffffffffc0202618:	e852                	sd	s4,16(sp)
ffffffffc020261a:	fc06                	sd	ra,56(sp)
ffffffffc020261c:	f822                	sd	s0,48(sp)
ffffffffc020261e:	e456                	sd	s5,8(sp)
ffffffffc0202620:	e05a                	sd	s6,0(sp)
    if (!(*pdep1 & PTE_V))
ffffffffc0202622:	0016f793          	andi	a5,a3,1
{
ffffffffc0202626:	892e                	mv	s2,a1
ffffffffc0202628:	8a32                	mv	s4,a2
ffffffffc020262a:	000b6997          	auipc	s3,0xb6
ffffffffc020262e:	b9698993          	addi	s3,s3,-1130 # ffffffffc02b81c0 <npage>
    if (!(*pdep1 & PTE_V))
ffffffffc0202632:	efbd                	bnez	a5,ffffffffc02026b0 <get_pte+0xb0>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202634:	14060c63          	beqz	a2,ffffffffc020278c <get_pte+0x18c>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202638:	100027f3          	csrr	a5,sstatus
ffffffffc020263c:	8b89                	andi	a5,a5,2
ffffffffc020263e:	14079963          	bnez	a5,ffffffffc0202790 <get_pte+0x190>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202642:	000b6797          	auipc	a5,0xb6
ffffffffc0202646:	b8e7b783          	ld	a5,-1138(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc020264a:	6f9c                	ld	a5,24(a5)
ffffffffc020264c:	4505                	li	a0,1
ffffffffc020264e:	9782                	jalr	a5
ffffffffc0202650:	842a                	mv	s0,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202652:	12040d63          	beqz	s0,ffffffffc020278c <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0202656:	000b6b17          	auipc	s6,0xb6
ffffffffc020265a:	b72b0b13          	addi	s6,s6,-1166 # ffffffffc02b81c8 <pages>
ffffffffc020265e:	000b3503          	ld	a0,0(s6)
ffffffffc0202662:	00080ab7          	lui	s5,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202666:	000b6997          	auipc	s3,0xb6
ffffffffc020266a:	b5a98993          	addi	s3,s3,-1190 # ffffffffc02b81c0 <npage>
ffffffffc020266e:	40a40533          	sub	a0,s0,a0
ffffffffc0202672:	8519                	srai	a0,a0,0x6
ffffffffc0202674:	9556                	add	a0,a0,s5
ffffffffc0202676:	0009b703          	ld	a4,0(s3)
ffffffffc020267a:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc020267e:	4685                	li	a3,1
ffffffffc0202680:	c014                	sw	a3,0(s0)
ffffffffc0202682:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0202684:	0532                	slli	a0,a0,0xc
ffffffffc0202686:	16e7f763          	bgeu	a5,a4,ffffffffc02027f4 <get_pte+0x1f4>
ffffffffc020268a:	000b6797          	auipc	a5,0xb6
ffffffffc020268e:	b567b783          	ld	a5,-1194(a5) # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0202692:	6605                	lui	a2,0x1
ffffffffc0202694:	4581                	li	a1,0
ffffffffc0202696:	953e                	add	a0,a0,a5
ffffffffc0202698:	38b030ef          	jal	ra,ffffffffc0206222 <memset>
    return page - pages + nbase;
ffffffffc020269c:	000b3683          	ld	a3,0(s6)
ffffffffc02026a0:	40d406b3          	sub	a3,s0,a3
ffffffffc02026a4:	8699                	srai	a3,a3,0x6
ffffffffc02026a6:	96d6                	add	a3,a3,s5
}

// construct PTE from a page and permission bits
static inline pte_t pte_create(uintptr_t ppn, int type)
{
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc02026a8:	06aa                	slli	a3,a3,0xa
ffffffffc02026aa:	0116e693          	ori	a3,a3,17
        *pdep1 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc02026ae:	e094                	sd	a3,0(s1)
    }

    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc02026b0:	77fd                	lui	a5,0xfffff
ffffffffc02026b2:	068a                	slli	a3,a3,0x2
ffffffffc02026b4:	0009b703          	ld	a4,0(s3)
ffffffffc02026b8:	8efd                	and	a3,a3,a5
ffffffffc02026ba:	00c6d793          	srli	a5,a3,0xc
ffffffffc02026be:	10e7ff63          	bgeu	a5,a4,ffffffffc02027dc <get_pte+0x1dc>
ffffffffc02026c2:	000b6a97          	auipc	s5,0xb6
ffffffffc02026c6:	b1ea8a93          	addi	s5,s5,-1250 # ffffffffc02b81e0 <va_pa_offset>
ffffffffc02026ca:	000ab403          	ld	s0,0(s5)
ffffffffc02026ce:	01595793          	srli	a5,s2,0x15
ffffffffc02026d2:	1ff7f793          	andi	a5,a5,511
ffffffffc02026d6:	96a2                	add	a3,a3,s0
ffffffffc02026d8:	00379413          	slli	s0,a5,0x3
ffffffffc02026dc:	9436                	add	s0,s0,a3
    if (!(*pdep0 & PTE_V))
ffffffffc02026de:	6014                	ld	a3,0(s0)
ffffffffc02026e0:	0016f793          	andi	a5,a3,1
ffffffffc02026e4:	ebad                	bnez	a5,ffffffffc0202756 <get_pte+0x156>
    {
        struct Page *page;
        if (!create || (page = alloc_page()) == NULL)
ffffffffc02026e6:	0a0a0363          	beqz	s4,ffffffffc020278c <get_pte+0x18c>
ffffffffc02026ea:	100027f3          	csrr	a5,sstatus
ffffffffc02026ee:	8b89                	andi	a5,a5,2
ffffffffc02026f0:	efcd                	bnez	a5,ffffffffc02027aa <get_pte+0x1aa>
        page = pmm_manager->alloc_pages(n);
ffffffffc02026f2:	000b6797          	auipc	a5,0xb6
ffffffffc02026f6:	ade7b783          	ld	a5,-1314(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc02026fa:	6f9c                	ld	a5,24(a5)
ffffffffc02026fc:	4505                	li	a0,1
ffffffffc02026fe:	9782                	jalr	a5
ffffffffc0202700:	84aa                	mv	s1,a0
        if (!create || (page = alloc_page()) == NULL)
ffffffffc0202702:	c4c9                	beqz	s1,ffffffffc020278c <get_pte+0x18c>
    return page - pages + nbase;
ffffffffc0202704:	000b6b17          	auipc	s6,0xb6
ffffffffc0202708:	ac4b0b13          	addi	s6,s6,-1340 # ffffffffc02b81c8 <pages>
ffffffffc020270c:	000b3503          	ld	a0,0(s6)
ffffffffc0202710:	00080a37          	lui	s4,0x80
        {
            return NULL;
        }
        set_page_ref(page, 1);
        uintptr_t pa = page2pa(page);
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc0202714:	0009b703          	ld	a4,0(s3)
ffffffffc0202718:	40a48533          	sub	a0,s1,a0
ffffffffc020271c:	8519                	srai	a0,a0,0x6
ffffffffc020271e:	9552                	add	a0,a0,s4
ffffffffc0202720:	00c51793          	slli	a5,a0,0xc
    page->ref = val;
ffffffffc0202724:	4685                	li	a3,1
ffffffffc0202726:	c094                	sw	a3,0(s1)
ffffffffc0202728:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc020272a:	0532                	slli	a0,a0,0xc
ffffffffc020272c:	0ee7f163          	bgeu	a5,a4,ffffffffc020280e <get_pte+0x20e>
ffffffffc0202730:	000ab783          	ld	a5,0(s5)
ffffffffc0202734:	6605                	lui	a2,0x1
ffffffffc0202736:	4581                	li	a1,0
ffffffffc0202738:	953e                	add	a0,a0,a5
ffffffffc020273a:	2e9030ef          	jal	ra,ffffffffc0206222 <memset>
    return page - pages + nbase;
ffffffffc020273e:	000b3683          	ld	a3,0(s6)
ffffffffc0202742:	40d486b3          	sub	a3,s1,a3
ffffffffc0202746:	8699                	srai	a3,a3,0x6
ffffffffc0202748:	96d2                	add	a3,a3,s4
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc020274a:	06aa                	slli	a3,a3,0xa
ffffffffc020274c:	0116e693          	ori	a3,a3,17
        *pdep0 = pte_create(page2ppn(page), PTE_U | PTE_V);
ffffffffc0202750:	e014                	sd	a3,0(s0)
    }
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc0202752:	0009b703          	ld	a4,0(s3)
ffffffffc0202756:	068a                	slli	a3,a3,0x2
ffffffffc0202758:	757d                	lui	a0,0xfffff
ffffffffc020275a:	8ee9                	and	a3,a3,a0
ffffffffc020275c:	00c6d793          	srli	a5,a3,0xc
ffffffffc0202760:	06e7f263          	bgeu	a5,a4,ffffffffc02027c4 <get_pte+0x1c4>
ffffffffc0202764:	000ab503          	ld	a0,0(s5)
ffffffffc0202768:	00c95913          	srli	s2,s2,0xc
ffffffffc020276c:	1ff97913          	andi	s2,s2,511
ffffffffc0202770:	96aa                	add	a3,a3,a0
ffffffffc0202772:	00391513          	slli	a0,s2,0x3
ffffffffc0202776:	9536                	add	a0,a0,a3
}
ffffffffc0202778:	70e2                	ld	ra,56(sp)
ffffffffc020277a:	7442                	ld	s0,48(sp)
ffffffffc020277c:	74a2                	ld	s1,40(sp)
ffffffffc020277e:	7902                	ld	s2,32(sp)
ffffffffc0202780:	69e2                	ld	s3,24(sp)
ffffffffc0202782:	6a42                	ld	s4,16(sp)
ffffffffc0202784:	6aa2                	ld	s5,8(sp)
ffffffffc0202786:	6b02                	ld	s6,0(sp)
ffffffffc0202788:	6121                	addi	sp,sp,64
ffffffffc020278a:	8082                	ret
            return NULL;
ffffffffc020278c:	4501                	li	a0,0
ffffffffc020278e:	b7ed                	j	ffffffffc0202778 <get_pte+0x178>
        intr_disable();
ffffffffc0202790:	9e4fe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0202794:	000b6797          	auipc	a5,0xb6
ffffffffc0202798:	a3c7b783          	ld	a5,-1476(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc020279c:	6f9c                	ld	a5,24(a5)
ffffffffc020279e:	4505                	li	a0,1
ffffffffc02027a0:	9782                	jalr	a5
ffffffffc02027a2:	842a                	mv	s0,a0
        intr_enable();
ffffffffc02027a4:	9cafe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02027a8:	b56d                	j	ffffffffc0202652 <get_pte+0x52>
        intr_disable();
ffffffffc02027aa:	9cafe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc02027ae:	000b6797          	auipc	a5,0xb6
ffffffffc02027b2:	a227b783          	ld	a5,-1502(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc02027b6:	6f9c                	ld	a5,24(a5)
ffffffffc02027b8:	4505                	li	a0,1
ffffffffc02027ba:	9782                	jalr	a5
ffffffffc02027bc:	84aa                	mv	s1,a0
        intr_enable();
ffffffffc02027be:	9b0fe0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02027c2:	b781                	j	ffffffffc0202702 <get_pte+0x102>
    return &((pte_t *)KADDR(PDE_ADDR(*pdep0)))[PTX(la)];
ffffffffc02027c4:	00004617          	auipc	a2,0x4
ffffffffc02027c8:	4fc60613          	addi	a2,a2,1276 # ffffffffc0206cc0 <commands+0x808>
ffffffffc02027cc:	10f00593          	li	a1,271
ffffffffc02027d0:	00005517          	auipc	a0,0x5
ffffffffc02027d4:	e5050513          	addi	a0,a0,-432 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02027d8:	c77fd0ef          	jal	ra,ffffffffc020044e <__panic>
    pde_t *pdep0 = &((pde_t *)KADDR(PDE_ADDR(*pdep1)))[PDX0(la)];
ffffffffc02027dc:	00004617          	auipc	a2,0x4
ffffffffc02027e0:	4e460613          	addi	a2,a2,1252 # ffffffffc0206cc0 <commands+0x808>
ffffffffc02027e4:	10200593          	li	a1,258
ffffffffc02027e8:	00005517          	auipc	a0,0x5
ffffffffc02027ec:	e3850513          	addi	a0,a0,-456 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02027f0:	c5ffd0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc02027f4:	86aa                	mv	a3,a0
ffffffffc02027f6:	00004617          	auipc	a2,0x4
ffffffffc02027fa:	4ca60613          	addi	a2,a2,1226 # ffffffffc0206cc0 <commands+0x808>
ffffffffc02027fe:	0fe00593          	li	a1,254
ffffffffc0202802:	00005517          	auipc	a0,0x5
ffffffffc0202806:	e1e50513          	addi	a0,a0,-482 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc020280a:	c45fd0ef          	jal	ra,ffffffffc020044e <__panic>
        memset(KADDR(pa), 0, PGSIZE);
ffffffffc020280e:	86aa                	mv	a3,a0
ffffffffc0202810:	00004617          	auipc	a2,0x4
ffffffffc0202814:	4b060613          	addi	a2,a2,1200 # ffffffffc0206cc0 <commands+0x808>
ffffffffc0202818:	10c00593          	li	a1,268
ffffffffc020281c:	00005517          	auipc	a0,0x5
ffffffffc0202820:	e0450513          	addi	a0,a0,-508 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0202824:	c2bfd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202828 <get_page>:

// get_page - get related Page struct for linear address la using PDT pgdir
struct Page *get_page(pde_t *pgdir, uintptr_t la, pte_t **ptep_store)
{
ffffffffc0202828:	1141                	addi	sp,sp,-16
ffffffffc020282a:	e022                	sd	s0,0(sp)
ffffffffc020282c:	8432                	mv	s0,a2
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc020282e:	4601                	li	a2,0
{
ffffffffc0202830:	e406                	sd	ra,8(sp)
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202832:	dcfff0ef          	jal	ra,ffffffffc0202600 <get_pte>
    if (ptep_store != NULL)
ffffffffc0202836:	c011                	beqz	s0,ffffffffc020283a <get_page+0x12>
    {
        *ptep_store = ptep;
ffffffffc0202838:	e008                	sd	a0,0(s0)
    }
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc020283a:	c511                	beqz	a0,ffffffffc0202846 <get_page+0x1e>
ffffffffc020283c:	611c                	ld	a5,0(a0)
    {
        return pte2page(*ptep);
    }
    return NULL;
ffffffffc020283e:	4501                	li	a0,0
    if (ptep != NULL && *ptep & PTE_V)
ffffffffc0202840:	0017f713          	andi	a4,a5,1
ffffffffc0202844:	e709                	bnez	a4,ffffffffc020284e <get_page+0x26>
}
ffffffffc0202846:	60a2                	ld	ra,8(sp)
ffffffffc0202848:	6402                	ld	s0,0(sp)
ffffffffc020284a:	0141                	addi	sp,sp,16
ffffffffc020284c:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc020284e:	078a                	slli	a5,a5,0x2
ffffffffc0202850:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202852:	000b6717          	auipc	a4,0xb6
ffffffffc0202856:	96e73703          	ld	a4,-1682(a4) # ffffffffc02b81c0 <npage>
ffffffffc020285a:	00e7ff63          	bgeu	a5,a4,ffffffffc0202878 <get_page+0x50>
ffffffffc020285e:	60a2                	ld	ra,8(sp)
ffffffffc0202860:	6402                	ld	s0,0(sp)
    return &pages[PPN(pa) - nbase];
ffffffffc0202862:	fff80537          	lui	a0,0xfff80
ffffffffc0202866:	97aa                	add	a5,a5,a0
ffffffffc0202868:	079a                	slli	a5,a5,0x6
ffffffffc020286a:	000b6517          	auipc	a0,0xb6
ffffffffc020286e:	95e53503          	ld	a0,-1698(a0) # ffffffffc02b81c8 <pages>
ffffffffc0202872:	953e                	add	a0,a0,a5
ffffffffc0202874:	0141                	addi	sp,sp,16
ffffffffc0202876:	8082                	ret
ffffffffc0202878:	c99ff0ef          	jal	ra,ffffffffc0202510 <pa2page.part.0>

ffffffffc020287c <unmap_range>:
        tlb_invalidate(pgdir, la);
    }
}

void unmap_range(pde_t *pgdir, uintptr_t start, uintptr_t end)
{
ffffffffc020287c:	7159                	addi	sp,sp,-112
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020287e:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc0202882:	f486                	sd	ra,104(sp)
ffffffffc0202884:	f0a2                	sd	s0,96(sp)
ffffffffc0202886:	eca6                	sd	s1,88(sp)
ffffffffc0202888:	e8ca                	sd	s2,80(sp)
ffffffffc020288a:	e4ce                	sd	s3,72(sp)
ffffffffc020288c:	e0d2                	sd	s4,64(sp)
ffffffffc020288e:	fc56                	sd	s5,56(sp)
ffffffffc0202890:	f85a                	sd	s6,48(sp)
ffffffffc0202892:	f45e                	sd	s7,40(sp)
ffffffffc0202894:	f062                	sd	s8,32(sp)
ffffffffc0202896:	ec66                	sd	s9,24(sp)
ffffffffc0202898:	e86a                	sd	s10,16(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020289a:	17d2                	slli	a5,a5,0x34
ffffffffc020289c:	e3ed                	bnez	a5,ffffffffc020297e <unmap_range+0x102>
    assert(USER_ACCESS(start, end));
ffffffffc020289e:	002007b7          	lui	a5,0x200
ffffffffc02028a2:	842e                	mv	s0,a1
ffffffffc02028a4:	0ef5ed63          	bltu	a1,a5,ffffffffc020299e <unmap_range+0x122>
ffffffffc02028a8:	8932                	mv	s2,a2
ffffffffc02028aa:	0ec5fa63          	bgeu	a1,a2,ffffffffc020299e <unmap_range+0x122>
ffffffffc02028ae:	4785                	li	a5,1
ffffffffc02028b0:	07fe                	slli	a5,a5,0x1f
ffffffffc02028b2:	0ec7e663          	bltu	a5,a2,ffffffffc020299e <unmap_range+0x122>
ffffffffc02028b6:	89aa                	mv	s3,a0
        }
        if (*ptep != 0)
        {
            page_remove_pte(pgdir, start, ptep);
        }
        start += PGSIZE;
ffffffffc02028b8:	6a05                	lui	s4,0x1
    if (PPN(pa) >= npage)
ffffffffc02028ba:	000b6c97          	auipc	s9,0xb6
ffffffffc02028be:	906c8c93          	addi	s9,s9,-1786 # ffffffffc02b81c0 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc02028c2:	000b6c17          	auipc	s8,0xb6
ffffffffc02028c6:	906c0c13          	addi	s8,s8,-1786 # ffffffffc02b81c8 <pages>
ffffffffc02028ca:	fff80bb7          	lui	s7,0xfff80
        pmm_manager->free_pages(base, n);
ffffffffc02028ce:	000b6d17          	auipc	s10,0xb6
ffffffffc02028d2:	902d0d13          	addi	s10,s10,-1790 # ffffffffc02b81d0 <pmm_manager>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc02028d6:	00200b37          	lui	s6,0x200
ffffffffc02028da:	ffe00ab7          	lui	s5,0xffe00
        pte_t *ptep = get_pte(pgdir, start, 0);
ffffffffc02028de:	4601                	li	a2,0
ffffffffc02028e0:	85a2                	mv	a1,s0
ffffffffc02028e2:	854e                	mv	a0,s3
ffffffffc02028e4:	d1dff0ef          	jal	ra,ffffffffc0202600 <get_pte>
ffffffffc02028e8:	84aa                	mv	s1,a0
        if (ptep == NULL)
ffffffffc02028ea:	cd29                	beqz	a0,ffffffffc0202944 <unmap_range+0xc8>
        if (*ptep != 0)
ffffffffc02028ec:	611c                	ld	a5,0(a0)
ffffffffc02028ee:	e395                	bnez	a5,ffffffffc0202912 <unmap_range+0x96>
        start += PGSIZE;
ffffffffc02028f0:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc02028f2:	ff2466e3          	bltu	s0,s2,ffffffffc02028de <unmap_range+0x62>
}
ffffffffc02028f6:	70a6                	ld	ra,104(sp)
ffffffffc02028f8:	7406                	ld	s0,96(sp)
ffffffffc02028fa:	64e6                	ld	s1,88(sp)
ffffffffc02028fc:	6946                	ld	s2,80(sp)
ffffffffc02028fe:	69a6                	ld	s3,72(sp)
ffffffffc0202900:	6a06                	ld	s4,64(sp)
ffffffffc0202902:	7ae2                	ld	s5,56(sp)
ffffffffc0202904:	7b42                	ld	s6,48(sp)
ffffffffc0202906:	7ba2                	ld	s7,40(sp)
ffffffffc0202908:	7c02                	ld	s8,32(sp)
ffffffffc020290a:	6ce2                	ld	s9,24(sp)
ffffffffc020290c:	6d42                	ld	s10,16(sp)
ffffffffc020290e:	6165                	addi	sp,sp,112
ffffffffc0202910:	8082                	ret
    if (*ptep & PTE_V)
ffffffffc0202912:	0017f713          	andi	a4,a5,1
ffffffffc0202916:	df69                	beqz	a4,ffffffffc02028f0 <unmap_range+0x74>
    if (PPN(pa) >= npage)
ffffffffc0202918:	000cb703          	ld	a4,0(s9)
    return pa2page(PTE_ADDR(pte));
ffffffffc020291c:	078a                	slli	a5,a5,0x2
ffffffffc020291e:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202920:	08e7ff63          	bgeu	a5,a4,ffffffffc02029be <unmap_range+0x142>
    return &pages[PPN(pa) - nbase];
ffffffffc0202924:	000c3503          	ld	a0,0(s8)
ffffffffc0202928:	97de                	add	a5,a5,s7
ffffffffc020292a:	079a                	slli	a5,a5,0x6
ffffffffc020292c:	953e                	add	a0,a0,a5
    page->ref -= 1;
ffffffffc020292e:	411c                	lw	a5,0(a0)
ffffffffc0202930:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202934:	c118                	sw	a4,0(a0)
        if (page_ref(page) == 0)
ffffffffc0202936:	cf11                	beqz	a4,ffffffffc0202952 <unmap_range+0xd6>
        *ptep = 0;
ffffffffc0202938:	0004b023          	sd	zero,0(s1)

// invalidate a TLB entry, but only if the page tables being
// edited are the ones currently in use by the processor.
void tlb_invalidate(pde_t *pgdir, uintptr_t la)
{
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc020293c:	12040073          	sfence.vma	s0
        start += PGSIZE;
ffffffffc0202940:	9452                	add	s0,s0,s4
    } while (start != 0 && start < end);
ffffffffc0202942:	bf45                	j	ffffffffc02028f2 <unmap_range+0x76>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202944:	945a                	add	s0,s0,s6
ffffffffc0202946:	01547433          	and	s0,s0,s5
    } while (start != 0 && start < end);
ffffffffc020294a:	d455                	beqz	s0,ffffffffc02028f6 <unmap_range+0x7a>
ffffffffc020294c:	f92469e3          	bltu	s0,s2,ffffffffc02028de <unmap_range+0x62>
ffffffffc0202950:	b75d                	j	ffffffffc02028f6 <unmap_range+0x7a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202952:	100027f3          	csrr	a5,sstatus
ffffffffc0202956:	8b89                	andi	a5,a5,2
ffffffffc0202958:	e799                	bnez	a5,ffffffffc0202966 <unmap_range+0xea>
        pmm_manager->free_pages(base, n);
ffffffffc020295a:	000d3783          	ld	a5,0(s10)
ffffffffc020295e:	4585                	li	a1,1
ffffffffc0202960:	739c                	ld	a5,32(a5)
ffffffffc0202962:	9782                	jalr	a5
    if (flag)
ffffffffc0202964:	bfd1                	j	ffffffffc0202938 <unmap_range+0xbc>
ffffffffc0202966:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0202968:	80cfe0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc020296c:	000d3783          	ld	a5,0(s10)
ffffffffc0202970:	6522                	ld	a0,8(sp)
ffffffffc0202972:	4585                	li	a1,1
ffffffffc0202974:	739c                	ld	a5,32(a5)
ffffffffc0202976:	9782                	jalr	a5
        intr_enable();
ffffffffc0202978:	ff7fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020297c:	bf75                	j	ffffffffc0202938 <unmap_range+0xbc>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc020297e:	00005697          	auipc	a3,0x5
ffffffffc0202982:	cb268693          	addi	a3,a3,-846 # ffffffffc0207630 <default_pmm_manager+0xb8>
ffffffffc0202986:	00004617          	auipc	a2,0x4
ffffffffc020298a:	30a60613          	addi	a2,a2,778 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020298e:	13500593          	li	a1,309
ffffffffc0202992:	00005517          	auipc	a0,0x5
ffffffffc0202996:	c8e50513          	addi	a0,a0,-882 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc020299a:	ab5fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc020299e:	00005697          	auipc	a3,0x5
ffffffffc02029a2:	cc268693          	addi	a3,a3,-830 # ffffffffc0207660 <default_pmm_manager+0xe8>
ffffffffc02029a6:	00004617          	auipc	a2,0x4
ffffffffc02029aa:	2ea60613          	addi	a2,a2,746 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02029ae:	13600593          	li	a1,310
ffffffffc02029b2:	00005517          	auipc	a0,0x5
ffffffffc02029b6:	c6e50513          	addi	a0,a0,-914 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02029ba:	a95fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02029be:	b53ff0ef          	jal	ra,ffffffffc0202510 <pa2page.part.0>

ffffffffc02029c2 <exit_range>:
{
ffffffffc02029c2:	7119                	addi	sp,sp,-128
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02029c4:	00c5e7b3          	or	a5,a1,a2
{
ffffffffc02029c8:	fc86                	sd	ra,120(sp)
ffffffffc02029ca:	f8a2                	sd	s0,112(sp)
ffffffffc02029cc:	f4a6                	sd	s1,104(sp)
ffffffffc02029ce:	f0ca                	sd	s2,96(sp)
ffffffffc02029d0:	ecce                	sd	s3,88(sp)
ffffffffc02029d2:	e8d2                	sd	s4,80(sp)
ffffffffc02029d4:	e4d6                	sd	s5,72(sp)
ffffffffc02029d6:	e0da                	sd	s6,64(sp)
ffffffffc02029d8:	fc5e                	sd	s7,56(sp)
ffffffffc02029da:	f862                	sd	s8,48(sp)
ffffffffc02029dc:	f466                	sd	s9,40(sp)
ffffffffc02029de:	f06a                	sd	s10,32(sp)
ffffffffc02029e0:	ec6e                	sd	s11,24(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc02029e2:	17d2                	slli	a5,a5,0x34
ffffffffc02029e4:	20079a63          	bnez	a5,ffffffffc0202bf8 <exit_range+0x236>
    assert(USER_ACCESS(start, end));
ffffffffc02029e8:	002007b7          	lui	a5,0x200
ffffffffc02029ec:	24f5e463          	bltu	a1,a5,ffffffffc0202c34 <exit_range+0x272>
ffffffffc02029f0:	8ab2                	mv	s5,a2
ffffffffc02029f2:	24c5f163          	bgeu	a1,a2,ffffffffc0202c34 <exit_range+0x272>
ffffffffc02029f6:	4785                	li	a5,1
ffffffffc02029f8:	07fe                	slli	a5,a5,0x1f
ffffffffc02029fa:	22c7ed63          	bltu	a5,a2,ffffffffc0202c34 <exit_range+0x272>
    d1start = ROUNDDOWN(start, PDSIZE);
ffffffffc02029fe:	c00009b7          	lui	s3,0xc0000
ffffffffc0202a02:	0135f9b3          	and	s3,a1,s3
    d0start = ROUNDDOWN(start, PTSIZE);
ffffffffc0202a06:	ffe00937          	lui	s2,0xffe00
ffffffffc0202a0a:	400007b7          	lui	a5,0x40000
    return KADDR(page2pa(page));
ffffffffc0202a0e:	5cfd                	li	s9,-1
ffffffffc0202a10:	8c2a                	mv	s8,a0
ffffffffc0202a12:	0125f933          	and	s2,a1,s2
ffffffffc0202a16:	99be                	add	s3,s3,a5
    if (PPN(pa) >= npage)
ffffffffc0202a18:	000b5d17          	auipc	s10,0xb5
ffffffffc0202a1c:	7a8d0d13          	addi	s10,s10,1960 # ffffffffc02b81c0 <npage>
    return KADDR(page2pa(page));
ffffffffc0202a20:	00ccdc93          	srli	s9,s9,0xc
    return &pages[PPN(pa) - nbase];
ffffffffc0202a24:	000b5717          	auipc	a4,0xb5
ffffffffc0202a28:	7a470713          	addi	a4,a4,1956 # ffffffffc02b81c8 <pages>
        pmm_manager->free_pages(base, n);
ffffffffc0202a2c:	000b5d97          	auipc	s11,0xb5
ffffffffc0202a30:	7a4d8d93          	addi	s11,s11,1956 # ffffffffc02b81d0 <pmm_manager>
        pde1 = pgdir[PDX1(d1start)];
ffffffffc0202a34:	c0000437          	lui	s0,0xc0000
ffffffffc0202a38:	944e                	add	s0,s0,s3
ffffffffc0202a3a:	8079                	srli	s0,s0,0x1e
ffffffffc0202a3c:	1ff47413          	andi	s0,s0,511
ffffffffc0202a40:	040e                	slli	s0,s0,0x3
ffffffffc0202a42:	9462                	add	s0,s0,s8
ffffffffc0202a44:	00043a03          	ld	s4,0(s0) # ffffffffc0000000 <_binary_obj___user_cowtest_out_size+0xffffffffbfff35f8>
        if (pde1 & PTE_V)
ffffffffc0202a48:	001a7793          	andi	a5,s4,1
ffffffffc0202a4c:	eb99                	bnez	a5,ffffffffc0202a62 <exit_range+0xa0>
    } while (d1start != 0 && d1start < end);
ffffffffc0202a4e:	12098463          	beqz	s3,ffffffffc0202b76 <exit_range+0x1b4>
ffffffffc0202a52:	400007b7          	lui	a5,0x40000
ffffffffc0202a56:	97ce                	add	a5,a5,s3
ffffffffc0202a58:	894e                	mv	s2,s3
ffffffffc0202a5a:	1159fe63          	bgeu	s3,s5,ffffffffc0202b76 <exit_range+0x1b4>
ffffffffc0202a5e:	89be                	mv	s3,a5
ffffffffc0202a60:	bfd1                	j	ffffffffc0202a34 <exit_range+0x72>
    if (PPN(pa) >= npage)
ffffffffc0202a62:	000d3783          	ld	a5,0(s10)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202a66:	0a0a                	slli	s4,s4,0x2
ffffffffc0202a68:	00ca5a13          	srli	s4,s4,0xc
    if (PPN(pa) >= npage)
ffffffffc0202a6c:	1cfa7263          	bgeu	s4,a5,ffffffffc0202c30 <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202a70:	fff80637          	lui	a2,0xfff80
ffffffffc0202a74:	9652                	add	a2,a2,s4
    return page - pages + nbase;
ffffffffc0202a76:	000806b7          	lui	a3,0x80
ffffffffc0202a7a:	96b2                	add	a3,a3,a2
    return KADDR(page2pa(page));
ffffffffc0202a7c:	0196f5b3          	and	a1,a3,s9
    return &pages[PPN(pa) - nbase];
ffffffffc0202a80:	061a                	slli	a2,a2,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202a82:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202a84:	18f5fa63          	bgeu	a1,a5,ffffffffc0202c18 <exit_range+0x256>
ffffffffc0202a88:	000b5817          	auipc	a6,0xb5
ffffffffc0202a8c:	75880813          	addi	a6,a6,1880 # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0202a90:	00083b03          	ld	s6,0(a6)
            free_pd0 = 1;
ffffffffc0202a94:	4b85                	li	s7,1
    return &pages[PPN(pa) - nbase];
ffffffffc0202a96:	fff80e37          	lui	t3,0xfff80
    return KADDR(page2pa(page));
ffffffffc0202a9a:	9b36                	add	s6,s6,a3
    return page - pages + nbase;
ffffffffc0202a9c:	00080337          	lui	t1,0x80
ffffffffc0202aa0:	6885                	lui	a7,0x1
ffffffffc0202aa2:	a819                	j	ffffffffc0202ab8 <exit_range+0xf6>
                    free_pd0 = 0;
ffffffffc0202aa4:	4b81                	li	s7,0
                d0start += PTSIZE;
ffffffffc0202aa6:	002007b7          	lui	a5,0x200
ffffffffc0202aaa:	993e                	add	s2,s2,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc0202aac:	08090c63          	beqz	s2,ffffffffc0202b44 <exit_range+0x182>
ffffffffc0202ab0:	09397a63          	bgeu	s2,s3,ffffffffc0202b44 <exit_range+0x182>
ffffffffc0202ab4:	0f597063          	bgeu	s2,s5,ffffffffc0202b94 <exit_range+0x1d2>
                pde0 = pd0[PDX0(d0start)];
ffffffffc0202ab8:	01595493          	srli	s1,s2,0x15
ffffffffc0202abc:	1ff4f493          	andi	s1,s1,511
ffffffffc0202ac0:	048e                	slli	s1,s1,0x3
ffffffffc0202ac2:	94da                	add	s1,s1,s6
ffffffffc0202ac4:	609c                	ld	a5,0(s1)
                if (pde0 & PTE_V)
ffffffffc0202ac6:	0017f693          	andi	a3,a5,1
ffffffffc0202aca:	dee9                	beqz	a3,ffffffffc0202aa4 <exit_range+0xe2>
    if (PPN(pa) >= npage)
ffffffffc0202acc:	000d3583          	ld	a1,0(s10)
    return pa2page(PDE_ADDR(pde));
ffffffffc0202ad0:	078a                	slli	a5,a5,0x2
ffffffffc0202ad2:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202ad4:	14b7fe63          	bgeu	a5,a1,ffffffffc0202c30 <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202ad8:	97f2                	add	a5,a5,t3
    return page - pages + nbase;
ffffffffc0202ada:	006786b3          	add	a3,a5,t1
    return KADDR(page2pa(page));
ffffffffc0202ade:	0196feb3          	and	t4,a3,s9
    return &pages[PPN(pa) - nbase];
ffffffffc0202ae2:	00679513          	slli	a0,a5,0x6
    return page2ppn(page) << PGSHIFT;
ffffffffc0202ae6:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0202ae8:	12bef863          	bgeu	t4,a1,ffffffffc0202c18 <exit_range+0x256>
ffffffffc0202aec:	00083783          	ld	a5,0(a6)
ffffffffc0202af0:	96be                	add	a3,a3,a5
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc0202af2:	011685b3          	add	a1,a3,a7
                        if (pt[i] & PTE_V)
ffffffffc0202af6:	629c                	ld	a5,0(a3)
ffffffffc0202af8:	8b85                	andi	a5,a5,1
ffffffffc0202afa:	f7d5                	bnez	a5,ffffffffc0202aa6 <exit_range+0xe4>
                    for (int i = 0; i < NPTEENTRY; i++)
ffffffffc0202afc:	06a1                	addi	a3,a3,8
ffffffffc0202afe:	fed59ce3          	bne	a1,a3,ffffffffc0202af6 <exit_range+0x134>
    return &pages[PPN(pa) - nbase];
ffffffffc0202b02:	631c                	ld	a5,0(a4)
ffffffffc0202b04:	953e                	add	a0,a0,a5
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202b06:	100027f3          	csrr	a5,sstatus
ffffffffc0202b0a:	8b89                	andi	a5,a5,2
ffffffffc0202b0c:	e7d9                	bnez	a5,ffffffffc0202b9a <exit_range+0x1d8>
        pmm_manager->free_pages(base, n);
ffffffffc0202b0e:	000db783          	ld	a5,0(s11)
ffffffffc0202b12:	4585                	li	a1,1
ffffffffc0202b14:	e032                	sd	a2,0(sp)
ffffffffc0202b16:	739c                	ld	a5,32(a5)
ffffffffc0202b18:	9782                	jalr	a5
    if (flag)
ffffffffc0202b1a:	6602                	ld	a2,0(sp)
ffffffffc0202b1c:	000b5817          	auipc	a6,0xb5
ffffffffc0202b20:	6c480813          	addi	a6,a6,1732 # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0202b24:	fff80e37          	lui	t3,0xfff80
ffffffffc0202b28:	00080337          	lui	t1,0x80
ffffffffc0202b2c:	6885                	lui	a7,0x1
ffffffffc0202b2e:	000b5717          	auipc	a4,0xb5
ffffffffc0202b32:	69a70713          	addi	a4,a4,1690 # ffffffffc02b81c8 <pages>
                        pd0[PDX0(d0start)] = 0;
ffffffffc0202b36:	0004b023          	sd	zero,0(s1)
                d0start += PTSIZE;
ffffffffc0202b3a:	002007b7          	lui	a5,0x200
ffffffffc0202b3e:	993e                	add	s2,s2,a5
            } while (d0start != 0 && d0start < d1start + PDSIZE && d0start < end);
ffffffffc0202b40:	f60918e3          	bnez	s2,ffffffffc0202ab0 <exit_range+0xee>
            if (free_pd0)
ffffffffc0202b44:	f00b85e3          	beqz	s7,ffffffffc0202a4e <exit_range+0x8c>
    if (PPN(pa) >= npage)
ffffffffc0202b48:	000d3783          	ld	a5,0(s10)
ffffffffc0202b4c:	0efa7263          	bgeu	s4,a5,ffffffffc0202c30 <exit_range+0x26e>
    return &pages[PPN(pa) - nbase];
ffffffffc0202b50:	6308                	ld	a0,0(a4)
ffffffffc0202b52:	9532                	add	a0,a0,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202b54:	100027f3          	csrr	a5,sstatus
ffffffffc0202b58:	8b89                	andi	a5,a5,2
ffffffffc0202b5a:	efad                	bnez	a5,ffffffffc0202bd4 <exit_range+0x212>
        pmm_manager->free_pages(base, n);
ffffffffc0202b5c:	000db783          	ld	a5,0(s11)
ffffffffc0202b60:	4585                	li	a1,1
ffffffffc0202b62:	739c                	ld	a5,32(a5)
ffffffffc0202b64:	9782                	jalr	a5
ffffffffc0202b66:	000b5717          	auipc	a4,0xb5
ffffffffc0202b6a:	66270713          	addi	a4,a4,1634 # ffffffffc02b81c8 <pages>
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202b6e:	00043023          	sd	zero,0(s0)
    } while (d1start != 0 && d1start < end);
ffffffffc0202b72:	ee0990e3          	bnez	s3,ffffffffc0202a52 <exit_range+0x90>
}
ffffffffc0202b76:	70e6                	ld	ra,120(sp)
ffffffffc0202b78:	7446                	ld	s0,112(sp)
ffffffffc0202b7a:	74a6                	ld	s1,104(sp)
ffffffffc0202b7c:	7906                	ld	s2,96(sp)
ffffffffc0202b7e:	69e6                	ld	s3,88(sp)
ffffffffc0202b80:	6a46                	ld	s4,80(sp)
ffffffffc0202b82:	6aa6                	ld	s5,72(sp)
ffffffffc0202b84:	6b06                	ld	s6,64(sp)
ffffffffc0202b86:	7be2                	ld	s7,56(sp)
ffffffffc0202b88:	7c42                	ld	s8,48(sp)
ffffffffc0202b8a:	7ca2                	ld	s9,40(sp)
ffffffffc0202b8c:	7d02                	ld	s10,32(sp)
ffffffffc0202b8e:	6de2                	ld	s11,24(sp)
ffffffffc0202b90:	6109                	addi	sp,sp,128
ffffffffc0202b92:	8082                	ret
            if (free_pd0)
ffffffffc0202b94:	ea0b8fe3          	beqz	s7,ffffffffc0202a52 <exit_range+0x90>
ffffffffc0202b98:	bf45                	j	ffffffffc0202b48 <exit_range+0x186>
ffffffffc0202b9a:	e032                	sd	a2,0(sp)
        intr_disable();
ffffffffc0202b9c:	e42a                	sd	a0,8(sp)
ffffffffc0202b9e:	dd7fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202ba2:	000db783          	ld	a5,0(s11)
ffffffffc0202ba6:	6522                	ld	a0,8(sp)
ffffffffc0202ba8:	4585                	li	a1,1
ffffffffc0202baa:	739c                	ld	a5,32(a5)
ffffffffc0202bac:	9782                	jalr	a5
        intr_enable();
ffffffffc0202bae:	dc1fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202bb2:	6602                	ld	a2,0(sp)
ffffffffc0202bb4:	000b5717          	auipc	a4,0xb5
ffffffffc0202bb8:	61470713          	addi	a4,a4,1556 # ffffffffc02b81c8 <pages>
ffffffffc0202bbc:	6885                	lui	a7,0x1
ffffffffc0202bbe:	00080337          	lui	t1,0x80
ffffffffc0202bc2:	fff80e37          	lui	t3,0xfff80
ffffffffc0202bc6:	000b5817          	auipc	a6,0xb5
ffffffffc0202bca:	61a80813          	addi	a6,a6,1562 # ffffffffc02b81e0 <va_pa_offset>
                        pd0[PDX0(d0start)] = 0;
ffffffffc0202bce:	0004b023          	sd	zero,0(s1)
ffffffffc0202bd2:	b7a5                	j	ffffffffc0202b3a <exit_range+0x178>
ffffffffc0202bd4:	e02a                	sd	a0,0(sp)
        intr_disable();
ffffffffc0202bd6:	d9ffd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0202bda:	000db783          	ld	a5,0(s11)
ffffffffc0202bde:	6502                	ld	a0,0(sp)
ffffffffc0202be0:	4585                	li	a1,1
ffffffffc0202be2:	739c                	ld	a5,32(a5)
ffffffffc0202be4:	9782                	jalr	a5
        intr_enable();
ffffffffc0202be6:	d89fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202bea:	000b5717          	auipc	a4,0xb5
ffffffffc0202bee:	5de70713          	addi	a4,a4,1502 # ffffffffc02b81c8 <pages>
                pgdir[PDX1(d1start)] = 0;
ffffffffc0202bf2:	00043023          	sd	zero,0(s0)
ffffffffc0202bf6:	bfb5                	j	ffffffffc0202b72 <exit_range+0x1b0>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202bf8:	00005697          	auipc	a3,0x5
ffffffffc0202bfc:	a3868693          	addi	a3,a3,-1480 # ffffffffc0207630 <default_pmm_manager+0xb8>
ffffffffc0202c00:	00004617          	auipc	a2,0x4
ffffffffc0202c04:	09060613          	addi	a2,a2,144 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0202c08:	14a00593          	li	a1,330
ffffffffc0202c0c:	00005517          	auipc	a0,0x5
ffffffffc0202c10:	a1450513          	addi	a0,a0,-1516 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0202c14:	83bfd0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc0202c18:	00004617          	auipc	a2,0x4
ffffffffc0202c1c:	0a860613          	addi	a2,a2,168 # ffffffffc0206cc0 <commands+0x808>
ffffffffc0202c20:	07100593          	li	a1,113
ffffffffc0202c24:	00004517          	auipc	a0,0x4
ffffffffc0202c28:	fec50513          	addi	a0,a0,-20 # ffffffffc0206c10 <commands+0x758>
ffffffffc0202c2c:	823fd0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0202c30:	8e1ff0ef          	jal	ra,ffffffffc0202510 <pa2page.part.0>
    assert(USER_ACCESS(start, end));
ffffffffc0202c34:	00005697          	auipc	a3,0x5
ffffffffc0202c38:	a2c68693          	addi	a3,a3,-1492 # ffffffffc0207660 <default_pmm_manager+0xe8>
ffffffffc0202c3c:	00004617          	auipc	a2,0x4
ffffffffc0202c40:	05460613          	addi	a2,a2,84 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0202c44:	14b00593          	li	a1,331
ffffffffc0202c48:	00005517          	auipc	a0,0x5
ffffffffc0202c4c:	9d850513          	addi	a0,a0,-1576 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0202c50:	ffefd0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0202c54 <page_insert>:
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0202c54:	01e65793          	srli	a5,a2,0x1e
{
ffffffffc0202c58:	7179                	addi	sp,sp,-48
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0202c5a:	1ff7f793          	andi	a5,a5,511
{
ffffffffc0202c5e:	e44e                	sd	s3,8(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0202c60:	078e                	slli	a5,a5,0x3
{
ffffffffc0202c62:	89b2                	mv	s3,a2
ffffffffc0202c64:	f022                	sd	s0,32(sp)
ffffffffc0202c66:	e84a                	sd	s2,16(sp)
    pde_t *pdep1 = &pgdir[PDX1(la)];
ffffffffc0202c68:	00f50433          	add	s0,a0,a5
{
ffffffffc0202c6c:	892e                	mv	s2,a1
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202c6e:	4605                	li	a2,1
ffffffffc0202c70:	85ce                	mv	a1,s3
{
ffffffffc0202c72:	ec26                	sd	s1,24(sp)
ffffffffc0202c74:	e052                	sd	s4,0(sp)
ffffffffc0202c76:	f406                	sd	ra,40(sp)
    bool had_pdep1 = (*pdep1 & PTE_V) != 0;
ffffffffc0202c78:	00043a03          	ld	s4,0(s0)
{
ffffffffc0202c7c:	84b6                	mv	s1,a3
    pte_t *ptep = get_pte(pgdir, la, 1);
ffffffffc0202c7e:	983ff0ef          	jal	ra,ffffffffc0202600 <get_pte>
    if (ptep == NULL)
ffffffffc0202c82:	cd4d                	beqz	a0,ffffffffc0202d3c <page_insert+0xe8>
    if (*ptep & PTE_V)
ffffffffc0202c84:	611c                	ld	a5,0(a0)
ffffffffc0202c86:	0017f713          	andi	a4,a5,1
ffffffffc0202c8a:	ef29                	bnez	a4,ffffffffc0202ce4 <page_insert+0x90>
    return &pages[PPN(pa) - nbase];
ffffffffc0202c8c:	000b5797          	auipc	a5,0xb5
ffffffffc0202c90:	53c7b783          	ld	a5,1340(a5) # ffffffffc02b81c8 <pages>
    struct Page *old_page = NULL;
ffffffffc0202c94:	4401                	li	s0,0
    if (old_page != page)
ffffffffc0202c96:	01240763          	beq	s0,s2,ffffffffc0202ca4 <page_insert+0x50>
    page->ref += 1;
ffffffffc0202c9a:	00092703          	lw	a4,0(s2) # ffffffffffe00000 <end+0x3fb47dfc>
ffffffffc0202c9e:	2705                	addiw	a4,a4,1
ffffffffc0202ca0:	00e92023          	sw	a4,0(s2)
    return page - pages + nbase;
ffffffffc0202ca4:	40f907b3          	sub	a5,s2,a5
ffffffffc0202ca8:	000806b7          	lui	a3,0x80
ffffffffc0202cac:	8799                	srai	a5,a5,0x6
ffffffffc0202cae:	97b6                	add	a5,a5,a3
    return (ppn << PTE_PPN_SHIFT) | PTE_V | type;
ffffffffc0202cb0:	07aa                	slli	a5,a5,0xa
ffffffffc0202cb2:	0097e6b3          	or	a3,a5,s1
ffffffffc0202cb6:	0016e693          	ori	a3,a3,1
    *ptep = pte_create(page2ppn(page), perm);
ffffffffc0202cba:	e114                	sd	a3,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202cbc:	12098073          	sfence.vma	s3
    if (old_page != NULL && old_page != page && page_ref_dec(old_page) == 0)
ffffffffc0202cc0:	c801                	beqz	s0,ffffffffc0202cd0 <page_insert+0x7c>
ffffffffc0202cc2:	01240763          	beq	s0,s2,ffffffffc0202cd0 <page_insert+0x7c>
    page->ref -= 1;
ffffffffc0202cc6:	401c                	lw	a5,0(s0)
ffffffffc0202cc8:	fff7849b          	addiw	s1,a5,-1
ffffffffc0202ccc:	c004                	sw	s1,0(s0)
ffffffffc0202cce:	cc8d                	beqz	s1,ffffffffc0202d08 <page_insert+0xb4>
    return 0;
ffffffffc0202cd0:	4481                	li	s1,0
}
ffffffffc0202cd2:	70a2                	ld	ra,40(sp)
ffffffffc0202cd4:	7402                	ld	s0,32(sp)
ffffffffc0202cd6:	6942                	ld	s2,16(sp)
ffffffffc0202cd8:	69a2                	ld	s3,8(sp)
ffffffffc0202cda:	6a02                	ld	s4,0(sp)
ffffffffc0202cdc:	8526                	mv	a0,s1
ffffffffc0202cde:	64e2                	ld	s1,24(sp)
ffffffffc0202ce0:	6145                	addi	sp,sp,48
ffffffffc0202ce2:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0202ce4:	078a                	slli	a5,a5,0x2
ffffffffc0202ce6:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202ce8:	000b5717          	auipc	a4,0xb5
ffffffffc0202cec:	4d873703          	ld	a4,1240(a4) # ffffffffc02b81c0 <npage>
ffffffffc0202cf0:	08e7fc63          	bgeu	a5,a4,ffffffffc0202d88 <page_insert+0x134>
    return &pages[PPN(pa) - nbase];
ffffffffc0202cf4:	fff80437          	lui	s0,0xfff80
ffffffffc0202cf8:	943e                	add	s0,s0,a5
ffffffffc0202cfa:	041a                	slli	s0,s0,0x6
ffffffffc0202cfc:	000b5797          	auipc	a5,0xb5
ffffffffc0202d00:	4cc7b783          	ld	a5,1228(a5) # ffffffffc02b81c8 <pages>
ffffffffc0202d04:	943e                	add	s0,s0,a5
ffffffffc0202d06:	bf41                	j	ffffffffc0202c96 <page_insert+0x42>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202d08:	100027f3          	csrr	a5,sstatus
ffffffffc0202d0c:	8b89                	andi	a5,a5,2
ffffffffc0202d0e:	eb91                	bnez	a5,ffffffffc0202d22 <page_insert+0xce>
        pmm_manager->free_pages(base, n);
ffffffffc0202d10:	000b5797          	auipc	a5,0xb5
ffffffffc0202d14:	4c07b783          	ld	a5,1216(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc0202d18:	739c                	ld	a5,32(a5)
ffffffffc0202d1a:	4585                	li	a1,1
ffffffffc0202d1c:	8522                	mv	a0,s0
ffffffffc0202d1e:	9782                	jalr	a5
    if (flag)
ffffffffc0202d20:	bf4d                	j	ffffffffc0202cd2 <page_insert+0x7e>
        intr_disable();
ffffffffc0202d22:	c53fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202d26:	000b5797          	auipc	a5,0xb5
ffffffffc0202d2a:	4aa7b783          	ld	a5,1194(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc0202d2e:	739c                	ld	a5,32(a5)
ffffffffc0202d30:	4585                	li	a1,1
ffffffffc0202d32:	8522                	mv	a0,s0
ffffffffc0202d34:	9782                	jalr	a5
        intr_enable();
ffffffffc0202d36:	c39fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0202d3a:	bf61                	j	ffffffffc0202cd2 <page_insert+0x7e>
    bool had_pdep1 = (*pdep1 & PTE_V) != 0;
ffffffffc0202d3c:	001a7a13          	andi	s4,s4,1
        if (!had_pdep1 && (*pdep1 & PTE_V))
ffffffffc0202d40:	040a1263          	bnez	s4,ffffffffc0202d84 <page_insert+0x130>
ffffffffc0202d44:	601c                	ld	a5,0(s0)
        return -E_NO_MEM;
ffffffffc0202d46:	54f1                	li	s1,-4
        if (!had_pdep1 && (*pdep1 & PTE_V))
ffffffffc0202d48:	0017f713          	andi	a4,a5,1
ffffffffc0202d4c:	d359                	beqz	a4,ffffffffc0202cd2 <page_insert+0x7e>
    return pa2page(PDE_ADDR(pde));
ffffffffc0202d4e:	078a                	slli	a5,a5,0x2
ffffffffc0202d50:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202d52:	000b5717          	auipc	a4,0xb5
ffffffffc0202d56:	46e73703          	ld	a4,1134(a4) # ffffffffc02b81c0 <npage>
ffffffffc0202d5a:	02e7f763          	bgeu	a5,a4,ffffffffc0202d88 <page_insert+0x134>
    return &pages[PPN(pa) - nbase];
ffffffffc0202d5e:	fff80737          	lui	a4,0xfff80
ffffffffc0202d62:	97ba                	add	a5,a5,a4
ffffffffc0202d64:	000b5517          	auipc	a0,0xb5
ffffffffc0202d68:	46453503          	ld	a0,1124(a0) # ffffffffc02b81c8 <pages>
ffffffffc0202d6c:	079a                	slli	a5,a5,0x6
ffffffffc0202d6e:	953e                	add	a0,a0,a5
            *pdep1 = 0;
ffffffffc0202d70:	00043023          	sd	zero,0(s0) # fffffffffff80000 <end+0x3fcc7dfc>
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202d74:	12098073          	sfence.vma	s3
            free_page(table);
ffffffffc0202d78:	4585                	li	a1,1
    page->ref = val;
ffffffffc0202d7a:	00052023          	sw	zero,0(a0)
ffffffffc0202d7e:	809ff0ef          	jal	ra,ffffffffc0202586 <free_pages>
ffffffffc0202d82:	bf81                	j	ffffffffc0202cd2 <page_insert+0x7e>
        return -E_NO_MEM;
ffffffffc0202d84:	54f1                	li	s1,-4
ffffffffc0202d86:	b7b1                	j	ffffffffc0202cd2 <page_insert+0x7e>
ffffffffc0202d88:	f88ff0ef          	jal	ra,ffffffffc0202510 <pa2page.part.0>

ffffffffc0202d8c <copy_range>:
{
ffffffffc0202d8c:	7119                	addi	sp,sp,-128
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202d8e:	00d667b3          	or	a5,a2,a3
{
ffffffffc0202d92:	fc86                	sd	ra,120(sp)
ffffffffc0202d94:	f8a2                	sd	s0,112(sp)
ffffffffc0202d96:	f4a6                	sd	s1,104(sp)
ffffffffc0202d98:	f0ca                	sd	s2,96(sp)
ffffffffc0202d9a:	ecce                	sd	s3,88(sp)
ffffffffc0202d9c:	e8d2                	sd	s4,80(sp)
ffffffffc0202d9e:	e4d6                	sd	s5,72(sp)
ffffffffc0202da0:	e0da                	sd	s6,64(sp)
ffffffffc0202da2:	fc5e                	sd	s7,56(sp)
ffffffffc0202da4:	f862                	sd	s8,48(sp)
ffffffffc0202da6:	f466                	sd	s9,40(sp)
ffffffffc0202da8:	f06a                	sd	s10,32(sp)
ffffffffc0202daa:	ec6e                	sd	s11,24(sp)
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202dac:	17d2                	slli	a5,a5,0x34
ffffffffc0202dae:	18079263          	bnez	a5,ffffffffc0202f32 <copy_range+0x1a6>
    assert(USER_ACCESS(start, end));
ffffffffc0202db2:	002007b7          	lui	a5,0x200
ffffffffc0202db6:	8d32                	mv	s10,a2
ffffffffc0202db8:	14f66d63          	bltu	a2,a5,ffffffffc0202f12 <copy_range+0x186>
ffffffffc0202dbc:	8436                	mv	s0,a3
ffffffffc0202dbe:	14d67a63          	bgeu	a2,a3,ffffffffc0202f12 <copy_range+0x186>
ffffffffc0202dc2:	4785                	li	a5,1
ffffffffc0202dc4:	07fe                	slli	a5,a5,0x1f
ffffffffc0202dc6:	14d7e663          	bltu	a5,a3,ffffffffc0202f12 <copy_range+0x186>
ffffffffc0202dca:	89aa                	mv	s3,a0
ffffffffc0202dcc:	84ae                	mv	s1,a1
ffffffffc0202dce:	8a3a                	mv	s4,a4
        start += PGSIZE;
ffffffffc0202dd0:	6905                	lui	s2,0x1
    if (PPN(pa) >= npage)
ffffffffc0202dd2:	000b5b97          	auipc	s7,0xb5
ffffffffc0202dd6:	3eeb8b93          	addi	s7,s7,1006 # ffffffffc02b81c0 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc0202dda:	000b5b17          	auipc	s6,0xb5
ffffffffc0202dde:	3eeb0b13          	addi	s6,s6,1006 # ffffffffc02b81c8 <pages>
ffffffffc0202de2:	fff80ab7          	lui	s5,0xfff80
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202de6:	00200cb7          	lui	s9,0x200
        pte_t *ptep = get_pte(from, start, 0);
ffffffffc0202dea:	4601                	li	a2,0
ffffffffc0202dec:	85ea                	mv	a1,s10
ffffffffc0202dee:	8526                	mv	a0,s1
ffffffffc0202df0:	811ff0ef          	jal	ra,ffffffffc0202600 <get_pte>
ffffffffc0202df4:	8daa                	mv	s11,a0
        if (ptep == NULL)
ffffffffc0202df6:	c155                	beqz	a0,ffffffffc0202e9a <copy_range+0x10e>
        if (*ptep & PTE_V)
ffffffffc0202df8:	611c                	ld	a5,0(a0)
ffffffffc0202dfa:	0017f713          	andi	a4,a5,1
ffffffffc0202dfe:	cf39                	beqz	a4,ffffffffc0202e5c <copy_range+0xd0>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202e00:	10002773          	csrr	a4,sstatus
ffffffffc0202e04:	8b09                	andi	a4,a4,2
ffffffffc0202e06:	e369                	bnez	a4,ffffffffc0202ec8 <copy_range+0x13c>
            uint32_t perm = *ptep & (PTE_USER | PTE_A | PTE_D | PTE_COW);
ffffffffc0202e08:	0007861b          	sext.w	a2,a5
ffffffffc0202e0c:	1df7f693          	andi	a3,a5,479
    return 0;
ffffffffc0202e10:	4c01                	li	s8,0
    if (PPN(pa) >= npage)
ffffffffc0202e12:	000bb583          	ld	a1,0(s7)
    return pa2page(PTE_ADDR(pte));
ffffffffc0202e16:	078a                	slli	a5,a5,0x2
ffffffffc0202e18:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202e1a:	0cb7f463          	bgeu	a5,a1,ffffffffc0202ee2 <copy_range+0x156>
    return &pages[PPN(pa) - nbase];
ffffffffc0202e1e:	000b3583          	ld	a1,0(s6)
ffffffffc0202e22:	97d6                	add	a5,a5,s5
ffffffffc0202e24:	079a                	slli	a5,a5,0x6
ffffffffc0202e26:	95be                	add	a1,a1,a5
            if (!share && (perm & PTE_W))
ffffffffc0202e28:	040a1d63          	bnez	s4,ffffffffc0202e82 <copy_range+0xf6>
ffffffffc0202e2c:	00467793          	andi	a5,a2,4
ffffffffc0202e30:	cfbd                	beqz	a5,ffffffffc0202eae <copy_range+0x122>
                perm = (perm & ~PTE_W) | PTE_COW;
ffffffffc0202e32:	0db67693          	andi	a3,a2,219
            int ret = page_insert(to, page, start, perm);
ffffffffc0202e36:	1006e693          	ori	a3,a3,256
ffffffffc0202e3a:	866a                	mv	a2,s10
ffffffffc0202e3c:	854e                	mv	a0,s3
ffffffffc0202e3e:	e17ff0ef          	jal	ra,ffffffffc0202c54 <page_insert>
            if (ret == 0 && !share && (perm & PTE_COW))
ffffffffc0202e42:	e529                	bnez	a0,ffffffffc0202e8c <copy_range+0x100>
                *ptep = (*ptep & ~PTE_W) | PTE_COW;
ffffffffc0202e44:	000db783          	ld	a5,0(s11)
ffffffffc0202e48:	efb7f793          	andi	a5,a5,-261
ffffffffc0202e4c:	1007e793          	ori	a5,a5,256
ffffffffc0202e50:	00fdb023          	sd	a5,0(s11)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202e54:	120d0073          	sfence.vma	s10
    if (flag)
ffffffffc0202e58:	0e0c1d63          	bnez	s8,ffffffffc0202f52 <copy_range+0x1c6>
        start += PGSIZE;
ffffffffc0202e5c:	9d4a                	add	s10,s10,s2
    } while (start != 0 && start < end);
ffffffffc0202e5e:	f88d66e3          	bltu	s10,s0,ffffffffc0202dea <copy_range+0x5e>
    return 0;
ffffffffc0202e62:	4501                	li	a0,0
}
ffffffffc0202e64:	70e6                	ld	ra,120(sp)
ffffffffc0202e66:	7446                	ld	s0,112(sp)
ffffffffc0202e68:	74a6                	ld	s1,104(sp)
ffffffffc0202e6a:	7906                	ld	s2,96(sp)
ffffffffc0202e6c:	69e6                	ld	s3,88(sp)
ffffffffc0202e6e:	6a46                	ld	s4,80(sp)
ffffffffc0202e70:	6aa6                	ld	s5,72(sp)
ffffffffc0202e72:	6b06                	ld	s6,64(sp)
ffffffffc0202e74:	7be2                	ld	s7,56(sp)
ffffffffc0202e76:	7c42                	ld	s8,48(sp)
ffffffffc0202e78:	7ca2                	ld	s9,40(sp)
ffffffffc0202e7a:	7d02                	ld	s10,32(sp)
ffffffffc0202e7c:	6de2                	ld	s11,24(sp)
ffffffffc0202e7e:	6109                	addi	sp,sp,128
ffffffffc0202e80:	8082                	ret
            int ret = page_insert(to, page, start, perm);
ffffffffc0202e82:	866a                	mv	a2,s10
ffffffffc0202e84:	854e                	mv	a0,s3
ffffffffc0202e86:	dcfff0ef          	jal	ra,ffffffffc0202c54 <page_insert>
            if (ret == 0 && !share && (perm & PTE_COW))
ffffffffc0202e8a:	d579                	beqz	a0,ffffffffc0202e58 <copy_range+0xcc>
ffffffffc0202e8c:	fc0c0ce3          	beqz	s8,ffffffffc0202e64 <copy_range+0xd8>
ffffffffc0202e90:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc0202e92:	addfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
            if (ret != 0)
ffffffffc0202e96:	6522                	ld	a0,8(sp)
ffffffffc0202e98:	b7f1                	j	ffffffffc0202e64 <copy_range+0xd8>
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
ffffffffc0202e9a:	9d66                	add	s10,s10,s9
ffffffffc0202e9c:	ffe007b7          	lui	a5,0xffe00
ffffffffc0202ea0:	00fd7d33          	and	s10,s10,a5
    } while (start != 0 && start < end);
ffffffffc0202ea4:	fa0d0fe3          	beqz	s10,ffffffffc0202e62 <copy_range+0xd6>
ffffffffc0202ea8:	f48d61e3          	bltu	s10,s0,ffffffffc0202dea <copy_range+0x5e>
ffffffffc0202eac:	bf5d                	j	ffffffffc0202e62 <copy_range+0xd6>
            int ret = page_insert(to, page, start, perm);
ffffffffc0202eae:	866a                	mv	a2,s10
ffffffffc0202eb0:	854e                	mv	a0,s3
ffffffffc0202eb2:	e436                	sd	a3,8(sp)
ffffffffc0202eb4:	da1ff0ef          	jal	ra,ffffffffc0202c54 <page_insert>
            if (ret == 0 && !share && (perm & PTE_COW))
ffffffffc0202eb8:	66a2                	ld	a3,8(sp)
ffffffffc0202eba:	f969                	bnez	a0,ffffffffc0202e8c <copy_range+0x100>
ffffffffc0202ebc:	1006f693          	andi	a3,a3,256
ffffffffc0202ec0:	f2d1                	bnez	a3,ffffffffc0202e44 <copy_range+0xb8>
    if (flag)
ffffffffc0202ec2:	f80c0de3          	beqz	s8,ffffffffc0202e5c <copy_range+0xd0>
ffffffffc0202ec6:	a071                	j	ffffffffc0202f52 <copy_range+0x1c6>
        intr_disable();
ffffffffc0202ec8:	aadfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
            uint32_t perm = *ptep & (PTE_USER | PTE_A | PTE_D | PTE_COW);
ffffffffc0202ecc:	000db783          	ld	a5,0(s11)
    if (!(pte & PTE_V))
ffffffffc0202ed0:	0017f713          	andi	a4,a5,1
ffffffffc0202ed4:	0007861b          	sext.w	a2,a5
ffffffffc0202ed8:	1df7f693          	andi	a3,a5,479
ffffffffc0202edc:	cf19                	beqz	a4,ffffffffc0202efa <copy_range+0x16e>
        return 1;
ffffffffc0202ede:	4c05                	li	s8,1
ffffffffc0202ee0:	bf0d                	j	ffffffffc0202e12 <copy_range+0x86>
        panic("pa2page called with invalid pa");
ffffffffc0202ee2:	00004617          	auipc	a2,0x4
ffffffffc0202ee6:	d0e60613          	addi	a2,a2,-754 # ffffffffc0206bf0 <commands+0x738>
ffffffffc0202eea:	06900593          	li	a1,105
ffffffffc0202eee:	00004517          	auipc	a0,0x4
ffffffffc0202ef2:	d2250513          	addi	a0,a0,-734 # ffffffffc0206c10 <commands+0x758>
ffffffffc0202ef6:	d58fd0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pte2page called with invalid pte");
ffffffffc0202efa:	00004617          	auipc	a2,0x4
ffffffffc0202efe:	d4e60613          	addi	a2,a2,-690 # ffffffffc0206c48 <commands+0x790>
ffffffffc0202f02:	07f00593          	li	a1,127
ffffffffc0202f06:	00004517          	auipc	a0,0x4
ffffffffc0202f0a:	d0a50513          	addi	a0,a0,-758 # ffffffffc0206c10 <commands+0x758>
ffffffffc0202f0e:	d40fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(USER_ACCESS(start, end));
ffffffffc0202f12:	00004697          	auipc	a3,0x4
ffffffffc0202f16:	74e68693          	addi	a3,a3,1870 # ffffffffc0207660 <default_pmm_manager+0xe8>
ffffffffc0202f1a:	00004617          	auipc	a2,0x4
ffffffffc0202f1e:	d7660613          	addi	a2,a2,-650 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0202f22:	18c00593          	li	a1,396
ffffffffc0202f26:	00004517          	auipc	a0,0x4
ffffffffc0202f2a:	6fa50513          	addi	a0,a0,1786 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0202f2e:	d20fd0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
ffffffffc0202f32:	00004697          	auipc	a3,0x4
ffffffffc0202f36:	6fe68693          	addi	a3,a3,1790 # ffffffffc0207630 <default_pmm_manager+0xb8>
ffffffffc0202f3a:	00004617          	auipc	a2,0x4
ffffffffc0202f3e:	d5660613          	addi	a2,a2,-682 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0202f42:	18b00593          	li	a1,395
ffffffffc0202f46:	00004517          	auipc	a0,0x4
ffffffffc0202f4a:	6da50513          	addi	a0,a0,1754 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0202f4e:	d00fd0ef          	jal	ra,ffffffffc020044e <__panic>
        intr_enable();
ffffffffc0202f52:	a1dfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
        start += PGSIZE;
ffffffffc0202f56:	9d4a                	add	s10,s10,s2
    } while (start != 0 && start < end);
ffffffffc0202f58:	b719                	j	ffffffffc0202e5e <copy_range+0xd2>

ffffffffc0202f5a <page_remove>:
{
ffffffffc0202f5a:	1101                	addi	sp,sp,-32
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202f5c:	4601                	li	a2,0
{
ffffffffc0202f5e:	e426                	sd	s1,8(sp)
ffffffffc0202f60:	ec06                	sd	ra,24(sp)
ffffffffc0202f62:	e822                	sd	s0,16(sp)
ffffffffc0202f64:	84ae                	mv	s1,a1
    pte_t *ptep = get_pte(pgdir, la, 0);
ffffffffc0202f66:	e9aff0ef          	jal	ra,ffffffffc0202600 <get_pte>
    if (ptep == NULL || !(*ptep & PTE_V))
ffffffffc0202f6a:	c509                	beqz	a0,ffffffffc0202f74 <page_remove+0x1a>
ffffffffc0202f6c:	611c                	ld	a5,0(a0)
ffffffffc0202f6e:	0017f713          	andi	a4,a5,1
ffffffffc0202f72:	e711                	bnez	a4,ffffffffc0202f7e <page_remove+0x24>
}
ffffffffc0202f74:	60e2                	ld	ra,24(sp)
ffffffffc0202f76:	6442                	ld	s0,16(sp)
ffffffffc0202f78:	64a2                	ld	s1,8(sp)
ffffffffc0202f7a:	6105                	addi	sp,sp,32
ffffffffc0202f7c:	8082                	ret
    return pa2page(PTE_ADDR(pte));
ffffffffc0202f7e:	078a                	slli	a5,a5,0x2
ffffffffc0202f80:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0202f82:	000b5717          	auipc	a4,0xb5
ffffffffc0202f86:	23e73703          	ld	a4,574(a4) # ffffffffc02b81c0 <npage>
ffffffffc0202f8a:	06e7f463          	bgeu	a5,a4,ffffffffc0202ff2 <page_remove+0x98>
    return &pages[PPN(pa) - nbase];
ffffffffc0202f8e:	fff80737          	lui	a4,0xfff80
ffffffffc0202f92:	97ba                	add	a5,a5,a4
ffffffffc0202f94:	000b5417          	auipc	s0,0xb5
ffffffffc0202f98:	23443403          	ld	s0,564(s0) # ffffffffc02b81c8 <pages>
ffffffffc0202f9c:	079a                	slli	a5,a5,0x6
ffffffffc0202f9e:	943e                	add	s0,s0,a5
    *ptep = 0;
ffffffffc0202fa0:	00053023          	sd	zero,0(a0)
    asm volatile("sfence.vma %0" : : "r"(la));
ffffffffc0202fa4:	12048073          	sfence.vma	s1
    page->ref -= 1;
ffffffffc0202fa8:	401c                	lw	a5,0(s0)
ffffffffc0202faa:	fff7871b          	addiw	a4,a5,-1
ffffffffc0202fae:	c018                	sw	a4,0(s0)
    if (page_ref_dec(page) == 0)
ffffffffc0202fb0:	f371                	bnez	a4,ffffffffc0202f74 <page_remove+0x1a>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0202fb2:	100027f3          	csrr	a5,sstatus
ffffffffc0202fb6:	8b89                	andi	a5,a5,2
ffffffffc0202fb8:	ef89                	bnez	a5,ffffffffc0202fd2 <page_remove+0x78>
        pmm_manager->free_pages(base, n);
ffffffffc0202fba:	000b5797          	auipc	a5,0xb5
ffffffffc0202fbe:	2167b783          	ld	a5,534(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc0202fc2:	8522                	mv	a0,s0
}
ffffffffc0202fc4:	6442                	ld	s0,16(sp)
ffffffffc0202fc6:	60e2                	ld	ra,24(sp)
ffffffffc0202fc8:	64a2                	ld	s1,8(sp)
        pmm_manager->free_pages(base, n);
ffffffffc0202fca:	739c                	ld	a5,32(a5)
ffffffffc0202fcc:	4585                	li	a1,1
}
ffffffffc0202fce:	6105                	addi	sp,sp,32
        pmm_manager->free_pages(base, n);
ffffffffc0202fd0:	8782                	jr	a5
        intr_disable();
ffffffffc0202fd2:	9a3fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0202fd6:	000b5797          	auipc	a5,0xb5
ffffffffc0202fda:	1fa7b783          	ld	a5,506(a5) # ffffffffc02b81d0 <pmm_manager>
ffffffffc0202fde:	739c                	ld	a5,32(a5)
ffffffffc0202fe0:	8522                	mv	a0,s0
ffffffffc0202fe2:	4585                	li	a1,1
ffffffffc0202fe4:	9782                	jalr	a5
}
ffffffffc0202fe6:	6442                	ld	s0,16(sp)
ffffffffc0202fe8:	60e2                	ld	ra,24(sp)
ffffffffc0202fea:	64a2                	ld	s1,8(sp)
ffffffffc0202fec:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0202fee:	981fd06f          	j	ffffffffc020096e <intr_enable>
ffffffffc0202ff2:	d1eff0ef          	jal	ra,ffffffffc0202510 <pa2page.part.0>

ffffffffc0202ff6 <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc0202ff6:	00004797          	auipc	a5,0x4
ffffffffc0202ffa:	58278793          	addi	a5,a5,1410 # ffffffffc0207578 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0202ffe:	638c                	ld	a1,0(a5)
{
ffffffffc0203000:	7159                	addi	sp,sp,-112
ffffffffc0203002:	f85a                	sd	s6,48(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0203004:	00004517          	auipc	a0,0x4
ffffffffc0203008:	67450513          	addi	a0,a0,1652 # ffffffffc0207678 <default_pmm_manager+0x100>
    pmm_manager = &default_pmm_manager;
ffffffffc020300c:	000b5b17          	auipc	s6,0xb5
ffffffffc0203010:	1c4b0b13          	addi	s6,s6,452 # ffffffffc02b81d0 <pmm_manager>
{
ffffffffc0203014:	f486                	sd	ra,104(sp)
ffffffffc0203016:	fc56                	sd	s5,56(sp)
ffffffffc0203018:	f0a2                	sd	s0,96(sp)
ffffffffc020301a:	eca6                	sd	s1,88(sp)
ffffffffc020301c:	e8ca                	sd	s2,80(sp)
ffffffffc020301e:	e4ce                	sd	s3,72(sp)
ffffffffc0203020:	e0d2                	sd	s4,64(sp)
ffffffffc0203022:	f45e                	sd	s7,40(sp)
ffffffffc0203024:	f062                	sd	s8,32(sp)
ffffffffc0203026:	ec66                	sd	s9,24(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc0203028:	00fb3023          	sd	a5,0(s6)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc020302c:	968fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    pmm_manager->init();
ffffffffc0203030:	000b3783          	ld	a5,0(s6)
ffffffffc0203034:	679c                	ld	a5,8(a5)
ffffffffc0203036:	9782                	jalr	a5
    uint64_t mem_base = get_memory_base();
ffffffffc0203038:	923fd0ef          	jal	ra,ffffffffc020095a <get_memory_base>
ffffffffc020303c:	8aaa                	mv	s5,a0
    uint64_t mem_size = get_memory_size();
ffffffffc020303e:	927fd0ef          	jal	ra,ffffffffc0200964 <get_memory_size>
    if (mem_base == 0 || mem_size == 0)
ffffffffc0203042:	0c0a84e3          	beqz	s5,ffffffffc020390a <pmm_init+0x914>
ffffffffc0203046:	8a2a                	mv	s4,a0
ffffffffc0203048:	0c0501e3          	beqz	a0,ffffffffc020390a <pmm_init+0x914>
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc020304c:	57f5                	li	a5,-3
ffffffffc020304e:	000b5997          	auipc	s3,0xb5
ffffffffc0203052:	19298993          	addi	s3,s3,402 # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0203056:	07fa                	slli	a5,a5,0x1e
    if (mem_end > (KERNTOP - PHYSICAL_MEMORY_OFFSET))
ffffffffc0203058:	4745                	li	a4,17
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc020305a:	00f9b023          	sd	a5,0(s3)
    uint64_t mem_end = mem_base + mem_size;
ffffffffc020305e:	00aa8c33          	add	s8,s5,a0
    if (mem_end > (KERNTOP - PHYSICAL_MEMORY_OFFSET))
ffffffffc0203062:	076e                	slli	a4,a4,0x1b
ffffffffc0203064:	57876663          	bltu	a4,s8,ffffffffc02035d0 <pmm_init+0x5da>
    if (mem_end <= DRAM_BASE)
ffffffffc0203068:	4785                	li	a5,1
ffffffffc020306a:	07fe                	slli	a5,a5,0x1f
ffffffffc020306c:	0b87fbe3          	bgeu	a5,s8,ffffffffc0203922 <pmm_init+0x92c>
    npage = PPN(mem_end);
ffffffffc0203070:	777d                	lui	a4,0xfffff
ffffffffc0203072:	000b6797          	auipc	a5,0xb6
ffffffffc0203076:	19178793          	addi	a5,a5,401 # ffffffffc02b9203 <end+0xfff>
ffffffffc020307a:	8ff9                	and	a5,a5,a4
ffffffffc020307c:	00cc5893          	srli	a7,s8,0xc
ffffffffc0203080:	000b5917          	auipc	s2,0xb5
ffffffffc0203084:	14090913          	addi	s2,s2,320 # ffffffffc02b81c0 <npage>
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0203088:	000b5b97          	auipc	s7,0xb5
ffffffffc020308c:	140b8b93          	addi	s7,s7,320 # ffffffffc02b81c8 <pages>
    size_t nr_pages = npage - nbase;
ffffffffc0203090:	fff80737          	lui	a4,0xfff80
    npage = PPN(mem_end);
ffffffffc0203094:	01193023          	sd	a7,0(s2)
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc0203098:	00fbb023          	sd	a5,0(s7)
    size_t nr_pages = npage - nbase;
ffffffffc020309c:	98ba                	add	a7,a7,a4
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc020309e:	843e                	mv	s0,a5
    for (size_t i = 0; i < nr_pages; i++)
ffffffffc02030a0:	84e2                	mv	s1,s8
ffffffffc02030a2:	02088863          	beqz	a7,ffffffffc02030d2 <pmm_init+0xdc>
ffffffffc02030a6:	4701                	li	a4,0
ffffffffc02030a8:	4685                	li	a3,1
ffffffffc02030aa:	a019                	j	ffffffffc02030b0 <pmm_init+0xba>
        pages[i].ref = 0;
ffffffffc02030ac:	000bb783          	ld	a5,0(s7)
ffffffffc02030b0:	00671813          	slli	a6,a4,0x6
ffffffffc02030b4:	97c2                	add	a5,a5,a6
ffffffffc02030b6:	0007a023          	sw	zero,0(a5)
        pages[i].property = 0;
ffffffffc02030ba:	0007a823          	sw	zero,16(a5)
        pages[i].flags = 0;
ffffffffc02030be:	0007b423          	sd	zero,8(a5)
ffffffffc02030c2:	07a1                	addi	a5,a5,8
ffffffffc02030c4:	40d7b02f          	amoor.d	zero,a3,(a5)
    for (size_t i = 0; i < nr_pages; i++)
ffffffffc02030c8:	0705                	addi	a4,a4,1
ffffffffc02030ca:	ff1761e3          	bltu	a4,a7,ffffffffc02030ac <pmm_init+0xb6>
    uintptr_t pages_pa = PADDR(pages);
ffffffffc02030ce:	000bb403          	ld	s0,0(s7)
ffffffffc02030d2:	c02007b7          	lui	a5,0xc0200
ffffffffc02030d6:	06f462e3          	bltu	s0,a5,ffffffffc020393a <pmm_init+0x944>
        ROUNDUP(pages_pa + nr_pages * sizeof(struct Page), PGSIZE);
ffffffffc02030da:	0009b703          	ld	a4,0(s3)
ffffffffc02030de:	6785                	lui	a5,0x1
ffffffffc02030e0:	17fd                	addi	a5,a5,-1
ffffffffc02030e2:	8f99                	sub	a5,a5,a4
ffffffffc02030e4:	943e                	add	s0,s0,a5
ffffffffc02030e6:	089a                	slli	a7,a7,0x6
ffffffffc02030e8:	9446                	add	s0,s0,a7
ffffffffc02030ea:	77fd                	lui	a5,0xfffff
ffffffffc02030ec:	8c7d                	and	s0,s0,a5
ffffffffc02030ee:	01547363          	bgeu	s0,s5,ffffffffc02030f4 <pmm_init+0xfe>
ffffffffc02030f2:	8456                	mv	s0,s5
    uintptr_t free_end = ROUNDDOWN(mem_end, PGSIZE);
ffffffffc02030f4:	777d                	lui	a4,0xfffff
    cprintf("physical memory map:\n");
ffffffffc02030f6:	00004517          	auipc	a0,0x4
ffffffffc02030fa:	60250513          	addi	a0,a0,1538 # ffffffffc02076f8 <default_pmm_manager+0x180>
    uintptr_t free_end = ROUNDDOWN(mem_end, PGSIZE);
ffffffffc02030fe:	8cf9                	and	s1,s1,a4
    cprintf("physical memory map:\n");
ffffffffc0203100:	894fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("  memory: 0x%016lx, [0x%016lx, 0x%016lx].\n", mem_size,
ffffffffc0203104:	fffc0693          	addi	a3,s8,-1
ffffffffc0203108:	8656                	mv	a2,s5
ffffffffc020310a:	85d2                	mv	a1,s4
ffffffffc020310c:	00004517          	auipc	a0,0x4
ffffffffc0203110:	60450513          	addi	a0,a0,1540 # ffffffffc0207710 <default_pmm_manager+0x198>
ffffffffc0203114:	880fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    if (free_end > free_start)
ffffffffc0203118:	4e946d63          	bltu	s0,s1,ffffffffc0203612 <pmm_init+0x61c>
    return page;
}

static void check_alloc_page(void)
{
    pmm_manager->check();
ffffffffc020311c:	000b3783          	ld	a5,0(s6)
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0203120:	000b5497          	auipc	s1,0xb5
ffffffffc0203124:	09848493          	addi	s1,s1,152 # ffffffffc02b81b8 <boot_pgdir_va>
    pmm_manager->check();
ffffffffc0203128:	7b9c                	ld	a5,48(a5)
ffffffffc020312a:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc020312c:	00004517          	auipc	a0,0x4
ffffffffc0203130:	61450513          	addi	a0,a0,1556 # ffffffffc0207740 <default_pmm_manager+0x1c8>
ffffffffc0203134:	860fd0ef          	jal	ra,ffffffffc0200194 <cprintf>
    boot_pgdir_va = (pte_t *)boot_page_table_sv39;
ffffffffc0203138:	00008697          	auipc	a3,0x8
ffffffffc020313c:	ec868693          	addi	a3,a3,-312 # ffffffffc020b000 <boot_page_table_sv39>
ffffffffc0203140:	e094                	sd	a3,0(s1)
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc0203142:	c02007b7          	lui	a5,0xc0200
ffffffffc0203146:	6af6e663          	bltu	a3,a5,ffffffffc02037f2 <pmm_init+0x7fc>
ffffffffc020314a:	0009b783          	ld	a5,0(s3)
ffffffffc020314e:	8e9d                	sub	a3,a3,a5
ffffffffc0203150:	000b5797          	auipc	a5,0xb5
ffffffffc0203154:	06d7b023          	sd	a3,96(a5) # ffffffffc02b81b0 <boot_pgdir_pa>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203158:	100027f3          	csrr	a5,sstatus
ffffffffc020315c:	8b89                	andi	a5,a5,2
ffffffffc020315e:	4a079063          	bnez	a5,ffffffffc02035fe <pmm_init+0x608>
        ret = pmm_manager->nr_free_pages();
ffffffffc0203162:	000b3783          	ld	a5,0(s6)
ffffffffc0203166:	779c                	ld	a5,40(a5)
ffffffffc0203168:	9782                	jalr	a5
ffffffffc020316a:	842a                	mv	s0,a0
    // so npage is always larger than KMEMSIZE / PGSIZE
    size_t nr_free_store;

    nr_free_store = nr_free_pages();

    assert(npage <= KERNTOP / PGSIZE);
ffffffffc020316c:	00093703          	ld	a4,0(s2)
ffffffffc0203170:	c80007b7          	lui	a5,0xc8000
ffffffffc0203174:	83b1                	srli	a5,a5,0xc
ffffffffc0203176:	68e7ea63          	bltu	a5,a4,ffffffffc020380a <pmm_init+0x814>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc020317a:	6088                	ld	a0,0(s1)
ffffffffc020317c:	6a050763          	beqz	a0,ffffffffc020382a <pmm_init+0x834>
ffffffffc0203180:	03451793          	slli	a5,a0,0x34
ffffffffc0203184:	6a079363          	bnez	a5,ffffffffc020382a <pmm_init+0x834>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0203188:	4601                	li	a2,0
ffffffffc020318a:	4581                	li	a1,0
ffffffffc020318c:	e9cff0ef          	jal	ra,ffffffffc0202828 <get_page>
ffffffffc0203190:	280517e3          	bnez	a0,ffffffffc0203c1e <pmm_init+0xc28>
ffffffffc0203194:	100027f3          	csrr	a5,sstatus
ffffffffc0203198:	8b89                	andi	a5,a5,2
ffffffffc020319a:	4a079c63          	bnez	a5,ffffffffc0203652 <pmm_init+0x65c>
        page = pmm_manager->alloc_pages(n);
ffffffffc020319e:	000b3783          	ld	a5,0(s6)
ffffffffc02031a2:	4505                	li	a0,1
ffffffffc02031a4:	6f9c                	ld	a5,24(a5)
ffffffffc02031a6:	9782                	jalr	a5
ffffffffc02031a8:	8a2a                	mv	s4,a0

    struct Page *p1, *p2;
    p1 = alloc_page();
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc02031aa:	6088                	ld	a0,0(s1)
ffffffffc02031ac:	4681                	li	a3,0
ffffffffc02031ae:	4601                	li	a2,0
ffffffffc02031b0:	85d2                	mv	a1,s4
ffffffffc02031b2:	aa3ff0ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc02031b6:	280514e3          	bnez	a0,ffffffffc0203c3e <pmm_init+0xc48>

    pte_t *ptep;
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc02031ba:	6088                	ld	a0,0(s1)
ffffffffc02031bc:	4601                	li	a2,0
ffffffffc02031be:	4581                	li	a1,0
ffffffffc02031c0:	c40ff0ef          	jal	ra,ffffffffc0202600 <get_pte>
ffffffffc02031c4:	28050de3          	beqz	a0,ffffffffc0203c5e <pmm_init+0xc68>
    assert(pte2page(*ptep) == p1);
ffffffffc02031c8:	611c                	ld	a5,0(a0)
    if (!(pte & PTE_V))
ffffffffc02031ca:	0017f713          	andi	a4,a5,1
ffffffffc02031ce:	2a0708e3          	beqz	a4,ffffffffc0203c7e <pmm_init+0xc88>
    if (PPN(pa) >= npage)
ffffffffc02031d2:	00093703          	ld	a4,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc02031d6:	078a                	slli	a5,a5,0x2
ffffffffc02031d8:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02031da:	5ce7fa63          	bgeu	a5,a4,ffffffffc02037ae <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc02031de:	000bb683          	ld	a3,0(s7)
ffffffffc02031e2:	fff80637          	lui	a2,0xfff80
ffffffffc02031e6:	97b2                	add	a5,a5,a2
ffffffffc02031e8:	079a                	slli	a5,a5,0x6
ffffffffc02031ea:	97b6                	add	a5,a5,a3
ffffffffc02031ec:	00fa10e3          	bne	s4,a5,ffffffffc02039ec <pmm_init+0x9f6>
    assert(page_ref(p1) == 1);
ffffffffc02031f0:	000a2683          	lw	a3,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x8bb8>
ffffffffc02031f4:	4785                	li	a5,1
ffffffffc02031f6:	28f696e3          	bne	a3,a5,ffffffffc0203c82 <pmm_init+0xc8c>

    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc02031fa:	6088                	ld	a0,0(s1)
ffffffffc02031fc:	77fd                	lui	a5,0xfffff
ffffffffc02031fe:	6114                	ld	a3,0(a0)
ffffffffc0203200:	068a                	slli	a3,a3,0x2
ffffffffc0203202:	8efd                	and	a3,a3,a5
ffffffffc0203204:	00c6d613          	srli	a2,a3,0xc
ffffffffc0203208:	7ce67663          	bgeu	a2,a4,ffffffffc02039d4 <pmm_init+0x9de>
ffffffffc020320c:	0009bc03          	ld	s8,0(s3)
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0203210:	96e2                	add	a3,a3,s8
ffffffffc0203212:	0006ba83          	ld	s5,0(a3)
ffffffffc0203216:	0a8a                	slli	s5,s5,0x2
ffffffffc0203218:	00fafab3          	and	s5,s5,a5
ffffffffc020321c:	00cad793          	srli	a5,s5,0xc
ffffffffc0203220:	10e7f2e3          	bgeu	a5,a4,ffffffffc0203b24 <pmm_init+0xb2e>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0203224:	4601                	li	a2,0
ffffffffc0203226:	6585                	lui	a1,0x1
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0203228:	9ae2                	add	s5,s5,s8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc020322a:	bd6ff0ef          	jal	ra,ffffffffc0202600 <get_pte>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc020322e:	0aa1                	addi	s5,s5,8
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0203230:	115517e3          	bne	a0,s5,ffffffffc0203b3e <pmm_init+0xb48>
ffffffffc0203234:	100027f3          	csrr	a5,sstatus
ffffffffc0203238:	8b89                	andi	a5,a5,2
ffffffffc020323a:	40079163          	bnez	a5,ffffffffc020363c <pmm_init+0x646>
        page = pmm_manager->alloc_pages(n);
ffffffffc020323e:	000b3783          	ld	a5,0(s6)
ffffffffc0203242:	4505                	li	a0,1
ffffffffc0203244:	6f9c                	ld	a5,24(a5)
ffffffffc0203246:	9782                	jalr	a5
ffffffffc0203248:	8c2a                	mv	s8,a0

    p2 = alloc_page();
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc020324a:	6088                	ld	a0,0(s1)
ffffffffc020324c:	46d1                	li	a3,20
ffffffffc020324e:	6605                	lui	a2,0x1
ffffffffc0203250:	85e2                	mv	a1,s8
ffffffffc0203252:	a03ff0ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc0203256:	100514e3          	bnez	a0,ffffffffc0203b5e <pmm_init+0xb68>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc020325a:	6088                	ld	a0,0(s1)
ffffffffc020325c:	4601                	li	a2,0
ffffffffc020325e:	6585                	lui	a1,0x1
ffffffffc0203260:	ba0ff0ef          	jal	ra,ffffffffc0202600 <get_pte>
ffffffffc0203264:	10050de3          	beqz	a0,ffffffffc0203b7e <pmm_init+0xb88>
    assert(*ptep & PTE_U);
ffffffffc0203268:	611c                	ld	a5,0(a0)
ffffffffc020326a:	0107f713          	andi	a4,a5,16
ffffffffc020326e:	120708e3          	beqz	a4,ffffffffc0203b9e <pmm_init+0xba8>
    assert(*ptep & PTE_W);
ffffffffc0203272:	8b91                	andi	a5,a5,4
ffffffffc0203274:	140785e3          	beqz	a5,ffffffffc0203bbe <pmm_init+0xbc8>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0203278:	6088                	ld	a0,0(s1)
ffffffffc020327a:	611c                	ld	a5,0(a0)
ffffffffc020327c:	8bc1                	andi	a5,a5,16
ffffffffc020327e:	160780e3          	beqz	a5,ffffffffc0203bde <pmm_init+0xbe8>
    assert(page_ref(p2) == 1);
ffffffffc0203282:	000c2703          	lw	a4,0(s8)
ffffffffc0203286:	4785                	li	a5,1
ffffffffc0203288:	16f71be3          	bne	a4,a5,ffffffffc0203bfe <pmm_init+0xc08>

    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc020328c:	4681                	li	a3,0
ffffffffc020328e:	6605                	lui	a2,0x1
ffffffffc0203290:	85d2                	mv	a1,s4
ffffffffc0203292:	9c3ff0ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc0203296:	78051b63          	bnez	a0,ffffffffc0203a2c <pmm_init+0xa36>
    assert(page_ref(p1) == 2);
ffffffffc020329a:	000a2703          	lw	a4,0(s4)
ffffffffc020329e:	4789                	li	a5,2
ffffffffc02032a0:	7af71663          	bne	a4,a5,ffffffffc0203a4c <pmm_init+0xa56>
    assert(page_ref(p2) == 0);
ffffffffc02032a4:	000c2783          	lw	a5,0(s8)
ffffffffc02032a8:	7c079263          	bnez	a5,ffffffffc0203a6c <pmm_init+0xa76>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc02032ac:	6088                	ld	a0,0(s1)
ffffffffc02032ae:	4601                	li	a2,0
ffffffffc02032b0:	6585                	lui	a1,0x1
ffffffffc02032b2:	b4eff0ef          	jal	ra,ffffffffc0202600 <get_pte>
ffffffffc02032b6:	7c050b63          	beqz	a0,ffffffffc0203a8c <pmm_init+0xa96>
    assert(pte2page(*ptep) == p1);
ffffffffc02032ba:	6118                	ld	a4,0(a0)
    if (!(pte & PTE_V))
ffffffffc02032bc:	00177793          	andi	a5,a4,1
ffffffffc02032c0:	1a078fe3          	beqz	a5,ffffffffc0203c7e <pmm_init+0xc88>
    if (PPN(pa) >= npage)
ffffffffc02032c4:	00093683          	ld	a3,0(s2)
    return pa2page(PTE_ADDR(pte));
ffffffffc02032c8:	00271793          	slli	a5,a4,0x2
ffffffffc02032cc:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02032ce:	4ed7f063          	bgeu	a5,a3,ffffffffc02037ae <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc02032d2:	000bb683          	ld	a3,0(s7)
ffffffffc02032d6:	fff80ab7          	lui	s5,0xfff80
ffffffffc02032da:	97d6                	add	a5,a5,s5
ffffffffc02032dc:	079a                	slli	a5,a5,0x6
ffffffffc02032de:	97b6                	add	a5,a5,a3
ffffffffc02032e0:	7cfa1663          	bne	s4,a5,ffffffffc0203aac <pmm_init+0xab6>
    assert((*ptep & PTE_U) == 0);
ffffffffc02032e4:	8b41                	andi	a4,a4,16
ffffffffc02032e6:	66071763          	bnez	a4,ffffffffc0203954 <pmm_init+0x95e>

    page_remove(boot_pgdir_va, 0x0);
ffffffffc02032ea:	6088                	ld	a0,0(s1)
ffffffffc02032ec:	4581                	li	a1,0
ffffffffc02032ee:	c6dff0ef          	jal	ra,ffffffffc0202f5a <page_remove>
    assert(page_ref(p1) == 1);
ffffffffc02032f2:	000a2c83          	lw	s9,0(s4)
ffffffffc02032f6:	4785                	li	a5,1
ffffffffc02032f8:	66fc9e63          	bne	s9,a5,ffffffffc0203974 <pmm_init+0x97e>
    assert(page_ref(p2) == 0);
ffffffffc02032fc:	000c2783          	lw	a5,0(s8)
ffffffffc0203300:	68079a63          	bnez	a5,ffffffffc0203994 <pmm_init+0x99e>

    page_remove(boot_pgdir_va, PGSIZE);
ffffffffc0203304:	6088                	ld	a0,0(s1)
ffffffffc0203306:	6585                	lui	a1,0x1
ffffffffc0203308:	c53ff0ef          	jal	ra,ffffffffc0202f5a <page_remove>
    assert(page_ref(p1) == 0);
ffffffffc020330c:	000a2783          	lw	a5,0(s4)
ffffffffc0203310:	5a079d63          	bnez	a5,ffffffffc02038ca <pmm_init+0x8d4>
    assert(page_ref(p2) == 0);
ffffffffc0203314:	000c2783          	lw	a5,0(s8)
ffffffffc0203318:	7a079a63          	bnez	a5,ffffffffc0203acc <pmm_init+0xad6>

    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc020331c:	0004ba03          	ld	s4,0(s1)
    if (PPN(pa) >= npage)
ffffffffc0203320:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0203324:	000a3683          	ld	a3,0(s4)
ffffffffc0203328:	068a                	slli	a3,a3,0x2
ffffffffc020332a:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc020332c:	48e6f163          	bgeu	a3,a4,ffffffffc02037ae <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0203330:	000bb503          	ld	a0,0(s7)
ffffffffc0203334:	96d6                	add	a3,a3,s5
ffffffffc0203336:	069a                	slli	a3,a3,0x6
    return page->ref;
ffffffffc0203338:	00d507b3          	add	a5,a0,a3
ffffffffc020333c:	439c                	lw	a5,0(a5)
ffffffffc020333e:	7b979763          	bne	a5,s9,ffffffffc0203aec <pmm_init+0xaf6>
    return page - pages + nbase;
ffffffffc0203342:	8699                	srai	a3,a3,0x6
ffffffffc0203344:	000805b7          	lui	a1,0x80
ffffffffc0203348:	96ae                	add	a3,a3,a1
    return KADDR(page2pa(page));
ffffffffc020334a:	00c69613          	slli	a2,a3,0xc
ffffffffc020334e:	8231                	srli	a2,a2,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0203350:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0203352:	7ae67d63          	bgeu	a2,a4,ffffffffc0203b0c <pmm_init+0xb16>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
    free_page(pde2page(pd0[0]));
ffffffffc0203356:	0009b603          	ld	a2,0(s3)
ffffffffc020335a:	96b2                	add	a3,a3,a2
    return pa2page(PDE_ADDR(pde));
ffffffffc020335c:	629c                	ld	a5,0(a3)
ffffffffc020335e:	078a                	slli	a5,a5,0x2
ffffffffc0203360:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0203362:	44e7f663          	bgeu	a5,a4,ffffffffc02037ae <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0203366:	8f8d                	sub	a5,a5,a1
ffffffffc0203368:	079a                	slli	a5,a5,0x6
ffffffffc020336a:	953e                	add	a0,a0,a5
ffffffffc020336c:	100027f3          	csrr	a5,sstatus
ffffffffc0203370:	8b89                	andi	a5,a5,2
ffffffffc0203372:	32079a63          	bnez	a5,ffffffffc02036a6 <pmm_init+0x6b0>
        pmm_manager->free_pages(base, n);
ffffffffc0203376:	000b3783          	ld	a5,0(s6)
ffffffffc020337a:	4585                	li	a1,1
ffffffffc020337c:	739c                	ld	a5,32(a5)
ffffffffc020337e:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0203380:	000a3783          	ld	a5,0(s4)
    if (PPN(pa) >= npage)
ffffffffc0203384:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc0203388:	078a                	slli	a5,a5,0x2
ffffffffc020338a:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020338c:	42e7f163          	bgeu	a5,a4,ffffffffc02037ae <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0203390:	000bb503          	ld	a0,0(s7)
ffffffffc0203394:	fff80737          	lui	a4,0xfff80
ffffffffc0203398:	97ba                	add	a5,a5,a4
ffffffffc020339a:	079a                	slli	a5,a5,0x6
ffffffffc020339c:	953e                	add	a0,a0,a5
ffffffffc020339e:	100027f3          	csrr	a5,sstatus
ffffffffc02033a2:	8b89                	andi	a5,a5,2
ffffffffc02033a4:	2c079263          	bnez	a5,ffffffffc0203668 <pmm_init+0x672>
ffffffffc02033a8:	000b3783          	ld	a5,0(s6)
ffffffffc02033ac:	4585                	li	a1,1
ffffffffc02033ae:	739c                	ld	a5,32(a5)
ffffffffc02033b0:	9782                	jalr	a5
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc02033b2:	609c                	ld	a5,0(s1)
ffffffffc02033b4:	0007b023          	sd	zero,0(a5) # fffffffffffff000 <end+0x3fd46dfc>
    asm volatile("sfence.vma");
ffffffffc02033b8:	12000073          	sfence.vma
ffffffffc02033bc:	100027f3          	csrr	a5,sstatus
ffffffffc02033c0:	8b89                	andi	a5,a5,2
ffffffffc02033c2:	2c079863          	bnez	a5,ffffffffc0203692 <pmm_init+0x69c>
        ret = pmm_manager->nr_free_pages();
ffffffffc02033c6:	000b3783          	ld	a5,0(s6)
ffffffffc02033ca:	779c                	ld	a5,40(a5)
ffffffffc02033cc:	9782                	jalr	a5
ffffffffc02033ce:	8a2a                	mv	s4,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc02033d0:	63441e63          	bne	s0,s4,ffffffffc0203a0c <pmm_init+0xa16>

    cprintf("check_pgdir() succeeded!\n");
ffffffffc02033d4:	00004517          	auipc	a0,0x4
ffffffffc02033d8:	69450513          	addi	a0,a0,1684 # ffffffffc0207a68 <default_pmm_manager+0x4f0>
ffffffffc02033dc:	db9fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
ffffffffc02033e0:	100027f3          	csrr	a5,sstatus
ffffffffc02033e4:	8b89                	andi	a5,a5,2
ffffffffc02033e6:	2c079c63          	bnez	a5,ffffffffc02036be <pmm_init+0x6c8>
        ret = pmm_manager->nr_free_pages();
ffffffffc02033ea:	000b3783          	ld	a5,0(s6)
ffffffffc02033ee:	779c                	ld	a5,40(a5)
ffffffffc02033f0:	9782                	jalr	a5
ffffffffc02033f2:	8c2a                	mv	s8,a0
    pte_t *ptep;
    int i;

    nr_free_store = nr_free_pages();

    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc02033f4:	00093703          	ld	a4,0(s2)
ffffffffc02033f8:	c0200437          	lui	s0,0xc0200
    {
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
        assert(PTE_ADDR(*ptep) == i);
ffffffffc02033fc:	7afd                	lui	s5,0xfffff
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc02033fe:	00c71793          	slli	a5,a4,0xc
ffffffffc0203402:	6a05                	lui	s4,0x1
ffffffffc0203404:	02f47c63          	bgeu	s0,a5,ffffffffc020343c <pmm_init+0x446>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0203408:	00c45793          	srli	a5,s0,0xc
ffffffffc020340c:	6088                	ld	a0,0(s1)
ffffffffc020340e:	34e7f363          	bgeu	a5,a4,ffffffffc0203754 <pmm_init+0x75e>
ffffffffc0203412:	0009b583          	ld	a1,0(s3)
ffffffffc0203416:	4601                	li	a2,0
ffffffffc0203418:	95a2                	add	a1,a1,s0
ffffffffc020341a:	9e6ff0ef          	jal	ra,ffffffffc0202600 <get_pte>
ffffffffc020341e:	34050863          	beqz	a0,ffffffffc020376e <pmm_init+0x778>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc0203422:	611c                	ld	a5,0(a0)
ffffffffc0203424:	078a                	slli	a5,a5,0x2
ffffffffc0203426:	0157f7b3          	and	a5,a5,s5
ffffffffc020342a:	36879263          	bne	a5,s0,ffffffffc020378e <pmm_init+0x798>
    for (i = ROUNDDOWN(KERNBASE, PGSIZE); i < npage * PGSIZE; i += PGSIZE)
ffffffffc020342e:	00093703          	ld	a4,0(s2)
ffffffffc0203432:	9452                	add	s0,s0,s4
ffffffffc0203434:	00c71793          	slli	a5,a4,0xc
ffffffffc0203438:	fcf468e3          	bltu	s0,a5,ffffffffc0203408 <pmm_init+0x412>
    }

    assert(boot_pgdir_va[0] == 0);
ffffffffc020343c:	609c                	ld	a5,0(s1)
ffffffffc020343e:	639c                	ld	a5,0(a5)
ffffffffc0203440:	56079a63          	bnez	a5,ffffffffc02039b4 <pmm_init+0x9be>
ffffffffc0203444:	100027f3          	csrr	a5,sstatus
ffffffffc0203448:	8b89                	andi	a5,a5,2
ffffffffc020344a:	28079463          	bnez	a5,ffffffffc02036d2 <pmm_init+0x6dc>
        page = pmm_manager->alloc_pages(n);
ffffffffc020344e:	000b3783          	ld	a5,0(s6)
ffffffffc0203452:	4505                	li	a0,1
ffffffffc0203454:	6f9c                	ld	a5,24(a5)
ffffffffc0203456:	9782                	jalr	a5
ffffffffc0203458:	8a2a                	mv	s4,a0

    struct Page *p;
    p = alloc_page();
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc020345a:	6088                	ld	a0,0(s1)
ffffffffc020345c:	4699                	li	a3,6
ffffffffc020345e:	10000613          	li	a2,256
ffffffffc0203462:	85d2                	mv	a1,s4
ffffffffc0203464:	ff0ff0ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc0203468:	36051563          	bnez	a0,ffffffffc02037d2 <pmm_init+0x7dc>
    assert(page_ref(p) == 1);
ffffffffc020346c:	000a2703          	lw	a4,0(s4) # 1000 <_binary_obj___user_faultread_out_size-0x8bb8>
ffffffffc0203470:	4785                	li	a5,1
ffffffffc0203472:	3cf71c63          	bne	a4,a5,ffffffffc020384a <pmm_init+0x854>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc0203476:	6088                	ld	a0,0(s1)
ffffffffc0203478:	6405                	lui	s0,0x1
ffffffffc020347a:	4699                	li	a3,6
ffffffffc020347c:	10040613          	addi	a2,s0,256 # 1100 <_binary_obj___user_faultread_out_size-0x8ab8>
ffffffffc0203480:	85d2                	mv	a1,s4
ffffffffc0203482:	fd2ff0ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc0203486:	3e051263          	bnez	a0,ffffffffc020386a <pmm_init+0x874>
    assert(page_ref(p) == 2);
ffffffffc020348a:	000a2703          	lw	a4,0(s4)
ffffffffc020348e:	4789                	li	a5,2
ffffffffc0203490:	3ef71d63          	bne	a4,a5,ffffffffc020388a <pmm_init+0x894>

    const char *str = "ucore: Hello world!!";
    strcpy((void *)0x100, str);
ffffffffc0203494:	00004597          	auipc	a1,0x4
ffffffffc0203498:	71c58593          	addi	a1,a1,1820 # ffffffffc0207bb0 <default_pmm_manager+0x638>
ffffffffc020349c:	10000513          	li	a0,256
ffffffffc02034a0:	517020ef          	jal	ra,ffffffffc02061b6 <strcpy>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc02034a4:	10040593          	addi	a1,s0,256
ffffffffc02034a8:	10000513          	li	a0,256
ffffffffc02034ac:	51d020ef          	jal	ra,ffffffffc02061c8 <strcmp>
ffffffffc02034b0:	3e051d63          	bnez	a0,ffffffffc02038aa <pmm_init+0x8b4>
    return page - pages + nbase;
ffffffffc02034b4:	000bb683          	ld	a3,0(s7)
ffffffffc02034b8:	00080737          	lui	a4,0x80
    return KADDR(page2pa(page));
ffffffffc02034bc:	547d                	li	s0,-1
    return page - pages + nbase;
ffffffffc02034be:	40da06b3          	sub	a3,s4,a3
ffffffffc02034c2:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc02034c4:	00093783          	ld	a5,0(s2)
    return page - pages + nbase;
ffffffffc02034c8:	96ba                	add	a3,a3,a4
    return KADDR(page2pa(page));
ffffffffc02034ca:	8031                	srli	s0,s0,0xc
ffffffffc02034cc:	0086f733          	and	a4,a3,s0
    return page2ppn(page) << PGSHIFT;
ffffffffc02034d0:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02034d2:	62f77d63          	bgeu	a4,a5,ffffffffc0203b0c <pmm_init+0xb16>

    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc02034d6:	0009b783          	ld	a5,0(s3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc02034da:	10000513          	li	a0,256
    *(char *)(page2kva(p) + 0x100) = '\0';
ffffffffc02034de:	96be                	add	a3,a3,a5
ffffffffc02034e0:	10068023          	sb	zero,256(a3)
    assert(strlen((const char *)0x100) == 0);
ffffffffc02034e4:	49d020ef          	jal	ra,ffffffffc0206180 <strlen>
ffffffffc02034e8:	2c051563          	bnez	a0,ffffffffc02037b2 <pmm_init+0x7bc>

    pde_t *pd1 = boot_pgdir_va, *pd0 = page2kva(pde2page(boot_pgdir_va[0]));
ffffffffc02034ec:	0004ba83          	ld	s5,0(s1)
    if (PPN(pa) >= npage)
ffffffffc02034f0:	00093783          	ld	a5,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc02034f4:	000ab683          	ld	a3,0(s5) # fffffffffffff000 <end+0x3fd46dfc>
ffffffffc02034f8:	068a                	slli	a3,a3,0x2
ffffffffc02034fa:	82b1                	srli	a3,a3,0xc
    if (PPN(pa) >= npage)
ffffffffc02034fc:	2af6f963          	bgeu	a3,a5,ffffffffc02037ae <pmm_init+0x7b8>
    return KADDR(page2pa(page));
ffffffffc0203500:	8c75                	and	s0,s0,a3
    return page2ppn(page) << PGSHIFT;
ffffffffc0203502:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0203504:	60f47463          	bgeu	s0,a5,ffffffffc0203b0c <pmm_init+0xb16>
ffffffffc0203508:	0009b403          	ld	s0,0(s3)
ffffffffc020350c:	9436                	add	s0,s0,a3
ffffffffc020350e:	100027f3          	csrr	a5,sstatus
ffffffffc0203512:	8b89                	andi	a5,a5,2
ffffffffc0203514:	1c079a63          	bnez	a5,ffffffffc02036e8 <pmm_init+0x6f2>
        pmm_manager->free_pages(base, n);
ffffffffc0203518:	000b3783          	ld	a5,0(s6)
ffffffffc020351c:	4585                	li	a1,1
ffffffffc020351e:	8552                	mv	a0,s4
ffffffffc0203520:	739c                	ld	a5,32(a5)
ffffffffc0203522:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0203524:	601c                	ld	a5,0(s0)
    if (PPN(pa) >= npage)
ffffffffc0203526:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc020352a:	078a                	slli	a5,a5,0x2
ffffffffc020352c:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc020352e:	28e7f063          	bgeu	a5,a4,ffffffffc02037ae <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0203532:	000bb503          	ld	a0,0(s7)
ffffffffc0203536:	fff80737          	lui	a4,0xfff80
ffffffffc020353a:	97ba                	add	a5,a5,a4
ffffffffc020353c:	079a                	slli	a5,a5,0x6
ffffffffc020353e:	953e                	add	a0,a0,a5
ffffffffc0203540:	100027f3          	csrr	a5,sstatus
ffffffffc0203544:	8b89                	andi	a5,a5,2
ffffffffc0203546:	1e079b63          	bnez	a5,ffffffffc020373c <pmm_init+0x746>
ffffffffc020354a:	000b3783          	ld	a5,0(s6)
ffffffffc020354e:	4585                	li	a1,1
ffffffffc0203550:	739c                	ld	a5,32(a5)
ffffffffc0203552:	9782                	jalr	a5
    return pa2page(PDE_ADDR(pde));
ffffffffc0203554:	000ab783          	ld	a5,0(s5)
    if (PPN(pa) >= npage)
ffffffffc0203558:	00093703          	ld	a4,0(s2)
    return pa2page(PDE_ADDR(pde));
ffffffffc020355c:	078a                	slli	a5,a5,0x2
ffffffffc020355e:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0203560:	24e7f763          	bgeu	a5,a4,ffffffffc02037ae <pmm_init+0x7b8>
    return &pages[PPN(pa) - nbase];
ffffffffc0203564:	000bb503          	ld	a0,0(s7)
ffffffffc0203568:	fff80737          	lui	a4,0xfff80
ffffffffc020356c:	97ba                	add	a5,a5,a4
ffffffffc020356e:	079a                	slli	a5,a5,0x6
ffffffffc0203570:	953e                	add	a0,a0,a5
ffffffffc0203572:	100027f3          	csrr	a5,sstatus
ffffffffc0203576:	8b89                	andi	a5,a5,2
ffffffffc0203578:	18079363          	bnez	a5,ffffffffc02036fe <pmm_init+0x708>
ffffffffc020357c:	000b3783          	ld	a5,0(s6)
ffffffffc0203580:	4585                	li	a1,1
ffffffffc0203582:	739c                	ld	a5,32(a5)
ffffffffc0203584:	9782                	jalr	a5
    free_page(p);
    free_page(pde2page(pd0[0]));
    free_page(pde2page(pd1[0]));
    boot_pgdir_va[0] = 0;
ffffffffc0203586:	609c                	ld	a5,0(s1)
ffffffffc0203588:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc020358c:	12000073          	sfence.vma
ffffffffc0203590:	100027f3          	csrr	a5,sstatus
ffffffffc0203594:	8b89                	andi	a5,a5,2
ffffffffc0203596:	18079963          	bnez	a5,ffffffffc0203728 <pmm_init+0x732>
        ret = pmm_manager->nr_free_pages();
ffffffffc020359a:	000b3783          	ld	a5,0(s6)
ffffffffc020359e:	779c                	ld	a5,40(a5)
ffffffffc02035a0:	9782                	jalr	a5
ffffffffc02035a2:	842a                	mv	s0,a0
    flush_tlb();

    assert(nr_free_store == nr_free_pages());
ffffffffc02035a4:	348c1363          	bne	s8,s0,ffffffffc02038ea <pmm_init+0x8f4>

    cprintf("check_boot_pgdir() succeeded!\n");
ffffffffc02035a8:	00004517          	auipc	a0,0x4
ffffffffc02035ac:	68050513          	addi	a0,a0,1664 # ffffffffc0207c28 <default_pmm_manager+0x6b0>
ffffffffc02035b0:	be5fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc02035b4:	7406                	ld	s0,96(sp)
ffffffffc02035b6:	70a6                	ld	ra,104(sp)
ffffffffc02035b8:	64e6                	ld	s1,88(sp)
ffffffffc02035ba:	6946                	ld	s2,80(sp)
ffffffffc02035bc:	69a6                	ld	s3,72(sp)
ffffffffc02035be:	6a06                	ld	s4,64(sp)
ffffffffc02035c0:	7ae2                	ld	s5,56(sp)
ffffffffc02035c2:	7b42                	ld	s6,48(sp)
ffffffffc02035c4:	7ba2                	ld	s7,40(sp)
ffffffffc02035c6:	7c02                	ld	s8,32(sp)
ffffffffc02035c8:	6ce2                	ld	s9,24(sp)
ffffffffc02035ca:	6165                	addi	sp,sp,112
    kmalloc_init();
ffffffffc02035cc:	d7bfe06f          	j	ffffffffc0202346 <kmalloc_init>
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc02035d0:	76fd                	lui	a3,0xfffff
ffffffffc02035d2:	000b6797          	auipc	a5,0xb6
ffffffffc02035d6:	c3178793          	addi	a5,a5,-975 # ffffffffc02b9203 <end+0xfff>
ffffffffc02035da:	8ff5                	and	a5,a5,a3
    npage = PPN(mem_end);
ffffffffc02035dc:	000b5917          	auipc	s2,0xb5
ffffffffc02035e0:	be490913          	addi	s2,s2,-1052 # ffffffffc02b81c0 <npage>
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc02035e4:	000b5b97          	auipc	s7,0xb5
ffffffffc02035e8:	be4b8b93          	addi	s7,s7,-1052 # ffffffffc02b81c8 <pages>
    npage = PPN(mem_end);
ffffffffc02035ec:	000886b7          	lui	a3,0x88
ffffffffc02035f0:	00d93023          	sd	a3,0(s2)
    pages = (struct Page *)ROUNDUP((uintptr_t)end, PGSIZE);
ffffffffc02035f4:	00fbb023          	sd	a5,0(s7)
    size_t nr_pages = npage - nbase;
ffffffffc02035f8:	68a1                	lui	a7,0x8
        mem_end = (KERNTOP - PHYSICAL_MEMORY_OFFSET);
ffffffffc02035fa:	84ba                	mv	s1,a4
ffffffffc02035fc:	b46d                	j	ffffffffc02030a6 <pmm_init+0xb0>
        intr_disable();
ffffffffc02035fe:	b76fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0203602:	000b3783          	ld	a5,0(s6)
ffffffffc0203606:	779c                	ld	a5,40(a5)
ffffffffc0203608:	9782                	jalr	a5
ffffffffc020360a:	842a                	mv	s0,a0
        intr_enable();
ffffffffc020360c:	b62fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203610:	beb1                	j	ffffffffc020316c <pmm_init+0x176>
    if (PPN(pa) >= npage)
ffffffffc0203612:	00093703          	ld	a4,0(s2)
ffffffffc0203616:	00c45793          	srli	a5,s0,0xc
ffffffffc020361a:	18e7fa63          	bgeu	a5,a4,ffffffffc02037ae <pmm_init+0x7b8>
    pmm_manager->init_memmap(base, n);
ffffffffc020361e:	000b3703          	ld	a4,0(s6)
    return &pages[PPN(pa) - nbase];
ffffffffc0203622:	000bb503          	ld	a0,0(s7)
ffffffffc0203626:	fff806b7          	lui	a3,0xfff80
ffffffffc020362a:	97b6                	add	a5,a5,a3
ffffffffc020362c:	6b18                	ld	a4,16(a4)
        init_memmap(pa2page(free_start), (free_end - free_start) / PGSIZE);
ffffffffc020362e:	408485b3          	sub	a1,s1,s0
ffffffffc0203632:	079a                	slli	a5,a5,0x6
    pmm_manager->init_memmap(base, n);
ffffffffc0203634:	81b1                	srli	a1,a1,0xc
ffffffffc0203636:	953e                	add	a0,a0,a5
ffffffffc0203638:	9702                	jalr	a4
}
ffffffffc020363a:	b4cd                	j	ffffffffc020311c <pmm_init+0x126>
        intr_disable();
ffffffffc020363c:	b38fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0203640:	000b3783          	ld	a5,0(s6)
ffffffffc0203644:	4505                	li	a0,1
ffffffffc0203646:	6f9c                	ld	a5,24(a5)
ffffffffc0203648:	9782                	jalr	a5
ffffffffc020364a:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc020364c:	b22fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203650:	beed                	j	ffffffffc020324a <pmm_init+0x254>
        intr_disable();
ffffffffc0203652:	b22fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0203656:	000b3783          	ld	a5,0(s6)
ffffffffc020365a:	4505                	li	a0,1
ffffffffc020365c:	6f9c                	ld	a5,24(a5)
ffffffffc020365e:	9782                	jalr	a5
ffffffffc0203660:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc0203662:	b0cfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203666:	b691                	j	ffffffffc02031aa <pmm_init+0x1b4>
ffffffffc0203668:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020366a:	b0afd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc020366e:	000b3783          	ld	a5,0(s6)
ffffffffc0203672:	6522                	ld	a0,8(sp)
ffffffffc0203674:	4585                	li	a1,1
ffffffffc0203676:	739c                	ld	a5,32(a5)
ffffffffc0203678:	9782                	jalr	a5
        intr_enable();
ffffffffc020367a:	af4fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
    boot_pgdir_va[0] = 0;
ffffffffc020367e:	609c                	ld	a5,0(s1)
ffffffffc0203680:	0007b023          	sd	zero,0(a5)
    asm volatile("sfence.vma");
ffffffffc0203684:	12000073          	sfence.vma
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203688:	100027f3          	csrr	a5,sstatus
ffffffffc020368c:	8b89                	andi	a5,a5,2
ffffffffc020368e:	d2078ce3          	beqz	a5,ffffffffc02033c6 <pmm_init+0x3d0>
        intr_disable();
ffffffffc0203692:	ae2fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc0203696:	000b3783          	ld	a5,0(s6)
ffffffffc020369a:	779c                	ld	a5,40(a5)
ffffffffc020369c:	9782                	jalr	a5
ffffffffc020369e:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc02036a0:	acefd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02036a4:	b335                	j	ffffffffc02033d0 <pmm_init+0x3da>
ffffffffc02036a6:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02036a8:	accfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02036ac:	000b3783          	ld	a5,0(s6)
ffffffffc02036b0:	6522                	ld	a0,8(sp)
ffffffffc02036b2:	4585                	li	a1,1
ffffffffc02036b4:	739c                	ld	a5,32(a5)
ffffffffc02036b6:	9782                	jalr	a5
        intr_enable();
ffffffffc02036b8:	ab6fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02036bc:	b1d1                	j	ffffffffc0203380 <pmm_init+0x38a>
        intr_disable();
ffffffffc02036be:	ab6fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc02036c2:	000b3783          	ld	a5,0(s6)
ffffffffc02036c6:	779c                	ld	a5,40(a5)
ffffffffc02036c8:	9782                	jalr	a5
ffffffffc02036ca:	8c2a                	mv	s8,a0
        intr_enable();
ffffffffc02036cc:	aa2fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02036d0:	b315                	j	ffffffffc02033f4 <pmm_init+0x3fe>
        intr_disable();
ffffffffc02036d2:	aa2fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc02036d6:	000b3783          	ld	a5,0(s6)
ffffffffc02036da:	4505                	li	a0,1
ffffffffc02036dc:	6f9c                	ld	a5,24(a5)
ffffffffc02036de:	9782                	jalr	a5
ffffffffc02036e0:	8a2a                	mv	s4,a0
        intr_enable();
ffffffffc02036e2:	a8cfd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02036e6:	bb95                	j	ffffffffc020345a <pmm_init+0x464>
        intr_disable();
ffffffffc02036e8:	a8cfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02036ec:	000b3783          	ld	a5,0(s6)
ffffffffc02036f0:	4585                	li	a1,1
ffffffffc02036f2:	8552                	mv	a0,s4
ffffffffc02036f4:	739c                	ld	a5,32(a5)
ffffffffc02036f6:	9782                	jalr	a5
        intr_enable();
ffffffffc02036f8:	a76fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02036fc:	b525                	j	ffffffffc0203524 <pmm_init+0x52e>
ffffffffc02036fe:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0203700:	a74fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0203704:	000b3783          	ld	a5,0(s6)
ffffffffc0203708:	6522                	ld	a0,8(sp)
ffffffffc020370a:	4585                	li	a1,1
ffffffffc020370c:	739c                	ld	a5,32(a5)
ffffffffc020370e:	9782                	jalr	a5
        intr_enable();
ffffffffc0203710:	a5efd0ef          	jal	ra,ffffffffc020096e <intr_enable>
    boot_pgdir_va[0] = 0;
ffffffffc0203714:	609c                	ld	a5,0(s1)
ffffffffc0203716:	0007b023          	sd	zero,0(a5)
ffffffffc020371a:	12000073          	sfence.vma
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020371e:	100027f3          	csrr	a5,sstatus
ffffffffc0203722:	8b89                	andi	a5,a5,2
ffffffffc0203724:	e6078be3          	beqz	a5,ffffffffc020359a <pmm_init+0x5a4>
        intr_disable();
ffffffffc0203728:	a4cfd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc020372c:	000b3783          	ld	a5,0(s6)
ffffffffc0203730:	779c                	ld	a5,40(a5)
ffffffffc0203732:	9782                	jalr	a5
ffffffffc0203734:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203736:	a38fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020373a:	b5ad                	j	ffffffffc02035a4 <pmm_init+0x5ae>
ffffffffc020373c:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc020373e:	a36fd0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc0203742:	000b3783          	ld	a5,0(s6)
ffffffffc0203746:	6522                	ld	a0,8(sp)
ffffffffc0203748:	4585                	li	a1,1
ffffffffc020374a:	739c                	ld	a5,32(a5)
ffffffffc020374c:	9782                	jalr	a5
        intr_enable();
ffffffffc020374e:	a20fd0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203752:	b509                	j	ffffffffc0203554 <pmm_init+0x55e>
        assert((ptep = get_pte(boot_pgdir_va, (uintptr_t)KADDR(i), 0)) != NULL);
ffffffffc0203754:	86a2                	mv	a3,s0
ffffffffc0203756:	00003617          	auipc	a2,0x3
ffffffffc020375a:	56a60613          	addi	a2,a2,1386 # ffffffffc0206cc0 <commands+0x808>
ffffffffc020375e:	25800593          	li	a1,600
ffffffffc0203762:	00004517          	auipc	a0,0x4
ffffffffc0203766:	ebe50513          	addi	a0,a0,-322 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc020376a:	ce5fc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc020376e:	00004697          	auipc	a3,0x4
ffffffffc0203772:	31a68693          	addi	a3,a3,794 # ffffffffc0207a88 <default_pmm_manager+0x510>
ffffffffc0203776:	00003617          	auipc	a2,0x3
ffffffffc020377a:	51a60613          	addi	a2,a2,1306 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020377e:	25800593          	li	a1,600
ffffffffc0203782:	00004517          	auipc	a0,0x4
ffffffffc0203786:	e9e50513          	addi	a0,a0,-354 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc020378a:	cc5fc0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(PTE_ADDR(*ptep) == i);
ffffffffc020378e:	00004697          	auipc	a3,0x4
ffffffffc0203792:	33a68693          	addi	a3,a3,826 # ffffffffc0207ac8 <default_pmm_manager+0x550>
ffffffffc0203796:	00003617          	auipc	a2,0x3
ffffffffc020379a:	4fa60613          	addi	a2,a2,1274 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020379e:	25900593          	li	a1,601
ffffffffc02037a2:	00004517          	auipc	a0,0x4
ffffffffc02037a6:	e7e50513          	addi	a0,a0,-386 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02037aa:	ca5fc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc02037ae:	d63fe0ef          	jal	ra,ffffffffc0202510 <pa2page.part.0>
    assert(strlen((const char *)0x100) == 0);
ffffffffc02037b2:	00004697          	auipc	a3,0x4
ffffffffc02037b6:	44e68693          	addi	a3,a3,1102 # ffffffffc0207c00 <default_pmm_manager+0x688>
ffffffffc02037ba:	00003617          	auipc	a2,0x3
ffffffffc02037be:	4d660613          	addi	a2,a2,1238 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02037c2:	26a00593          	li	a1,618
ffffffffc02037c6:	00004517          	auipc	a0,0x4
ffffffffc02037ca:	e5a50513          	addi	a0,a0,-422 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02037ce:	c81fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100, PTE_W | PTE_R) == 0);
ffffffffc02037d2:	00004697          	auipc	a3,0x4
ffffffffc02037d6:	32668693          	addi	a3,a3,806 # ffffffffc0207af8 <default_pmm_manager+0x580>
ffffffffc02037da:	00003617          	auipc	a2,0x3
ffffffffc02037de:	4b660613          	addi	a2,a2,1206 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02037e2:	26000593          	li	a1,608
ffffffffc02037e6:	00004517          	auipc	a0,0x4
ffffffffc02037ea:	e3a50513          	addi	a0,a0,-454 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02037ee:	c61fc0ef          	jal	ra,ffffffffc020044e <__panic>
    boot_pgdir_pa = PADDR(boot_pgdir_va);
ffffffffc02037f2:	00003617          	auipc	a2,0x3
ffffffffc02037f6:	42e60613          	addi	a2,a2,1070 # ffffffffc0206c20 <commands+0x768>
ffffffffc02037fa:	0de00593          	li	a1,222
ffffffffc02037fe:	00004517          	auipc	a0,0x4
ffffffffc0203802:	e2250513          	addi	a0,a0,-478 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203806:	c49fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(npage <= KERNTOP / PGSIZE);
ffffffffc020380a:	00004697          	auipc	a3,0x4
ffffffffc020380e:	f5668693          	addi	a3,a3,-170 # ffffffffc0207760 <default_pmm_manager+0x1e8>
ffffffffc0203812:	00003617          	auipc	a2,0x3
ffffffffc0203816:	47e60613          	addi	a2,a2,1150 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020381a:	21900593          	li	a1,537
ffffffffc020381e:	00004517          	auipc	a0,0x4
ffffffffc0203822:	e0250513          	addi	a0,a0,-510 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203826:	c29fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va != NULL && (uint32_t)PGOFF(boot_pgdir_va) == 0);
ffffffffc020382a:	00004697          	auipc	a3,0x4
ffffffffc020382e:	f5668693          	addi	a3,a3,-170 # ffffffffc0207780 <default_pmm_manager+0x208>
ffffffffc0203832:	00003617          	auipc	a2,0x3
ffffffffc0203836:	45e60613          	addi	a2,a2,1118 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020383a:	21a00593          	li	a1,538
ffffffffc020383e:	00004517          	auipc	a0,0x4
ffffffffc0203842:	de250513          	addi	a0,a0,-542 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203846:	c09fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 1);
ffffffffc020384a:	00004697          	auipc	a3,0x4
ffffffffc020384e:	2ee68693          	addi	a3,a3,750 # ffffffffc0207b38 <default_pmm_manager+0x5c0>
ffffffffc0203852:	00003617          	auipc	a2,0x3
ffffffffc0203856:	43e60613          	addi	a2,a2,1086 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020385a:	26100593          	li	a1,609
ffffffffc020385e:	00004517          	auipc	a0,0x4
ffffffffc0203862:	dc250513          	addi	a0,a0,-574 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203866:	be9fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p, 0x100 + PGSIZE, PTE_W | PTE_R) == 0);
ffffffffc020386a:	00004697          	auipc	a3,0x4
ffffffffc020386e:	2e668693          	addi	a3,a3,742 # ffffffffc0207b50 <default_pmm_manager+0x5d8>
ffffffffc0203872:	00003617          	auipc	a2,0x3
ffffffffc0203876:	41e60613          	addi	a2,a2,1054 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020387a:	26200593          	li	a1,610
ffffffffc020387e:	00004517          	auipc	a0,0x4
ffffffffc0203882:	da250513          	addi	a0,a0,-606 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203886:	bc9fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p) == 2);
ffffffffc020388a:	00004697          	auipc	a3,0x4
ffffffffc020388e:	30e68693          	addi	a3,a3,782 # ffffffffc0207b98 <default_pmm_manager+0x620>
ffffffffc0203892:	00003617          	auipc	a2,0x3
ffffffffc0203896:	3fe60613          	addi	a2,a2,1022 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020389a:	26300593          	li	a1,611
ffffffffc020389e:	00004517          	auipc	a0,0x4
ffffffffc02038a2:	d8250513          	addi	a0,a0,-638 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02038a6:	ba9fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(strcmp((void *)0x100, (void *)(0x100 + PGSIZE)) == 0);
ffffffffc02038aa:	00004697          	auipc	a3,0x4
ffffffffc02038ae:	31e68693          	addi	a3,a3,798 # ffffffffc0207bc8 <default_pmm_manager+0x650>
ffffffffc02038b2:	00003617          	auipc	a2,0x3
ffffffffc02038b6:	3de60613          	addi	a2,a2,990 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02038ba:	26700593          	li	a1,615
ffffffffc02038be:	00004517          	auipc	a0,0x4
ffffffffc02038c2:	d6250513          	addi	a0,a0,-670 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02038c6:	b89fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 0);
ffffffffc02038ca:	00004697          	auipc	a3,0x4
ffffffffc02038ce:	12e68693          	addi	a3,a3,302 # ffffffffc02079f8 <default_pmm_manager+0x480>
ffffffffc02038d2:	00003617          	auipc	a2,0x3
ffffffffc02038d6:	3be60613          	addi	a2,a2,958 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02038da:	23e00593          	li	a1,574
ffffffffc02038de:	00004517          	auipc	a0,0x4
ffffffffc02038e2:	d4250513          	addi	a0,a0,-702 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02038e6:	b69fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc02038ea:	00004697          	auipc	a3,0x4
ffffffffc02038ee:	15668693          	addi	a3,a3,342 # ffffffffc0207a40 <default_pmm_manager+0x4c8>
ffffffffc02038f2:	00003617          	auipc	a2,0x3
ffffffffc02038f6:	39e60613          	addi	a2,a2,926 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02038fa:	27300593          	li	a1,627
ffffffffc02038fe:	00004517          	auipc	a0,0x4
ffffffffc0203902:	d2250513          	addi	a0,a0,-734 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203906:	b49fc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: invalid physical memory info from DTB");
ffffffffc020390a:	00004617          	auipc	a2,0x4
ffffffffc020390e:	d8660613          	addi	a2,a2,-634 # ffffffffc0207690 <default_pmm_manager+0x118>
ffffffffc0203912:	06400593          	li	a1,100
ffffffffc0203916:	00004517          	auipc	a0,0x4
ffffffffc020391a:	d0a50513          	addi	a0,a0,-758 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc020391e:	b31fc0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("page_init: physical memory range is invalid");
ffffffffc0203922:	00004617          	auipc	a2,0x4
ffffffffc0203926:	da660613          	addi	a2,a2,-602 # ffffffffc02076c8 <default_pmm_manager+0x150>
ffffffffc020392a:	07200593          	li	a1,114
ffffffffc020392e:	00004517          	auipc	a0,0x4
ffffffffc0203932:	cf250513          	addi	a0,a0,-782 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203936:	b19fc0ef          	jal	ra,ffffffffc020044e <__panic>
    uintptr_t pages_pa = PADDR(pages);
ffffffffc020393a:	86a2                	mv	a3,s0
ffffffffc020393c:	00003617          	auipc	a2,0x3
ffffffffc0203940:	2e460613          	addi	a2,a2,740 # ffffffffc0206c20 <commands+0x768>
ffffffffc0203944:	08700593          	li	a1,135
ffffffffc0203948:	00004517          	auipc	a0,0x4
ffffffffc020394c:	cd850513          	addi	a0,a0,-808 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203950:	afffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((*ptep & PTE_U) == 0);
ffffffffc0203954:	00004697          	auipc	a3,0x4
ffffffffc0203958:	08c68693          	addi	a3,a3,140 # ffffffffc02079e0 <default_pmm_manager+0x468>
ffffffffc020395c:	00003617          	auipc	a2,0x3
ffffffffc0203960:	33460613          	addi	a2,a2,820 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203964:	23700593          	li	a1,567
ffffffffc0203968:	00004517          	auipc	a0,0x4
ffffffffc020396c:	cb850513          	addi	a0,a0,-840 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203970:	adffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 1);
ffffffffc0203974:	00004697          	auipc	a3,0x4
ffffffffc0203978:	ef468693          	addi	a3,a3,-268 # ffffffffc0207868 <default_pmm_manager+0x2f0>
ffffffffc020397c:	00003617          	auipc	a2,0x3
ffffffffc0203980:	31460613          	addi	a2,a2,788 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203984:	23a00593          	li	a1,570
ffffffffc0203988:	00004517          	auipc	a0,0x4
ffffffffc020398c:	c9850513          	addi	a0,a0,-872 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203990:	abffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0203994:	00004697          	auipc	a3,0x4
ffffffffc0203998:	03468693          	addi	a3,a3,52 # ffffffffc02079c8 <default_pmm_manager+0x450>
ffffffffc020399c:	00003617          	auipc	a2,0x3
ffffffffc02039a0:	2f460613          	addi	a2,a2,756 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02039a4:	23b00593          	li	a1,571
ffffffffc02039a8:	00004517          	auipc	a0,0x4
ffffffffc02039ac:	c7850513          	addi	a0,a0,-904 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02039b0:	a9ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] == 0);
ffffffffc02039b4:	00004697          	auipc	a3,0x4
ffffffffc02039b8:	12c68693          	addi	a3,a3,300 # ffffffffc0207ae0 <default_pmm_manager+0x568>
ffffffffc02039bc:	00003617          	auipc	a2,0x3
ffffffffc02039c0:	2d460613          	addi	a2,a2,724 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02039c4:	25c00593          	li	a1,604
ffffffffc02039c8:	00004517          	auipc	a0,0x4
ffffffffc02039cc:	c5850513          	addi	a0,a0,-936 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02039d0:	a7ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(boot_pgdir_va[0]));
ffffffffc02039d4:	00003617          	auipc	a2,0x3
ffffffffc02039d8:	2ec60613          	addi	a2,a2,748 # ffffffffc0206cc0 <commands+0x808>
ffffffffc02039dc:	22600593          	li	a1,550
ffffffffc02039e0:	00004517          	auipc	a0,0x4
ffffffffc02039e4:	c4050513          	addi	a0,a0,-960 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc02039e8:	a67fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc02039ec:	00004697          	auipc	a3,0x4
ffffffffc02039f0:	e6468693          	addi	a3,a3,-412 # ffffffffc0207850 <default_pmm_manager+0x2d8>
ffffffffc02039f4:	00003617          	auipc	a2,0x3
ffffffffc02039f8:	29c60613          	addi	a2,a2,668 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02039fc:	22300593          	li	a1,547
ffffffffc0203a00:	00004517          	auipc	a0,0x4
ffffffffc0203a04:	c2050513          	addi	a0,a0,-992 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203a08:	a47fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(nr_free_store == nr_free_pages());
ffffffffc0203a0c:	00004697          	auipc	a3,0x4
ffffffffc0203a10:	03468693          	addi	a3,a3,52 # ffffffffc0207a40 <default_pmm_manager+0x4c8>
ffffffffc0203a14:	00003617          	auipc	a2,0x3
ffffffffc0203a18:	27c60613          	addi	a2,a2,636 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203a1c:	24900593          	li	a1,585
ffffffffc0203a20:	00004517          	auipc	a0,0x4
ffffffffc0203a24:	c0050513          	addi	a0,a0,-1024 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203a28:	a27fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, PGSIZE, 0) == 0);
ffffffffc0203a2c:	00004697          	auipc	a3,0x4
ffffffffc0203a30:	f5468693          	addi	a3,a3,-172 # ffffffffc0207980 <default_pmm_manager+0x408>
ffffffffc0203a34:	00003617          	auipc	a2,0x3
ffffffffc0203a38:	25c60613          	addi	a2,a2,604 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203a3c:	23200593          	li	a1,562
ffffffffc0203a40:	00004517          	auipc	a0,0x4
ffffffffc0203a44:	be050513          	addi	a0,a0,-1056 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203a48:	a07fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p1) == 2);
ffffffffc0203a4c:	00004697          	auipc	a3,0x4
ffffffffc0203a50:	f6468693          	addi	a3,a3,-156 # ffffffffc02079b0 <default_pmm_manager+0x438>
ffffffffc0203a54:	00003617          	auipc	a2,0x3
ffffffffc0203a58:	23c60613          	addi	a2,a2,572 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203a5c:	23300593          	li	a1,563
ffffffffc0203a60:	00004517          	auipc	a0,0x4
ffffffffc0203a64:	bc050513          	addi	a0,a0,-1088 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203a68:	9e7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0203a6c:	00004697          	auipc	a3,0x4
ffffffffc0203a70:	f5c68693          	addi	a3,a3,-164 # ffffffffc02079c8 <default_pmm_manager+0x450>
ffffffffc0203a74:	00003617          	auipc	a2,0x3
ffffffffc0203a78:	21c60613          	addi	a2,a2,540 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203a7c:	23400593          	li	a1,564
ffffffffc0203a80:	00004517          	auipc	a0,0x4
ffffffffc0203a84:	ba050513          	addi	a0,a0,-1120 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203a88:	9c7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0203a8c:	00004697          	auipc	a3,0x4
ffffffffc0203a90:	e6468693          	addi	a3,a3,-412 # ffffffffc02078f0 <default_pmm_manager+0x378>
ffffffffc0203a94:	00003617          	auipc	a2,0x3
ffffffffc0203a98:	1fc60613          	addi	a2,a2,508 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203a9c:	23500593          	li	a1,565
ffffffffc0203aa0:	00004517          	auipc	a0,0x4
ffffffffc0203aa4:	b8050513          	addi	a0,a0,-1152 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203aa8:	9a7fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(pte2page(*ptep) == p1);
ffffffffc0203aac:	00004697          	auipc	a3,0x4
ffffffffc0203ab0:	da468693          	addi	a3,a3,-604 # ffffffffc0207850 <default_pmm_manager+0x2d8>
ffffffffc0203ab4:	00003617          	auipc	a2,0x3
ffffffffc0203ab8:	1dc60613          	addi	a2,a2,476 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203abc:	23600593          	li	a1,566
ffffffffc0203ac0:	00004517          	auipc	a0,0x4
ffffffffc0203ac4:	b6050513          	addi	a0,a0,-1184 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203ac8:	987fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 0);
ffffffffc0203acc:	00004697          	auipc	a3,0x4
ffffffffc0203ad0:	efc68693          	addi	a3,a3,-260 # ffffffffc02079c8 <default_pmm_manager+0x450>
ffffffffc0203ad4:	00003617          	auipc	a2,0x3
ffffffffc0203ad8:	1bc60613          	addi	a2,a2,444 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203adc:	23f00593          	li	a1,575
ffffffffc0203ae0:	00004517          	auipc	a0,0x4
ffffffffc0203ae4:	b4050513          	addi	a0,a0,-1216 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203ae8:	967fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(pde2page(boot_pgdir_va[0])) == 1);
ffffffffc0203aec:	00004697          	auipc	a3,0x4
ffffffffc0203af0:	f2468693          	addi	a3,a3,-220 # ffffffffc0207a10 <default_pmm_manager+0x498>
ffffffffc0203af4:	00003617          	auipc	a2,0x3
ffffffffc0203af8:	19c60613          	addi	a2,a2,412 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203afc:	24100593          	li	a1,577
ffffffffc0203b00:	00004517          	auipc	a0,0x4
ffffffffc0203b04:	b2050513          	addi	a0,a0,-1248 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203b08:	947fc0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc0203b0c:	00003617          	auipc	a2,0x3
ffffffffc0203b10:	1b460613          	addi	a2,a2,436 # ffffffffc0206cc0 <commands+0x808>
ffffffffc0203b14:	07100593          	li	a1,113
ffffffffc0203b18:	00003517          	auipc	a0,0x3
ffffffffc0203b1c:	0f850513          	addi	a0,a0,248 # ffffffffc0206c10 <commands+0x758>
ffffffffc0203b20:	92ffc0ef          	jal	ra,ffffffffc020044e <__panic>
    ptep = (pte_t *)KADDR(PDE_ADDR(ptep[0])) + 1;
ffffffffc0203b24:	86d6                	mv	a3,s5
ffffffffc0203b26:	00003617          	auipc	a2,0x3
ffffffffc0203b2a:	19a60613          	addi	a2,a2,410 # ffffffffc0206cc0 <commands+0x808>
ffffffffc0203b2e:	22700593          	li	a1,551
ffffffffc0203b32:	00004517          	auipc	a0,0x4
ffffffffc0203b36:	aee50513          	addi	a0,a0,-1298 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203b3a:	915fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_pte(boot_pgdir_va, PGSIZE, 0) == ptep);
ffffffffc0203b3e:	00004697          	auipc	a3,0x4
ffffffffc0203b42:	d4268693          	addi	a3,a3,-702 # ffffffffc0207880 <default_pmm_manager+0x308>
ffffffffc0203b46:	00003617          	auipc	a2,0x3
ffffffffc0203b4a:	14a60613          	addi	a2,a2,330 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203b4e:	22800593          	li	a1,552
ffffffffc0203b52:	00004517          	auipc	a0,0x4
ffffffffc0203b56:	ace50513          	addi	a0,a0,-1330 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203b5a:	8f5fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p2, PGSIZE, PTE_U | PTE_W) == 0);
ffffffffc0203b5e:	00004697          	auipc	a3,0x4
ffffffffc0203b62:	d5268693          	addi	a3,a3,-686 # ffffffffc02078b0 <default_pmm_manager+0x338>
ffffffffc0203b66:	00003617          	auipc	a2,0x3
ffffffffc0203b6a:	12a60613          	addi	a2,a2,298 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203b6e:	22b00593          	li	a1,555
ffffffffc0203b72:	00004517          	auipc	a0,0x4
ffffffffc0203b76:	aae50513          	addi	a0,a0,-1362 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203b7a:	8d5fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, PGSIZE, 0)) != NULL);
ffffffffc0203b7e:	00004697          	auipc	a3,0x4
ffffffffc0203b82:	d7268693          	addi	a3,a3,-654 # ffffffffc02078f0 <default_pmm_manager+0x378>
ffffffffc0203b86:	00003617          	auipc	a2,0x3
ffffffffc0203b8a:	10a60613          	addi	a2,a2,266 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203b8e:	22c00593          	li	a1,556
ffffffffc0203b92:	00004517          	auipc	a0,0x4
ffffffffc0203b96:	a8e50513          	addi	a0,a0,-1394 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203b9a:	8b5fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_U);
ffffffffc0203b9e:	00004697          	auipc	a3,0x4
ffffffffc0203ba2:	d8a68693          	addi	a3,a3,-630 # ffffffffc0207928 <default_pmm_manager+0x3b0>
ffffffffc0203ba6:	00003617          	auipc	a2,0x3
ffffffffc0203baa:	0ea60613          	addi	a2,a2,234 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203bae:	22d00593          	li	a1,557
ffffffffc0203bb2:	00004517          	auipc	a0,0x4
ffffffffc0203bb6:	a6e50513          	addi	a0,a0,-1426 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203bba:	895fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(*ptep & PTE_W);
ffffffffc0203bbe:	00004697          	auipc	a3,0x4
ffffffffc0203bc2:	d7a68693          	addi	a3,a3,-646 # ffffffffc0207938 <default_pmm_manager+0x3c0>
ffffffffc0203bc6:	00003617          	auipc	a2,0x3
ffffffffc0203bca:	0ca60613          	addi	a2,a2,202 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203bce:	22e00593          	li	a1,558
ffffffffc0203bd2:	00004517          	auipc	a0,0x4
ffffffffc0203bd6:	a4e50513          	addi	a0,a0,-1458 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203bda:	875fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(boot_pgdir_va[0] & PTE_U);
ffffffffc0203bde:	00004697          	auipc	a3,0x4
ffffffffc0203be2:	d6a68693          	addi	a3,a3,-662 # ffffffffc0207948 <default_pmm_manager+0x3d0>
ffffffffc0203be6:	00003617          	auipc	a2,0x3
ffffffffc0203bea:	0aa60613          	addi	a2,a2,170 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203bee:	22f00593          	li	a1,559
ffffffffc0203bf2:	00004517          	auipc	a0,0x4
ffffffffc0203bf6:	a2e50513          	addi	a0,a0,-1490 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203bfa:	855fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_ref(p2) == 1);
ffffffffc0203bfe:	00004697          	auipc	a3,0x4
ffffffffc0203c02:	d6a68693          	addi	a3,a3,-662 # ffffffffc0207968 <default_pmm_manager+0x3f0>
ffffffffc0203c06:	00003617          	auipc	a2,0x3
ffffffffc0203c0a:	08a60613          	addi	a2,a2,138 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203c0e:	23000593          	li	a1,560
ffffffffc0203c12:	00004517          	auipc	a0,0x4
ffffffffc0203c16:	a0e50513          	addi	a0,a0,-1522 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203c1a:	835fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(get_page(boot_pgdir_va, 0x0, NULL) == NULL);
ffffffffc0203c1e:	00004697          	auipc	a3,0x4
ffffffffc0203c22:	ba268693          	addi	a3,a3,-1118 # ffffffffc02077c0 <default_pmm_manager+0x248>
ffffffffc0203c26:	00003617          	auipc	a2,0x3
ffffffffc0203c2a:	06a60613          	addi	a2,a2,106 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203c2e:	21b00593          	li	a1,539
ffffffffc0203c32:	00004517          	auipc	a0,0x4
ffffffffc0203c36:	9ee50513          	addi	a0,a0,-1554 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203c3a:	815fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(page_insert(boot_pgdir_va, p1, 0x0, 0) == 0);
ffffffffc0203c3e:	00004697          	auipc	a3,0x4
ffffffffc0203c42:	bb268693          	addi	a3,a3,-1102 # ffffffffc02077f0 <default_pmm_manager+0x278>
ffffffffc0203c46:	00003617          	auipc	a2,0x3
ffffffffc0203c4a:	04a60613          	addi	a2,a2,74 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203c4e:	21f00593          	li	a1,543
ffffffffc0203c52:	00004517          	auipc	a0,0x4
ffffffffc0203c56:	9ce50513          	addi	a0,a0,-1586 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203c5a:	ff4fc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert((ptep = get_pte(boot_pgdir_va, 0x0, 0)) != NULL);
ffffffffc0203c5e:	00004697          	auipc	a3,0x4
ffffffffc0203c62:	bc268693          	addi	a3,a3,-1086 # ffffffffc0207820 <default_pmm_manager+0x2a8>
ffffffffc0203c66:	00003617          	auipc	a2,0x3
ffffffffc0203c6a:	02a60613          	addi	a2,a2,42 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203c6e:	22200593          	li	a1,546
ffffffffc0203c72:	00004517          	auipc	a0,0x4
ffffffffc0203c76:	9ae50513          	addi	a0,a0,-1618 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203c7a:	fd4fc0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0203c7e:	8affe0ef          	jal	ra,ffffffffc020252c <pte2page.part.0>
    assert(page_ref(p1) == 1);
ffffffffc0203c82:	00004697          	auipc	a3,0x4
ffffffffc0203c86:	be668693          	addi	a3,a3,-1050 # ffffffffc0207868 <default_pmm_manager+0x2f0>
ffffffffc0203c8a:	00003617          	auipc	a2,0x3
ffffffffc0203c8e:	00660613          	addi	a2,a2,6 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203c92:	22400593          	li	a1,548
ffffffffc0203c96:	00004517          	auipc	a0,0x4
ffffffffc0203c9a:	98a50513          	addi	a0,a0,-1654 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203c9e:	fb0fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203ca2 <pgdir_alloc_page>:
{
ffffffffc0203ca2:	7179                	addi	sp,sp,-48
ffffffffc0203ca4:	ec26                	sd	s1,24(sp)
ffffffffc0203ca6:	e84a                	sd	s2,16(sp)
ffffffffc0203ca8:	e052                	sd	s4,0(sp)
ffffffffc0203caa:	f406                	sd	ra,40(sp)
ffffffffc0203cac:	f022                	sd	s0,32(sp)
ffffffffc0203cae:	e44e                	sd	s3,8(sp)
ffffffffc0203cb0:	8a2a                	mv	s4,a0
ffffffffc0203cb2:	84ae                	mv	s1,a1
ffffffffc0203cb4:	8932                	mv	s2,a2
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203cb6:	100027f3          	csrr	a5,sstatus
ffffffffc0203cba:	8b89                	andi	a5,a5,2
        page = pmm_manager->alloc_pages(n);
ffffffffc0203cbc:	000b4997          	auipc	s3,0xb4
ffffffffc0203cc0:	51498993          	addi	s3,s3,1300 # ffffffffc02b81d0 <pmm_manager>
ffffffffc0203cc4:	ef8d                	bnez	a5,ffffffffc0203cfe <pgdir_alloc_page+0x5c>
ffffffffc0203cc6:	0009b783          	ld	a5,0(s3)
ffffffffc0203cca:	4505                	li	a0,1
ffffffffc0203ccc:	6f9c                	ld	a5,24(a5)
ffffffffc0203cce:	9782                	jalr	a5
ffffffffc0203cd0:	842a                	mv	s0,a0
    if (page != NULL)
ffffffffc0203cd2:	cc09                	beqz	s0,ffffffffc0203cec <pgdir_alloc_page+0x4a>
        if (page_insert(pgdir, page, la, perm) != 0)
ffffffffc0203cd4:	86ca                	mv	a3,s2
ffffffffc0203cd6:	8626                	mv	a2,s1
ffffffffc0203cd8:	85a2                	mv	a1,s0
ffffffffc0203cda:	8552                	mv	a0,s4
ffffffffc0203cdc:	f79fe0ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc0203ce0:	e915                	bnez	a0,ffffffffc0203d14 <pgdir_alloc_page+0x72>
        assert(page_ref(page) == 1);
ffffffffc0203ce2:	4018                	lw	a4,0(s0)
        page->pra_vaddr = la;
ffffffffc0203ce4:	fc04                	sd	s1,56(s0)
        assert(page_ref(page) == 1);
ffffffffc0203ce6:	4785                	li	a5,1
ffffffffc0203ce8:	04f71e63          	bne	a4,a5,ffffffffc0203d44 <pgdir_alloc_page+0xa2>
}
ffffffffc0203cec:	70a2                	ld	ra,40(sp)
ffffffffc0203cee:	8522                	mv	a0,s0
ffffffffc0203cf0:	7402                	ld	s0,32(sp)
ffffffffc0203cf2:	64e2                	ld	s1,24(sp)
ffffffffc0203cf4:	6942                	ld	s2,16(sp)
ffffffffc0203cf6:	69a2                	ld	s3,8(sp)
ffffffffc0203cf8:	6a02                	ld	s4,0(sp)
ffffffffc0203cfa:	6145                	addi	sp,sp,48
ffffffffc0203cfc:	8082                	ret
        intr_disable();
ffffffffc0203cfe:	c77fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc0203d02:	0009b783          	ld	a5,0(s3)
ffffffffc0203d06:	4505                	li	a0,1
ffffffffc0203d08:	6f9c                	ld	a5,24(a5)
ffffffffc0203d0a:	9782                	jalr	a5
ffffffffc0203d0c:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0203d0e:	c61fc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203d12:	b7c1                	j	ffffffffc0203cd2 <pgdir_alloc_page+0x30>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0203d14:	100027f3          	csrr	a5,sstatus
ffffffffc0203d18:	8b89                	andi	a5,a5,2
ffffffffc0203d1a:	eb89                	bnez	a5,ffffffffc0203d2c <pgdir_alloc_page+0x8a>
        pmm_manager->free_pages(base, n);
ffffffffc0203d1c:	0009b783          	ld	a5,0(s3)
ffffffffc0203d20:	8522                	mv	a0,s0
ffffffffc0203d22:	4585                	li	a1,1
ffffffffc0203d24:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc0203d26:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc0203d28:	9782                	jalr	a5
    if (flag)
ffffffffc0203d2a:	b7c9                	j	ffffffffc0203cec <pgdir_alloc_page+0x4a>
        intr_disable();
ffffffffc0203d2c:	c49fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
ffffffffc0203d30:	0009b783          	ld	a5,0(s3)
ffffffffc0203d34:	8522                	mv	a0,s0
ffffffffc0203d36:	4585                	li	a1,1
ffffffffc0203d38:	739c                	ld	a5,32(a5)
            return NULL;
ffffffffc0203d3a:	4401                	li	s0,0
        pmm_manager->free_pages(base, n);
ffffffffc0203d3c:	9782                	jalr	a5
        intr_enable();
ffffffffc0203d3e:	c31fc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0203d42:	b76d                	j	ffffffffc0203cec <pgdir_alloc_page+0x4a>
        assert(page_ref(page) == 1);
ffffffffc0203d44:	00004697          	auipc	a3,0x4
ffffffffc0203d48:	f0468693          	addi	a3,a3,-252 # ffffffffc0207c48 <default_pmm_manager+0x6d0>
ffffffffc0203d4c:	00003617          	auipc	a2,0x3
ffffffffc0203d50:	f4460613          	addi	a2,a2,-188 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203d54:	20000593          	li	a1,512
ffffffffc0203d58:	00004517          	auipc	a0,0x4
ffffffffc0203d5c:	8c850513          	addi	a0,a0,-1848 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203d60:	eeefc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203d64 <print_pgdir>:
    return 0;
}

// print_pgdir - 打印当前地址空间的有效映射区间与权限。
void print_pgdir(void)
{
ffffffffc0203d64:	711d                	addi	sp,sp,-96
    cprintf("-------------------- BEGIN --------------------\n");
ffffffffc0203d66:	00004517          	auipc	a0,0x4
ffffffffc0203d6a:	efa50513          	addi	a0,a0,-262 # ffffffffc0207c60 <default_pmm_manager+0x6e8>
{
ffffffffc0203d6e:	f852                	sd	s4,48(sp)
ffffffffc0203d70:	ec86                	sd	ra,88(sp)
ffffffffc0203d72:	e8a2                	sd	s0,80(sp)
ffffffffc0203d74:	e4a6                	sd	s1,72(sp)
ffffffffc0203d76:	e0ca                	sd	s2,64(sp)
ffffffffc0203d78:	fc4e                	sd	s3,56(sp)
ffffffffc0203d7a:	f456                	sd	s5,40(sp)
ffffffffc0203d7c:	f05a                	sd	s6,32(sp)
ffffffffc0203d7e:	ec5e                	sd	s7,24(sp)
ffffffffc0203d80:	e862                	sd	s8,16(sp)
ffffffffc0203d82:	e466                	sd	s9,8(sp)
ffffffffc0203d84:	e06a                	sd	s10,0(sp)
    cprintf("-------------------- BEGIN --------------------\n");
ffffffffc0203d86:	c0efc0ef          	jal	ra,ffffffffc0200194 <cprintf>

    pde_t *pgdir = boot_pgdir_va;
    if (current != NULL && current->mm != NULL)
ffffffffc0203d8a:	000b4797          	auipc	a5,0xb4
ffffffffc0203d8e:	45e7b783          	ld	a5,1118(a5) # ffffffffc02b81e8 <current>
    pde_t *pgdir = boot_pgdir_va;
ffffffffc0203d92:	000b4a17          	auipc	s4,0xb4
ffffffffc0203d96:	426a3a03          	ld	s4,1062(s4) # ffffffffc02b81b8 <boot_pgdir_va>
    if (current != NULL && current->mm != NULL)
ffffffffc0203d9a:	c789                	beqz	a5,ffffffffc0203da4 <print_pgdir+0x40>
ffffffffc0203d9c:	779c                	ld	a5,40(a5)
ffffffffc0203d9e:	c399                	beqz	a5,ffffffffc0203da4 <print_pgdir+0x40>
    {
        pgdir = current->mm->pgdir;
ffffffffc0203da0:	0187ba03          	ld	s4,24(a5)
    }

    size_t left, right;
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc0203da4:	20100b13          	li	s6,513
{
ffffffffc0203da8:	400009b7          	lui	s3,0x40000
    {
        if (!(pgdir[i] & PTE_V))
        {
            continue;
        }
        uintptr_t base = (uintptr_t)i << PDX1SHIFT;
ffffffffc0203dac:	c0000bb7          	lui	s7,0xc0000
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc0203db0:	0b7a                	slli	s6,s6,0x1e
{
ffffffffc0203db2:	19fd                	addi	s3,s3,-1
        uintptr_t base = (uintptr_t)i << PDX1SHIFT;
ffffffffc0203db4:	0b85                	addi	s7,s7,1
        while (start < right && (table[start] & PTE_USER) == perm)
ffffffffc0203db6:	20000913          	li	s2,512
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc0203dba:	1b7d                	addi	s6,s6,-1
ffffffffc0203dbc:	a08d                	j	ffffffffc0203e1e <print_pgdir+0xba>
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc0203dbe:	0107f713          	andi	a4,a5,16
ffffffffc0203dc2:	07500693          	li	a3,117
        if (!PTE_TABLE(pgdir[i]))
        {
            // 一级页表项直接作为 1GB 大页使用。
            cprintf("  PDE %p-%p %s\n", base, base + PDSIZE - 1,
                    perm2str(pgdir[i] & PTE_USER));
ffffffffc0203dc6:	2781                	sext.w	a5,a5
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc0203dc8:	e319                	bnez	a4,ffffffffc0203dce <print_pgdir+0x6a>
ffffffffc0203dca:	02d00693          	li	a3,45
ffffffffc0203dce:	000b4717          	auipc	a4,0xb4
ffffffffc0203dd2:	40a70713          	addi	a4,a4,1034 # ffffffffc02b81d8 <str.0>
ffffffffc0203dd6:	00d70023          	sb	a3,0(a4)
    str[1] = 'r';
ffffffffc0203dda:	07200693          	li	a3,114
ffffffffc0203dde:	00d700a3          	sb	a3,1(a4)
    str[2] = (perm & PTE_W) ? 'w' : '-';
ffffffffc0203de2:	8b91                	andi	a5,a5,4
ffffffffc0203de4:	07700813          	li	a6,119
ffffffffc0203de8:	e399                	bnez	a5,ffffffffc0203dee <print_pgdir+0x8a>
ffffffffc0203dea:	02d00813          	li	a6,45
            cprintf("  PDE %p-%p %s\n", base, base + PDSIZE - 1,
ffffffffc0203dee:	000b4697          	auipc	a3,0xb4
ffffffffc0203df2:	3ea68693          	addi	a3,a3,1002 # ffffffffc02b81d8 <str.0>
ffffffffc0203df6:	864e                	mv	a2,s3
ffffffffc0203df8:	85e6                	mv	a1,s9
ffffffffc0203dfa:	00004517          	auipc	a0,0x4
ffffffffc0203dfe:	e9e50513          	addi	a0,a0,-354 # ffffffffc0207c98 <default_pmm_manager+0x720>
    str[2] = (perm & PTE_W) ? 'w' : '-';
ffffffffc0203e02:	01070123          	sb	a6,2(a4)
    str[3] = '\0';
ffffffffc0203e06:	000b4797          	auipc	a5,0xb4
ffffffffc0203e0a:	3c078aa3          	sb	zero,981(a5) # ffffffffc02b81db <str.0+0x3>
            cprintf("  PDE %p-%p %s\n", base, base + PDSIZE - 1,
ffffffffc0203e0e:	b86fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc0203e12:	400007b7          	lui	a5,0x40000
ffffffffc0203e16:	99be                	add	s3,s3,a5
ffffffffc0203e18:	0a21                	addi	s4,s4,8
ffffffffc0203e1a:	0f698463          	beq	s3,s6,ffffffffc0203f02 <print_pgdir+0x19e>
        if (!(pgdir[i] & PTE_V))
ffffffffc0203e1e:	000a3783          	ld	a5,0(s4)
ffffffffc0203e22:	0017f713          	andi	a4,a5,1
ffffffffc0203e26:	d775                	beqz	a4,ffffffffc0203e12 <print_pgdir+0xae>
        if (!PTE_TABLE(pgdir[i]))
ffffffffc0203e28:	00f7f713          	andi	a4,a5,15
ffffffffc0203e2c:	4685                	li	a3,1
        uintptr_t base = (uintptr_t)i << PDX1SHIFT;
ffffffffc0203e2e:	01798cb3          	add	s9,s3,s7
        if (!PTE_TABLE(pgdir[i]))
ffffffffc0203e32:	f8d716e3          	bne	a4,a3,ffffffffc0203dbe <print_pgdir+0x5a>
            continue;
        }
        pte_t *pt = (pte_t *)KADDR(PDE_ADDR(pgdir[i]));
ffffffffc0203e36:	078a                	slli	a5,a5,0x2
ffffffffc0203e38:	76fd                	lui	a3,0xfffff
ffffffffc0203e3a:	8efd                	and	a3,a3,a5
ffffffffc0203e3c:	00c6d793          	srli	a5,a3,0xc
ffffffffc0203e40:	000b4717          	auipc	a4,0xb4
ffffffffc0203e44:	38073703          	ld	a4,896(a4) # ffffffffc02b81c0 <npage>
ffffffffc0203e48:	0ee7f063          	bgeu	a5,a4,ffffffffc0203f28 <print_pgdir+0x1c4>
ffffffffc0203e4c:	000b4497          	auipc	s1,0xb4
ffffffffc0203e50:	3944b483          	ld	s1,916(s1) # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0203e54:	94b6                	add	s1,s1,a3
        size_t j = 0;
ffffffffc0203e56:	4401                	li	s0,0
    while (start < right && !(table[start] & PTE_V))
ffffffffc0203e58:	1ff00c13          	li	s8,511
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc0203e5c:	000b4d17          	auipc	s10,0xb4
ffffffffc0203e60:	37cd0d13          	addi	s10,s10,892 # ffffffffc02b81d8 <str.0>
    str[1] = 'r';
ffffffffc0203e64:	07200a93          	li	s5,114
    while (start < right && !(table[start] & PTE_V))
ffffffffc0203e68:	00341793          	slli	a5,s0,0x3
ffffffffc0203e6c:	97a6                	add	a5,a5,s1
ffffffffc0203e6e:	a021                	j	ffffffffc0203e76 <print_pgdir+0x112>
ffffffffc0203e70:	07a1                	addi	a5,a5,8
ffffffffc0203e72:	fa8c60e3          	bltu	s8,s0,ffffffffc0203e12 <print_pgdir+0xae>
ffffffffc0203e76:	6398                	ld	a4,0(a5)
ffffffffc0203e78:	85a2                	mv	a1,s0
        start++;
ffffffffc0203e7a:	0405                	addi	s0,s0,1
    while (start < right && !(table[start] & PTE_V))
ffffffffc0203e7c:	00177613          	andi	a2,a4,1
ffffffffc0203e80:	da65                	beqz	a2,ffffffffc0203e70 <print_pgdir+0x10c>
        int perm = (table[start++] & PTE_USER);
ffffffffc0203e82:	0007051b          	sext.w	a0,a4
ffffffffc0203e86:	8b7d                	andi	a4,a4,31
        while (start < right && (table[start] & PTE_USER) == perm)
ffffffffc0203e88:	008c6e63          	bltu	s8,s0,ffffffffc0203ea4 <print_pgdir+0x140>
ffffffffc0203e8c:	00341693          	slli	a3,s0,0x3
ffffffffc0203e90:	96a6                	add	a3,a3,s1
ffffffffc0203e92:	a029                	j	ffffffffc0203e9c <print_pgdir+0x138>
            start++;
ffffffffc0203e94:	0405                	addi	s0,s0,1
        while (start < right && (table[start] & PTE_USER) == perm)
ffffffffc0203e96:	06a1                	addi	a3,a3,8
ffffffffc0203e98:	01240663          	beq	s0,s2,ffffffffc0203ea4 <print_pgdir+0x140>
ffffffffc0203e9c:	629c                	ld	a5,0(a3)
ffffffffc0203e9e:	8bfd                	andi	a5,a5,31
ffffffffc0203ea0:	fee78ae3          	beq	a5,a4,ffffffffc0203e94 <print_pgdir+0x130>
        while (j < NPTEENTRY)
        {
            int perm = get_pgtable_items(0, NPTEENTRY, j, pt, &left, &right);
            if (perm == 0)
ffffffffc0203ea4:	d73d                	beqz	a4,ffffffffc0203e12 <print_pgdir+0xae>
            {
                break;
            }
            uintptr_t start = base | (left << PTXSHIFT);
            uintptr_t end = base | (right << PTXSHIFT);
ffffffffc0203ea6:	00c41613          	slli	a2,s0,0xc
            uintptr_t start = base | (left << PTXSHIFT);
ffffffffc0203eaa:	05b2                	slli	a1,a1,0xc
            uintptr_t end = base | (right << PTXSHIFT);
ffffffffc0203eac:	01966633          	or	a2,a2,s9
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc0203eb0:	01057793          	andi	a5,a0,16
            uintptr_t start = base | (left << PTXSHIFT);
ffffffffc0203eb4:	0195e5b3          	or	a1,a1,s9
            cprintf("  PTE %p-%p %s\n", start, end - 1, perm2str(perm));
ffffffffc0203eb8:	167d                	addi	a2,a2,-1
    str[0] = (perm & PTE_U) ? 'u' : '-';
ffffffffc0203eba:	07500713          	li	a4,117
ffffffffc0203ebe:	e399                	bnez	a5,ffffffffc0203ec4 <print_pgdir+0x160>
ffffffffc0203ec0:	02d00713          	li	a4,45
ffffffffc0203ec4:	00ed0023          	sb	a4,0(s10)
    str[1] = 'r';
ffffffffc0203ec8:	015d00a3          	sb	s5,1(s10)
    str[2] = (perm & PTE_W) ? 'w' : '-';
ffffffffc0203ecc:	8911                	andi	a0,a0,4
ffffffffc0203ece:	07700793          	li	a5,119
ffffffffc0203ed2:	e119                	bnez	a0,ffffffffc0203ed8 <print_pgdir+0x174>
ffffffffc0203ed4:	02d00793          	li	a5,45
            cprintf("  PTE %p-%p %s\n", start, end - 1, perm2str(perm));
ffffffffc0203ed8:	86ea                	mv	a3,s10
ffffffffc0203eda:	00004517          	auipc	a0,0x4
ffffffffc0203ede:	dce50513          	addi	a0,a0,-562 # ffffffffc0207ca8 <default_pmm_manager+0x730>
    str[2] = (perm & PTE_W) ? 'w' : '-';
ffffffffc0203ee2:	00fd0123          	sb	a5,2(s10)
    str[3] = '\0';
ffffffffc0203ee6:	000b4797          	auipc	a5,0xb4
ffffffffc0203eea:	2e078aa3          	sb	zero,757(a5) # ffffffffc02b81db <str.0+0x3>
            cprintf("  PTE %p-%p %s\n", start, end - 1, perm2str(perm));
ffffffffc0203eee:	aa6fc0ef          	jal	ra,ffffffffc0200194 <cprintf>
        while (j < NPTEENTRY)
ffffffffc0203ef2:	f68c7be3          	bgeu	s8,s0,ffffffffc0203e68 <print_pgdir+0x104>
    for (size_t i = 0; i < NPDEENTRY; i++)
ffffffffc0203ef6:	400007b7          	lui	a5,0x40000
ffffffffc0203efa:	99be                	add	s3,s3,a5
ffffffffc0203efc:	0a21                	addi	s4,s4,8
ffffffffc0203efe:	f36990e3          	bne	s3,s6,ffffffffc0203e1e <print_pgdir+0xba>
            j = right;
        }
    }
    cprintf("-------------------- END --------------------\n");
}
ffffffffc0203f02:	6446                	ld	s0,80(sp)
ffffffffc0203f04:	60e6                	ld	ra,88(sp)
ffffffffc0203f06:	64a6                	ld	s1,72(sp)
ffffffffc0203f08:	6906                	ld	s2,64(sp)
ffffffffc0203f0a:	79e2                	ld	s3,56(sp)
ffffffffc0203f0c:	7a42                	ld	s4,48(sp)
ffffffffc0203f0e:	7aa2                	ld	s5,40(sp)
ffffffffc0203f10:	7b02                	ld	s6,32(sp)
ffffffffc0203f12:	6be2                	ld	s7,24(sp)
ffffffffc0203f14:	6c42                	ld	s8,16(sp)
ffffffffc0203f16:	6ca2                	ld	s9,8(sp)
ffffffffc0203f18:	6d02                	ld	s10,0(sp)
    cprintf("-------------------- END --------------------\n");
ffffffffc0203f1a:	00004517          	auipc	a0,0x4
ffffffffc0203f1e:	d9e50513          	addi	a0,a0,-610 # ffffffffc0207cb8 <default_pmm_manager+0x740>
}
ffffffffc0203f22:	6125                	addi	sp,sp,96
    cprintf("-------------------- END --------------------\n");
ffffffffc0203f24:	a70fc06f          	j	ffffffffc0200194 <cprintf>
        pte_t *pt = (pte_t *)KADDR(PDE_ADDR(pgdir[i]));
ffffffffc0203f28:	00003617          	auipc	a2,0x3
ffffffffc0203f2c:	d9860613          	addi	a2,a2,-616 # ffffffffc0206cc0 <commands+0x808>
ffffffffc0203f30:	2ca00593          	li	a1,714
ffffffffc0203f34:	00003517          	auipc	a0,0x3
ffffffffc0203f38:	6ec50513          	addi	a0,a0,1772 # ffffffffc0207620 <default_pmm_manager+0xa8>
ffffffffc0203f3c:	d12fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203f40 <check_vma_overlap.part.0>:
    return vma;
}

// check_vma_overlap - check if vma1 overlaps vma2 ?
static inline void
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc0203f40:	1141                	addi	sp,sp,-16
{
    assert(prev->vm_start < prev->vm_end);
    assert(prev->vm_end <= next->vm_start);
    assert(next->vm_start < next->vm_end);
ffffffffc0203f42:	00004697          	auipc	a3,0x4
ffffffffc0203f46:	da668693          	addi	a3,a3,-602 # ffffffffc0207ce8 <default_pmm_manager+0x770>
ffffffffc0203f4a:	00003617          	auipc	a2,0x3
ffffffffc0203f4e:	d4660613          	addi	a2,a2,-698 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0203f52:	07400593          	li	a1,116
ffffffffc0203f56:	00004517          	auipc	a0,0x4
ffffffffc0203f5a:	db250513          	addi	a0,a0,-590 # ffffffffc0207d08 <default_pmm_manager+0x790>
check_vma_overlap(struct vma_struct *prev, struct vma_struct *next)
ffffffffc0203f5e:	e406                	sd	ra,8(sp)
    assert(next->vm_start < next->vm_end);
ffffffffc0203f60:	ceefc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0203f64 <mm_create>:
{
ffffffffc0203f64:	1141                	addi	sp,sp,-16
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203f66:	04000513          	li	a0,64
{
ffffffffc0203f6a:	e406                	sd	ra,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0203f6c:	bfafe0ef          	jal	ra,ffffffffc0202366 <kmalloc>
    if (mm != NULL)
ffffffffc0203f70:	cd19                	beqz	a0,ffffffffc0203f8e <mm_create+0x2a>
    elm->prev = elm->next = elm;
ffffffffc0203f72:	e508                	sd	a0,8(a0)
ffffffffc0203f74:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc0203f76:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc0203f7a:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc0203f7e:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc0203f82:	02053423          	sd	zero,40(a0)
}

static inline void
set_mm_count(struct mm_struct *mm, int val)
{
    mm->mm_count = val;
ffffffffc0203f86:	02052823          	sw	zero,48(a0)
typedef volatile bool lock_t;

static inline void
lock_init(lock_t *lock)
{
    *lock = 0;
ffffffffc0203f8a:	02053c23          	sd	zero,56(a0)
}
ffffffffc0203f8e:	60a2                	ld	ra,8(sp)
ffffffffc0203f90:	0141                	addi	sp,sp,16
ffffffffc0203f92:	8082                	ret

ffffffffc0203f94 <find_vma>:
{
ffffffffc0203f94:	86aa                	mv	a3,a0
    if (mm != NULL)
ffffffffc0203f96:	c505                	beqz	a0,ffffffffc0203fbe <find_vma+0x2a>
        vma = mm->mmap_cache;
ffffffffc0203f98:	6908                	ld	a0,16(a0)
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203f9a:	c501                	beqz	a0,ffffffffc0203fa2 <find_vma+0xe>
ffffffffc0203f9c:	651c                	ld	a5,8(a0)
ffffffffc0203f9e:	02f5f263          	bgeu	a1,a5,ffffffffc0203fc2 <find_vma+0x2e>
    return listelm->next;
ffffffffc0203fa2:	669c                	ld	a5,8(a3)
            while ((le = list_next(le)) != list)
ffffffffc0203fa4:	00f68d63          	beq	a3,a5,ffffffffc0203fbe <find_vma+0x2a>
                if (vma->vm_start <= addr && addr < vma->vm_end)
ffffffffc0203fa8:	fe87b703          	ld	a4,-24(a5) # 3fffffe8 <_binary_obj___user_cowtest_out_size+0x3fff35e0>
ffffffffc0203fac:	00e5e663          	bltu	a1,a4,ffffffffc0203fb8 <find_vma+0x24>
ffffffffc0203fb0:	ff07b703          	ld	a4,-16(a5)
ffffffffc0203fb4:	00e5ec63          	bltu	a1,a4,ffffffffc0203fcc <find_vma+0x38>
ffffffffc0203fb8:	679c                	ld	a5,8(a5)
            while ((le = list_next(le)) != list)
ffffffffc0203fba:	fef697e3          	bne	a3,a5,ffffffffc0203fa8 <find_vma+0x14>
    struct vma_struct *vma = NULL;
ffffffffc0203fbe:	4501                	li	a0,0
}
ffffffffc0203fc0:	8082                	ret
        if (!(vma != NULL && vma->vm_start <= addr && vma->vm_end > addr))
ffffffffc0203fc2:	691c                	ld	a5,16(a0)
ffffffffc0203fc4:	fcf5ffe3          	bgeu	a1,a5,ffffffffc0203fa2 <find_vma+0xe>
            mm->mmap_cache = vma;
ffffffffc0203fc8:	ea88                	sd	a0,16(a3)
ffffffffc0203fca:	8082                	ret
                vma = le2vma(le, list_link);
ffffffffc0203fcc:	fe078513          	addi	a0,a5,-32
            mm->mmap_cache = vma;
ffffffffc0203fd0:	ea88                	sd	a0,16(a3)
ffffffffc0203fd2:	8082                	ret

ffffffffc0203fd4 <insert_vma_struct>:
}

// insert_vma_struct -insert vma in mm's list link
void insert_vma_struct(struct mm_struct *mm, struct vma_struct *vma)
{
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203fd4:	6590                	ld	a2,8(a1)
ffffffffc0203fd6:	0105b803          	ld	a6,16(a1)
{
ffffffffc0203fda:	1141                	addi	sp,sp,-16
ffffffffc0203fdc:	e406                	sd	ra,8(sp)
ffffffffc0203fde:	87aa                	mv	a5,a0
    assert(vma->vm_start < vma->vm_end);
ffffffffc0203fe0:	01066763          	bltu	a2,a6,ffffffffc0203fee <insert_vma_struct+0x1a>
ffffffffc0203fe4:	a085                	j	ffffffffc0204044 <insert_vma_struct+0x70>

    list_entry_t *le = list;
    while ((le = list_next(le)) != list)
    {
        struct vma_struct *mmap_prev = le2vma(le, list_link);
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc0203fe6:	fe87b703          	ld	a4,-24(a5)
ffffffffc0203fea:	04e66863          	bltu	a2,a4,ffffffffc020403a <insert_vma_struct+0x66>
ffffffffc0203fee:	86be                	mv	a3,a5
ffffffffc0203ff0:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != list)
ffffffffc0203ff2:	fef51ae3          	bne	a0,a5,ffffffffc0203fe6 <insert_vma_struct+0x12>
    }

    le_next = list_next(le_prev);

    /* check overlap */
    if (le_prev != list)
ffffffffc0203ff6:	02a68463          	beq	a3,a0,ffffffffc020401e <insert_vma_struct+0x4a>
    {
        check_vma_overlap(le2vma(le_prev, list_link), vma);
ffffffffc0203ffa:	ff06b703          	ld	a4,-16(a3)
    assert(prev->vm_start < prev->vm_end);
ffffffffc0203ffe:	fe86b883          	ld	a7,-24(a3)
ffffffffc0204002:	08e8f163          	bgeu	a7,a4,ffffffffc0204084 <insert_vma_struct+0xb0>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0204006:	04e66f63          	bltu	a2,a4,ffffffffc0204064 <insert_vma_struct+0x90>
    }
    if (le_next != list)
ffffffffc020400a:	00f50a63          	beq	a0,a5,ffffffffc020401e <insert_vma_struct+0x4a>
        if (mmap_prev->vm_start > vma->vm_start)
ffffffffc020400e:	fe87b703          	ld	a4,-24(a5)
    assert(prev->vm_end <= next->vm_start);
ffffffffc0204012:	05076963          	bltu	a4,a6,ffffffffc0204064 <insert_vma_struct+0x90>
    assert(next->vm_start < next->vm_end);
ffffffffc0204016:	ff07b603          	ld	a2,-16(a5)
ffffffffc020401a:	02c77363          	bgeu	a4,a2,ffffffffc0204040 <insert_vma_struct+0x6c>
    }

    vma->vm_mm = mm;
    list_add_after(le_prev, &(vma->list_link));

    mm->map_count++;
ffffffffc020401e:	5118                	lw	a4,32(a0)
    vma->vm_mm = mm;
ffffffffc0204020:	e188                	sd	a0,0(a1)
    list_add_after(le_prev, &(vma->list_link));
ffffffffc0204022:	02058613          	addi	a2,a1,32
    prev->next = next->prev = elm;
ffffffffc0204026:	e390                	sd	a2,0(a5)
ffffffffc0204028:	e690                	sd	a2,8(a3)
}
ffffffffc020402a:	60a2                	ld	ra,8(sp)
    elm->next = next;
ffffffffc020402c:	f59c                	sd	a5,40(a1)
    elm->prev = prev;
ffffffffc020402e:	f194                	sd	a3,32(a1)
    mm->map_count++;
ffffffffc0204030:	0017079b          	addiw	a5,a4,1
ffffffffc0204034:	d11c                	sw	a5,32(a0)
}
ffffffffc0204036:	0141                	addi	sp,sp,16
ffffffffc0204038:	8082                	ret
    if (le_prev != list)
ffffffffc020403a:	fca690e3          	bne	a3,a0,ffffffffc0203ffa <insert_vma_struct+0x26>
ffffffffc020403e:	bfd1                	j	ffffffffc0204012 <insert_vma_struct+0x3e>
ffffffffc0204040:	f01ff0ef          	jal	ra,ffffffffc0203f40 <check_vma_overlap.part.0>
    assert(vma->vm_start < vma->vm_end);
ffffffffc0204044:	00004697          	auipc	a3,0x4
ffffffffc0204048:	cd468693          	addi	a3,a3,-812 # ffffffffc0207d18 <default_pmm_manager+0x7a0>
ffffffffc020404c:	00003617          	auipc	a2,0x3
ffffffffc0204050:	c4460613          	addi	a2,a2,-956 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0204054:	07a00593          	li	a1,122
ffffffffc0204058:	00004517          	auipc	a0,0x4
ffffffffc020405c:	cb050513          	addi	a0,a0,-848 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204060:	beefc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_end <= next->vm_start);
ffffffffc0204064:	00004697          	auipc	a3,0x4
ffffffffc0204068:	cf468693          	addi	a3,a3,-780 # ffffffffc0207d58 <default_pmm_manager+0x7e0>
ffffffffc020406c:	00003617          	auipc	a2,0x3
ffffffffc0204070:	c2460613          	addi	a2,a2,-988 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0204074:	07300593          	li	a1,115
ffffffffc0204078:	00004517          	auipc	a0,0x4
ffffffffc020407c:	c9050513          	addi	a0,a0,-880 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204080:	bcefc0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(prev->vm_start < prev->vm_end);
ffffffffc0204084:	00004697          	auipc	a3,0x4
ffffffffc0204088:	cb468693          	addi	a3,a3,-844 # ffffffffc0207d38 <default_pmm_manager+0x7c0>
ffffffffc020408c:	00003617          	auipc	a2,0x3
ffffffffc0204090:	c0460613          	addi	a2,a2,-1020 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0204094:	07200593          	li	a1,114
ffffffffc0204098:	00004517          	auipc	a0,0x4
ffffffffc020409c:	c7050513          	addi	a0,a0,-912 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc02040a0:	baefc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02040a4 <mm_destroy>:

// mm_destroy - free mm and mm internal fields
void mm_destroy(struct mm_struct *mm)
{
    assert(mm_count(mm) == 0);
ffffffffc02040a4:	591c                	lw	a5,48(a0)
{
ffffffffc02040a6:	1141                	addi	sp,sp,-16
ffffffffc02040a8:	e406                	sd	ra,8(sp)
ffffffffc02040aa:	e022                	sd	s0,0(sp)
    assert(mm_count(mm) == 0);
ffffffffc02040ac:	e78d                	bnez	a5,ffffffffc02040d6 <mm_destroy+0x32>
ffffffffc02040ae:	842a                	mv	s0,a0
    return listelm->next;
ffffffffc02040b0:	6508                	ld	a0,8(a0)

    list_entry_t *list = &(mm->mmap_list), *le;
    while ((le = list_next(list)) != list)
ffffffffc02040b2:	00a40c63          	beq	s0,a0,ffffffffc02040ca <mm_destroy+0x26>
    __list_del(listelm->prev, listelm->next);
ffffffffc02040b6:	6118                	ld	a4,0(a0)
ffffffffc02040b8:	651c                	ld	a5,8(a0)
    {
        list_del(le);
        kfree(le2vma(le, list_link)); // kfree vma
ffffffffc02040ba:	1501                	addi	a0,a0,-32
    prev->next = next;
ffffffffc02040bc:	e71c                	sd	a5,8(a4)
    next->prev = prev;
ffffffffc02040be:	e398                	sd	a4,0(a5)
ffffffffc02040c0:	b56fe0ef          	jal	ra,ffffffffc0202416 <kfree>
    return listelm->next;
ffffffffc02040c4:	6408                	ld	a0,8(s0)
    while ((le = list_next(list)) != list)
ffffffffc02040c6:	fea418e3          	bne	s0,a0,ffffffffc02040b6 <mm_destroy+0x12>
    }
    kfree(mm); // kfree mm
ffffffffc02040ca:	8522                	mv	a0,s0
    mm = NULL;
}
ffffffffc02040cc:	6402                	ld	s0,0(sp)
ffffffffc02040ce:	60a2                	ld	ra,8(sp)
ffffffffc02040d0:	0141                	addi	sp,sp,16
    kfree(mm); // kfree mm
ffffffffc02040d2:	b44fe06f          	j	ffffffffc0202416 <kfree>
    assert(mm_count(mm) == 0);
ffffffffc02040d6:	00004697          	auipc	a3,0x4
ffffffffc02040da:	ca268693          	addi	a3,a3,-862 # ffffffffc0207d78 <default_pmm_manager+0x800>
ffffffffc02040de:	00003617          	auipc	a2,0x3
ffffffffc02040e2:	bb260613          	addi	a2,a2,-1102 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02040e6:	09e00593          	li	a1,158
ffffffffc02040ea:	00004517          	auipc	a0,0x4
ffffffffc02040ee:	c1e50513          	addi	a0,a0,-994 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc02040f2:	b5cfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02040f6 <mm_map>:

int mm_map(struct mm_struct *mm, uintptr_t addr, size_t len, uint32_t vm_flags,
           struct vma_struct **vma_store)
{
ffffffffc02040f6:	7139                	addi	sp,sp,-64
ffffffffc02040f8:	f822                	sd	s0,48(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc02040fa:	6405                	lui	s0,0x1
ffffffffc02040fc:	147d                	addi	s0,s0,-1
ffffffffc02040fe:	77fd                	lui	a5,0xfffff
ffffffffc0204100:	9622                	add	a2,a2,s0
ffffffffc0204102:	962e                	add	a2,a2,a1
{
ffffffffc0204104:	f426                	sd	s1,40(sp)
ffffffffc0204106:	fc06                	sd	ra,56(sp)
    uintptr_t start = ROUNDDOWN(addr, PGSIZE), end = ROUNDUP(addr + len, PGSIZE);
ffffffffc0204108:	00f5f4b3          	and	s1,a1,a5
{
ffffffffc020410c:	f04a                	sd	s2,32(sp)
ffffffffc020410e:	ec4e                	sd	s3,24(sp)
ffffffffc0204110:	e852                	sd	s4,16(sp)
ffffffffc0204112:	e456                	sd	s5,8(sp)
    if (!USER_ACCESS(start, end))
ffffffffc0204114:	002005b7          	lui	a1,0x200
ffffffffc0204118:	00f67433          	and	s0,a2,a5
ffffffffc020411c:	06b4e363          	bltu	s1,a1,ffffffffc0204182 <mm_map+0x8c>
ffffffffc0204120:	0684f163          	bgeu	s1,s0,ffffffffc0204182 <mm_map+0x8c>
ffffffffc0204124:	4785                	li	a5,1
ffffffffc0204126:	07fe                	slli	a5,a5,0x1f
ffffffffc0204128:	0487ed63          	bltu	a5,s0,ffffffffc0204182 <mm_map+0x8c>
ffffffffc020412c:	89aa                	mv	s3,a0
    {
        return -E_INVAL;
    }

    assert(mm != NULL);
ffffffffc020412e:	cd21                	beqz	a0,ffffffffc0204186 <mm_map+0x90>

    int ret = -E_INVAL;

    struct vma_struct *vma;
    if ((vma = find_vma(mm, start)) != NULL && end > vma->vm_start)
ffffffffc0204130:	85a6                	mv	a1,s1
ffffffffc0204132:	8ab6                	mv	s5,a3
ffffffffc0204134:	8a3a                	mv	s4,a4
ffffffffc0204136:	e5fff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
ffffffffc020413a:	c501                	beqz	a0,ffffffffc0204142 <mm_map+0x4c>
ffffffffc020413c:	651c                	ld	a5,8(a0)
ffffffffc020413e:	0487e263          	bltu	a5,s0,ffffffffc0204182 <mm_map+0x8c>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0204142:	03000513          	li	a0,48
ffffffffc0204146:	a20fe0ef          	jal	ra,ffffffffc0202366 <kmalloc>
ffffffffc020414a:	892a                	mv	s2,a0
    {
        goto out;
    }
    ret = -E_NO_MEM;
ffffffffc020414c:	5571                	li	a0,-4
    if (vma != NULL)
ffffffffc020414e:	02090163          	beqz	s2,ffffffffc0204170 <mm_map+0x7a>

    if ((vma = vma_create(start, end, vm_flags)) == NULL)
    {
        goto out;
    }
    insert_vma_struct(mm, vma);
ffffffffc0204152:	854e                	mv	a0,s3
        vma->vm_start = vm_start;
ffffffffc0204154:	00993423          	sd	s1,8(s2)
        vma->vm_end = vm_end;
ffffffffc0204158:	00893823          	sd	s0,16(s2)
        vma->vm_flags = vm_flags;
ffffffffc020415c:	01592c23          	sw	s5,24(s2)
    insert_vma_struct(mm, vma);
ffffffffc0204160:	85ca                	mv	a1,s2
ffffffffc0204162:	e73ff0ef          	jal	ra,ffffffffc0203fd4 <insert_vma_struct>
    if (vma_store != NULL)
    {
        *vma_store = vma;
    }
    ret = 0;
ffffffffc0204166:	4501                	li	a0,0
    if (vma_store != NULL)
ffffffffc0204168:	000a0463          	beqz	s4,ffffffffc0204170 <mm_map+0x7a>
        *vma_store = vma;
ffffffffc020416c:	012a3023          	sd	s2,0(s4)

out:
    return ret;
}
ffffffffc0204170:	70e2                	ld	ra,56(sp)
ffffffffc0204172:	7442                	ld	s0,48(sp)
ffffffffc0204174:	74a2                	ld	s1,40(sp)
ffffffffc0204176:	7902                	ld	s2,32(sp)
ffffffffc0204178:	69e2                	ld	s3,24(sp)
ffffffffc020417a:	6a42                	ld	s4,16(sp)
ffffffffc020417c:	6aa2                	ld	s5,8(sp)
ffffffffc020417e:	6121                	addi	sp,sp,64
ffffffffc0204180:	8082                	ret
        return -E_INVAL;
ffffffffc0204182:	5575                	li	a0,-3
ffffffffc0204184:	b7f5                	j	ffffffffc0204170 <mm_map+0x7a>
    assert(mm != NULL);
ffffffffc0204186:	00004697          	auipc	a3,0x4
ffffffffc020418a:	c0a68693          	addi	a3,a3,-1014 # ffffffffc0207d90 <default_pmm_manager+0x818>
ffffffffc020418e:	00003617          	auipc	a2,0x3
ffffffffc0204192:	b0260613          	addi	a2,a2,-1278 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0204196:	0b300593          	li	a1,179
ffffffffc020419a:	00004517          	auipc	a0,0x4
ffffffffc020419e:	b6e50513          	addi	a0,a0,-1170 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc02041a2:	aacfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02041a6 <dup_mmap>:

//lab5 function3 MY CODE:2413340
// dup_mmap - 按 vma 粒度把 from 的地址空间复制到 to，并逐页复制页表映射。
int dup_mmap(struct mm_struct *to, struct mm_struct *from)
{
ffffffffc02041a6:	7139                	addi	sp,sp,-64
ffffffffc02041a8:	fc06                	sd	ra,56(sp)
ffffffffc02041aa:	f822                	sd	s0,48(sp)
ffffffffc02041ac:	f426                	sd	s1,40(sp)
ffffffffc02041ae:	f04a                	sd	s2,32(sp)
ffffffffc02041b0:	ec4e                	sd	s3,24(sp)
ffffffffc02041b2:	e852                	sd	s4,16(sp)
ffffffffc02041b4:	e456                	sd	s5,8(sp)
    assert(to != NULL && from != NULL);
ffffffffc02041b6:	c52d                	beqz	a0,ffffffffc0204220 <dup_mmap+0x7a>
ffffffffc02041b8:	892a                	mv	s2,a0
ffffffffc02041ba:	84ae                	mv	s1,a1
    list_entry_t *list = &(from->mmap_list), *le = list;
ffffffffc02041bc:	842e                	mv	s0,a1
    assert(to != NULL && from != NULL);
ffffffffc02041be:	e595                	bnez	a1,ffffffffc02041ea <dup_mmap+0x44>
ffffffffc02041c0:	a085                	j	ffffffffc0204220 <dup_mmap+0x7a>
        struct vma_struct *nvma = vma_create(vma->vm_start, vma->vm_end, vma->vm_flags);
        if (nvma == NULL)
        {
            return -E_NO_MEM;
        }
        insert_vma_struct(to, nvma);
ffffffffc02041c2:	854a                	mv	a0,s2
        vma->vm_start = vm_start;
ffffffffc02041c4:	0155b423          	sd	s5,8(a1) # 200008 <_binary_obj___user_cowtest_out_size+0x1f3600>
        vma->vm_end = vm_end;
ffffffffc02041c8:	0145b823          	sd	s4,16(a1)
        vma->vm_flags = vm_flags;
ffffffffc02041cc:	0135ac23          	sw	s3,24(a1)
        insert_vma_struct(to, nvma);
ffffffffc02041d0:	e05ff0ef          	jal	ra,ffffffffc0203fd4 <insert_vma_struct>

        bool share = 0;
        int ret = copy_range(to->pgdir, from->pgdir, vma->vm_start, vma->vm_end, share);
ffffffffc02041d4:	ff043683          	ld	a3,-16(s0) # ff0 <_binary_obj___user_faultread_out_size-0x8bc8>
ffffffffc02041d8:	fe843603          	ld	a2,-24(s0)
ffffffffc02041dc:	6c8c                	ld	a1,24(s1)
ffffffffc02041de:	01893503          	ld	a0,24(s2)
ffffffffc02041e2:	4701                	li	a4,0
ffffffffc02041e4:	ba9fe0ef          	jal	ra,ffffffffc0202d8c <copy_range>
        if (ret != 0)
ffffffffc02041e8:	e10d                	bnez	a0,ffffffffc020420a <dup_mmap+0x64>
ffffffffc02041ea:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc02041ec:	02848863          	beq	s1,s0,ffffffffc020421c <dup_mmap+0x76>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc02041f0:	03000513          	li	a0,48
        struct vma_struct *nvma = vma_create(vma->vm_start, vma->vm_end, vma->vm_flags);
ffffffffc02041f4:	fe843a83          	ld	s5,-24(s0)
ffffffffc02041f8:	ff043a03          	ld	s4,-16(s0)
ffffffffc02041fc:	ff842983          	lw	s3,-8(s0)
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0204200:	966fe0ef          	jal	ra,ffffffffc0202366 <kmalloc>
ffffffffc0204204:	85aa                	mv	a1,a0
    if (vma != NULL)
ffffffffc0204206:	fd55                	bnez	a0,ffffffffc02041c2 <dup_mmap+0x1c>
            return -E_NO_MEM;
ffffffffc0204208:	5571                	li	a0,-4
            // 调用者负责清理已经复制到目标地址空间的 VMA 和页面。
            return ret;
        }
    }
    return 0;
}
ffffffffc020420a:	70e2                	ld	ra,56(sp)
ffffffffc020420c:	7442                	ld	s0,48(sp)
ffffffffc020420e:	74a2                	ld	s1,40(sp)
ffffffffc0204210:	7902                	ld	s2,32(sp)
ffffffffc0204212:	69e2                	ld	s3,24(sp)
ffffffffc0204214:	6a42                	ld	s4,16(sp)
ffffffffc0204216:	6aa2                	ld	s5,8(sp)
ffffffffc0204218:	6121                	addi	sp,sp,64
ffffffffc020421a:	8082                	ret
    return 0;
ffffffffc020421c:	4501                	li	a0,0
ffffffffc020421e:	b7f5                	j	ffffffffc020420a <dup_mmap+0x64>
    assert(to != NULL && from != NULL);
ffffffffc0204220:	00004697          	auipc	a3,0x4
ffffffffc0204224:	b8068693          	addi	a3,a3,-1152 # ffffffffc0207da0 <default_pmm_manager+0x828>
ffffffffc0204228:	00003617          	auipc	a2,0x3
ffffffffc020422c:	a6860613          	addi	a2,a2,-1432 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0204230:	0d100593          	li	a1,209
ffffffffc0204234:	00004517          	auipc	a0,0x4
ffffffffc0204238:	ad450513          	addi	a0,a0,-1324 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc020423c:	a12fc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204240 <exit_mmap>:


void exit_mmap(struct mm_struct *mm)
{
ffffffffc0204240:	1101                	addi	sp,sp,-32
ffffffffc0204242:	ec06                	sd	ra,24(sp)
ffffffffc0204244:	e822                	sd	s0,16(sp)
ffffffffc0204246:	e426                	sd	s1,8(sp)
ffffffffc0204248:	e04a                	sd	s2,0(sp)
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc020424a:	c531                	beqz	a0,ffffffffc0204296 <exit_mmap+0x56>
ffffffffc020424c:	591c                	lw	a5,48(a0)
ffffffffc020424e:	84aa                	mv	s1,a0
ffffffffc0204250:	e3b9                	bnez	a5,ffffffffc0204296 <exit_mmap+0x56>
ffffffffc0204252:	6500                	ld	s0,8(a0)
    pde_t *pgdir = mm->pgdir;
ffffffffc0204254:	01853903          	ld	s2,24(a0)
    list_entry_t *list = &(mm->mmap_list), *le = list;
    while ((le = list_next(le)) != list)
ffffffffc0204258:	02850663          	beq	a0,s0,ffffffffc0204284 <exit_mmap+0x44>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        unmap_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc020425c:	ff043603          	ld	a2,-16(s0)
ffffffffc0204260:	fe843583          	ld	a1,-24(s0)
ffffffffc0204264:	854a                	mv	a0,s2
ffffffffc0204266:	e16fe0ef          	jal	ra,ffffffffc020287c <unmap_range>
ffffffffc020426a:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc020426c:	fe8498e3          	bne	s1,s0,ffffffffc020425c <exit_mmap+0x1c>
ffffffffc0204270:	6400                	ld	s0,8(s0)
    }
    while ((le = list_next(le)) != list)
ffffffffc0204272:	00848c63          	beq	s1,s0,ffffffffc020428a <exit_mmap+0x4a>
    {
        struct vma_struct *vma = le2vma(le, list_link);
        exit_range(pgdir, vma->vm_start, vma->vm_end);
ffffffffc0204276:	ff043603          	ld	a2,-16(s0)
ffffffffc020427a:	fe843583          	ld	a1,-24(s0)
ffffffffc020427e:	854a                	mv	a0,s2
ffffffffc0204280:	f42fe0ef          	jal	ra,ffffffffc02029c2 <exit_range>
ffffffffc0204284:	6400                	ld	s0,8(s0)
    while ((le = list_next(le)) != list)
ffffffffc0204286:	fe8498e3          	bne	s1,s0,ffffffffc0204276 <exit_mmap+0x36>
    }
}
ffffffffc020428a:	60e2                	ld	ra,24(sp)
ffffffffc020428c:	6442                	ld	s0,16(sp)
ffffffffc020428e:	64a2                	ld	s1,8(sp)
ffffffffc0204290:	6902                	ld	s2,0(sp)
ffffffffc0204292:	6105                	addi	sp,sp,32
ffffffffc0204294:	8082                	ret
    assert(mm != NULL && mm_count(mm) == 0);
ffffffffc0204296:	00004697          	auipc	a3,0x4
ffffffffc020429a:	b2a68693          	addi	a3,a3,-1238 # ffffffffc0207dc0 <default_pmm_manager+0x848>
ffffffffc020429e:	00003617          	auipc	a2,0x3
ffffffffc02042a2:	9f260613          	addi	a2,a2,-1550 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02042a6:	0eb00593          	li	a1,235
ffffffffc02042aa:	00004517          	auipc	a0,0x4
ffffffffc02042ae:	a5e50513          	addi	a0,a0,-1442 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc02042b2:	99cfc0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02042b6 <cow_resolve>:
    return 1;
}

// YOUR CODE:2413993: single-hart COW check/copy/remap is atomic.
int cow_resolve(struct mm_struct *mm, uintptr_t addr)
{
ffffffffc02042b6:	715d                	addi	sp,sp,-80
ffffffffc02042b8:	e486                	sd	ra,72(sp)
ffffffffc02042ba:	e0a2                	sd	s0,64(sp)
ffffffffc02042bc:	fc26                	sd	s1,56(sp)
ffffffffc02042be:	f84a                	sd	s2,48(sp)
ffffffffc02042c0:	f44e                	sd	s3,40(sp)
ffffffffc02042c2:	f052                	sd	s4,32(sp)
ffffffffc02042c4:	ec56                	sd	s5,24(sp)
ffffffffc02042c6:	e85a                	sd	s6,16(sp)
ffffffffc02042c8:	e45e                	sd	s7,8(sp)
ffffffffc02042ca:	e062                	sd	s8,0(sp)
    if (mm == NULL)
ffffffffc02042cc:	c921                	beqz	a0,ffffffffc020431c <cow_resolve+0x66>
        return -E_INVAL;
    addr = ROUNDDOWN(addr, PGSIZE);
ffffffffc02042ce:	747d                	lui	s0,0xfffff
ffffffffc02042d0:	892a                	mv	s2,a0
ffffffffc02042d2:	8c6d                	and	s0,s0,a1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02042d4:	100027f3          	csrr	a5,sstatus
ffffffffc02042d8:	8b89                	andi	a5,a5,2
ffffffffc02042da:	efb9                	bnez	a5,ffffffffc0204338 <cow_resolve+0x82>
    bool intr_flag;
    local_intr_save(intr_flag);
    int ret = -E_INVAL;
    struct vma_struct *vma = find_vma(mm, addr);
ffffffffc02042dc:	85a2                	mv	a1,s0
ffffffffc02042de:	cb7ff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
ffffffffc02042e2:	84aa                	mv	s1,a0
    pte_t *pte = get_pte(mm->pgdir, addr, 0);
ffffffffc02042e4:	01893503          	ld	a0,24(s2)
ffffffffc02042e8:	4601                	li	a2,0
ffffffffc02042ea:	85a2                	mv	a1,s0
ffffffffc02042ec:	b14fe0ef          	jal	ra,ffffffffc0202600 <get_pte>
    if (vma == NULL || addr < vma->vm_start || !(vma->vm_flags & VM_WRITE) ||
ffffffffc02042f0:	c495                	beqz	s1,ffffffffc020431c <cow_resolve+0x66>
ffffffffc02042f2:	649c                	ld	a5,8(s1)
ffffffffc02042f4:	02f46463          	bltu	s0,a5,ffffffffc020431c <cow_resolve+0x66>
ffffffffc02042f8:	4c9c                	lw	a5,24(s1)
ffffffffc02042fa:	8b89                	andi	a5,a5,2
ffffffffc02042fc:	c385                	beqz	a5,ffffffffc020431c <cow_resolve+0x66>
ffffffffc02042fe:	cd19                	beqz	a0,ffffffffc020431c <cow_resolve+0x66>
    return 0;
ffffffffc0204300:	4981                	li	s3,0
        pte == NULL || (*pte & (PTE_V | PTE_U | PTE_COW)) !=
                       (PTE_V | PTE_U | PTE_COW) || (*pte & PTE_W))
ffffffffc0204302:	6114                	ld	a3,0(a0)
ffffffffc0204304:	11100793          	li	a5,273
    int ret = -E_INVAL;
ffffffffc0204308:	54f5                	li	s1,-3
                       (PTE_V | PTE_U | PTE_COW) || (*pte & PTE_W))
ffffffffc020430a:	1156f713          	andi	a4,a3,277
ffffffffc020430e:	04f70c63          	beq	a4,a5,ffffffffc0204366 <cow_resolve+0xb0>
    if (flag)
ffffffffc0204312:	00098663          	beqz	s3,ffffffffc020431e <cow_resolve+0x68>
        intr_enable();
ffffffffc0204316:	e58fc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020431a:	a011                	j	ffffffffc020431e <cow_resolve+0x68>
    int ret = -E_INVAL;
ffffffffc020431c:	54f5                	li	s1,-3
    if (ret != 0 && page != old)
        free_page(page);
out:
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc020431e:	60a6                	ld	ra,72(sp)
ffffffffc0204320:	6406                	ld	s0,64(sp)
ffffffffc0204322:	7942                	ld	s2,48(sp)
ffffffffc0204324:	79a2                	ld	s3,40(sp)
ffffffffc0204326:	7a02                	ld	s4,32(sp)
ffffffffc0204328:	6ae2                	ld	s5,24(sp)
ffffffffc020432a:	6b42                	ld	s6,16(sp)
ffffffffc020432c:	6ba2                	ld	s7,8(sp)
ffffffffc020432e:	6c02                	ld	s8,0(sp)
ffffffffc0204330:	8526                	mv	a0,s1
ffffffffc0204332:	74e2                	ld	s1,56(sp)
ffffffffc0204334:	6161                	addi	sp,sp,80
ffffffffc0204336:	8082                	ret
        intr_disable();
ffffffffc0204338:	e3cfc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    struct vma_struct *vma = find_vma(mm, addr);
ffffffffc020433c:	85a2                	mv	a1,s0
ffffffffc020433e:	854a                	mv	a0,s2
ffffffffc0204340:	c55ff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
ffffffffc0204344:	84aa                	mv	s1,a0
    pte_t *pte = get_pte(mm->pgdir, addr, 0);
ffffffffc0204346:	01893503          	ld	a0,24(s2)
ffffffffc020434a:	4601                	li	a2,0
ffffffffc020434c:	85a2                	mv	a1,s0
ffffffffc020434e:	ab2fe0ef          	jal	ra,ffffffffc0202600 <get_pte>
    if (vma == NULL || addr < vma->vm_start || !(vma->vm_flags & VM_WRITE) ||
ffffffffc0204352:	c8e9                	beqz	s1,ffffffffc0204424 <cow_resolve+0x16e>
ffffffffc0204354:	649c                	ld	a5,8(s1)
ffffffffc0204356:	0cf46763          	bltu	s0,a5,ffffffffc0204424 <cow_resolve+0x16e>
ffffffffc020435a:	4c9c                	lw	a5,24(s1)
ffffffffc020435c:	8b89                	andi	a5,a5,2
ffffffffc020435e:	c3f9                	beqz	a5,ffffffffc0204424 <cow_resolve+0x16e>
ffffffffc0204360:	c171                	beqz	a0,ffffffffc0204424 <cow_resolve+0x16e>
        return 1;
ffffffffc0204362:	4985                	li	s3,1
ffffffffc0204364:	bf79                	j	ffffffffc0204302 <cow_resolve+0x4c>
    if (!(pte & PTE_V))
ffffffffc0204366:	0016f793          	andi	a5,a3,1
ffffffffc020436a:	0e078c63          	beqz	a5,ffffffffc0204462 <cow_resolve+0x1ac>
    if (PPN(pa) >= npage)
ffffffffc020436e:	000b4b97          	auipc	s7,0xb4
ffffffffc0204372:	e52b8b93          	addi	s7,s7,-430 # ffffffffc02b81c0 <npage>
ffffffffc0204376:	000bb703          	ld	a4,0(s7)
    return pa2page(PTE_ADDR(pte));
ffffffffc020437a:	00269793          	slli	a5,a3,0x2
ffffffffc020437e:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc0204380:	0ce7f563          	bgeu	a5,a4,ffffffffc020444a <cow_resolve+0x194>
    return &pages[PPN(pa) - nbase];
ffffffffc0204384:	000b4c17          	auipc	s8,0xb4
ffffffffc0204388:	e44c0c13          	addi	s8,s8,-444 # ffffffffc02b81c8 <pages>
ffffffffc020438c:	000c3a03          	ld	s4,0(s8)
ffffffffc0204390:	00004b17          	auipc	s6,0x4
ffffffffc0204394:	278b3b03          	ld	s6,632(s6) # ffffffffc0208608 <nbase>
ffffffffc0204398:	416787b3          	sub	a5,a5,s6
ffffffffc020439c:	079a                	slli	a5,a5,0x6
ffffffffc020439e:	9a3e                	add	s4,s4,a5
    if (page_ref(old) > 1)
ffffffffc02043a0:	000a2703          	lw	a4,0(s4)
    uint32_t perm = ((*pte & (PTE_USER | PTE_A | PTE_D)) | PTE_W) & ~PTE_COW;
ffffffffc02043a4:	0db6f693          	andi	a3,a3,219
    if (page_ref(old) > 1)
ffffffffc02043a8:	4785                	li	a5,1
    uint32_t perm = ((*pte & (PTE_USER | PTE_A | PTE_D)) | PTE_W) & ~PTE_COW;
ffffffffc02043aa:	0046e493          	ori	s1,a3,4
    if (page_ref(old) > 1)
ffffffffc02043ae:	08e7d363          	bge	a5,a4,ffffffffc0204434 <cow_resolve+0x17e>
        page = alloc_page();
ffffffffc02043b2:	4505                	li	a0,1
ffffffffc02043b4:	994fe0ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc02043b8:	8aaa                	mv	s5,a0
        if (page == NULL)
ffffffffc02043ba:	c92d                	beqz	a0,ffffffffc020442c <cow_resolve+0x176>
    return page - pages + nbase;
ffffffffc02043bc:	000c3703          	ld	a4,0(s8)
    return KADDR(page2pa(page));
ffffffffc02043c0:	567d                	li	a2,-1
ffffffffc02043c2:	000bb803          	ld	a6,0(s7)
    return page - pages + nbase;
ffffffffc02043c6:	40e506b3          	sub	a3,a0,a4
ffffffffc02043ca:	8699                	srai	a3,a3,0x6
ffffffffc02043cc:	96da                	add	a3,a3,s6
    return KADDR(page2pa(page));
ffffffffc02043ce:	8231                	srli	a2,a2,0xc
ffffffffc02043d0:	00c6f7b3          	and	a5,a3,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc02043d4:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02043d6:	0b07f363          	bgeu	a5,a6,ffffffffc020447c <cow_resolve+0x1c6>
    return page - pages + nbase;
ffffffffc02043da:	40ea07b3          	sub	a5,s4,a4
ffffffffc02043de:	8799                	srai	a5,a5,0x6
ffffffffc02043e0:	97da                	add	a5,a5,s6
    return KADDR(page2pa(page));
ffffffffc02043e2:	000b4597          	auipc	a1,0xb4
ffffffffc02043e6:	dfe5b583          	ld	a1,-514(a1) # ffffffffc02b81e0 <va_pa_offset>
ffffffffc02043ea:	8e7d                	and	a2,a2,a5
ffffffffc02043ec:	00b68533          	add	a0,a3,a1
    return page2ppn(page) << PGSHIFT;
ffffffffc02043f0:	07b2                	slli	a5,a5,0xc
    return KADDR(page2pa(page));
ffffffffc02043f2:	09067463          	bgeu	a2,a6,ffffffffc020447a <cow_resolve+0x1c4>
        memcpy(page2kva(page), page2kva(old), PGSIZE);
ffffffffc02043f6:	95be                	add	a1,a1,a5
ffffffffc02043f8:	6605                	lui	a2,0x1
ffffffffc02043fa:	63b010ef          	jal	ra,ffffffffc0206234 <memcpy>
    ret = page_insert(mm->pgdir, page, addr, perm);
ffffffffc02043fe:	01893503          	ld	a0,24(s2)
ffffffffc0204402:	86a6                	mv	a3,s1
ffffffffc0204404:	8622                	mv	a2,s0
ffffffffc0204406:	85d6                	mv	a1,s5
ffffffffc0204408:	84dfe0ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc020440c:	84aa                	mv	s1,a0
    if (ret != 0 && page != old)
ffffffffc020440e:	f00502e3          	beqz	a0,ffffffffc0204312 <cow_resolve+0x5c>
ffffffffc0204412:	f14a80e3          	beq	s5,s4,ffffffffc0204312 <cow_resolve+0x5c>
        free_page(page);
ffffffffc0204416:	4585                	li	a1,1
ffffffffc0204418:	8556                	mv	a0,s5
ffffffffc020441a:	96cfe0ef          	jal	ra,ffffffffc0202586 <free_pages>
    if (flag)
ffffffffc020441e:	ee099ce3          	bnez	s3,ffffffffc0204316 <cow_resolve+0x60>
ffffffffc0204422:	bdf5                	j	ffffffffc020431e <cow_resolve+0x68>
    int ret = -E_INVAL;
ffffffffc0204424:	54f5                	li	s1,-3
        intr_enable();
ffffffffc0204426:	d48fc0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc020442a:	bdd5                	j	ffffffffc020431e <cow_resolve+0x68>
            ret = -E_NO_MEM;
ffffffffc020442c:	54f1                	li	s1,-4
    if (flag)
ffffffffc020442e:	ee0994e3          	bnez	s3,ffffffffc0204316 <cow_resolve+0x60>
ffffffffc0204432:	b5f5                	j	ffffffffc020431e <cow_resolve+0x68>
    ret = page_insert(mm->pgdir, page, addr, perm);
ffffffffc0204434:	01893503          	ld	a0,24(s2)
ffffffffc0204438:	86a6                	mv	a3,s1
ffffffffc020443a:	8622                	mv	a2,s0
ffffffffc020443c:	85d2                	mv	a1,s4
ffffffffc020443e:	817fe0ef          	jal	ra,ffffffffc0202c54 <page_insert>
ffffffffc0204442:	84aa                	mv	s1,a0
ffffffffc0204444:	ec0999e3          	bnez	s3,ffffffffc0204316 <cow_resolve+0x60>
ffffffffc0204448:	bdd9                	j	ffffffffc020431e <cow_resolve+0x68>
        panic("pa2page called with invalid pa");
ffffffffc020444a:	00002617          	auipc	a2,0x2
ffffffffc020444e:	7a660613          	addi	a2,a2,1958 # ffffffffc0206bf0 <commands+0x738>
ffffffffc0204452:	06900593          	li	a1,105
ffffffffc0204456:	00002517          	auipc	a0,0x2
ffffffffc020445a:	7ba50513          	addi	a0,a0,1978 # ffffffffc0206c10 <commands+0x758>
ffffffffc020445e:	ff1fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pte2page called with invalid pte");
ffffffffc0204462:	00002617          	auipc	a2,0x2
ffffffffc0204466:	7e660613          	addi	a2,a2,2022 # ffffffffc0206c48 <commands+0x790>
ffffffffc020446a:	07f00593          	li	a1,127
ffffffffc020446e:	00002517          	auipc	a0,0x2
ffffffffc0204472:	7a250513          	addi	a0,a0,1954 # ffffffffc0206c10 <commands+0x758>
ffffffffc0204476:	fd9fb0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc020447a:	86be                	mv	a3,a5
ffffffffc020447c:	00003617          	auipc	a2,0x3
ffffffffc0204480:	84460613          	addi	a2,a2,-1980 # ffffffffc0206cc0 <commands+0x808>
ffffffffc0204484:	07100593          	li	a1,113
ffffffffc0204488:	00002517          	auipc	a0,0x2
ffffffffc020448c:	78850513          	addi	a0,a0,1928 # ffffffffc0206c10 <commands+0x758>
ffffffffc0204490:	fbffb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204494 <vmm_init>:
}

// vmm_init - initialize virtual memory management
//          - now just call check_vmm to check correctness of vmm
void vmm_init(void)
{
ffffffffc0204494:	7139                	addi	sp,sp,-64
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc0204496:	04000513          	li	a0,64
{
ffffffffc020449a:	fc06                	sd	ra,56(sp)
ffffffffc020449c:	f822                	sd	s0,48(sp)
ffffffffc020449e:	f426                	sd	s1,40(sp)
ffffffffc02044a0:	f04a                	sd	s2,32(sp)
ffffffffc02044a2:	ec4e                	sd	s3,24(sp)
ffffffffc02044a4:	e852                	sd	s4,16(sp)
ffffffffc02044a6:	e456                	sd	s5,8(sp)
    struct mm_struct *mm = kmalloc(sizeof(struct mm_struct));
ffffffffc02044a8:	ebffd0ef          	jal	ra,ffffffffc0202366 <kmalloc>
    if (mm != NULL)
ffffffffc02044ac:	2e050863          	beqz	a0,ffffffffc020479c <vmm_init+0x308>
ffffffffc02044b0:	84aa                	mv	s1,a0
    elm->prev = elm->next = elm;
ffffffffc02044b2:	e508                	sd	a0,8(a0)
ffffffffc02044b4:	e108                	sd	a0,0(a0)
        mm->mmap_cache = NULL;
ffffffffc02044b6:	00053823          	sd	zero,16(a0)
        mm->pgdir = NULL;
ffffffffc02044ba:	00053c23          	sd	zero,24(a0)
        mm->map_count = 0;
ffffffffc02044be:	02052023          	sw	zero,32(a0)
        mm->sm_priv = NULL;
ffffffffc02044c2:	02053423          	sd	zero,40(a0)
ffffffffc02044c6:	02052823          	sw	zero,48(a0)
    *lock = 0;
ffffffffc02044ca:	02053c23          	sd	zero,56(a0)
ffffffffc02044ce:	03200413          	li	s0,50
ffffffffc02044d2:	a811                	j	ffffffffc02044e6 <vmm_init+0x52>
        vma->vm_start = vm_start;
ffffffffc02044d4:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc02044d6:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc02044d8:	00052c23          	sw	zero,24(a0)
    assert(mm != NULL);

    int step1 = 10, step2 = step1 * 10;

    int i;
    for (i = step1; i >= 1; i--)
ffffffffc02044dc:	146d                	addi	s0,s0,-5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc02044de:	8526                	mv	a0,s1
ffffffffc02044e0:	af5ff0ef          	jal	ra,ffffffffc0203fd4 <insert_vma_struct>
    for (i = step1; i >= 1; i--)
ffffffffc02044e4:	c80d                	beqz	s0,ffffffffc0204516 <vmm_init+0x82>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc02044e6:	03000513          	li	a0,48
ffffffffc02044ea:	e7dfd0ef          	jal	ra,ffffffffc0202366 <kmalloc>
ffffffffc02044ee:	85aa                	mv	a1,a0
ffffffffc02044f0:	00240793          	addi	a5,s0,2 # fffffffffffff002 <end+0x3fd46dfe>
    if (vma != NULL)
ffffffffc02044f4:	f165                	bnez	a0,ffffffffc02044d4 <vmm_init+0x40>
        assert(vma != NULL);
ffffffffc02044f6:	00004697          	auipc	a3,0x4
ffffffffc02044fa:	a6268693          	addi	a3,a3,-1438 # ffffffffc0207f58 <default_pmm_manager+0x9e0>
ffffffffc02044fe:	00002617          	auipc	a2,0x2
ffffffffc0204502:	79260613          	addi	a2,a2,1938 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0204506:	17800593          	li	a1,376
ffffffffc020450a:	00003517          	auipc	a0,0x3
ffffffffc020450e:	7fe50513          	addi	a0,a0,2046 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204512:	f3dfb0ef          	jal	ra,ffffffffc020044e <__panic>
ffffffffc0204516:	03700413          	li	s0,55
    }

    for (i = step1 + 1; i <= step2; i++)
ffffffffc020451a:	1f900913          	li	s2,505
ffffffffc020451e:	a819                	j	ffffffffc0204534 <vmm_init+0xa0>
        vma->vm_start = vm_start;
ffffffffc0204520:	e500                	sd	s0,8(a0)
        vma->vm_end = vm_end;
ffffffffc0204522:	e91c                	sd	a5,16(a0)
        vma->vm_flags = vm_flags;
ffffffffc0204524:	00052c23          	sw	zero,24(a0)
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0204528:	0415                	addi	s0,s0,5
    {
        struct vma_struct *vma = vma_create(i * 5, i * 5 + 2, 0);
        assert(vma != NULL);
        insert_vma_struct(mm, vma);
ffffffffc020452a:	8526                	mv	a0,s1
ffffffffc020452c:	aa9ff0ef          	jal	ra,ffffffffc0203fd4 <insert_vma_struct>
    for (i = step1 + 1; i <= step2; i++)
ffffffffc0204530:	03240a63          	beq	s0,s2,ffffffffc0204564 <vmm_init+0xd0>
    struct vma_struct *vma = kmalloc(sizeof(struct vma_struct));
ffffffffc0204534:	03000513          	li	a0,48
ffffffffc0204538:	e2ffd0ef          	jal	ra,ffffffffc0202366 <kmalloc>
ffffffffc020453c:	85aa                	mv	a1,a0
ffffffffc020453e:	00240793          	addi	a5,s0,2
    if (vma != NULL)
ffffffffc0204542:	fd79                	bnez	a0,ffffffffc0204520 <vmm_init+0x8c>
        assert(vma != NULL);
ffffffffc0204544:	00004697          	auipc	a3,0x4
ffffffffc0204548:	a1468693          	addi	a3,a3,-1516 # ffffffffc0207f58 <default_pmm_manager+0x9e0>
ffffffffc020454c:	00002617          	auipc	a2,0x2
ffffffffc0204550:	74460613          	addi	a2,a2,1860 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0204554:	17f00593          	li	a1,383
ffffffffc0204558:	00003517          	auipc	a0,0x3
ffffffffc020455c:	7b050513          	addi	a0,a0,1968 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204560:	eeffb0ef          	jal	ra,ffffffffc020044e <__panic>
    return listelm->next;
ffffffffc0204564:	649c                	ld	a5,8(s1)
ffffffffc0204566:	471d                	li	a4,7
    }

    list_entry_t *le = list_next(&(mm->mmap_list));

    for (i = 1; i <= step2; i++)
ffffffffc0204568:	1fb00593          	li	a1,507
    {
        assert(le != &(mm->mmap_list));
ffffffffc020456c:	16f48863          	beq	s1,a5,ffffffffc02046dc <vmm_init+0x248>
        struct vma_struct *mmap = le2vma(le, list_link);
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc0204570:	fe87b603          	ld	a2,-24(a5) # ffffffffffffefe8 <end+0x3fd46de4>
ffffffffc0204574:	ffe70693          	addi	a3,a4,-2
ffffffffc0204578:	10d61263          	bne	a2,a3,ffffffffc020467c <vmm_init+0x1e8>
ffffffffc020457c:	ff07b683          	ld	a3,-16(a5)
ffffffffc0204580:	0ed71e63          	bne	a4,a3,ffffffffc020467c <vmm_init+0x1e8>
    for (i = 1; i <= step2; i++)
ffffffffc0204584:	0715                	addi	a4,a4,5
ffffffffc0204586:	679c                	ld	a5,8(a5)
ffffffffc0204588:	feb712e3          	bne	a4,a1,ffffffffc020456c <vmm_init+0xd8>
ffffffffc020458c:	4a1d                	li	s4,7
ffffffffc020458e:	4415                	li	s0,5
        le = list_next(le);
    }

    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc0204590:	1f900a93          	li	s5,505
    {
        struct vma_struct *vma1 = find_vma(mm, i);
ffffffffc0204594:	85a2                	mv	a1,s0
ffffffffc0204596:	8526                	mv	a0,s1
ffffffffc0204598:	9fdff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
ffffffffc020459c:	892a                	mv	s2,a0
        assert(vma1 != NULL);
ffffffffc020459e:	16050f63          	beqz	a0,ffffffffc020471c <vmm_init+0x288>
        struct vma_struct *vma2 = find_vma(mm, i + 1);
ffffffffc02045a2:	00140593          	addi	a1,s0,1
ffffffffc02045a6:	8526                	mv	a0,s1
ffffffffc02045a8:	9edff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
ffffffffc02045ac:	89aa                	mv	s3,a0
        assert(vma2 != NULL);
ffffffffc02045ae:	14050763          	beqz	a0,ffffffffc02046fc <vmm_init+0x268>
        struct vma_struct *vma3 = find_vma(mm, i + 2);
ffffffffc02045b2:	85d2                	mv	a1,s4
ffffffffc02045b4:	8526                	mv	a0,s1
ffffffffc02045b6:	9dfff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
        assert(vma3 == NULL);
ffffffffc02045ba:	18051163          	bnez	a0,ffffffffc020473c <vmm_init+0x2a8>
        struct vma_struct *vma4 = find_vma(mm, i + 3);
ffffffffc02045be:	00340593          	addi	a1,s0,3
ffffffffc02045c2:	8526                	mv	a0,s1
ffffffffc02045c4:	9d1ff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
        assert(vma4 == NULL);
ffffffffc02045c8:	1a051a63          	bnez	a0,ffffffffc020477c <vmm_init+0x2e8>
        struct vma_struct *vma5 = find_vma(mm, i + 4);
ffffffffc02045cc:	00440593          	addi	a1,s0,4
ffffffffc02045d0:	8526                	mv	a0,s1
ffffffffc02045d2:	9c3ff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
        assert(vma5 == NULL);
ffffffffc02045d6:	18051363          	bnez	a0,ffffffffc020475c <vmm_init+0x2c8>

        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc02045da:	00893783          	ld	a5,8(s2)
ffffffffc02045de:	0a879f63          	bne	a5,s0,ffffffffc020469c <vmm_init+0x208>
ffffffffc02045e2:	01093783          	ld	a5,16(s2)
ffffffffc02045e6:	0b479b63          	bne	a5,s4,ffffffffc020469c <vmm_init+0x208>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc02045ea:	0089b783          	ld	a5,8(s3) # 40000008 <_binary_obj___user_cowtest_out_size+0x3fff3600>
ffffffffc02045ee:	0c879763          	bne	a5,s0,ffffffffc02046bc <vmm_init+0x228>
ffffffffc02045f2:	0109b783          	ld	a5,16(s3)
ffffffffc02045f6:	0d479363          	bne	a5,s4,ffffffffc02046bc <vmm_init+0x228>
    for (i = 5; i <= 5 * step2; i += 5)
ffffffffc02045fa:	0415                	addi	s0,s0,5
ffffffffc02045fc:	0a15                	addi	s4,s4,5
ffffffffc02045fe:	f9541be3          	bne	s0,s5,ffffffffc0204594 <vmm_init+0x100>
ffffffffc0204602:	4411                	li	s0,4
    }

    for (i = 4; i >= 0; i--)
ffffffffc0204604:	597d                	li	s2,-1
    {
        struct vma_struct *vma_below_5 = find_vma(mm, i);
ffffffffc0204606:	85a2                	mv	a1,s0
ffffffffc0204608:	8526                	mv	a0,s1
ffffffffc020460a:	98bff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
ffffffffc020460e:	0004059b          	sext.w	a1,s0
        if (vma_below_5 != NULL)
ffffffffc0204612:	c90d                	beqz	a0,ffffffffc0204644 <vmm_init+0x1b0>
        {
            cprintf("vma_below_5: i %x, start %x, end %x\n", i, vma_below_5->vm_start, vma_below_5->vm_end);
ffffffffc0204614:	6914                	ld	a3,16(a0)
ffffffffc0204616:	6510                	ld	a2,8(a0)
ffffffffc0204618:	00004517          	auipc	a0,0x4
ffffffffc020461c:	8c850513          	addi	a0,a0,-1848 # ffffffffc0207ee0 <default_pmm_manager+0x968>
ffffffffc0204620:	b75fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
        }
        assert(vma_below_5 == NULL);
ffffffffc0204624:	00004697          	auipc	a3,0x4
ffffffffc0204628:	8e468693          	addi	a3,a3,-1820 # ffffffffc0207f08 <default_pmm_manager+0x990>
ffffffffc020462c:	00002617          	auipc	a2,0x2
ffffffffc0204630:	66460613          	addi	a2,a2,1636 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0204634:	1a500593          	li	a1,421
ffffffffc0204638:	00003517          	auipc	a0,0x3
ffffffffc020463c:	6d050513          	addi	a0,a0,1744 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204640:	e0ffb0ef          	jal	ra,ffffffffc020044e <__panic>
    for (i = 4; i >= 0; i--)
ffffffffc0204644:	147d                	addi	s0,s0,-1
ffffffffc0204646:	fd2410e3          	bne	s0,s2,ffffffffc0204606 <vmm_init+0x172>
    }

    mm_destroy(mm);
ffffffffc020464a:	8526                	mv	a0,s1
ffffffffc020464c:	a59ff0ef          	jal	ra,ffffffffc02040a4 <mm_destroy>

    cprintf("check_vma_struct() succeeded!\n");
ffffffffc0204650:	00004517          	auipc	a0,0x4
ffffffffc0204654:	8d050513          	addi	a0,a0,-1840 # ffffffffc0207f20 <default_pmm_manager+0x9a8>
ffffffffc0204658:	b3dfb0ef          	jal	ra,ffffffffc0200194 <cprintf>
    cprintf("check_vmm() succeeded.\n");
ffffffffc020465c:	00004517          	auipc	a0,0x4
ffffffffc0204660:	8e450513          	addi	a0,a0,-1820 # ffffffffc0207f40 <default_pmm_manager+0x9c8>
ffffffffc0204664:	b31fb0ef          	jal	ra,ffffffffc0200194 <cprintf>
}
ffffffffc0204668:	7442                	ld	s0,48(sp)
ffffffffc020466a:	70e2                	ld	ra,56(sp)
ffffffffc020466c:	74a2                	ld	s1,40(sp)
ffffffffc020466e:	7902                	ld	s2,32(sp)
ffffffffc0204670:	69e2                	ld	s3,24(sp)
ffffffffc0204672:	6a42                	ld	s4,16(sp)
ffffffffc0204674:	6aa2                	ld	s5,8(sp)
ffffffffc0204676:	6121                	addi	sp,sp,64
    cow_check();
ffffffffc0204678:	a59fc06f          	j	ffffffffc02010d0 <cow_check>
        assert(mmap->vm_start == i * 5 && mmap->vm_end == i * 5 + 2);
ffffffffc020467c:	00003697          	auipc	a3,0x3
ffffffffc0204680:	77c68693          	addi	a3,a3,1916 # ffffffffc0207df8 <default_pmm_manager+0x880>
ffffffffc0204684:	00002617          	auipc	a2,0x2
ffffffffc0204688:	60c60613          	addi	a2,a2,1548 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020468c:	18900593          	li	a1,393
ffffffffc0204690:	00003517          	auipc	a0,0x3
ffffffffc0204694:	67850513          	addi	a0,a0,1656 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204698:	db7fb0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1->vm_start == i && vma1->vm_end == i + 2);
ffffffffc020469c:	00003697          	auipc	a3,0x3
ffffffffc02046a0:	7e468693          	addi	a3,a3,2020 # ffffffffc0207e80 <default_pmm_manager+0x908>
ffffffffc02046a4:	00002617          	auipc	a2,0x2
ffffffffc02046a8:	5ec60613          	addi	a2,a2,1516 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02046ac:	19a00593          	li	a1,410
ffffffffc02046b0:	00003517          	auipc	a0,0x3
ffffffffc02046b4:	65850513          	addi	a0,a0,1624 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc02046b8:	d97fb0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2->vm_start == i && vma2->vm_end == i + 2);
ffffffffc02046bc:	00003697          	auipc	a3,0x3
ffffffffc02046c0:	7f468693          	addi	a3,a3,2036 # ffffffffc0207eb0 <default_pmm_manager+0x938>
ffffffffc02046c4:	00002617          	auipc	a2,0x2
ffffffffc02046c8:	5cc60613          	addi	a2,a2,1484 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02046cc:	19b00593          	li	a1,411
ffffffffc02046d0:	00003517          	auipc	a0,0x3
ffffffffc02046d4:	63850513          	addi	a0,a0,1592 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc02046d8:	d77fb0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(le != &(mm->mmap_list));
ffffffffc02046dc:	00003697          	auipc	a3,0x3
ffffffffc02046e0:	70468693          	addi	a3,a3,1796 # ffffffffc0207de0 <default_pmm_manager+0x868>
ffffffffc02046e4:	00002617          	auipc	a2,0x2
ffffffffc02046e8:	5ac60613          	addi	a2,a2,1452 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02046ec:	18700593          	li	a1,391
ffffffffc02046f0:	00003517          	auipc	a0,0x3
ffffffffc02046f4:	61850513          	addi	a0,a0,1560 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc02046f8:	d57fb0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma2 != NULL);
ffffffffc02046fc:	00003697          	auipc	a3,0x3
ffffffffc0204700:	74468693          	addi	a3,a3,1860 # ffffffffc0207e40 <default_pmm_manager+0x8c8>
ffffffffc0204704:	00002617          	auipc	a2,0x2
ffffffffc0204708:	58c60613          	addi	a2,a2,1420 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020470c:	19200593          	li	a1,402
ffffffffc0204710:	00003517          	auipc	a0,0x3
ffffffffc0204714:	5f850513          	addi	a0,a0,1528 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204718:	d37fb0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma1 != NULL);
ffffffffc020471c:	00003697          	auipc	a3,0x3
ffffffffc0204720:	71468693          	addi	a3,a3,1812 # ffffffffc0207e30 <default_pmm_manager+0x8b8>
ffffffffc0204724:	00002617          	auipc	a2,0x2
ffffffffc0204728:	56c60613          	addi	a2,a2,1388 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020472c:	19000593          	li	a1,400
ffffffffc0204730:	00003517          	auipc	a0,0x3
ffffffffc0204734:	5d850513          	addi	a0,a0,1496 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204738:	d17fb0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma3 == NULL);
ffffffffc020473c:	00003697          	auipc	a3,0x3
ffffffffc0204740:	71468693          	addi	a3,a3,1812 # ffffffffc0207e50 <default_pmm_manager+0x8d8>
ffffffffc0204744:	00002617          	auipc	a2,0x2
ffffffffc0204748:	54c60613          	addi	a2,a2,1356 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020474c:	19400593          	li	a1,404
ffffffffc0204750:	00003517          	auipc	a0,0x3
ffffffffc0204754:	5b850513          	addi	a0,a0,1464 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204758:	cf7fb0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma5 == NULL);
ffffffffc020475c:	00003697          	auipc	a3,0x3
ffffffffc0204760:	71468693          	addi	a3,a3,1812 # ffffffffc0207e70 <default_pmm_manager+0x8f8>
ffffffffc0204764:	00002617          	auipc	a2,0x2
ffffffffc0204768:	52c60613          	addi	a2,a2,1324 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020476c:	19800593          	li	a1,408
ffffffffc0204770:	00003517          	auipc	a0,0x3
ffffffffc0204774:	59850513          	addi	a0,a0,1432 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204778:	cd7fb0ef          	jal	ra,ffffffffc020044e <__panic>
        assert(vma4 == NULL);
ffffffffc020477c:	00003697          	auipc	a3,0x3
ffffffffc0204780:	6e468693          	addi	a3,a3,1764 # ffffffffc0207e60 <default_pmm_manager+0x8e8>
ffffffffc0204784:	00002617          	auipc	a2,0x2
ffffffffc0204788:	50c60613          	addi	a2,a2,1292 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020478c:	19600593          	li	a1,406
ffffffffc0204790:	00003517          	auipc	a0,0x3
ffffffffc0204794:	57850513          	addi	a0,a0,1400 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc0204798:	cb7fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(mm != NULL);
ffffffffc020479c:	00003697          	auipc	a3,0x3
ffffffffc02047a0:	5f468693          	addi	a3,a3,1524 # ffffffffc0207d90 <default_pmm_manager+0x818>
ffffffffc02047a4:	00002617          	auipc	a2,0x2
ffffffffc02047a8:	4ec60613          	addi	a2,a2,1260 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc02047ac:	17000593          	li	a1,368
ffffffffc02047b0:	00003517          	auipc	a0,0x3
ffffffffc02047b4:	55850513          	addi	a0,a0,1368 # ffffffffc0207d08 <default_pmm_manager+0x790>
ffffffffc02047b8:	c97fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02047bc <user_mem_check>:
}
bool user_mem_check(struct mm_struct *mm, uintptr_t addr, size_t len, bool write)
{
ffffffffc02047bc:	7179                	addi	sp,sp,-48
ffffffffc02047be:	f022                	sd	s0,32(sp)
ffffffffc02047c0:	f406                	sd	ra,40(sp)
ffffffffc02047c2:	ec26                	sd	s1,24(sp)
ffffffffc02047c4:	e84a                	sd	s2,16(sp)
ffffffffc02047c6:	e44e                	sd	s3,8(sp)
ffffffffc02047c8:	e052                	sd	s4,0(sp)
ffffffffc02047ca:	842e                	mv	s0,a1
    if (mm != NULL)
ffffffffc02047cc:	c135                	beqz	a0,ffffffffc0204830 <user_mem_check+0x74>
    {
        if (!USER_ACCESS(addr, addr + len))
ffffffffc02047ce:	002007b7          	lui	a5,0x200
ffffffffc02047d2:	04f5e663          	bltu	a1,a5,ffffffffc020481e <user_mem_check+0x62>
ffffffffc02047d6:	00c584b3          	add	s1,a1,a2
ffffffffc02047da:	0495f263          	bgeu	a1,s1,ffffffffc020481e <user_mem_check+0x62>
ffffffffc02047de:	4785                	li	a5,1
ffffffffc02047e0:	07fe                	slli	a5,a5,0x1f
ffffffffc02047e2:	0297ee63          	bltu	a5,s1,ffffffffc020481e <user_mem_check+0x62>
ffffffffc02047e6:	892a                	mv	s2,a0
ffffffffc02047e8:	89b6                	mv	s3,a3
            {
                return 0;
            }
            if (write && (vma->vm_flags & VM_STACK))
            {
                if (start < vma->vm_start + PGSIZE)
ffffffffc02047ea:	6a05                	lui	s4,0x1
ffffffffc02047ec:	a821                	j	ffffffffc0204804 <user_mem_check+0x48>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc02047ee:	0027f693          	andi	a3,a5,2
                if (start < vma->vm_start + PGSIZE)
ffffffffc02047f2:	9752                	add	a4,a4,s4
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc02047f4:	8ba1                	andi	a5,a5,8
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc02047f6:	c685                	beqz	a3,ffffffffc020481e <user_mem_check+0x62>
            if (write && (vma->vm_flags & VM_STACK))
ffffffffc02047f8:	c399                	beqz	a5,ffffffffc02047fe <user_mem_check+0x42>
                if (start < vma->vm_start + PGSIZE)
ffffffffc02047fa:	02e46263          	bltu	s0,a4,ffffffffc020481e <user_mem_check+0x62>
                { // check stack start & size
                    return 0;
                }
            }
            start = vma->vm_end;
ffffffffc02047fe:	6900                	ld	s0,16(a0)
        while (start < end)
ffffffffc0204800:	04947663          	bgeu	s0,s1,ffffffffc020484c <user_mem_check+0x90>
            if ((vma = find_vma(mm, start)) == NULL || start < vma->vm_start)
ffffffffc0204804:	85a2                	mv	a1,s0
ffffffffc0204806:	854a                	mv	a0,s2
ffffffffc0204808:	f8cff0ef          	jal	ra,ffffffffc0203f94 <find_vma>
ffffffffc020480c:	c909                	beqz	a0,ffffffffc020481e <user_mem_check+0x62>
ffffffffc020480e:	6518                	ld	a4,8(a0)
ffffffffc0204810:	00e46763          	bltu	s0,a4,ffffffffc020481e <user_mem_check+0x62>
            if (!(vma->vm_flags & ((write) ? VM_WRITE : VM_READ)))
ffffffffc0204814:	4d1c                	lw	a5,24(a0)
ffffffffc0204816:	fc099ce3          	bnez	s3,ffffffffc02047ee <user_mem_check+0x32>
ffffffffc020481a:	8b85                	andi	a5,a5,1
ffffffffc020481c:	f3ed                	bnez	a5,ffffffffc02047fe <user_mem_check+0x42>
            return 0;
ffffffffc020481e:	4501                	li	a0,0
        }
        return 1;
    }
    return KERN_ACCESS(addr, addr + len);
}
ffffffffc0204820:	70a2                	ld	ra,40(sp)
ffffffffc0204822:	7402                	ld	s0,32(sp)
ffffffffc0204824:	64e2                	ld	s1,24(sp)
ffffffffc0204826:	6942                	ld	s2,16(sp)
ffffffffc0204828:	69a2                	ld	s3,8(sp)
ffffffffc020482a:	6a02                	ld	s4,0(sp)
ffffffffc020482c:	6145                	addi	sp,sp,48
ffffffffc020482e:	8082                	ret
    return KERN_ACCESS(addr, addr + len);
ffffffffc0204830:	c02007b7          	lui	a5,0xc0200
ffffffffc0204834:	4501                	li	a0,0
ffffffffc0204836:	fef5e5e3          	bltu	a1,a5,ffffffffc0204820 <user_mem_check+0x64>
ffffffffc020483a:	962e                	add	a2,a2,a1
ffffffffc020483c:	fec5f2e3          	bgeu	a1,a2,ffffffffc0204820 <user_mem_check+0x64>
ffffffffc0204840:	c8000537          	lui	a0,0xc8000
ffffffffc0204844:	0505                	addi	a0,a0,1
ffffffffc0204846:	00a63533          	sltu	a0,a2,a0
ffffffffc020484a:	bfd9                	j	ffffffffc0204820 <user_mem_check+0x64>
        return 1;
ffffffffc020484c:	4505                	li	a0,1
ffffffffc020484e:	bfc9                	j	ffffffffc0204820 <user_mem_check+0x64>

ffffffffc0204850 <copy_to_user>:
{
ffffffffc0204850:	7119                	addi	sp,sp,-128
ffffffffc0204852:	f8a2                	sd	s0,112(sp)
ffffffffc0204854:	f4a6                	sd	s1,104(sp)
ffffffffc0204856:	f0ca                	sd	s2,96(sp)
ffffffffc0204858:	ecce                	sd	s3,88(sp)
ffffffffc020485a:	fc86                	sd	ra,120(sp)
ffffffffc020485c:	e8d2                	sd	s4,80(sp)
ffffffffc020485e:	e4d6                	sd	s5,72(sp)
ffffffffc0204860:	e0da                	sd	s6,64(sp)
ffffffffc0204862:	fc5e                	sd	s7,56(sp)
ffffffffc0204864:	f862                	sd	s8,48(sp)
ffffffffc0204866:	f466                	sd	s9,40(sp)
ffffffffc0204868:	f06a                	sd	s10,32(sp)
ffffffffc020486a:	ec6e                	sd	s11,24(sp)
ffffffffc020486c:	892a                	mv	s2,a0
ffffffffc020486e:	89ae                	mv	s3,a1
ffffffffc0204870:	84b2                	mv	s1,a2
ffffffffc0204872:	8436                	mv	s0,a3
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204874:	100027f3          	csrr	a5,sstatus
ffffffffc0204878:	8b89                	andi	a5,a5,2
    bool ok = user_mem_check(mm, (uintptr_t)dst, len, 1);
ffffffffc020487a:	8dae                	mv	s11,a1
ffffffffc020487c:	0e079963          	bnez	a5,ffffffffc020496e <copy_to_user+0x11e>
ffffffffc0204880:	4685                	li	a3,1
ffffffffc0204882:	8622                	mv	a2,s0
ffffffffc0204884:	f39ff0ef          	jal	ra,ffffffffc02047bc <user_mem_check>
ffffffffc0204888:	e02a                	sd	a0,0(sp)
    if (!ok)
ffffffffc020488a:	c171                	beqz	a0,ffffffffc020494e <copy_to_user+0xfe>
    return 0;
ffffffffc020488c:	e402                	sd	zero,8(sp)
    if (mm == NULL)
ffffffffc020488e:	10090063          	beqz	s2,ffffffffc020498e <copy_to_user+0x13e>
    while (len != 0)
ffffffffc0204892:	cc45                	beqz	s0,ffffffffc020494a <copy_to_user+0xfa>
        size_t offset = addr & (PGSIZE - 1);
ffffffffc0204894:	6a05                	lui	s4,0x1
ffffffffc0204896:	59fd                	li	s3,-1
        if (pte == NULL || (*pte & (PTE_V | PTE_U)) != (PTE_V | PTE_U))
ffffffffc0204898:	4ac5                	li	s5,17
        size_t offset = addr & (PGSIZE - 1);
ffffffffc020489a:	fffa0b13          	addi	s6,s4,-1 # fff <_binary_obj___user_faultread_out_size-0x8bb9>
    if (PPN(pa) >= npage)
ffffffffc020489e:	000b4c97          	auipc	s9,0xb4
ffffffffc02048a2:	922c8c93          	addi	s9,s9,-1758 # ffffffffc02b81c0 <npage>
    return &pages[PPN(pa) - nbase];
ffffffffc02048a6:	00004c17          	auipc	s8,0x4
ffffffffc02048aa:	d62c0c13          	addi	s8,s8,-670 # ffffffffc0208608 <nbase>
    return KADDR(page2pa(page));
ffffffffc02048ae:	00c9d993          	srli	s3,s3,0xc
ffffffffc02048b2:	000b4b97          	auipc	s7,0xb4
ffffffffc02048b6:	92eb8b93          	addi	s7,s7,-1746 # ffffffffc02b81e0 <va_pa_offset>
ffffffffc02048ba:	a8a9                	j	ffffffffc0204914 <copy_to_user+0xc4>
        if (!(*pte & PTE_W))
ffffffffc02048bc:	0047f713          	andi	a4,a5,4
ffffffffc02048c0:	c741                	beqz	a4,ffffffffc0204948 <copy_to_user+0xf8>
        size_t offset = addr & (PGSIZE - 1);
ffffffffc02048c2:	016df533          	and	a0,s11,s6
        size_t count = PGSIZE - offset;
ffffffffc02048c6:	40aa0d33          	sub	s10,s4,a0
        if (count > len)
ffffffffc02048ca:	01a47363          	bgeu	s0,s10,ffffffffc02048d0 <copy_to_user+0x80>
ffffffffc02048ce:	8d22                	mv	s10,s0
    if (!(pte & PTE_V))
ffffffffc02048d0:	0017f713          	andi	a4,a5,1
ffffffffc02048d4:	c379                	beqz	a4,ffffffffc020499a <copy_to_user+0x14a>
    if (PPN(pa) >= npage)
ffffffffc02048d6:	000cb703          	ld	a4,0(s9)
    return pa2page(PTE_ADDR(pte));
ffffffffc02048da:	078a                	slli	a5,a5,0x2
ffffffffc02048dc:	83b1                	srli	a5,a5,0xc
    if (PPN(pa) >= npage)
ffffffffc02048de:	0ee7f663          	bgeu	a5,a4,ffffffffc02049ca <copy_to_user+0x17a>
    return &pages[PPN(pa) - nbase];
ffffffffc02048e2:	000c3583          	ld	a1,0(s8)
ffffffffc02048e6:	40b786b3          	sub	a3,a5,a1
ffffffffc02048ea:	069a                	slli	a3,a3,0x6
    return page - pages + nbase;
ffffffffc02048ec:	8699                	srai	a3,a3,0x6
ffffffffc02048ee:	96ae                	add	a3,a3,a1
    return KADDR(page2pa(page));
ffffffffc02048f0:	0136f7b3          	and	a5,a3,s3
    return page2ppn(page) << PGSHIFT;
ffffffffc02048f4:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02048f6:	0ae7fe63          	bgeu	a5,a4,ffffffffc02049b2 <copy_to_user+0x162>
ffffffffc02048fa:	000bb783          	ld	a5,0(s7)
        memcpy((char *)page2kva(pte2page(*pte)) + offset, input, count);
ffffffffc02048fe:	85a6                	mv	a1,s1
ffffffffc0204900:	866a                	mv	a2,s10
ffffffffc0204902:	96be                	add	a3,a3,a5
ffffffffc0204904:	9536                	add	a0,a0,a3
        len -= count;
ffffffffc0204906:	41a40433          	sub	s0,s0,s10
        memcpy((char *)page2kva(pte2page(*pte)) + offset, input, count);
ffffffffc020490a:	12b010ef          	jal	ra,ffffffffc0206234 <memcpy>
        addr += count;
ffffffffc020490e:	9dea                	add	s11,s11,s10
        input += count;
ffffffffc0204910:	94ea                	add	s1,s1,s10
    while (len != 0)
ffffffffc0204912:	cc05                	beqz	s0,ffffffffc020494a <copy_to_user+0xfa>
        pte_t *pte = get_pte(mm->pgdir, addr, 0);
ffffffffc0204914:	01893503          	ld	a0,24(s2)
ffffffffc0204918:	4601                	li	a2,0
ffffffffc020491a:	85ee                	mv	a1,s11
ffffffffc020491c:	ce5fd0ef          	jal	ra,ffffffffc0202600 <get_pte>
ffffffffc0204920:	8d2a                	mv	s10,a0
        if (pte == NULL || (*pte & (PTE_V | PTE_U)) != (PTE_V | PTE_U))
ffffffffc0204922:	c11d                	beqz	a0,ffffffffc0204948 <copy_to_user+0xf8>
ffffffffc0204924:	611c                	ld	a5,0(a0)
ffffffffc0204926:	0117f693          	andi	a3,a5,17
ffffffffc020492a:	01569f63          	bne	a3,s5,ffffffffc0204948 <copy_to_user+0xf8>
        if ((*pte & PTE_COW) && cow_resolve(mm, addr) != 0)
ffffffffc020492e:	1007f693          	andi	a3,a5,256
ffffffffc0204932:	d6c9                	beqz	a3,ffffffffc02048bc <copy_to_user+0x6c>
ffffffffc0204934:	85ee                	mv	a1,s11
ffffffffc0204936:	854a                	mv	a0,s2
ffffffffc0204938:	97fff0ef          	jal	ra,ffffffffc02042b6 <cow_resolve>
ffffffffc020493c:	e511                	bnez	a0,ffffffffc0204948 <copy_to_user+0xf8>
        if (!(*pte & PTE_W))
ffffffffc020493e:	000d3783          	ld	a5,0(s10)
ffffffffc0204942:	0047f713          	andi	a4,a5,4
ffffffffc0204946:	ff35                	bnez	a4,ffffffffc02048c2 <copy_to_user+0x72>
            ok = 0;
ffffffffc0204948:	e002                	sd	zero,0(sp)
    if (flag)
ffffffffc020494a:	67a2                	ld	a5,8(sp)
ffffffffc020494c:	eb9d                	bnez	a5,ffffffffc0204982 <copy_to_user+0x132>
}
ffffffffc020494e:	70e6                	ld	ra,120(sp)
ffffffffc0204950:	7446                	ld	s0,112(sp)
ffffffffc0204952:	6502                	ld	a0,0(sp)
ffffffffc0204954:	74a6                	ld	s1,104(sp)
ffffffffc0204956:	7906                	ld	s2,96(sp)
ffffffffc0204958:	69e6                	ld	s3,88(sp)
ffffffffc020495a:	6a46                	ld	s4,80(sp)
ffffffffc020495c:	6aa6                	ld	s5,72(sp)
ffffffffc020495e:	6b06                	ld	s6,64(sp)
ffffffffc0204960:	7be2                	ld	s7,56(sp)
ffffffffc0204962:	7c42                	ld	s8,48(sp)
ffffffffc0204964:	7ca2                	ld	s9,40(sp)
ffffffffc0204966:	7d02                	ld	s10,32(sp)
ffffffffc0204968:	6de2                	ld	s11,24(sp)
ffffffffc020496a:	6109                	addi	sp,sp,128
ffffffffc020496c:	8082                	ret
        intr_disable();
ffffffffc020496e:	806fc0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    bool ok = user_mem_check(mm, (uintptr_t)dst, len, 1);
ffffffffc0204972:	4685                	li	a3,1
ffffffffc0204974:	8622                	mv	a2,s0
ffffffffc0204976:	85ce                	mv	a1,s3
ffffffffc0204978:	854a                	mv	a0,s2
ffffffffc020497a:	e43ff0ef          	jal	ra,ffffffffc02047bc <user_mem_check>
ffffffffc020497e:	e02a                	sd	a0,0(sp)
    if (!ok)
ffffffffc0204980:	e501                	bnez	a0,ffffffffc0204988 <copy_to_user+0x138>
        intr_enable();
ffffffffc0204982:	fedfb0ef          	jal	ra,ffffffffc020096e <intr_enable>
    return ok;
ffffffffc0204986:	b7e1                	j	ffffffffc020494e <copy_to_user+0xfe>
        return 1;
ffffffffc0204988:	4785                	li	a5,1
ffffffffc020498a:	e43e                	sd	a5,8(sp)
ffffffffc020498c:	b709                	j	ffffffffc020488e <copy_to_user+0x3e>
        memcpy(dst, src, len);
ffffffffc020498e:	8622                	mv	a2,s0
ffffffffc0204990:	85a6                	mv	a1,s1
ffffffffc0204992:	854e                	mv	a0,s3
ffffffffc0204994:	0a1010ef          	jal	ra,ffffffffc0206234 <memcpy>
        goto out;
ffffffffc0204998:	bf4d                	j	ffffffffc020494a <copy_to_user+0xfa>
        panic("pte2page called with invalid pte");
ffffffffc020499a:	00002617          	auipc	a2,0x2
ffffffffc020499e:	2ae60613          	addi	a2,a2,686 # ffffffffc0206c48 <commands+0x790>
ffffffffc02049a2:	07f00593          	li	a1,127
ffffffffc02049a6:	00002517          	auipc	a0,0x2
ffffffffc02049aa:	26a50513          	addi	a0,a0,618 # ffffffffc0206c10 <commands+0x758>
ffffffffc02049ae:	aa1fb0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc02049b2:	00002617          	auipc	a2,0x2
ffffffffc02049b6:	30e60613          	addi	a2,a2,782 # ffffffffc0206cc0 <commands+0x808>
ffffffffc02049ba:	07100593          	li	a1,113
ffffffffc02049be:	00002517          	auipc	a0,0x2
ffffffffc02049c2:	25250513          	addi	a0,a0,594 # ffffffffc0206c10 <commands+0x758>
ffffffffc02049c6:	a89fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc02049ca:	00002617          	auipc	a2,0x2
ffffffffc02049ce:	22660613          	addi	a2,a2,550 # ffffffffc0206bf0 <commands+0x738>
ffffffffc02049d2:	06900593          	li	a1,105
ffffffffc02049d6:	00002517          	auipc	a0,0x2
ffffffffc02049da:	23a50513          	addi	a0,a0,570 # ffffffffc0206c10 <commands+0x758>
ffffffffc02049de:	a71fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02049e2 <kernel_thread_entry>:
.text
.globl kernel_thread_entry
kernel_thread_entry:        # void kernel_thread(void)
	move a0, s1
ffffffffc02049e2:	8526                	mv	a0,s1
	jalr s0
ffffffffc02049e4:	9402                	jalr	s0

	jal do_exit
ffffffffc02049e6:	6e0000ef          	jal	ra,ffffffffc02050c6 <do_exit>

ffffffffc02049ea <alloc_proc>:

//lab5 function2 MY CODE:2413340 更新 alloc_proc
// alloc_proc - 分配并初始化一个 PCB，所有字段先置于安全初值。
static struct proc_struct *
alloc_proc(void)
{
ffffffffc02049ea:	1141                	addi	sp,sp,-16
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc02049ec:	10800513          	li	a0,264
{
ffffffffc02049f0:	e022                	sd	s0,0(sp)
ffffffffc02049f2:	e406                	sd	ra,8(sp)
    struct proc_struct *proc = kmalloc(sizeof(struct proc_struct));
ffffffffc02049f4:	973fd0ef          	jal	ra,ffffffffc0202366 <kmalloc>
ffffffffc02049f8:	842a                	mv	s0,a0
    if (proc != NULL)
ffffffffc02049fa:	c921                	beqz	a0,ffffffffc0204a4a <alloc_proc+0x60>
    {
        memset(proc, 0, sizeof(struct proc_struct));
ffffffffc02049fc:	10800613          	li	a2,264
ffffffffc0204a00:	4581                	li	a1,0
ffffffffc0204a02:	021010ef          	jal	ra,ffffffffc0206222 <memset>
        proc->state = PROC_UNINIT;
ffffffffc0204a06:	57fd                	li	a5,-1
ffffffffc0204a08:	1782                	slli	a5,a5,0x20
ffffffffc0204a0a:	e01c                	sd	a5,0(s0)
        proc->kstack = 0;
        proc->need_resched = 0;
        proc->parent = NULL;
        proc->mm = NULL;
        // 内核线程共享内核地址空间，因此初始页表指向内核页表。
        proc->pgdir = boot_pgdir_pa;
ffffffffc0204a0c:	000b3797          	auipc	a5,0xb3
ffffffffc0204a10:	7a47b783          	ld	a5,1956(a5) # ffffffffc02b81b0 <boot_pgdir_pa>
        proc->runs = 0;
ffffffffc0204a14:	00042423          	sw	zero,8(s0)
        proc->kstack = 0;
ffffffffc0204a18:	00043823          	sd	zero,16(s0)
        proc->need_resched = 0;
ffffffffc0204a1c:	00043c23          	sd	zero,24(s0)
        proc->parent = NULL;
ffffffffc0204a20:	02043023          	sd	zero,32(s0)
        proc->mm = NULL;
ffffffffc0204a24:	02043423          	sd	zero,40(s0)
        proc->pgdir = boot_pgdir_pa;
ffffffffc0204a28:	f45c                	sd	a5,168(s0)
        proc->tf = NULL;
ffffffffc0204a2a:	0a043023          	sd	zero,160(s0)
        proc->flags = 0;
ffffffffc0204a2e:	0a042823          	sw	zero,176(s0)
        proc->exit_code = 0;
ffffffffc0204a32:	0e043423          	sd	zero,232(s0)
        proc->wait_state = 0;
        proc->cptr = proc->optr = proc->yptr = NULL;
ffffffffc0204a36:	0e043823          	sd	zero,240(s0)
ffffffffc0204a3a:	0e043c23          	sd	zero,248(s0)
ffffffffc0204a3e:	10043023          	sd	zero,256(s0)
        proc->context.ra = 0;
ffffffffc0204a42:	02043823          	sd	zero,48(s0)
        proc->context.sp = 0;
ffffffffc0204a46:	02043c23          	sd	zero,56(s0)
    }
    return proc;
}
ffffffffc0204a4a:	60a2                	ld	ra,8(sp)
ffffffffc0204a4c:	8522                	mv	a0,s0
ffffffffc0204a4e:	6402                	ld	s0,0(sp)
ffffffffc0204a50:	0141                	addi	sp,sp,16
ffffffffc0204a52:	8082                	ret

ffffffffc0204a54 <forkret>:
// NOTE: the addr of forkret is setted in copy_thread function
//       after switch_to, the current proc will execute here.
static void
forkret(void)
{
    forkrets(current->tf);
ffffffffc0204a54:	000b3797          	auipc	a5,0xb3
ffffffffc0204a58:	7947b783          	ld	a5,1940(a5) # ffffffffc02b81e8 <current>
ffffffffc0204a5c:	73c8                	ld	a0,160(a5)
ffffffffc0204a5e:	cc8fc06f          	j	ffffffffc0200f26 <forkrets>

ffffffffc0204a62 <put_pgdir>:
    return pa2page(PADDR(kva));
ffffffffc0204a62:	6d14                	ld	a3,24(a0)
}

// put_pgdir - free the memory space of PDT
static void
put_pgdir(struct mm_struct *mm)
{
ffffffffc0204a64:	1141                	addi	sp,sp,-16
ffffffffc0204a66:	e406                	sd	ra,8(sp)
ffffffffc0204a68:	c02007b7          	lui	a5,0xc0200
ffffffffc0204a6c:	02f6ee63          	bltu	a3,a5,ffffffffc0204aa8 <put_pgdir+0x46>
ffffffffc0204a70:	000b3517          	auipc	a0,0xb3
ffffffffc0204a74:	77053503          	ld	a0,1904(a0) # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0204a78:	8e89                	sub	a3,a3,a0
    if (PPN(pa) >= npage)
ffffffffc0204a7a:	82b1                	srli	a3,a3,0xc
ffffffffc0204a7c:	000b3797          	auipc	a5,0xb3
ffffffffc0204a80:	7447b783          	ld	a5,1860(a5) # ffffffffc02b81c0 <npage>
ffffffffc0204a84:	02f6fe63          	bgeu	a3,a5,ffffffffc0204ac0 <put_pgdir+0x5e>
    return &pages[PPN(pa) - nbase];
ffffffffc0204a88:	00004517          	auipc	a0,0x4
ffffffffc0204a8c:	b8053503          	ld	a0,-1152(a0) # ffffffffc0208608 <nbase>
    free_page(kva2page(mm->pgdir));
}
ffffffffc0204a90:	60a2                	ld	ra,8(sp)
ffffffffc0204a92:	8e89                	sub	a3,a3,a0
ffffffffc0204a94:	069a                	slli	a3,a3,0x6
    free_page(kva2page(mm->pgdir));
ffffffffc0204a96:	000b3517          	auipc	a0,0xb3
ffffffffc0204a9a:	73253503          	ld	a0,1842(a0) # ffffffffc02b81c8 <pages>
ffffffffc0204a9e:	4585                	li	a1,1
ffffffffc0204aa0:	9536                	add	a0,a0,a3
}
ffffffffc0204aa2:	0141                	addi	sp,sp,16
    free_page(kva2page(mm->pgdir));
ffffffffc0204aa4:	ae3fd06f          	j	ffffffffc0202586 <free_pages>
    return pa2page(PADDR(kva));
ffffffffc0204aa8:	00002617          	auipc	a2,0x2
ffffffffc0204aac:	17860613          	addi	a2,a2,376 # ffffffffc0206c20 <commands+0x768>
ffffffffc0204ab0:	07700593          	li	a1,119
ffffffffc0204ab4:	00002517          	auipc	a0,0x2
ffffffffc0204ab8:	15c50513          	addi	a0,a0,348 # ffffffffc0206c10 <commands+0x758>
ffffffffc0204abc:	993fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("pa2page called with invalid pa");
ffffffffc0204ac0:	00002617          	auipc	a2,0x2
ffffffffc0204ac4:	13060613          	addi	a2,a2,304 # ffffffffc0206bf0 <commands+0x738>
ffffffffc0204ac8:	06900593          	li	a1,105
ffffffffc0204acc:	00002517          	auipc	a0,0x2
ffffffffc0204ad0:	14450513          	addi	a0,a0,324 # ffffffffc0206c10 <commands+0x758>
ffffffffc0204ad4:	97bfb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204ad8 <do_fork>:


//lab5 function3 MY CODE:2413340
// do_fork - 基于当前进程创建新进程/线程。
int do_fork(uint32_t clone_flags, uintptr_t stack, struct trapframe *tf)
{
ffffffffc0204ad8:	7119                	addi	sp,sp,-128
ffffffffc0204ada:	f0ca                	sd	s2,96(sp)
    int ret = -E_NO_FREE_PROC;
    struct proc_struct *proc;

    if (nr_process >= MAX_PROCESS)
ffffffffc0204adc:	000b3917          	auipc	s2,0xb3
ffffffffc0204ae0:	72490913          	addi	s2,s2,1828 # ffffffffc02b8200 <nr_process>
ffffffffc0204ae4:	00092703          	lw	a4,0(s2)
{
ffffffffc0204ae8:	fc86                	sd	ra,120(sp)
ffffffffc0204aea:	f8a2                	sd	s0,112(sp)
ffffffffc0204aec:	f4a6                	sd	s1,104(sp)
ffffffffc0204aee:	ecce                	sd	s3,88(sp)
ffffffffc0204af0:	e8d2                	sd	s4,80(sp)
ffffffffc0204af2:	e4d6                	sd	s5,72(sp)
ffffffffc0204af4:	e0da                	sd	s6,64(sp)
ffffffffc0204af6:	fc5e                	sd	s7,56(sp)
ffffffffc0204af8:	f862                	sd	s8,48(sp)
ffffffffc0204afa:	f466                	sd	s9,40(sp)
ffffffffc0204afc:	f06a                	sd	s10,32(sp)
ffffffffc0204afe:	ec6e                	sd	s11,24(sp)
    if (nr_process >= MAX_PROCESS)
ffffffffc0204b00:	6785                	lui	a5,0x1
ffffffffc0204b02:	34f75763          	bge	a4,a5,ffffffffc0204e50 <do_fork+0x378>
ffffffffc0204b06:	8a2a                	mv	s4,a0
ffffffffc0204b08:	89ae                	mv	s3,a1
ffffffffc0204b0a:	8432                	mv	s0,a2
    {
        goto fork_out;
    }

    ret = -E_NO_MEM;
    if ((proc = alloc_proc()) == NULL)
ffffffffc0204b0c:	edfff0ef          	jal	ra,ffffffffc02049ea <alloc_proc>
ffffffffc0204b10:	84aa                	mv	s1,a0
ffffffffc0204b12:	32050863          	beqz	a0,ffffffffc0204e42 <do_fork+0x36a>
    {
        goto fork_out;
    }
    proc->parent = current;
ffffffffc0204b16:	000b3c17          	auipc	s8,0xb3
ffffffffc0204b1a:	6d2c0c13          	addi	s8,s8,1746 # ffffffffc02b81e8 <current>
ffffffffc0204b1e:	000c3783          	ld	a5,0(s8)
    assert(current->wait_state == 0);
ffffffffc0204b22:	0ec7a703          	lw	a4,236(a5) # 10ec <_binary_obj___user_faultread_out_size-0x8acc>
    proc->parent = current;
ffffffffc0204b26:	f11c                	sd	a5,32(a0)
    assert(current->wait_state == 0);
ffffffffc0204b28:	36071163          	bnez	a4,ffffffffc0204e8a <do_fork+0x3b2>
    struct Page *page = alloc_pages(KSTACKPAGE);
ffffffffc0204b2c:	4509                	li	a0,2
ffffffffc0204b2e:	a1bfd0ef          	jal	ra,ffffffffc0202548 <alloc_pages>
    if (page != NULL)
ffffffffc0204b32:	30050563          	beqz	a0,ffffffffc0204e3c <do_fork+0x364>
    return page - pages + nbase;
ffffffffc0204b36:	000b3a97          	auipc	s5,0xb3
ffffffffc0204b3a:	692a8a93          	addi	s5,s5,1682 # ffffffffc02b81c8 <pages>
ffffffffc0204b3e:	000ab683          	ld	a3,0(s5)
ffffffffc0204b42:	00004b17          	auipc	s6,0x4
ffffffffc0204b46:	ac6b0b13          	addi	s6,s6,-1338 # ffffffffc0208608 <nbase>
ffffffffc0204b4a:	000b3783          	ld	a5,0(s6)
ffffffffc0204b4e:	40d506b3          	sub	a3,a0,a3
    return KADDR(page2pa(page));
ffffffffc0204b52:	000b3b97          	auipc	s7,0xb3
ffffffffc0204b56:	66eb8b93          	addi	s7,s7,1646 # ffffffffc02b81c0 <npage>
    return page - pages + nbase;
ffffffffc0204b5a:	8699                	srai	a3,a3,0x6
    return KADDR(page2pa(page));
ffffffffc0204b5c:	5d7d                	li	s10,-1
ffffffffc0204b5e:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc0204b62:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc0204b64:	00cd5d13          	srli	s10,s10,0xc
ffffffffc0204b68:	01a6f633          	and	a2,a3,s10
    return page2ppn(page) << PGSHIFT;
ffffffffc0204b6c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204b6e:	32e67e63          	bgeu	a2,a4,ffffffffc0204eaa <do_fork+0x3d2>
    struct mm_struct *mm, *oldmm = current->mm;
ffffffffc0204b72:	000c3603          	ld	a2,0(s8)
ffffffffc0204b76:	000b3c17          	auipc	s8,0xb3
ffffffffc0204b7a:	66ac0c13          	addi	s8,s8,1642 # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0204b7e:	000c3703          	ld	a4,0(s8)
ffffffffc0204b82:	02863d83          	ld	s11,40(a2)
ffffffffc0204b86:	96ba                	add	a3,a3,a4
        proc->kstack = (uintptr_t)page2kva(page);
ffffffffc0204b88:	e894                	sd	a3,16(s1)
    if (oldmm == NULL)
ffffffffc0204b8a:	020d8563          	beqz	s11,ffffffffc0204bb4 <do_fork+0xdc>
    if (clone_flags & CLONE_VM)
ffffffffc0204b8e:	100a7a13          	andi	s4,s4,256
ffffffffc0204b92:	1c0a0163          	beqz	s4,ffffffffc0204d54 <do_fork+0x27c>
}

static inline int
mm_count_inc(struct mm_struct *mm)
{
    mm->mm_count += 1;
ffffffffc0204b96:	030da603          	lw	a2,48(s11)
        proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204b9a:	018db783          	ld	a5,24(s11)
ffffffffc0204b9e:	c02005b7          	lui	a1,0xc0200
ffffffffc0204ba2:	2605                	addiw	a2,a2,1
ffffffffc0204ba4:	02cda823          	sw	a2,48(s11)
        proc->mm = mm;
ffffffffc0204ba8:	03b4b423          	sd	s11,40(s1)
        proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204bac:	34b7e463          	bltu	a5,a1,ffffffffc0204ef4 <do_fork+0x41c>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204bb0:	8f99                	sub	a5,a5,a4
ffffffffc0204bb2:	f4dc                	sd	a5,168(s1)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204bb4:	6789                	lui	a5,0x2
ffffffffc0204bb6:	ee078793          	addi	a5,a5,-288 # 1ee0 <_binary_obj___user_faultread_out_size-0x7cd8>
ffffffffc0204bba:	96be                	add	a3,a3,a5
    *(proc->tf) = *tf;
ffffffffc0204bbc:	8622                	mv	a2,s0
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204bbe:	f0d4                	sd	a3,160(s1)
    *(proc->tf) = *tf;
ffffffffc0204bc0:	87b6                	mv	a5,a3
ffffffffc0204bc2:	12040893          	addi	a7,s0,288
ffffffffc0204bc6:	00063803          	ld	a6,0(a2)
ffffffffc0204bca:	6608                	ld	a0,8(a2)
ffffffffc0204bcc:	6a0c                	ld	a1,16(a2)
ffffffffc0204bce:	6e18                	ld	a4,24(a2)
ffffffffc0204bd0:	0107b023          	sd	a6,0(a5)
ffffffffc0204bd4:	e788                	sd	a0,8(a5)
ffffffffc0204bd6:	eb8c                	sd	a1,16(a5)
ffffffffc0204bd8:	ef98                	sd	a4,24(a5)
ffffffffc0204bda:	02060613          	addi	a2,a2,32
ffffffffc0204bde:	02078793          	addi	a5,a5,32
ffffffffc0204be2:	ff1612e3          	bne	a2,a7,ffffffffc0204bc6 <do_fork+0xee>
    proc->tf->gpr.a0 = 0;
ffffffffc0204be6:	0406b823          	sd	zero,80(a3)
    proc->tf->gpr.sp = (esp == 0) ? (uintptr_t)proc->tf : esp;
ffffffffc0204bea:	12098f63          	beqz	s3,ffffffffc0204d28 <do_fork+0x250>
ffffffffc0204bee:	0136b823          	sd	s3,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc0204bf2:	00000797          	auipc	a5,0x0
ffffffffc0204bf6:	e6278793          	addi	a5,a5,-414 # ffffffffc0204a54 <forkret>
ffffffffc0204bfa:	f89c                	sd	a5,48(s1)
    proc->context.sp = (uintptr_t)proc->tf;
ffffffffc0204bfc:	fc94                	sd	a3,56(s1)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204bfe:	100027f3          	csrr	a5,sstatus
ffffffffc0204c02:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204c04:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204c06:	14079063          	bnez	a5,ffffffffc0204d46 <do_fork+0x26e>
    if (++last_pid >= MAX_PID)
ffffffffc0204c0a:	000af817          	auipc	a6,0xaf
ffffffffc0204c0e:	14680813          	addi	a6,a6,326 # ffffffffc02b3d50 <last_pid.1>
ffffffffc0204c12:	00082783          	lw	a5,0(a6)
ffffffffc0204c16:	6709                	lui	a4,0x2
ffffffffc0204c18:	0017851b          	addiw	a0,a5,1
ffffffffc0204c1c:	00a82023          	sw	a0,0(a6)
ffffffffc0204c20:	08e55d63          	bge	a0,a4,ffffffffc0204cba <do_fork+0x1e2>
    if (last_pid >= next_safe)
ffffffffc0204c24:	000af317          	auipc	t1,0xaf
ffffffffc0204c28:	13030313          	addi	t1,t1,304 # ffffffffc02b3d54 <next_safe.0>
ffffffffc0204c2c:	00032783          	lw	a5,0(t1)
ffffffffc0204c30:	000b3417          	auipc	s0,0xb3
ffffffffc0204c34:	54040413          	addi	s0,s0,1344 # ffffffffc02b8170 <proc_list>
ffffffffc0204c38:	08f55963          	bge	a0,a5,ffffffffc0204cca <do_fork+0x1f2>

    // 在关中断临界区内完成 PID 分配与进程树挂接，避免暴露中间状态。
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        proc->pid = get_pid();
ffffffffc0204c3c:	c0c8                	sw	a0,4(s1)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc0204c3e:	45a9                	li	a1,10
ffffffffc0204c40:	2501                	sext.w	a0,a0
ffffffffc0204c42:	13a010ef          	jal	ra,ffffffffc0205d7c <hash32>
ffffffffc0204c46:	02051793          	slli	a5,a0,0x20
ffffffffc0204c4a:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0204c4e:	000af797          	auipc	a5,0xaf
ffffffffc0204c52:	52278793          	addi	a5,a5,1314 # ffffffffc02b4170 <hash_list>
ffffffffc0204c56:	953e                	add	a0,a0,a5
    __list_add(elm, listelm, listelm->next);
ffffffffc0204c58:	650c                	ld	a1,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204c5a:	7094                	ld	a3,32(s1)
    list_add(hash_list + pid_hashfn(proc->pid), &(proc->hash_link));
ffffffffc0204c5c:	0d848793          	addi	a5,s1,216
    prev->next = next->prev = elm;
ffffffffc0204c60:	e19c                	sd	a5,0(a1)
    __list_add(elm, listelm, listelm->next);
ffffffffc0204c62:	6410                	ld	a2,8(s0)
    prev->next = next->prev = elm;
ffffffffc0204c64:	e51c                	sd	a5,8(a0)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204c66:	7af8                	ld	a4,240(a3)
    list_add(&proc_list, &(proc->list_link));
ffffffffc0204c68:	0c848793          	addi	a5,s1,200
    elm->next = next;
ffffffffc0204c6c:	f0ec                	sd	a1,224(s1)
    elm->prev = prev;
ffffffffc0204c6e:	ece8                	sd	a0,216(s1)
    prev->next = next->prev = elm;
ffffffffc0204c70:	e21c                	sd	a5,0(a2)
ffffffffc0204c72:	e41c                	sd	a5,8(s0)
    elm->next = next;
ffffffffc0204c74:	e8f0                	sd	a2,208(s1)
    elm->prev = prev;
ffffffffc0204c76:	e4e0                	sd	s0,200(s1)
    proc->yptr = NULL;
ffffffffc0204c78:	0e04bc23          	sd	zero,248(s1)
    if ((proc->optr = proc->parent->cptr) != NULL)
ffffffffc0204c7c:	10e4b023          	sd	a4,256(s1)
ffffffffc0204c80:	c311                	beqz	a4,ffffffffc0204c84 <do_fork+0x1ac>
        proc->optr->yptr = proc;
ffffffffc0204c82:	ff64                	sd	s1,248(a4)
    nr_process++;
ffffffffc0204c84:	00092783          	lw	a5,0(s2)
    proc->parent->cptr = proc;
ffffffffc0204c88:	fae4                	sd	s1,240(a3)
        hash_proc(proc);
        set_links(proc);
        // 子进程完整接入进程表后，才允许调度器选中它。
        wakeup_proc(proc);
ffffffffc0204c8a:	8526                	mv	a0,s1
    nr_process++;
ffffffffc0204c8c:	2785                	addiw	a5,a5,1
ffffffffc0204c8e:	00f92023          	sw	a5,0(s2)
        wakeup_proc(proc);
ffffffffc0204c92:	731000ef          	jal	ra,ffffffffc0205bc2 <wakeup_proc>
    if (flag)
ffffffffc0204c96:	0a099c63          	bnez	s3,ffffffffc0204d4e <do_fork+0x276>
    }
    local_intr_restore(intr_flag);

    ret = proc->pid;
ffffffffc0204c9a:	40c8                	lw	a0,4(s1)
bad_fork_cleanup_kstack:
    put_kstack(proc);
bad_fork_cleanup_proc:
    kfree(proc);
    goto fork_out;
}
ffffffffc0204c9c:	70e6                	ld	ra,120(sp)
ffffffffc0204c9e:	7446                	ld	s0,112(sp)
ffffffffc0204ca0:	74a6                	ld	s1,104(sp)
ffffffffc0204ca2:	7906                	ld	s2,96(sp)
ffffffffc0204ca4:	69e6                	ld	s3,88(sp)
ffffffffc0204ca6:	6a46                	ld	s4,80(sp)
ffffffffc0204ca8:	6aa6                	ld	s5,72(sp)
ffffffffc0204caa:	6b06                	ld	s6,64(sp)
ffffffffc0204cac:	7be2                	ld	s7,56(sp)
ffffffffc0204cae:	7c42                	ld	s8,48(sp)
ffffffffc0204cb0:	7ca2                	ld	s9,40(sp)
ffffffffc0204cb2:	7d02                	ld	s10,32(sp)
ffffffffc0204cb4:	6de2                	ld	s11,24(sp)
ffffffffc0204cb6:	6109                	addi	sp,sp,128
ffffffffc0204cb8:	8082                	ret
        last_pid = 1;
ffffffffc0204cba:	4785                	li	a5,1
ffffffffc0204cbc:	00f82023          	sw	a5,0(a6)
        goto inside;
ffffffffc0204cc0:	4505                	li	a0,1
ffffffffc0204cc2:	000af317          	auipc	t1,0xaf
ffffffffc0204cc6:	09230313          	addi	t1,t1,146 # ffffffffc02b3d54 <next_safe.0>
    return listelm->next;
ffffffffc0204cca:	000b3417          	auipc	s0,0xb3
ffffffffc0204cce:	4a640413          	addi	s0,s0,1190 # ffffffffc02b8170 <proc_list>
ffffffffc0204cd2:	00843e03          	ld	t3,8(s0)
        next_safe = MAX_PID;
ffffffffc0204cd6:	6789                	lui	a5,0x2
ffffffffc0204cd8:	00f32023          	sw	a5,0(t1)
ffffffffc0204cdc:	86aa                	mv	a3,a0
ffffffffc0204cde:	4581                	li	a1,0
        while ((le = list_next(le)) != list)
ffffffffc0204ce0:	6e89                	lui	t4,0x2
ffffffffc0204ce2:	168e0263          	beq	t3,s0,ffffffffc0204e46 <do_fork+0x36e>
ffffffffc0204ce6:	88ae                	mv	a7,a1
ffffffffc0204ce8:	87f2                	mv	a5,t3
ffffffffc0204cea:	6609                	lui	a2,0x2
ffffffffc0204cec:	a811                	j	ffffffffc0204d00 <do_fork+0x228>
            else if (proc->pid > last_pid && next_safe > proc->pid)
ffffffffc0204cee:	00e6d663          	bge	a3,a4,ffffffffc0204cfa <do_fork+0x222>
ffffffffc0204cf2:	00c75463          	bge	a4,a2,ffffffffc0204cfa <do_fork+0x222>
ffffffffc0204cf6:	863a                	mv	a2,a4
ffffffffc0204cf8:	4885                	li	a7,1
ffffffffc0204cfa:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0204cfc:	00878d63          	beq	a5,s0,ffffffffc0204d16 <do_fork+0x23e>
            if (proc->pid == last_pid)
ffffffffc0204d00:	f3c7a703          	lw	a4,-196(a5) # 1f3c <_binary_obj___user_faultread_out_size-0x7c7c>
ffffffffc0204d04:	fed715e3          	bne	a4,a3,ffffffffc0204cee <do_fork+0x216>
                if (++last_pid >= next_safe)
ffffffffc0204d08:	2685                	addiw	a3,a3,1
ffffffffc0204d0a:	0ec6d363          	bge	a3,a2,ffffffffc0204df0 <do_fork+0x318>
ffffffffc0204d0e:	679c                	ld	a5,8(a5)
ffffffffc0204d10:	4585                	li	a1,1
        while ((le = list_next(le)) != list)
ffffffffc0204d12:	fe8797e3          	bne	a5,s0,ffffffffc0204d00 <do_fork+0x228>
ffffffffc0204d16:	c581                	beqz	a1,ffffffffc0204d1e <do_fork+0x246>
ffffffffc0204d18:	00d82023          	sw	a3,0(a6)
ffffffffc0204d1c:	8536                	mv	a0,a3
ffffffffc0204d1e:	f0088fe3          	beqz	a7,ffffffffc0204c3c <do_fork+0x164>
ffffffffc0204d22:	00c32023          	sw	a2,0(t1)
ffffffffc0204d26:	bf19                	j	ffffffffc0204c3c <do_fork+0x164>
    proc->tf->gpr.sp = (esp == 0) ? (uintptr_t)proc->tf : esp;
ffffffffc0204d28:	89b6                	mv	s3,a3
ffffffffc0204d2a:	0136b823          	sd	s3,16(a3)
    proc->context.ra = (uintptr_t)forkret;
ffffffffc0204d2e:	00000797          	auipc	a5,0x0
ffffffffc0204d32:	d2678793          	addi	a5,a5,-730 # ffffffffc0204a54 <forkret>
ffffffffc0204d36:	f89c                	sd	a5,48(s1)
    proc->context.sp = (uintptr_t)proc->tf;
ffffffffc0204d38:	fc94                	sd	a3,56(s1)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204d3a:	100027f3          	csrr	a5,sstatus
ffffffffc0204d3e:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0204d40:	4981                	li	s3,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0204d42:	ec0784e3          	beqz	a5,ffffffffc0204c0a <do_fork+0x132>
        intr_disable();
ffffffffc0204d46:	c2ffb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0204d4a:	4985                	li	s3,1
ffffffffc0204d4c:	bd7d                	j	ffffffffc0204c0a <do_fork+0x132>
        intr_enable();
ffffffffc0204d4e:	c21fb0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0204d52:	b7a1                	j	ffffffffc0204c9a <do_fork+0x1c2>
ffffffffc0204d54:	e43e                	sd	a5,8(sp)
    if ((mm = mm_create()) == NULL)
ffffffffc0204d56:	a0eff0ef          	jal	ra,ffffffffc0203f64 <mm_create>
ffffffffc0204d5a:	8caa                	mv	s9,a0
ffffffffc0204d5c:	c945                	beqz	a0,ffffffffc0204e0c <do_fork+0x334>
    if ((page = alloc_page()) == NULL)
ffffffffc0204d5e:	4505                	li	a0,1
ffffffffc0204d60:	fe8fd0ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc0204d64:	c14d                	beqz	a0,ffffffffc0204e06 <do_fork+0x32e>
    return page - pages + nbase;
ffffffffc0204d66:	000ab683          	ld	a3,0(s5)
ffffffffc0204d6a:	67a2                	ld	a5,8(sp)
    return KADDR(page2pa(page));
ffffffffc0204d6c:	000bb703          	ld	a4,0(s7)
    return page - pages + nbase;
ffffffffc0204d70:	40d506b3          	sub	a3,a0,a3
ffffffffc0204d74:	8699                	srai	a3,a3,0x6
ffffffffc0204d76:	96be                	add	a3,a3,a5
    return KADDR(page2pa(page));
ffffffffc0204d78:	01a6fd33          	and	s10,a3,s10
    return page2ppn(page) << PGSHIFT;
ffffffffc0204d7c:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0204d7e:	12ed7663          	bgeu	s10,a4,ffffffffc0204eaa <do_fork+0x3d2>
ffffffffc0204d82:	000c3a03          	ld	s4,0(s8)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0204d86:	6605                	lui	a2,0x1
ffffffffc0204d88:	000b3597          	auipc	a1,0xb3
ffffffffc0204d8c:	4305b583          	ld	a1,1072(a1) # ffffffffc02b81b8 <boot_pgdir_va>
ffffffffc0204d90:	9a36                	add	s4,s4,a3
ffffffffc0204d92:	8552                	mv	a0,s4
ffffffffc0204d94:	4a0010ef          	jal	ra,ffffffffc0206234 <memcpy>
static inline void
lock_mm(struct mm_struct *mm)
{
    if (mm != NULL)
    {
        lock(&(mm->mm_lock));
ffffffffc0204d98:	038d8d13          	addi	s10,s11,56
    mm->pgdir = pgdir;
ffffffffc0204d9c:	014cbc23          	sd	s4,24(s9)
 * test_and_set_bit - Atomically set a bit and return its old value
 * @nr:     the bit to set
 * @addr:   the address to count from
 * */
static inline bool test_and_set_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0204da0:	4785                	li	a5,1
ffffffffc0204da2:	40fd37af          	amoor.d	a5,a5,(s10)
}

static inline void
lock(lock_t *lock)
{
    while (!try_lock(lock))
ffffffffc0204da6:	8b85                	andi	a5,a5,1
ffffffffc0204da8:	4a05                	li	s4,1
ffffffffc0204daa:	c799                	beqz	a5,ffffffffc0204db8 <do_fork+0x2e0>
    {
        schedule();
ffffffffc0204dac:	697000ef          	jal	ra,ffffffffc0205c42 <schedule>
ffffffffc0204db0:	414d37af          	amoor.d	a5,s4,(s10)
    while (!try_lock(lock))
ffffffffc0204db4:	8b85                	andi	a5,a5,1
ffffffffc0204db6:	fbfd                	bnez	a5,ffffffffc0204dac <do_fork+0x2d4>
    int ret = dup_mmap(mm, oldmm);
ffffffffc0204db8:	85ee                	mv	a1,s11
ffffffffc0204dba:	8566                	mv	a0,s9
ffffffffc0204dbc:	beaff0ef          	jal	ra,ffffffffc02041a6 <dup_mmap>
 * test_and_clear_bit - Atomically clear a bit and return its old value
 * @nr:     the bit to clear
 * @addr:   the address to count from
 * */
static inline bool test_and_clear_bit(int nr, volatile void *addr) {
    return __test_and_op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0204dc0:	57f9                	li	a5,-2
ffffffffc0204dc2:	038d8713          	addi	a4,s11,56
ffffffffc0204dc6:	60f737af          	amoand.d	a5,a5,(a4)
ffffffffc0204dca:	8b85                	andi	a5,a5,1
}

static inline void
unlock(lock_t *lock)
{
    if (!test_and_clear_bit(0, lock))
ffffffffc0204dcc:	10078863          	beqz	a5,ffffffffc0204edc <do_fork+0x404>
    if (ret != 0)
ffffffffc0204dd0:	e50d                	bnez	a0,ffffffffc0204dfa <do_fork+0x322>
    mm->mm_count = val;
ffffffffc0204dd2:	4705                	li	a4,1
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204dd4:	018cb783          	ld	a5,24(s9)
ffffffffc0204dd8:	02eca823          	sw	a4,48(s9)
    proc->mm = mm;
ffffffffc0204ddc:	0394b423          	sd	s9,40(s1)
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204de0:	c0200737          	lui	a4,0xc0200
ffffffffc0204de4:	0ce7ef63          	bltu	a5,a4,ffffffffc0204ec2 <do_fork+0x3ea>
ffffffffc0204de8:	000c3703          	ld	a4,0(s8)
    proc->tf = (struct trapframe *)(proc->kstack + KSTACKSIZE - sizeof(struct trapframe));
ffffffffc0204dec:	6894                	ld	a3,16(s1)
ffffffffc0204dee:	b3c9                	j	ffffffffc0204bb0 <do_fork+0xd8>
                    if (last_pid >= MAX_PID)
ffffffffc0204df0:	01d6c363          	blt	a3,t4,ffffffffc0204df6 <do_fork+0x31e>
                        last_pid = 1;
ffffffffc0204df4:	4685                	li	a3,1
                    goto repeat;
ffffffffc0204df6:	4585                	li	a1,1
ffffffffc0204df8:	b5ed                	j	ffffffffc0204ce2 <do_fork+0x20a>
    exit_mmap(mm);
ffffffffc0204dfa:	8566                	mv	a0,s9
ffffffffc0204dfc:	c44ff0ef          	jal	ra,ffffffffc0204240 <exit_mmap>
    put_pgdir(mm);
ffffffffc0204e00:	8566                	mv	a0,s9
ffffffffc0204e02:	c61ff0ef          	jal	ra,ffffffffc0204a62 <put_pgdir>
    mm_destroy(mm);
ffffffffc0204e06:	8566                	mv	a0,s9
ffffffffc0204e08:	a9cff0ef          	jal	ra,ffffffffc02040a4 <mm_destroy>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc0204e0c:	6894                	ld	a3,16(s1)
    return pa2page(PADDR(kva));
ffffffffc0204e0e:	c02007b7          	lui	a5,0xc0200
ffffffffc0204e12:	06f6e063          	bltu	a3,a5,ffffffffc0204e72 <do_fork+0x39a>
ffffffffc0204e16:	000c3783          	ld	a5,0(s8)
    if (PPN(pa) >= npage)
ffffffffc0204e1a:	000bb703          	ld	a4,0(s7)
    return pa2page(PADDR(kva));
ffffffffc0204e1e:	40f687b3          	sub	a5,a3,a5
    if (PPN(pa) >= npage)
ffffffffc0204e22:	83b1                	srli	a5,a5,0xc
ffffffffc0204e24:	02e7fb63          	bgeu	a5,a4,ffffffffc0204e5a <do_fork+0x382>
    return &pages[PPN(pa) - nbase];
ffffffffc0204e28:	000b3703          	ld	a4,0(s6)
ffffffffc0204e2c:	000ab503          	ld	a0,0(s5)
ffffffffc0204e30:	4589                	li	a1,2
ffffffffc0204e32:	8f99                	sub	a5,a5,a4
ffffffffc0204e34:	079a                	slli	a5,a5,0x6
ffffffffc0204e36:	953e                	add	a0,a0,a5
ffffffffc0204e38:	f4efd0ef          	jal	ra,ffffffffc0202586 <free_pages>
    kfree(proc);
ffffffffc0204e3c:	8526                	mv	a0,s1
ffffffffc0204e3e:	dd8fd0ef          	jal	ra,ffffffffc0202416 <kfree>
    ret = -E_NO_MEM;
ffffffffc0204e42:	5571                	li	a0,-4
    return ret;
ffffffffc0204e44:	bda1                	j	ffffffffc0204c9c <do_fork+0x1c4>
ffffffffc0204e46:	c599                	beqz	a1,ffffffffc0204e54 <do_fork+0x37c>
ffffffffc0204e48:	00d82023          	sw	a3,0(a6)
    return last_pid;
ffffffffc0204e4c:	8536                	mv	a0,a3
ffffffffc0204e4e:	b3fd                	j	ffffffffc0204c3c <do_fork+0x164>
    int ret = -E_NO_FREE_PROC;
ffffffffc0204e50:	556d                	li	a0,-5
ffffffffc0204e52:	b5a9                	j	ffffffffc0204c9c <do_fork+0x1c4>
    return last_pid;
ffffffffc0204e54:	00082503          	lw	a0,0(a6)
ffffffffc0204e58:	b3d5                	j	ffffffffc0204c3c <do_fork+0x164>
        panic("pa2page called with invalid pa");
ffffffffc0204e5a:	00002617          	auipc	a2,0x2
ffffffffc0204e5e:	d9660613          	addi	a2,a2,-618 # ffffffffc0206bf0 <commands+0x738>
ffffffffc0204e62:	06900593          	li	a1,105
ffffffffc0204e66:	00002517          	auipc	a0,0x2
ffffffffc0204e6a:	daa50513          	addi	a0,a0,-598 # ffffffffc0206c10 <commands+0x758>
ffffffffc0204e6e:	de0fb0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc0204e72:	00002617          	auipc	a2,0x2
ffffffffc0204e76:	dae60613          	addi	a2,a2,-594 # ffffffffc0206c20 <commands+0x768>
ffffffffc0204e7a:	07700593          	li	a1,119
ffffffffc0204e7e:	00002517          	auipc	a0,0x2
ffffffffc0204e82:	d9250513          	addi	a0,a0,-622 # ffffffffc0206c10 <commands+0x758>
ffffffffc0204e86:	dc8fb0ef          	jal	ra,ffffffffc020044e <__panic>
    assert(current->wait_state == 0);
ffffffffc0204e8a:	00003697          	auipc	a3,0x3
ffffffffc0204e8e:	0de68693          	addi	a3,a3,222 # ffffffffc0207f68 <default_pmm_manager+0x9f0>
ffffffffc0204e92:	00002617          	auipc	a2,0x2
ffffffffc0204e96:	dfe60613          	addi	a2,a2,-514 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0204e9a:	1ca00593          	li	a1,458
ffffffffc0204e9e:	00003517          	auipc	a0,0x3
ffffffffc0204ea2:	0ea50513          	addi	a0,a0,234 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc0204ea6:	da8fb0ef          	jal	ra,ffffffffc020044e <__panic>
    return KADDR(page2pa(page));
ffffffffc0204eaa:	00002617          	auipc	a2,0x2
ffffffffc0204eae:	e1660613          	addi	a2,a2,-490 # ffffffffc0206cc0 <commands+0x808>
ffffffffc0204eb2:	07100593          	li	a1,113
ffffffffc0204eb6:	00002517          	auipc	a0,0x2
ffffffffc0204eba:	d5a50513          	addi	a0,a0,-678 # ffffffffc0206c10 <commands+0x758>
ffffffffc0204ebe:	d90fb0ef          	jal	ra,ffffffffc020044e <__panic>
    proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204ec2:	86be                	mv	a3,a5
ffffffffc0204ec4:	00002617          	auipc	a2,0x2
ffffffffc0204ec8:	d5c60613          	addi	a2,a2,-676 # ffffffffc0206c20 <commands+0x768>
ffffffffc0204ecc:	19900593          	li	a1,409
ffffffffc0204ed0:	00003517          	auipc	a0,0x3
ffffffffc0204ed4:	0b850513          	addi	a0,a0,184 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc0204ed8:	d76fb0ef          	jal	ra,ffffffffc020044e <__panic>
    {
        panic("Unlock failed.\n");
ffffffffc0204edc:	00003617          	auipc	a2,0x3
ffffffffc0204ee0:	0c460613          	addi	a2,a2,196 # ffffffffc0207fa0 <default_pmm_manager+0xa28>
ffffffffc0204ee4:	03f00593          	li	a1,63
ffffffffc0204ee8:	00003517          	auipc	a0,0x3
ffffffffc0204eec:	0c850513          	addi	a0,a0,200 # ffffffffc0207fb0 <default_pmm_manager+0xa38>
ffffffffc0204ef0:	d5efb0ef          	jal	ra,ffffffffc020044e <__panic>
        proc->pgdir = PADDR(mm->pgdir);
ffffffffc0204ef4:	86be                	mv	a3,a5
ffffffffc0204ef6:	00002617          	auipc	a2,0x2
ffffffffc0204efa:	d2a60613          	addi	a2,a2,-726 # ffffffffc0206c20 <commands+0x768>
ffffffffc0204efe:	18000593          	li	a1,384
ffffffffc0204f02:	00003517          	auipc	a0,0x3
ffffffffc0204f06:	08650513          	addi	a0,a0,134 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc0204f0a:	d44fb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0204f0e <kernel_thread>:
{
ffffffffc0204f0e:	7129                	addi	sp,sp,-320
ffffffffc0204f10:	fa22                	sd	s0,304(sp)
ffffffffc0204f12:	f626                	sd	s1,296(sp)
ffffffffc0204f14:	f24a                	sd	s2,288(sp)
ffffffffc0204f16:	84ae                	mv	s1,a1
ffffffffc0204f18:	892a                	mv	s2,a0
ffffffffc0204f1a:	8432                	mv	s0,a2
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc0204f1c:	4581                	li	a1,0
ffffffffc0204f1e:	12000613          	li	a2,288
ffffffffc0204f22:	850a                	mv	a0,sp
{
ffffffffc0204f24:	fe06                	sd	ra,312(sp)
    memset(&tf, 0, sizeof(struct trapframe));
ffffffffc0204f26:	2fc010ef          	jal	ra,ffffffffc0206222 <memset>
    tf.gpr.s0 = (uintptr_t)fn;
ffffffffc0204f2a:	e0ca                	sd	s2,64(sp)
    tf.gpr.s1 = (uintptr_t)arg;
ffffffffc0204f2c:	e4a6                	sd	s1,72(sp)
    tf.status = (read_csr(sstatus) | SSTATUS_SPP | SSTATUS_SPIE) & ~SSTATUS_SIE;
ffffffffc0204f2e:	100027f3          	csrr	a5,sstatus
ffffffffc0204f32:	edd7f793          	andi	a5,a5,-291
ffffffffc0204f36:	1207e793          	ori	a5,a5,288
ffffffffc0204f3a:	e23e                	sd	a5,256(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204f3c:	860a                	mv	a2,sp
ffffffffc0204f3e:	10046513          	ori	a0,s0,256
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204f42:	00000797          	auipc	a5,0x0
ffffffffc0204f46:	aa078793          	addi	a5,a5,-1376 # ffffffffc02049e2 <kernel_thread_entry>
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204f4a:	4581                	li	a1,0
    tf.epc = (uintptr_t)kernel_thread_entry;
ffffffffc0204f4c:	e63e                	sd	a5,264(sp)
    return do_fork(clone_flags | CLONE_VM, 0, &tf);
ffffffffc0204f4e:	b8bff0ef          	jal	ra,ffffffffc0204ad8 <do_fork>
}
ffffffffc0204f52:	70f2                	ld	ra,312(sp)
ffffffffc0204f54:	7452                	ld	s0,304(sp)
ffffffffc0204f56:	74b2                	ld	s1,296(sp)
ffffffffc0204f58:	7912                	ld	s2,288(sp)
ffffffffc0204f5a:	6131                	addi	sp,sp,320
ffffffffc0204f5c:	8082                	ret

ffffffffc0204f5e <proc_init>:
{
ffffffffc0204f5e:	1101                	addi	sp,sp,-32
ffffffffc0204f60:	e426                	sd	s1,8(sp)
    elm->prev = elm->next = elm;
ffffffffc0204f62:	000b3797          	auipc	a5,0xb3
ffffffffc0204f66:	20e78793          	addi	a5,a5,526 # ffffffffc02b8170 <proc_list>
ffffffffc0204f6a:	ec06                	sd	ra,24(sp)
ffffffffc0204f6c:	e822                	sd	s0,16(sp)
ffffffffc0204f6e:	e04a                	sd	s2,0(sp)
ffffffffc0204f70:	000af497          	auipc	s1,0xaf
ffffffffc0204f74:	20048493          	addi	s1,s1,512 # ffffffffc02b4170 <hash_list>
ffffffffc0204f78:	e79c                	sd	a5,8(a5)
ffffffffc0204f7a:	e39c                	sd	a5,0(a5)
    for (i = 0; i < HASH_LIST_SIZE; i++)
ffffffffc0204f7c:	000b3717          	auipc	a4,0xb3
ffffffffc0204f80:	1f470713          	addi	a4,a4,500 # ffffffffc02b8170 <proc_list>
ffffffffc0204f84:	87a6                	mv	a5,s1
ffffffffc0204f86:	e79c                	sd	a5,8(a5)
ffffffffc0204f88:	e39c                	sd	a5,0(a5)
ffffffffc0204f8a:	07c1                	addi	a5,a5,16
ffffffffc0204f8c:	fef71de3          	bne	a4,a5,ffffffffc0204f86 <proc_init+0x28>
    if ((idleproc = alloc_proc()) == NULL)
ffffffffc0204f90:	a5bff0ef          	jal	ra,ffffffffc02049ea <alloc_proc>
ffffffffc0204f94:	000b3417          	auipc	s0,0xb3
ffffffffc0204f98:	25c40413          	addi	s0,s0,604 # ffffffffc02b81f0 <idleproc>
ffffffffc0204f9c:	e008                	sd	a0,0(s0)
ffffffffc0204f9e:	10050863          	beqz	a0,ffffffffc02050ae <proc_init+0x150>
    idleproc->state = PROC_RUNNABLE;
ffffffffc0204fa2:	4789                	li	a5,2
ffffffffc0204fa4:	e11c                	sd	a5,0(a0)
    idleproc->kstack = (uintptr_t)bootstack;
ffffffffc0204fa6:	00004797          	auipc	a5,0x4
ffffffffc0204faa:	05a78793          	addi	a5,a5,90 # ffffffffc0209000 <bootstack>
ffffffffc0204fae:	e91c                	sd	a5,16(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204fb0:	0b450913          	addi	s2,a0,180
    idleproc->need_resched = 1;
ffffffffc0204fb4:	4785                	li	a5,1
ffffffffc0204fb6:	ed1c                	sd	a5,24(a0)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0204fb8:	4641                	li	a2,16
ffffffffc0204fba:	4581                	li	a1,0
ffffffffc0204fbc:	854a                	mv	a0,s2
ffffffffc0204fbe:	264010ef          	jal	ra,ffffffffc0206222 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0204fc2:	463d                	li	a2,15
ffffffffc0204fc4:	00003597          	auipc	a1,0x3
ffffffffc0204fc8:	01c58593          	addi	a1,a1,28 # ffffffffc0207fe0 <default_pmm_manager+0xa68>
ffffffffc0204fcc:	854a                	mv	a0,s2
ffffffffc0204fce:	266010ef          	jal	ra,ffffffffc0206234 <memcpy>
    nr_process++;
ffffffffc0204fd2:	000b3717          	auipc	a4,0xb3
ffffffffc0204fd6:	22e70713          	addi	a4,a4,558 # ffffffffc02b8200 <nr_process>
ffffffffc0204fda:	431c                	lw	a5,0(a4)
    current = idleproc;
ffffffffc0204fdc:	6014                	ld	a3,0(s0)
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0204fde:	4601                	li	a2,0
    nr_process++;
ffffffffc0204fe0:	2785                	addiw	a5,a5,1
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0204fe2:	00003597          	auipc	a1,0x3
ffffffffc0204fe6:	00658593          	addi	a1,a1,6 # ffffffffc0207fe8 <default_pmm_manager+0xa70>
ffffffffc0204fea:	00001517          	auipc	a0,0x1
ffffffffc0204fee:	a8c50513          	addi	a0,a0,-1396 # ffffffffc0205a76 <init_main>
    current = idleproc;
ffffffffc0204ff2:	000b3417          	auipc	s0,0xb3
ffffffffc0204ff6:	1ed43b23          	sd	a3,502(s0) # ffffffffc02b81e8 <current>
    nr_process++;
ffffffffc0204ffa:	c31c                	sw	a5,0(a4)
    int pid = kernel_thread(init_main, "Hello world!!", 0);
ffffffffc0204ffc:	f13ff0ef          	jal	ra,ffffffffc0204f0e <kernel_thread>
ffffffffc0205000:	842a                	mv	s0,a0
    if (pid <= 0)
ffffffffc0205002:	08a05a63          	blez	a0,ffffffffc0205096 <proc_init+0x138>
    if (0 < pid && pid < MAX_PID)
ffffffffc0205006:	6789                	lui	a5,0x2
ffffffffc0205008:	fff5071b          	addiw	a4,a0,-1
ffffffffc020500c:	17f9                	addi	a5,a5,-2
ffffffffc020500e:	2501                	sext.w	a0,a0
ffffffffc0205010:	02e7e363          	bltu	a5,a4,ffffffffc0205036 <proc_init+0xd8>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0205014:	45a9                	li	a1,10
ffffffffc0205016:	567000ef          	jal	ra,ffffffffc0205d7c <hash32>
ffffffffc020501a:	02051793          	slli	a5,a0,0x20
ffffffffc020501e:	01c7d693          	srli	a3,a5,0x1c
ffffffffc0205022:	96a6                	add	a3,a3,s1
ffffffffc0205024:	87b6                	mv	a5,a3
        while ((le = list_next(le)) != list)
ffffffffc0205026:	a029                	j	ffffffffc0205030 <proc_init+0xd2>
            if (proc->pid == pid)
ffffffffc0205028:	f2c7a703          	lw	a4,-212(a5) # 1f2c <_binary_obj___user_faultread_out_size-0x7c8c>
ffffffffc020502c:	02870563          	beq	a4,s0,ffffffffc0205056 <proc_init+0xf8>
    return listelm->next;
ffffffffc0205030:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc0205032:	fef69be3          	bne	a3,a5,ffffffffc0205028 <proc_init+0xca>
        panic("cannot find initproc.\n");
ffffffffc0205036:	00003617          	auipc	a2,0x3
ffffffffc020503a:	fe260613          	addi	a2,a2,-30 # ffffffffc0208018 <default_pmm_manager+0xaa0>
ffffffffc020503e:	09b00593          	li	a1,155
ffffffffc0205042:	00003517          	auipc	a0,0x3
ffffffffc0205046:	f4650513          	addi	a0,a0,-186 # ffffffffc0207f88 <default_pmm_manager+0xa10>
    initproc = find_proc(pid);
ffffffffc020504a:	000b3797          	auipc	a5,0xb3
ffffffffc020504e:	1a07b723          	sd	zero,430(a5) # ffffffffc02b81f8 <initproc>
        panic("cannot find initproc.\n");
ffffffffc0205052:	bfcfb0ef          	jal	ra,ffffffffc020044e <__panic>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0205056:	fdc78413          	addi	s0,a5,-36
ffffffffc020505a:	4641                	li	a2,16
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc020505c:	f2878793          	addi	a5,a5,-216
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0205060:	4581                	li	a1,0
ffffffffc0205062:	8522                	mv	a0,s0
    initproc = find_proc(pid);
ffffffffc0205064:	000b3717          	auipc	a4,0xb3
ffffffffc0205068:	18f73a23          	sd	a5,404(a4) # ffffffffc02b81f8 <initproc>
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020506c:	1b6010ef          	jal	ra,ffffffffc0206222 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0205070:	8522                	mv	a0,s0
ffffffffc0205072:	463d                	li	a2,15
ffffffffc0205074:	00003597          	auipc	a1,0x3
ffffffffc0205078:	fbc58593          	addi	a1,a1,-68 # ffffffffc0208030 <default_pmm_manager+0xab8>
ffffffffc020507c:	1b8010ef          	jal	ra,ffffffffc0206234 <memcpy>
}
ffffffffc0205080:	6442                	ld	s0,16(sp)
ffffffffc0205082:	60e2                	ld	ra,24(sp)
ffffffffc0205084:	64a2                	ld	s1,8(sp)
ffffffffc0205086:	6902                	ld	s2,0(sp)
    cprintf("proc_init() succeeded!\n");
ffffffffc0205088:	00003517          	auipc	a0,0x3
ffffffffc020508c:	fb050513          	addi	a0,a0,-80 # ffffffffc0208038 <default_pmm_manager+0xac0>
}
ffffffffc0205090:	6105                	addi	sp,sp,32
    cprintf("proc_init() succeeded!\n");
ffffffffc0205092:	902fb06f          	j	ffffffffc0200194 <cprintf>
        panic("create init_main failed.\n");
ffffffffc0205096:	00003617          	auipc	a2,0x3
ffffffffc020509a:	f6260613          	addi	a2,a2,-158 # ffffffffc0207ff8 <default_pmm_manager+0xa80>
ffffffffc020509e:	09500593          	li	a1,149
ffffffffc02050a2:	00003517          	auipc	a0,0x3
ffffffffc02050a6:	ee650513          	addi	a0,a0,-282 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc02050aa:	ba4fb0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("cannot alloc idleproc.\n");
ffffffffc02050ae:	00003617          	auipc	a2,0x3
ffffffffc02050b2:	f1a60613          	addi	a2,a2,-230 # ffffffffc0207fc8 <default_pmm_manager+0xa50>
ffffffffc02050b6:	08600593          	li	a1,134
ffffffffc02050ba:	00003517          	auipc	a0,0x3
ffffffffc02050be:	ece50513          	addi	a0,a0,-306 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc02050c2:	b8cfb0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02050c6 <do_exit>:


//lab5 function4 YOUR CODE:2413993
// do_exit - 结束当前进程：释放用户地址空间，转为僵尸态并通知父进程。
int do_exit(int error_code)
{
ffffffffc02050c6:	7179                	addi	sp,sp,-48
ffffffffc02050c8:	f022                	sd	s0,32(sp)
    if (current == idleproc)
ffffffffc02050ca:	000b3417          	auipc	s0,0xb3
ffffffffc02050ce:	11e40413          	addi	s0,s0,286 # ffffffffc02b81e8 <current>
ffffffffc02050d2:	601c                	ld	a5,0(s0)
{
ffffffffc02050d4:	f406                	sd	ra,40(sp)
ffffffffc02050d6:	ec26                	sd	s1,24(sp)
ffffffffc02050d8:	e84a                	sd	s2,16(sp)
ffffffffc02050da:	e44e                	sd	s3,8(sp)
ffffffffc02050dc:	e052                	sd	s4,0(sp)
    if (current == idleproc)
ffffffffc02050de:	000b3717          	auipc	a4,0xb3
ffffffffc02050e2:	11273703          	ld	a4,274(a4) # ffffffffc02b81f0 <idleproc>
ffffffffc02050e6:	0ee78663          	beq	a5,a4,ffffffffc02051d2 <do_exit+0x10c>
    {
        panic("idleproc exit.\n");
    }
    if (current == initproc)
ffffffffc02050ea:	000b3497          	auipc	s1,0xb3
ffffffffc02050ee:	10e48493          	addi	s1,s1,270 # ffffffffc02b81f8 <initproc>
ffffffffc02050f2:	6098                	ld	a4,0(s1)
ffffffffc02050f4:	10e78563          	beq	a5,a4,ffffffffc02051fe <do_exit+0x138>
    {
        panic("initproc exit.\n");
    }

    struct mm_struct *mm = current->mm;
ffffffffc02050f8:	0287b983          	ld	s3,40(a5)
ffffffffc02050fc:	892a                	mv	s2,a0
    if (mm != NULL)
ffffffffc02050fe:	000b3a17          	auipc	s4,0xb3
ffffffffc0205102:	0b2a0a13          	addi	s4,s4,178 # ffffffffc02b81b0 <boot_pgdir_pa>
ffffffffc0205106:	02098663          	beqz	s3,ffffffffc0205132 <do_exit+0x6c>
    {
        // 先切回内核页表，再销毁用户地址空间。
        write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc020510a:	000a3783          	ld	a5,0(s4)
ffffffffc020510e:	577d                	li	a4,-1
ffffffffc0205110:	177e                	slli	a4,a4,0x3f
ffffffffc0205112:	83b1                	srli	a5,a5,0xc
ffffffffc0205114:	8fd9                	or	a5,a5,a4
ffffffffc0205116:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc020511a:	12000073          	sfence.vma
    mm->mm_count -= 1;
ffffffffc020511e:	0309a783          	lw	a5,48(s3)
ffffffffc0205122:	fff7871b          	addiw	a4,a5,-1
ffffffffc0205126:	02e9a823          	sw	a4,48(s3)
                            (boot_pgdir_pa >> RISCV_PGSHIFT));
        flush_tlb();
        if (mm_count_dec(mm) == 0)
ffffffffc020512a:	c361                	beqz	a4,ffffffffc02051ea <do_exit+0x124>
        {
            exit_mmap(mm);
            put_pgdir(mm);
            mm_destroy(mm);
        }
        current->mm = NULL;
ffffffffc020512c:	601c                	ld	a5,0(s0)
ffffffffc020512e:	0207b423          	sd	zero,40(a5)
    }
    current->pgdir = boot_pgdir_pa;
ffffffffc0205132:	601c                	ld	a5,0(s0)
ffffffffc0205134:	000a3703          	ld	a4,0(s4)
ffffffffc0205138:	f7d8                	sd	a4,168(a5)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc020513a:	100027f3          	csrr	a5,sstatus
ffffffffc020513e:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0205140:	4a01                	li	s4,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205142:	ebf1                	bnez	a5,ffffffffc0205216 <do_exit+0x150>
    bool intr_flag;
    struct proc_struct *proc;
    local_intr_save(intr_flag);
    {
        // 退出状态与父子关系一起发布，避免等待者观察到未完成的退出。
        current->exit_code = error_code;
ffffffffc0205144:	601c                	ld	a5,0(s0)
        current->state = PROC_ZOMBIE;
ffffffffc0205146:	470d                	li	a4,3
        // 唤醒正在等待子进程的父进程。
        proc = current->parent;
ffffffffc0205148:	7388                	ld	a0,32(a5)
        current->state = PROC_ZOMBIE;
ffffffffc020514a:	c398                	sw	a4,0(a5)
        current->exit_code = error_code;
ffffffffc020514c:	0f27a423          	sw	s2,232(a5)
        if (proc->wait_state == WT_CHILD)
ffffffffc0205150:	0ec52703          	lw	a4,236(a0)
ffffffffc0205154:	800007b7          	lui	a5,0x80000
ffffffffc0205158:	0785                	addi	a5,a5,1
ffffffffc020515a:	0cf70263          	beq	a4,a5,ffffffffc020521e <do_exit+0x158>
        {
            wakeup_proc(proc);
        }
        // 把当前进程的子进程过继给 initproc，避免进程树出现无人管理的分支。
        while (current->cptr != NULL)
ffffffffc020515e:	6014                	ld	a3,0(s0)
            }
            proc->parent = initproc;
            initproc->cptr = proc;
            if (proc->state == PROC_ZOMBIE)
            {
                if (initproc->wait_state == WT_CHILD)
ffffffffc0205160:	800009b7          	lui	s3,0x80000
            if (proc->state == PROC_ZOMBIE)
ffffffffc0205164:	490d                	li	s2,3
        while (current->cptr != NULL)
ffffffffc0205166:	7afc                	ld	a5,240(a3)
                if (initproc->wait_state == WT_CHILD)
ffffffffc0205168:	0985                	addi	s3,s3,1
        while (current->cptr != NULL)
ffffffffc020516a:	e789                	bnez	a5,ffffffffc0205174 <do_exit+0xae>
ffffffffc020516c:	a835                	j	ffffffffc02051a8 <do_exit+0xe2>
ffffffffc020516e:	6014                	ld	a3,0(s0)
ffffffffc0205170:	7afc                	ld	a5,240(a3)
ffffffffc0205172:	cb9d                	beqz	a5,ffffffffc02051a8 <do_exit+0xe2>
            current->cptr = proc->optr;
ffffffffc0205174:	1007b703          	ld	a4,256(a5) # ffffffff80000100 <_binary_obj___user_cowtest_out_size+0xffffffff7fff36f8>
ffffffffc0205178:	faf8                	sd	a4,240(a3)
            if (current->cptr != NULL)
ffffffffc020517a:	c319                	beqz	a4,ffffffffc0205180 <do_exit+0xba>
                current->cptr->yptr = NULL;
ffffffffc020517c:	0e073c23          	sd	zero,248(a4)
            if ((proc->optr = initproc->cptr) != NULL)
ffffffffc0205180:	6088                	ld	a0,0(s1)
            proc->yptr = NULL;
ffffffffc0205182:	0e07bc23          	sd	zero,248(a5)
            if ((proc->optr = initproc->cptr) != NULL)
ffffffffc0205186:	7978                	ld	a4,240(a0)
ffffffffc0205188:	10e7b023          	sd	a4,256(a5)
ffffffffc020518c:	c311                	beqz	a4,ffffffffc0205190 <do_exit+0xca>
                initproc->cptr->yptr = proc;
ffffffffc020518e:	ff7c                	sd	a5,248(a4)
            if (proc->state == PROC_ZOMBIE)
ffffffffc0205190:	4398                	lw	a4,0(a5)
            proc->parent = initproc;
ffffffffc0205192:	f388                	sd	a0,32(a5)
            initproc->cptr = proc;
ffffffffc0205194:	f97c                	sd	a5,240(a0)
            if (proc->state == PROC_ZOMBIE)
ffffffffc0205196:	fd271ce3          	bne	a4,s2,ffffffffc020516e <do_exit+0xa8>
                if (initproc->wait_state == WT_CHILD)
ffffffffc020519a:	0ec52783          	lw	a5,236(a0)
ffffffffc020519e:	fd3798e3          	bne	a5,s3,ffffffffc020516e <do_exit+0xa8>
                {
                    wakeup_proc(initproc);
ffffffffc02051a2:	221000ef          	jal	ra,ffffffffc0205bc2 <wakeup_proc>
ffffffffc02051a6:	b7e1                	j	ffffffffc020516e <do_exit+0xa8>
    if (flag)
ffffffffc02051a8:	020a1263          	bnez	s4,ffffffffc02051cc <do_exit+0x106>
            }
        }
    }
    local_intr_restore(intr_flag);

    schedule();
ffffffffc02051ac:	297000ef          	jal	ra,ffffffffc0205c42 <schedule>
    panic("do_exit will not return!! %d.\n", current->pid);
ffffffffc02051b0:	601c                	ld	a5,0(s0)
ffffffffc02051b2:	00003617          	auipc	a2,0x3
ffffffffc02051b6:	ebe60613          	addi	a2,a2,-322 # ffffffffc0208070 <default_pmm_manager+0xaf8>
ffffffffc02051ba:	23600593          	li	a1,566
ffffffffc02051be:	43d4                	lw	a3,4(a5)
ffffffffc02051c0:	00003517          	auipc	a0,0x3
ffffffffc02051c4:	dc850513          	addi	a0,a0,-568 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc02051c8:	a86fb0ef          	jal	ra,ffffffffc020044e <__panic>
        intr_enable();
ffffffffc02051cc:	fa2fb0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02051d0:	bff1                	j	ffffffffc02051ac <do_exit+0xe6>
        panic("idleproc exit.\n");
ffffffffc02051d2:	00003617          	auipc	a2,0x3
ffffffffc02051d6:	e7e60613          	addi	a2,a2,-386 # ffffffffc0208050 <default_pmm_manager+0xad8>
ffffffffc02051da:	1f500593          	li	a1,501
ffffffffc02051de:	00003517          	auipc	a0,0x3
ffffffffc02051e2:	daa50513          	addi	a0,a0,-598 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc02051e6:	a68fb0ef          	jal	ra,ffffffffc020044e <__panic>
            exit_mmap(mm);
ffffffffc02051ea:	854e                	mv	a0,s3
ffffffffc02051ec:	854ff0ef          	jal	ra,ffffffffc0204240 <exit_mmap>
            put_pgdir(mm);
ffffffffc02051f0:	854e                	mv	a0,s3
ffffffffc02051f2:	871ff0ef          	jal	ra,ffffffffc0204a62 <put_pgdir>
            mm_destroy(mm);
ffffffffc02051f6:	854e                	mv	a0,s3
ffffffffc02051f8:	eadfe0ef          	jal	ra,ffffffffc02040a4 <mm_destroy>
ffffffffc02051fc:	bf05                	j	ffffffffc020512c <do_exit+0x66>
        panic("initproc exit.\n");
ffffffffc02051fe:	00003617          	auipc	a2,0x3
ffffffffc0205202:	e6260613          	addi	a2,a2,-414 # ffffffffc0208060 <default_pmm_manager+0xae8>
ffffffffc0205206:	1f900593          	li	a1,505
ffffffffc020520a:	00003517          	auipc	a0,0x3
ffffffffc020520e:	d7e50513          	addi	a0,a0,-642 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc0205212:	a3cfb0ef          	jal	ra,ffffffffc020044e <__panic>
        intr_disable();
ffffffffc0205216:	f5efb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc020521a:	4a05                	li	s4,1
ffffffffc020521c:	b725                	j	ffffffffc0205144 <do_exit+0x7e>
            wakeup_proc(proc);
ffffffffc020521e:	1a5000ef          	jal	ra,ffffffffc0205bc2 <wakeup_proc>
ffffffffc0205222:	bf35                	j	ffffffffc020515e <do_exit+0x98>

ffffffffc0205224 <do_yield>:
}

// do_yield - 主动让出 CPU，请求调度器重新选择进程。
int do_yield(void)
{
    current->need_resched = 1;
ffffffffc0205224:	000b3797          	auipc	a5,0xb3
ffffffffc0205228:	fc47b783          	ld	a5,-60(a5) # ffffffffc02b81e8 <current>
ffffffffc020522c:	4705                	li	a4,1
ffffffffc020522e:	ef98                	sd	a4,24(a5)
    return 0;
}
ffffffffc0205230:	4501                	li	a0,0
ffffffffc0205232:	8082                	ret

ffffffffc0205234 <do_kill>:

// do_kill - 向目标进程发送退出意图。
int do_kill(int pid)
{
ffffffffc0205234:	7179                	addi	sp,sp,-48
ffffffffc0205236:	f022                	sd	s0,32(sp)
ffffffffc0205238:	f406                	sd	ra,40(sp)
ffffffffc020523a:	ec26                	sd	s1,24(sp)
ffffffffc020523c:	e84a                	sd	s2,16(sp)
ffffffffc020523e:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205240:	100027f3          	csrr	a5,sstatus
ffffffffc0205244:	8b89                	andi	a5,a5,2
    if (0 < pid && pid < MAX_PID)
ffffffffc0205246:	2501                	sext.w	a0,a0
ffffffffc0205248:	fff4049b          	addiw	s1,s0,-1
ffffffffc020524c:	ebc9                	bnez	a5,ffffffffc02052de <do_kill+0xaa>
ffffffffc020524e:	6789                	lui	a5,0x2
ffffffffc0205250:	17f9                	addi	a5,a5,-2
    return 0;
ffffffffc0205252:	4901                	li	s2,0
ffffffffc0205254:	0697ed63          	bltu	a5,s1,ffffffffc02052ce <do_kill+0x9a>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc0205258:	45a9                	li	a1,10
ffffffffc020525a:	323000ef          	jal	ra,ffffffffc0205d7c <hash32>
ffffffffc020525e:	02051793          	slli	a5,a0,0x20
ffffffffc0205262:	01c7d513          	srli	a0,a5,0x1c
ffffffffc0205266:	000af797          	auipc	a5,0xaf
ffffffffc020526a:	f0a78793          	addi	a5,a5,-246 # ffffffffc02b4170 <hash_list>
ffffffffc020526e:	953e                	add	a0,a0,a5
ffffffffc0205270:	87aa                	mv	a5,a0
        while ((le = list_next(le)) != list)
ffffffffc0205272:	a029                	j	ffffffffc020527c <do_kill+0x48>
            if (proc->pid == pid)
ffffffffc0205274:	f2c7a703          	lw	a4,-212(a5)
ffffffffc0205278:	02870163          	beq	a4,s0,ffffffffc020529a <do_kill+0x66>
ffffffffc020527c:	679c                	ld	a5,8(a5)
        while ((le = list_next(le)) != list)
ffffffffc020527e:	fef51be3          	bne	a0,a5,ffffffffc0205274 <do_kill+0x40>
    int ret = -E_INVAL;
ffffffffc0205282:	5475                	li	s0,-3
    if (flag)
ffffffffc0205284:	00090463          	beqz	s2,ffffffffc020528c <do_kill+0x58>
        intr_enable();
ffffffffc0205288:	ee6fb0ef          	jal	ra,ffffffffc020096e <intr_enable>
            ret = 0;
        }
    }
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc020528c:	70a2                	ld	ra,40(sp)
ffffffffc020528e:	8522                	mv	a0,s0
ffffffffc0205290:	7402                	ld	s0,32(sp)
ffffffffc0205292:	64e2                	ld	s1,24(sp)
ffffffffc0205294:	6942                	ld	s2,16(sp)
ffffffffc0205296:	6145                	addi	sp,sp,48
ffffffffc0205298:	8082                	ret
        if (!(proc->flags & PF_EXITING))
ffffffffc020529a:	fd87a703          	lw	a4,-40(a5)
        ret = -E_KILLED;
ffffffffc020529e:	545d                	li	s0,-9
        if (!(proc->flags & PF_EXITING))
ffffffffc02052a0:	00177693          	andi	a3,a4,1
ffffffffc02052a4:	f2e5                	bnez	a3,ffffffffc0205284 <do_kill+0x50>
            if (proc->state == PROC_SLEEPING &&
ffffffffc02052a6:	f287a683          	lw	a3,-216(a5)
            proc->flags |= PF_EXITING;
ffffffffc02052aa:	00176713          	ori	a4,a4,1
ffffffffc02052ae:	fce7ac23          	sw	a4,-40(a5)
            if (proc->state == PROC_SLEEPING &&
ffffffffc02052b2:	4705                	li	a4,1
            ret = 0;
ffffffffc02052b4:	4401                	li	s0,0
            if (proc->state == PROC_SLEEPING &&
ffffffffc02052b6:	fce697e3          	bne	a3,a4,ffffffffc0205284 <do_kill+0x50>
ffffffffc02052ba:	4bd8                	lw	a4,20(a5)
ffffffffc02052bc:	fc0754e3          	bgez	a4,ffffffffc0205284 <do_kill+0x50>
                wakeup_proc(proc);
ffffffffc02052c0:	f2878513          	addi	a0,a5,-216
ffffffffc02052c4:	0ff000ef          	jal	ra,ffffffffc0205bc2 <wakeup_proc>
    if (flag)
ffffffffc02052c8:	fc0910e3          	bnez	s2,ffffffffc0205288 <do_kill+0x54>
ffffffffc02052cc:	b7c1                	j	ffffffffc020528c <do_kill+0x58>
    int ret = -E_INVAL;
ffffffffc02052ce:	5475                	li	s0,-3
}
ffffffffc02052d0:	70a2                	ld	ra,40(sp)
ffffffffc02052d2:	8522                	mv	a0,s0
ffffffffc02052d4:	7402                	ld	s0,32(sp)
ffffffffc02052d6:	64e2                	ld	s1,24(sp)
ffffffffc02052d8:	6942                	ld	s2,16(sp)
ffffffffc02052da:	6145                	addi	sp,sp,48
ffffffffc02052dc:	8082                	ret
ffffffffc02052de:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc02052e0:	e94fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    if (0 < pid && pid < MAX_PID)
ffffffffc02052e4:	6789                	lui	a5,0x2
ffffffffc02052e6:	17f9                	addi	a5,a5,-2
ffffffffc02052e8:	0097e563          	bltu	a5,s1,ffffffffc02052f2 <do_kill+0xbe>
        return 1;
ffffffffc02052ec:	6522                	ld	a0,8(sp)
ffffffffc02052ee:	4905                	li	s2,1
ffffffffc02052f0:	b7a5                	j	ffffffffc0205258 <do_kill+0x24>
    int ret = -E_INVAL;
ffffffffc02052f2:	5475                	li	s0,-3
ffffffffc02052f4:	bf51                	j	ffffffffc0205288 <do_kill+0x54>

ffffffffc02052f6 <do_execve>:
}

// do_execve - 回收当前进程的旧地址空间并装载新程序映像。
int do_execve(const char *name, size_t len, unsigned char *binary, size_t size)
{
    struct mm_struct *mm = current->mm;
ffffffffc02052f6:	000b3797          	auipc	a5,0xb3
ffffffffc02052fa:	ef278793          	addi	a5,a5,-270 # ffffffffc02b81e8 <current>
ffffffffc02052fe:	639c                	ld	a5,0(a5)
{
ffffffffc0205300:	7135                	addi	sp,sp,-160
ffffffffc0205302:	e14a                	sd	s2,128(sp)
ffffffffc0205304:	ed06                	sd	ra,152(sp)
ffffffffc0205306:	e922                	sd	s0,144(sp)
ffffffffc0205308:	e526                	sd	s1,136(sp)
ffffffffc020530a:	fcce                	sd	s3,120(sp)
ffffffffc020530c:	f8d2                	sd	s4,112(sp)
ffffffffc020530e:	f4d6                	sd	s5,104(sp)
ffffffffc0205310:	f0da                	sd	s6,96(sp)
ffffffffc0205312:	ecde                	sd	s7,88(sp)
ffffffffc0205314:	e8e2                	sd	s8,80(sp)
ffffffffc0205316:	e4e6                	sd	s9,72(sp)
ffffffffc0205318:	e0ea                	sd	s10,64(sp)
ffffffffc020531a:	fc6e                	sd	s11,56(sp)
ffffffffc020531c:	e432                	sd	a2,8(sp)
ffffffffc020531e:	e836                	sd	a3,16(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0205320:	0287b903          	ld	s2,40(a5)

    // name 在首次内核线程启动时位于内核空间，之后可能来自用户空间。
    if (name == NULL || len == 0 || len > PROC_NAME_LEN ||
ffffffffc0205324:	3a050d63          	beqz	a0,ffffffffc02056de <do_execve+0x3e8>
ffffffffc0205328:	fff58793          	addi	a5,a1,-1
ffffffffc020532c:	4739                	li	a4,14
ffffffffc020532e:	84ae                	mv	s1,a1
ffffffffc0205330:	3af76763          	bltu	a4,a5,ffffffffc02056de <do_execve+0x3e8>
ffffffffc0205334:	842a                	mv	s0,a0
        !user_mem_check(mm, (uintptr_t)name, len, 0))
ffffffffc0205336:	862e                	mv	a2,a1
ffffffffc0205338:	4681                	li	a3,0
ffffffffc020533a:	85aa                	mv	a1,a0
ffffffffc020533c:	854a                	mv	a0,s2
ffffffffc020533e:	c7eff0ef          	jal	ra,ffffffffc02047bc <user_mem_check>
    if (name == NULL || len == 0 || len > PROC_NAME_LEN ||
ffffffffc0205342:	38050e63          	beqz	a0,ffffffffc02056de <do_execve+0x3e8>
    {
        return -E_INVAL;
    }
    char local_name[PROC_NAME_LEN + 1];
    memset(local_name, 0, sizeof(local_name));
ffffffffc0205346:	4641                	li	a2,16
ffffffffc0205348:	4581                	li	a1,0
ffffffffc020534a:	1008                	addi	a0,sp,32
ffffffffc020534c:	6d7000ef          	jal	ra,ffffffffc0206222 <memset>
    memcpy(local_name, name, len);
ffffffffc0205350:	8626                	mv	a2,s1
ffffffffc0205352:	85a2                	mv	a1,s0
ffffffffc0205354:	1008                	addi	a0,sp,32
ffffffffc0205356:	6df000ef          	jal	ra,ffffffffc0206234 <memcpy>

    if (mm != NULL)
ffffffffc020535a:	2e090463          	beqz	s2,ffffffffc0205642 <do_execve+0x34c>
    {
        // 释放旧的用户地址空间，先切回内核页表。
        write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc020535e:	000b3797          	auipc	a5,0xb3
ffffffffc0205362:	e527b783          	ld	a5,-430(a5) # ffffffffc02b81b0 <boot_pgdir_pa>
ffffffffc0205366:	577d                	li	a4,-1
ffffffffc0205368:	177e                	slli	a4,a4,0x3f
ffffffffc020536a:	83b1                	srli	a5,a5,0xc
ffffffffc020536c:	8fd9                	or	a5,a5,a4
ffffffffc020536e:	18079073          	csrw	satp,a5
ffffffffc0205372:	12000073          	sfence.vma
ffffffffc0205376:	03092783          	lw	a5,48(s2)
ffffffffc020537a:	fff7871b          	addiw	a4,a5,-1
ffffffffc020537e:	02e92823          	sw	a4,48(s2)
                            (boot_pgdir_pa >> RISCV_PGSHIFT));
        flush_tlb();
        if (mm_count_dec(mm) == 0)
ffffffffc0205382:	2a070663          	beqz	a4,ffffffffc020562e <do_execve+0x338>
        {
            exit_mmap(mm);
            put_pgdir(mm);
            mm_destroy(mm);
        }
        current->mm = NULL;
ffffffffc0205386:	000b3797          	auipc	a5,0xb3
ffffffffc020538a:	e6278793          	addi	a5,a5,-414 # ffffffffc02b81e8 <current>
ffffffffc020538e:	639c                	ld	a5,0(a5)
ffffffffc0205390:	0207b423          	sd	zero,40(a5)
    if (binary == NULL || size < sizeof(struct elfhdr))
ffffffffc0205394:	66a2                	ld	a3,8(sp)
ffffffffc0205396:	34068263          	beqz	a3,ffffffffc02056da <do_execve+0x3e4>
ffffffffc020539a:	6642                	ld	a2,16(sp)
ffffffffc020539c:	03f00793          	li	a5,63
ffffffffc02053a0:	32c7fd63          	bgeu	a5,a2,ffffffffc02056da <do_execve+0x3e4>
    if (elf->e_magic != ELF_MAGIC ||
ffffffffc02053a4:	4298                	lw	a4,0(a3)
ffffffffc02053a6:	464c47b7          	lui	a5,0x464c4
ffffffffc02053aa:	57f78793          	addi	a5,a5,1407 # 464c457f <_binary_obj___user_cowtest_out_size+0x464b7b77>
ffffffffc02053ae:	32f71663          	bne	a4,a5,ffffffffc02056da <do_execve+0x3e4>
ffffffffc02053b2:	0366d703          	lhu	a4,54(a3)
ffffffffc02053b6:	03800793          	li	a5,56
ffffffffc02053ba:	32f71063          	bne	a4,a5,ffffffffc02056da <do_execve+0x3e4>
        elf->e_phoff > size ||
ffffffffc02053be:	729c                	ld	a5,32(a3)
        elf->e_phentsize != sizeof(struct proghdr) ||
ffffffffc02053c0:	30f66d63          	bltu	a2,a5,ffffffffc02056da <do_execve+0x3e4>
        elf->e_phnum > (size - elf->e_phoff) / sizeof(struct proghdr) ||
ffffffffc02053c4:	40f607b3          	sub	a5,a2,a5
ffffffffc02053c8:	02e7d7b3          	divu	a5,a5,a4
ffffffffc02053cc:	0386d703          	lhu	a4,56(a3)
        elf->e_phoff > size ||
ffffffffc02053d0:	30e7e563          	bltu	a5,a4,ffffffffc02056da <do_execve+0x3e4>
        !USER_ACCESS(elf->e_entry, elf->e_entry + 1))
ffffffffc02053d4:	6e94                	ld	a3,24(a3)
ffffffffc02053d6:	ffe007b7          	lui	a5,0xffe00
        elf->e_phnum > (size - elf->e_phoff) / sizeof(struct proghdr) ||
ffffffffc02053da:	7fe00737          	lui	a4,0x7fe00
        !USER_ACCESS(elf->e_entry, elf->e_entry + 1))
ffffffffc02053de:	97b6                	add	a5,a5,a3
        elf->e_phnum > (size - elf->e_phoff) / sizeof(struct proghdr) ||
ffffffffc02053e0:	2ee7fd63          	bgeu	a5,a4,ffffffffc02056da <do_execve+0x3e4>
    if ((mm = mm_create()) == NULL)
ffffffffc02053e4:	b81fe0ef          	jal	ra,ffffffffc0203f64 <mm_create>
ffffffffc02053e8:	842a                	mv	s0,a0
ffffffffc02053ea:	3c050363          	beqz	a0,ffffffffc02057b0 <do_execve+0x4ba>
    if ((page = alloc_page()) == NULL)
ffffffffc02053ee:	4505                	li	a0,1
ffffffffc02053f0:	958fd0ef          	jal	ra,ffffffffc0202548 <alloc_pages>
ffffffffc02053f4:	3a050c63          	beqz	a0,ffffffffc02057ac <do_execve+0x4b6>
    return page - pages + nbase;
ffffffffc02053f8:	000b3b17          	auipc	s6,0xb3
ffffffffc02053fc:	dd0b0b13          	addi	s6,s6,-560 # ffffffffc02b81c8 <pages>
ffffffffc0205400:	000b3683          	ld	a3,0(s6)
ffffffffc0205404:	00003a17          	auipc	s4,0x3
ffffffffc0205408:	204a3a03          	ld	s4,516(s4) # ffffffffc0208608 <nbase>
    return KADDR(page2pa(page));
ffffffffc020540c:	000b3a97          	auipc	s5,0xb3
ffffffffc0205410:	db4a8a93          	addi	s5,s5,-588 # ffffffffc02b81c0 <npage>
    return page - pages + nbase;
ffffffffc0205414:	40d506b3          	sub	a3,a0,a3
ffffffffc0205418:	8699                	srai	a3,a3,0x6
ffffffffc020541a:	96d2                	add	a3,a3,s4
    return KADDR(page2pa(page));
ffffffffc020541c:	000ab703          	ld	a4,0(s5)
ffffffffc0205420:	00c69793          	slli	a5,a3,0xc
ffffffffc0205424:	83b1                	srli	a5,a5,0xc
    return page2ppn(page) << PGSHIFT;
ffffffffc0205426:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc0205428:	34e7f663          	bgeu	a5,a4,ffffffffc0205774 <do_execve+0x47e>
ffffffffc020542c:	000b3997          	auipc	s3,0xb3
ffffffffc0205430:	db498993          	addi	s3,s3,-588 # ffffffffc02b81e0 <va_pa_offset>
ffffffffc0205434:	0009b483          	ld	s1,0(s3)
    memcpy(pgdir, boot_pgdir_va, PGSIZE);
ffffffffc0205438:	6605                	lui	a2,0x1
ffffffffc020543a:	000b3597          	auipc	a1,0xb3
ffffffffc020543e:	d7e5b583          	ld	a1,-642(a1) # ffffffffc02b81b8 <boot_pgdir_va>
ffffffffc0205442:	94b6                	add	s1,s1,a3
ffffffffc0205444:	8526                	mv	a0,s1
ffffffffc0205446:	5ef000ef          	jal	ra,ffffffffc0206234 <memcpy>
    for (int i = 0; i < elf->e_phnum; i++, ph++)
ffffffffc020544a:	66a2                	ld	a3,8(sp)
ffffffffc020544c:	e002                	sd	zero,0(sp)
ffffffffc020544e:	0386d783          	lhu	a5,56(a3)
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
ffffffffc0205452:	0206b903          	ld	s2,32(a3)
    mm->pgdir = pgdir;
ffffffffc0205456:	ec04                	sd	s1,24(s0)
    for (int i = 0; i < elf->e_phnum; i++, ph++)
ffffffffc0205458:	873e                	mv	a4,a5
    struct proghdr *ph = (struct proghdr *)(binary + elf->e_phoff);
ffffffffc020545a:	9936                	add	s2,s2,a3
    for (int i = 0; i < elf->e_phnum; i++, ph++)
ffffffffc020545c:	20078763          	beqz	a5,ffffffffc020566a <do_execve+0x374>
ffffffffc0205460:	5bfd                	li	s7,-1
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc0205462:	6485                	lui	s1,0x1
ffffffffc0205464:	00cbdb93          	srli	s7,s7,0xc
ffffffffc0205468:	a819                	j	ffffffffc020547e <do_execve+0x188>
    for (int i = 0; i < elf->e_phnum; i++, ph++)
ffffffffc020546a:	6782                	ld	a5,0(sp)
ffffffffc020546c:	03890913          	addi	s2,s2,56
ffffffffc0205470:	0017869b          	addiw	a3,a5,1
ffffffffc0205474:	e036                	sd	a3,0(sp)
ffffffffc0205476:	0007079b          	sext.w	a5,a4
ffffffffc020547a:	1ef6d863          	bge	a3,a5,ffffffffc020566a <do_execve+0x374>
        if (ph->p_type != ELF_PT_LOAD)
ffffffffc020547e:	00092783          	lw	a5,0(s2)
ffffffffc0205482:	4685                	li	a3,1
ffffffffc0205484:	fed793e3          	bne	a5,a3,ffffffffc020546a <do_execve+0x174>
        if (ph->p_filesz > ph->p_memsz || ph->p_offset > size ||
ffffffffc0205488:	02093703          	ld	a4,32(s2)
ffffffffc020548c:	02893603          	ld	a2,40(s2)
ffffffffc0205490:	16e66663          	bltu	a2,a4,ffffffffc02055fc <do_execve+0x306>
ffffffffc0205494:	00893783          	ld	a5,8(s2)
ffffffffc0205498:	66c2                	ld	a3,16(sp)
ffffffffc020549a:	16f6e163          	bltu	a3,a5,ffffffffc02055fc <do_execve+0x306>
            ph->p_filesz > size - ph->p_offset || ph->p_memsz == 0 ||
ffffffffc020549e:	40f687b3          	sub	a5,a3,a5
        if (ph->p_filesz > ph->p_memsz || ph->p_offset > size ||
ffffffffc02054a2:	14e7ed63          	bltu	a5,a4,ffffffffc02055fc <do_execve+0x306>
            ph->p_filesz > size - ph->p_offset || ph->p_memsz == 0 ||
ffffffffc02054a6:	14060b63          	beqz	a2,ffffffffc02055fc <do_execve+0x306>
            ph->p_va > USERTOP || ph->p_memsz > USERTOP - ph->p_va ||
ffffffffc02054aa:	01093583          	ld	a1,16(s2)
ffffffffc02054ae:	4785                	li	a5,1
ffffffffc02054b0:	01f79713          	slli	a4,a5,0x1f
ffffffffc02054b4:	40b707b3          	sub	a5,a4,a1
ffffffffc02054b8:	14c7e263          	bltu	a5,a2,ffffffffc02055fc <do_execve+0x306>
ffffffffc02054bc:	ffe007b7          	lui	a5,0xffe00
ffffffffc02054c0:	97ae                	add	a5,a5,a1
ffffffffc02054c2:	7fe006b7          	lui	a3,0x7fe00
ffffffffc02054c6:	12f6eb63          	bltu	a3,a5,ffffffffc02055fc <do_execve+0x306>
            !USER_ACCESS(ph->p_va, ph->p_va + ph->p_memsz))
ffffffffc02054ca:	00b607b3          	add	a5,a2,a1
ffffffffc02054ce:	12f5f763          	bgeu	a1,a5,ffffffffc02055fc <do_execve+0x306>
ffffffffc02054d2:	12f76563          	bltu	a4,a5,ffffffffc02055fc <do_execve+0x306>
        if (ph->p_flags & ELF_PF_X)
ffffffffc02054d6:	00492783          	lw	a5,4(s2)
ffffffffc02054da:	0017f693          	andi	a3,a5,1
        if (ph->p_flags & ELF_PF_W)
ffffffffc02054de:	0027f713          	andi	a4,a5,2
        if (ph->p_flags & ELF_PF_R)
ffffffffc02054e2:	8b91                	andi	a5,a5,4
        if (ph->p_flags & ELF_PF_X)
ffffffffc02054e4:	10068663          	beqz	a3,ffffffffc02055f0 <do_execve+0x2fa>
        if (ph->p_flags & ELF_PF_W)
ffffffffc02054e8:	12070763          	beqz	a4,ffffffffc0205616 <do_execve+0x320>
            vm_flags |= VM_EXEC;
ffffffffc02054ec:	4691                	li	a3,4
            vm_flags |= VM_READ;
ffffffffc02054ee:	0036e693          	ori	a3,a3,3
        if ((ret = mm_map(mm, ph->p_va, ph->p_memsz, vm_flags, NULL)) != 0)
ffffffffc02054f2:	4701                	li	a4,0
ffffffffc02054f4:	8522                	mv	a0,s0
ffffffffc02054f6:	ec36                	sd	a3,24(sp)
ffffffffc02054f8:	bfffe0ef          	jal	ra,ffffffffc02040f6 <mm_map>
ffffffffc02054fc:	66e2                	ld	a3,24(sp)
ffffffffc02054fe:	8c2a                	mv	s8,a0
ffffffffc0205500:	0e051f63          	bnez	a0,ffffffffc02055fe <do_execve+0x308>
        if (vm_flags & VM_WRITE) perm |= PTE_W;
ffffffffc0205504:	4759                	li	a4,22
ffffffffc0205506:	0026f793          	andi	a5,a3,2
ffffffffc020550a:	8cba                	mv	s9,a4
ffffffffc020550c:	e399                	bnez	a5,ffffffffc0205512 <do_execve+0x21c>
ffffffffc020550e:	47c9                	li	a5,18
ffffffffc0205510:	8cbe                	mv	s9,a5
        if (vm_flags & VM_EXEC) perm |= PTE_X;
ffffffffc0205512:	8a91                	andi	a3,a3,4
ffffffffc0205514:	c681                	beqz	a3,ffffffffc020551c <do_execve+0x226>
ffffffffc0205516:	008ce793          	ori	a5,s9,8
ffffffffc020551a:	8cbe                	mv	s9,a5
        uintptr_t seg_end = ph->p_va + ph->p_memsz;
ffffffffc020551c:	01093d03          	ld	s10,16(s2)
ffffffffc0205520:	02893c03          	ld	s8,40(s2)
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc0205524:	77fd                	lui	a5,0xfffff
ffffffffc0205526:	00fd7db3          	and	s11,s10,a5
        uintptr_t seg_end = ph->p_va + ph->p_memsz;
ffffffffc020552a:	9c6a                	add	s8,s8,s10
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc020552c:	018de663          	bltu	s11,s8,ffffffffc0205538 <do_execve+0x242>
ffffffffc0205530:	a889                	j	ffffffffc0205582 <do_execve+0x28c>
ffffffffc0205532:	9da6                	add	s11,s11,s1
ffffffffc0205534:	058df563          	bgeu	s11,s8,ffffffffc020557e <do_execve+0x288>
            if (get_page(mm->pgdir, va, NULL) == NULL)
ffffffffc0205538:	6c08                	ld	a0,24(s0)
ffffffffc020553a:	4601                	li	a2,0
ffffffffc020553c:	85ee                	mv	a1,s11
ffffffffc020553e:	aeafd0ef          	jal	ra,ffffffffc0202828 <get_page>
ffffffffc0205542:	f965                	bnez	a0,ffffffffc0205532 <do_execve+0x23c>
                struct Page *page = pgdir_alloc_page(mm->pgdir, va, perm);
ffffffffc0205544:	6c08                	ld	a0,24(s0)
ffffffffc0205546:	8666                	mv	a2,s9
ffffffffc0205548:	85ee                	mv	a1,s11
ffffffffc020554a:	f58fe0ef          	jal	ra,ffffffffc0203ca2 <pgdir_alloc_page>
                if (page == NULL)
ffffffffc020554e:	18050063          	beqz	a0,ffffffffc02056ce <do_execve+0x3d8>
    return page - pages + nbase;
ffffffffc0205552:	000b3683          	ld	a3,0(s6)
    return KADDR(page2pa(page));
ffffffffc0205556:	000ab703          	ld	a4,0(s5)
    return page - pages + nbase;
ffffffffc020555a:	8d15                	sub	a0,a0,a3
ffffffffc020555c:	8519                	srai	a0,a0,0x6
ffffffffc020555e:	9552                	add	a0,a0,s4
    return KADDR(page2pa(page));
ffffffffc0205560:	017576b3          	and	a3,a0,s7
    return page2ppn(page) << PGSHIFT;
ffffffffc0205564:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc0205566:	20e6f663          	bgeu	a3,a4,ffffffffc0205772 <do_execve+0x47c>
ffffffffc020556a:	0009b703          	ld	a4,0(s3)
                memset(page2kva(page), 0, PGSIZE);
ffffffffc020556e:	6605                	lui	a2,0x1
ffffffffc0205570:	4581                	li	a1,0
ffffffffc0205572:	953a                	add	a0,a0,a4
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc0205574:	9da6                	add	s11,s11,s1
                memset(page2kva(page), 0, PGSIZE);
ffffffffc0205576:	4ad000ef          	jal	ra,ffffffffc0206222 <memset>
        for (uintptr_t va = ROUNDDOWN(ph->p_va, PGSIZE); va < seg_end; va += PGSIZE)
ffffffffc020557a:	fb8defe3          	bltu	s11,s8,ffffffffc0205538 <do_execve+0x242>
        uintptr_t dst = ph->p_va;
ffffffffc020557e:	01093d03          	ld	s10,16(s2)
        uintptr_t src = (uintptr_t)binary + ph->p_offset;
ffffffffc0205582:	00893c03          	ld	s8,8(s2)
ffffffffc0205586:	67a2                	ld	a5,8(sp)
        size_t left = ph->p_filesz;
ffffffffc0205588:	02093d83          	ld	s11,32(s2)
        uintptr_t src = (uintptr_t)binary + ph->p_offset;
ffffffffc020558c:	9c3e                	add	s8,s8,a5
        while (left > 0)
ffffffffc020558e:	040d8e63          	beqz	s11,ffffffffc02055ea <do_execve+0x2f4>
            struct Page *page = get_page(mm->pgdir, dst, NULL);
ffffffffc0205592:	6c08                	ld	a0,24(s0)
ffffffffc0205594:	4601                	li	a2,0
ffffffffc0205596:	85ea                	mv	a1,s10
ffffffffc0205598:	a90fd0ef          	jal	ra,ffffffffc0202828 <get_page>
            assert(page != NULL);
ffffffffc020559c:	1e050863          	beqz	a0,ffffffffc020578c <do_execve+0x496>
            size_t off = dst % PGSIZE;
ffffffffc02055a0:	6785                	lui	a5,0x1
ffffffffc02055a2:	17fd                	addi	a5,a5,-1
ffffffffc02055a4:	00fd77b3          	and	a5,s10,a5
            size_t n = (PGSIZE - off) < left ? (PGSIZE - off) : left;
ffffffffc02055a8:	40f48cb3          	sub	s9,s1,a5
ffffffffc02055ac:	019df363          	bgeu	s11,s9,ffffffffc02055b2 <do_execve+0x2bc>
ffffffffc02055b0:	8cee                	mv	s9,s11
    return page - pages + nbase;
ffffffffc02055b2:	000b3803          	ld	a6,0(s6)
    return KADDR(page2pa(page));
ffffffffc02055b6:	000ab583          	ld	a1,0(s5)
    return page - pages + nbase;
ffffffffc02055ba:	41050533          	sub	a0,a0,a6
ffffffffc02055be:	8519                	srai	a0,a0,0x6
ffffffffc02055c0:	9552                	add	a0,a0,s4
    return KADDR(page2pa(page));
ffffffffc02055c2:	01757833          	and	a6,a0,s7
    return page2ppn(page) << PGSHIFT;
ffffffffc02055c6:	0532                	slli	a0,a0,0xc
    return KADDR(page2pa(page));
ffffffffc02055c8:	1ab87563          	bgeu	a6,a1,ffffffffc0205772 <do_execve+0x47c>
            memcpy((void *)((uintptr_t)page2kva(page) + off), (void *)src, n);
ffffffffc02055cc:	0009b803          	ld	a6,0(s3)
ffffffffc02055d0:	85e2                	mv	a1,s8
ffffffffc02055d2:	8666                	mv	a2,s9
ffffffffc02055d4:	97c2                	add	a5,a5,a6
ffffffffc02055d6:	953e                	add	a0,a0,a5
            left -= n;
ffffffffc02055d8:	419d8db3          	sub	s11,s11,s9
            memcpy((void *)((uintptr_t)page2kva(page) + off), (void *)src, n);
ffffffffc02055dc:	459000ef          	jal	ra,ffffffffc0206234 <memcpy>
            src += n;
ffffffffc02055e0:	9c66                	add	s8,s8,s9
            dst += n;
ffffffffc02055e2:	9d66                	add	s10,s10,s9
        while (left > 0)
ffffffffc02055e4:	fa0d97e3          	bnez	s11,ffffffffc0205592 <do_execve+0x29c>
ffffffffc02055e8:	67a2                	ld	a5,8(sp)
ffffffffc02055ea:	0387d703          	lhu	a4,56(a5) # 1038 <_binary_obj___user_faultread_out_size-0x8b80>
ffffffffc02055ee:	bdb5                	j	ffffffffc020546a <do_execve+0x174>
        if (ph->p_flags & ELF_PF_W)
ffffffffc02055f0:	ee071fe3          	bnez	a4,ffffffffc02054ee <do_execve+0x1f8>
        if (ph->p_flags & ELF_PF_R)
ffffffffc02055f4:	c781                	beqz	a5,ffffffffc02055fc <do_execve+0x306>
            vm_flags |= VM_READ;
ffffffffc02055f6:	00176693          	ori	a3,a4,1
        if ((ret = mm_map(mm, ph->p_va, ph->p_memsz, vm_flags, NULL)) != 0)
ffffffffc02055fa:	bde5                	j	ffffffffc02054f2 <do_execve+0x1fc>
            ret = -E_INVAL_ELF;
ffffffffc02055fc:	5c61                	li	s8,-8
    exit_mmap(mm);
ffffffffc02055fe:	8522                	mv	a0,s0
ffffffffc0205600:	c41fe0ef          	jal	ra,ffffffffc0204240 <exit_mmap>
    put_pgdir(mm);
ffffffffc0205604:	8522                	mv	a0,s0
ffffffffc0205606:	c5cff0ef          	jal	ra,ffffffffc0204a62 <put_pgdir>
    mm_destroy(mm);
ffffffffc020560a:	8522                	mv	a0,s0
ffffffffc020560c:	a99fe0ef          	jal	ra,ffffffffc02040a4 <mm_destroy>
    }
    set_proc_name(current, local_name);
    return 0;

execve_exit:
    do_exit(ret);
ffffffffc0205610:	8562                	mv	a0,s8
ffffffffc0205612:	ab5ff0ef          	jal	ra,ffffffffc02050c6 <do_exit>
        if (ph->p_flags & ELF_PF_R)
ffffffffc0205616:	efd5                	bnez	a5,ffffffffc02056d2 <do_execve+0x3dc>
        if ((ret = mm_map(mm, ph->p_va, ph->p_memsz, vm_flags, NULL)) != 0)
ffffffffc0205618:	4701                	li	a4,0
ffffffffc020561a:	4691                	li	a3,4
ffffffffc020561c:	8522                	mv	a0,s0
ffffffffc020561e:	ad9fe0ef          	jal	ra,ffffffffc02040f6 <mm_map>
ffffffffc0205622:	8c2a                	mv	s8,a0
ffffffffc0205624:	fd69                	bnez	a0,ffffffffc02055fe <do_execve+0x308>
        uint32_t perm = PTE_U;
ffffffffc0205626:	47c1                	li	a5,16
            vm_flags |= VM_EXEC;
ffffffffc0205628:	4691                	li	a3,4
        uint32_t perm = PTE_U;
ffffffffc020562a:	8cbe                	mv	s9,a5
ffffffffc020562c:	b5dd                	j	ffffffffc0205512 <do_execve+0x21c>
            exit_mmap(mm);
ffffffffc020562e:	854a                	mv	a0,s2
ffffffffc0205630:	c11fe0ef          	jal	ra,ffffffffc0204240 <exit_mmap>
            put_pgdir(mm);
ffffffffc0205634:	854a                	mv	a0,s2
ffffffffc0205636:	c2cff0ef          	jal	ra,ffffffffc0204a62 <put_pgdir>
            mm_destroy(mm);
ffffffffc020563a:	854a                	mv	a0,s2
ffffffffc020563c:	a69fe0ef          	jal	ra,ffffffffc02040a4 <mm_destroy>
ffffffffc0205640:	b399                	j	ffffffffc0205386 <do_execve+0x90>
    if (current->mm != NULL)
ffffffffc0205642:	000b3797          	auipc	a5,0xb3
ffffffffc0205646:	ba678793          	addi	a5,a5,-1114 # ffffffffc02b81e8 <current>
ffffffffc020564a:	639c                	ld	a5,0(a5)
ffffffffc020564c:	779c                	ld	a5,40(a5)
ffffffffc020564e:	d40783e3          	beqz	a5,ffffffffc0205394 <do_execve+0x9e>
        panic("load_icode: current->mm must be empty.\n");
ffffffffc0205652:	00003617          	auipc	a2,0x3
ffffffffc0205656:	a3e60613          	addi	a2,a2,-1474 # ffffffffc0208090 <default_pmm_manager+0xb18>
ffffffffc020565a:	27600593          	li	a1,630
ffffffffc020565e:	00003517          	auipc	a0,0x3
ffffffffc0205662:	92a50513          	addi	a0,a0,-1750 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc0205666:	de9fa0ef          	jal	ra,ffffffffc020044e <__panic>
    if ((ret = mm_map(mm, ustack_top - USTACKSIZE, USTACKSIZE,
ffffffffc020566a:	4701                	li	a4,0
ffffffffc020566c:	46ad                	li	a3,11
ffffffffc020566e:	00100637          	lui	a2,0x100
ffffffffc0205672:	7ff005b7          	lui	a1,0x7ff00
ffffffffc0205676:	8522                	mv	a0,s0
ffffffffc0205678:	a7ffe0ef          	jal	ra,ffffffffc02040f6 <mm_map>
ffffffffc020567c:	8c2a                	mv	s8,a0
ffffffffc020567e:	f141                	bnez	a0,ffffffffc02055fe <do_execve+0x308>
ffffffffc0205680:	54fd                	li	s1,-1
    for (uintptr_t va = ustack_top - USTACKSIZE; va < ustack_top; va += PGSIZE)
ffffffffc0205682:	4905                	li	s2,1
ffffffffc0205684:	7ff00d37          	lui	s10,0x7ff00
ffffffffc0205688:	00c4dc93          	srli	s9,s1,0xc
ffffffffc020568c:	01f91b93          	slli	s7,s2,0x1f
ffffffffc0205690:	a80d                	j	ffffffffc02056c2 <do_execve+0x3cc>
    return page - pages + nbase;
ffffffffc0205692:	000b3683          	ld	a3,0(s6)
    return KADDR(page2pa(page));
ffffffffc0205696:	000ab783          	ld	a5,0(s5)
    return page - pages + nbase;
ffffffffc020569a:	40d506b3          	sub	a3,a0,a3
ffffffffc020569e:	8699                	srai	a3,a3,0x6
ffffffffc02056a0:	96d2                	add	a3,a3,s4
    return KADDR(page2pa(page));
ffffffffc02056a2:	0196f733          	and	a4,a3,s9
    return page2ppn(page) << PGSHIFT;
ffffffffc02056a6:	06b2                	slli	a3,a3,0xc
    return KADDR(page2pa(page));
ffffffffc02056a8:	0cf77663          	bgeu	a4,a5,ffffffffc0205774 <do_execve+0x47e>
ffffffffc02056ac:	0009b503          	ld	a0,0(s3)
        memset(page2kva(page), 0, PGSIZE);
ffffffffc02056b0:	6605                	lui	a2,0x1
ffffffffc02056b2:	4581                	li	a1,0
ffffffffc02056b4:	9536                	add	a0,a0,a3
ffffffffc02056b6:	36d000ef          	jal	ra,ffffffffc0206222 <memset>
    for (uintptr_t va = ustack_top - USTACKSIZE; va < ustack_top; va += PGSIZE)
ffffffffc02056ba:	6785                	lui	a5,0x1
ffffffffc02056bc:	9d3e                	add	s10,s10,a5
ffffffffc02056be:	057d0163          	beq	s10,s7,ffffffffc0205700 <do_execve+0x40a>
        struct Page *page = pgdir_alloc_page(mm->pgdir, va, PTE_U | PTE_R | PTE_W);
ffffffffc02056c2:	6c08                	ld	a0,24(s0)
ffffffffc02056c4:	4659                	li	a2,22
ffffffffc02056c6:	85ea                	mv	a1,s10
ffffffffc02056c8:	ddafe0ef          	jal	ra,ffffffffc0203ca2 <pgdir_alloc_page>
        if (page == NULL)
ffffffffc02056cc:	f179                	bnez	a0,ffffffffc0205692 <do_execve+0x39c>
                    ret = -E_NO_MEM;
ffffffffc02056ce:	5c71                	li	s8,-4
ffffffffc02056d0:	b73d                	j	ffffffffc02055fe <do_execve+0x308>
            vm_flags |= VM_EXEC;
ffffffffc02056d2:	4711                	li	a4,4
            vm_flags |= VM_READ;
ffffffffc02056d4:	00176693          	ori	a3,a4,1
        if ((ret = mm_map(mm, ph->p_va, ph->p_memsz, vm_flags, NULL)) != 0)
ffffffffc02056d8:	bd29                	j	ffffffffc02054f2 <do_execve+0x1fc>
        return -E_INVAL_ELF;
ffffffffc02056da:	5c61                	li	s8,-8
ffffffffc02056dc:	bf15                	j	ffffffffc0205610 <do_execve+0x31a>
        return -E_INVAL;
ffffffffc02056de:	5c75                	li	s8,-3
    panic("already exit: %e.\n", ret);
}
ffffffffc02056e0:	60ea                	ld	ra,152(sp)
ffffffffc02056e2:	644a                	ld	s0,144(sp)
ffffffffc02056e4:	64aa                	ld	s1,136(sp)
ffffffffc02056e6:	690a                	ld	s2,128(sp)
ffffffffc02056e8:	79e6                	ld	s3,120(sp)
ffffffffc02056ea:	7a46                	ld	s4,112(sp)
ffffffffc02056ec:	7aa6                	ld	s5,104(sp)
ffffffffc02056ee:	7b06                	ld	s6,96(sp)
ffffffffc02056f0:	6be6                	ld	s7,88(sp)
ffffffffc02056f2:	6ca6                	ld	s9,72(sp)
ffffffffc02056f4:	6d06                	ld	s10,64(sp)
ffffffffc02056f6:	7de2                	ld	s11,56(sp)
ffffffffc02056f8:	8562                	mv	a0,s8
ffffffffc02056fa:	6c46                	ld	s8,80(sp)
ffffffffc02056fc:	610d                	addi	sp,sp,160
ffffffffc02056fe:	8082                	ret
    current->mm = mm;
ffffffffc0205700:	000b3797          	auipc	a5,0xb3
ffffffffc0205704:	ae878793          	addi	a5,a5,-1304 # ffffffffc02b81e8 <current>
ffffffffc0205708:	6398                	ld	a4,0(a5)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc020570a:	6c14                	ld	a3,24(s0)
ffffffffc020570c:	c02007b7          	lui	a5,0xc0200
    current->mm = mm;
ffffffffc0205710:	f700                	sd	s0,40(a4)
    current->pgdir = PADDR(mm->pgdir);
ffffffffc0205712:	0af6e163          	bltu	a3,a5,ffffffffc02057b4 <do_execve+0x4be>
ffffffffc0205716:	0009b783          	ld	a5,0(s3)
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc020571a:	14fe                	slli	s1,s1,0x3f
    current->pgdir = PADDR(mm->pgdir);
ffffffffc020571c:	8e9d                	sub	a3,a3,a5
ffffffffc020571e:	f754                	sd	a3,168(a4)
    write_csr(satp, ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc0205720:	82b1                	srli	a3,a3,0xc
ffffffffc0205722:	8ec5                	or	a3,a3,s1
    mm->mm_count = val;
ffffffffc0205724:	03242823          	sw	s2,48(s0)
ffffffffc0205728:	18069073          	csrw	satp,a3
    asm volatile("sfence.vma");
ffffffffc020572c:	12000073          	sfence.vma
    current->tf->gpr.sp = ustack_top;
ffffffffc0205730:	000b3797          	auipc	a5,0xb3
ffffffffc0205734:	ab878793          	addi	a5,a5,-1352 # ffffffffc02b81e8 <current>
ffffffffc0205738:	6380                	ld	s0,0(a5)
    current->tf->epc = elf->e_entry;
ffffffffc020573a:	67a2                	ld	a5,8(sp)
    current->tf->gpr.sp = ustack_top;
ffffffffc020573c:	7058                	ld	a4,160(s0)
    current->tf->epc = elf->e_entry;
ffffffffc020573e:	6f9c                	ld	a5,24(a5)
    current->tf->gpr.sp = ustack_top;
ffffffffc0205740:	01a73823          	sd	s10,16(a4) # 7fe00010 <_binary_obj___user_cowtest_out_size+0x7fdf3608>
    current->tf->epc = elf->e_entry;
ffffffffc0205744:	10f73423          	sd	a5,264(a4)
    current->tf->status = (read_csr(sstatus) & ~SSTATUS_SPP) | SSTATUS_SPIE;
ffffffffc0205748:	100027f3          	csrr	a5,sstatus
ffffffffc020574c:	edf7f793          	andi	a5,a5,-289
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc0205750:	0b440413          	addi	s0,s0,180
    current->tf->status = (read_csr(sstatus) & ~SSTATUS_SPP) | SSTATUS_SPIE;
ffffffffc0205754:	0207e793          	ori	a5,a5,32
ffffffffc0205758:	10f73023          	sd	a5,256(a4)
    memset(proc->name, 0, sizeof(proc->name));
ffffffffc020575c:	4641                	li	a2,16
ffffffffc020575e:	4581                	li	a1,0
ffffffffc0205760:	8522                	mv	a0,s0
ffffffffc0205762:	2c1000ef          	jal	ra,ffffffffc0206222 <memset>
    return memcpy(proc->name, name, PROC_NAME_LEN);
ffffffffc0205766:	463d                	li	a2,15
ffffffffc0205768:	100c                	addi	a1,sp,32
ffffffffc020576a:	8522                	mv	a0,s0
ffffffffc020576c:	2c9000ef          	jal	ra,ffffffffc0206234 <memcpy>
ffffffffc0205770:	bf85                	j	ffffffffc02056e0 <do_execve+0x3ea>
    return KADDR(page2pa(page));
ffffffffc0205772:	86aa                	mv	a3,a0
ffffffffc0205774:	00001617          	auipc	a2,0x1
ffffffffc0205778:	54c60613          	addi	a2,a2,1356 # ffffffffc0206cc0 <commands+0x808>
ffffffffc020577c:	07100593          	li	a1,113
ffffffffc0205780:	00001517          	auipc	a0,0x1
ffffffffc0205784:	49050513          	addi	a0,a0,1168 # ffffffffc0206c10 <commands+0x758>
ffffffffc0205788:	cc7fa0ef          	jal	ra,ffffffffc020044e <__panic>
            assert(page != NULL);
ffffffffc020578c:	00003697          	auipc	a3,0x3
ffffffffc0205790:	92c68693          	addi	a3,a3,-1748 # ffffffffc02080b8 <default_pmm_manager+0xb40>
ffffffffc0205794:	00001617          	auipc	a2,0x1
ffffffffc0205798:	4fc60613          	addi	a2,a2,1276 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc020579c:	2d600593          	li	a1,726
ffffffffc02057a0:	00002517          	auipc	a0,0x2
ffffffffc02057a4:	7e850513          	addi	a0,a0,2024 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc02057a8:	ca7fa0ef          	jal	ra,ffffffffc020044e <__panic>
    int ret = -E_NO_MEM;
ffffffffc02057ac:	5c71                	li	s8,-4
ffffffffc02057ae:	bdb1                	j	ffffffffc020560a <do_execve+0x314>
ffffffffc02057b0:	5c71                	li	s8,-4
ffffffffc02057b2:	bdb9                	j	ffffffffc0205610 <do_execve+0x31a>
    current->pgdir = PADDR(mm->pgdir);
ffffffffc02057b4:	00001617          	auipc	a2,0x1
ffffffffc02057b8:	46c60613          	addi	a2,a2,1132 # ffffffffc0206c20 <commands+0x768>
ffffffffc02057bc:	2f400593          	li	a1,756
ffffffffc02057c0:	00002517          	auipc	a0,0x2
ffffffffc02057c4:	7c850513          	addi	a0,a0,1992 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc02057c8:	c87fa0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc02057cc <user_main>:
}

// user_main - 过渡内核线程，把自己 exec 成镜像中的用户程序。
static int
user_main(void *arg)
{
ffffffffc02057cc:	1141                	addi	sp,sp,-16
ffffffffc02057ce:	e022                	sd	s0,0(sp)
#ifdef TEST
    KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc02057d0:	000b3417          	auipc	s0,0xb3
ffffffffc02057d4:	a1840413          	addi	s0,s0,-1512 # ffffffffc02b81e8 <current>
ffffffffc02057d8:	601c                	ld	a5,0(s0)
ffffffffc02057da:	00003617          	auipc	a2,0x3
ffffffffc02057de:	8ee60613          	addi	a2,a2,-1810 # ffffffffc02080c8 <default_pmm_manager+0xb50>
ffffffffc02057e2:	00003517          	auipc	a0,0x3
ffffffffc02057e6:	8ee50513          	addi	a0,a0,-1810 # ffffffffc02080d0 <default_pmm_manager+0xb58>
ffffffffc02057ea:	43cc                	lw	a1,4(a5)
{
ffffffffc02057ec:	e406                	sd	ra,8(sp)
    KERNEL_EXECVE2(TEST, TESTSTART, TESTSIZE);
ffffffffc02057ee:	9a7fa0ef          	jal	ra,ffffffffc0200194 <cprintf>
    int64_t ret = 0, len = strlen(name);
ffffffffc02057f2:	00003517          	auipc	a0,0x3
ffffffffc02057f6:	8d650513          	addi	a0,a0,-1834 # ffffffffc02080c8 <default_pmm_manager+0xb50>
ffffffffc02057fa:	187000ef          	jal	ra,ffffffffc0206180 <strlen>
ffffffffc02057fe:	85aa                	mv	a1,a0
    ret = do_execve(name, len, binary, size);
ffffffffc0205800:	3fe07697          	auipc	a3,0x3fe07
ffffffffc0205804:	20868693          	addi	a3,a3,520 # ca08 <_binary_obj___user_cowtest_out_size>
ffffffffc0205808:	0001b617          	auipc	a2,0x1b
ffffffffc020580c:	79060613          	addi	a2,a2,1936 # ffffffffc0220f98 <_binary_obj___user_cowtest_out_start>
ffffffffc0205810:	00003517          	auipc	a0,0x3
ffffffffc0205814:	8b850513          	addi	a0,a0,-1864 # ffffffffc02080c8 <default_pmm_manager+0xb50>
ffffffffc0205818:	adfff0ef          	jal	ra,ffffffffc02052f6 <do_execve>
    if (ret < 0)
ffffffffc020581c:	00054763          	bltz	a0,ffffffffc020582a <user_main+0x5e>
        : "r"(current->tf)
ffffffffc0205820:	601c                	ld	a5,0(s0)
    asm volatile(
ffffffffc0205822:	73dc                	ld	a5,160(a5)
ffffffffc0205824:	813e                	mv	sp,a5
ffffffffc0205826:	ea6fb06f          	j	ffffffffc0200ecc <__trapret>
#else
    KERNEL_EXECVE(exit);
#endif
    panic("user_main execve failed.\n");
ffffffffc020582a:	00003617          	auipc	a2,0x3
ffffffffc020582e:	8ce60613          	addi	a2,a2,-1842 # ffffffffc02080f8 <default_pmm_manager+0xb80>
ffffffffc0205832:	35600593          	li	a1,854
ffffffffc0205836:	00002517          	auipc	a0,0x2
ffffffffc020583a:	75250513          	addi	a0,a0,1874 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc020583e:	c11fa0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205842 <do_wait>:
}

// do_wait - 等待指定子进程（pid 为 0 时等待任一子进程）并回收其资源。
int do_wait(int pid, int *code_store)
{
ffffffffc0205842:	7159                	addi	sp,sp,-112
ffffffffc0205844:	eca6                	sd	s1,88(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0205846:	000b3497          	auipc	s1,0xb3
ffffffffc020584a:	9a248493          	addi	s1,s1,-1630 # ffffffffc02b81e8 <current>
ffffffffc020584e:	609c                	ld	a5,0(s1)
{
ffffffffc0205850:	e4ce                	sd	s3,72(sp)
ffffffffc0205852:	f062                	sd	s8,32(sp)
ffffffffc0205854:	ec66                	sd	s9,24(sp)
ffffffffc0205856:	f486                	sd	ra,104(sp)
ffffffffc0205858:	f0a2                	sd	s0,96(sp)
ffffffffc020585a:	e8ca                	sd	s2,80(sp)
ffffffffc020585c:	e0d2                	sd	s4,64(sp)
ffffffffc020585e:	fc56                	sd	s5,56(sp)
ffffffffc0205860:	f85a                	sd	s6,48(sp)
ffffffffc0205862:	f45e                	sd	s7,40(sp)
ffffffffc0205864:	e86a                	sd	s10,16(sp)
    struct mm_struct *mm = current->mm;
ffffffffc0205866:	0287bc03          	ld	s8,40(a5)
{
ffffffffc020586a:	89ae                	mv	s3,a1
ffffffffc020586c:	8caa                	mv	s9,a0
    if (code_store != NULL)
ffffffffc020586e:	c981                	beqz	a1,ffffffffc020587e <do_wait+0x3c>
    {
        if (!user_mem_check(mm, (uintptr_t)code_store, sizeof(int), 1))
ffffffffc0205870:	4685                	li	a3,1
ffffffffc0205872:	4611                	li	a2,4
ffffffffc0205874:	8562                	mv	a0,s8
ffffffffc0205876:	f47fe0ef          	jal	ra,ffffffffc02047bc <user_mem_check>
ffffffffc020587a:	1a050063          	beqz	a0,ffffffffc0205a1a <do_wait+0x1d8>
    if (0 < pid && pid < MAX_PID)
ffffffffc020587e:	6a09                	lui	s4,0x2

    if (haskid)
    {
        // 有子进程但尚未退出：睡眠等待，被唤醒后重新检查。
        current->state = PROC_SLEEPING;
        current->wait_state = WT_CHILD;
ffffffffc0205880:	80000937          	lui	s2,0x80000
    if (0 < pid && pid < MAX_PID)
ffffffffc0205884:	000c8b9b          	sext.w	s7,s9
ffffffffc0205888:	fffc8a9b          	addiw	s5,s9,-1
ffffffffc020588c:	1a79                	addi	s4,s4,-2
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc020588e:	000afb17          	auipc	s6,0xaf
ffffffffc0205892:	8e2b0b13          	addi	s6,s6,-1822 # ffffffffc02b4170 <hash_list>
        current->wait_state = WT_CHILD;
ffffffffc0205896:	0905                	addi	s2,s2,1
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205898:	100027f3          	csrr	a5,sstatus
ffffffffc020589c:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc020589e:	4d01                	li	s10,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc02058a0:	eba1                	bnez	a5,ffffffffc02058f0 <do_wait+0xae>
    if (pid != 0)
ffffffffc02058a2:	040c8c63          	beqz	s9,ffffffffc02058fa <do_wait+0xb8>
    if (0 < pid && pid < MAX_PID)
ffffffffc02058a6:	035a6463          	bltu	s4,s5,ffffffffc02058ce <do_wait+0x8c>
        list_entry_t *list = hash_list + pid_hashfn(pid), *le = list;
ffffffffc02058aa:	45a9                	li	a1,10
ffffffffc02058ac:	855e                	mv	a0,s7
ffffffffc02058ae:	4ce000ef          	jal	ra,ffffffffc0205d7c <hash32>
ffffffffc02058b2:	02051793          	slli	a5,a0,0x20
ffffffffc02058b6:	01c7d513          	srli	a0,a5,0x1c
ffffffffc02058ba:	955a                	add	a0,a0,s6
ffffffffc02058bc:	842a                	mv	s0,a0
        while ((le = list_next(le)) != list)
ffffffffc02058be:	a029                	j	ffffffffc02058c8 <do_wait+0x86>
            if (proc->pid == pid)
ffffffffc02058c0:	f2c42783          	lw	a5,-212(s0)
ffffffffc02058c4:	11978063          	beq	a5,s9,ffffffffc02059c4 <do_wait+0x182>
ffffffffc02058c8:	6400                	ld	s0,8(s0)
        while ((le = list_next(le)) != list)
ffffffffc02058ca:	fe851be3          	bne	a0,s0,ffffffffc02058c0 <do_wait+0x7e>
            do_exit(-E_KILLED);
        }
        goto repeat;
    }
    local_intr_restore(intr_flag);
    return -E_BAD_PROC;
ffffffffc02058ce:	5579                	li	a0,-2
    if (flag)
ffffffffc02058d0:	140d1a63          	bnez	s10,ffffffffc0205a24 <do_wait+0x1e2>
    }
    local_intr_restore(intr_flag);
    put_kstack(proc);
    kfree(proc);
    return 0;
}
ffffffffc02058d4:	70a6                	ld	ra,104(sp)
ffffffffc02058d6:	7406                	ld	s0,96(sp)
ffffffffc02058d8:	64e6                	ld	s1,88(sp)
ffffffffc02058da:	6946                	ld	s2,80(sp)
ffffffffc02058dc:	69a6                	ld	s3,72(sp)
ffffffffc02058de:	6a06                	ld	s4,64(sp)
ffffffffc02058e0:	7ae2                	ld	s5,56(sp)
ffffffffc02058e2:	7b42                	ld	s6,48(sp)
ffffffffc02058e4:	7ba2                	ld	s7,40(sp)
ffffffffc02058e6:	7c02                	ld	s8,32(sp)
ffffffffc02058e8:	6ce2                	ld	s9,24(sp)
ffffffffc02058ea:	6d42                	ld	s10,16(sp)
ffffffffc02058ec:	6165                	addi	sp,sp,112
ffffffffc02058ee:	8082                	ret
        intr_disable();
ffffffffc02058f0:	884fb0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc02058f4:	4d05                	li	s10,1
    if (pid != 0)
ffffffffc02058f6:	fa0c98e3          	bnez	s9,ffffffffc02058a6 <do_wait+0x64>
        proc = current->cptr;
ffffffffc02058fa:	6094                	ld	a3,0(s1)
ffffffffc02058fc:	7ae0                	ld	s0,240(a3)
        for (; proc != NULL; proc = proc->optr)
ffffffffc02058fe:	d861                	beqz	s0,ffffffffc02058ce <do_wait+0x8c>
            if (proc->state == PROC_ZOMBIE)
ffffffffc0205900:	470d                	li	a4,3
ffffffffc0205902:	a021                	j	ffffffffc020590a <do_wait+0xc8>
        for (; proc != NULL; proc = proc->optr)
ffffffffc0205904:	10043403          	ld	s0,256(s0)
ffffffffc0205908:	c861                	beqz	s0,ffffffffc02059d8 <do_wait+0x196>
            if (proc->state == PROC_ZOMBIE)
ffffffffc020590a:	401c                	lw	a5,0(s0)
ffffffffc020590c:	fee79ce3          	bne	a5,a4,ffffffffc0205904 <do_wait+0xc2>
    if (flag)
ffffffffc0205910:	0e0d1863          	bnez	s10,ffffffffc0205a00 <do_wait+0x1be>
    if (proc == idleproc || proc == initproc)
ffffffffc0205914:	000b3797          	auipc	a5,0xb3
ffffffffc0205918:	8dc7b783          	ld	a5,-1828(a5) # ffffffffc02b81f0 <idleproc>
ffffffffc020591c:	14878163          	beq	a5,s0,ffffffffc0205a5e <do_wait+0x21c>
ffffffffc0205920:	000b3797          	auipc	a5,0xb3
ffffffffc0205924:	8d87b783          	ld	a5,-1832(a5) # ffffffffc02b81f8 <initproc>
ffffffffc0205928:	12878b63          	beq	a5,s0,ffffffffc0205a5e <do_wait+0x21c>
    if (code_store != NULL)
ffffffffc020592c:	00098a63          	beqz	s3,ffffffffc0205940 <do_wait+0xfe>
        if (!copy_to_user(mm, code_store, &proc->exit_code, sizeof(int)))
ffffffffc0205930:	4691                	li	a3,4
ffffffffc0205932:	0e840613          	addi	a2,s0,232
ffffffffc0205936:	85ce                	mv	a1,s3
ffffffffc0205938:	8562                	mv	a0,s8
ffffffffc020593a:	f17fe0ef          	jal	ra,ffffffffc0204850 <copy_to_user>
ffffffffc020593e:	cd71                	beqz	a0,ffffffffc0205a1a <do_wait+0x1d8>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205940:	100027f3          	csrr	a5,sstatus
ffffffffc0205944:	8b89                	andi	a5,a5,2
ffffffffc0205946:	e7f1                	bnez	a5,ffffffffc0205a12 <do_wait+0x1d0>
    return 0;
ffffffffc0205948:	4581                	li	a1,0
    __list_del(listelm->prev, listelm->next);
ffffffffc020594a:	6c70                	ld	a2,216(s0)
ffffffffc020594c:	7074                	ld	a3,224(s0)
    if (proc->optr != NULL)
ffffffffc020594e:	10043703          	ld	a4,256(s0)
        proc->optr->yptr = proc->yptr;
ffffffffc0205952:	7c7c                	ld	a5,248(s0)
    prev->next = next;
ffffffffc0205954:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc0205956:	e290                	sd	a2,0(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0205958:	6470                	ld	a2,200(s0)
ffffffffc020595a:	6874                	ld	a3,208(s0)
    prev->next = next;
ffffffffc020595c:	e614                	sd	a3,8(a2)
    next->prev = prev;
ffffffffc020595e:	e290                	sd	a2,0(a3)
    if (proc->optr != NULL)
ffffffffc0205960:	c319                	beqz	a4,ffffffffc0205966 <do_wait+0x124>
        proc->optr->yptr = proc->yptr;
ffffffffc0205962:	ff7c                	sd	a5,248(a4)
    if (proc->yptr != NULL)
ffffffffc0205964:	7c7c                	ld	a5,248(s0)
ffffffffc0205966:	c3dd                	beqz	a5,ffffffffc0205a0c <do_wait+0x1ca>
        proc->yptr->optr = proc->optr;
ffffffffc0205968:	10e7b023          	sd	a4,256(a5)
    nr_process--;
ffffffffc020596c:	000b3717          	auipc	a4,0xb3
ffffffffc0205970:	89470713          	addi	a4,a4,-1900 # ffffffffc02b8200 <nr_process>
ffffffffc0205974:	431c                	lw	a5,0(a4)
ffffffffc0205976:	37fd                	addiw	a5,a5,-1
ffffffffc0205978:	c31c                	sw	a5,0(a4)
    if (flag)
ffffffffc020597a:	e5d1                	bnez	a1,ffffffffc0205a06 <do_wait+0x1c4>
    free_pages(kva2page((void *)(proc->kstack)), KSTACKPAGE);
ffffffffc020597c:	6814                	ld	a3,16(s0)
    return pa2page(PADDR(kva));
ffffffffc020597e:	c02007b7          	lui	a5,0xc0200
ffffffffc0205982:	0cf6e263          	bltu	a3,a5,ffffffffc0205a46 <do_wait+0x204>
ffffffffc0205986:	000b3797          	auipc	a5,0xb3
ffffffffc020598a:	85a7b783          	ld	a5,-1958(a5) # ffffffffc02b81e0 <va_pa_offset>
ffffffffc020598e:	8e9d                	sub	a3,a3,a5
    if (PPN(pa) >= npage)
ffffffffc0205990:	82b1                	srli	a3,a3,0xc
ffffffffc0205992:	000b3797          	auipc	a5,0xb3
ffffffffc0205996:	82e7b783          	ld	a5,-2002(a5) # ffffffffc02b81c0 <npage>
ffffffffc020599a:	08f6fa63          	bgeu	a3,a5,ffffffffc0205a2e <do_wait+0x1ec>
    return &pages[PPN(pa) - nbase];
ffffffffc020599e:	00003517          	auipc	a0,0x3
ffffffffc02059a2:	c6a53503          	ld	a0,-918(a0) # ffffffffc0208608 <nbase>
ffffffffc02059a6:	8e89                	sub	a3,a3,a0
ffffffffc02059a8:	069a                	slli	a3,a3,0x6
ffffffffc02059aa:	000b3517          	auipc	a0,0xb3
ffffffffc02059ae:	81e53503          	ld	a0,-2018(a0) # ffffffffc02b81c8 <pages>
ffffffffc02059b2:	9536                	add	a0,a0,a3
ffffffffc02059b4:	4589                	li	a1,2
ffffffffc02059b6:	bd1fc0ef          	jal	ra,ffffffffc0202586 <free_pages>
    kfree(proc);
ffffffffc02059ba:	8522                	mv	a0,s0
ffffffffc02059bc:	a5bfc0ef          	jal	ra,ffffffffc0202416 <kfree>
    return 0;
ffffffffc02059c0:	4501                	li	a0,0
ffffffffc02059c2:	bf09                	j	ffffffffc02058d4 <do_wait+0x92>
        if (proc != NULL && proc->parent == current)
ffffffffc02059c4:	6094                	ld	a3,0(s1)
ffffffffc02059c6:	f4843783          	ld	a5,-184(s0)
ffffffffc02059ca:	f0d792e3          	bne	a5,a3,ffffffffc02058ce <do_wait+0x8c>
            if (proc->state == PROC_ZOMBIE)
ffffffffc02059ce:	f2842703          	lw	a4,-216(s0)
ffffffffc02059d2:	478d                	li	a5,3
ffffffffc02059d4:	04f70563          	beq	a4,a5,ffffffffc0205a1e <do_wait+0x1dc>
        current->state = PROC_SLEEPING;
ffffffffc02059d8:	4785                	li	a5,1
ffffffffc02059da:	c29c                	sw	a5,0(a3)
        current->wait_state = WT_CHILD;
ffffffffc02059dc:	0f26a623          	sw	s2,236(a3)
        schedule();
ffffffffc02059e0:	262000ef          	jal	ra,ffffffffc0205c42 <schedule>
ffffffffc02059e4:	000d1b63          	bnez	s10,ffffffffc02059fa <do_wait+0x1b8>
        if (current->flags & PF_EXITING)
ffffffffc02059e8:	609c                	ld	a5,0(s1)
ffffffffc02059ea:	0b07a783          	lw	a5,176(a5)
ffffffffc02059ee:	8b85                	andi	a5,a5,1
ffffffffc02059f0:	ea0784e3          	beqz	a5,ffffffffc0205898 <do_wait+0x56>
            do_exit(-E_KILLED);
ffffffffc02059f4:	555d                	li	a0,-9
ffffffffc02059f6:	ed0ff0ef          	jal	ra,ffffffffc02050c6 <do_exit>
        intr_enable();
ffffffffc02059fa:	f75fa0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc02059fe:	b7ed                	j	ffffffffc02059e8 <do_wait+0x1a6>
ffffffffc0205a00:	f6ffa0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0205a04:	bf01                	j	ffffffffc0205914 <do_wait+0xd2>
ffffffffc0205a06:	f69fa0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0205a0a:	bf8d                	j	ffffffffc020597c <do_wait+0x13a>
        proc->parent->cptr = proc->optr;
ffffffffc0205a0c:	701c                	ld	a5,32(s0)
ffffffffc0205a0e:	fbf8                	sd	a4,240(a5)
ffffffffc0205a10:	bfb1                	j	ffffffffc020596c <do_wait+0x12a>
        intr_disable();
ffffffffc0205a12:	f63fa0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0205a16:	4585                	li	a1,1
ffffffffc0205a18:	bf0d                	j	ffffffffc020594a <do_wait+0x108>
            return -E_INVAL;
ffffffffc0205a1a:	5575                	li	a0,-3
ffffffffc0205a1c:	bd65                	j	ffffffffc02058d4 <do_wait+0x92>
            struct proc_struct *proc = le2proc(le, hash_link);
ffffffffc0205a1e:	f2840413          	addi	s0,s0,-216
ffffffffc0205a22:	b5fd                	j	ffffffffc0205910 <do_wait+0xce>
ffffffffc0205a24:	e42a                	sd	a0,8(sp)
        intr_enable();
ffffffffc0205a26:	f49fa0ef          	jal	ra,ffffffffc020096e <intr_enable>
ffffffffc0205a2a:	6522                	ld	a0,8(sp)
ffffffffc0205a2c:	b565                	j	ffffffffc02058d4 <do_wait+0x92>
        panic("pa2page called with invalid pa");
ffffffffc0205a2e:	00001617          	auipc	a2,0x1
ffffffffc0205a32:	1c260613          	addi	a2,a2,450 # ffffffffc0206bf0 <commands+0x738>
ffffffffc0205a36:	06900593          	li	a1,105
ffffffffc0205a3a:	00001517          	auipc	a0,0x1
ffffffffc0205a3e:	1d650513          	addi	a0,a0,470 # ffffffffc0206c10 <commands+0x758>
ffffffffc0205a42:	a0dfa0ef          	jal	ra,ffffffffc020044e <__panic>
    return pa2page(PADDR(kva));
ffffffffc0205a46:	00001617          	auipc	a2,0x1
ffffffffc0205a4a:	1da60613          	addi	a2,a2,474 # ffffffffc0206c20 <commands+0x768>
ffffffffc0205a4e:	07700593          	li	a1,119
ffffffffc0205a52:	00001517          	auipc	a0,0x1
ffffffffc0205a56:	1be50513          	addi	a0,a0,446 # ffffffffc0206c10 <commands+0x758>
ffffffffc0205a5a:	9f5fa0ef          	jal	ra,ffffffffc020044e <__panic>
        panic("wait idleproc or initproc.\n");
ffffffffc0205a5e:	00002617          	auipc	a2,0x2
ffffffffc0205a62:	6ba60613          	addi	a2,a2,1722 # ffffffffc0208118 <default_pmm_manager+0xba0>
ffffffffc0205a66:	39800593          	li	a1,920
ffffffffc0205a6a:	00002517          	auipc	a0,0x2
ffffffffc0205a6e:	51e50513          	addi	a0,a0,1310 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc0205a72:	9ddfa0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205a76 <init_main>:

// init_main - 启动用户进程，并在其退出后完成启动阶段收尾。
static int
init_main(void *arg)
{
ffffffffc0205a76:	1141                	addi	sp,sp,-16
    int pid;
    if ((pid = kernel_thread(user_main, NULL, 0)) <= 0)
ffffffffc0205a78:	4601                	li	a2,0
ffffffffc0205a7a:	4581                	li	a1,0
ffffffffc0205a7c:	00000517          	auipc	a0,0x0
ffffffffc0205a80:	d5050513          	addi	a0,a0,-688 # ffffffffc02057cc <user_main>
{
ffffffffc0205a84:	e406                	sd	ra,8(sp)
    if ((pid = kernel_thread(user_main, NULL, 0)) <= 0)
ffffffffc0205a86:	c88ff0ef          	jal	ra,ffffffffc0204f0e <kernel_thread>
ffffffffc0205a8a:	00a04563          	bgtz	a0,ffffffffc0205a94 <init_main+0x1e>
ffffffffc0205a8e:	a03d                	j	ffffffffc0205abc <init_main+0x46>
        panic("create user_main failed.\n");
    }

    while (do_wait(0, NULL) == 0)
    {
        schedule();
ffffffffc0205a90:	1b2000ef          	jal	ra,ffffffffc0205c42 <schedule>
    while (do_wait(0, NULL) == 0)
ffffffffc0205a94:	4581                	li	a1,0
ffffffffc0205a96:	4501                	li	a0,0
ffffffffc0205a98:	dabff0ef          	jal	ra,ffffffffc0205842 <do_wait>
ffffffffc0205a9c:	d975                	beqz	a0,ffffffffc0205a90 <init_main+0x1a>
    }

    cprintf("all user-mode processes have quit.\n");
ffffffffc0205a9e:	00002517          	auipc	a0,0x2
ffffffffc0205aa2:	6ba50513          	addi	a0,a0,1722 # ffffffffc0208158 <default_pmm_manager+0xbe0>
ffffffffc0205aa6:	eeefa0ef          	jal	ra,ffffffffc0200194 <cprintf>
    // 输出初始化阶段的内存检查结果。
    cprintf("init check memory pass.\n");
ffffffffc0205aaa:	00002517          	auipc	a0,0x2
ffffffffc0205aae:	6d650513          	addi	a0,a0,1750 # ffffffffc0208180 <default_pmm_manager+0xc08>
ffffffffc0205ab2:	ee2fa0ef          	jal	ra,ffffffffc0200194 <cprintf>
    // initproc 需持续运行，以便接管并回收后续出现的孤儿进程。
    for (;;)
    {
        schedule();
ffffffffc0205ab6:	18c000ef          	jal	ra,ffffffffc0205c42 <schedule>
    for (;;)
ffffffffc0205aba:	bff5                	j	ffffffffc0205ab6 <init_main+0x40>
        panic("create user_main failed.\n");
ffffffffc0205abc:	00002617          	auipc	a2,0x2
ffffffffc0205ac0:	67c60613          	addi	a2,a2,1660 # ffffffffc0208138 <default_pmm_manager+0xbc0>
ffffffffc0205ac4:	3b200593          	li	a1,946
ffffffffc0205ac8:	00002517          	auipc	a0,0x2
ffffffffc0205acc:	4c050513          	addi	a0,a0,1216 # ffffffffc0207f88 <default_pmm_manager+0xa10>
ffffffffc0205ad0:	97ffa0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205ad4 <proc_run>:
    }
}

// 进程调度与切换（Lab4 遗留代码，在 Lab5 中继续使用）。
void proc_run(struct proc_struct *proc)
{
ffffffffc0205ad4:	7179                	addi	sp,sp,-48
ffffffffc0205ad6:	f026                	sd	s1,32(sp)
    if (proc == current)
ffffffffc0205ad8:	000b2497          	auipc	s1,0xb2
ffffffffc0205adc:	71048493          	addi	s1,s1,1808 # ffffffffc02b81e8 <current>
ffffffffc0205ae0:	6094                	ld	a3,0(s1)
{
ffffffffc0205ae2:	f406                	sd	ra,40(sp)
ffffffffc0205ae4:	ec4a                	sd	s2,24(sp)
    if (proc == current)
ffffffffc0205ae6:	02a68963          	beq	a3,a0,ffffffffc0205b18 <proc_run+0x44>
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205aea:	100027f3          	csrr	a5,sstatus
ffffffffc0205aee:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0205af0:	4901                	li	s2,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205af2:	ef95                	bnez	a5,ffffffffc0205b2e <proc_run+0x5a>

    struct proc_struct *prev = current;
    current = proc;

    uint64_t satp = ((uint64_t)SATP_MODE_SV39 << 60) |
                    (proc->pgdir >> RISCV_PGSHIFT);
ffffffffc0205af4:	755c                	ld	a5,168(a0)
    uint64_t satp = ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc0205af6:	577d                	li	a4,-1
ffffffffc0205af8:	177e                	slli	a4,a4,0x3f
                    (proc->pgdir >> RISCV_PGSHIFT);
ffffffffc0205afa:	83b1                	srli	a5,a5,0xc
    current = proc;
ffffffffc0205afc:	e088                	sd	a0,0(s1)
    uint64_t satp = ((uint64_t)SATP_MODE_SV39 << 60) |
ffffffffc0205afe:	8fd9                	or	a5,a5,a4
    write_csr(satp, satp);
ffffffffc0205b00:	18079073          	csrw	satp,a5
    asm volatile("sfence.vma");
ffffffffc0205b04:	12000073          	sfence.vma
    flush_tlb();
    switch_to(&prev->context, &proc->context);
ffffffffc0205b08:	03050593          	addi	a1,a0,48
ffffffffc0205b0c:	03068513          	addi	a0,a3,48
ffffffffc0205b10:	048000ef          	jal	ra,ffffffffc0205b58 <switch_to>
    if (flag)
ffffffffc0205b14:	00091763          	bnez	s2,ffffffffc0205b22 <proc_run+0x4e>

    local_intr_restore(intr_flag);
}
ffffffffc0205b18:	70a2                	ld	ra,40(sp)
ffffffffc0205b1a:	7482                	ld	s1,32(sp)
ffffffffc0205b1c:	6962                	ld	s2,24(sp)
ffffffffc0205b1e:	6145                	addi	sp,sp,48
ffffffffc0205b20:	8082                	ret
ffffffffc0205b22:	70a2                	ld	ra,40(sp)
ffffffffc0205b24:	7482                	ld	s1,32(sp)
ffffffffc0205b26:	6962                	ld	s2,24(sp)
ffffffffc0205b28:	6145                	addi	sp,sp,48
        intr_enable();
ffffffffc0205b2a:	e45fa06f          	j	ffffffffc020096e <intr_enable>
ffffffffc0205b2e:	e42a                	sd	a0,8(sp)
        intr_disable();
ffffffffc0205b30:	e45fa0ef          	jal	ra,ffffffffc0200974 <intr_disable>
    struct proc_struct *prev = current;
ffffffffc0205b34:	6094                	ld	a3,0(s1)
        return 1;
ffffffffc0205b36:	6522                	ld	a0,8(sp)
ffffffffc0205b38:	4905                	li	s2,1
ffffffffc0205b3a:	bf6d                	j	ffffffffc0205af4 <proc_run+0x20>

ffffffffc0205b3c <cpu_idle>:

void cpu_idle(void)
{
ffffffffc0205b3c:	1141                	addi	sp,sp,-16
ffffffffc0205b3e:	e022                	sd	s0,0(sp)
ffffffffc0205b40:	e406                	sd	ra,8(sp)
ffffffffc0205b42:	000b2417          	auipc	s0,0xb2
ffffffffc0205b46:	6a640413          	addi	s0,s0,1702 # ffffffffc02b81e8 <current>
    for (;;)
    {
        if (current->need_resched)
ffffffffc0205b4a:	6018                	ld	a4,0(s0)
ffffffffc0205b4c:	6f1c                	ld	a5,24(a4)
ffffffffc0205b4e:	dffd                	beqz	a5,ffffffffc0205b4c <cpu_idle+0x10>
        {
            schedule();
ffffffffc0205b50:	0f2000ef          	jal	ra,ffffffffc0205c42 <schedule>
ffffffffc0205b54:	bfdd                	j	ffffffffc0205b4a <cpu_idle+0xe>
	...

ffffffffc0205b58 <switch_to>:
    .text
    .align 2
    .globl switch_to
    .type switch_to, @function
switch_to:
    sd ra, 0(a0)
ffffffffc0205b58:	00153023          	sd	ra,0(a0)
    sd sp, 8(a0)
ffffffffc0205b5c:	00253423          	sd	sp,8(a0)
    sd s0, 16(a0)
ffffffffc0205b60:	e900                	sd	s0,16(a0)
    sd s1, 24(a0)
ffffffffc0205b62:	ed04                	sd	s1,24(a0)
    sd s2, 32(a0)
ffffffffc0205b64:	03253023          	sd	s2,32(a0)
    sd s3, 40(a0)
ffffffffc0205b68:	03353423          	sd	s3,40(a0)
    sd s4, 48(a0)
ffffffffc0205b6c:	03453823          	sd	s4,48(a0)
    sd s5, 56(a0)
ffffffffc0205b70:	03553c23          	sd	s5,56(a0)
    sd s6, 64(a0)
ffffffffc0205b74:	05653023          	sd	s6,64(a0)
    sd s7, 72(a0)
ffffffffc0205b78:	05753423          	sd	s7,72(a0)
    sd s8, 80(a0)
ffffffffc0205b7c:	05853823          	sd	s8,80(a0)
    sd s9, 88(a0)
ffffffffc0205b80:	05953c23          	sd	s9,88(a0)
    sd s10, 96(a0)
ffffffffc0205b84:	07a53023          	sd	s10,96(a0)
    sd s11, 104(a0)
ffffffffc0205b88:	07b53423          	sd	s11,104(a0)

    ld ra, 0(a1)
ffffffffc0205b8c:	0005b083          	ld	ra,0(a1) # 7ff00000 <_binary_obj___user_cowtest_out_size+0x7fef35f8>
    ld sp, 8(a1)
ffffffffc0205b90:	0085b103          	ld	sp,8(a1)
    ld s0, 16(a1)
ffffffffc0205b94:	6980                	ld	s0,16(a1)
    ld s1, 24(a1)
ffffffffc0205b96:	6d84                	ld	s1,24(a1)
    ld s2, 32(a1)
ffffffffc0205b98:	0205b903          	ld	s2,32(a1)
    ld s3, 40(a1)
ffffffffc0205b9c:	0285b983          	ld	s3,40(a1)
    ld s4, 48(a1)
ffffffffc0205ba0:	0305ba03          	ld	s4,48(a1)
    ld s5, 56(a1)
ffffffffc0205ba4:	0385ba83          	ld	s5,56(a1)
    ld s6, 64(a1)
ffffffffc0205ba8:	0405bb03          	ld	s6,64(a1)
    ld s7, 72(a1)
ffffffffc0205bac:	0485bb83          	ld	s7,72(a1)
    ld s8, 80(a1)
ffffffffc0205bb0:	0505bc03          	ld	s8,80(a1)
    ld s9, 88(a1)
ffffffffc0205bb4:	0585bc83          	ld	s9,88(a1)
    ld s10, 96(a1)
ffffffffc0205bb8:	0605bd03          	ld	s10,96(a1)
    ld s11, 104(a1)
ffffffffc0205bbc:	0685bd83          	ld	s11,104(a1)
    ret
ffffffffc0205bc0:	8082                	ret

ffffffffc0205bc2 <wakeup_proc>:
#include <sched.h>
#include <assert.h>

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205bc2:	4118                	lw	a4,0(a0)
{
ffffffffc0205bc4:	1101                	addi	sp,sp,-32
ffffffffc0205bc6:	ec06                	sd	ra,24(sp)
ffffffffc0205bc8:	e822                	sd	s0,16(sp)
ffffffffc0205bca:	e426                	sd	s1,8(sp)
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205bcc:	478d                	li	a5,3
ffffffffc0205bce:	04f70b63          	beq	a4,a5,ffffffffc0205c24 <wakeup_proc+0x62>
ffffffffc0205bd2:	842a                	mv	s0,a0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205bd4:	100027f3          	csrr	a5,sstatus
ffffffffc0205bd8:	8b89                	andi	a5,a5,2
    return 0;
ffffffffc0205bda:	4481                	li	s1,0
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205bdc:	ef9d                	bnez	a5,ffffffffc0205c1a <wakeup_proc+0x58>
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
ffffffffc0205bde:	4789                	li	a5,2
ffffffffc0205be0:	02f70163          	beq	a4,a5,ffffffffc0205c02 <wakeup_proc+0x40>
        {
            proc->state = PROC_RUNNABLE;
ffffffffc0205be4:	c01c                	sw	a5,0(s0)
            proc->wait_state = 0;
ffffffffc0205be6:	0e042623          	sw	zero,236(s0)
    if (flag)
ffffffffc0205bea:	e491                	bnez	s1,ffffffffc0205bf6 <wakeup_proc+0x34>
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}
ffffffffc0205bec:	60e2                	ld	ra,24(sp)
ffffffffc0205bee:	6442                	ld	s0,16(sp)
ffffffffc0205bf0:	64a2                	ld	s1,8(sp)
ffffffffc0205bf2:	6105                	addi	sp,sp,32
ffffffffc0205bf4:	8082                	ret
ffffffffc0205bf6:	6442                	ld	s0,16(sp)
ffffffffc0205bf8:	60e2                	ld	ra,24(sp)
ffffffffc0205bfa:	64a2                	ld	s1,8(sp)
ffffffffc0205bfc:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc0205bfe:	d71fa06f          	j	ffffffffc020096e <intr_enable>
            warn("wakeup runnable process.\n");
ffffffffc0205c02:	00002617          	auipc	a2,0x2
ffffffffc0205c06:	5d660613          	addi	a2,a2,1494 # ffffffffc02081d8 <default_pmm_manager+0xc60>
ffffffffc0205c0a:	45d1                	li	a1,20
ffffffffc0205c0c:	00002517          	auipc	a0,0x2
ffffffffc0205c10:	5b450513          	addi	a0,a0,1460 # ffffffffc02081c0 <default_pmm_manager+0xc48>
ffffffffc0205c14:	8a3fa0ef          	jal	ra,ffffffffc02004b6 <__warn>
ffffffffc0205c18:	bfc9                	j	ffffffffc0205bea <wakeup_proc+0x28>
        intr_disable();
ffffffffc0205c1a:	d5bfa0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        if (proc->state != PROC_RUNNABLE)
ffffffffc0205c1e:	4018                	lw	a4,0(s0)
        return 1;
ffffffffc0205c20:	4485                	li	s1,1
ffffffffc0205c22:	bf75                	j	ffffffffc0205bde <wakeup_proc+0x1c>
    assert(proc->state != PROC_ZOMBIE);
ffffffffc0205c24:	00002697          	auipc	a3,0x2
ffffffffc0205c28:	57c68693          	addi	a3,a3,1404 # ffffffffc02081a0 <default_pmm_manager+0xc28>
ffffffffc0205c2c:	00001617          	auipc	a2,0x1
ffffffffc0205c30:	06460613          	addi	a2,a2,100 # ffffffffc0206c90 <commands+0x7d8>
ffffffffc0205c34:	45a5                	li	a1,9
ffffffffc0205c36:	00002517          	auipc	a0,0x2
ffffffffc0205c3a:	58a50513          	addi	a0,a0,1418 # ffffffffc02081c0 <default_pmm_manager+0xc48>
ffffffffc0205c3e:	811fa0ef          	jal	ra,ffffffffc020044e <__panic>

ffffffffc0205c42 <schedule>:

//lab4 请补充你在lab4中的代码
void schedule(void)
{
ffffffffc0205c42:	1141                	addi	sp,sp,-16
ffffffffc0205c44:	e406                	sd	ra,8(sp)
ffffffffc0205c46:	e022                	sd	s0,0(sp)
    if (read_csr(sstatus) & SSTATUS_SIE)
ffffffffc0205c48:	100027f3          	csrr	a5,sstatus
ffffffffc0205c4c:	8b89                	andi	a5,a5,2
ffffffffc0205c4e:	4401                	li	s0,0
ffffffffc0205c50:	e7ad                	bnez	a5,ffffffffc0205cba <schedule+0x78>
    bool intr_flag;
    local_intr_save(intr_flag);

    struct proc_struct *prev = current;
ffffffffc0205c52:	000b2817          	auipc	a6,0xb2
ffffffffc0205c56:	59683803          	ld	a6,1430(a6) # ffffffffc02b81e8 <current>
    prev->need_resched = 0;
ffffffffc0205c5a:	00083c23          	sd	zero,24(a6)

    list_entry_t *head = &proc_list;
    // 从当前进程的下一个开始扫描；idleproc 不在 proc_list 中，从表头开始。
    list_entry_t *start = (prev == idleproc) ? head : &prev->list_link;
ffffffffc0205c5e:	000b2517          	auipc	a0,0xb2
ffffffffc0205c62:	59253503          	ld	a0,1426(a0) # ffffffffc02b81f0 <idleproc>
ffffffffc0205c66:	000b2697          	auipc	a3,0xb2
ffffffffc0205c6a:	50a68693          	addi	a3,a3,1290 # ffffffffc02b8170 <proc_list>
ffffffffc0205c6e:	01050463          	beq	a0,a6,ffffffffc0205c76 <schedule+0x34>
ffffffffc0205c72:	0c880693          	addi	a3,a6,200
    list_entry_t *le = start;
ffffffffc0205c76:	87b6                	mv	a5,a3
    struct proc_struct *next = idleproc;

    while ((le = list_next(le)) != start)
    {
        if (le == head)
ffffffffc0205c78:	000b2617          	auipc	a2,0xb2
ffffffffc0205c7c:	4f860613          	addi	a2,a2,1272 # ffffffffc02b8170 <proc_list>
        {
            continue;
        }
        struct proc_struct *proc = le2proc(le, list_link);
        if (proc->state == PROC_RUNNABLE)
ffffffffc0205c80:	4589                	li	a1,2
    return listelm->next;
ffffffffc0205c82:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != start)
ffffffffc0205c84:	00f68a63          	beq	a3,a5,ffffffffc0205c98 <schedule+0x56>
        if (le == head)
ffffffffc0205c88:	fec78de3          	beq	a5,a2,ffffffffc0205c82 <schedule+0x40>
        if (proc->state == PROC_RUNNABLE)
ffffffffc0205c8c:	f387a703          	lw	a4,-200(a5)
ffffffffc0205c90:	feb719e3          	bne	a4,a1,ffffffffc0205c82 <schedule+0x40>
        struct proc_struct *proc = le2proc(le, list_link);
ffffffffc0205c94:	f3878513          	addi	a0,a5,-200
            next = proc;
            break;
        }
    }

    next->runs++;
ffffffffc0205c98:	451c                	lw	a5,8(a0)
ffffffffc0205c9a:	2785                	addiw	a5,a5,1
ffffffffc0205c9c:	c51c                	sw	a5,8(a0)
    if (next != prev)
ffffffffc0205c9e:	01050463          	beq	a0,a6,ffffffffc0205ca6 <schedule+0x64>
    {
        proc_run(next);
ffffffffc0205ca2:	e33ff0ef          	jal	ra,ffffffffc0205ad4 <proc_run>
    if (flag)
ffffffffc0205ca6:	e409                	bnez	s0,ffffffffc0205cb0 <schedule+0x6e>
    }

    local_intr_restore(intr_flag);
}
ffffffffc0205ca8:	60a2                	ld	ra,8(sp)
ffffffffc0205caa:	6402                	ld	s0,0(sp)
ffffffffc0205cac:	0141                	addi	sp,sp,16
ffffffffc0205cae:	8082                	ret
ffffffffc0205cb0:	6402                	ld	s0,0(sp)
ffffffffc0205cb2:	60a2                	ld	ra,8(sp)
ffffffffc0205cb4:	0141                	addi	sp,sp,16
        intr_enable();
ffffffffc0205cb6:	cb9fa06f          	j	ffffffffc020096e <intr_enable>
        intr_disable();
ffffffffc0205cba:	cbbfa0ef          	jal	ra,ffffffffc0200974 <intr_disable>
        return 1;
ffffffffc0205cbe:	4405                	li	s0,1
ffffffffc0205cc0:	bf49                	j	ffffffffc0205c52 <schedule+0x10>

ffffffffc0205cc2 <sys_getpid>:
    return do_kill(pid);
}

static int sys_getpid(uint64_t arg[])
{
    return current->pid;
ffffffffc0205cc2:	000b2797          	auipc	a5,0xb2
ffffffffc0205cc6:	5267b783          	ld	a5,1318(a5) # ffffffffc02b81e8 <current>
}
ffffffffc0205cca:	43c8                	lw	a0,4(a5)
ffffffffc0205ccc:	8082                	ret

ffffffffc0205cce <sys_pgdir>:
    cputchar(c);
    return 0;
}

static int sys_pgdir(uint64_t arg[])
{
ffffffffc0205cce:	1141                	addi	sp,sp,-16
ffffffffc0205cd0:	e406                	sd	ra,8(sp)
    print_pgdir();
ffffffffc0205cd2:	892fe0ef          	jal	ra,ffffffffc0203d64 <print_pgdir>
    return 0;
}
ffffffffc0205cd6:	60a2                	ld	ra,8(sp)
ffffffffc0205cd8:	4501                	li	a0,0
ffffffffc0205cda:	0141                	addi	sp,sp,16
ffffffffc0205cdc:	8082                	ret

ffffffffc0205cde <sys_putc>:
    cputchar(c);
ffffffffc0205cde:	4108                	lw	a0,0(a0)
{
ffffffffc0205ce0:	1141                	addi	sp,sp,-16
ffffffffc0205ce2:	e406                	sd	ra,8(sp)
    cputchar(c);
ffffffffc0205ce4:	ce6fa0ef          	jal	ra,ffffffffc02001ca <cputchar>
}
ffffffffc0205ce8:	60a2                	ld	ra,8(sp)
ffffffffc0205cea:	4501                	li	a0,0
ffffffffc0205cec:	0141                	addi	sp,sp,16
ffffffffc0205cee:	8082                	ret

ffffffffc0205cf0 <sys_kill>:
    return do_kill(pid);
ffffffffc0205cf0:	4108                	lw	a0,0(a0)
ffffffffc0205cf2:	d42ff06f          	j	ffffffffc0205234 <do_kill>

ffffffffc0205cf6 <sys_yield>:
    return do_yield();
ffffffffc0205cf6:	d2eff06f          	j	ffffffffc0205224 <do_yield>

ffffffffc0205cfa <sys_exec>:
    return do_execve(name, len, binary, size);
ffffffffc0205cfa:	6d14                	ld	a3,24(a0)
ffffffffc0205cfc:	6910                	ld	a2,16(a0)
ffffffffc0205cfe:	650c                	ld	a1,8(a0)
ffffffffc0205d00:	6108                	ld	a0,0(a0)
ffffffffc0205d02:	df4ff06f          	j	ffffffffc02052f6 <do_execve>

ffffffffc0205d06 <sys_wait>:
    return do_wait(pid, store);
ffffffffc0205d06:	650c                	ld	a1,8(a0)
ffffffffc0205d08:	4108                	lw	a0,0(a0)
ffffffffc0205d0a:	b39ff06f          	j	ffffffffc0205842 <do_wait>

ffffffffc0205d0e <sys_fork>:
    struct trapframe *tf = current->tf;
ffffffffc0205d0e:	000b2797          	auipc	a5,0xb2
ffffffffc0205d12:	4da7b783          	ld	a5,1242(a5) # ffffffffc02b81e8 <current>
ffffffffc0205d16:	73d0                	ld	a2,160(a5)
    return do_fork(0, stack, tf);
ffffffffc0205d18:	4501                	li	a0,0
ffffffffc0205d1a:	6a0c                	ld	a1,16(a2)
ffffffffc0205d1c:	dbdfe06f          	j	ffffffffc0204ad8 <do_fork>

ffffffffc0205d20 <sys_exit>:
    return do_exit(error_code);
ffffffffc0205d20:	4108                	lw	a0,0(a0)
ffffffffc0205d22:	ba4ff06f          	j	ffffffffc02050c6 <do_exit>

ffffffffc0205d26 <syscall>:

// syscall - 从当前进程的 trapframe 取出系统调用号和参数并分发。
void syscall(void)
{
ffffffffc0205d26:	7139                	addi	sp,sp,-64
    struct trapframe *tf = current->tf;
ffffffffc0205d28:	000b2797          	auipc	a5,0xb2
ffffffffc0205d2c:	4c07b783          	ld	a5,1216(a5) # ffffffffc02b81e8 <current>
{
ffffffffc0205d30:	f822                	sd	s0,48(sp)
    struct trapframe *tf = current->tf;
ffffffffc0205d32:	73c0                	ld	s0,160(a5)
{
ffffffffc0205d34:	fc06                	sd	ra,56(sp)
    uint64_t arg[5];
    int num = tf->gpr.a0;

    if (num >= 0 && num < NUM_SYSCALLS && syscalls[num] != NULL)
ffffffffc0205d36:	477d                	li	a4,31
ffffffffc0205d38:	483c                	lw	a5,80(s0)
ffffffffc0205d3a:	02f76b63          	bltu	a4,a5,ffffffffc0205d70 <syscall+0x4a>
ffffffffc0205d3e:	078e                	slli	a5,a5,0x3
ffffffffc0205d40:	00002717          	auipc	a4,0x2
ffffffffc0205d44:	4b870713          	addi	a4,a4,1208 # ffffffffc02081f8 <syscalls>
ffffffffc0205d48:	97ba                	add	a5,a5,a4
ffffffffc0205d4a:	639c                	ld	a5,0(a5)
ffffffffc0205d4c:	c395                	beqz	a5,ffffffffc0205d70 <syscall+0x4a>
    {
        arg[0] = tf->gpr.a1;
ffffffffc0205d4e:	6c28                	ld	a0,88(s0)
        arg[1] = tf->gpr.a2;
ffffffffc0205d50:	702c                	ld	a1,96(s0)
        arg[2] = tf->gpr.a3;
ffffffffc0205d52:	7430                	ld	a2,104(s0)
        arg[3] = tf->gpr.a4;
ffffffffc0205d54:	7834                	ld	a3,112(s0)
        arg[4] = tf->gpr.a5;
ffffffffc0205d56:	7c38                	ld	a4,120(s0)
        arg[0] = tf->gpr.a1;
ffffffffc0205d58:	e42a                	sd	a0,8(sp)
        arg[1] = tf->gpr.a2;
ffffffffc0205d5a:	e82e                	sd	a1,16(sp)
        arg[2] = tf->gpr.a3;
ffffffffc0205d5c:	ec32                	sd	a2,24(sp)
        arg[3] = tf->gpr.a4;
ffffffffc0205d5e:	f036                	sd	a3,32(sp)
        arg[4] = tf->gpr.a5;
ffffffffc0205d60:	f43a                	sd	a4,40(sp)
        // 返回值写回 a0，异常返回后用户程序从 a0 读取结果。
        tf->gpr.a0 = syscalls[num](arg);
ffffffffc0205d62:	0028                	addi	a0,sp,8
ffffffffc0205d64:	9782                	jalr	a5
        return;
    }
    // 非法或未实现的系统调用号统一返回 -E_INVAL。
    tf->gpr.a0 = -E_INVAL;
}
ffffffffc0205d66:	70e2                	ld	ra,56(sp)
        tf->gpr.a0 = syscalls[num](arg);
ffffffffc0205d68:	e828                	sd	a0,80(s0)
}
ffffffffc0205d6a:	7442                	ld	s0,48(sp)
ffffffffc0205d6c:	6121                	addi	sp,sp,64
ffffffffc0205d6e:	8082                	ret
    tf->gpr.a0 = -E_INVAL;
ffffffffc0205d70:	57f5                	li	a5,-3
}
ffffffffc0205d72:	70e2                	ld	ra,56(sp)
    tf->gpr.a0 = -E_INVAL;
ffffffffc0205d74:	e83c                	sd	a5,80(s0)
}
ffffffffc0205d76:	7442                	ld	s0,48(sp)
ffffffffc0205d78:	6121                	addi	sp,sp,64
ffffffffc0205d7a:	8082                	ret

ffffffffc0205d7c <hash32>:
 *
 * High bits are more random, so we use them.
 * */
uint32_t
hash32(uint32_t val, unsigned int bits) {
    uint32_t hash = val * GOLDEN_RATIO_PRIME_32;
ffffffffc0205d7c:	9e3707b7          	lui	a5,0x9e370
ffffffffc0205d80:	2785                	addiw	a5,a5,1
ffffffffc0205d82:	02a7853b          	mulw	a0,a5,a0
    return (hash >> (32 - bits));
ffffffffc0205d86:	02000793          	li	a5,32
ffffffffc0205d8a:	9f8d                	subw	a5,a5,a1
}
ffffffffc0205d8c:	00f5553b          	srlw	a0,a0,a5
ffffffffc0205d90:	8082                	ret

ffffffffc0205d92 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc0205d92:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205d96:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc0205d98:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205d9c:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc0205d9e:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0205da2:	f022                	sd	s0,32(sp)
ffffffffc0205da4:	ec26                	sd	s1,24(sp)
ffffffffc0205da6:	e84a                	sd	s2,16(sp)
ffffffffc0205da8:	f406                	sd	ra,40(sp)
ffffffffc0205daa:	e44e                	sd	s3,8(sp)
ffffffffc0205dac:	84aa                	mv	s1,a0
ffffffffc0205dae:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc0205db0:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc0205db4:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc0205db6:	03067e63          	bgeu	a2,a6,ffffffffc0205df2 <printnum+0x60>
ffffffffc0205dba:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc0205dbc:	00805763          	blez	s0,ffffffffc0205dca <printnum+0x38>
ffffffffc0205dc0:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc0205dc2:	85ca                	mv	a1,s2
ffffffffc0205dc4:	854e                	mv	a0,s3
ffffffffc0205dc6:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc0205dc8:	fc65                	bnez	s0,ffffffffc0205dc0 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205dca:	1a02                	slli	s4,s4,0x20
ffffffffc0205dcc:	00002797          	auipc	a5,0x2
ffffffffc0205dd0:	52c78793          	addi	a5,a5,1324 # ffffffffc02082f8 <syscalls+0x100>
ffffffffc0205dd4:	020a5a13          	srli	s4,s4,0x20
ffffffffc0205dd8:	9a3e                	add	s4,s4,a5
    // Crashes if num >= base. No idea what going on here
    // Here is a quick fix
    // update: Stack grows downward and destory the SBI
    // sbi_console_putchar("0123456789abcdef"[mod]);
    // (*(int *)putdat)++;
}
ffffffffc0205dda:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205ddc:	000a4503          	lbu	a0,0(s4) # 2000 <_binary_obj___user_faultread_out_size-0x7bb8>
}
ffffffffc0205de0:	70a2                	ld	ra,40(sp)
ffffffffc0205de2:	69a2                	ld	s3,8(sp)
ffffffffc0205de4:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205de6:	85ca                	mv	a1,s2
ffffffffc0205de8:	87a6                	mv	a5,s1
}
ffffffffc0205dea:	6942                	ld	s2,16(sp)
ffffffffc0205dec:	64e2                	ld	s1,24(sp)
ffffffffc0205dee:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0205df0:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc0205df2:	03065633          	divu	a2,a2,a6
ffffffffc0205df6:	8722                	mv	a4,s0
ffffffffc0205df8:	f9bff0ef          	jal	ra,ffffffffc0205d92 <printnum>
ffffffffc0205dfc:	b7f9                	j	ffffffffc0205dca <printnum+0x38>

ffffffffc0205dfe <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc0205dfe:	7119                	addi	sp,sp,-128
ffffffffc0205e00:	f4a6                	sd	s1,104(sp)
ffffffffc0205e02:	f0ca                	sd	s2,96(sp)
ffffffffc0205e04:	ecce                	sd	s3,88(sp)
ffffffffc0205e06:	e8d2                	sd	s4,80(sp)
ffffffffc0205e08:	e4d6                	sd	s5,72(sp)
ffffffffc0205e0a:	e0da                	sd	s6,64(sp)
ffffffffc0205e0c:	fc5e                	sd	s7,56(sp)
ffffffffc0205e0e:	f06a                	sd	s10,32(sp)
ffffffffc0205e10:	fc86                	sd	ra,120(sp)
ffffffffc0205e12:	f8a2                	sd	s0,112(sp)
ffffffffc0205e14:	f862                	sd	s8,48(sp)
ffffffffc0205e16:	f466                	sd	s9,40(sp)
ffffffffc0205e18:	ec6e                	sd	s11,24(sp)
ffffffffc0205e1a:	892a                	mv	s2,a0
ffffffffc0205e1c:	84ae                	mv	s1,a1
ffffffffc0205e1e:	8d32                	mv	s10,a2
ffffffffc0205e20:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205e22:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
ffffffffc0205e26:	5b7d                	li	s6,-1
ffffffffc0205e28:	00002a97          	auipc	s5,0x2
ffffffffc0205e2c:	4fca8a93          	addi	s5,s5,1276 # ffffffffc0208324 <syscalls+0x12c>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0205e30:	00002b97          	auipc	s7,0x2
ffffffffc0205e34:	710b8b93          	addi	s7,s7,1808 # ffffffffc0208540 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205e38:	000d4503          	lbu	a0,0(s10) # 7ff00000 <_binary_obj___user_cowtest_out_size+0x7fef35f8>
ffffffffc0205e3c:	001d0413          	addi	s0,s10,1
ffffffffc0205e40:	01350a63          	beq	a0,s3,ffffffffc0205e54 <vprintfmt+0x56>
            if (ch == '\0') {
ffffffffc0205e44:	c121                	beqz	a0,ffffffffc0205e84 <vprintfmt+0x86>
            putch(ch, putdat);
ffffffffc0205e46:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205e48:	0405                	addi	s0,s0,1
            putch(ch, putdat);
ffffffffc0205e4a:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0205e4c:	fff44503          	lbu	a0,-1(s0)
ffffffffc0205e50:	ff351ae3          	bne	a0,s3,ffffffffc0205e44 <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205e54:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
ffffffffc0205e58:	02000793          	li	a5,32
        lflag = altflag = 0;
ffffffffc0205e5c:	4c81                	li	s9,0
ffffffffc0205e5e:	4881                	li	a7,0
        width = precision = -1;
ffffffffc0205e60:	5c7d                	li	s8,-1
ffffffffc0205e62:	5dfd                	li	s11,-1
ffffffffc0205e64:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
ffffffffc0205e68:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205e6a:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205e6e:	0ff5f593          	zext.b	a1,a1
ffffffffc0205e72:	00140d13          	addi	s10,s0,1
ffffffffc0205e76:	04b56263          	bltu	a0,a1,ffffffffc0205eba <vprintfmt+0xbc>
ffffffffc0205e7a:	058a                	slli	a1,a1,0x2
ffffffffc0205e7c:	95d6                	add	a1,a1,s5
ffffffffc0205e7e:	4194                	lw	a3,0(a1)
ffffffffc0205e80:	96d6                	add	a3,a3,s5
ffffffffc0205e82:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc0205e84:	70e6                	ld	ra,120(sp)
ffffffffc0205e86:	7446                	ld	s0,112(sp)
ffffffffc0205e88:	74a6                	ld	s1,104(sp)
ffffffffc0205e8a:	7906                	ld	s2,96(sp)
ffffffffc0205e8c:	69e6                	ld	s3,88(sp)
ffffffffc0205e8e:	6a46                	ld	s4,80(sp)
ffffffffc0205e90:	6aa6                	ld	s5,72(sp)
ffffffffc0205e92:	6b06                	ld	s6,64(sp)
ffffffffc0205e94:	7be2                	ld	s7,56(sp)
ffffffffc0205e96:	7c42                	ld	s8,48(sp)
ffffffffc0205e98:	7ca2                	ld	s9,40(sp)
ffffffffc0205e9a:	7d02                	ld	s10,32(sp)
ffffffffc0205e9c:	6de2                	ld	s11,24(sp)
ffffffffc0205e9e:	6109                	addi	sp,sp,128
ffffffffc0205ea0:	8082                	ret
            padc = '0';
ffffffffc0205ea2:	87b2                	mv	a5,a2
            goto reswitch;
ffffffffc0205ea4:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205ea8:	846a                	mv	s0,s10
ffffffffc0205eaa:	00140d13          	addi	s10,s0,1
ffffffffc0205eae:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0205eb2:	0ff5f593          	zext.b	a1,a1
ffffffffc0205eb6:	fcb572e3          	bgeu	a0,a1,ffffffffc0205e7a <vprintfmt+0x7c>
            putch('%', putdat);
ffffffffc0205eba:	85a6                	mv	a1,s1
ffffffffc0205ebc:	02500513          	li	a0,37
ffffffffc0205ec0:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc0205ec2:	fff44783          	lbu	a5,-1(s0)
ffffffffc0205ec6:	8d22                	mv	s10,s0
ffffffffc0205ec8:	f73788e3          	beq	a5,s3,ffffffffc0205e38 <vprintfmt+0x3a>
ffffffffc0205ecc:	ffed4783          	lbu	a5,-2(s10)
ffffffffc0205ed0:	1d7d                	addi	s10,s10,-1
ffffffffc0205ed2:	ff379de3          	bne	a5,s3,ffffffffc0205ecc <vprintfmt+0xce>
ffffffffc0205ed6:	b78d                	j	ffffffffc0205e38 <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
ffffffffc0205ed8:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
ffffffffc0205edc:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205ee0:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
ffffffffc0205ee2:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
ffffffffc0205ee6:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0205eea:	02d86463          	bltu	a6,a3,ffffffffc0205f12 <vprintfmt+0x114>
                ch = *fmt;
ffffffffc0205eee:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc0205ef2:	002c169b          	slliw	a3,s8,0x2
ffffffffc0205ef6:	0186873b          	addw	a4,a3,s8
ffffffffc0205efa:	0017171b          	slliw	a4,a4,0x1
ffffffffc0205efe:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
ffffffffc0205f00:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc0205f04:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc0205f06:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
ffffffffc0205f0a:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0205f0e:	fed870e3          	bgeu	a6,a3,ffffffffc0205eee <vprintfmt+0xf0>
            if (width < 0)
ffffffffc0205f12:	f40ddce3          	bgez	s11,ffffffffc0205e6a <vprintfmt+0x6c>
                width = precision, precision = -1;
ffffffffc0205f16:	8de2                	mv	s11,s8
ffffffffc0205f18:	5c7d                	li	s8,-1
ffffffffc0205f1a:	bf81                	j	ffffffffc0205e6a <vprintfmt+0x6c>
            if (width < 0)
ffffffffc0205f1c:	fffdc693          	not	a3,s11
ffffffffc0205f20:	96fd                	srai	a3,a3,0x3f
ffffffffc0205f22:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205f26:	00144603          	lbu	a2,1(s0)
ffffffffc0205f2a:	2d81                	sext.w	s11,s11
ffffffffc0205f2c:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205f2e:	bf35                	j	ffffffffc0205e6a <vprintfmt+0x6c>
            precision = va_arg(ap, int);
ffffffffc0205f30:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205f34:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
ffffffffc0205f38:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205f3a:	846a                	mv	s0,s10
            goto process_precision;
ffffffffc0205f3c:	bfd9                	j	ffffffffc0205f12 <vprintfmt+0x114>
    if (lflag >= 2) {
ffffffffc0205f3e:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205f40:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205f44:	01174463          	blt	a4,a7,ffffffffc0205f4c <vprintfmt+0x14e>
    else if (lflag) {
ffffffffc0205f48:	1a088e63          	beqz	a7,ffffffffc0206104 <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
ffffffffc0205f4c:	000a3603          	ld	a2,0(s4)
ffffffffc0205f50:	46c1                	li	a3,16
ffffffffc0205f52:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
ffffffffc0205f54:	2781                	sext.w	a5,a5
ffffffffc0205f56:	876e                	mv	a4,s11
ffffffffc0205f58:	85a6                	mv	a1,s1
ffffffffc0205f5a:	854a                	mv	a0,s2
ffffffffc0205f5c:	e37ff0ef          	jal	ra,ffffffffc0205d92 <printnum>
            break;
ffffffffc0205f60:	bde1                	j	ffffffffc0205e38 <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
ffffffffc0205f62:	000a2503          	lw	a0,0(s4)
ffffffffc0205f66:	85a6                	mv	a1,s1
ffffffffc0205f68:	0a21                	addi	s4,s4,8
ffffffffc0205f6a:	9902                	jalr	s2
            break;
ffffffffc0205f6c:	b5f1                	j	ffffffffc0205e38 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0205f6e:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205f70:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205f74:	01174463          	blt	a4,a7,ffffffffc0205f7c <vprintfmt+0x17e>
    else if (lflag) {
ffffffffc0205f78:	18088163          	beqz	a7,ffffffffc02060fa <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
ffffffffc0205f7c:	000a3603          	ld	a2,0(s4)
ffffffffc0205f80:	46a9                	li	a3,10
ffffffffc0205f82:	8a2e                	mv	s4,a1
ffffffffc0205f84:	bfc1                	j	ffffffffc0205f54 <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205f86:	00144603          	lbu	a2,1(s0)
            altflag = 1;
ffffffffc0205f8a:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205f8c:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205f8e:	bdf1                	j	ffffffffc0205e6a <vprintfmt+0x6c>
            putch(ch, putdat);
ffffffffc0205f90:	85a6                	mv	a1,s1
ffffffffc0205f92:	02500513          	li	a0,37
ffffffffc0205f96:	9902                	jalr	s2
            break;
ffffffffc0205f98:	b545                	j	ffffffffc0205e38 <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205f9a:	00144603          	lbu	a2,1(s0)
            lflag ++;
ffffffffc0205f9e:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0205fa0:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0205fa2:	b5e1                	j	ffffffffc0205e6a <vprintfmt+0x6c>
    if (lflag >= 2) {
ffffffffc0205fa4:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0205fa6:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0205faa:	01174463          	blt	a4,a7,ffffffffc0205fb2 <vprintfmt+0x1b4>
    else if (lflag) {
ffffffffc0205fae:	14088163          	beqz	a7,ffffffffc02060f0 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
ffffffffc0205fb2:	000a3603          	ld	a2,0(s4)
ffffffffc0205fb6:	46a1                	li	a3,8
ffffffffc0205fb8:	8a2e                	mv	s4,a1
ffffffffc0205fba:	bf69                	j	ffffffffc0205f54 <vprintfmt+0x156>
            putch('0', putdat);
ffffffffc0205fbc:	03000513          	li	a0,48
ffffffffc0205fc0:	85a6                	mv	a1,s1
ffffffffc0205fc2:	e03e                	sd	a5,0(sp)
ffffffffc0205fc4:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc0205fc6:	85a6                	mv	a1,s1
ffffffffc0205fc8:	07800513          	li	a0,120
ffffffffc0205fcc:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0205fce:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc0205fd0:	6782                	ld	a5,0(sp)
ffffffffc0205fd2:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0205fd4:	ff8a3603          	ld	a2,-8(s4)
            goto number;
ffffffffc0205fd8:	bfb5                	j	ffffffffc0205f54 <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0205fda:	000a3403          	ld	s0,0(s4)
ffffffffc0205fde:	008a0713          	addi	a4,s4,8
ffffffffc0205fe2:	e03a                	sd	a4,0(sp)
ffffffffc0205fe4:	14040263          	beqz	s0,ffffffffc0206128 <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
ffffffffc0205fe8:	0fb05763          	blez	s11,ffffffffc02060d6 <vprintfmt+0x2d8>
ffffffffc0205fec:	02d00693          	li	a3,45
ffffffffc0205ff0:	0cd79163          	bne	a5,a3,ffffffffc02060b2 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0205ff4:	00044783          	lbu	a5,0(s0)
ffffffffc0205ff8:	0007851b          	sext.w	a0,a5
ffffffffc0205ffc:	cf85                	beqz	a5,ffffffffc0206034 <vprintfmt+0x236>
ffffffffc0205ffe:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0206002:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0206006:	000c4563          	bltz	s8,ffffffffc0206010 <vprintfmt+0x212>
ffffffffc020600a:	3c7d                	addiw	s8,s8,-1
ffffffffc020600c:	036c0263          	beq	s8,s6,ffffffffc0206030 <vprintfmt+0x232>
                    putch('?', putdat);
ffffffffc0206010:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0206012:	0e0c8e63          	beqz	s9,ffffffffc020610e <vprintfmt+0x310>
ffffffffc0206016:	3781                	addiw	a5,a5,-32
ffffffffc0206018:	0ef47b63          	bgeu	s0,a5,ffffffffc020610e <vprintfmt+0x310>
                    putch('?', putdat);
ffffffffc020601c:	03f00513          	li	a0,63
ffffffffc0206020:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0206022:	000a4783          	lbu	a5,0(s4)
ffffffffc0206026:	3dfd                	addiw	s11,s11,-1
ffffffffc0206028:	0a05                	addi	s4,s4,1
ffffffffc020602a:	0007851b          	sext.w	a0,a5
ffffffffc020602e:	ffe1                	bnez	a5,ffffffffc0206006 <vprintfmt+0x208>
            for (; width > 0; width --) {
ffffffffc0206030:	01b05963          	blez	s11,ffffffffc0206042 <vprintfmt+0x244>
ffffffffc0206034:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
ffffffffc0206036:	85a6                	mv	a1,s1
ffffffffc0206038:	02000513          	li	a0,32
ffffffffc020603c:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc020603e:	fe0d9be3          	bnez	s11,ffffffffc0206034 <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0206042:	6a02                	ld	s4,0(sp)
ffffffffc0206044:	bbd5                	j	ffffffffc0205e38 <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0206046:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0206048:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
ffffffffc020604c:	01174463          	blt	a4,a7,ffffffffc0206054 <vprintfmt+0x256>
    else if (lflag) {
ffffffffc0206050:	08088d63          	beqz	a7,ffffffffc02060ea <vprintfmt+0x2ec>
        return va_arg(*ap, long);
ffffffffc0206054:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc0206058:	0a044d63          	bltz	s0,ffffffffc0206112 <vprintfmt+0x314>
            num = getint(&ap, lflag);
ffffffffc020605c:	8622                	mv	a2,s0
ffffffffc020605e:	8a66                	mv	s4,s9
ffffffffc0206060:	46a9                	li	a3,10
ffffffffc0206062:	bdcd                	j	ffffffffc0205f54 <vprintfmt+0x156>
            err = va_arg(ap, int);
ffffffffc0206064:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0206068:	4761                	li	a4,24
            err = va_arg(ap, int);
ffffffffc020606a:	0a21                	addi	s4,s4,8
            if (err < 0) {
ffffffffc020606c:	41f7d69b          	sraiw	a3,a5,0x1f
ffffffffc0206070:	8fb5                	xor	a5,a5,a3
ffffffffc0206072:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0206076:	02d74163          	blt	a4,a3,ffffffffc0206098 <vprintfmt+0x29a>
ffffffffc020607a:	00369793          	slli	a5,a3,0x3
ffffffffc020607e:	97de                	add	a5,a5,s7
ffffffffc0206080:	639c                	ld	a5,0(a5)
ffffffffc0206082:	cb99                	beqz	a5,ffffffffc0206098 <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
ffffffffc0206084:	86be                	mv	a3,a5
ffffffffc0206086:	00000617          	auipc	a2,0x0
ffffffffc020608a:	1f260613          	addi	a2,a2,498 # ffffffffc0206278 <etext+0x2c>
ffffffffc020608e:	85a6                	mv	a1,s1
ffffffffc0206090:	854a                	mv	a0,s2
ffffffffc0206092:	0ce000ef          	jal	ra,ffffffffc0206160 <printfmt>
ffffffffc0206096:	b34d                	j	ffffffffc0205e38 <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
ffffffffc0206098:	00002617          	auipc	a2,0x2
ffffffffc020609c:	28060613          	addi	a2,a2,640 # ffffffffc0208318 <syscalls+0x120>
ffffffffc02060a0:	85a6                	mv	a1,s1
ffffffffc02060a2:	854a                	mv	a0,s2
ffffffffc02060a4:	0bc000ef          	jal	ra,ffffffffc0206160 <printfmt>
ffffffffc02060a8:	bb41                	j	ffffffffc0205e38 <vprintfmt+0x3a>
                p = "(null)";
ffffffffc02060aa:	00002417          	auipc	s0,0x2
ffffffffc02060ae:	26640413          	addi	s0,s0,614 # ffffffffc0208310 <syscalls+0x118>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02060b2:	85e2                	mv	a1,s8
ffffffffc02060b4:	8522                	mv	a0,s0
ffffffffc02060b6:	e43e                	sd	a5,8(sp)
ffffffffc02060b8:	0e2000ef          	jal	ra,ffffffffc020619a <strnlen>
ffffffffc02060bc:	40ad8dbb          	subw	s11,s11,a0
ffffffffc02060c0:	01b05b63          	blez	s11,ffffffffc02060d6 <vprintfmt+0x2d8>
                    putch(padc, putdat);
ffffffffc02060c4:	67a2                	ld	a5,8(sp)
ffffffffc02060c6:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02060ca:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
ffffffffc02060cc:	85a6                	mv	a1,s1
ffffffffc02060ce:	8552                	mv	a0,s4
ffffffffc02060d0:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc02060d2:	fe0d9ce3          	bnez	s11,ffffffffc02060ca <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc02060d6:	00044783          	lbu	a5,0(s0)
ffffffffc02060da:	00140a13          	addi	s4,s0,1
ffffffffc02060de:	0007851b          	sext.w	a0,a5
ffffffffc02060e2:	d3a5                	beqz	a5,ffffffffc0206042 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc02060e4:	05e00413          	li	s0,94
ffffffffc02060e8:	bf39                	j	ffffffffc0206006 <vprintfmt+0x208>
        return va_arg(*ap, int);
ffffffffc02060ea:	000a2403          	lw	s0,0(s4)
ffffffffc02060ee:	b7ad                	j	ffffffffc0206058 <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
ffffffffc02060f0:	000a6603          	lwu	a2,0(s4)
ffffffffc02060f4:	46a1                	li	a3,8
ffffffffc02060f6:	8a2e                	mv	s4,a1
ffffffffc02060f8:	bdb1                	j	ffffffffc0205f54 <vprintfmt+0x156>
ffffffffc02060fa:	000a6603          	lwu	a2,0(s4)
ffffffffc02060fe:	46a9                	li	a3,10
ffffffffc0206100:	8a2e                	mv	s4,a1
ffffffffc0206102:	bd89                	j	ffffffffc0205f54 <vprintfmt+0x156>
ffffffffc0206104:	000a6603          	lwu	a2,0(s4)
ffffffffc0206108:	46c1                	li	a3,16
ffffffffc020610a:	8a2e                	mv	s4,a1
ffffffffc020610c:	b5a1                	j	ffffffffc0205f54 <vprintfmt+0x156>
                    putch(ch, putdat);
ffffffffc020610e:	9902                	jalr	s2
ffffffffc0206110:	bf09                	j	ffffffffc0206022 <vprintfmt+0x224>
                putch('-', putdat);
ffffffffc0206112:	85a6                	mv	a1,s1
ffffffffc0206114:	02d00513          	li	a0,45
ffffffffc0206118:	e03e                	sd	a5,0(sp)
ffffffffc020611a:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc020611c:	6782                	ld	a5,0(sp)
ffffffffc020611e:	8a66                	mv	s4,s9
ffffffffc0206120:	40800633          	neg	a2,s0
ffffffffc0206124:	46a9                	li	a3,10
ffffffffc0206126:	b53d                	j	ffffffffc0205f54 <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
ffffffffc0206128:	03b05163          	blez	s11,ffffffffc020614a <vprintfmt+0x34c>
ffffffffc020612c:	02d00693          	li	a3,45
ffffffffc0206130:	f6d79de3          	bne	a5,a3,ffffffffc02060aa <vprintfmt+0x2ac>
                p = "(null)";
ffffffffc0206134:	00002417          	auipc	s0,0x2
ffffffffc0206138:	1dc40413          	addi	s0,s0,476 # ffffffffc0208310 <syscalls+0x118>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc020613c:	02800793          	li	a5,40
ffffffffc0206140:	02800513          	li	a0,40
ffffffffc0206144:	00140a13          	addi	s4,s0,1
ffffffffc0206148:	bd6d                	j	ffffffffc0206002 <vprintfmt+0x204>
ffffffffc020614a:	00002a17          	auipc	s4,0x2
ffffffffc020614e:	1c7a0a13          	addi	s4,s4,455 # ffffffffc0208311 <syscalls+0x119>
ffffffffc0206152:	02800513          	li	a0,40
ffffffffc0206156:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc020615a:	05e00413          	li	s0,94
ffffffffc020615e:	b565                	j	ffffffffc0206006 <vprintfmt+0x208>

ffffffffc0206160 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0206160:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc0206162:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0206166:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0206168:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc020616a:	ec06                	sd	ra,24(sp)
ffffffffc020616c:	f83a                	sd	a4,48(sp)
ffffffffc020616e:	fc3e                	sd	a5,56(sp)
ffffffffc0206170:	e0c2                	sd	a6,64(sp)
ffffffffc0206172:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc0206174:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0206176:	c89ff0ef          	jal	ra,ffffffffc0205dfe <vprintfmt>
}
ffffffffc020617a:	60e2                	ld	ra,24(sp)
ffffffffc020617c:	6161                	addi	sp,sp,80
ffffffffc020617e:	8082                	ret

ffffffffc0206180 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0206180:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc0206184:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc0206186:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc0206188:	cb81                	beqz	a5,ffffffffc0206198 <strlen+0x18>
        cnt ++;
ffffffffc020618a:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc020618c:	00a707b3          	add	a5,a4,a0
ffffffffc0206190:	0007c783          	lbu	a5,0(a5)
ffffffffc0206194:	fbfd                	bnez	a5,ffffffffc020618a <strlen+0xa>
ffffffffc0206196:	8082                	ret
    }
    return cnt;
}
ffffffffc0206198:	8082                	ret

ffffffffc020619a <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc020619a:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc020619c:	e589                	bnez	a1,ffffffffc02061a6 <strnlen+0xc>
ffffffffc020619e:	a811                	j	ffffffffc02061b2 <strnlen+0x18>
        cnt ++;
ffffffffc02061a0:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc02061a2:	00f58863          	beq	a1,a5,ffffffffc02061b2 <strnlen+0x18>
ffffffffc02061a6:	00f50733          	add	a4,a0,a5
ffffffffc02061aa:	00074703          	lbu	a4,0(a4)
ffffffffc02061ae:	fb6d                	bnez	a4,ffffffffc02061a0 <strnlen+0x6>
ffffffffc02061b0:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc02061b2:	852e                	mv	a0,a1
ffffffffc02061b4:	8082                	ret

ffffffffc02061b6 <strcpy>:
char *
strcpy(char *dst, const char *src) {
#ifdef __HAVE_ARCH_STRCPY
    return __strcpy(dst, src);
#else
    char *p = dst;
ffffffffc02061b6:	87aa                	mv	a5,a0
    while ((*p ++ = *src ++) != '\0')
ffffffffc02061b8:	0005c703          	lbu	a4,0(a1)
ffffffffc02061bc:	0785                	addi	a5,a5,1
ffffffffc02061be:	0585                	addi	a1,a1,1
ffffffffc02061c0:	fee78fa3          	sb	a4,-1(a5)
ffffffffc02061c4:	fb75                	bnez	a4,ffffffffc02061b8 <strcpy+0x2>
        /* nothing */;
    return dst;
#endif /* __HAVE_ARCH_STRCPY */
}
ffffffffc02061c6:	8082                	ret

ffffffffc02061c8 <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc02061c8:	00054783          	lbu	a5,0(a0)
        s1 ++, s2 ++;
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02061cc:	0005c703          	lbu	a4,0(a1)
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc02061d0:	cb89                	beqz	a5,ffffffffc02061e2 <strcmp+0x1a>
        s1 ++, s2 ++;
ffffffffc02061d2:	0505                	addi	a0,a0,1
ffffffffc02061d4:	0585                	addi	a1,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc02061d6:	fee789e3          	beq	a5,a4,ffffffffc02061c8 <strcmp>
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc02061da:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc02061de:	9d19                	subw	a0,a0,a4
ffffffffc02061e0:	8082                	ret
ffffffffc02061e2:	4501                	li	a0,0
ffffffffc02061e4:	bfed                	j	ffffffffc02061de <strcmp+0x16>

ffffffffc02061e6 <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02061e6:	c20d                	beqz	a2,ffffffffc0206208 <strncmp+0x22>
ffffffffc02061e8:	962e                	add	a2,a2,a1
ffffffffc02061ea:	a031                	j	ffffffffc02061f6 <strncmp+0x10>
        n --, s1 ++, s2 ++;
ffffffffc02061ec:	0505                	addi	a0,a0,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02061ee:	00e79a63          	bne	a5,a4,ffffffffc0206202 <strncmp+0x1c>
ffffffffc02061f2:	00b60b63          	beq	a2,a1,ffffffffc0206208 <strncmp+0x22>
ffffffffc02061f6:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc02061fa:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc02061fc:	fff5c703          	lbu	a4,-1(a1)
ffffffffc0206200:	f7f5                	bnez	a5,ffffffffc02061ec <strncmp+0x6>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0206202:	40e7853b          	subw	a0,a5,a4
}
ffffffffc0206206:	8082                	ret
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0206208:	4501                	li	a0,0
ffffffffc020620a:	8082                	ret

ffffffffc020620c <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc020620c:	00054783          	lbu	a5,0(a0)
ffffffffc0206210:	c799                	beqz	a5,ffffffffc020621e <strchr+0x12>
        if (*s == c) {
ffffffffc0206212:	00f58763          	beq	a1,a5,ffffffffc0206220 <strchr+0x14>
    while (*s != '\0') {
ffffffffc0206216:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc020621a:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc020621c:	fbfd                	bnez	a5,ffffffffc0206212 <strchr+0x6>
    }
    return NULL;
ffffffffc020621e:	4501                	li	a0,0
}
ffffffffc0206220:	8082                	ret

ffffffffc0206222 <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc0206222:	ca01                	beqz	a2,ffffffffc0206232 <memset+0x10>
ffffffffc0206224:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc0206226:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc0206228:	0785                	addi	a5,a5,1
ffffffffc020622a:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc020622e:	fec79de3          	bne	a5,a2,ffffffffc0206228 <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc0206232:	8082                	ret

ffffffffc0206234 <memcpy>:
#ifdef __HAVE_ARCH_MEMCPY
    return __memcpy(dst, src, n);
#else
    const char *s = src;
    char *d = dst;
    while (n -- > 0) {
ffffffffc0206234:	ca19                	beqz	a2,ffffffffc020624a <memcpy+0x16>
ffffffffc0206236:	962e                	add	a2,a2,a1
    char *d = dst;
ffffffffc0206238:	87aa                	mv	a5,a0
        *d ++ = *s ++;
ffffffffc020623a:	0005c703          	lbu	a4,0(a1)
ffffffffc020623e:	0585                	addi	a1,a1,1
ffffffffc0206240:	0785                	addi	a5,a5,1
ffffffffc0206242:	fee78fa3          	sb	a4,-1(a5)
    while (n -- > 0) {
ffffffffc0206246:	fec59ae3          	bne	a1,a2,ffffffffc020623a <memcpy+0x6>
    }
    return dst;
#endif /* __HAVE_ARCH_MEMCPY */
}
ffffffffc020624a:	8082                	ret
