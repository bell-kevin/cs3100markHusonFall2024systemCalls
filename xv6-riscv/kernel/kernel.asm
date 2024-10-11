
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	00008117          	auipc	sp,0x8
    80000004:	96010113          	add	sp,sp,-1696 # 80007960 <stack0>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	add	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	04a000ef          	jal	80000060 <start>

000000008000001a <spin>:
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	add	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	add	s0,sp,16
#define MIE_STIE (1L << 5)  // supervisor timer
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000022:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80000026:	0207e793          	or	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002a:	30479073          	csrw	mie,a5
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    8000002e:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000032:	577d                	li	a4,-1
    80000034:	177e                	sll	a4,a4,0x3f
    80000036:	8fd9                	or	a5,a5,a4

static inline void 
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    80000038:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003c:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000040:	0027e793          	or	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000044:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    80000048:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    8000004c:	000f4737          	lui	a4,0xf4
    80000050:	24070713          	add	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000054:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80000056:	14d79073          	csrw	stimecmp,a5
}
    8000005a:	6422                	ld	s0,8(sp)
    8000005c:	0141                	add	sp,sp,16
    8000005e:	8082                	ret

0000000080000060 <start>:
{
    80000060:	1141                	add	sp,sp,-16
    80000062:	e406                	sd	ra,8(sp)
    80000064:	e022                	sd	s0,0(sp)
    80000066:	0800                	add	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000068:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    8000006c:	7779                	lui	a4,0xffffe
    8000006e:	7ff70713          	add	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffddb2f>
    80000072:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000074:	6705                	lui	a4,0x1
    80000076:	80070713          	add	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    8000007c:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000080:	00001797          	auipc	a5,0x1
    80000084:	d9478793          	add	a5,a5,-620 # 80000e14 <main>
    80000088:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    8000008c:	4781                	li	a5,0
    8000008e:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80000092:	67c1                	lui	a5,0x10
    80000094:	17fd                	add	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80000096:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000009a:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    8000009e:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    800000a2:	2227e793          	or	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    800000a6:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000aa:	57fd                	li	a5,-1
    800000ac:	83a9                	srl	a5,a5,0xa
    800000ae:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000b2:	47bd                	li	a5,15
    800000b4:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000b8:	f65ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000bc:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000c2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c4:	30200073          	mret
}
    800000c8:	60a2                	ld	ra,8(sp)
    800000ca:	6402                	ld	s0,0(sp)
    800000cc:	0141                	add	sp,sp,16
    800000ce:	8082                	ret

00000000800000d0 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d0:	715d                	add	sp,sp,-80
    800000d2:	e486                	sd	ra,72(sp)
    800000d4:	e0a2                	sd	s0,64(sp)
    800000d6:	fc26                	sd	s1,56(sp)
    800000d8:	f84a                	sd	s2,48(sp)
    800000da:	f44e                	sd	s3,40(sp)
    800000dc:	f052                	sd	s4,32(sp)
    800000de:	ec56                	sd	s5,24(sp)
    800000e0:	0880                	add	s0,sp,80
  int i;

  for(i = 0; i < n; i++){
    800000e2:	04c05363          	blez	a2,80000128 <consolewrite+0x58>
    800000e6:	8a2a                	mv	s4,a0
    800000e8:	84ae                	mv	s1,a1
    800000ea:	89b2                	mv	s3,a2
    800000ec:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    800000ee:	5afd                	li	s5,-1
    800000f0:	4685                	li	a3,1
    800000f2:	8626                	mv	a2,s1
    800000f4:	85d2                	mv	a1,s4
    800000f6:	fbf40513          	add	a0,s0,-65
    800000fa:	0ce020ef          	jal	800021c8 <either_copyin>
    800000fe:	01550b63          	beq	a0,s5,80000114 <consolewrite+0x44>
      break;
    uartputc(c);
    80000102:	fbf44503          	lbu	a0,-65(s0)
    80000106:	7e2000ef          	jal	800008e8 <uartputc>
  for(i = 0; i < n; i++){
    8000010a:	2905                	addw	s2,s2,1
    8000010c:	0485                	add	s1,s1,1
    8000010e:	ff2991e3          	bne	s3,s2,800000f0 <consolewrite+0x20>
    80000112:	894e                	mv	s2,s3
  }

  return i;
}
    80000114:	854a                	mv	a0,s2
    80000116:	60a6                	ld	ra,72(sp)
    80000118:	6406                	ld	s0,64(sp)
    8000011a:	74e2                	ld	s1,56(sp)
    8000011c:	7942                	ld	s2,48(sp)
    8000011e:	79a2                	ld	s3,40(sp)
    80000120:	7a02                	ld	s4,32(sp)
    80000122:	6ae2                	ld	s5,24(sp)
    80000124:	6161                	add	sp,sp,80
    80000126:	8082                	ret
  for(i = 0; i < n; i++){
    80000128:	4901                	li	s2,0
    8000012a:	b7ed                	j	80000114 <consolewrite+0x44>

000000008000012c <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000012c:	711d                	add	sp,sp,-96
    8000012e:	ec86                	sd	ra,88(sp)
    80000130:	e8a2                	sd	s0,80(sp)
    80000132:	e4a6                	sd	s1,72(sp)
    80000134:	e0ca                	sd	s2,64(sp)
    80000136:	fc4e                	sd	s3,56(sp)
    80000138:	f852                	sd	s4,48(sp)
    8000013a:	f456                	sd	s5,40(sp)
    8000013c:	f05a                	sd	s6,32(sp)
    8000013e:	ec5e                	sd	s7,24(sp)
    80000140:	1080                	add	s0,sp,96
    80000142:	8aaa                	mv	s5,a0
    80000144:	8a2e                	mv	s4,a1
    80000146:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000148:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000014c:	00010517          	auipc	a0,0x10
    80000150:	81450513          	add	a0,a0,-2028 # 8000f960 <cons>
    80000154:	24d000ef          	jal	80000ba0 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80000158:	00010497          	auipc	s1,0x10
    8000015c:	80848493          	add	s1,s1,-2040 # 8000f960 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    80000160:	00010917          	auipc	s2,0x10
    80000164:	89890913          	add	s2,s2,-1896 # 8000f9f8 <cons+0x98>
  while(n > 0){
    80000168:	07305a63          	blez	s3,800001dc <consoleread+0xb0>
    while(cons.r == cons.w){
    8000016c:	0984a783          	lw	a5,152(s1)
    80000170:	09c4a703          	lw	a4,156(s1)
    80000174:	02f71163          	bne	a4,a5,80000196 <consoleread+0x6a>
      if(killed(myproc())){
    80000178:	6c2010ef          	jal	8000183a <myproc>
    8000017c:	6df010ef          	jal	8000205a <killed>
    80000180:	e53d                	bnez	a0,800001ee <consoleread+0xc2>
      sleep(&cons.r, &cons.lock);
    80000182:	85a6                	mv	a1,s1
    80000184:	854a                	mv	a0,s2
    80000186:	49d010ef          	jal	80001e22 <sleep>
    while(cons.r == cons.w){
    8000018a:	0984a783          	lw	a5,152(s1)
    8000018e:	09c4a703          	lw	a4,156(s1)
    80000192:	fef703e3          	beq	a4,a5,80000178 <consoleread+0x4c>
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    80000196:	0000f717          	auipc	a4,0xf
    8000019a:	7ca70713          	add	a4,a4,1994 # 8000f960 <cons>
    8000019e:	0017869b          	addw	a3,a5,1
    800001a2:	08d72c23          	sw	a3,152(a4)
    800001a6:	07f7f693          	and	a3,a5,127
    800001aa:	9736                	add	a4,a4,a3
    800001ac:	01874703          	lbu	a4,24(a4)
    800001b0:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    800001b4:	4691                	li	a3,4
    800001b6:	04db8e63          	beq	s7,a3,80000212 <consoleread+0xe6>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    800001ba:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    800001be:	4685                	li	a3,1
    800001c0:	faf40613          	add	a2,s0,-81
    800001c4:	85d2                	mv	a1,s4
    800001c6:	8556                	mv	a0,s5
    800001c8:	7b7010ef          	jal	8000217e <either_copyout>
    800001cc:	57fd                	li	a5,-1
    800001ce:	00f50763          	beq	a0,a5,800001dc <consoleread+0xb0>
      break;

    dst++;
    800001d2:	0a05                	add	s4,s4,1
    --n;
    800001d4:	39fd                	addw	s3,s3,-1

    if(c == '\n'){
    800001d6:	47a9                	li	a5,10
    800001d8:	f8fb98e3          	bne	s7,a5,80000168 <consoleread+0x3c>
      // a whole line has arrived, return to
      // the user-level read().
      break;
    }
  }
  release(&cons.lock);
    800001dc:	0000f517          	auipc	a0,0xf
    800001e0:	78450513          	add	a0,a0,1924 # 8000f960 <cons>
    800001e4:	255000ef          	jal	80000c38 <release>

  return target - n;
    800001e8:	413b053b          	subw	a0,s6,s3
    800001ec:	a801                	j	800001fc <consoleread+0xd0>
        release(&cons.lock);
    800001ee:	0000f517          	auipc	a0,0xf
    800001f2:	77250513          	add	a0,a0,1906 # 8000f960 <cons>
    800001f6:	243000ef          	jal	80000c38 <release>
        return -1;
    800001fa:	557d                	li	a0,-1
}
    800001fc:	60e6                	ld	ra,88(sp)
    800001fe:	6446                	ld	s0,80(sp)
    80000200:	64a6                	ld	s1,72(sp)
    80000202:	6906                	ld	s2,64(sp)
    80000204:	79e2                	ld	s3,56(sp)
    80000206:	7a42                	ld	s4,48(sp)
    80000208:	7aa2                	ld	s5,40(sp)
    8000020a:	7b02                	ld	s6,32(sp)
    8000020c:	6be2                	ld	s7,24(sp)
    8000020e:	6125                	add	sp,sp,96
    80000210:	8082                	ret
      if(n < target){
    80000212:	0009871b          	sext.w	a4,s3
    80000216:	fd6773e3          	bgeu	a4,s6,800001dc <consoleread+0xb0>
        cons.r--;
    8000021a:	0000f717          	auipc	a4,0xf
    8000021e:	7cf72f23          	sw	a5,2014(a4) # 8000f9f8 <cons+0x98>
    80000222:	bf6d                	j	800001dc <consoleread+0xb0>

0000000080000224 <consputc>:
{
    80000224:	1141                	add	sp,sp,-16
    80000226:	e406                	sd	ra,8(sp)
    80000228:	e022                	sd	s0,0(sp)
    8000022a:	0800                	add	s0,sp,16
  if(c == BACKSPACE){
    8000022c:	10000793          	li	a5,256
    80000230:	00f50863          	beq	a0,a5,80000240 <consputc+0x1c>
    uartputc_sync(c);
    80000234:	5de000ef          	jal	80000812 <uartputc_sync>
}
    80000238:	60a2                	ld	ra,8(sp)
    8000023a:	6402                	ld	s0,0(sp)
    8000023c:	0141                	add	sp,sp,16
    8000023e:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80000240:	4521                	li	a0,8
    80000242:	5d0000ef          	jal	80000812 <uartputc_sync>
    80000246:	02000513          	li	a0,32
    8000024a:	5c8000ef          	jal	80000812 <uartputc_sync>
    8000024e:	4521                	li	a0,8
    80000250:	5c2000ef          	jal	80000812 <uartputc_sync>
    80000254:	b7d5                	j	80000238 <consputc+0x14>

0000000080000256 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    80000256:	1101                	add	sp,sp,-32
    80000258:	ec06                	sd	ra,24(sp)
    8000025a:	e822                	sd	s0,16(sp)
    8000025c:	e426                	sd	s1,8(sp)
    8000025e:	e04a                	sd	s2,0(sp)
    80000260:	1000                	add	s0,sp,32
    80000262:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    80000264:	0000f517          	auipc	a0,0xf
    80000268:	6fc50513          	add	a0,a0,1788 # 8000f960 <cons>
    8000026c:	135000ef          	jal	80000ba0 <acquire>

  switch(c){
    80000270:	47d5                	li	a5,21
    80000272:	0af48063          	beq	s1,a5,80000312 <consoleintr+0xbc>
    80000276:	0297c663          	blt	a5,s1,800002a2 <consoleintr+0x4c>
    8000027a:	47a1                	li	a5,8
    8000027c:	0cf48f63          	beq	s1,a5,8000035a <consoleintr+0x104>
    80000280:	47c1                	li	a5,16
    80000282:	10f49063          	bne	s1,a5,80000382 <consoleintr+0x12c>
  case C('P'):  // Print process list.
    procdump();
    80000286:	78d010ef          	jal	80002212 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    8000028a:	0000f517          	auipc	a0,0xf
    8000028e:	6d650513          	add	a0,a0,1750 # 8000f960 <cons>
    80000292:	1a7000ef          	jal	80000c38 <release>
}
    80000296:	60e2                	ld	ra,24(sp)
    80000298:	6442                	ld	s0,16(sp)
    8000029a:	64a2                	ld	s1,8(sp)
    8000029c:	6902                	ld	s2,0(sp)
    8000029e:	6105                	add	sp,sp,32
    800002a0:	8082                	ret
  switch(c){
    800002a2:	07f00793          	li	a5,127
    800002a6:	0af48a63          	beq	s1,a5,8000035a <consoleintr+0x104>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800002aa:	0000f717          	auipc	a4,0xf
    800002ae:	6b670713          	add	a4,a4,1718 # 8000f960 <cons>
    800002b2:	0a072783          	lw	a5,160(a4)
    800002b6:	09872703          	lw	a4,152(a4)
    800002ba:	9f99                	subw	a5,a5,a4
    800002bc:	07f00713          	li	a4,127
    800002c0:	fcf765e3          	bltu	a4,a5,8000028a <consoleintr+0x34>
      c = (c == '\r') ? '\n' : c;
    800002c4:	47b5                	li	a5,13
    800002c6:	0cf48163          	beq	s1,a5,80000388 <consoleintr+0x132>
      consputc(c);
    800002ca:	8526                	mv	a0,s1
    800002cc:	f59ff0ef          	jal	80000224 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800002d0:	0000f797          	auipc	a5,0xf
    800002d4:	69078793          	add	a5,a5,1680 # 8000f960 <cons>
    800002d8:	0a07a683          	lw	a3,160(a5)
    800002dc:	0016871b          	addw	a4,a3,1
    800002e0:	0007061b          	sext.w	a2,a4
    800002e4:	0ae7a023          	sw	a4,160(a5)
    800002e8:	07f6f693          	and	a3,a3,127
    800002ec:	97b6                	add	a5,a5,a3
    800002ee:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    800002f2:	47a9                	li	a5,10
    800002f4:	0af48f63          	beq	s1,a5,800003b2 <consoleintr+0x15c>
    800002f8:	4791                	li	a5,4
    800002fa:	0af48c63          	beq	s1,a5,800003b2 <consoleintr+0x15c>
    800002fe:	0000f797          	auipc	a5,0xf
    80000302:	6fa7a783          	lw	a5,1786(a5) # 8000f9f8 <cons+0x98>
    80000306:	9f1d                	subw	a4,a4,a5
    80000308:	08000793          	li	a5,128
    8000030c:	f6f71fe3          	bne	a4,a5,8000028a <consoleintr+0x34>
    80000310:	a04d                	j	800003b2 <consoleintr+0x15c>
    while(cons.e != cons.w &&
    80000312:	0000f717          	auipc	a4,0xf
    80000316:	64e70713          	add	a4,a4,1614 # 8000f960 <cons>
    8000031a:	0a072783          	lw	a5,160(a4)
    8000031e:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000322:	0000f497          	auipc	s1,0xf
    80000326:	63e48493          	add	s1,s1,1598 # 8000f960 <cons>
    while(cons.e != cons.w &&
    8000032a:	4929                	li	s2,10
    8000032c:	f4f70fe3          	beq	a4,a5,8000028a <consoleintr+0x34>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000330:	37fd                	addw	a5,a5,-1
    80000332:	07f7f713          	and	a4,a5,127
    80000336:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    80000338:	01874703          	lbu	a4,24(a4)
    8000033c:	f52707e3          	beq	a4,s2,8000028a <consoleintr+0x34>
      cons.e--;
    80000340:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80000344:	10000513          	li	a0,256
    80000348:	eddff0ef          	jal	80000224 <consputc>
    while(cons.e != cons.w &&
    8000034c:	0a04a783          	lw	a5,160(s1)
    80000350:	09c4a703          	lw	a4,156(s1)
    80000354:	fcf71ee3          	bne	a4,a5,80000330 <consoleintr+0xda>
    80000358:	bf0d                	j	8000028a <consoleintr+0x34>
    if(cons.e != cons.w){
    8000035a:	0000f717          	auipc	a4,0xf
    8000035e:	60670713          	add	a4,a4,1542 # 8000f960 <cons>
    80000362:	0a072783          	lw	a5,160(a4)
    80000366:	09c72703          	lw	a4,156(a4)
    8000036a:	f2f700e3          	beq	a4,a5,8000028a <consoleintr+0x34>
      cons.e--;
    8000036e:	37fd                	addw	a5,a5,-1
    80000370:	0000f717          	auipc	a4,0xf
    80000374:	68f72823          	sw	a5,1680(a4) # 8000fa00 <cons+0xa0>
      consputc(BACKSPACE);
    80000378:	10000513          	li	a0,256
    8000037c:	ea9ff0ef          	jal	80000224 <consputc>
    80000380:	b729                	j	8000028a <consoleintr+0x34>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    80000382:	f00484e3          	beqz	s1,8000028a <consoleintr+0x34>
    80000386:	b715                	j	800002aa <consoleintr+0x54>
      consputc(c);
    80000388:	4529                	li	a0,10
    8000038a:	e9bff0ef          	jal	80000224 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    8000038e:	0000f797          	auipc	a5,0xf
    80000392:	5d278793          	add	a5,a5,1490 # 8000f960 <cons>
    80000396:	0a07a703          	lw	a4,160(a5)
    8000039a:	0017069b          	addw	a3,a4,1
    8000039e:	0006861b          	sext.w	a2,a3
    800003a2:	0ad7a023          	sw	a3,160(a5)
    800003a6:	07f77713          	and	a4,a4,127
    800003aa:	97ba                	add	a5,a5,a4
    800003ac:	4729                	li	a4,10
    800003ae:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    800003b2:	0000f797          	auipc	a5,0xf
    800003b6:	64c7a523          	sw	a2,1610(a5) # 8000f9fc <cons+0x9c>
        wakeup(&cons.r);
    800003ba:	0000f517          	auipc	a0,0xf
    800003be:	63e50513          	add	a0,a0,1598 # 8000f9f8 <cons+0x98>
    800003c2:	2ad010ef          	jal	80001e6e <wakeup>
    800003c6:	b5d1                	j	8000028a <consoleintr+0x34>

00000000800003c8 <consoleinit>:

void
consoleinit(void)
{
    800003c8:	1141                	add	sp,sp,-16
    800003ca:	e406                	sd	ra,8(sp)
    800003cc:	e022                	sd	s0,0(sp)
    800003ce:	0800                	add	s0,sp,16
  initlock(&cons.lock, "cons");
    800003d0:	00007597          	auipc	a1,0x7
    800003d4:	c4058593          	add	a1,a1,-960 # 80007010 <etext+0x10>
    800003d8:	0000f517          	auipc	a0,0xf
    800003dc:	58850513          	add	a0,a0,1416 # 8000f960 <cons>
    800003e0:	740000ef          	jal	80000b20 <initlock>

  uartinit();
    800003e4:	3e2000ef          	jal	800007c6 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    800003e8:	0001f797          	auipc	a5,0x1f
    800003ec:	75078793          	add	a5,a5,1872 # 8001fb38 <devsw>
    800003f0:	00000717          	auipc	a4,0x0
    800003f4:	d3c70713          	add	a4,a4,-708 # 8000012c <consoleread>
    800003f8:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    800003fa:	00000717          	auipc	a4,0x0
    800003fe:	cd670713          	add	a4,a4,-810 # 800000d0 <consolewrite>
    80000402:	ef98                	sd	a4,24(a5)
}
    80000404:	60a2                	ld	ra,8(sp)
    80000406:	6402                	ld	s0,0(sp)
    80000408:	0141                	add	sp,sp,16
    8000040a:	8082                	ret

000000008000040c <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    8000040c:	7179                	add	sp,sp,-48
    8000040e:	f406                	sd	ra,40(sp)
    80000410:	f022                	sd	s0,32(sp)
    80000412:	ec26                	sd	s1,24(sp)
    80000414:	e84a                	sd	s2,16(sp)
    80000416:	1800                	add	s0,sp,48
  char buf[16];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    80000418:	c219                	beqz	a2,8000041e <printint+0x12>
    8000041a:	06054e63          	bltz	a0,80000496 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    8000041e:	4881                	li	a7,0
    80000420:	fd040693          	add	a3,s0,-48

  i = 0;
    80000424:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    80000426:	00007617          	auipc	a2,0x7
    8000042a:	c1260613          	add	a2,a2,-1006 # 80007038 <digits>
    8000042e:	883e                	mv	a6,a5
    80000430:	2785                	addw	a5,a5,1
    80000432:	02b57733          	remu	a4,a0,a1
    80000436:	9732                	add	a4,a4,a2
    80000438:	00074703          	lbu	a4,0(a4)
    8000043c:	00e68023          	sb	a4,0(a3)
  } while((x /= base) != 0);
    80000440:	872a                	mv	a4,a0
    80000442:	02b55533          	divu	a0,a0,a1
    80000446:	0685                	add	a3,a3,1
    80000448:	feb773e3          	bgeu	a4,a1,8000042e <printint+0x22>

  if(sign)
    8000044c:	00088a63          	beqz	a7,80000460 <printint+0x54>
    buf[i++] = '-';
    80000450:	1781                	add	a5,a5,-32
    80000452:	97a2                	add	a5,a5,s0
    80000454:	02d00713          	li	a4,45
    80000458:	fee78823          	sb	a4,-16(a5)
    8000045c:	0028079b          	addw	a5,a6,2

  while(--i >= 0)
    80000460:	02f05563          	blez	a5,8000048a <printint+0x7e>
    80000464:	fd040713          	add	a4,s0,-48
    80000468:	00f704b3          	add	s1,a4,a5
    8000046c:	fff70913          	add	s2,a4,-1
    80000470:	993e                	add	s2,s2,a5
    80000472:	37fd                	addw	a5,a5,-1
    80000474:	1782                	sll	a5,a5,0x20
    80000476:	9381                	srl	a5,a5,0x20
    80000478:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    8000047c:	fff4c503          	lbu	a0,-1(s1)
    80000480:	da5ff0ef          	jal	80000224 <consputc>
  while(--i >= 0)
    80000484:	14fd                	add	s1,s1,-1
    80000486:	ff249be3          	bne	s1,s2,8000047c <printint+0x70>
}
    8000048a:	70a2                	ld	ra,40(sp)
    8000048c:	7402                	ld	s0,32(sp)
    8000048e:	64e2                	ld	s1,24(sp)
    80000490:	6942                	ld	s2,16(sp)
    80000492:	6145                	add	sp,sp,48
    80000494:	8082                	ret
    x = -xx;
    80000496:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    8000049a:	4885                	li	a7,1
    x = -xx;
    8000049c:	b751                	j	80000420 <printint+0x14>

000000008000049e <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    8000049e:	7155                	add	sp,sp,-208
    800004a0:	e506                	sd	ra,136(sp)
    800004a2:	e122                	sd	s0,128(sp)
    800004a4:	fca6                	sd	s1,120(sp)
    800004a6:	f8ca                	sd	s2,112(sp)
    800004a8:	f4ce                	sd	s3,104(sp)
    800004aa:	f0d2                	sd	s4,96(sp)
    800004ac:	ecd6                	sd	s5,88(sp)
    800004ae:	e8da                	sd	s6,80(sp)
    800004b0:	e4de                	sd	s7,72(sp)
    800004b2:	e0e2                	sd	s8,64(sp)
    800004b4:	fc66                	sd	s9,56(sp)
    800004b6:	f86a                	sd	s10,48(sp)
    800004b8:	f46e                	sd	s11,40(sp)
    800004ba:	0900                	add	s0,sp,144
    800004bc:	8a2a                	mv	s4,a0
    800004be:	e40c                	sd	a1,8(s0)
    800004c0:	e810                	sd	a2,16(s0)
    800004c2:	ec14                	sd	a3,24(s0)
    800004c4:	f018                	sd	a4,32(s0)
    800004c6:	f41c                	sd	a5,40(s0)
    800004c8:	03043823          	sd	a6,48(s0)
    800004cc:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2, locking;
  char *s;

  locking = pr.locking;
    800004d0:	0000f797          	auipc	a5,0xf
    800004d4:	5507a783          	lw	a5,1360(a5) # 8000fa20 <pr+0x18>
    800004d8:	f6f43c23          	sd	a5,-136(s0)
  if(locking)
    800004dc:	e79d                	bnez	a5,8000050a <printf+0x6c>
    acquire(&pr.lock);

  va_start(ap, fmt);
    800004de:	00840793          	add	a5,s0,8
    800004e2:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    800004e6:	00054503          	lbu	a0,0(a0)
    800004ea:	24050a63          	beqz	a0,8000073e <printf+0x2a0>
    800004ee:	4981                	li	s3,0
    if(cx != '%'){
    800004f0:	02500a93          	li	s5,37
    i++;
    c0 = fmt[i+0] & 0xff;
    c1 = c2 = 0;
    if(c0) c1 = fmt[i+1] & 0xff;
    if(c1) c2 = fmt[i+2] & 0xff;
    if(c0 == 'd'){
    800004f4:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if(c0 == 'l' && c1 == 'd'){
    800004f8:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    800004fc:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    80000500:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    80000504:	07000d93          	li	s11,112
    80000508:	a081                	j	80000548 <printf+0xaa>
    acquire(&pr.lock);
    8000050a:	0000f517          	auipc	a0,0xf
    8000050e:	4fe50513          	add	a0,a0,1278 # 8000fa08 <pr>
    80000512:	68e000ef          	jal	80000ba0 <acquire>
  va_start(ap, fmt);
    80000516:	00840793          	add	a5,s0,8
    8000051a:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000051e:	000a4503          	lbu	a0,0(s4)
    80000522:	f571                	bnez	a0,800004ee <printf+0x50>
#endif
  }
  va_end(ap);

  if(locking)
    release(&pr.lock);
    80000524:	0000f517          	auipc	a0,0xf
    80000528:	4e450513          	add	a0,a0,1252 # 8000fa08 <pr>
    8000052c:	70c000ef          	jal	80000c38 <release>
    80000530:	a439                	j	8000073e <printf+0x2a0>
      consputc(cx);
    80000532:	cf3ff0ef          	jal	80000224 <consputc>
      continue;
    80000536:	84ce                	mv	s1,s3
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000538:	0014899b          	addw	s3,s1,1
    8000053c:	013a07b3          	add	a5,s4,s3
    80000540:	0007c503          	lbu	a0,0(a5)
    80000544:	1e050963          	beqz	a0,80000736 <printf+0x298>
    if(cx != '%'){
    80000548:	ff5515e3          	bne	a0,s5,80000532 <printf+0x94>
    i++;
    8000054c:	0019849b          	addw	s1,s3,1
    c0 = fmt[i+0] & 0xff;
    80000550:	009a07b3          	add	a5,s4,s1
    80000554:	0007c903          	lbu	s2,0(a5)
    if(c0) c1 = fmt[i+1] & 0xff;
    80000558:	1c090f63          	beqz	s2,80000736 <printf+0x298>
    8000055c:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    80000560:	86be                	mv	a3,a5
    if(c1) c2 = fmt[i+2] & 0xff;
    80000562:	c789                	beqz	a5,8000056c <printf+0xce>
    80000564:	009a0733          	add	a4,s4,s1
    80000568:	00274683          	lbu	a3,2(a4)
    if(c0 == 'd'){
    8000056c:	03690763          	beq	s2,s6,8000059a <printf+0xfc>
    } else if(c0 == 'l' && c1 == 'd'){
    80000570:	05890163          	beq	s2,s8,800005b2 <printf+0x114>
    } else if(c0 == 'u'){
    80000574:	0d990b63          	beq	s2,s9,8000064a <printf+0x1ac>
    } else if(c0 == 'x'){
    80000578:	13a90163          	beq	s2,s10,8000069a <printf+0x1fc>
    } else if(c0 == 'p'){
    8000057c:	13b90b63          	beq	s2,s11,800006b2 <printf+0x214>
    } else if(c0 == 's'){
    80000580:	07300793          	li	a5,115
    80000584:	16f90863          	beq	s2,a5,800006f4 <printf+0x256>
    } else if(c0 == '%'){
    80000588:	1b590263          	beq	s2,s5,8000072c <printf+0x28e>
      consputc('%');
    8000058c:	8556                	mv	a0,s5
    8000058e:	c97ff0ef          	jal	80000224 <consputc>
      consputc(c0);
    80000592:	854a                	mv	a0,s2
    80000594:	c91ff0ef          	jal	80000224 <consputc>
    80000598:	b745                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, int), 10, 1);
    8000059a:	f8843783          	ld	a5,-120(s0)
    8000059e:	00878713          	add	a4,a5,8
    800005a2:	f8e43423          	sd	a4,-120(s0)
    800005a6:	4605                	li	a2,1
    800005a8:	45a9                	li	a1,10
    800005aa:	4388                	lw	a0,0(a5)
    800005ac:	e61ff0ef          	jal	8000040c <printint>
    800005b0:	b761                	j	80000538 <printf+0x9a>
    } else if(c0 == 'l' && c1 == 'd'){
    800005b2:	03678663          	beq	a5,s6,800005de <printf+0x140>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800005b6:	05878263          	beq	a5,s8,800005fa <printf+0x15c>
    } else if(c0 == 'l' && c1 == 'u'){
    800005ba:	0b978463          	beq	a5,s9,80000662 <printf+0x1c4>
    } else if(c0 == 'l' && c1 == 'x'){
    800005be:	fda797e3          	bne	a5,s10,8000058c <printf+0xee>
      printint(va_arg(ap, uint64), 16, 0);
    800005c2:	f8843783          	ld	a5,-120(s0)
    800005c6:	00878713          	add	a4,a5,8
    800005ca:	f8e43423          	sd	a4,-120(s0)
    800005ce:	4601                	li	a2,0
    800005d0:	45c1                	li	a1,16
    800005d2:	6388                	ld	a0,0(a5)
    800005d4:	e39ff0ef          	jal	8000040c <printint>
      i += 1;
    800005d8:	0029849b          	addw	s1,s3,2
    800005dc:	bfb1                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, uint64), 10, 1);
    800005de:	f8843783          	ld	a5,-120(s0)
    800005e2:	00878713          	add	a4,a5,8
    800005e6:	f8e43423          	sd	a4,-120(s0)
    800005ea:	4605                	li	a2,1
    800005ec:	45a9                	li	a1,10
    800005ee:	6388                	ld	a0,0(a5)
    800005f0:	e1dff0ef          	jal	8000040c <printint>
      i += 1;
    800005f4:	0029849b          	addw	s1,s3,2
    800005f8:	b781                	j	80000538 <printf+0x9a>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800005fa:	06400793          	li	a5,100
    800005fe:	02f68863          	beq	a3,a5,8000062e <printf+0x190>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    80000602:	07500793          	li	a5,117
    80000606:	06f68c63          	beq	a3,a5,8000067e <printf+0x1e0>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    8000060a:	07800793          	li	a5,120
    8000060e:	f6f69fe3          	bne	a3,a5,8000058c <printf+0xee>
      printint(va_arg(ap, uint64), 16, 0);
    80000612:	f8843783          	ld	a5,-120(s0)
    80000616:	00878713          	add	a4,a5,8
    8000061a:	f8e43423          	sd	a4,-120(s0)
    8000061e:	4601                	li	a2,0
    80000620:	45c1                	li	a1,16
    80000622:	6388                	ld	a0,0(a5)
    80000624:	de9ff0ef          	jal	8000040c <printint>
      i += 2;
    80000628:	0039849b          	addw	s1,s3,3
    8000062c:	b731                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, uint64), 10, 1);
    8000062e:	f8843783          	ld	a5,-120(s0)
    80000632:	00878713          	add	a4,a5,8
    80000636:	f8e43423          	sd	a4,-120(s0)
    8000063a:	4605                	li	a2,1
    8000063c:	45a9                	li	a1,10
    8000063e:	6388                	ld	a0,0(a5)
    80000640:	dcdff0ef          	jal	8000040c <printint>
      i += 2;
    80000644:	0039849b          	addw	s1,s3,3
    80000648:	bdc5                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, int), 10, 0);
    8000064a:	f8843783          	ld	a5,-120(s0)
    8000064e:	00878713          	add	a4,a5,8
    80000652:	f8e43423          	sd	a4,-120(s0)
    80000656:	4601                	li	a2,0
    80000658:	45a9                	li	a1,10
    8000065a:	4388                	lw	a0,0(a5)
    8000065c:	db1ff0ef          	jal	8000040c <printint>
    80000660:	bde1                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, uint64), 10, 0);
    80000662:	f8843783          	ld	a5,-120(s0)
    80000666:	00878713          	add	a4,a5,8
    8000066a:	f8e43423          	sd	a4,-120(s0)
    8000066e:	4601                	li	a2,0
    80000670:	45a9                	li	a1,10
    80000672:	6388                	ld	a0,0(a5)
    80000674:	d99ff0ef          	jal	8000040c <printint>
      i += 1;
    80000678:	0029849b          	addw	s1,s3,2
    8000067c:	bd75                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, uint64), 10, 0);
    8000067e:	f8843783          	ld	a5,-120(s0)
    80000682:	00878713          	add	a4,a5,8
    80000686:	f8e43423          	sd	a4,-120(s0)
    8000068a:	4601                	li	a2,0
    8000068c:	45a9                	li	a1,10
    8000068e:	6388                	ld	a0,0(a5)
    80000690:	d7dff0ef          	jal	8000040c <printint>
      i += 2;
    80000694:	0039849b          	addw	s1,s3,3
    80000698:	b545                	j	80000538 <printf+0x9a>
      printint(va_arg(ap, int), 16, 0);
    8000069a:	f8843783          	ld	a5,-120(s0)
    8000069e:	00878713          	add	a4,a5,8
    800006a2:	f8e43423          	sd	a4,-120(s0)
    800006a6:	4601                	li	a2,0
    800006a8:	45c1                	li	a1,16
    800006aa:	4388                	lw	a0,0(a5)
    800006ac:	d61ff0ef          	jal	8000040c <printint>
    800006b0:	b561                	j	80000538 <printf+0x9a>
      printptr(va_arg(ap, uint64));
    800006b2:	f8843783          	ld	a5,-120(s0)
    800006b6:	00878713          	add	a4,a5,8
    800006ba:	f8e43423          	sd	a4,-120(s0)
    800006be:	0007b983          	ld	s3,0(a5)
  consputc('0');
    800006c2:	03000513          	li	a0,48
    800006c6:	b5fff0ef          	jal	80000224 <consputc>
  consputc('x');
    800006ca:	07800513          	li	a0,120
    800006ce:	b57ff0ef          	jal	80000224 <consputc>
    800006d2:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006d4:	00007b97          	auipc	s7,0x7
    800006d8:	964b8b93          	add	s7,s7,-1692 # 80007038 <digits>
    800006dc:	03c9d793          	srl	a5,s3,0x3c
    800006e0:	97de                	add	a5,a5,s7
    800006e2:	0007c503          	lbu	a0,0(a5)
    800006e6:	b3fff0ef          	jal	80000224 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006ea:	0992                	sll	s3,s3,0x4
    800006ec:	397d                	addw	s2,s2,-1
    800006ee:	fe0917e3          	bnez	s2,800006dc <printf+0x23e>
    800006f2:	b599                	j	80000538 <printf+0x9a>
      if((s = va_arg(ap, char*)) == 0)
    800006f4:	f8843783          	ld	a5,-120(s0)
    800006f8:	00878713          	add	a4,a5,8
    800006fc:	f8e43423          	sd	a4,-120(s0)
    80000700:	0007b903          	ld	s2,0(a5)
    80000704:	00090d63          	beqz	s2,8000071e <printf+0x280>
      for(; *s; s++)
    80000708:	00094503          	lbu	a0,0(s2)
    8000070c:	e20506e3          	beqz	a0,80000538 <printf+0x9a>
        consputc(*s);
    80000710:	b15ff0ef          	jal	80000224 <consputc>
      for(; *s; s++)
    80000714:	0905                	add	s2,s2,1
    80000716:	00094503          	lbu	a0,0(s2)
    8000071a:	f97d                	bnez	a0,80000710 <printf+0x272>
    8000071c:	bd31                	j	80000538 <printf+0x9a>
        s = "(null)";
    8000071e:	00007917          	auipc	s2,0x7
    80000722:	8fa90913          	add	s2,s2,-1798 # 80007018 <etext+0x18>
      for(; *s; s++)
    80000726:	02800513          	li	a0,40
    8000072a:	b7dd                	j	80000710 <printf+0x272>
      consputc('%');
    8000072c:	02500513          	li	a0,37
    80000730:	af5ff0ef          	jal	80000224 <consputc>
    80000734:	b511                	j	80000538 <printf+0x9a>
  if(locking)
    80000736:	f7843783          	ld	a5,-136(s0)
    8000073a:	de0795e3          	bnez	a5,80000524 <printf+0x86>

  return 0;
}
    8000073e:	4501                	li	a0,0
    80000740:	60aa                	ld	ra,136(sp)
    80000742:	640a                	ld	s0,128(sp)
    80000744:	74e6                	ld	s1,120(sp)
    80000746:	7946                	ld	s2,112(sp)
    80000748:	79a6                	ld	s3,104(sp)
    8000074a:	7a06                	ld	s4,96(sp)
    8000074c:	6ae6                	ld	s5,88(sp)
    8000074e:	6b46                	ld	s6,80(sp)
    80000750:	6ba6                	ld	s7,72(sp)
    80000752:	6c06                	ld	s8,64(sp)
    80000754:	7ce2                	ld	s9,56(sp)
    80000756:	7d42                	ld	s10,48(sp)
    80000758:	7da2                	ld	s11,40(sp)
    8000075a:	6169                	add	sp,sp,208
    8000075c:	8082                	ret

000000008000075e <panic>:

void
panic(char *s)
{
    8000075e:	1101                	add	sp,sp,-32
    80000760:	ec06                	sd	ra,24(sp)
    80000762:	e822                	sd	s0,16(sp)
    80000764:	e426                	sd	s1,8(sp)
    80000766:	1000                	add	s0,sp,32
    80000768:	84aa                	mv	s1,a0
  pr.locking = 0;
    8000076a:	0000f797          	auipc	a5,0xf
    8000076e:	2a07ab23          	sw	zero,694(a5) # 8000fa20 <pr+0x18>
  printf("panic: ");
    80000772:	00007517          	auipc	a0,0x7
    80000776:	8ae50513          	add	a0,a0,-1874 # 80007020 <etext+0x20>
    8000077a:	d25ff0ef          	jal	8000049e <printf>
  printf("%s\n", s);
    8000077e:	85a6                	mv	a1,s1
    80000780:	00007517          	auipc	a0,0x7
    80000784:	8a850513          	add	a0,a0,-1880 # 80007028 <etext+0x28>
    80000788:	d17ff0ef          	jal	8000049e <printf>
  panicked = 1; // freeze uart output from other CPUs
    8000078c:	4785                	li	a5,1
    8000078e:	00007717          	auipc	a4,0x7
    80000792:	18f72923          	sw	a5,402(a4) # 80007920 <panicked>
  for(;;)
    80000796:	a001                	j	80000796 <panic+0x38>

0000000080000798 <printfinit>:
    ;
}

void
printfinit(void)
{
    80000798:	1101                	add	sp,sp,-32
    8000079a:	ec06                	sd	ra,24(sp)
    8000079c:	e822                	sd	s0,16(sp)
    8000079e:	e426                	sd	s1,8(sp)
    800007a0:	1000                	add	s0,sp,32
  initlock(&pr.lock, "pr");
    800007a2:	0000f497          	auipc	s1,0xf
    800007a6:	26648493          	add	s1,s1,614 # 8000fa08 <pr>
    800007aa:	00007597          	auipc	a1,0x7
    800007ae:	88658593          	add	a1,a1,-1914 # 80007030 <etext+0x30>
    800007b2:	8526                	mv	a0,s1
    800007b4:	36c000ef          	jal	80000b20 <initlock>
  pr.locking = 1;
    800007b8:	4785                	li	a5,1
    800007ba:	cc9c                	sw	a5,24(s1)
}
    800007bc:	60e2                	ld	ra,24(sp)
    800007be:	6442                	ld	s0,16(sp)
    800007c0:	64a2                	ld	s1,8(sp)
    800007c2:	6105                	add	sp,sp,32
    800007c4:	8082                	ret

00000000800007c6 <uartinit>:

void uartstart();

void
uartinit(void)
{
    800007c6:	1141                	add	sp,sp,-16
    800007c8:	e406                	sd	ra,8(sp)
    800007ca:	e022                	sd	s0,0(sp)
    800007cc:	0800                	add	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800007ce:	100007b7          	lui	a5,0x10000
    800007d2:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800007d6:	f8000713          	li	a4,-128
    800007da:	00e781a3          	sb	a4,3(a5)

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800007de:	470d                	li	a4,3
    800007e0:	00e78023          	sb	a4,0(a5)

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800007e4:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800007e8:	00e781a3          	sb	a4,3(a5)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800007ec:	469d                	li	a3,7
    800007ee:	00d78123          	sb	a3,2(a5)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800007f2:	00e780a3          	sb	a4,1(a5)

  initlock(&uart_tx_lock, "uart");
    800007f6:	00007597          	auipc	a1,0x7
    800007fa:	85a58593          	add	a1,a1,-1958 # 80007050 <digits+0x18>
    800007fe:	0000f517          	auipc	a0,0xf
    80000802:	22a50513          	add	a0,a0,554 # 8000fa28 <uart_tx_lock>
    80000806:	31a000ef          	jal	80000b20 <initlock>
}
    8000080a:	60a2                	ld	ra,8(sp)
    8000080c:	6402                	ld	s0,0(sp)
    8000080e:	0141                	add	sp,sp,16
    80000810:	8082                	ret

0000000080000812 <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000812:	1101                	add	sp,sp,-32
    80000814:	ec06                	sd	ra,24(sp)
    80000816:	e822                	sd	s0,16(sp)
    80000818:	e426                	sd	s1,8(sp)
    8000081a:	1000                	add	s0,sp,32
    8000081c:	84aa                	mv	s1,a0
  push_off();
    8000081e:	342000ef          	jal	80000b60 <push_off>

  if(panicked){
    80000822:	00007797          	auipc	a5,0x7
    80000826:	0fe7a783          	lw	a5,254(a5) # 80007920 <panicked>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000082a:	10000737          	lui	a4,0x10000
  if(panicked){
    8000082e:	c391                	beqz	a5,80000832 <uartputc_sync+0x20>
    for(;;)
    80000830:	a001                	j	80000830 <uartputc_sync+0x1e>
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80000832:	00574783          	lbu	a5,5(a4) # 10000005 <_entry-0x6ffffffb>
    80000836:	0207f793          	and	a5,a5,32
    8000083a:	dfe5                	beqz	a5,80000832 <uartputc_sync+0x20>
    ;
  WriteReg(THR, c);
    8000083c:	0ff4f513          	zext.b	a0,s1
    80000840:	100007b7          	lui	a5,0x10000
    80000844:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  pop_off();
    80000848:	39c000ef          	jal	80000be4 <pop_off>
}
    8000084c:	60e2                	ld	ra,24(sp)
    8000084e:	6442                	ld	s0,16(sp)
    80000850:	64a2                	ld	s1,8(sp)
    80000852:	6105                	add	sp,sp,32
    80000854:	8082                	ret

0000000080000856 <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    80000856:	00007797          	auipc	a5,0x7
    8000085a:	0d27b783          	ld	a5,210(a5) # 80007928 <uart_tx_r>
    8000085e:	00007717          	auipc	a4,0x7
    80000862:	0d273703          	ld	a4,210(a4) # 80007930 <uart_tx_w>
    80000866:	06f70c63          	beq	a4,a5,800008de <uartstart+0x88>
{
    8000086a:	7139                	add	sp,sp,-64
    8000086c:	fc06                	sd	ra,56(sp)
    8000086e:	f822                	sd	s0,48(sp)
    80000870:	f426                	sd	s1,40(sp)
    80000872:	f04a                	sd	s2,32(sp)
    80000874:	ec4e                	sd	s3,24(sp)
    80000876:	e852                	sd	s4,16(sp)
    80000878:	e456                	sd	s5,8(sp)
    8000087a:	0080                	add	s0,sp,64
      // transmit buffer is empty.
      ReadReg(ISR);
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    8000087c:	10000937          	lui	s2,0x10000
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    80000880:	0000fa17          	auipc	s4,0xf
    80000884:	1a8a0a13          	add	s4,s4,424 # 8000fa28 <uart_tx_lock>
    uart_tx_r += 1;
    80000888:	00007497          	auipc	s1,0x7
    8000088c:	0a048493          	add	s1,s1,160 # 80007928 <uart_tx_r>
    if(uart_tx_w == uart_tx_r){
    80000890:	00007997          	auipc	s3,0x7
    80000894:	0a098993          	add	s3,s3,160 # 80007930 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    80000898:	00594703          	lbu	a4,5(s2) # 10000005 <_entry-0x6ffffffb>
    8000089c:	02077713          	and	a4,a4,32
    800008a0:	c715                	beqz	a4,800008cc <uartstart+0x76>
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008a2:	01f7f713          	and	a4,a5,31
    800008a6:	9752                	add	a4,a4,s4
    800008a8:	01874a83          	lbu	s5,24(a4)
    uart_tx_r += 1;
    800008ac:	0785                	add	a5,a5,1
    800008ae:	e09c                	sd	a5,0(s1)
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    800008b0:	8526                	mv	a0,s1
    800008b2:	5bc010ef          	jal	80001e6e <wakeup>
    
    WriteReg(THR, c);
    800008b6:	01590023          	sb	s5,0(s2)
    if(uart_tx_w == uart_tx_r){
    800008ba:	609c                	ld	a5,0(s1)
    800008bc:	0009b703          	ld	a4,0(s3)
    800008c0:	fcf71ce3          	bne	a4,a5,80000898 <uartstart+0x42>
      ReadReg(ISR);
    800008c4:	100007b7          	lui	a5,0x10000
    800008c8:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>
  }
}
    800008cc:	70e2                	ld	ra,56(sp)
    800008ce:	7442                	ld	s0,48(sp)
    800008d0:	74a2                	ld	s1,40(sp)
    800008d2:	7902                	ld	s2,32(sp)
    800008d4:	69e2                	ld	s3,24(sp)
    800008d6:	6a42                	ld	s4,16(sp)
    800008d8:	6aa2                	ld	s5,8(sp)
    800008da:	6121                	add	sp,sp,64
    800008dc:	8082                	ret
      ReadReg(ISR);
    800008de:	100007b7          	lui	a5,0x10000
    800008e2:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>
      return;
    800008e6:	8082                	ret

00000000800008e8 <uartputc>:
{
    800008e8:	7179                	add	sp,sp,-48
    800008ea:	f406                	sd	ra,40(sp)
    800008ec:	f022                	sd	s0,32(sp)
    800008ee:	ec26                	sd	s1,24(sp)
    800008f0:	e84a                	sd	s2,16(sp)
    800008f2:	e44e                	sd	s3,8(sp)
    800008f4:	e052                	sd	s4,0(sp)
    800008f6:	1800                	add	s0,sp,48
    800008f8:	8a2a                	mv	s4,a0
  acquire(&uart_tx_lock);
    800008fa:	0000f517          	auipc	a0,0xf
    800008fe:	12e50513          	add	a0,a0,302 # 8000fa28 <uart_tx_lock>
    80000902:	29e000ef          	jal	80000ba0 <acquire>
  if(panicked){
    80000906:	00007797          	auipc	a5,0x7
    8000090a:	01a7a783          	lw	a5,26(a5) # 80007920 <panicked>
    8000090e:	efbd                	bnez	a5,8000098c <uartputc+0xa4>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000910:	00007717          	auipc	a4,0x7
    80000914:	02073703          	ld	a4,32(a4) # 80007930 <uart_tx_w>
    80000918:	00007797          	auipc	a5,0x7
    8000091c:	0107b783          	ld	a5,16(a5) # 80007928 <uart_tx_r>
    80000920:	02078793          	add	a5,a5,32
    sleep(&uart_tx_r, &uart_tx_lock);
    80000924:	0000f997          	auipc	s3,0xf
    80000928:	10498993          	add	s3,s3,260 # 8000fa28 <uart_tx_lock>
    8000092c:	00007497          	auipc	s1,0x7
    80000930:	ffc48493          	add	s1,s1,-4 # 80007928 <uart_tx_r>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000934:	00007917          	auipc	s2,0x7
    80000938:	ffc90913          	add	s2,s2,-4 # 80007930 <uart_tx_w>
    8000093c:	00e79d63          	bne	a5,a4,80000956 <uartputc+0x6e>
    sleep(&uart_tx_r, &uart_tx_lock);
    80000940:	85ce                	mv	a1,s3
    80000942:	8526                	mv	a0,s1
    80000944:	4de010ef          	jal	80001e22 <sleep>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000948:	00093703          	ld	a4,0(s2)
    8000094c:	609c                	ld	a5,0(s1)
    8000094e:	02078793          	add	a5,a5,32
    80000952:	fee787e3          	beq	a5,a4,80000940 <uartputc+0x58>
  uart_tx_buf[uart_tx_w % UART_TX_BUF_SIZE] = c;
    80000956:	0000f497          	auipc	s1,0xf
    8000095a:	0d248493          	add	s1,s1,210 # 8000fa28 <uart_tx_lock>
    8000095e:	01f77793          	and	a5,a4,31
    80000962:	97a6                	add	a5,a5,s1
    80000964:	01478c23          	sb	s4,24(a5)
  uart_tx_w += 1;
    80000968:	0705                	add	a4,a4,1
    8000096a:	00007797          	auipc	a5,0x7
    8000096e:	fce7b323          	sd	a4,-58(a5) # 80007930 <uart_tx_w>
  uartstart();
    80000972:	ee5ff0ef          	jal	80000856 <uartstart>
  release(&uart_tx_lock);
    80000976:	8526                	mv	a0,s1
    80000978:	2c0000ef          	jal	80000c38 <release>
}
    8000097c:	70a2                	ld	ra,40(sp)
    8000097e:	7402                	ld	s0,32(sp)
    80000980:	64e2                	ld	s1,24(sp)
    80000982:	6942                	ld	s2,16(sp)
    80000984:	69a2                	ld	s3,8(sp)
    80000986:	6a02                	ld	s4,0(sp)
    80000988:	6145                	add	sp,sp,48
    8000098a:	8082                	ret
    for(;;)
    8000098c:	a001                	j	8000098c <uartputc+0xa4>

000000008000098e <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    8000098e:	1141                	add	sp,sp,-16
    80000990:	e422                	sd	s0,8(sp)
    80000992:	0800                	add	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    80000994:	100007b7          	lui	a5,0x10000
    80000998:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    8000099c:	8b85                	and	a5,a5,1
    8000099e:	cb81                	beqz	a5,800009ae <uartgetc+0x20>
    // input data is ready.
    return ReadReg(RHR);
    800009a0:	100007b7          	lui	a5,0x10000
    800009a4:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009a8:	6422                	ld	s0,8(sp)
    800009aa:	0141                	add	sp,sp,16
    800009ac:	8082                	ret
    return -1;
    800009ae:	557d                	li	a0,-1
    800009b0:	bfe5                	j	800009a8 <uartgetc+0x1a>

00000000800009b2 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009b2:	1101                	add	sp,sp,-32
    800009b4:	ec06                	sd	ra,24(sp)
    800009b6:	e822                	sd	s0,16(sp)
    800009b8:	e426                	sd	s1,8(sp)
    800009ba:	1000                	add	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    800009bc:	54fd                	li	s1,-1
    800009be:	a019                	j	800009c4 <uartintr+0x12>
      break;
    consoleintr(c);
    800009c0:	897ff0ef          	jal	80000256 <consoleintr>
    int c = uartgetc();
    800009c4:	fcbff0ef          	jal	8000098e <uartgetc>
    if(c == -1)
    800009c8:	fe951ce3          	bne	a0,s1,800009c0 <uartintr+0xe>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    800009cc:	0000f497          	auipc	s1,0xf
    800009d0:	05c48493          	add	s1,s1,92 # 8000fa28 <uart_tx_lock>
    800009d4:	8526                	mv	a0,s1
    800009d6:	1ca000ef          	jal	80000ba0 <acquire>
  uartstart();
    800009da:	e7dff0ef          	jal	80000856 <uartstart>
  release(&uart_tx_lock);
    800009de:	8526                	mv	a0,s1
    800009e0:	258000ef          	jal	80000c38 <release>
}
    800009e4:	60e2                	ld	ra,24(sp)
    800009e6:	6442                	ld	s0,16(sp)
    800009e8:	64a2                	ld	s1,8(sp)
    800009ea:	6105                	add	sp,sp,32
    800009ec:	8082                	ret

00000000800009ee <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    800009ee:	1101                	add	sp,sp,-32
    800009f0:	ec06                	sd	ra,24(sp)
    800009f2:	e822                	sd	s0,16(sp)
    800009f4:	e426                	sd	s1,8(sp)
    800009f6:	e04a                	sd	s2,0(sp)
    800009f8:	1000                	add	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    800009fa:	03451793          	sll	a5,a0,0x34
    800009fe:	e7a9                	bnez	a5,80000a48 <kfree+0x5a>
    80000a00:	84aa                	mv	s1,a0
    80000a02:	00020797          	auipc	a5,0x20
    80000a06:	2ce78793          	add	a5,a5,718 # 80020cd0 <end>
    80000a0a:	02f56f63          	bltu	a0,a5,80000a48 <kfree+0x5a>
    80000a0e:	47c5                	li	a5,17
    80000a10:	07ee                	sll	a5,a5,0x1b
    80000a12:	02f57b63          	bgeu	a0,a5,80000a48 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a16:	6605                	lui	a2,0x1
    80000a18:	4585                	li	a1,1
    80000a1a:	25a000ef          	jal	80000c74 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a1e:	0000f917          	auipc	s2,0xf
    80000a22:	04290913          	add	s2,s2,66 # 8000fa60 <kmem>
    80000a26:	854a                	mv	a0,s2
    80000a28:	178000ef          	jal	80000ba0 <acquire>
  r->next = kmem.freelist;
    80000a2c:	01893783          	ld	a5,24(s2)
    80000a30:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a32:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a36:	854a                	mv	a0,s2
    80000a38:	200000ef          	jal	80000c38 <release>
}
    80000a3c:	60e2                	ld	ra,24(sp)
    80000a3e:	6442                	ld	s0,16(sp)
    80000a40:	64a2                	ld	s1,8(sp)
    80000a42:	6902                	ld	s2,0(sp)
    80000a44:	6105                	add	sp,sp,32
    80000a46:	8082                	ret
    panic("kfree");
    80000a48:	00006517          	auipc	a0,0x6
    80000a4c:	61050513          	add	a0,a0,1552 # 80007058 <digits+0x20>
    80000a50:	d0fff0ef          	jal	8000075e <panic>

0000000080000a54 <freerange>:
{
    80000a54:	7179                	add	sp,sp,-48
    80000a56:	f406                	sd	ra,40(sp)
    80000a58:	f022                	sd	s0,32(sp)
    80000a5a:	ec26                	sd	s1,24(sp)
    80000a5c:	e84a                	sd	s2,16(sp)
    80000a5e:	e44e                	sd	s3,8(sp)
    80000a60:	e052                	sd	s4,0(sp)
    80000a62:	1800                	add	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000a64:	6785                	lui	a5,0x1
    80000a66:	fff78713          	add	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000a6a:	00e504b3          	add	s1,a0,a4
    80000a6e:	777d                	lui	a4,0xfffff
    80000a70:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a72:	94be                	add	s1,s1,a5
    80000a74:	0095ec63          	bltu	a1,s1,80000a8c <freerange+0x38>
    80000a78:	892e                	mv	s2,a1
    kfree(p);
    80000a7a:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a7c:	6985                	lui	s3,0x1
    kfree(p);
    80000a7e:	01448533          	add	a0,s1,s4
    80000a82:	f6dff0ef          	jal	800009ee <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000a86:	94ce                	add	s1,s1,s3
    80000a88:	fe997be3          	bgeu	s2,s1,80000a7e <freerange+0x2a>
}
    80000a8c:	70a2                	ld	ra,40(sp)
    80000a8e:	7402                	ld	s0,32(sp)
    80000a90:	64e2                	ld	s1,24(sp)
    80000a92:	6942                	ld	s2,16(sp)
    80000a94:	69a2                	ld	s3,8(sp)
    80000a96:	6a02                	ld	s4,0(sp)
    80000a98:	6145                	add	sp,sp,48
    80000a9a:	8082                	ret

0000000080000a9c <kinit>:
{
    80000a9c:	1141                	add	sp,sp,-16
    80000a9e:	e406                	sd	ra,8(sp)
    80000aa0:	e022                	sd	s0,0(sp)
    80000aa2:	0800                	add	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000aa4:	00006597          	auipc	a1,0x6
    80000aa8:	5bc58593          	add	a1,a1,1468 # 80007060 <digits+0x28>
    80000aac:	0000f517          	auipc	a0,0xf
    80000ab0:	fb450513          	add	a0,a0,-76 # 8000fa60 <kmem>
    80000ab4:	06c000ef          	jal	80000b20 <initlock>
  freerange(end, (void*)PHYSTOP);
    80000ab8:	45c5                	li	a1,17
    80000aba:	05ee                	sll	a1,a1,0x1b
    80000abc:	00020517          	auipc	a0,0x20
    80000ac0:	21450513          	add	a0,a0,532 # 80020cd0 <end>
    80000ac4:	f91ff0ef          	jal	80000a54 <freerange>
}
    80000ac8:	60a2                	ld	ra,8(sp)
    80000aca:	6402                	ld	s0,0(sp)
    80000acc:	0141                	add	sp,sp,16
    80000ace:	8082                	ret

0000000080000ad0 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000ad0:	1101                	add	sp,sp,-32
    80000ad2:	ec06                	sd	ra,24(sp)
    80000ad4:	e822                	sd	s0,16(sp)
    80000ad6:	e426                	sd	s1,8(sp)
    80000ad8:	1000                	add	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000ada:	0000f497          	auipc	s1,0xf
    80000ade:	f8648493          	add	s1,s1,-122 # 8000fa60 <kmem>
    80000ae2:	8526                	mv	a0,s1
    80000ae4:	0bc000ef          	jal	80000ba0 <acquire>
  r = kmem.freelist;
    80000ae8:	6c84                	ld	s1,24(s1)
  if(r)
    80000aea:	c485                	beqz	s1,80000b12 <kalloc+0x42>
    kmem.freelist = r->next;
    80000aec:	609c                	ld	a5,0(s1)
    80000aee:	0000f517          	auipc	a0,0xf
    80000af2:	f7250513          	add	a0,a0,-142 # 8000fa60 <kmem>
    80000af6:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000af8:	140000ef          	jal	80000c38 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000afc:	6605                	lui	a2,0x1
    80000afe:	4595                	li	a1,5
    80000b00:	8526                	mv	a0,s1
    80000b02:	172000ef          	jal	80000c74 <memset>
  return (void*)r;
}
    80000b06:	8526                	mv	a0,s1
    80000b08:	60e2                	ld	ra,24(sp)
    80000b0a:	6442                	ld	s0,16(sp)
    80000b0c:	64a2                	ld	s1,8(sp)
    80000b0e:	6105                	add	sp,sp,32
    80000b10:	8082                	ret
  release(&kmem.lock);
    80000b12:	0000f517          	auipc	a0,0xf
    80000b16:	f4e50513          	add	a0,a0,-178 # 8000fa60 <kmem>
    80000b1a:	11e000ef          	jal	80000c38 <release>
  if(r)
    80000b1e:	b7e5                	j	80000b06 <kalloc+0x36>

0000000080000b20 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b20:	1141                	add	sp,sp,-16
    80000b22:	e422                	sd	s0,8(sp)
    80000b24:	0800                	add	s0,sp,16
  lk->name = name;
    80000b26:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000b28:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000b2c:	00053823          	sd	zero,16(a0)
}
    80000b30:	6422                	ld	s0,8(sp)
    80000b32:	0141                	add	sp,sp,16
    80000b34:	8082                	ret

0000000080000b36 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000b36:	411c                	lw	a5,0(a0)
    80000b38:	e399                	bnez	a5,80000b3e <holding+0x8>
    80000b3a:	4501                	li	a0,0
  return r;
}
    80000b3c:	8082                	ret
{
    80000b3e:	1101                	add	sp,sp,-32
    80000b40:	ec06                	sd	ra,24(sp)
    80000b42:	e822                	sd	s0,16(sp)
    80000b44:	e426                	sd	s1,8(sp)
    80000b46:	1000                	add	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000b48:	6904                	ld	s1,16(a0)
    80000b4a:	4cf000ef          	jal	80001818 <mycpu>
    80000b4e:	40a48533          	sub	a0,s1,a0
    80000b52:	00153513          	seqz	a0,a0
}
    80000b56:	60e2                	ld	ra,24(sp)
    80000b58:	6442                	ld	s0,16(sp)
    80000b5a:	64a2                	ld	s1,8(sp)
    80000b5c:	6105                	add	sp,sp,32
    80000b5e:	8082                	ret

0000000080000b60 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000b60:	1101                	add	sp,sp,-32
    80000b62:	ec06                	sd	ra,24(sp)
    80000b64:	e822                	sd	s0,16(sp)
    80000b66:	e426                	sd	s1,8(sp)
    80000b68:	1000                	add	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000b6a:	100024f3          	csrr	s1,sstatus
    80000b6e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000b72:	9bf5                	and	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000b74:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000b78:	4a1000ef          	jal	80001818 <mycpu>
    80000b7c:	5d3c                	lw	a5,120(a0)
    80000b7e:	cb99                	beqz	a5,80000b94 <push_off+0x34>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000b80:	499000ef          	jal	80001818 <mycpu>
    80000b84:	5d3c                	lw	a5,120(a0)
    80000b86:	2785                	addw	a5,a5,1
    80000b88:	dd3c                	sw	a5,120(a0)
}
    80000b8a:	60e2                	ld	ra,24(sp)
    80000b8c:	6442                	ld	s0,16(sp)
    80000b8e:	64a2                	ld	s1,8(sp)
    80000b90:	6105                	add	sp,sp,32
    80000b92:	8082                	ret
    mycpu()->intena = old;
    80000b94:	485000ef          	jal	80001818 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000b98:	8085                	srl	s1,s1,0x1
    80000b9a:	8885                	and	s1,s1,1
    80000b9c:	dd64                	sw	s1,124(a0)
    80000b9e:	b7cd                	j	80000b80 <push_off+0x20>

0000000080000ba0 <acquire>:
{
    80000ba0:	1101                	add	sp,sp,-32
    80000ba2:	ec06                	sd	ra,24(sp)
    80000ba4:	e822                	sd	s0,16(sp)
    80000ba6:	e426                	sd	s1,8(sp)
    80000ba8:	1000                	add	s0,sp,32
    80000baa:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000bac:	fb5ff0ef          	jal	80000b60 <push_off>
  if(holding(lk))
    80000bb0:	8526                	mv	a0,s1
    80000bb2:	f85ff0ef          	jal	80000b36 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000bb6:	4705                	li	a4,1
  if(holding(lk))
    80000bb8:	e105                	bnez	a0,80000bd8 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000bba:	87ba                	mv	a5,a4
    80000bbc:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000bc0:	2781                	sext.w	a5,a5
    80000bc2:	ffe5                	bnez	a5,80000bba <acquire+0x1a>
  __sync_synchronize();
    80000bc4:	0ff0000f          	fence
  lk->cpu = mycpu();
    80000bc8:	451000ef          	jal	80001818 <mycpu>
    80000bcc:	e888                	sd	a0,16(s1)
}
    80000bce:	60e2                	ld	ra,24(sp)
    80000bd0:	6442                	ld	s0,16(sp)
    80000bd2:	64a2                	ld	s1,8(sp)
    80000bd4:	6105                	add	sp,sp,32
    80000bd6:	8082                	ret
    panic("acquire");
    80000bd8:	00006517          	auipc	a0,0x6
    80000bdc:	49050513          	add	a0,a0,1168 # 80007068 <digits+0x30>
    80000be0:	b7fff0ef          	jal	8000075e <panic>

0000000080000be4 <pop_off>:

void
pop_off(void)
{
    80000be4:	1141                	add	sp,sp,-16
    80000be6:	e406                	sd	ra,8(sp)
    80000be8:	e022                	sd	s0,0(sp)
    80000bea:	0800                	add	s0,sp,16
  struct cpu *c = mycpu();
    80000bec:	42d000ef          	jal	80001818 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000bf0:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000bf4:	8b89                	and	a5,a5,2
  if(intr_get())
    80000bf6:	e78d                	bnez	a5,80000c20 <pop_off+0x3c>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000bf8:	5d3c                	lw	a5,120(a0)
    80000bfa:	02f05963          	blez	a5,80000c2c <pop_off+0x48>
    panic("pop_off");
  c->noff -= 1;
    80000bfe:	37fd                	addw	a5,a5,-1
    80000c00:	0007871b          	sext.w	a4,a5
    80000c04:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c06:	eb09                	bnez	a4,80000c18 <pop_off+0x34>
    80000c08:	5d7c                	lw	a5,124(a0)
    80000c0a:	c799                	beqz	a5,80000c18 <pop_off+0x34>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c0c:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c10:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c14:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000c18:	60a2                	ld	ra,8(sp)
    80000c1a:	6402                	ld	s0,0(sp)
    80000c1c:	0141                	add	sp,sp,16
    80000c1e:	8082                	ret
    panic("pop_off - interruptible");
    80000c20:	00006517          	auipc	a0,0x6
    80000c24:	45050513          	add	a0,a0,1104 # 80007070 <digits+0x38>
    80000c28:	b37ff0ef          	jal	8000075e <panic>
    panic("pop_off");
    80000c2c:	00006517          	auipc	a0,0x6
    80000c30:	45c50513          	add	a0,a0,1116 # 80007088 <digits+0x50>
    80000c34:	b2bff0ef          	jal	8000075e <panic>

0000000080000c38 <release>:
{
    80000c38:	1101                	add	sp,sp,-32
    80000c3a:	ec06                	sd	ra,24(sp)
    80000c3c:	e822                	sd	s0,16(sp)
    80000c3e:	e426                	sd	s1,8(sp)
    80000c40:	1000                	add	s0,sp,32
    80000c42:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000c44:	ef3ff0ef          	jal	80000b36 <holding>
    80000c48:	c105                	beqz	a0,80000c68 <release+0x30>
  lk->cpu = 0;
    80000c4a:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000c4e:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    80000c52:	0f50000f          	fence	iorw,ow
    80000c56:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    80000c5a:	f8bff0ef          	jal	80000be4 <pop_off>
}
    80000c5e:	60e2                	ld	ra,24(sp)
    80000c60:	6442                	ld	s0,16(sp)
    80000c62:	64a2                	ld	s1,8(sp)
    80000c64:	6105                	add	sp,sp,32
    80000c66:	8082                	ret
    panic("release");
    80000c68:	00006517          	auipc	a0,0x6
    80000c6c:	42850513          	add	a0,a0,1064 # 80007090 <digits+0x58>
    80000c70:	aefff0ef          	jal	8000075e <panic>

0000000080000c74 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000c74:	1141                	add	sp,sp,-16
    80000c76:	e422                	sd	s0,8(sp)
    80000c78:	0800                	add	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000c7a:	ca19                	beqz	a2,80000c90 <memset+0x1c>
    80000c7c:	87aa                	mv	a5,a0
    80000c7e:	1602                	sll	a2,a2,0x20
    80000c80:	9201                	srl	a2,a2,0x20
    80000c82:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000c86:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000c8a:	0785                	add	a5,a5,1
    80000c8c:	fee79de3          	bne	a5,a4,80000c86 <memset+0x12>
  }
  return dst;
}
    80000c90:	6422                	ld	s0,8(sp)
    80000c92:	0141                	add	sp,sp,16
    80000c94:	8082                	ret

0000000080000c96 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000c96:	1141                	add	sp,sp,-16
    80000c98:	e422                	sd	s0,8(sp)
    80000c9a:	0800                	add	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000c9c:	ca05                	beqz	a2,80000ccc <memcmp+0x36>
    80000c9e:	fff6069b          	addw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000ca2:	1682                	sll	a3,a3,0x20
    80000ca4:	9281                	srl	a3,a3,0x20
    80000ca6:	0685                	add	a3,a3,1
    80000ca8:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000caa:	00054783          	lbu	a5,0(a0)
    80000cae:	0005c703          	lbu	a4,0(a1)
    80000cb2:	00e79863          	bne	a5,a4,80000cc2 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000cb6:	0505                	add	a0,a0,1
    80000cb8:	0585                	add	a1,a1,1
  while(n-- > 0){
    80000cba:	fed518e3          	bne	a0,a3,80000caa <memcmp+0x14>
  }

  return 0;
    80000cbe:	4501                	li	a0,0
    80000cc0:	a019                	j	80000cc6 <memcmp+0x30>
      return *s1 - *s2;
    80000cc2:	40e7853b          	subw	a0,a5,a4
}
    80000cc6:	6422                	ld	s0,8(sp)
    80000cc8:	0141                	add	sp,sp,16
    80000cca:	8082                	ret
  return 0;
    80000ccc:	4501                	li	a0,0
    80000cce:	bfe5                	j	80000cc6 <memcmp+0x30>

0000000080000cd0 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000cd0:	1141                	add	sp,sp,-16
    80000cd2:	e422                	sd	s0,8(sp)
    80000cd4:	0800                	add	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000cd6:	c205                	beqz	a2,80000cf6 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000cd8:	02a5e263          	bltu	a1,a0,80000cfc <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000cdc:	1602                	sll	a2,a2,0x20
    80000cde:	9201                	srl	a2,a2,0x20
    80000ce0:	00c587b3          	add	a5,a1,a2
{
    80000ce4:	872a                	mv	a4,a0
      *d++ = *s++;
    80000ce6:	0585                	add	a1,a1,1
    80000ce8:	0705                	add	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffde331>
    80000cea:	fff5c683          	lbu	a3,-1(a1)
    80000cee:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000cf2:	fef59ae3          	bne	a1,a5,80000ce6 <memmove+0x16>

  return dst;
}
    80000cf6:	6422                	ld	s0,8(sp)
    80000cf8:	0141                	add	sp,sp,16
    80000cfa:	8082                	ret
  if(s < d && s + n > d){
    80000cfc:	02061693          	sll	a3,a2,0x20
    80000d00:	9281                	srl	a3,a3,0x20
    80000d02:	00d58733          	add	a4,a1,a3
    80000d06:	fce57be3          	bgeu	a0,a4,80000cdc <memmove+0xc>
    d += n;
    80000d0a:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000d0c:	fff6079b          	addw	a5,a2,-1
    80000d10:	1782                	sll	a5,a5,0x20
    80000d12:	9381                	srl	a5,a5,0x20
    80000d14:	fff7c793          	not	a5,a5
    80000d18:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000d1a:	177d                	add	a4,a4,-1
    80000d1c:	16fd                	add	a3,a3,-1
    80000d1e:	00074603          	lbu	a2,0(a4)
    80000d22:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000d26:	fee79ae3          	bne	a5,a4,80000d1a <memmove+0x4a>
    80000d2a:	b7f1                	j	80000cf6 <memmove+0x26>

0000000080000d2c <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000d2c:	1141                	add	sp,sp,-16
    80000d2e:	e406                	sd	ra,8(sp)
    80000d30:	e022                	sd	s0,0(sp)
    80000d32:	0800                	add	s0,sp,16
  return memmove(dst, src, n);
    80000d34:	f9dff0ef          	jal	80000cd0 <memmove>
}
    80000d38:	60a2                	ld	ra,8(sp)
    80000d3a:	6402                	ld	s0,0(sp)
    80000d3c:	0141                	add	sp,sp,16
    80000d3e:	8082                	ret

0000000080000d40 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000d40:	1141                	add	sp,sp,-16
    80000d42:	e422                	sd	s0,8(sp)
    80000d44:	0800                	add	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000d46:	ce11                	beqz	a2,80000d62 <strncmp+0x22>
    80000d48:	00054783          	lbu	a5,0(a0)
    80000d4c:	cf89                	beqz	a5,80000d66 <strncmp+0x26>
    80000d4e:	0005c703          	lbu	a4,0(a1)
    80000d52:	00f71a63          	bne	a4,a5,80000d66 <strncmp+0x26>
    n--, p++, q++;
    80000d56:	367d                	addw	a2,a2,-1
    80000d58:	0505                	add	a0,a0,1
    80000d5a:	0585                	add	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000d5c:	f675                	bnez	a2,80000d48 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000d5e:	4501                	li	a0,0
    80000d60:	a809                	j	80000d72 <strncmp+0x32>
    80000d62:	4501                	li	a0,0
    80000d64:	a039                	j	80000d72 <strncmp+0x32>
  if(n == 0)
    80000d66:	ca09                	beqz	a2,80000d78 <strncmp+0x38>
  return (uchar)*p - (uchar)*q;
    80000d68:	00054503          	lbu	a0,0(a0)
    80000d6c:	0005c783          	lbu	a5,0(a1)
    80000d70:	9d1d                	subw	a0,a0,a5
}
    80000d72:	6422                	ld	s0,8(sp)
    80000d74:	0141                	add	sp,sp,16
    80000d76:	8082                	ret
    return 0;
    80000d78:	4501                	li	a0,0
    80000d7a:	bfe5                	j	80000d72 <strncmp+0x32>

0000000080000d7c <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000d7c:	1141                	add	sp,sp,-16
    80000d7e:	e422                	sd	s0,8(sp)
    80000d80:	0800                	add	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000d82:	87aa                	mv	a5,a0
    80000d84:	86b2                	mv	a3,a2
    80000d86:	367d                	addw	a2,a2,-1
    80000d88:	00d05963          	blez	a3,80000d9a <strncpy+0x1e>
    80000d8c:	0785                	add	a5,a5,1
    80000d8e:	0005c703          	lbu	a4,0(a1)
    80000d92:	fee78fa3          	sb	a4,-1(a5)
    80000d96:	0585                	add	a1,a1,1
    80000d98:	f775                	bnez	a4,80000d84 <strncpy+0x8>
    ;
  while(n-- > 0)
    80000d9a:	873e                	mv	a4,a5
    80000d9c:	9fb5                	addw	a5,a5,a3
    80000d9e:	37fd                	addw	a5,a5,-1
    80000da0:	00c05963          	blez	a2,80000db2 <strncpy+0x36>
    *s++ = 0;
    80000da4:	0705                	add	a4,a4,1
    80000da6:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000daa:	40e786bb          	subw	a3,a5,a4
    80000dae:	fed04be3          	bgtz	a3,80000da4 <strncpy+0x28>
  return os;
}
    80000db2:	6422                	ld	s0,8(sp)
    80000db4:	0141                	add	sp,sp,16
    80000db6:	8082                	ret

0000000080000db8 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000db8:	1141                	add	sp,sp,-16
    80000dba:	e422                	sd	s0,8(sp)
    80000dbc:	0800                	add	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000dbe:	02c05363          	blez	a2,80000de4 <safestrcpy+0x2c>
    80000dc2:	fff6069b          	addw	a3,a2,-1
    80000dc6:	1682                	sll	a3,a3,0x20
    80000dc8:	9281                	srl	a3,a3,0x20
    80000dca:	96ae                	add	a3,a3,a1
    80000dcc:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000dce:	00d58963          	beq	a1,a3,80000de0 <safestrcpy+0x28>
    80000dd2:	0585                	add	a1,a1,1
    80000dd4:	0785                	add	a5,a5,1
    80000dd6:	fff5c703          	lbu	a4,-1(a1)
    80000dda:	fee78fa3          	sb	a4,-1(a5)
    80000dde:	fb65                	bnez	a4,80000dce <safestrcpy+0x16>
    ;
  *s = 0;
    80000de0:	00078023          	sb	zero,0(a5)
  return os;
}
    80000de4:	6422                	ld	s0,8(sp)
    80000de6:	0141                	add	sp,sp,16
    80000de8:	8082                	ret

0000000080000dea <strlen>:

int
strlen(const char *s)
{
    80000dea:	1141                	add	sp,sp,-16
    80000dec:	e422                	sd	s0,8(sp)
    80000dee:	0800                	add	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000df0:	00054783          	lbu	a5,0(a0)
    80000df4:	cf91                	beqz	a5,80000e10 <strlen+0x26>
    80000df6:	0505                	add	a0,a0,1
    80000df8:	87aa                	mv	a5,a0
    80000dfa:	86be                	mv	a3,a5
    80000dfc:	0785                	add	a5,a5,1
    80000dfe:	fff7c703          	lbu	a4,-1(a5)
    80000e02:	ff65                	bnez	a4,80000dfa <strlen+0x10>
    80000e04:	40a6853b          	subw	a0,a3,a0
    80000e08:	2505                	addw	a0,a0,1
    ;
  return n;
}
    80000e0a:	6422                	ld	s0,8(sp)
    80000e0c:	0141                	add	sp,sp,16
    80000e0e:	8082                	ret
  for(n = 0; s[n]; n++)
    80000e10:	4501                	li	a0,0
    80000e12:	bfe5                	j	80000e0a <strlen+0x20>

0000000080000e14 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000e14:	1141                	add	sp,sp,-16
    80000e16:	e406                	sd	ra,8(sp)
    80000e18:	e022                	sd	s0,0(sp)
    80000e1a:	0800                	add	s0,sp,16
  if(cpuid() == 0){
    80000e1c:	1ed000ef          	jal	80001808 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000e20:	00007717          	auipc	a4,0x7
    80000e24:	b1870713          	add	a4,a4,-1256 # 80007938 <started>
  if(cpuid() == 0){
    80000e28:	c90d                	beqz	a0,80000e5a <main+0x46>
    while(started == 0)
    80000e2a:	431c                	lw	a5,0(a4)
    80000e2c:	2781                	sext.w	a5,a5
    80000e2e:	dff5                	beqz	a5,80000e2a <main+0x16>
      ;
    __sync_synchronize();
    80000e30:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    80000e34:	1d5000ef          	jal	80001808 <cpuid>
    80000e38:	85aa                	mv	a1,a0
    80000e3a:	00006517          	auipc	a0,0x6
    80000e3e:	27650513          	add	a0,a0,630 # 800070b0 <digits+0x78>
    80000e42:	e5cff0ef          	jal	8000049e <printf>
    kvminithart();    // turn on paging
    80000e46:	084000ef          	jal	80000eca <kvminithart>
    trapinithart();   // install kernel trap vector
    80000e4a:	52c010ef          	jal	80002376 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000e4e:	336040ef          	jal	80005184 <plicinithart>
  }
  initmagic();
    80000e52:	464010ef          	jal	800022b6 <initmagic>
  scheduler();        
    80000e56:	61d000ef          	jal	80001c72 <scheduler>
    consoleinit();
    80000e5a:	d6eff0ef          	jal	800003c8 <consoleinit>
    printfinit();
    80000e5e:	93bff0ef          	jal	80000798 <printfinit>
    printf("\n");
    80000e62:	00006517          	auipc	a0,0x6
    80000e66:	25e50513          	add	a0,a0,606 # 800070c0 <digits+0x88>
    80000e6a:	e34ff0ef          	jal	8000049e <printf>
    printf("xv6 kernel is booting\n");
    80000e6e:	00006517          	auipc	a0,0x6
    80000e72:	22a50513          	add	a0,a0,554 # 80007098 <digits+0x60>
    80000e76:	e28ff0ef          	jal	8000049e <printf>
    printf("\n");
    80000e7a:	00006517          	auipc	a0,0x6
    80000e7e:	24650513          	add	a0,a0,582 # 800070c0 <digits+0x88>
    80000e82:	e1cff0ef          	jal	8000049e <printf>
    kinit();         // physical page allocator
    80000e86:	c17ff0ef          	jal	80000a9c <kinit>
    kvminit();       // create kernel page table
    80000e8a:	2ca000ef          	jal	80001154 <kvminit>
    kvminithart();   // turn on paging
    80000e8e:	03c000ef          	jal	80000eca <kvminithart>
    procinit();      // process table
    80000e92:	0cf000ef          	jal	80001760 <procinit>
    trapinit();      // trap vectors
    80000e96:	4bc010ef          	jal	80002352 <trapinit>
    trapinithart();  // install kernel trap vector
    80000e9a:	4dc010ef          	jal	80002376 <trapinithart>
    plicinit();      // set up interrupt controller
    80000e9e:	2d0040ef          	jal	8000516e <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000ea2:	2e2040ef          	jal	80005184 <plicinithart>
    binit();         // buffer cache
    80000ea6:	3c1010ef          	jal	80002a66 <binit>
    iinit();         // inode table
    80000eaa:	19a020ef          	jal	80003044 <iinit>
    fileinit();      // file table
    80000eae:	70d020ef          	jal	80003dba <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000eb2:	3c2040ef          	jal	80005274 <virtio_disk_init>
    userinit();      // first user process
    80000eb6:	3f3000ef          	jal	80001aa8 <userinit>
    __sync_synchronize();
    80000eba:	0ff0000f          	fence
    started = 1;
    80000ebe:	4785                	li	a5,1
    80000ec0:	00007717          	auipc	a4,0x7
    80000ec4:	a6f72c23          	sw	a5,-1416(a4) # 80007938 <started>
    80000ec8:	b769                	j	80000e52 <main+0x3e>

0000000080000eca <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    80000eca:	1141                	add	sp,sp,-16
    80000ecc:	e422                	sd	s0,8(sp)
    80000ece:	0800                	add	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000ed0:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000ed4:	00007797          	auipc	a5,0x7
    80000ed8:	a6c7b783          	ld	a5,-1428(a5) # 80007940 <kernel_pagetable>
    80000edc:	83b1                	srl	a5,a5,0xc
    80000ede:	577d                	li	a4,-1
    80000ee0:	177e                	sll	a4,a4,0x3f
    80000ee2:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000ee4:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80000ee8:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000eec:	6422                	ld	s0,8(sp)
    80000eee:	0141                	add	sp,sp,16
    80000ef0:	8082                	ret

0000000080000ef2 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000ef2:	7139                	add	sp,sp,-64
    80000ef4:	fc06                	sd	ra,56(sp)
    80000ef6:	f822                	sd	s0,48(sp)
    80000ef8:	f426                	sd	s1,40(sp)
    80000efa:	f04a                	sd	s2,32(sp)
    80000efc:	ec4e                	sd	s3,24(sp)
    80000efe:	e852                	sd	s4,16(sp)
    80000f00:	e456                	sd	s5,8(sp)
    80000f02:	e05a                	sd	s6,0(sp)
    80000f04:	0080                	add	s0,sp,64
    80000f06:	84aa                	mv	s1,a0
    80000f08:	89ae                	mv	s3,a1
    80000f0a:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    80000f0c:	57fd                	li	a5,-1
    80000f0e:	83e9                	srl	a5,a5,0x1a
    80000f10:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80000f12:	4b31                	li	s6,12
  if(va >= MAXVA)
    80000f14:	02b7fc63          	bgeu	a5,a1,80000f4c <walk+0x5a>
    panic("walk");
    80000f18:	00006517          	auipc	a0,0x6
    80000f1c:	1b050513          	add	a0,a0,432 # 800070c8 <digits+0x90>
    80000f20:	83fff0ef          	jal	8000075e <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80000f24:	060a8263          	beqz	s5,80000f88 <walk+0x96>
    80000f28:	ba9ff0ef          	jal	80000ad0 <kalloc>
    80000f2c:	84aa                	mv	s1,a0
    80000f2e:	c139                	beqz	a0,80000f74 <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000f30:	6605                	lui	a2,0x1
    80000f32:	4581                	li	a1,0
    80000f34:	d41ff0ef          	jal	80000c74 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80000f38:	00c4d793          	srl	a5,s1,0xc
    80000f3c:	07aa                	sll	a5,a5,0xa
    80000f3e:	0017e793          	or	a5,a5,1
    80000f42:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80000f46:	3a5d                	addw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffde327>
    80000f48:	036a0063          	beq	s4,s6,80000f68 <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    80000f4c:	0149d933          	srl	s2,s3,s4
    80000f50:	1ff97913          	and	s2,s2,511
    80000f54:	090e                	sll	s2,s2,0x3
    80000f56:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80000f58:	00093483          	ld	s1,0(s2)
    80000f5c:	0014f793          	and	a5,s1,1
    80000f60:	d3f1                	beqz	a5,80000f24 <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000f62:	80a9                	srl	s1,s1,0xa
    80000f64:	04b2                	sll	s1,s1,0xc
    80000f66:	b7c5                	j	80000f46 <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    80000f68:	00c9d513          	srl	a0,s3,0xc
    80000f6c:	1ff57513          	and	a0,a0,511
    80000f70:	050e                	sll	a0,a0,0x3
    80000f72:	9526                	add	a0,a0,s1
}
    80000f74:	70e2                	ld	ra,56(sp)
    80000f76:	7442                	ld	s0,48(sp)
    80000f78:	74a2                	ld	s1,40(sp)
    80000f7a:	7902                	ld	s2,32(sp)
    80000f7c:	69e2                	ld	s3,24(sp)
    80000f7e:	6a42                	ld	s4,16(sp)
    80000f80:	6aa2                	ld	s5,8(sp)
    80000f82:	6b02                	ld	s6,0(sp)
    80000f84:	6121                	add	sp,sp,64
    80000f86:	8082                	ret
        return 0;
    80000f88:	4501                	li	a0,0
    80000f8a:	b7ed                	j	80000f74 <walk+0x82>

0000000080000f8c <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80000f8c:	57fd                	li	a5,-1
    80000f8e:	83e9                	srl	a5,a5,0x1a
    80000f90:	00b7f463          	bgeu	a5,a1,80000f98 <walkaddr+0xc>
    return 0;
    80000f94:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000f96:	8082                	ret
{
    80000f98:	1141                	add	sp,sp,-16
    80000f9a:	e406                	sd	ra,8(sp)
    80000f9c:	e022                	sd	s0,0(sp)
    80000f9e:	0800                	add	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000fa0:	4601                	li	a2,0
    80000fa2:	f51ff0ef          	jal	80000ef2 <walk>
  if(pte == 0)
    80000fa6:	c105                	beqz	a0,80000fc6 <walkaddr+0x3a>
  if((*pte & PTE_V) == 0)
    80000fa8:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80000faa:	0117f693          	and	a3,a5,17
    80000fae:	4745                	li	a4,17
    return 0;
    80000fb0:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80000fb2:	00e68663          	beq	a3,a4,80000fbe <walkaddr+0x32>
}
    80000fb6:	60a2                	ld	ra,8(sp)
    80000fb8:	6402                	ld	s0,0(sp)
    80000fba:	0141                	add	sp,sp,16
    80000fbc:	8082                	ret
  pa = PTE2PA(*pte);
    80000fbe:	83a9                	srl	a5,a5,0xa
    80000fc0:	00c79513          	sll	a0,a5,0xc
  return pa;
    80000fc4:	bfcd                	j	80000fb6 <walkaddr+0x2a>
    return 0;
    80000fc6:	4501                	li	a0,0
    80000fc8:	b7fd                	j	80000fb6 <walkaddr+0x2a>

0000000080000fca <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80000fca:	715d                	add	sp,sp,-80
    80000fcc:	e486                	sd	ra,72(sp)
    80000fce:	e0a2                	sd	s0,64(sp)
    80000fd0:	fc26                	sd	s1,56(sp)
    80000fd2:	f84a                	sd	s2,48(sp)
    80000fd4:	f44e                	sd	s3,40(sp)
    80000fd6:	f052                	sd	s4,32(sp)
    80000fd8:	ec56                	sd	s5,24(sp)
    80000fda:	e85a                	sd	s6,16(sp)
    80000fdc:	e45e                	sd	s7,8(sp)
    80000fde:	0880                	add	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80000fe0:	03459793          	sll	a5,a1,0x34
    80000fe4:	e7a9                	bnez	a5,8000102e <mappages+0x64>
    80000fe6:	8aaa                	mv	s5,a0
    80000fe8:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    80000fea:	03461793          	sll	a5,a2,0x34
    80000fee:	e7b1                	bnez	a5,8000103a <mappages+0x70>
    panic("mappages: size not aligned");

  if(size == 0)
    80000ff0:	ca39                	beqz	a2,80001046 <mappages+0x7c>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    80000ff2:	77fd                	lui	a5,0xfffff
    80000ff4:	963e                	add	a2,a2,a5
    80000ff6:	00b609b3          	add	s3,a2,a1
  a = va;
    80000ffa:	892e                	mv	s2,a1
    80000ffc:	40b68a33          	sub	s4,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    80001000:	6b85                	lui	s7,0x1
    80001002:	012a04b3          	add	s1,s4,s2
    if((pte = walk(pagetable, a, 1)) == 0)
    80001006:	4605                	li	a2,1
    80001008:	85ca                	mv	a1,s2
    8000100a:	8556                	mv	a0,s5
    8000100c:	ee7ff0ef          	jal	80000ef2 <walk>
    80001010:	c539                	beqz	a0,8000105e <mappages+0x94>
    if(*pte & PTE_V)
    80001012:	611c                	ld	a5,0(a0)
    80001014:	8b85                	and	a5,a5,1
    80001016:	ef95                	bnez	a5,80001052 <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001018:	80b1                	srl	s1,s1,0xc
    8000101a:	04aa                	sll	s1,s1,0xa
    8000101c:	0164e4b3          	or	s1,s1,s6
    80001020:	0014e493          	or	s1,s1,1
    80001024:	e104                	sd	s1,0(a0)
    if(a == last)
    80001026:	05390863          	beq	s2,s3,80001076 <mappages+0xac>
    a += PGSIZE;
    8000102a:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    8000102c:	bfd9                	j	80001002 <mappages+0x38>
    panic("mappages: va not aligned");
    8000102e:	00006517          	auipc	a0,0x6
    80001032:	0a250513          	add	a0,a0,162 # 800070d0 <digits+0x98>
    80001036:	f28ff0ef          	jal	8000075e <panic>
    panic("mappages: size not aligned");
    8000103a:	00006517          	auipc	a0,0x6
    8000103e:	0b650513          	add	a0,a0,182 # 800070f0 <digits+0xb8>
    80001042:	f1cff0ef          	jal	8000075e <panic>
    panic("mappages: size");
    80001046:	00006517          	auipc	a0,0x6
    8000104a:	0ca50513          	add	a0,a0,202 # 80007110 <digits+0xd8>
    8000104e:	f10ff0ef          	jal	8000075e <panic>
      panic("mappages: remap");
    80001052:	00006517          	auipc	a0,0x6
    80001056:	0ce50513          	add	a0,a0,206 # 80007120 <digits+0xe8>
    8000105a:	f04ff0ef          	jal	8000075e <panic>
      return -1;
    8000105e:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80001060:	60a6                	ld	ra,72(sp)
    80001062:	6406                	ld	s0,64(sp)
    80001064:	74e2                	ld	s1,56(sp)
    80001066:	7942                	ld	s2,48(sp)
    80001068:	79a2                	ld	s3,40(sp)
    8000106a:	7a02                	ld	s4,32(sp)
    8000106c:	6ae2                	ld	s5,24(sp)
    8000106e:	6b42                	ld	s6,16(sp)
    80001070:	6ba2                	ld	s7,8(sp)
    80001072:	6161                	add	sp,sp,80
    80001074:	8082                	ret
  return 0;
    80001076:	4501                	li	a0,0
    80001078:	b7e5                	j	80001060 <mappages+0x96>

000000008000107a <kvmmap>:
{
    8000107a:	1141                	add	sp,sp,-16
    8000107c:	e406                	sd	ra,8(sp)
    8000107e:	e022                	sd	s0,0(sp)
    80001080:	0800                	add	s0,sp,16
    80001082:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001084:	86b2                	mv	a3,a2
    80001086:	863e                	mv	a2,a5
    80001088:	f43ff0ef          	jal	80000fca <mappages>
    8000108c:	e509                	bnez	a0,80001096 <kvmmap+0x1c>
}
    8000108e:	60a2                	ld	ra,8(sp)
    80001090:	6402                	ld	s0,0(sp)
    80001092:	0141                	add	sp,sp,16
    80001094:	8082                	ret
    panic("kvmmap");
    80001096:	00006517          	auipc	a0,0x6
    8000109a:	09a50513          	add	a0,a0,154 # 80007130 <digits+0xf8>
    8000109e:	ec0ff0ef          	jal	8000075e <panic>

00000000800010a2 <kvmmake>:
{
    800010a2:	1101                	add	sp,sp,-32
    800010a4:	ec06                	sd	ra,24(sp)
    800010a6:	e822                	sd	s0,16(sp)
    800010a8:	e426                	sd	s1,8(sp)
    800010aa:	e04a                	sd	s2,0(sp)
    800010ac:	1000                	add	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    800010ae:	a23ff0ef          	jal	80000ad0 <kalloc>
    800010b2:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800010b4:	6605                	lui	a2,0x1
    800010b6:	4581                	li	a1,0
    800010b8:	bbdff0ef          	jal	80000c74 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800010bc:	4719                	li	a4,6
    800010be:	6685                	lui	a3,0x1
    800010c0:	10000637          	lui	a2,0x10000
    800010c4:	100005b7          	lui	a1,0x10000
    800010c8:	8526                	mv	a0,s1
    800010ca:	fb1ff0ef          	jal	8000107a <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800010ce:	4719                	li	a4,6
    800010d0:	6685                	lui	a3,0x1
    800010d2:	10001637          	lui	a2,0x10001
    800010d6:	100015b7          	lui	a1,0x10001
    800010da:	8526                	mv	a0,s1
    800010dc:	f9fff0ef          	jal	8000107a <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800010e0:	4719                	li	a4,6
    800010e2:	040006b7          	lui	a3,0x4000
    800010e6:	0c000637          	lui	a2,0xc000
    800010ea:	0c0005b7          	lui	a1,0xc000
    800010ee:	8526                	mv	a0,s1
    800010f0:	f8bff0ef          	jal	8000107a <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    800010f4:	00006917          	auipc	s2,0x6
    800010f8:	f0c90913          	add	s2,s2,-244 # 80007000 <etext>
    800010fc:	4729                	li	a4,10
    800010fe:	80006697          	auipc	a3,0x80006
    80001102:	f0268693          	add	a3,a3,-254 # 7000 <_entry-0x7fff9000>
    80001106:	4605                	li	a2,1
    80001108:	067e                	sll	a2,a2,0x1f
    8000110a:	85b2                	mv	a1,a2
    8000110c:	8526                	mv	a0,s1
    8000110e:	f6dff0ef          	jal	8000107a <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    80001112:	4719                	li	a4,6
    80001114:	46c5                	li	a3,17
    80001116:	06ee                	sll	a3,a3,0x1b
    80001118:	412686b3          	sub	a3,a3,s2
    8000111c:	864a                	mv	a2,s2
    8000111e:	85ca                	mv	a1,s2
    80001120:	8526                	mv	a0,s1
    80001122:	f59ff0ef          	jal	8000107a <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001126:	4729                	li	a4,10
    80001128:	6685                	lui	a3,0x1
    8000112a:	00005617          	auipc	a2,0x5
    8000112e:	ed660613          	add	a2,a2,-298 # 80006000 <_trampoline>
    80001132:	040005b7          	lui	a1,0x4000
    80001136:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001138:	05b2                	sll	a1,a1,0xc
    8000113a:	8526                	mv	a0,s1
    8000113c:	f3fff0ef          	jal	8000107a <kvmmap>
  proc_mapstacks(kpgtbl);
    80001140:	8526                	mv	a0,s1
    80001142:	594000ef          	jal	800016d6 <proc_mapstacks>
}
    80001146:	8526                	mv	a0,s1
    80001148:	60e2                	ld	ra,24(sp)
    8000114a:	6442                	ld	s0,16(sp)
    8000114c:	64a2                	ld	s1,8(sp)
    8000114e:	6902                	ld	s2,0(sp)
    80001150:	6105                	add	sp,sp,32
    80001152:	8082                	ret

0000000080001154 <kvminit>:
{
    80001154:	1141                	add	sp,sp,-16
    80001156:	e406                	sd	ra,8(sp)
    80001158:	e022                	sd	s0,0(sp)
    8000115a:	0800                	add	s0,sp,16
  kernel_pagetable = kvmmake();
    8000115c:	f47ff0ef          	jal	800010a2 <kvmmake>
    80001160:	00006797          	auipc	a5,0x6
    80001164:	7ea7b023          	sd	a0,2016(a5) # 80007940 <kernel_pagetable>
}
    80001168:	60a2                	ld	ra,8(sp)
    8000116a:	6402                	ld	s0,0(sp)
    8000116c:	0141                	add	sp,sp,16
    8000116e:	8082                	ret

0000000080001170 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80001170:	715d                	add	sp,sp,-80
    80001172:	e486                	sd	ra,72(sp)
    80001174:	e0a2                	sd	s0,64(sp)
    80001176:	fc26                	sd	s1,56(sp)
    80001178:	f84a                	sd	s2,48(sp)
    8000117a:	f44e                	sd	s3,40(sp)
    8000117c:	f052                	sd	s4,32(sp)
    8000117e:	ec56                	sd	s5,24(sp)
    80001180:	e85a                	sd	s6,16(sp)
    80001182:	e45e                	sd	s7,8(sp)
    80001184:	0880                	add	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001186:	03459793          	sll	a5,a1,0x34
    8000118a:	e795                	bnez	a5,800011b6 <uvmunmap+0x46>
    8000118c:	8a2a                	mv	s4,a0
    8000118e:	892e                	mv	s2,a1
    80001190:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001192:	0632                	sll	a2,a2,0xc
    80001194:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    80001198:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    8000119a:	6b05                	lui	s6,0x1
    8000119c:	0535ea63          	bltu	a1,s3,800011f0 <uvmunmap+0x80>
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
  }
}
    800011a0:	60a6                	ld	ra,72(sp)
    800011a2:	6406                	ld	s0,64(sp)
    800011a4:	74e2                	ld	s1,56(sp)
    800011a6:	7942                	ld	s2,48(sp)
    800011a8:	79a2                	ld	s3,40(sp)
    800011aa:	7a02                	ld	s4,32(sp)
    800011ac:	6ae2                	ld	s5,24(sp)
    800011ae:	6b42                	ld	s6,16(sp)
    800011b0:	6ba2                	ld	s7,8(sp)
    800011b2:	6161                	add	sp,sp,80
    800011b4:	8082                	ret
    panic("uvmunmap: not aligned");
    800011b6:	00006517          	auipc	a0,0x6
    800011ba:	f8250513          	add	a0,a0,-126 # 80007138 <digits+0x100>
    800011be:	da0ff0ef          	jal	8000075e <panic>
      panic("uvmunmap: walk");
    800011c2:	00006517          	auipc	a0,0x6
    800011c6:	f8e50513          	add	a0,a0,-114 # 80007150 <digits+0x118>
    800011ca:	d94ff0ef          	jal	8000075e <panic>
      panic("uvmunmap: not mapped");
    800011ce:	00006517          	auipc	a0,0x6
    800011d2:	f9250513          	add	a0,a0,-110 # 80007160 <digits+0x128>
    800011d6:	d88ff0ef          	jal	8000075e <panic>
      panic("uvmunmap: not a leaf");
    800011da:	00006517          	auipc	a0,0x6
    800011de:	f9e50513          	add	a0,a0,-98 # 80007178 <digits+0x140>
    800011e2:	d7cff0ef          	jal	8000075e <panic>
    *pte = 0;
    800011e6:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800011ea:	995a                	add	s2,s2,s6
    800011ec:	fb397ae3          	bgeu	s2,s3,800011a0 <uvmunmap+0x30>
    if((pte = walk(pagetable, a, 0)) == 0)
    800011f0:	4601                	li	a2,0
    800011f2:	85ca                	mv	a1,s2
    800011f4:	8552                	mv	a0,s4
    800011f6:	cfdff0ef          	jal	80000ef2 <walk>
    800011fa:	84aa                	mv	s1,a0
    800011fc:	d179                	beqz	a0,800011c2 <uvmunmap+0x52>
    if((*pte & PTE_V) == 0)
    800011fe:	6108                	ld	a0,0(a0)
    80001200:	00157793          	and	a5,a0,1
    80001204:	d7e9                	beqz	a5,800011ce <uvmunmap+0x5e>
    if(PTE_FLAGS(*pte) == PTE_V)
    80001206:	3ff57793          	and	a5,a0,1023
    8000120a:	fd7788e3          	beq	a5,s7,800011da <uvmunmap+0x6a>
    if(do_free){
    8000120e:	fc0a8ce3          	beqz	s5,800011e6 <uvmunmap+0x76>
      uint64 pa = PTE2PA(*pte);
    80001212:	8129                	srl	a0,a0,0xa
      kfree((void*)pa);
    80001214:	0532                	sll	a0,a0,0xc
    80001216:	fd8ff0ef          	jal	800009ee <kfree>
    8000121a:	b7f1                	j	800011e6 <uvmunmap+0x76>

000000008000121c <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    8000121c:	1101                	add	sp,sp,-32
    8000121e:	ec06                	sd	ra,24(sp)
    80001220:	e822                	sd	s0,16(sp)
    80001222:	e426                	sd	s1,8(sp)
    80001224:	1000                	add	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    80001226:	8abff0ef          	jal	80000ad0 <kalloc>
    8000122a:	84aa                	mv	s1,a0
  if(pagetable == 0)
    8000122c:	c509                	beqz	a0,80001236 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000122e:	6605                	lui	a2,0x1
    80001230:	4581                	li	a1,0
    80001232:	a43ff0ef          	jal	80000c74 <memset>
  return pagetable;
}
    80001236:	8526                	mv	a0,s1
    80001238:	60e2                	ld	ra,24(sp)
    8000123a:	6442                	ld	s0,16(sp)
    8000123c:	64a2                	ld	s1,8(sp)
    8000123e:	6105                	add	sp,sp,32
    80001240:	8082                	ret

0000000080001242 <uvmfirst>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvmfirst(pagetable_t pagetable, uchar *src, uint sz)
{
    80001242:	7179                	add	sp,sp,-48
    80001244:	f406                	sd	ra,40(sp)
    80001246:	f022                	sd	s0,32(sp)
    80001248:	ec26                	sd	s1,24(sp)
    8000124a:	e84a                	sd	s2,16(sp)
    8000124c:	e44e                	sd	s3,8(sp)
    8000124e:	e052                	sd	s4,0(sp)
    80001250:	1800                	add	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    80001252:	6785                	lui	a5,0x1
    80001254:	04f67063          	bgeu	a2,a5,80001294 <uvmfirst+0x52>
    80001258:	8a2a                	mv	s4,a0
    8000125a:	89ae                	mv	s3,a1
    8000125c:	84b2                	mv	s1,a2
    panic("uvmfirst: more than a page");
  mem = kalloc();
    8000125e:	873ff0ef          	jal	80000ad0 <kalloc>
    80001262:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    80001264:	6605                	lui	a2,0x1
    80001266:	4581                	li	a1,0
    80001268:	a0dff0ef          	jal	80000c74 <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    8000126c:	4779                	li	a4,30
    8000126e:	86ca                	mv	a3,s2
    80001270:	6605                	lui	a2,0x1
    80001272:	4581                	li	a1,0
    80001274:	8552                	mv	a0,s4
    80001276:	d55ff0ef          	jal	80000fca <mappages>
  memmove(mem, src, sz);
    8000127a:	8626                	mv	a2,s1
    8000127c:	85ce                	mv	a1,s3
    8000127e:	854a                	mv	a0,s2
    80001280:	a51ff0ef          	jal	80000cd0 <memmove>
}
    80001284:	70a2                	ld	ra,40(sp)
    80001286:	7402                	ld	s0,32(sp)
    80001288:	64e2                	ld	s1,24(sp)
    8000128a:	6942                	ld	s2,16(sp)
    8000128c:	69a2                	ld	s3,8(sp)
    8000128e:	6a02                	ld	s4,0(sp)
    80001290:	6145                	add	sp,sp,48
    80001292:	8082                	ret
    panic("uvmfirst: more than a page");
    80001294:	00006517          	auipc	a0,0x6
    80001298:	efc50513          	add	a0,a0,-260 # 80007190 <digits+0x158>
    8000129c:	cc2ff0ef          	jal	8000075e <panic>

00000000800012a0 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800012a0:	1101                	add	sp,sp,-32
    800012a2:	ec06                	sd	ra,24(sp)
    800012a4:	e822                	sd	s0,16(sp)
    800012a6:	e426                	sd	s1,8(sp)
    800012a8:	1000                	add	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800012aa:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800012ac:	00b67d63          	bgeu	a2,a1,800012c6 <uvmdealloc+0x26>
    800012b0:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800012b2:	6785                	lui	a5,0x1
    800012b4:	17fd                	add	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012b6:	00f60733          	add	a4,a2,a5
    800012ba:	76fd                	lui	a3,0xfffff
    800012bc:	8f75                	and	a4,a4,a3
    800012be:	97ae                	add	a5,a5,a1
    800012c0:	8ff5                	and	a5,a5,a3
    800012c2:	00f76863          	bltu	a4,a5,800012d2 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800012c6:	8526                	mv	a0,s1
    800012c8:	60e2                	ld	ra,24(sp)
    800012ca:	6442                	ld	s0,16(sp)
    800012cc:	64a2                	ld	s1,8(sp)
    800012ce:	6105                	add	sp,sp,32
    800012d0:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800012d2:	8f99                	sub	a5,a5,a4
    800012d4:	83b1                	srl	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800012d6:	4685                	li	a3,1
    800012d8:	0007861b          	sext.w	a2,a5
    800012dc:	85ba                	mv	a1,a4
    800012de:	e93ff0ef          	jal	80001170 <uvmunmap>
    800012e2:	b7d5                	j	800012c6 <uvmdealloc+0x26>

00000000800012e4 <uvmalloc>:
  if(newsz < oldsz)
    800012e4:	08b66963          	bltu	a2,a1,80001376 <uvmalloc+0x92>
{
    800012e8:	7139                	add	sp,sp,-64
    800012ea:	fc06                	sd	ra,56(sp)
    800012ec:	f822                	sd	s0,48(sp)
    800012ee:	f426                	sd	s1,40(sp)
    800012f0:	f04a                	sd	s2,32(sp)
    800012f2:	ec4e                	sd	s3,24(sp)
    800012f4:	e852                	sd	s4,16(sp)
    800012f6:	e456                	sd	s5,8(sp)
    800012f8:	e05a                	sd	s6,0(sp)
    800012fa:	0080                	add	s0,sp,64
    800012fc:	8aaa                	mv	s5,a0
    800012fe:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001300:	6785                	lui	a5,0x1
    80001302:	17fd                	add	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001304:	95be                	add	a1,a1,a5
    80001306:	77fd                	lui	a5,0xfffff
    80001308:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000130c:	06c9f763          	bgeu	s3,a2,8000137a <uvmalloc+0x96>
    80001310:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001312:	0126eb13          	or	s6,a3,18
    mem = kalloc();
    80001316:	fbaff0ef          	jal	80000ad0 <kalloc>
    8000131a:	84aa                	mv	s1,a0
    if(mem == 0){
    8000131c:	c11d                	beqz	a0,80001342 <uvmalloc+0x5e>
    memset(mem, 0, PGSIZE);
    8000131e:	6605                	lui	a2,0x1
    80001320:	4581                	li	a1,0
    80001322:	953ff0ef          	jal	80000c74 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001326:	875a                	mv	a4,s6
    80001328:	86a6                	mv	a3,s1
    8000132a:	6605                	lui	a2,0x1
    8000132c:	85ca                	mv	a1,s2
    8000132e:	8556                	mv	a0,s5
    80001330:	c9bff0ef          	jal	80000fca <mappages>
    80001334:	e51d                	bnez	a0,80001362 <uvmalloc+0x7e>
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001336:	6785                	lui	a5,0x1
    80001338:	993e                	add	s2,s2,a5
    8000133a:	fd496ee3          	bltu	s2,s4,80001316 <uvmalloc+0x32>
  return newsz;
    8000133e:	8552                	mv	a0,s4
    80001340:	a039                	j	8000134e <uvmalloc+0x6a>
      uvmdealloc(pagetable, a, oldsz);
    80001342:	864e                	mv	a2,s3
    80001344:	85ca                	mv	a1,s2
    80001346:	8556                	mv	a0,s5
    80001348:	f59ff0ef          	jal	800012a0 <uvmdealloc>
      return 0;
    8000134c:	4501                	li	a0,0
}
    8000134e:	70e2                	ld	ra,56(sp)
    80001350:	7442                	ld	s0,48(sp)
    80001352:	74a2                	ld	s1,40(sp)
    80001354:	7902                	ld	s2,32(sp)
    80001356:	69e2                	ld	s3,24(sp)
    80001358:	6a42                	ld	s4,16(sp)
    8000135a:	6aa2                	ld	s5,8(sp)
    8000135c:	6b02                	ld	s6,0(sp)
    8000135e:	6121                	add	sp,sp,64
    80001360:	8082                	ret
      kfree(mem);
    80001362:	8526                	mv	a0,s1
    80001364:	e8aff0ef          	jal	800009ee <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001368:	864e                	mv	a2,s3
    8000136a:	85ca                	mv	a1,s2
    8000136c:	8556                	mv	a0,s5
    8000136e:	f33ff0ef          	jal	800012a0 <uvmdealloc>
      return 0;
    80001372:	4501                	li	a0,0
    80001374:	bfe9                	j	8000134e <uvmalloc+0x6a>
    return oldsz;
    80001376:	852e                	mv	a0,a1
}
    80001378:	8082                	ret
  return newsz;
    8000137a:	8532                	mv	a0,a2
    8000137c:	bfc9                	j	8000134e <uvmalloc+0x6a>

000000008000137e <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    8000137e:	7179                	add	sp,sp,-48
    80001380:	f406                	sd	ra,40(sp)
    80001382:	f022                	sd	s0,32(sp)
    80001384:	ec26                	sd	s1,24(sp)
    80001386:	e84a                	sd	s2,16(sp)
    80001388:	e44e                	sd	s3,8(sp)
    8000138a:	e052                	sd	s4,0(sp)
    8000138c:	1800                	add	s0,sp,48
    8000138e:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    80001390:	84aa                	mv	s1,a0
    80001392:	6905                	lui	s2,0x1
    80001394:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001396:	4985                	li	s3,1
    80001398:	a819                	j	800013ae <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    8000139a:	83a9                	srl	a5,a5,0xa
      freewalk((pagetable_t)child);
    8000139c:	00c79513          	sll	a0,a5,0xc
    800013a0:	fdfff0ef          	jal	8000137e <freewalk>
      pagetable[i] = 0;
    800013a4:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    800013a8:	04a1                	add	s1,s1,8
    800013aa:	01248f63          	beq	s1,s2,800013c8 <freewalk+0x4a>
    pte_t pte = pagetable[i];
    800013ae:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800013b0:	00f7f713          	and	a4,a5,15
    800013b4:	ff3703e3          	beq	a4,s3,8000139a <freewalk+0x1c>
    } else if(pte & PTE_V){
    800013b8:	8b85                	and	a5,a5,1
    800013ba:	d7fd                	beqz	a5,800013a8 <freewalk+0x2a>
      panic("freewalk: leaf");
    800013bc:	00006517          	auipc	a0,0x6
    800013c0:	df450513          	add	a0,a0,-524 # 800071b0 <digits+0x178>
    800013c4:	b9aff0ef          	jal	8000075e <panic>
    }
  }
  kfree((void*)pagetable);
    800013c8:	8552                	mv	a0,s4
    800013ca:	e24ff0ef          	jal	800009ee <kfree>
}
    800013ce:	70a2                	ld	ra,40(sp)
    800013d0:	7402                	ld	s0,32(sp)
    800013d2:	64e2                	ld	s1,24(sp)
    800013d4:	6942                	ld	s2,16(sp)
    800013d6:	69a2                	ld	s3,8(sp)
    800013d8:	6a02                	ld	s4,0(sp)
    800013da:	6145                	add	sp,sp,48
    800013dc:	8082                	ret

00000000800013de <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800013de:	1101                	add	sp,sp,-32
    800013e0:	ec06                	sd	ra,24(sp)
    800013e2:	e822                	sd	s0,16(sp)
    800013e4:	e426                	sd	s1,8(sp)
    800013e6:	1000                	add	s0,sp,32
    800013e8:	84aa                	mv	s1,a0
  if(sz > 0)
    800013ea:	e989                	bnez	a1,800013fc <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    800013ec:	8526                	mv	a0,s1
    800013ee:	f91ff0ef          	jal	8000137e <freewalk>
}
    800013f2:	60e2                	ld	ra,24(sp)
    800013f4:	6442                	ld	s0,16(sp)
    800013f6:	64a2                	ld	s1,8(sp)
    800013f8:	6105                	add	sp,sp,32
    800013fa:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800013fc:	6785                	lui	a5,0x1
    800013fe:	17fd                	add	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001400:	95be                	add	a1,a1,a5
    80001402:	4685                	li	a3,1
    80001404:	00c5d613          	srl	a2,a1,0xc
    80001408:	4581                	li	a1,0
    8000140a:	d67ff0ef          	jal	80001170 <uvmunmap>
    8000140e:	bff9                	j	800013ec <uvmfree+0xe>

0000000080001410 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    80001410:	c65d                	beqz	a2,800014be <uvmcopy+0xae>
{
    80001412:	715d                	add	sp,sp,-80
    80001414:	e486                	sd	ra,72(sp)
    80001416:	e0a2                	sd	s0,64(sp)
    80001418:	fc26                	sd	s1,56(sp)
    8000141a:	f84a                	sd	s2,48(sp)
    8000141c:	f44e                	sd	s3,40(sp)
    8000141e:	f052                	sd	s4,32(sp)
    80001420:	ec56                	sd	s5,24(sp)
    80001422:	e85a                	sd	s6,16(sp)
    80001424:	e45e                	sd	s7,8(sp)
    80001426:	0880                	add	s0,sp,80
    80001428:	8b2a                	mv	s6,a0
    8000142a:	8aae                	mv	s5,a1
    8000142c:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    8000142e:	4981                	li	s3,0
    if((pte = walk(old, i, 0)) == 0)
    80001430:	4601                	li	a2,0
    80001432:	85ce                	mv	a1,s3
    80001434:	855a                	mv	a0,s6
    80001436:	abdff0ef          	jal	80000ef2 <walk>
    8000143a:	c121                	beqz	a0,8000147a <uvmcopy+0x6a>
      panic("uvmcopy: pte should exist");
    if((*pte & PTE_V) == 0)
    8000143c:	6118                	ld	a4,0(a0)
    8000143e:	00177793          	and	a5,a4,1
    80001442:	c3b1                	beqz	a5,80001486 <uvmcopy+0x76>
      panic("uvmcopy: page not present");
    pa = PTE2PA(*pte);
    80001444:	00a75593          	srl	a1,a4,0xa
    80001448:	00c59b93          	sll	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    8000144c:	3ff77493          	and	s1,a4,1023
    if((mem = kalloc()) == 0)
    80001450:	e80ff0ef          	jal	80000ad0 <kalloc>
    80001454:	892a                	mv	s2,a0
    80001456:	c129                	beqz	a0,80001498 <uvmcopy+0x88>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    80001458:	6605                	lui	a2,0x1
    8000145a:	85de                	mv	a1,s7
    8000145c:	875ff0ef          	jal	80000cd0 <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    80001460:	8726                	mv	a4,s1
    80001462:	86ca                	mv	a3,s2
    80001464:	6605                	lui	a2,0x1
    80001466:	85ce                	mv	a1,s3
    80001468:	8556                	mv	a0,s5
    8000146a:	b61ff0ef          	jal	80000fca <mappages>
    8000146e:	e115                	bnez	a0,80001492 <uvmcopy+0x82>
  for(i = 0; i < sz; i += PGSIZE){
    80001470:	6785                	lui	a5,0x1
    80001472:	99be                	add	s3,s3,a5
    80001474:	fb49eee3          	bltu	s3,s4,80001430 <uvmcopy+0x20>
    80001478:	a805                	j	800014a8 <uvmcopy+0x98>
      panic("uvmcopy: pte should exist");
    8000147a:	00006517          	auipc	a0,0x6
    8000147e:	d4650513          	add	a0,a0,-698 # 800071c0 <digits+0x188>
    80001482:	adcff0ef          	jal	8000075e <panic>
      panic("uvmcopy: page not present");
    80001486:	00006517          	auipc	a0,0x6
    8000148a:	d5a50513          	add	a0,a0,-678 # 800071e0 <digits+0x1a8>
    8000148e:	ad0ff0ef          	jal	8000075e <panic>
      kfree(mem);
    80001492:	854a                	mv	a0,s2
    80001494:	d5aff0ef          	jal	800009ee <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001498:	4685                	li	a3,1
    8000149a:	00c9d613          	srl	a2,s3,0xc
    8000149e:	4581                	li	a1,0
    800014a0:	8556                	mv	a0,s5
    800014a2:	ccfff0ef          	jal	80001170 <uvmunmap>
  return -1;
    800014a6:	557d                	li	a0,-1
}
    800014a8:	60a6                	ld	ra,72(sp)
    800014aa:	6406                	ld	s0,64(sp)
    800014ac:	74e2                	ld	s1,56(sp)
    800014ae:	7942                	ld	s2,48(sp)
    800014b0:	79a2                	ld	s3,40(sp)
    800014b2:	7a02                	ld	s4,32(sp)
    800014b4:	6ae2                	ld	s5,24(sp)
    800014b6:	6b42                	ld	s6,16(sp)
    800014b8:	6ba2                	ld	s7,8(sp)
    800014ba:	6161                	add	sp,sp,80
    800014bc:	8082                	ret
  return 0;
    800014be:	4501                	li	a0,0
}
    800014c0:	8082                	ret

00000000800014c2 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800014c2:	1141                	add	sp,sp,-16
    800014c4:	e406                	sd	ra,8(sp)
    800014c6:	e022                	sd	s0,0(sp)
    800014c8:	0800                	add	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    800014ca:	4601                	li	a2,0
    800014cc:	a27ff0ef          	jal	80000ef2 <walk>
  if(pte == 0)
    800014d0:	c901                	beqz	a0,800014e0 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800014d2:	611c                	ld	a5,0(a0)
    800014d4:	9bbd                	and	a5,a5,-17
    800014d6:	e11c                	sd	a5,0(a0)
}
    800014d8:	60a2                	ld	ra,8(sp)
    800014da:	6402                	ld	s0,0(sp)
    800014dc:	0141                	add	sp,sp,16
    800014de:	8082                	ret
    panic("uvmclear");
    800014e0:	00006517          	auipc	a0,0x6
    800014e4:	d2050513          	add	a0,a0,-736 # 80007200 <digits+0x1c8>
    800014e8:	a76ff0ef          	jal	8000075e <panic>

00000000800014ec <copyout>:
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;
  pte_t *pte;

  while(len > 0){
    800014ec:	c6c9                	beqz	a3,80001576 <copyout+0x8a>
{
    800014ee:	711d                	add	sp,sp,-96
    800014f0:	ec86                	sd	ra,88(sp)
    800014f2:	e8a2                	sd	s0,80(sp)
    800014f4:	e4a6                	sd	s1,72(sp)
    800014f6:	e0ca                	sd	s2,64(sp)
    800014f8:	fc4e                	sd	s3,56(sp)
    800014fa:	f852                	sd	s4,48(sp)
    800014fc:	f456                	sd	s5,40(sp)
    800014fe:	f05a                	sd	s6,32(sp)
    80001500:	ec5e                	sd	s7,24(sp)
    80001502:	e862                	sd	s8,16(sp)
    80001504:	e466                	sd	s9,8(sp)
    80001506:	e06a                	sd	s10,0(sp)
    80001508:	1080                	add	s0,sp,96
    8000150a:	8baa                	mv	s7,a0
    8000150c:	8aae                	mv	s5,a1
    8000150e:	8b32                	mv	s6,a2
    80001510:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    80001512:	74fd                	lui	s1,0xfffff
    80001514:	8ced                	and	s1,s1,a1
    if(va0 >= MAXVA)
    80001516:	57fd                	li	a5,-1
    80001518:	83e9                	srl	a5,a5,0x1a
    8000151a:	0697e063          	bltu	a5,s1,8000157a <copyout+0x8e>
      return -1;
    pte = walk(pagetable, va0, 0);
    if(pte == 0 || (*pte & PTE_V) == 0 || (*pte & PTE_U) == 0 ||
    8000151e:	4cd5                	li	s9,21
    80001520:	6d05                	lui	s10,0x1
    if(va0 >= MAXVA)
    80001522:	8c3e                	mv	s8,a5
    80001524:	a025                	j	8000154c <copyout+0x60>
       (*pte & PTE_W) == 0)
      return -1;
    pa0 = PTE2PA(*pte);
    80001526:	83a9                	srl	a5,a5,0xa
    80001528:	07b2                	sll	a5,a5,0xc
    n = PGSIZE - (dstva - va0);
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    8000152a:	409a8533          	sub	a0,s5,s1
    8000152e:	0009061b          	sext.w	a2,s2
    80001532:	85da                	mv	a1,s6
    80001534:	953e                	add	a0,a0,a5
    80001536:	f9aff0ef          	jal	80000cd0 <memmove>

    len -= n;
    8000153a:	412989b3          	sub	s3,s3,s2
    src += n;
    8000153e:	9b4a                	add	s6,s6,s2
  while(len > 0){
    80001540:	02098963          	beqz	s3,80001572 <copyout+0x86>
    if(va0 >= MAXVA)
    80001544:	034c6d63          	bltu	s8,s4,8000157e <copyout+0x92>
    va0 = PGROUNDDOWN(dstva);
    80001548:	84d2                	mv	s1,s4
    dstva = va0 + PGSIZE;
    8000154a:	8ad2                	mv	s5,s4
    pte = walk(pagetable, va0, 0);
    8000154c:	4601                	li	a2,0
    8000154e:	85a6                	mv	a1,s1
    80001550:	855e                	mv	a0,s7
    80001552:	9a1ff0ef          	jal	80000ef2 <walk>
    if(pte == 0 || (*pte & PTE_V) == 0 || (*pte & PTE_U) == 0 ||
    80001556:	c515                	beqz	a0,80001582 <copyout+0x96>
    80001558:	611c                	ld	a5,0(a0)
    8000155a:	0157f713          	and	a4,a5,21
    8000155e:	05971163          	bne	a4,s9,800015a0 <copyout+0xb4>
    n = PGSIZE - (dstva - va0);
    80001562:	01a48a33          	add	s4,s1,s10
    80001566:	415a0933          	sub	s2,s4,s5
    8000156a:	fb29fee3          	bgeu	s3,s2,80001526 <copyout+0x3a>
    8000156e:	894e                	mv	s2,s3
    80001570:	bf5d                	j	80001526 <copyout+0x3a>
  }
  return 0;
    80001572:	4501                	li	a0,0
    80001574:	a801                	j	80001584 <copyout+0x98>
    80001576:	4501                	li	a0,0
}
    80001578:	8082                	ret
      return -1;
    8000157a:	557d                	li	a0,-1
    8000157c:	a021                	j	80001584 <copyout+0x98>
    8000157e:	557d                	li	a0,-1
    80001580:	a011                	j	80001584 <copyout+0x98>
      return -1;
    80001582:	557d                	li	a0,-1
}
    80001584:	60e6                	ld	ra,88(sp)
    80001586:	6446                	ld	s0,80(sp)
    80001588:	64a6                	ld	s1,72(sp)
    8000158a:	6906                	ld	s2,64(sp)
    8000158c:	79e2                	ld	s3,56(sp)
    8000158e:	7a42                	ld	s4,48(sp)
    80001590:	7aa2                	ld	s5,40(sp)
    80001592:	7b02                	ld	s6,32(sp)
    80001594:	6be2                	ld	s7,24(sp)
    80001596:	6c42                	ld	s8,16(sp)
    80001598:	6ca2                	ld	s9,8(sp)
    8000159a:	6d02                	ld	s10,0(sp)
    8000159c:	6125                	add	sp,sp,96
    8000159e:	8082                	ret
      return -1;
    800015a0:	557d                	li	a0,-1
    800015a2:	b7cd                	j	80001584 <copyout+0x98>

00000000800015a4 <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    800015a4:	c6a5                	beqz	a3,8000160c <copyin+0x68>
{
    800015a6:	715d                	add	sp,sp,-80
    800015a8:	e486                	sd	ra,72(sp)
    800015aa:	e0a2                	sd	s0,64(sp)
    800015ac:	fc26                	sd	s1,56(sp)
    800015ae:	f84a                	sd	s2,48(sp)
    800015b0:	f44e                	sd	s3,40(sp)
    800015b2:	f052                	sd	s4,32(sp)
    800015b4:	ec56                	sd	s5,24(sp)
    800015b6:	e85a                	sd	s6,16(sp)
    800015b8:	e45e                	sd	s7,8(sp)
    800015ba:	e062                	sd	s8,0(sp)
    800015bc:	0880                	add	s0,sp,80
    800015be:	8b2a                	mv	s6,a0
    800015c0:	8a2e                	mv	s4,a1
    800015c2:	8c32                	mv	s8,a2
    800015c4:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    800015c6:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    800015c8:	6a85                	lui	s5,0x1
    800015ca:	a00d                	j	800015ec <copyin+0x48>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800015cc:	018505b3          	add	a1,a0,s8
    800015d0:	0004861b          	sext.w	a2,s1
    800015d4:	412585b3          	sub	a1,a1,s2
    800015d8:	8552                	mv	a0,s4
    800015da:	ef6ff0ef          	jal	80000cd0 <memmove>

    len -= n;
    800015de:	409989b3          	sub	s3,s3,s1
    dst += n;
    800015e2:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    800015e4:	01590c33          	add	s8,s2,s5
  while(len > 0){
    800015e8:	02098063          	beqz	s3,80001608 <copyin+0x64>
    va0 = PGROUNDDOWN(srcva);
    800015ec:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    800015f0:	85ca                	mv	a1,s2
    800015f2:	855a                	mv	a0,s6
    800015f4:	999ff0ef          	jal	80000f8c <walkaddr>
    if(pa0 == 0)
    800015f8:	cd01                	beqz	a0,80001610 <copyin+0x6c>
    n = PGSIZE - (srcva - va0);
    800015fa:	418904b3          	sub	s1,s2,s8
    800015fe:	94d6                	add	s1,s1,s5
    80001600:	fc99f6e3          	bgeu	s3,s1,800015cc <copyin+0x28>
    80001604:	84ce                	mv	s1,s3
    80001606:	b7d9                	j	800015cc <copyin+0x28>
  }
  return 0;
    80001608:	4501                	li	a0,0
    8000160a:	a021                	j	80001612 <copyin+0x6e>
    8000160c:	4501                	li	a0,0
}
    8000160e:	8082                	ret
      return -1;
    80001610:	557d                	li	a0,-1
}
    80001612:	60a6                	ld	ra,72(sp)
    80001614:	6406                	ld	s0,64(sp)
    80001616:	74e2                	ld	s1,56(sp)
    80001618:	7942                	ld	s2,48(sp)
    8000161a:	79a2                	ld	s3,40(sp)
    8000161c:	7a02                	ld	s4,32(sp)
    8000161e:	6ae2                	ld	s5,24(sp)
    80001620:	6b42                	ld	s6,16(sp)
    80001622:	6ba2                	ld	s7,8(sp)
    80001624:	6c02                	ld	s8,0(sp)
    80001626:	6161                	add	sp,sp,80
    80001628:	8082                	ret

000000008000162a <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    8000162a:	c2cd                	beqz	a3,800016cc <copyinstr+0xa2>
{
    8000162c:	715d                	add	sp,sp,-80
    8000162e:	e486                	sd	ra,72(sp)
    80001630:	e0a2                	sd	s0,64(sp)
    80001632:	fc26                	sd	s1,56(sp)
    80001634:	f84a                	sd	s2,48(sp)
    80001636:	f44e                	sd	s3,40(sp)
    80001638:	f052                	sd	s4,32(sp)
    8000163a:	ec56                	sd	s5,24(sp)
    8000163c:	e85a                	sd	s6,16(sp)
    8000163e:	e45e                	sd	s7,8(sp)
    80001640:	0880                	add	s0,sp,80
    80001642:	8a2a                	mv	s4,a0
    80001644:	8b2e                	mv	s6,a1
    80001646:	8bb2                	mv	s7,a2
    80001648:	84b6                	mv	s1,a3
    va0 = PGROUNDDOWN(srcva);
    8000164a:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000164c:	6985                	lui	s3,0x1
    8000164e:	a02d                	j	80001678 <copyinstr+0x4e>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    80001650:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    80001654:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001656:	37fd                	addw	a5,a5,-1
    80001658:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    8000165c:	60a6                	ld	ra,72(sp)
    8000165e:	6406                	ld	s0,64(sp)
    80001660:	74e2                	ld	s1,56(sp)
    80001662:	7942                	ld	s2,48(sp)
    80001664:	79a2                	ld	s3,40(sp)
    80001666:	7a02                	ld	s4,32(sp)
    80001668:	6ae2                	ld	s5,24(sp)
    8000166a:	6b42                	ld	s6,16(sp)
    8000166c:	6ba2                	ld	s7,8(sp)
    8000166e:	6161                	add	sp,sp,80
    80001670:	8082                	ret
    srcva = va0 + PGSIZE;
    80001672:	01390bb3          	add	s7,s2,s3
  while(got_null == 0 && max > 0){
    80001676:	c4b9                	beqz	s1,800016c4 <copyinstr+0x9a>
    va0 = PGROUNDDOWN(srcva);
    80001678:	015bf933          	and	s2,s7,s5
    pa0 = walkaddr(pagetable, va0);
    8000167c:	85ca                	mv	a1,s2
    8000167e:	8552                	mv	a0,s4
    80001680:	90dff0ef          	jal	80000f8c <walkaddr>
    if(pa0 == 0)
    80001684:	c131                	beqz	a0,800016c8 <copyinstr+0x9e>
    n = PGSIZE - (srcva - va0);
    80001686:	417906b3          	sub	a3,s2,s7
    8000168a:	96ce                	add	a3,a3,s3
    8000168c:	00d4f363          	bgeu	s1,a3,80001692 <copyinstr+0x68>
    80001690:	86a6                	mv	a3,s1
    char *p = (char *) (pa0 + (srcva - va0));
    80001692:	955e                	add	a0,a0,s7
    80001694:	41250533          	sub	a0,a0,s2
    while(n > 0){
    80001698:	dee9                	beqz	a3,80001672 <copyinstr+0x48>
    8000169a:	87da                	mv	a5,s6
    8000169c:	885a                	mv	a6,s6
      if(*p == '\0'){
    8000169e:	41650633          	sub	a2,a0,s6
    while(n > 0){
    800016a2:	96da                	add	a3,a3,s6
    800016a4:	85be                	mv	a1,a5
      if(*p == '\0'){
    800016a6:	00f60733          	add	a4,a2,a5
    800016aa:	00074703          	lbu	a4,0(a4)
    800016ae:	d34d                	beqz	a4,80001650 <copyinstr+0x26>
        *dst = *p;
    800016b0:	00e78023          	sb	a4,0(a5)
      dst++;
    800016b4:	0785                	add	a5,a5,1
    while(n > 0){
    800016b6:	fed797e3          	bne	a5,a3,800016a4 <copyinstr+0x7a>
    800016ba:	14fd                	add	s1,s1,-1 # ffffffffffffefff <end+0xffffffff7ffde32f>
    800016bc:	94c2                	add	s1,s1,a6
      --max;
    800016be:	8c8d                	sub	s1,s1,a1
      dst++;
    800016c0:	8b3e                	mv	s6,a5
    800016c2:	bf45                	j	80001672 <copyinstr+0x48>
    800016c4:	4781                	li	a5,0
    800016c6:	bf41                	j	80001656 <copyinstr+0x2c>
      return -1;
    800016c8:	557d                	li	a0,-1
    800016ca:	bf49                	j	8000165c <copyinstr+0x32>
  int got_null = 0;
    800016cc:	4781                	li	a5,0
  if(got_null){
    800016ce:	37fd                	addw	a5,a5,-1
    800016d0:	0007851b          	sext.w	a0,a5
}
    800016d4:	8082                	ret

00000000800016d6 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800016d6:	7139                	add	sp,sp,-64
    800016d8:	fc06                	sd	ra,56(sp)
    800016da:	f822                	sd	s0,48(sp)
    800016dc:	f426                	sd	s1,40(sp)
    800016de:	f04a                	sd	s2,32(sp)
    800016e0:	ec4e                	sd	s3,24(sp)
    800016e2:	e852                	sd	s4,16(sp)
    800016e4:	e456                	sd	s5,8(sp)
    800016e6:	e05a                	sd	s6,0(sp)
    800016e8:	0080                	add	s0,sp,64
    800016ea:	89aa                	mv	s3,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    800016ec:	0000f497          	auipc	s1,0xf
    800016f0:	80448493          	add	s1,s1,-2044 # 8000fef0 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    800016f4:	8b26                	mv	s6,s1
    800016f6:	00006a97          	auipc	s5,0x6
    800016fa:	90aa8a93          	add	s5,s5,-1782 # 80007000 <etext>
    800016fe:	04000937          	lui	s2,0x4000
    80001702:	197d                	add	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001704:	0932                	sll	s2,s2,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001706:	00014a17          	auipc	s4,0x14
    8000170a:	1eaa0a13          	add	s4,s4,490 # 800158f0 <tickslock>
    char *pa = kalloc();
    8000170e:	bc2ff0ef          	jal	80000ad0 <kalloc>
    80001712:	862a                	mv	a2,a0
    if(pa == 0)
    80001714:	c121                	beqz	a0,80001754 <proc_mapstacks+0x7e>
    uint64 va = KSTACK((int) (p - proc));
    80001716:	416485b3          	sub	a1,s1,s6
    8000171a:	858d                	sra	a1,a1,0x3
    8000171c:	000ab783          	ld	a5,0(s5)
    80001720:	02f585b3          	mul	a1,a1,a5
    80001724:	2585                	addw	a1,a1,1
    80001726:	00d5959b          	sllw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000172a:	4719                	li	a4,6
    8000172c:	6685                	lui	a3,0x1
    8000172e:	40b905b3          	sub	a1,s2,a1
    80001732:	854e                	mv	a0,s3
    80001734:	947ff0ef          	jal	8000107a <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001738:	16848493          	add	s1,s1,360
    8000173c:	fd4499e3          	bne	s1,s4,8000170e <proc_mapstacks+0x38>
  }
}
    80001740:	70e2                	ld	ra,56(sp)
    80001742:	7442                	ld	s0,48(sp)
    80001744:	74a2                	ld	s1,40(sp)
    80001746:	7902                	ld	s2,32(sp)
    80001748:	69e2                	ld	s3,24(sp)
    8000174a:	6a42                	ld	s4,16(sp)
    8000174c:	6aa2                	ld	s5,8(sp)
    8000174e:	6b02                	ld	s6,0(sp)
    80001750:	6121                	add	sp,sp,64
    80001752:	8082                	ret
      panic("kalloc");
    80001754:	00006517          	auipc	a0,0x6
    80001758:	abc50513          	add	a0,a0,-1348 # 80007210 <digits+0x1d8>
    8000175c:	802ff0ef          	jal	8000075e <panic>

0000000080001760 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001760:	7139                	add	sp,sp,-64
    80001762:	fc06                	sd	ra,56(sp)
    80001764:	f822                	sd	s0,48(sp)
    80001766:	f426                	sd	s1,40(sp)
    80001768:	f04a                	sd	s2,32(sp)
    8000176a:	ec4e                	sd	s3,24(sp)
    8000176c:	e852                	sd	s4,16(sp)
    8000176e:	e456                	sd	s5,8(sp)
    80001770:	e05a                	sd	s6,0(sp)
    80001772:	0080                	add	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001774:	00006597          	auipc	a1,0x6
    80001778:	aa458593          	add	a1,a1,-1372 # 80007218 <digits+0x1e0>
    8000177c:	0000e517          	auipc	a0,0xe
    80001780:	30450513          	add	a0,a0,772 # 8000fa80 <pid_lock>
    80001784:	b9cff0ef          	jal	80000b20 <initlock>
  initlock(&wait_lock, "wait_lock");
    80001788:	00006597          	auipc	a1,0x6
    8000178c:	a9858593          	add	a1,a1,-1384 # 80007220 <digits+0x1e8>
    80001790:	0000e517          	auipc	a0,0xe
    80001794:	30850513          	add	a0,a0,776 # 8000fa98 <wait_lock>
    80001798:	b88ff0ef          	jal	80000b20 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000179c:	0000e497          	auipc	s1,0xe
    800017a0:	75448493          	add	s1,s1,1876 # 8000fef0 <proc>
      initlock(&p->lock, "proc");
    800017a4:	00006b17          	auipc	s6,0x6
    800017a8:	a8cb0b13          	add	s6,s6,-1396 # 80007230 <digits+0x1f8>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    800017ac:	8aa6                	mv	s5,s1
    800017ae:	00006a17          	auipc	s4,0x6
    800017b2:	852a0a13          	add	s4,s4,-1966 # 80007000 <etext>
    800017b6:	04000937          	lui	s2,0x4000
    800017ba:	197d                	add	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    800017bc:	0932                	sll	s2,s2,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    800017be:	00014997          	auipc	s3,0x14
    800017c2:	13298993          	add	s3,s3,306 # 800158f0 <tickslock>
      initlock(&p->lock, "proc");
    800017c6:	85da                	mv	a1,s6
    800017c8:	8526                	mv	a0,s1
    800017ca:	b56ff0ef          	jal	80000b20 <initlock>
      p->state = UNUSED;
    800017ce:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    800017d2:	415487b3          	sub	a5,s1,s5
    800017d6:	878d                	sra	a5,a5,0x3
    800017d8:	000a3703          	ld	a4,0(s4)
    800017dc:	02e787b3          	mul	a5,a5,a4
    800017e0:	2785                	addw	a5,a5,1
    800017e2:	00d7979b          	sllw	a5,a5,0xd
    800017e6:	40f907b3          	sub	a5,s2,a5
    800017ea:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    800017ec:	16848493          	add	s1,s1,360
    800017f0:	fd349be3          	bne	s1,s3,800017c6 <procinit+0x66>
  }
}
    800017f4:	70e2                	ld	ra,56(sp)
    800017f6:	7442                	ld	s0,48(sp)
    800017f8:	74a2                	ld	s1,40(sp)
    800017fa:	7902                	ld	s2,32(sp)
    800017fc:	69e2                	ld	s3,24(sp)
    800017fe:	6a42                	ld	s4,16(sp)
    80001800:	6aa2                	ld	s5,8(sp)
    80001802:	6b02                	ld	s6,0(sp)
    80001804:	6121                	add	sp,sp,64
    80001806:	8082                	ret

0000000080001808 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001808:	1141                	add	sp,sp,-16
    8000180a:	e422                	sd	s0,8(sp)
    8000180c:	0800                	add	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    8000180e:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001810:	2501                	sext.w	a0,a0
    80001812:	6422                	ld	s0,8(sp)
    80001814:	0141                	add	sp,sp,16
    80001816:	8082                	ret

0000000080001818 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80001818:	1141                	add	sp,sp,-16
    8000181a:	e422                	sd	s0,8(sp)
    8000181c:	0800                	add	s0,sp,16
    8000181e:	8712                	mv	a4,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001820:	2701                	sext.w	a4,a4
    80001822:	00471793          	sll	a5,a4,0x4
    80001826:	97ba                	add	a5,a5,a4
    80001828:	078e                	sll	a5,a5,0x3
  return c;
}
    8000182a:	0000e517          	auipc	a0,0xe
    8000182e:	28650513          	add	a0,a0,646 # 8000fab0 <cpus>
    80001832:	953e                	add	a0,a0,a5
    80001834:	6422                	ld	s0,8(sp)
    80001836:	0141                	add	sp,sp,16
    80001838:	8082                	ret

000000008000183a <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    8000183a:	1101                	add	sp,sp,-32
    8000183c:	ec06                	sd	ra,24(sp)
    8000183e:	e822                	sd	s0,16(sp)
    80001840:	e426                	sd	s1,8(sp)
    80001842:	1000                	add	s0,sp,32
  push_off();
    80001844:	b1cff0ef          	jal	80000b60 <push_off>
    80001848:	8712                	mv	a4,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    8000184a:	2701                	sext.w	a4,a4
    8000184c:	00471793          	sll	a5,a4,0x4
    80001850:	97ba                	add	a5,a5,a4
    80001852:	078e                	sll	a5,a5,0x3
    80001854:	0000e717          	auipc	a4,0xe
    80001858:	22c70713          	add	a4,a4,556 # 8000fa80 <pid_lock>
    8000185c:	97ba                	add	a5,a5,a4
    8000185e:	7b84                	ld	s1,48(a5)
  pop_off();
    80001860:	b84ff0ef          	jal	80000be4 <pop_off>
  return p;
}
    80001864:	8526                	mv	a0,s1
    80001866:	60e2                	ld	ra,24(sp)
    80001868:	6442                	ld	s0,16(sp)
    8000186a:	64a2                	ld	s1,8(sp)
    8000186c:	6105                	add	sp,sp,32
    8000186e:	8082                	ret

0000000080001870 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001870:	1141                	add	sp,sp,-16
    80001872:	e406                	sd	ra,8(sp)
    80001874:	e022                	sd	s0,0(sp)
    80001876:	0800                	add	s0,sp,16
  static int first = 1;

  // Still holding p->lock from scheduler.
  release(&myproc()->lock);
    80001878:	fc3ff0ef          	jal	8000183a <myproc>
    8000187c:	bbcff0ef          	jal	80000c38 <release>

  if (first) {
    80001880:	00006797          	auipc	a5,0x6
    80001884:	0507a783          	lw	a5,80(a5) # 800078d0 <first.1>
    80001888:	e799                	bnez	a5,80001896 <forkret+0x26>
    first = 0;
    // ensure other cores see first=0.
    __sync_synchronize();
  }

  usertrapret();
    8000188a:	305000ef          	jal	8000238e <usertrapret>
}
    8000188e:	60a2                	ld	ra,8(sp)
    80001890:	6402                	ld	s0,0(sp)
    80001892:	0141                	add	sp,sp,16
    80001894:	8082                	ret
    fsinit(ROOTDEV);
    80001896:	4505                	li	a0,1
    80001898:	740010ef          	jal	80002fd8 <fsinit>
    first = 0;
    8000189c:	00006797          	auipc	a5,0x6
    800018a0:	0207aa23          	sw	zero,52(a5) # 800078d0 <first.1>
    __sync_synchronize();
    800018a4:	0ff0000f          	fence
    800018a8:	b7cd                	j	8000188a <forkret+0x1a>

00000000800018aa <allocpid>:
{
    800018aa:	1101                	add	sp,sp,-32
    800018ac:	ec06                	sd	ra,24(sp)
    800018ae:	e822                	sd	s0,16(sp)
    800018b0:	e426                	sd	s1,8(sp)
    800018b2:	e04a                	sd	s2,0(sp)
    800018b4:	1000                	add	s0,sp,32
  acquire(&pid_lock);
    800018b6:	0000e917          	auipc	s2,0xe
    800018ba:	1ca90913          	add	s2,s2,458 # 8000fa80 <pid_lock>
    800018be:	854a                	mv	a0,s2
    800018c0:	ae0ff0ef          	jal	80000ba0 <acquire>
  pid = nextpid;
    800018c4:	00006797          	auipc	a5,0x6
    800018c8:	01078793          	add	a5,a5,16 # 800078d4 <nextpid>
    800018cc:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    800018ce:	0014871b          	addw	a4,s1,1
    800018d2:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    800018d4:	854a                	mv	a0,s2
    800018d6:	b62ff0ef          	jal	80000c38 <release>
}
    800018da:	8526                	mv	a0,s1
    800018dc:	60e2                	ld	ra,24(sp)
    800018de:	6442                	ld	s0,16(sp)
    800018e0:	64a2                	ld	s1,8(sp)
    800018e2:	6902                	ld	s2,0(sp)
    800018e4:	6105                	add	sp,sp,32
    800018e6:	8082                	ret

00000000800018e8 <proc_pagetable>:
{
    800018e8:	1101                	add	sp,sp,-32
    800018ea:	ec06                	sd	ra,24(sp)
    800018ec:	e822                	sd	s0,16(sp)
    800018ee:	e426                	sd	s1,8(sp)
    800018f0:	e04a                	sd	s2,0(sp)
    800018f2:	1000                	add	s0,sp,32
    800018f4:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    800018f6:	927ff0ef          	jal	8000121c <uvmcreate>
    800018fa:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800018fc:	cd05                	beqz	a0,80001934 <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    800018fe:	4729                	li	a4,10
    80001900:	00004697          	auipc	a3,0x4
    80001904:	70068693          	add	a3,a3,1792 # 80006000 <_trampoline>
    80001908:	6605                	lui	a2,0x1
    8000190a:	040005b7          	lui	a1,0x4000
    8000190e:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001910:	05b2                	sll	a1,a1,0xc
    80001912:	eb8ff0ef          	jal	80000fca <mappages>
    80001916:	02054663          	bltz	a0,80001942 <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    8000191a:	4719                	li	a4,6
    8000191c:	05893683          	ld	a3,88(s2)
    80001920:	6605                	lui	a2,0x1
    80001922:	020005b7          	lui	a1,0x2000
    80001926:	15fd                	add	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001928:	05b6                	sll	a1,a1,0xd
    8000192a:	8526                	mv	a0,s1
    8000192c:	e9eff0ef          	jal	80000fca <mappages>
    80001930:	00054f63          	bltz	a0,8000194e <proc_pagetable+0x66>
}
    80001934:	8526                	mv	a0,s1
    80001936:	60e2                	ld	ra,24(sp)
    80001938:	6442                	ld	s0,16(sp)
    8000193a:	64a2                	ld	s1,8(sp)
    8000193c:	6902                	ld	s2,0(sp)
    8000193e:	6105                	add	sp,sp,32
    80001940:	8082                	ret
    uvmfree(pagetable, 0);
    80001942:	4581                	li	a1,0
    80001944:	8526                	mv	a0,s1
    80001946:	a99ff0ef          	jal	800013de <uvmfree>
    return 0;
    8000194a:	4481                	li	s1,0
    8000194c:	b7e5                	j	80001934 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    8000194e:	4681                	li	a3,0
    80001950:	4605                	li	a2,1
    80001952:	040005b7          	lui	a1,0x4000
    80001956:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001958:	05b2                	sll	a1,a1,0xc
    8000195a:	8526                	mv	a0,s1
    8000195c:	815ff0ef          	jal	80001170 <uvmunmap>
    uvmfree(pagetable, 0);
    80001960:	4581                	li	a1,0
    80001962:	8526                	mv	a0,s1
    80001964:	a7bff0ef          	jal	800013de <uvmfree>
    return 0;
    80001968:	4481                	li	s1,0
    8000196a:	b7e9                	j	80001934 <proc_pagetable+0x4c>

000000008000196c <proc_freepagetable>:
{
    8000196c:	1101                	add	sp,sp,-32
    8000196e:	ec06                	sd	ra,24(sp)
    80001970:	e822                	sd	s0,16(sp)
    80001972:	e426                	sd	s1,8(sp)
    80001974:	e04a                	sd	s2,0(sp)
    80001976:	1000                	add	s0,sp,32
    80001978:	84aa                	mv	s1,a0
    8000197a:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    8000197c:	4681                	li	a3,0
    8000197e:	4605                	li	a2,1
    80001980:	040005b7          	lui	a1,0x4000
    80001984:	15fd                	add	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001986:	05b2                	sll	a1,a1,0xc
    80001988:	fe8ff0ef          	jal	80001170 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    8000198c:	4681                	li	a3,0
    8000198e:	4605                	li	a2,1
    80001990:	020005b7          	lui	a1,0x2000
    80001994:	15fd                	add	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001996:	05b6                	sll	a1,a1,0xd
    80001998:	8526                	mv	a0,s1
    8000199a:	fd6ff0ef          	jal	80001170 <uvmunmap>
  uvmfree(pagetable, sz);
    8000199e:	85ca                	mv	a1,s2
    800019a0:	8526                	mv	a0,s1
    800019a2:	a3dff0ef          	jal	800013de <uvmfree>
}
    800019a6:	60e2                	ld	ra,24(sp)
    800019a8:	6442                	ld	s0,16(sp)
    800019aa:	64a2                	ld	s1,8(sp)
    800019ac:	6902                	ld	s2,0(sp)
    800019ae:	6105                	add	sp,sp,32
    800019b0:	8082                	ret

00000000800019b2 <freeproc>:
{
    800019b2:	1101                	add	sp,sp,-32
    800019b4:	ec06                	sd	ra,24(sp)
    800019b6:	e822                	sd	s0,16(sp)
    800019b8:	e426                	sd	s1,8(sp)
    800019ba:	1000                	add	s0,sp,32
    800019bc:	84aa                	mv	s1,a0
  if(p->trapframe)
    800019be:	6d28                	ld	a0,88(a0)
    800019c0:	c119                	beqz	a0,800019c6 <freeproc+0x14>
    kfree((void*)p->trapframe);
    800019c2:	82cff0ef          	jal	800009ee <kfree>
  p->trapframe = 0;
    800019c6:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    800019ca:	68a8                	ld	a0,80(s1)
    800019cc:	c501                	beqz	a0,800019d4 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    800019ce:	64ac                	ld	a1,72(s1)
    800019d0:	f9dff0ef          	jal	8000196c <proc_freepagetable>
  p->pagetable = 0;
    800019d4:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    800019d8:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    800019dc:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    800019e0:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    800019e4:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    800019e8:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    800019ec:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    800019f0:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    800019f4:	0004ac23          	sw	zero,24(s1)
}
    800019f8:	60e2                	ld	ra,24(sp)
    800019fa:	6442                	ld	s0,16(sp)
    800019fc:	64a2                	ld	s1,8(sp)
    800019fe:	6105                	add	sp,sp,32
    80001a00:	8082                	ret

0000000080001a02 <allocproc>:
{
    80001a02:	1101                	add	sp,sp,-32
    80001a04:	ec06                	sd	ra,24(sp)
    80001a06:	e822                	sd	s0,16(sp)
    80001a08:	e426                	sd	s1,8(sp)
    80001a0a:	e04a                	sd	s2,0(sp)
    80001a0c:	1000                	add	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a0e:	0000e497          	auipc	s1,0xe
    80001a12:	4e248493          	add	s1,s1,1250 # 8000fef0 <proc>
    80001a16:	00014917          	auipc	s2,0x14
    80001a1a:	eda90913          	add	s2,s2,-294 # 800158f0 <tickslock>
    acquire(&p->lock);
    80001a1e:	8526                	mv	a0,s1
    80001a20:	980ff0ef          	jal	80000ba0 <acquire>
    if(p->state == UNUSED) {
    80001a24:	4c9c                	lw	a5,24(s1)
    80001a26:	cb91                	beqz	a5,80001a3a <allocproc+0x38>
      release(&p->lock);
    80001a28:	8526                	mv	a0,s1
    80001a2a:	a0eff0ef          	jal	80000c38 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a2e:	16848493          	add	s1,s1,360
    80001a32:	ff2496e3          	bne	s1,s2,80001a1e <allocproc+0x1c>
  return 0;
    80001a36:	4481                	li	s1,0
    80001a38:	a089                	j	80001a7a <allocproc+0x78>
  p->pid = allocpid();
    80001a3a:	e71ff0ef          	jal	800018aa <allocpid>
    80001a3e:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001a40:	4785                	li	a5,1
    80001a42:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001a44:	88cff0ef          	jal	80000ad0 <kalloc>
    80001a48:	892a                	mv	s2,a0
    80001a4a:	eca8                	sd	a0,88(s1)
    80001a4c:	cd15                	beqz	a0,80001a88 <allocproc+0x86>
  p->pagetable = proc_pagetable(p);
    80001a4e:	8526                	mv	a0,s1
    80001a50:	e99ff0ef          	jal	800018e8 <proc_pagetable>
    80001a54:	892a                	mv	s2,a0
    80001a56:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001a58:	c121                	beqz	a0,80001a98 <allocproc+0x96>
  memset(&p->context, 0, sizeof(p->context));
    80001a5a:	07000613          	li	a2,112
    80001a5e:	4581                	li	a1,0
    80001a60:	06048513          	add	a0,s1,96
    80001a64:	a10ff0ef          	jal	80000c74 <memset>
  p->context.ra = (uint64)forkret;
    80001a68:	00000797          	auipc	a5,0x0
    80001a6c:	e0878793          	add	a5,a5,-504 # 80001870 <forkret>
    80001a70:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001a72:	60bc                	ld	a5,64(s1)
    80001a74:	6705                	lui	a4,0x1
    80001a76:	97ba                	add	a5,a5,a4
    80001a78:	f4bc                	sd	a5,104(s1)
}
    80001a7a:	8526                	mv	a0,s1
    80001a7c:	60e2                	ld	ra,24(sp)
    80001a7e:	6442                	ld	s0,16(sp)
    80001a80:	64a2                	ld	s1,8(sp)
    80001a82:	6902                	ld	s2,0(sp)
    80001a84:	6105                	add	sp,sp,32
    80001a86:	8082                	ret
    freeproc(p);
    80001a88:	8526                	mv	a0,s1
    80001a8a:	f29ff0ef          	jal	800019b2 <freeproc>
    release(&p->lock);
    80001a8e:	8526                	mv	a0,s1
    80001a90:	9a8ff0ef          	jal	80000c38 <release>
    return 0;
    80001a94:	84ca                	mv	s1,s2
    80001a96:	b7d5                	j	80001a7a <allocproc+0x78>
    freeproc(p);
    80001a98:	8526                	mv	a0,s1
    80001a9a:	f19ff0ef          	jal	800019b2 <freeproc>
    release(&p->lock);
    80001a9e:	8526                	mv	a0,s1
    80001aa0:	998ff0ef          	jal	80000c38 <release>
    return 0;
    80001aa4:	84ca                	mv	s1,s2
    80001aa6:	bfd1                	j	80001a7a <allocproc+0x78>

0000000080001aa8 <userinit>:
{
    80001aa8:	1101                	add	sp,sp,-32
    80001aaa:	ec06                	sd	ra,24(sp)
    80001aac:	e822                	sd	s0,16(sp)
    80001aae:	e426                	sd	s1,8(sp)
    80001ab0:	1000                	add	s0,sp,32
  p = allocproc();
    80001ab2:	f51ff0ef          	jal	80001a02 <allocproc>
    80001ab6:	84aa                	mv	s1,a0
  initproc = p;
    80001ab8:	00006797          	auipc	a5,0x6
    80001abc:	e8a7b823          	sd	a0,-368(a5) # 80007948 <initproc>
  uvmfirst(p->pagetable, initcode, sizeof(initcode));
    80001ac0:	03400613          	li	a2,52
    80001ac4:	00006597          	auipc	a1,0x6
    80001ac8:	e1c58593          	add	a1,a1,-484 # 800078e0 <initcode>
    80001acc:	6928                	ld	a0,80(a0)
    80001ace:	f74ff0ef          	jal	80001242 <uvmfirst>
  p->sz = PGSIZE;
    80001ad2:	6785                	lui	a5,0x1
    80001ad4:	e4bc                	sd	a5,72(s1)
  p->trapframe->epc = 0;      // user program counter
    80001ad6:	6cb8                	ld	a4,88(s1)
    80001ad8:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE;  // user stack pointer
    80001adc:	6cb8                	ld	a4,88(s1)
    80001ade:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80001ae0:	4641                	li	a2,16
    80001ae2:	00005597          	auipc	a1,0x5
    80001ae6:	75658593          	add	a1,a1,1878 # 80007238 <digits+0x200>
    80001aea:	15848513          	add	a0,s1,344
    80001aee:	acaff0ef          	jal	80000db8 <safestrcpy>
  p->cwd = namei("/");
    80001af2:	00005517          	auipc	a0,0x5
    80001af6:	75650513          	add	a0,a0,1878 # 80007248 <digits+0x210>
    80001afa:	5b9010ef          	jal	800038b2 <namei>
    80001afe:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001b02:	478d                	li	a5,3
    80001b04:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001b06:	8526                	mv	a0,s1
    80001b08:	930ff0ef          	jal	80000c38 <release>
}
    80001b0c:	60e2                	ld	ra,24(sp)
    80001b0e:	6442                	ld	s0,16(sp)
    80001b10:	64a2                	ld	s1,8(sp)
    80001b12:	6105                	add	sp,sp,32
    80001b14:	8082                	ret

0000000080001b16 <growproc>:
{
    80001b16:	1101                	add	sp,sp,-32
    80001b18:	ec06                	sd	ra,24(sp)
    80001b1a:	e822                	sd	s0,16(sp)
    80001b1c:	e426                	sd	s1,8(sp)
    80001b1e:	e04a                	sd	s2,0(sp)
    80001b20:	1000                	add	s0,sp,32
    80001b22:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001b24:	d17ff0ef          	jal	8000183a <myproc>
    80001b28:	84aa                	mv	s1,a0
  sz = p->sz;
    80001b2a:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001b2c:	01204c63          	bgtz	s2,80001b44 <growproc+0x2e>
  } else if(n < 0){
    80001b30:	02094463          	bltz	s2,80001b58 <growproc+0x42>
  p->sz = sz;
    80001b34:	e4ac                	sd	a1,72(s1)
  return 0;
    80001b36:	4501                	li	a0,0
}
    80001b38:	60e2                	ld	ra,24(sp)
    80001b3a:	6442                	ld	s0,16(sp)
    80001b3c:	64a2                	ld	s1,8(sp)
    80001b3e:	6902                	ld	s2,0(sp)
    80001b40:	6105                	add	sp,sp,32
    80001b42:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001b44:	4691                	li	a3,4
    80001b46:	00b90633          	add	a2,s2,a1
    80001b4a:	6928                	ld	a0,80(a0)
    80001b4c:	f98ff0ef          	jal	800012e4 <uvmalloc>
    80001b50:	85aa                	mv	a1,a0
    80001b52:	f16d                	bnez	a0,80001b34 <growproc+0x1e>
      return -1;
    80001b54:	557d                	li	a0,-1
    80001b56:	b7cd                	j	80001b38 <growproc+0x22>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001b58:	00b90633          	add	a2,s2,a1
    80001b5c:	6928                	ld	a0,80(a0)
    80001b5e:	f42ff0ef          	jal	800012a0 <uvmdealloc>
    80001b62:	85aa                	mv	a1,a0
    80001b64:	bfc1                	j	80001b34 <growproc+0x1e>

0000000080001b66 <fork>:
{
    80001b66:	7139                	add	sp,sp,-64
    80001b68:	fc06                	sd	ra,56(sp)
    80001b6a:	f822                	sd	s0,48(sp)
    80001b6c:	f426                	sd	s1,40(sp)
    80001b6e:	f04a                	sd	s2,32(sp)
    80001b70:	ec4e                	sd	s3,24(sp)
    80001b72:	e852                	sd	s4,16(sp)
    80001b74:	e456                	sd	s5,8(sp)
    80001b76:	0080                	add	s0,sp,64
  struct proc *p = myproc();
    80001b78:	cc3ff0ef          	jal	8000183a <myproc>
    80001b7c:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001b7e:	e85ff0ef          	jal	80001a02 <allocproc>
    80001b82:	0e050663          	beqz	a0,80001c6e <fork+0x108>
    80001b86:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001b88:	048ab603          	ld	a2,72(s5)
    80001b8c:	692c                	ld	a1,80(a0)
    80001b8e:	050ab503          	ld	a0,80(s5)
    80001b92:	87fff0ef          	jal	80001410 <uvmcopy>
    80001b96:	04054863          	bltz	a0,80001be6 <fork+0x80>
  np->sz = p->sz;
    80001b9a:	048ab783          	ld	a5,72(s5)
    80001b9e:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001ba2:	058ab683          	ld	a3,88(s5)
    80001ba6:	87b6                	mv	a5,a3
    80001ba8:	058a3703          	ld	a4,88(s4)
    80001bac:	12068693          	add	a3,a3,288
    80001bb0:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    80001bb4:	6788                	ld	a0,8(a5)
    80001bb6:	6b8c                	ld	a1,16(a5)
    80001bb8:	6f90                	ld	a2,24(a5)
    80001bba:	01073023          	sd	a6,0(a4)
    80001bbe:	e708                	sd	a0,8(a4)
    80001bc0:	eb0c                	sd	a1,16(a4)
    80001bc2:	ef10                	sd	a2,24(a4)
    80001bc4:	02078793          	add	a5,a5,32
    80001bc8:	02070713          	add	a4,a4,32
    80001bcc:	fed792e3          	bne	a5,a3,80001bb0 <fork+0x4a>
  np->trapframe->a0 = 0;
    80001bd0:	058a3783          	ld	a5,88(s4)
    80001bd4:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001bd8:	0d0a8493          	add	s1,s5,208
    80001bdc:	0d0a0913          	add	s2,s4,208
    80001be0:	150a8993          	add	s3,s5,336
    80001be4:	a829                	j	80001bfe <fork+0x98>
    freeproc(np);
    80001be6:	8552                	mv	a0,s4
    80001be8:	dcbff0ef          	jal	800019b2 <freeproc>
    release(&np->lock);
    80001bec:	8552                	mv	a0,s4
    80001bee:	84aff0ef          	jal	80000c38 <release>
    return -1;
    80001bf2:	597d                	li	s2,-1
    80001bf4:	a09d                	j	80001c5a <fork+0xf4>
  for(i = 0; i < NOFILE; i++)
    80001bf6:	04a1                	add	s1,s1,8
    80001bf8:	0921                	add	s2,s2,8
    80001bfa:	01348963          	beq	s1,s3,80001c0c <fork+0xa6>
    if(p->ofile[i])
    80001bfe:	6088                	ld	a0,0(s1)
    80001c00:	d97d                	beqz	a0,80001bf6 <fork+0x90>
      np->ofile[i] = filedup(p->ofile[i]);
    80001c02:	23a020ef          	jal	80003e3c <filedup>
    80001c06:	00a93023          	sd	a0,0(s2)
    80001c0a:	b7f5                	j	80001bf6 <fork+0x90>
  np->cwd = idup(p->cwd);
    80001c0c:	150ab503          	ld	a0,336(s5)
    80001c10:	5ba010ef          	jal	800031ca <idup>
    80001c14:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001c18:	4641                	li	a2,16
    80001c1a:	158a8593          	add	a1,s5,344
    80001c1e:	158a0513          	add	a0,s4,344
    80001c22:	996ff0ef          	jal	80000db8 <safestrcpy>
  pid = np->pid;
    80001c26:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001c2a:	8552                	mv	a0,s4
    80001c2c:	80cff0ef          	jal	80000c38 <release>
  acquire(&wait_lock);
    80001c30:	0000e497          	auipc	s1,0xe
    80001c34:	e6848493          	add	s1,s1,-408 # 8000fa98 <wait_lock>
    80001c38:	8526                	mv	a0,s1
    80001c3a:	f67fe0ef          	jal	80000ba0 <acquire>
  np->parent = p;
    80001c3e:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001c42:	8526                	mv	a0,s1
    80001c44:	ff5fe0ef          	jal	80000c38 <release>
  acquire(&np->lock);
    80001c48:	8552                	mv	a0,s4
    80001c4a:	f57fe0ef          	jal	80000ba0 <acquire>
  np->state = RUNNABLE;
    80001c4e:	478d                	li	a5,3
    80001c50:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001c54:	8552                	mv	a0,s4
    80001c56:	fe3fe0ef          	jal	80000c38 <release>
}
    80001c5a:	854a                	mv	a0,s2
    80001c5c:	70e2                	ld	ra,56(sp)
    80001c5e:	7442                	ld	s0,48(sp)
    80001c60:	74a2                	ld	s1,40(sp)
    80001c62:	7902                	ld	s2,32(sp)
    80001c64:	69e2                	ld	s3,24(sp)
    80001c66:	6a42                	ld	s4,16(sp)
    80001c68:	6aa2                	ld	s5,8(sp)
    80001c6a:	6121                	add	sp,sp,64
    80001c6c:	8082                	ret
    return -1;
    80001c6e:	597d                	li	s2,-1
    80001c70:	b7ed                	j	80001c5a <fork+0xf4>

0000000080001c72 <scheduler>:
{
    80001c72:	715d                	add	sp,sp,-80
    80001c74:	e486                	sd	ra,72(sp)
    80001c76:	e0a2                	sd	s0,64(sp)
    80001c78:	fc26                	sd	s1,56(sp)
    80001c7a:	f84a                	sd	s2,48(sp)
    80001c7c:	f44e                	sd	s3,40(sp)
    80001c7e:	f052                	sd	s4,32(sp)
    80001c80:	ec56                	sd	s5,24(sp)
    80001c82:	e85a                	sd	s6,16(sp)
    80001c84:	e45e                	sd	s7,8(sp)
    80001c86:	e062                	sd	s8,0(sp)
    80001c88:	0880                	add	s0,sp,80
    80001c8a:	8792                	mv	a5,tp
  int id = r_tp();
    80001c8c:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001c8e:	00479713          	sll	a4,a5,0x4
    80001c92:	00f70633          	add	a2,a4,a5
    80001c96:	060e                	sll	a2,a2,0x3
    80001c98:	0000e697          	auipc	a3,0xe
    80001c9c:	de868693          	add	a3,a3,-536 # 8000fa80 <pid_lock>
    80001ca0:	96b2                	add	a3,a3,a2
    80001ca2:	0206b823          	sd	zero,48(a3)
        swtch(&c->context, &p->context);
    80001ca6:	0000e717          	auipc	a4,0xe
    80001caa:	e1270713          	add	a4,a4,-494 # 8000fab8 <cpus+0x8>
    80001cae:	00e60bb3          	add	s7,a2,a4
    int found = 0;
    80001cb2:	4c01                	li	s8,0
        c->proc = p;
    80001cb4:	8a36                	mv	s4,a3
    for(p = proc; p < &proc[NPROC]; p++) {
    80001cb6:	00014997          	auipc	s3,0x14
    80001cba:	c3a98993          	add	s3,s3,-966 # 800158f0 <tickslock>
    80001cbe:	a0a9                	j	80001d08 <scheduler+0x96>
      release(&p->lock);
    80001cc0:	8526                	mv	a0,s1
    80001cc2:	f77fe0ef          	jal	80000c38 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001cc6:	16848493          	add	s1,s1,360
    80001cca:	03348563          	beq	s1,s3,80001cf4 <scheduler+0x82>
      acquire(&p->lock);
    80001cce:	8526                	mv	a0,s1
    80001cd0:	ed1fe0ef          	jal	80000ba0 <acquire>
      if(p->state == RUNNABLE) {
    80001cd4:	4c9c                	lw	a5,24(s1)
    80001cd6:	ff2795e3          	bne	a5,s2,80001cc0 <scheduler+0x4e>
        p->state = RUNNING;
    80001cda:	0164ac23          	sw	s6,24(s1)
        c->proc = p;
    80001cde:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001ce2:	06048593          	add	a1,s1,96
    80001ce6:	855e                	mv	a0,s7
    80001ce8:	600000ef          	jal	800022e8 <swtch>
        c->proc = 0;
    80001cec:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001cf0:	4a85                	li	s5,1
    80001cf2:	b7f9                	j	80001cc0 <scheduler+0x4e>
    if(found == 0) {
    80001cf4:	000a9a63          	bnez	s5,80001d08 <scheduler+0x96>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001cf8:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001cfc:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001d00:	10079073          	csrw	sstatus,a5
      asm volatile("wfi");
    80001d04:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001d08:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001d0c:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001d10:	10079073          	csrw	sstatus,a5
    int found = 0;
    80001d14:	8ae2                	mv	s5,s8
    for(p = proc; p < &proc[NPROC]; p++) {
    80001d16:	0000e497          	auipc	s1,0xe
    80001d1a:	1da48493          	add	s1,s1,474 # 8000fef0 <proc>
      if(p->state == RUNNABLE) {
    80001d1e:	490d                	li	s2,3
        p->state = RUNNING;
    80001d20:	4b11                	li	s6,4
    80001d22:	b775                	j	80001cce <scheduler+0x5c>

0000000080001d24 <sched>:
{
    80001d24:	7179                	add	sp,sp,-48
    80001d26:	f406                	sd	ra,40(sp)
    80001d28:	f022                	sd	s0,32(sp)
    80001d2a:	ec26                	sd	s1,24(sp)
    80001d2c:	e84a                	sd	s2,16(sp)
    80001d2e:	e44e                	sd	s3,8(sp)
    80001d30:	1800                	add	s0,sp,48
  struct proc *p = myproc();
    80001d32:	b09ff0ef          	jal	8000183a <myproc>
    80001d36:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001d38:	dfffe0ef          	jal	80000b36 <holding>
    80001d3c:	c549                	beqz	a0,80001dc6 <sched+0xa2>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001d3e:	8712                	mv	a4,tp
  if(mycpu()->noff != 1)
    80001d40:	2701                	sext.w	a4,a4
    80001d42:	00471793          	sll	a5,a4,0x4
    80001d46:	97ba                	add	a5,a5,a4
    80001d48:	078e                	sll	a5,a5,0x3
    80001d4a:	0000e717          	auipc	a4,0xe
    80001d4e:	d3670713          	add	a4,a4,-714 # 8000fa80 <pid_lock>
    80001d52:	97ba                	add	a5,a5,a4
    80001d54:	0a87a703          	lw	a4,168(a5)
    80001d58:	4785                	li	a5,1
    80001d5a:	06f71c63          	bne	a4,a5,80001dd2 <sched+0xae>
  if(p->state == RUNNING)
    80001d5e:	4c98                	lw	a4,24(s1)
    80001d60:	4791                	li	a5,4
    80001d62:	06f70e63          	beq	a4,a5,80001dde <sched+0xba>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001d66:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001d6a:	8b89                	and	a5,a5,2
  if(intr_get())
    80001d6c:	efbd                	bnez	a5,80001dea <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001d6e:	8712                	mv	a4,tp
  intena = mycpu()->intena;
    80001d70:	0000e917          	auipc	s2,0xe
    80001d74:	d1090913          	add	s2,s2,-752 # 8000fa80 <pid_lock>
    80001d78:	2701                	sext.w	a4,a4
    80001d7a:	00471793          	sll	a5,a4,0x4
    80001d7e:	97ba                	add	a5,a5,a4
    80001d80:	078e                	sll	a5,a5,0x3
    80001d82:	97ca                	add	a5,a5,s2
    80001d84:	0ac7a983          	lw	s3,172(a5)
    80001d88:	8712                	mv	a4,tp
  swtch(&p->context, &mycpu()->context);
    80001d8a:	2701                	sext.w	a4,a4
    80001d8c:	00471793          	sll	a5,a4,0x4
    80001d90:	97ba                	add	a5,a5,a4
    80001d92:	078e                	sll	a5,a5,0x3
    80001d94:	0000e597          	auipc	a1,0xe
    80001d98:	d2458593          	add	a1,a1,-732 # 8000fab8 <cpus+0x8>
    80001d9c:	95be                	add	a1,a1,a5
    80001d9e:	06048513          	add	a0,s1,96
    80001da2:	546000ef          	jal	800022e8 <swtch>
    80001da6:	8712                	mv	a4,tp
  mycpu()->intena = intena;
    80001da8:	2701                	sext.w	a4,a4
    80001daa:	00471793          	sll	a5,a4,0x4
    80001dae:	97ba                	add	a5,a5,a4
    80001db0:	078e                	sll	a5,a5,0x3
    80001db2:	993e                	add	s2,s2,a5
    80001db4:	0b392623          	sw	s3,172(s2)
}
    80001db8:	70a2                	ld	ra,40(sp)
    80001dba:	7402                	ld	s0,32(sp)
    80001dbc:	64e2                	ld	s1,24(sp)
    80001dbe:	6942                	ld	s2,16(sp)
    80001dc0:	69a2                	ld	s3,8(sp)
    80001dc2:	6145                	add	sp,sp,48
    80001dc4:	8082                	ret
    panic("sched p->lock");
    80001dc6:	00005517          	auipc	a0,0x5
    80001dca:	48a50513          	add	a0,a0,1162 # 80007250 <digits+0x218>
    80001dce:	991fe0ef          	jal	8000075e <panic>
    panic("sched locks");
    80001dd2:	00005517          	auipc	a0,0x5
    80001dd6:	48e50513          	add	a0,a0,1166 # 80007260 <digits+0x228>
    80001dda:	985fe0ef          	jal	8000075e <panic>
    panic("sched running");
    80001dde:	00005517          	auipc	a0,0x5
    80001de2:	49250513          	add	a0,a0,1170 # 80007270 <digits+0x238>
    80001de6:	979fe0ef          	jal	8000075e <panic>
    panic("sched interruptible");
    80001dea:	00005517          	auipc	a0,0x5
    80001dee:	49650513          	add	a0,a0,1174 # 80007280 <digits+0x248>
    80001df2:	96dfe0ef          	jal	8000075e <panic>

0000000080001df6 <yield>:
{
    80001df6:	1101                	add	sp,sp,-32
    80001df8:	ec06                	sd	ra,24(sp)
    80001dfa:	e822                	sd	s0,16(sp)
    80001dfc:	e426                	sd	s1,8(sp)
    80001dfe:	1000                	add	s0,sp,32
  struct proc *p = myproc();
    80001e00:	a3bff0ef          	jal	8000183a <myproc>
    80001e04:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001e06:	d9bfe0ef          	jal	80000ba0 <acquire>
  p->state = RUNNABLE;
    80001e0a:	478d                	li	a5,3
    80001e0c:	cc9c                	sw	a5,24(s1)
  sched();
    80001e0e:	f17ff0ef          	jal	80001d24 <sched>
  release(&p->lock);
    80001e12:	8526                	mv	a0,s1
    80001e14:	e25fe0ef          	jal	80000c38 <release>
}
    80001e18:	60e2                	ld	ra,24(sp)
    80001e1a:	6442                	ld	s0,16(sp)
    80001e1c:	64a2                	ld	s1,8(sp)
    80001e1e:	6105                	add	sp,sp,32
    80001e20:	8082                	ret

0000000080001e22 <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80001e22:	7179                	add	sp,sp,-48
    80001e24:	f406                	sd	ra,40(sp)
    80001e26:	f022                	sd	s0,32(sp)
    80001e28:	ec26                	sd	s1,24(sp)
    80001e2a:	e84a                	sd	s2,16(sp)
    80001e2c:	e44e                	sd	s3,8(sp)
    80001e2e:	1800                	add	s0,sp,48
    80001e30:	89aa                	mv	s3,a0
    80001e32:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80001e34:	a07ff0ef          	jal	8000183a <myproc>
    80001e38:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80001e3a:	d67fe0ef          	jal	80000ba0 <acquire>
  release(lk);
    80001e3e:	854a                	mv	a0,s2
    80001e40:	df9fe0ef          	jal	80000c38 <release>

  // Go to sleep.
  p->chan = chan;
    80001e44:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80001e48:	4789                	li	a5,2
    80001e4a:	cc9c                	sw	a5,24(s1)

  sched();
    80001e4c:	ed9ff0ef          	jal	80001d24 <sched>

  // Tidy up.
  p->chan = 0;
    80001e50:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80001e54:	8526                	mv	a0,s1
    80001e56:	de3fe0ef          	jal	80000c38 <release>
  acquire(lk);
    80001e5a:	854a                	mv	a0,s2
    80001e5c:	d45fe0ef          	jal	80000ba0 <acquire>
}
    80001e60:	70a2                	ld	ra,40(sp)
    80001e62:	7402                	ld	s0,32(sp)
    80001e64:	64e2                	ld	s1,24(sp)
    80001e66:	6942                	ld	s2,16(sp)
    80001e68:	69a2                	ld	s3,8(sp)
    80001e6a:	6145                	add	sp,sp,48
    80001e6c:	8082                	ret

0000000080001e6e <wakeup>:

// Wake up all processes sleeping on chan.
// Must be called without any p->lock.
void
wakeup(void *chan)
{
    80001e6e:	7139                	add	sp,sp,-64
    80001e70:	fc06                	sd	ra,56(sp)
    80001e72:	f822                	sd	s0,48(sp)
    80001e74:	f426                	sd	s1,40(sp)
    80001e76:	f04a                	sd	s2,32(sp)
    80001e78:	ec4e                	sd	s3,24(sp)
    80001e7a:	e852                	sd	s4,16(sp)
    80001e7c:	e456                	sd	s5,8(sp)
    80001e7e:	0080                	add	s0,sp,64
    80001e80:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    80001e82:	0000e497          	auipc	s1,0xe
    80001e86:	06e48493          	add	s1,s1,110 # 8000fef0 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80001e8a:	4989                	li	s3,2
        p->state = RUNNABLE;
    80001e8c:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80001e8e:	00014917          	auipc	s2,0x14
    80001e92:	a6290913          	add	s2,s2,-1438 # 800158f0 <tickslock>
    80001e96:	a801                	j	80001ea6 <wakeup+0x38>
      }
      release(&p->lock);
    80001e98:	8526                	mv	a0,s1
    80001e9a:	d9ffe0ef          	jal	80000c38 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001e9e:	16848493          	add	s1,s1,360
    80001ea2:	03248263          	beq	s1,s2,80001ec6 <wakeup+0x58>
    if(p != myproc()){
    80001ea6:	995ff0ef          	jal	8000183a <myproc>
    80001eaa:	fea48ae3          	beq	s1,a0,80001e9e <wakeup+0x30>
      acquire(&p->lock);
    80001eae:	8526                	mv	a0,s1
    80001eb0:	cf1fe0ef          	jal	80000ba0 <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80001eb4:	4c9c                	lw	a5,24(s1)
    80001eb6:	ff3791e3          	bne	a5,s3,80001e98 <wakeup+0x2a>
    80001eba:	709c                	ld	a5,32(s1)
    80001ebc:	fd479ee3          	bne	a5,s4,80001e98 <wakeup+0x2a>
        p->state = RUNNABLE;
    80001ec0:	0154ac23          	sw	s5,24(s1)
    80001ec4:	bfd1                	j	80001e98 <wakeup+0x2a>
    }
  }
}
    80001ec6:	70e2                	ld	ra,56(sp)
    80001ec8:	7442                	ld	s0,48(sp)
    80001eca:	74a2                	ld	s1,40(sp)
    80001ecc:	7902                	ld	s2,32(sp)
    80001ece:	69e2                	ld	s3,24(sp)
    80001ed0:	6a42                	ld	s4,16(sp)
    80001ed2:	6aa2                	ld	s5,8(sp)
    80001ed4:	6121                	add	sp,sp,64
    80001ed6:	8082                	ret

0000000080001ed8 <reparent>:
{
    80001ed8:	7179                	add	sp,sp,-48
    80001eda:	f406                	sd	ra,40(sp)
    80001edc:	f022                	sd	s0,32(sp)
    80001ede:	ec26                	sd	s1,24(sp)
    80001ee0:	e84a                	sd	s2,16(sp)
    80001ee2:	e44e                	sd	s3,8(sp)
    80001ee4:	e052                	sd	s4,0(sp)
    80001ee6:	1800                	add	s0,sp,48
    80001ee8:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001eea:	0000e497          	auipc	s1,0xe
    80001eee:	00648493          	add	s1,s1,6 # 8000fef0 <proc>
      pp->parent = initproc;
    80001ef2:	00006a17          	auipc	s4,0x6
    80001ef6:	a56a0a13          	add	s4,s4,-1450 # 80007948 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80001efa:	00014997          	auipc	s3,0x14
    80001efe:	9f698993          	add	s3,s3,-1546 # 800158f0 <tickslock>
    80001f02:	a029                	j	80001f0c <reparent+0x34>
    80001f04:	16848493          	add	s1,s1,360
    80001f08:	01348b63          	beq	s1,s3,80001f1e <reparent+0x46>
    if(pp->parent == p){
    80001f0c:	7c9c                	ld	a5,56(s1)
    80001f0e:	ff279be3          	bne	a5,s2,80001f04 <reparent+0x2c>
      pp->parent = initproc;
    80001f12:	000a3503          	ld	a0,0(s4)
    80001f16:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80001f18:	f57ff0ef          	jal	80001e6e <wakeup>
    80001f1c:	b7e5                	j	80001f04 <reparent+0x2c>
}
    80001f1e:	70a2                	ld	ra,40(sp)
    80001f20:	7402                	ld	s0,32(sp)
    80001f22:	64e2                	ld	s1,24(sp)
    80001f24:	6942                	ld	s2,16(sp)
    80001f26:	69a2                	ld	s3,8(sp)
    80001f28:	6a02                	ld	s4,0(sp)
    80001f2a:	6145                	add	sp,sp,48
    80001f2c:	8082                	ret

0000000080001f2e <exit>:
{
    80001f2e:	7179                	add	sp,sp,-48
    80001f30:	f406                	sd	ra,40(sp)
    80001f32:	f022                	sd	s0,32(sp)
    80001f34:	ec26                	sd	s1,24(sp)
    80001f36:	e84a                	sd	s2,16(sp)
    80001f38:	e44e                	sd	s3,8(sp)
    80001f3a:	e052                	sd	s4,0(sp)
    80001f3c:	1800                	add	s0,sp,48
    80001f3e:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80001f40:	8fbff0ef          	jal	8000183a <myproc>
    80001f44:	89aa                	mv	s3,a0
  if(p == initproc)
    80001f46:	00006797          	auipc	a5,0x6
    80001f4a:	a027b783          	ld	a5,-1534(a5) # 80007948 <initproc>
    80001f4e:	0d050493          	add	s1,a0,208
    80001f52:	15050913          	add	s2,a0,336
    80001f56:	00a79f63          	bne	a5,a0,80001f74 <exit+0x46>
    panic("init exiting");
    80001f5a:	00005517          	auipc	a0,0x5
    80001f5e:	33e50513          	add	a0,a0,830 # 80007298 <digits+0x260>
    80001f62:	ffcfe0ef          	jal	8000075e <panic>
      fileclose(f);
    80001f66:	71d010ef          	jal	80003e82 <fileclose>
      p->ofile[fd] = 0;
    80001f6a:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80001f6e:	04a1                	add	s1,s1,8
    80001f70:	01248563          	beq	s1,s2,80001f7a <exit+0x4c>
    if(p->ofile[fd]){
    80001f74:	6088                	ld	a0,0(s1)
    80001f76:	f965                	bnez	a0,80001f66 <exit+0x38>
    80001f78:	bfdd                	j	80001f6e <exit+0x40>
  begin_op();
    80001f7a:	2f5010ef          	jal	80003a6e <begin_op>
  iput(p->cwd);
    80001f7e:	1509b503          	ld	a0,336(s3)
    80001f82:	3fc010ef          	jal	8000337e <iput>
  end_op();
    80001f86:	353010ef          	jal	80003ad8 <end_op>
  p->cwd = 0;
    80001f8a:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80001f8e:	0000e497          	auipc	s1,0xe
    80001f92:	b0a48493          	add	s1,s1,-1270 # 8000fa98 <wait_lock>
    80001f96:	8526                	mv	a0,s1
    80001f98:	c09fe0ef          	jal	80000ba0 <acquire>
  reparent(p);
    80001f9c:	854e                	mv	a0,s3
    80001f9e:	f3bff0ef          	jal	80001ed8 <reparent>
  wakeup(p->parent);
    80001fa2:	0389b503          	ld	a0,56(s3)
    80001fa6:	ec9ff0ef          	jal	80001e6e <wakeup>
  acquire(&p->lock);
    80001faa:	854e                	mv	a0,s3
    80001fac:	bf5fe0ef          	jal	80000ba0 <acquire>
  p->xstate = status;
    80001fb0:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    80001fb4:	4795                	li	a5,5
    80001fb6:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80001fba:	8526                	mv	a0,s1
    80001fbc:	c7dfe0ef          	jal	80000c38 <release>
  sched();
    80001fc0:	d65ff0ef          	jal	80001d24 <sched>
  panic("zombie exit");
    80001fc4:	00005517          	auipc	a0,0x5
    80001fc8:	2e450513          	add	a0,a0,740 # 800072a8 <digits+0x270>
    80001fcc:	f92fe0ef          	jal	8000075e <panic>

0000000080001fd0 <kill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kill(int pid)
{
    80001fd0:	7179                	add	sp,sp,-48
    80001fd2:	f406                	sd	ra,40(sp)
    80001fd4:	f022                	sd	s0,32(sp)
    80001fd6:	ec26                	sd	s1,24(sp)
    80001fd8:	e84a                	sd	s2,16(sp)
    80001fda:	e44e                	sd	s3,8(sp)
    80001fdc:	1800                	add	s0,sp,48
    80001fde:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    80001fe0:	0000e497          	auipc	s1,0xe
    80001fe4:	f1048493          	add	s1,s1,-240 # 8000fef0 <proc>
    80001fe8:	00014997          	auipc	s3,0x14
    80001fec:	90898993          	add	s3,s3,-1784 # 800158f0 <tickslock>
    acquire(&p->lock);
    80001ff0:	8526                	mv	a0,s1
    80001ff2:	baffe0ef          	jal	80000ba0 <acquire>
    if(p->pid == pid){
    80001ff6:	589c                	lw	a5,48(s1)
    80001ff8:	01278b63          	beq	a5,s2,8000200e <kill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80001ffc:	8526                	mv	a0,s1
    80001ffe:	c3bfe0ef          	jal	80000c38 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80002002:	16848493          	add	s1,s1,360
    80002006:	ff3495e3          	bne	s1,s3,80001ff0 <kill+0x20>
  }
  return -1;
    8000200a:	557d                	li	a0,-1
    8000200c:	a819                	j	80002022 <kill+0x52>
      p->killed = 1;
    8000200e:	4785                	li	a5,1
    80002010:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    80002012:	4c98                	lw	a4,24(s1)
    80002014:	4789                	li	a5,2
    80002016:	00f70d63          	beq	a4,a5,80002030 <kill+0x60>
      release(&p->lock);
    8000201a:	8526                	mv	a0,s1
    8000201c:	c1dfe0ef          	jal	80000c38 <release>
      return 0;
    80002020:	4501                	li	a0,0
}
    80002022:	70a2                	ld	ra,40(sp)
    80002024:	7402                	ld	s0,32(sp)
    80002026:	64e2                	ld	s1,24(sp)
    80002028:	6942                	ld	s2,16(sp)
    8000202a:	69a2                	ld	s3,8(sp)
    8000202c:	6145                	add	sp,sp,48
    8000202e:	8082                	ret
        p->state = RUNNABLE;
    80002030:	478d                	li	a5,3
    80002032:	cc9c                	sw	a5,24(s1)
    80002034:	b7dd                	j	8000201a <kill+0x4a>

0000000080002036 <setkilled>:

void
setkilled(struct proc *p)
{
    80002036:	1101                	add	sp,sp,-32
    80002038:	ec06                	sd	ra,24(sp)
    8000203a:	e822                	sd	s0,16(sp)
    8000203c:	e426                	sd	s1,8(sp)
    8000203e:	1000                	add	s0,sp,32
    80002040:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002042:	b5ffe0ef          	jal	80000ba0 <acquire>
  p->killed = 1;
    80002046:	4785                	li	a5,1
    80002048:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    8000204a:	8526                	mv	a0,s1
    8000204c:	bedfe0ef          	jal	80000c38 <release>
}
    80002050:	60e2                	ld	ra,24(sp)
    80002052:	6442                	ld	s0,16(sp)
    80002054:	64a2                	ld	s1,8(sp)
    80002056:	6105                	add	sp,sp,32
    80002058:	8082                	ret

000000008000205a <killed>:

int
killed(struct proc *p)
{
    8000205a:	1101                	add	sp,sp,-32
    8000205c:	ec06                	sd	ra,24(sp)
    8000205e:	e822                	sd	s0,16(sp)
    80002060:	e426                	sd	s1,8(sp)
    80002062:	e04a                	sd	s2,0(sp)
    80002064:	1000                	add	s0,sp,32
    80002066:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    80002068:	b39fe0ef          	jal	80000ba0 <acquire>
  k = p->killed;
    8000206c:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    80002070:	8526                	mv	a0,s1
    80002072:	bc7fe0ef          	jal	80000c38 <release>
  return k;
}
    80002076:	854a                	mv	a0,s2
    80002078:	60e2                	ld	ra,24(sp)
    8000207a:	6442                	ld	s0,16(sp)
    8000207c:	64a2                	ld	s1,8(sp)
    8000207e:	6902                	ld	s2,0(sp)
    80002080:	6105                	add	sp,sp,32
    80002082:	8082                	ret

0000000080002084 <wait>:
{
    80002084:	715d                	add	sp,sp,-80
    80002086:	e486                	sd	ra,72(sp)
    80002088:	e0a2                	sd	s0,64(sp)
    8000208a:	fc26                	sd	s1,56(sp)
    8000208c:	f84a                	sd	s2,48(sp)
    8000208e:	f44e                	sd	s3,40(sp)
    80002090:	f052                	sd	s4,32(sp)
    80002092:	ec56                	sd	s5,24(sp)
    80002094:	e85a                	sd	s6,16(sp)
    80002096:	e45e                	sd	s7,8(sp)
    80002098:	e062                	sd	s8,0(sp)
    8000209a:	0880                	add	s0,sp,80
    8000209c:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    8000209e:	f9cff0ef          	jal	8000183a <myproc>
    800020a2:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800020a4:	0000e517          	auipc	a0,0xe
    800020a8:	9f450513          	add	a0,a0,-1548 # 8000fa98 <wait_lock>
    800020ac:	af5fe0ef          	jal	80000ba0 <acquire>
    havekids = 0;
    800020b0:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    800020b2:	4a15                	li	s4,5
        havekids = 1;
    800020b4:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800020b6:	00014997          	auipc	s3,0x14
    800020ba:	83a98993          	add	s3,s3,-1990 # 800158f0 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800020be:	0000ec17          	auipc	s8,0xe
    800020c2:	9dac0c13          	add	s8,s8,-1574 # 8000fa98 <wait_lock>
    800020c6:	a871                	j	80002162 <wait+0xde>
          pid = pp->pid;
    800020c8:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    800020cc:	000b0c63          	beqz	s6,800020e4 <wait+0x60>
    800020d0:	4691                	li	a3,4
    800020d2:	02c48613          	add	a2,s1,44
    800020d6:	85da                	mv	a1,s6
    800020d8:	05093503          	ld	a0,80(s2)
    800020dc:	c10ff0ef          	jal	800014ec <copyout>
    800020e0:	02054b63          	bltz	a0,80002116 <wait+0x92>
          freeproc(pp);
    800020e4:	8526                	mv	a0,s1
    800020e6:	8cdff0ef          	jal	800019b2 <freeproc>
          release(&pp->lock);
    800020ea:	8526                	mv	a0,s1
    800020ec:	b4dfe0ef          	jal	80000c38 <release>
          release(&wait_lock);
    800020f0:	0000e517          	auipc	a0,0xe
    800020f4:	9a850513          	add	a0,a0,-1624 # 8000fa98 <wait_lock>
    800020f8:	b41fe0ef          	jal	80000c38 <release>
}
    800020fc:	854e                	mv	a0,s3
    800020fe:	60a6                	ld	ra,72(sp)
    80002100:	6406                	ld	s0,64(sp)
    80002102:	74e2                	ld	s1,56(sp)
    80002104:	7942                	ld	s2,48(sp)
    80002106:	79a2                	ld	s3,40(sp)
    80002108:	7a02                	ld	s4,32(sp)
    8000210a:	6ae2                	ld	s5,24(sp)
    8000210c:	6b42                	ld	s6,16(sp)
    8000210e:	6ba2                	ld	s7,8(sp)
    80002110:	6c02                	ld	s8,0(sp)
    80002112:	6161                	add	sp,sp,80
    80002114:	8082                	ret
            release(&pp->lock);
    80002116:	8526                	mv	a0,s1
    80002118:	b21fe0ef          	jal	80000c38 <release>
            release(&wait_lock);
    8000211c:	0000e517          	auipc	a0,0xe
    80002120:	97c50513          	add	a0,a0,-1668 # 8000fa98 <wait_lock>
    80002124:	b15fe0ef          	jal	80000c38 <release>
            return -1;
    80002128:	59fd                	li	s3,-1
    8000212a:	bfc9                	j	800020fc <wait+0x78>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000212c:	16848493          	add	s1,s1,360
    80002130:	03348063          	beq	s1,s3,80002150 <wait+0xcc>
      if(pp->parent == p){
    80002134:	7c9c                	ld	a5,56(s1)
    80002136:	ff279be3          	bne	a5,s2,8000212c <wait+0xa8>
        acquire(&pp->lock);
    8000213a:	8526                	mv	a0,s1
    8000213c:	a65fe0ef          	jal	80000ba0 <acquire>
        if(pp->state == ZOMBIE){
    80002140:	4c9c                	lw	a5,24(s1)
    80002142:	f94783e3          	beq	a5,s4,800020c8 <wait+0x44>
        release(&pp->lock);
    80002146:	8526                	mv	a0,s1
    80002148:	af1fe0ef          	jal	80000c38 <release>
        havekids = 1;
    8000214c:	8756                	mv	a4,s5
    8000214e:	bff9                	j	8000212c <wait+0xa8>
    if(!havekids || killed(p)){
    80002150:	cf19                	beqz	a4,8000216e <wait+0xea>
    80002152:	854a                	mv	a0,s2
    80002154:	f07ff0ef          	jal	8000205a <killed>
    80002158:	e919                	bnez	a0,8000216e <wait+0xea>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    8000215a:	85e2                	mv	a1,s8
    8000215c:	854a                	mv	a0,s2
    8000215e:	cc5ff0ef          	jal	80001e22 <sleep>
    havekids = 0;
    80002162:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002164:	0000e497          	auipc	s1,0xe
    80002168:	d8c48493          	add	s1,s1,-628 # 8000fef0 <proc>
    8000216c:	b7e1                	j	80002134 <wait+0xb0>
      release(&wait_lock);
    8000216e:	0000e517          	auipc	a0,0xe
    80002172:	92a50513          	add	a0,a0,-1750 # 8000fa98 <wait_lock>
    80002176:	ac3fe0ef          	jal	80000c38 <release>
      return -1;
    8000217a:	59fd                	li	s3,-1
    8000217c:	b741                	j	800020fc <wait+0x78>

000000008000217e <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    8000217e:	7179                	add	sp,sp,-48
    80002180:	f406                	sd	ra,40(sp)
    80002182:	f022                	sd	s0,32(sp)
    80002184:	ec26                	sd	s1,24(sp)
    80002186:	e84a                	sd	s2,16(sp)
    80002188:	e44e                	sd	s3,8(sp)
    8000218a:	e052                	sd	s4,0(sp)
    8000218c:	1800                	add	s0,sp,48
    8000218e:	84aa                	mv	s1,a0
    80002190:	892e                	mv	s2,a1
    80002192:	89b2                	mv	s3,a2
    80002194:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002196:	ea4ff0ef          	jal	8000183a <myproc>
  if(user_dst){
    8000219a:	cc99                	beqz	s1,800021b8 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    8000219c:	86d2                	mv	a3,s4
    8000219e:	864e                	mv	a2,s3
    800021a0:	85ca                	mv	a1,s2
    800021a2:	6928                	ld	a0,80(a0)
    800021a4:	b48ff0ef          	jal	800014ec <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800021a8:	70a2                	ld	ra,40(sp)
    800021aa:	7402                	ld	s0,32(sp)
    800021ac:	64e2                	ld	s1,24(sp)
    800021ae:	6942                	ld	s2,16(sp)
    800021b0:	69a2                	ld	s3,8(sp)
    800021b2:	6a02                	ld	s4,0(sp)
    800021b4:	6145                	add	sp,sp,48
    800021b6:	8082                	ret
    memmove((char *)dst, src, len);
    800021b8:	000a061b          	sext.w	a2,s4
    800021bc:	85ce                	mv	a1,s3
    800021be:	854a                	mv	a0,s2
    800021c0:	b11fe0ef          	jal	80000cd0 <memmove>
    return 0;
    800021c4:	8526                	mv	a0,s1
    800021c6:	b7cd                	j	800021a8 <either_copyout+0x2a>

00000000800021c8 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800021c8:	7179                	add	sp,sp,-48
    800021ca:	f406                	sd	ra,40(sp)
    800021cc:	f022                	sd	s0,32(sp)
    800021ce:	ec26                	sd	s1,24(sp)
    800021d0:	e84a                	sd	s2,16(sp)
    800021d2:	e44e                	sd	s3,8(sp)
    800021d4:	e052                	sd	s4,0(sp)
    800021d6:	1800                	add	s0,sp,48
    800021d8:	892a                	mv	s2,a0
    800021da:	84ae                	mv	s1,a1
    800021dc:	89b2                	mv	s3,a2
    800021de:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800021e0:	e5aff0ef          	jal	8000183a <myproc>
  if(user_src){
    800021e4:	cc99                	beqz	s1,80002202 <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    800021e6:	86d2                	mv	a3,s4
    800021e8:	864e                	mv	a2,s3
    800021ea:	85ca                	mv	a1,s2
    800021ec:	6928                	ld	a0,80(a0)
    800021ee:	bb6ff0ef          	jal	800015a4 <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    800021f2:	70a2                	ld	ra,40(sp)
    800021f4:	7402                	ld	s0,32(sp)
    800021f6:	64e2                	ld	s1,24(sp)
    800021f8:	6942                	ld	s2,16(sp)
    800021fa:	69a2                	ld	s3,8(sp)
    800021fc:	6a02                	ld	s4,0(sp)
    800021fe:	6145                	add	sp,sp,48
    80002200:	8082                	ret
    memmove(dst, (char*)src, len);
    80002202:	000a061b          	sext.w	a2,s4
    80002206:	85ce                	mv	a1,s3
    80002208:	854a                	mv	a0,s2
    8000220a:	ac7fe0ef          	jal	80000cd0 <memmove>
    return 0;
    8000220e:	8526                	mv	a0,s1
    80002210:	b7cd                	j	800021f2 <either_copyin+0x2a>

0000000080002212 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002212:	715d                	add	sp,sp,-80
    80002214:	e486                	sd	ra,72(sp)
    80002216:	e0a2                	sd	s0,64(sp)
    80002218:	fc26                	sd	s1,56(sp)
    8000221a:	f84a                	sd	s2,48(sp)
    8000221c:	f44e                	sd	s3,40(sp)
    8000221e:	f052                	sd	s4,32(sp)
    80002220:	ec56                	sd	s5,24(sp)
    80002222:	e85a                	sd	s6,16(sp)
    80002224:	e45e                	sd	s7,8(sp)
    80002226:	0880                	add	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002228:	00005517          	auipc	a0,0x5
    8000222c:	e9850513          	add	a0,a0,-360 # 800070c0 <digits+0x88>
    80002230:	a6efe0ef          	jal	8000049e <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002234:	0000e497          	auipc	s1,0xe
    80002238:	e1448493          	add	s1,s1,-492 # 80010048 <proc+0x158>
    8000223c:	00014917          	auipc	s2,0x14
    80002240:	80c90913          	add	s2,s2,-2036 # 80015a48 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002244:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002246:	00005997          	auipc	s3,0x5
    8000224a:	07298993          	add	s3,s3,114 # 800072b8 <digits+0x280>
    printf("%d %s %s", p->pid, state, p->name);
    8000224e:	00005a97          	auipc	s5,0x5
    80002252:	072a8a93          	add	s5,s5,114 # 800072c0 <digits+0x288>
    printf("\n");
    80002256:	00005a17          	auipc	s4,0x5
    8000225a:	e6aa0a13          	add	s4,s4,-406 # 800070c0 <digits+0x88>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000225e:	00005b97          	auipc	s7,0x5
    80002262:	0a2b8b93          	add	s7,s7,162 # 80007300 <states.0>
    80002266:	a829                	j	80002280 <procdump+0x6e>
    printf("%d %s %s", p->pid, state, p->name);
    80002268:	ed86a583          	lw	a1,-296(a3)
    8000226c:	8556                	mv	a0,s5
    8000226e:	a30fe0ef          	jal	8000049e <printf>
    printf("\n");
    80002272:	8552                	mv	a0,s4
    80002274:	a2afe0ef          	jal	8000049e <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002278:	16848493          	add	s1,s1,360
    8000227c:	03248263          	beq	s1,s2,800022a0 <procdump+0x8e>
    if(p->state == UNUSED)
    80002280:	86a6                	mv	a3,s1
    80002282:	ec04a783          	lw	a5,-320(s1)
    80002286:	dbed                	beqz	a5,80002278 <procdump+0x66>
      state = "???";
    80002288:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000228a:	fcfb6fe3          	bltu	s6,a5,80002268 <procdump+0x56>
    8000228e:	02079713          	sll	a4,a5,0x20
    80002292:	01d75793          	srl	a5,a4,0x1d
    80002296:	97de                	add	a5,a5,s7
    80002298:	6390                	ld	a2,0(a5)
    8000229a:	f679                	bnez	a2,80002268 <procdump+0x56>
      state = "???";
    8000229c:	864e                	mv	a2,s3
    8000229e:	b7e9                	j	80002268 <procdump+0x56>
  }
}
    800022a0:	60a6                	ld	ra,72(sp)
    800022a2:	6406                	ld	s0,64(sp)
    800022a4:	74e2                	ld	s1,56(sp)
    800022a6:	7942                	ld	s2,48(sp)
    800022a8:	79a2                	ld	s3,40(sp)
    800022aa:	7a02                	ld	s4,32(sp)
    800022ac:	6ae2                	ld	s5,24(sp)
    800022ae:	6b42                	ld	s6,16(sp)
    800022b0:	6ba2                	ld	s7,8(sp)
    800022b2:	6161                	add	sp,sp,80
    800022b4:	8082                	ret

00000000800022b6 <initmagic>:

void initmagic(void) {
    800022b6:	1141                	add	sp,sp,-16
    800022b8:	e406                	sd	ra,8(sp)
    800022ba:	e022                	sd	s0,0(sp)
    800022bc:	0800                	add	s0,sp,16
    push_off();
    800022be:	8a3fe0ef          	jal	80000b60 <push_off>
    800022c2:	8712                	mv	a4,tp
    mycpu()->magic = 0;
    800022c4:	2701                	sext.w	a4,a4
    800022c6:	00471793          	sll	a5,a4,0x4
    800022ca:	97ba                	add	a5,a5,a4
    800022cc:	078e                	sll	a5,a5,0x3
    800022ce:	0000d717          	auipc	a4,0xd
    800022d2:	7b270713          	add	a4,a4,1970 # 8000fa80 <pid_lock>
    800022d6:	97ba                	add	a5,a5,a4
    800022d8:	0a07a823          	sw	zero,176(a5)
    pop_off();
    800022dc:	909fe0ef          	jal	80000be4 <pop_off>
}
    800022e0:	60a2                	ld	ra,8(sp)
    800022e2:	6402                	ld	s0,0(sp)
    800022e4:	0141                	add	sp,sp,16
    800022e6:	8082                	ret

00000000800022e8 <swtch>:
    800022e8:	00153023          	sd	ra,0(a0)
    800022ec:	00253423          	sd	sp,8(a0)
    800022f0:	e900                	sd	s0,16(a0)
    800022f2:	ed04                	sd	s1,24(a0)
    800022f4:	03253023          	sd	s2,32(a0)
    800022f8:	03353423          	sd	s3,40(a0)
    800022fc:	03453823          	sd	s4,48(a0)
    80002300:	03553c23          	sd	s5,56(a0)
    80002304:	05653023          	sd	s6,64(a0)
    80002308:	05753423          	sd	s7,72(a0)
    8000230c:	05853823          	sd	s8,80(a0)
    80002310:	05953c23          	sd	s9,88(a0)
    80002314:	07a53023          	sd	s10,96(a0)
    80002318:	07b53423          	sd	s11,104(a0)
    8000231c:	0005b083          	ld	ra,0(a1)
    80002320:	0085b103          	ld	sp,8(a1)
    80002324:	6980                	ld	s0,16(a1)
    80002326:	6d84                	ld	s1,24(a1)
    80002328:	0205b903          	ld	s2,32(a1)
    8000232c:	0285b983          	ld	s3,40(a1)
    80002330:	0305ba03          	ld	s4,48(a1)
    80002334:	0385ba83          	ld	s5,56(a1)
    80002338:	0405bb03          	ld	s6,64(a1)
    8000233c:	0485bb83          	ld	s7,72(a1)
    80002340:	0505bc03          	ld	s8,80(a1)
    80002344:	0585bc83          	ld	s9,88(a1)
    80002348:	0605bd03          	ld	s10,96(a1)
    8000234c:	0685bd83          	ld	s11,104(a1)
    80002350:	8082                	ret

0000000080002352 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80002352:	1141                	add	sp,sp,-16
    80002354:	e406                	sd	ra,8(sp)
    80002356:	e022                	sd	s0,0(sp)
    80002358:	0800                	add	s0,sp,16
  initlock(&tickslock, "time");
    8000235a:	00005597          	auipc	a1,0x5
    8000235e:	fd658593          	add	a1,a1,-42 # 80007330 <states.0+0x30>
    80002362:	00013517          	auipc	a0,0x13
    80002366:	58e50513          	add	a0,a0,1422 # 800158f0 <tickslock>
    8000236a:	fb6fe0ef          	jal	80000b20 <initlock>
}
    8000236e:	60a2                	ld	ra,8(sp)
    80002370:	6402                	ld	s0,0(sp)
    80002372:	0141                	add	sp,sp,16
    80002374:	8082                	ret

0000000080002376 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002376:	1141                	add	sp,sp,-16
    80002378:	e422                	sd	s0,8(sp)
    8000237a:	0800                	add	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000237c:	00003797          	auipc	a5,0x3
    80002380:	d9478793          	add	a5,a5,-620 # 80005110 <kernelvec>
    80002384:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002388:	6422                	ld	s0,8(sp)
    8000238a:	0141                	add	sp,sp,16
    8000238c:	8082                	ret

000000008000238e <usertrapret>:
//
// return to user space
//
void
usertrapret(void)
{
    8000238e:	1141                	add	sp,sp,-16
    80002390:	e406                	sd	ra,8(sp)
    80002392:	e022                	sd	s0,0(sp)
    80002394:	0800                	add	s0,sp,16
  struct proc *p = myproc();
    80002396:	ca4ff0ef          	jal	8000183a <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000239a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    8000239e:	9bf5                	and	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800023a0:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    800023a4:	00004697          	auipc	a3,0x4
    800023a8:	c5c68693          	add	a3,a3,-932 # 80006000 <_trampoline>
    800023ac:	00004717          	auipc	a4,0x4
    800023b0:	c5470713          	add	a4,a4,-940 # 80006000 <_trampoline>
    800023b4:	8f15                	sub	a4,a4,a3
    800023b6:	040007b7          	lui	a5,0x4000
    800023ba:	17fd                	add	a5,a5,-1 # 3ffffff <_entry-0x7c000001>
    800023bc:	07b2                	sll	a5,a5,0xc
    800023be:	973e                	add	a4,a4,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    800023c0:	10571073          	csrw	stvec,a4
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800023c4:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800023c6:	18002673          	csrr	a2,satp
    800023ca:	e310                	sd	a2,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800023cc:	6d30                	ld	a2,88(a0)
    800023ce:	6138                	ld	a4,64(a0)
    800023d0:	6585                	lui	a1,0x1
    800023d2:	972e                	add	a4,a4,a1
    800023d4:	e618                	sd	a4,8(a2)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800023d6:	6d38                	ld	a4,88(a0)
    800023d8:	00000617          	auipc	a2,0x0
    800023dc:	10c60613          	add	a2,a2,268 # 800024e4 <usertrap>
    800023e0:	eb10                	sd	a2,16(a4)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    800023e2:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    800023e4:	8612                	mv	a2,tp
    800023e6:	f310                	sd	a2,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800023e8:	10002773          	csrr	a4,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800023ec:	eff77713          	and	a4,a4,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800023f0:	02076713          	or	a4,a4,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800023f4:	10071073          	csrw	sstatus,a4
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800023f8:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    800023fa:	6f18                	ld	a4,24(a4)
    800023fc:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    80002400:	6928                	ld	a0,80(a0)
    80002402:	8131                	srl	a0,a0,0xc

  // jump to userret in trampoline.S at the top of memory, which 
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80002404:	00004717          	auipc	a4,0x4
    80002408:	c9870713          	add	a4,a4,-872 # 8000609c <userret>
    8000240c:	8f15                	sub	a4,a4,a3
    8000240e:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80002410:	577d                	li	a4,-1
    80002412:	177e                	sll	a4,a4,0x3f
    80002414:	8d59                	or	a0,a0,a4
    80002416:	9782                	jalr	a5
}
    80002418:	60a2                	ld	ra,8(sp)
    8000241a:	6402                	ld	s0,0(sp)
    8000241c:	0141                	add	sp,sp,16
    8000241e:	8082                	ret

0000000080002420 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002420:	1101                	add	sp,sp,-32
    80002422:	ec06                	sd	ra,24(sp)
    80002424:	e822                	sd	s0,16(sp)
    80002426:	e426                	sd	s1,8(sp)
    80002428:	1000                	add	s0,sp,32
  if(cpuid() == 0){
    8000242a:	bdeff0ef          	jal	80001808 <cpuid>
    8000242e:	cd19                	beqz	a0,8000244c <clockintr+0x2c>
  asm volatile("csrr %0, time" : "=r" (x) );
    80002430:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    80002434:	000f4737          	lui	a4,0xf4
    80002438:	24070713          	add	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    8000243c:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    8000243e:	14d79073          	csrw	stimecmp,a5
}
    80002442:	60e2                	ld	ra,24(sp)
    80002444:	6442                	ld	s0,16(sp)
    80002446:	64a2                	ld	s1,8(sp)
    80002448:	6105                	add	sp,sp,32
    8000244a:	8082                	ret
    acquire(&tickslock);
    8000244c:	00013497          	auipc	s1,0x13
    80002450:	4a448493          	add	s1,s1,1188 # 800158f0 <tickslock>
    80002454:	8526                	mv	a0,s1
    80002456:	f4afe0ef          	jal	80000ba0 <acquire>
    ticks++;
    8000245a:	00005517          	auipc	a0,0x5
    8000245e:	4f650513          	add	a0,a0,1270 # 80007950 <ticks>
    80002462:	411c                	lw	a5,0(a0)
    80002464:	2785                	addw	a5,a5,1
    80002466:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    80002468:	a07ff0ef          	jal	80001e6e <wakeup>
    release(&tickslock);
    8000246c:	8526                	mv	a0,s1
    8000246e:	fcafe0ef          	jal	80000c38 <release>
    80002472:	bf7d                	j	80002430 <clockintr+0x10>

0000000080002474 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80002474:	1101                	add	sp,sp,-32
    80002476:	ec06                	sd	ra,24(sp)
    80002478:	e822                	sd	s0,16(sp)
    8000247a:	e426                	sd	s1,8(sp)
    8000247c:	1000                	add	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    8000247e:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    80002482:	57fd                	li	a5,-1
    80002484:	17fe                	sll	a5,a5,0x3f
    80002486:	07a5                	add	a5,a5,9
    80002488:	00f70d63          	beq	a4,a5,800024a2 <devintr+0x2e>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    8000248c:	57fd                	li	a5,-1
    8000248e:	17fe                	sll	a5,a5,0x3f
    80002490:	0795                	add	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80002492:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    80002494:	04f70463          	beq	a4,a5,800024dc <devintr+0x68>
  }
}
    80002498:	60e2                	ld	ra,24(sp)
    8000249a:	6442                	ld	s0,16(sp)
    8000249c:	64a2                	ld	s1,8(sp)
    8000249e:	6105                	add	sp,sp,32
    800024a0:	8082                	ret
    int irq = plic_claim();
    800024a2:	517020ef          	jal	800051b8 <plic_claim>
    800024a6:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    800024a8:	47a9                	li	a5,10
    800024aa:	02f50363          	beq	a0,a5,800024d0 <devintr+0x5c>
    } else if(irq == VIRTIO0_IRQ){
    800024ae:	4785                	li	a5,1
    800024b0:	02f50363          	beq	a0,a5,800024d6 <devintr+0x62>
    return 1;
    800024b4:	4505                	li	a0,1
    } else if(irq){
    800024b6:	d0ed                	beqz	s1,80002498 <devintr+0x24>
      printf("unexpected interrupt irq=%d\n", irq);
    800024b8:	85a6                	mv	a1,s1
    800024ba:	00005517          	auipc	a0,0x5
    800024be:	e7e50513          	add	a0,a0,-386 # 80007338 <states.0+0x38>
    800024c2:	fddfd0ef          	jal	8000049e <printf>
      plic_complete(irq);
    800024c6:	8526                	mv	a0,s1
    800024c8:	511020ef          	jal	800051d8 <plic_complete>
    return 1;
    800024cc:	4505                	li	a0,1
    800024ce:	b7e9                	j	80002498 <devintr+0x24>
      uartintr();
    800024d0:	ce2fe0ef          	jal	800009b2 <uartintr>
    if(irq)
    800024d4:	bfcd                	j	800024c6 <devintr+0x52>
      virtio_disk_intr();
    800024d6:	16c030ef          	jal	80005642 <virtio_disk_intr>
    if(irq)
    800024da:	b7f5                	j	800024c6 <devintr+0x52>
    clockintr();
    800024dc:	f45ff0ef          	jal	80002420 <clockintr>
    return 2;
    800024e0:	4509                	li	a0,2
    800024e2:	bf5d                	j	80002498 <devintr+0x24>

00000000800024e4 <usertrap>:
{
    800024e4:	1101                	add	sp,sp,-32
    800024e6:	ec06                	sd	ra,24(sp)
    800024e8:	e822                	sd	s0,16(sp)
    800024ea:	e426                	sd	s1,8(sp)
    800024ec:	e04a                	sd	s2,0(sp)
    800024ee:	1000                	add	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800024f0:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    800024f4:	1007f793          	and	a5,a5,256
    800024f8:	ef85                	bnez	a5,80002530 <usertrap+0x4c>
  asm volatile("csrw stvec, %0" : : "r" (x));
    800024fa:	00003797          	auipc	a5,0x3
    800024fe:	c1678793          	add	a5,a5,-1002 # 80005110 <kernelvec>
    80002502:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002506:	b34ff0ef          	jal	8000183a <myproc>
    8000250a:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    8000250c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000250e:	14102773          	csrr	a4,sepc
    80002512:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002514:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80002518:	47a1                	li	a5,8
    8000251a:	02f70163          	beq	a4,a5,8000253c <usertrap+0x58>
  } else if((which_dev = devintr()) != 0){
    8000251e:	f57ff0ef          	jal	80002474 <devintr>
    80002522:	892a                	mv	s2,a0
    80002524:	c135                	beqz	a0,80002588 <usertrap+0xa4>
  if(killed(p))
    80002526:	8526                	mv	a0,s1
    80002528:	b33ff0ef          	jal	8000205a <killed>
    8000252c:	cd1d                	beqz	a0,8000256a <usertrap+0x86>
    8000252e:	a81d                	j	80002564 <usertrap+0x80>
    panic("usertrap: not from user mode");
    80002530:	00005517          	auipc	a0,0x5
    80002534:	e2850513          	add	a0,a0,-472 # 80007358 <states.0+0x58>
    80002538:	a26fe0ef          	jal	8000075e <panic>
    if(killed(p))
    8000253c:	b1fff0ef          	jal	8000205a <killed>
    80002540:	e121                	bnez	a0,80002580 <usertrap+0x9c>
    p->trapframe->epc += 4;
    80002542:	6cb8                	ld	a4,88(s1)
    80002544:	6f1c                	ld	a5,24(a4)
    80002546:	0791                	add	a5,a5,4
    80002548:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000254a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    8000254e:	0027e793          	or	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002552:	10079073          	csrw	sstatus,a5
    syscall();
    80002556:	248000ef          	jal	8000279e <syscall>
  if(killed(p))
    8000255a:	8526                	mv	a0,s1
    8000255c:	affff0ef          	jal	8000205a <killed>
    80002560:	c901                	beqz	a0,80002570 <usertrap+0x8c>
    80002562:	4901                	li	s2,0
    exit(-1);
    80002564:	557d                	li	a0,-1
    80002566:	9c9ff0ef          	jal	80001f2e <exit>
  if(which_dev == 2)
    8000256a:	4789                	li	a5,2
    8000256c:	04f90563          	beq	s2,a5,800025b6 <usertrap+0xd2>
  usertrapret();
    80002570:	e1fff0ef          	jal	8000238e <usertrapret>
}
    80002574:	60e2                	ld	ra,24(sp)
    80002576:	6442                	ld	s0,16(sp)
    80002578:	64a2                	ld	s1,8(sp)
    8000257a:	6902                	ld	s2,0(sp)
    8000257c:	6105                	add	sp,sp,32
    8000257e:	8082                	ret
      exit(-1);
    80002580:	557d                	li	a0,-1
    80002582:	9adff0ef          	jal	80001f2e <exit>
    80002586:	bf75                	j	80002542 <usertrap+0x5e>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002588:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    8000258c:	5890                	lw	a2,48(s1)
    8000258e:	00005517          	auipc	a0,0x5
    80002592:	dea50513          	add	a0,a0,-534 # 80007378 <states.0+0x78>
    80002596:	f09fd0ef          	jal	8000049e <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000259a:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000259e:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800025a2:	00005517          	auipc	a0,0x5
    800025a6:	e0650513          	add	a0,a0,-506 # 800073a8 <states.0+0xa8>
    800025aa:	ef5fd0ef          	jal	8000049e <printf>
    setkilled(p);
    800025ae:	8526                	mv	a0,s1
    800025b0:	a87ff0ef          	jal	80002036 <setkilled>
    800025b4:	b75d                	j	8000255a <usertrap+0x76>
    yield();
    800025b6:	841ff0ef          	jal	80001df6 <yield>
    800025ba:	bf5d                	j	80002570 <usertrap+0x8c>

00000000800025bc <kerneltrap>:
{
    800025bc:	7179                	add	sp,sp,-48
    800025be:	f406                	sd	ra,40(sp)
    800025c0:	f022                	sd	s0,32(sp)
    800025c2:	ec26                	sd	s1,24(sp)
    800025c4:	e84a                	sd	s2,16(sp)
    800025c6:	e44e                	sd	s3,8(sp)
    800025c8:	1800                	add	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800025ca:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800025ce:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    800025d2:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    800025d6:	1004f793          	and	a5,s1,256
    800025da:	c795                	beqz	a5,80002606 <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800025dc:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800025e0:	8b89                	and	a5,a5,2
  if(intr_get() != 0)
    800025e2:	eb85                	bnez	a5,80002612 <kerneltrap+0x56>
  if((which_dev = devintr()) == 0){
    800025e4:	e91ff0ef          	jal	80002474 <devintr>
    800025e8:	c91d                	beqz	a0,8000261e <kerneltrap+0x62>
  if(which_dev == 2 && myproc() != 0)
    800025ea:	4789                	li	a5,2
    800025ec:	04f50a63          	beq	a0,a5,80002640 <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r" (x));
    800025f0:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800025f4:	10049073          	csrw	sstatus,s1
}
    800025f8:	70a2                	ld	ra,40(sp)
    800025fa:	7402                	ld	s0,32(sp)
    800025fc:	64e2                	ld	s1,24(sp)
    800025fe:	6942                	ld	s2,16(sp)
    80002600:	69a2                	ld	s3,8(sp)
    80002602:	6145                	add	sp,sp,48
    80002604:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002606:	00005517          	auipc	a0,0x5
    8000260a:	dca50513          	add	a0,a0,-566 # 800073d0 <states.0+0xd0>
    8000260e:	950fe0ef          	jal	8000075e <panic>
    panic("kerneltrap: interrupts enabled");
    80002612:	00005517          	auipc	a0,0x5
    80002616:	de650513          	add	a0,a0,-538 # 800073f8 <states.0+0xf8>
    8000261a:	944fe0ef          	jal	8000075e <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000261e:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002622:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    80002626:	85ce                	mv	a1,s3
    80002628:	00005517          	auipc	a0,0x5
    8000262c:	df050513          	add	a0,a0,-528 # 80007418 <states.0+0x118>
    80002630:	e6ffd0ef          	jal	8000049e <printf>
    panic("kerneltrap");
    80002634:	00005517          	auipc	a0,0x5
    80002638:	e0c50513          	add	a0,a0,-500 # 80007440 <states.0+0x140>
    8000263c:	922fe0ef          	jal	8000075e <panic>
  if(which_dev == 2 && myproc() != 0)
    80002640:	9faff0ef          	jal	8000183a <myproc>
    80002644:	d555                	beqz	a0,800025f0 <kerneltrap+0x34>
    yield();
    80002646:	fb0ff0ef          	jal	80001df6 <yield>
    8000264a:	b75d                	j	800025f0 <kerneltrap+0x34>

000000008000264c <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    8000264c:	1101                	add	sp,sp,-32
    8000264e:	ec06                	sd	ra,24(sp)
    80002650:	e822                	sd	s0,16(sp)
    80002652:	e426                	sd	s1,8(sp)
    80002654:	1000                	add	s0,sp,32
    80002656:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002658:	9e2ff0ef          	jal	8000183a <myproc>
  switch (n) {
    8000265c:	4795                	li	a5,5
    8000265e:	0497e163          	bltu	a5,s1,800026a0 <argraw+0x54>
    80002662:	048a                	sll	s1,s1,0x2
    80002664:	00005717          	auipc	a4,0x5
    80002668:	e1470713          	add	a4,a4,-492 # 80007478 <states.0+0x178>
    8000266c:	94ba                	add	s1,s1,a4
    8000266e:	409c                	lw	a5,0(s1)
    80002670:	97ba                	add	a5,a5,a4
    80002672:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002674:	6d3c                	ld	a5,88(a0)
    80002676:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002678:	60e2                	ld	ra,24(sp)
    8000267a:	6442                	ld	s0,16(sp)
    8000267c:	64a2                	ld	s1,8(sp)
    8000267e:	6105                	add	sp,sp,32
    80002680:	8082                	ret
    return p->trapframe->a1;
    80002682:	6d3c                	ld	a5,88(a0)
    80002684:	7fa8                	ld	a0,120(a5)
    80002686:	bfcd                	j	80002678 <argraw+0x2c>
    return p->trapframe->a2;
    80002688:	6d3c                	ld	a5,88(a0)
    8000268a:	63c8                	ld	a0,128(a5)
    8000268c:	b7f5                	j	80002678 <argraw+0x2c>
    return p->trapframe->a3;
    8000268e:	6d3c                	ld	a5,88(a0)
    80002690:	67c8                	ld	a0,136(a5)
    80002692:	b7dd                	j	80002678 <argraw+0x2c>
    return p->trapframe->a4;
    80002694:	6d3c                	ld	a5,88(a0)
    80002696:	6bc8                	ld	a0,144(a5)
    80002698:	b7c5                	j	80002678 <argraw+0x2c>
    return p->trapframe->a5;
    8000269a:	6d3c                	ld	a5,88(a0)
    8000269c:	6fc8                	ld	a0,152(a5)
    8000269e:	bfe9                	j	80002678 <argraw+0x2c>
  panic("argraw");
    800026a0:	00005517          	auipc	a0,0x5
    800026a4:	db050513          	add	a0,a0,-592 # 80007450 <states.0+0x150>
    800026a8:	8b6fe0ef          	jal	8000075e <panic>

00000000800026ac <fetchaddr>:
{
    800026ac:	1101                	add	sp,sp,-32
    800026ae:	ec06                	sd	ra,24(sp)
    800026b0:	e822                	sd	s0,16(sp)
    800026b2:	e426                	sd	s1,8(sp)
    800026b4:	e04a                	sd	s2,0(sp)
    800026b6:	1000                	add	s0,sp,32
    800026b8:	84aa                	mv	s1,a0
    800026ba:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800026bc:	97eff0ef          	jal	8000183a <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    800026c0:	653c                	ld	a5,72(a0)
    800026c2:	02f4f663          	bgeu	s1,a5,800026ee <fetchaddr+0x42>
    800026c6:	00848713          	add	a4,s1,8
    800026ca:	02e7e463          	bltu	a5,a4,800026f2 <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    800026ce:	46a1                	li	a3,8
    800026d0:	8626                	mv	a2,s1
    800026d2:	85ca                	mv	a1,s2
    800026d4:	6928                	ld	a0,80(a0)
    800026d6:	ecffe0ef          	jal	800015a4 <copyin>
    800026da:	00a03533          	snez	a0,a0
    800026de:	40a00533          	neg	a0,a0
}
    800026e2:	60e2                	ld	ra,24(sp)
    800026e4:	6442                	ld	s0,16(sp)
    800026e6:	64a2                	ld	s1,8(sp)
    800026e8:	6902                	ld	s2,0(sp)
    800026ea:	6105                	add	sp,sp,32
    800026ec:	8082                	ret
    return -1;
    800026ee:	557d                	li	a0,-1
    800026f0:	bfcd                	j	800026e2 <fetchaddr+0x36>
    800026f2:	557d                	li	a0,-1
    800026f4:	b7fd                	j	800026e2 <fetchaddr+0x36>

00000000800026f6 <fetchstr>:
{
    800026f6:	7179                	add	sp,sp,-48
    800026f8:	f406                	sd	ra,40(sp)
    800026fa:	f022                	sd	s0,32(sp)
    800026fc:	ec26                	sd	s1,24(sp)
    800026fe:	e84a                	sd	s2,16(sp)
    80002700:	e44e                	sd	s3,8(sp)
    80002702:	1800                	add	s0,sp,48
    80002704:	892a                	mv	s2,a0
    80002706:	84ae                	mv	s1,a1
    80002708:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    8000270a:	930ff0ef          	jal	8000183a <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    8000270e:	86ce                	mv	a3,s3
    80002710:	864a                	mv	a2,s2
    80002712:	85a6                	mv	a1,s1
    80002714:	6928                	ld	a0,80(a0)
    80002716:	f15fe0ef          	jal	8000162a <copyinstr>
    8000271a:	00054c63          	bltz	a0,80002732 <fetchstr+0x3c>
  return strlen(buf);
    8000271e:	8526                	mv	a0,s1
    80002720:	ecafe0ef          	jal	80000dea <strlen>
}
    80002724:	70a2                	ld	ra,40(sp)
    80002726:	7402                	ld	s0,32(sp)
    80002728:	64e2                	ld	s1,24(sp)
    8000272a:	6942                	ld	s2,16(sp)
    8000272c:	69a2                	ld	s3,8(sp)
    8000272e:	6145                	add	sp,sp,48
    80002730:	8082                	ret
    return -1;
    80002732:	557d                	li	a0,-1
    80002734:	bfc5                	j	80002724 <fetchstr+0x2e>

0000000080002736 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002736:	1101                	add	sp,sp,-32
    80002738:	ec06                	sd	ra,24(sp)
    8000273a:	e822                	sd	s0,16(sp)
    8000273c:	e426                	sd	s1,8(sp)
    8000273e:	1000                	add	s0,sp,32
    80002740:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002742:	f0bff0ef          	jal	8000264c <argraw>
    80002746:	c088                	sw	a0,0(s1)
}
    80002748:	60e2                	ld	ra,24(sp)
    8000274a:	6442                	ld	s0,16(sp)
    8000274c:	64a2                	ld	s1,8(sp)
    8000274e:	6105                	add	sp,sp,32
    80002750:	8082                	ret

0000000080002752 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002752:	1101                	add	sp,sp,-32
    80002754:	ec06                	sd	ra,24(sp)
    80002756:	e822                	sd	s0,16(sp)
    80002758:	e426                	sd	s1,8(sp)
    8000275a:	1000                	add	s0,sp,32
    8000275c:	84ae                	mv	s1,a1
  *ip = argraw(n);
    8000275e:	eefff0ef          	jal	8000264c <argraw>
    80002762:	e088                	sd	a0,0(s1)
}
    80002764:	60e2                	ld	ra,24(sp)
    80002766:	6442                	ld	s0,16(sp)
    80002768:	64a2                	ld	s1,8(sp)
    8000276a:	6105                	add	sp,sp,32
    8000276c:	8082                	ret

000000008000276e <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    8000276e:	7179                	add	sp,sp,-48
    80002770:	f406                	sd	ra,40(sp)
    80002772:	f022                	sd	s0,32(sp)
    80002774:	ec26                	sd	s1,24(sp)
    80002776:	e84a                	sd	s2,16(sp)
    80002778:	1800                	add	s0,sp,48
    8000277a:	84ae                	mv	s1,a1
    8000277c:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    8000277e:	fd840593          	add	a1,s0,-40
    80002782:	fd1ff0ef          	jal	80002752 <argaddr>
  return fetchstr(addr, buf, max);
    80002786:	864a                	mv	a2,s2
    80002788:	85a6                	mv	a1,s1
    8000278a:	fd843503          	ld	a0,-40(s0)
    8000278e:	f69ff0ef          	jal	800026f6 <fetchstr>
}
    80002792:	70a2                	ld	ra,40(sp)
    80002794:	7402                	ld	s0,32(sp)
    80002796:	64e2                	ld	s1,24(sp)
    80002798:	6942                	ld	s2,16(sp)
    8000279a:	6145                	add	sp,sp,48
    8000279c:	8082                	ret

000000008000279e <syscall>:
[SYS_mpname]  sys_mpname,
};

void
syscall(void)
{
    8000279e:	1101                	add	sp,sp,-32
    800027a0:	ec06                	sd	ra,24(sp)
    800027a2:	e822                	sd	s0,16(sp)
    800027a4:	e426                	sd	s1,8(sp)
    800027a6:	e04a                	sd	s2,0(sp)
    800027a8:	1000                	add	s0,sp,32
  int num;
  struct proc *p = myproc();
    800027aa:	890ff0ef          	jal	8000183a <myproc>
    800027ae:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    800027b0:	05853903          	ld	s2,88(a0)
    800027b4:	0a893783          	ld	a5,168(s2)
    800027b8:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    800027bc:	37fd                	addw	a5,a5,-1
    800027be:	4761                	li	a4,24
    800027c0:	00f76f63          	bltu	a4,a5,800027de <syscall+0x40>
    800027c4:	00369713          	sll	a4,a3,0x3
    800027c8:	00005797          	auipc	a5,0x5
    800027cc:	cc878793          	add	a5,a5,-824 # 80007490 <syscalls>
    800027d0:	97ba                	add	a5,a5,a4
    800027d2:	639c                	ld	a5,0(a5)
    800027d4:	c789                	beqz	a5,800027de <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    800027d6:	9782                	jalr	a5
    800027d8:	06a93823          	sd	a0,112(s2)
    800027dc:	a829                	j	800027f6 <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    800027de:	15848613          	add	a2,s1,344
    800027e2:	588c                	lw	a1,48(s1)
    800027e4:	00005517          	auipc	a0,0x5
    800027e8:	c7450513          	add	a0,a0,-908 # 80007458 <states.0+0x158>
    800027ec:	cb3fd0ef          	jal	8000049e <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    800027f0:	6cbc                	ld	a5,88(s1)
    800027f2:	577d                	li	a4,-1
    800027f4:	fbb8                	sd	a4,112(a5)
  }
}
    800027f6:	60e2                	ld	ra,24(sp)
    800027f8:	6442                	ld	s0,16(sp)
    800027fa:	64a2                	ld	s1,8(sp)
    800027fc:	6902                	ld	s2,0(sp)
    800027fe:	6105                	add	sp,sp,32
    80002800:	8082                	ret

0000000080002802 <sys_exit>:
#include "spinlock.h"
#include "proc.h"

uint64
sys_exit(void)
{
    80002802:	1101                	add	sp,sp,-32
    80002804:	ec06                	sd	ra,24(sp)
    80002806:	e822                	sd	s0,16(sp)
    80002808:	1000                	add	s0,sp,32
  int n;
  argint(0, &n);
    8000280a:	fec40593          	add	a1,s0,-20
    8000280e:	4501                	li	a0,0
    80002810:	f27ff0ef          	jal	80002736 <argint>
  exit(n);
    80002814:	fec42503          	lw	a0,-20(s0)
    80002818:	f16ff0ef          	jal	80001f2e <exit>
  return 0;  // not reached
}
    8000281c:	4501                	li	a0,0
    8000281e:	60e2                	ld	ra,24(sp)
    80002820:	6442                	ld	s0,16(sp)
    80002822:	6105                	add	sp,sp,32
    80002824:	8082                	ret

0000000080002826 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002826:	1141                	add	sp,sp,-16
    80002828:	e406                	sd	ra,8(sp)
    8000282a:	e022                	sd	s0,0(sp)
    8000282c:	0800                	add	s0,sp,16
  return myproc()->pid;
    8000282e:	80cff0ef          	jal	8000183a <myproc>
}
    80002832:	5908                	lw	a0,48(a0)
    80002834:	60a2                	ld	ra,8(sp)
    80002836:	6402                	ld	s0,0(sp)
    80002838:	0141                	add	sp,sp,16
    8000283a:	8082                	ret

000000008000283c <sys_fork>:

uint64
sys_fork(void)
{
    8000283c:	1141                	add	sp,sp,-16
    8000283e:	e406                	sd	ra,8(sp)
    80002840:	e022                	sd	s0,0(sp)
    80002842:	0800                	add	s0,sp,16
  return fork();
    80002844:	b22ff0ef          	jal	80001b66 <fork>
}
    80002848:	60a2                	ld	ra,8(sp)
    8000284a:	6402                	ld	s0,0(sp)
    8000284c:	0141                	add	sp,sp,16
    8000284e:	8082                	ret

0000000080002850 <sys_wait>:

uint64
sys_wait(void)
{
    80002850:	1101                	add	sp,sp,-32
    80002852:	ec06                	sd	ra,24(sp)
    80002854:	e822                	sd	s0,16(sp)
    80002856:	1000                	add	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002858:	fe840593          	add	a1,s0,-24
    8000285c:	4501                	li	a0,0
    8000285e:	ef5ff0ef          	jal	80002752 <argaddr>
  return wait(p);
    80002862:	fe843503          	ld	a0,-24(s0)
    80002866:	81fff0ef          	jal	80002084 <wait>
}
    8000286a:	60e2                	ld	ra,24(sp)
    8000286c:	6442                	ld	s0,16(sp)
    8000286e:	6105                	add	sp,sp,32
    80002870:	8082                	ret

0000000080002872 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002872:	7179                	add	sp,sp,-48
    80002874:	f406                	sd	ra,40(sp)
    80002876:	f022                	sd	s0,32(sp)
    80002878:	ec26                	sd	s1,24(sp)
    8000287a:	1800                	add	s0,sp,48
  uint64 addr;
  int n;

  argint(0, &n);
    8000287c:	fdc40593          	add	a1,s0,-36
    80002880:	4501                	li	a0,0
    80002882:	eb5ff0ef          	jal	80002736 <argint>
  addr = myproc()->sz;
    80002886:	fb5fe0ef          	jal	8000183a <myproc>
    8000288a:	6524                	ld	s1,72(a0)
  if(growproc(n) < 0)
    8000288c:	fdc42503          	lw	a0,-36(s0)
    80002890:	a86ff0ef          	jal	80001b16 <growproc>
    80002894:	00054863          	bltz	a0,800028a4 <sys_sbrk+0x32>
    return -1;
  return addr;
}
    80002898:	8526                	mv	a0,s1
    8000289a:	70a2                	ld	ra,40(sp)
    8000289c:	7402                	ld	s0,32(sp)
    8000289e:	64e2                	ld	s1,24(sp)
    800028a0:	6145                	add	sp,sp,48
    800028a2:	8082                	ret
    return -1;
    800028a4:	54fd                	li	s1,-1
    800028a6:	bfcd                	j	80002898 <sys_sbrk+0x26>

00000000800028a8 <sys_sleep>:

uint64
sys_sleep(void)
{
    800028a8:	7139                	add	sp,sp,-64
    800028aa:	fc06                	sd	ra,56(sp)
    800028ac:	f822                	sd	s0,48(sp)
    800028ae:	f426                	sd	s1,40(sp)
    800028b0:	f04a                	sd	s2,32(sp)
    800028b2:	ec4e                	sd	s3,24(sp)
    800028b4:	0080                	add	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    800028b6:	fcc40593          	add	a1,s0,-52
    800028ba:	4501                	li	a0,0
    800028bc:	e7bff0ef          	jal	80002736 <argint>
  if(n < 0)
    800028c0:	fcc42783          	lw	a5,-52(s0)
    800028c4:	0607c563          	bltz	a5,8000292e <sys_sleep+0x86>
    n = 0;
  acquire(&tickslock);
    800028c8:	00013517          	auipc	a0,0x13
    800028cc:	02850513          	add	a0,a0,40 # 800158f0 <tickslock>
    800028d0:	ad0fe0ef          	jal	80000ba0 <acquire>
  ticks0 = ticks;
    800028d4:	00005917          	auipc	s2,0x5
    800028d8:	07c92903          	lw	s2,124(s2) # 80007950 <ticks>
  while(ticks - ticks0 < n){
    800028dc:	fcc42783          	lw	a5,-52(s0)
    800028e0:	cb8d                	beqz	a5,80002912 <sys_sleep+0x6a>
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    800028e2:	00013997          	auipc	s3,0x13
    800028e6:	00e98993          	add	s3,s3,14 # 800158f0 <tickslock>
    800028ea:	00005497          	auipc	s1,0x5
    800028ee:	06648493          	add	s1,s1,102 # 80007950 <ticks>
    if(killed(myproc())){
    800028f2:	f49fe0ef          	jal	8000183a <myproc>
    800028f6:	f64ff0ef          	jal	8000205a <killed>
    800028fa:	ed0d                	bnez	a0,80002934 <sys_sleep+0x8c>
    sleep(&ticks, &tickslock);
    800028fc:	85ce                	mv	a1,s3
    800028fe:	8526                	mv	a0,s1
    80002900:	d22ff0ef          	jal	80001e22 <sleep>
  while(ticks - ticks0 < n){
    80002904:	409c                	lw	a5,0(s1)
    80002906:	412787bb          	subw	a5,a5,s2
    8000290a:	fcc42703          	lw	a4,-52(s0)
    8000290e:	fee7e2e3          	bltu	a5,a4,800028f2 <sys_sleep+0x4a>
  }
  release(&tickslock);
    80002912:	00013517          	auipc	a0,0x13
    80002916:	fde50513          	add	a0,a0,-34 # 800158f0 <tickslock>
    8000291a:	b1efe0ef          	jal	80000c38 <release>
  return 0;
    8000291e:	4501                	li	a0,0
}
    80002920:	70e2                	ld	ra,56(sp)
    80002922:	7442                	ld	s0,48(sp)
    80002924:	74a2                	ld	s1,40(sp)
    80002926:	7902                	ld	s2,32(sp)
    80002928:	69e2                	ld	s3,24(sp)
    8000292a:	6121                	add	sp,sp,64
    8000292c:	8082                	ret
    n = 0;
    8000292e:	fc042623          	sw	zero,-52(s0)
    80002932:	bf59                	j	800028c8 <sys_sleep+0x20>
      release(&tickslock);
    80002934:	00013517          	auipc	a0,0x13
    80002938:	fbc50513          	add	a0,a0,-68 # 800158f0 <tickslock>
    8000293c:	afcfe0ef          	jal	80000c38 <release>
      return -1;
    80002940:	557d                	li	a0,-1
    80002942:	bff9                	j	80002920 <sys_sleep+0x78>

0000000080002944 <sys_kill>:

uint64
sys_kill(void)
{
    80002944:	1101                	add	sp,sp,-32
    80002946:	ec06                	sd	ra,24(sp)
    80002948:	e822                	sd	s0,16(sp)
    8000294a:	1000                	add	s0,sp,32
  int pid;

  argint(0, &pid);
    8000294c:	fec40593          	add	a1,s0,-20
    80002950:	4501                	li	a0,0
    80002952:	de5ff0ef          	jal	80002736 <argint>
  return kill(pid);
    80002956:	fec42503          	lw	a0,-20(s0)
    8000295a:	e76ff0ef          	jal	80001fd0 <kill>
}
    8000295e:	60e2                	ld	ra,24(sp)
    80002960:	6442                	ld	s0,16(sp)
    80002962:	6105                	add	sp,sp,32
    80002964:	8082                	ret

0000000080002966 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002966:	1101                	add	sp,sp,-32
    80002968:	ec06                	sd	ra,24(sp)
    8000296a:	e822                	sd	s0,16(sp)
    8000296c:	e426                	sd	s1,8(sp)
    8000296e:	1000                	add	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002970:	00013517          	auipc	a0,0x13
    80002974:	f8050513          	add	a0,a0,-128 # 800158f0 <tickslock>
    80002978:	a28fe0ef          	jal	80000ba0 <acquire>
  xticks = ticks;
    8000297c:	00005497          	auipc	s1,0x5
    80002980:	fd44a483          	lw	s1,-44(s1) # 80007950 <ticks>
  release(&tickslock);
    80002984:	00013517          	auipc	a0,0x13
    80002988:	f6c50513          	add	a0,a0,-148 # 800158f0 <tickslock>
    8000298c:	aacfe0ef          	jal	80000c38 <release>
  return xticks;
}
    80002990:	02049513          	sll	a0,s1,0x20
    80002994:	9101                	srl	a0,a0,0x20
    80002996:	60e2                	ld	ra,24(sp)
    80002998:	6442                	ld	s0,16(sp)
    8000299a:	64a2                	ld	s1,8(sp)
    8000299c:	6105                	add	sp,sp,32
    8000299e:	8082                	ret

00000000800029a0 <sys_incmag>:


uint64 sys_incmag(void) {
    800029a0:	1101                	add	sp,sp,-32
    800029a2:	ec06                	sd	ra,24(sp)
    800029a4:	e822                	sd	s0,16(sp)
    800029a6:	1000                	add	s0,sp,32
    int n;
    argint(0, &n);
    800029a8:	fec40593          	add	a1,s0,-20
    800029ac:	4501                	li	a0,0
    800029ae:	d89ff0ef          	jal	80002736 <argint>
    push_off();
    800029b2:	9aefe0ef          	jal	80000b60 <push_off>
    mycpu()->magic += n;
    800029b6:	e63fe0ef          	jal	80001818 <mycpu>
    800029ba:	08052703          	lw	a4,128(a0)
    800029be:	fec42783          	lw	a5,-20(s0)
    800029c2:	9fb9                	addw	a5,a5,a4
    800029c4:	08f52023          	sw	a5,128(a0)
    pop_off();
    800029c8:	a1cfe0ef          	jal	80000be4 <pop_off>
    return 0;
}
    800029cc:	4501                	li	a0,0
    800029ce:	60e2                	ld	ra,24(sp)
    800029d0:	6442                	ld	s0,16(sp)
    800029d2:	6105                	add	sp,sp,32
    800029d4:	8082                	ret

00000000800029d6 <sys_getmag>:

uint64 sys_getmag(void) {
    800029d6:	1101                	add	sp,sp,-32
    800029d8:	ec06                	sd	ra,24(sp)
    800029da:	e822                	sd	s0,16(sp)
    800029dc:	e426                	sd	s1,8(sp)
    800029de:	1000                	add	s0,sp,32
    int retmag;
    push_off();
    800029e0:	980fe0ef          	jal	80000b60 <push_off>
    retmag = mycpu()->magic;
    800029e4:	e35fe0ef          	jal	80001818 <mycpu>
    800029e8:	08052483          	lw	s1,128(a0)
    pop_off();
    800029ec:	9f8fe0ef          	jal	80000be4 <pop_off>
    return retmag;
}
    800029f0:	8526                	mv	a0,s1
    800029f2:	60e2                	ld	ra,24(sp)
    800029f4:	6442                	ld	s0,16(sp)
    800029f6:	64a2                	ld	s1,8(sp)
    800029f8:	6105                	add	sp,sp,32
    800029fa:	8082                	ret

00000000800029fc <sys_gpname>:

void sys_gpname(void) {
    800029fc:	1141                	add	sp,sp,-16
    800029fe:	e406                	sd	ra,8(sp)
    80002a00:	e022                	sd	s0,0(sp)
    80002a02:	0800                	add	s0,sp,16
    struct proc *p = myproc(); // Get the current process
    80002a04:	e37fe0ef          	jal	8000183a <myproc>
    if (p != 0) {
    80002a08:	cd09                	beqz	a0,80002a22 <sys_gpname+0x26>
        printf("Process name: %s\n", p->name); // Print the process name
    80002a0a:	15850593          	add	a1,a0,344
    80002a0e:	00005517          	auipc	a0,0x5
    80002a12:	b5250513          	add	a0,a0,-1198 # 80007560 <syscalls+0xd0>
    80002a16:	a89fd0ef          	jal	8000049e <printf>
    } else {
        printf("No current process.\n");
    }
}
    80002a1a:	60a2                	ld	ra,8(sp)
    80002a1c:	6402                	ld	s0,0(sp)
    80002a1e:	0141                	add	sp,sp,16
    80002a20:	8082                	ret
        printf("No current process.\n");
    80002a22:	00005517          	auipc	a0,0x5
    80002a26:	b5650513          	add	a0,a0,-1194 # 80007578 <syscalls+0xe8>
    80002a2a:	a75fd0ef          	jal	8000049e <printf>
}
    80002a2e:	b7f5                	j	80002a1a <sys_gpname+0x1e>

0000000080002a30 <sys_mpname>:

void sys_mpname(void) {
    80002a30:	7139                	add	sp,sp,-64
    80002a32:	fc06                	sd	ra,56(sp)
    80002a34:	f822                	sd	s0,48(sp)
    80002a36:	0080                	add	s0,sp,64
    char newname[40]; // Buffer to hold the new name
    if (argstr(0, newname, sizeof(newname)) < 0) {
    80002a38:	02800613          	li	a2,40
    80002a3c:	fc840593          	add	a1,s0,-56
    80002a40:	4501                	li	a0,0
    80002a42:	d2dff0ef          	jal	8000276e <argstr>
    80002a46:	00054c63          	bltz	a0,80002a5e <sys_mpname+0x2e>
        return; // Handle error if argument is not valid
    }

    struct proc *p = myproc(); // Get the current process
    80002a4a:	df1fe0ef          	jal	8000183a <myproc>
    if (p != 0) {
    80002a4e:	c901                	beqz	a0,80002a5e <sys_mpname+0x2e>
        safestrcpy(p->name, newname, sizeof(p->name)); // Safely copy the new name
    80002a50:	4641                	li	a2,16
    80002a52:	fc840593          	add	a1,s0,-56
    80002a56:	15850513          	add	a0,a0,344
    80002a5a:	b5efe0ef          	jal	80000db8 <safestrcpy>
    }
}
    80002a5e:	70e2                	ld	ra,56(sp)
    80002a60:	7442                	ld	s0,48(sp)
    80002a62:	6121                	add	sp,sp,64
    80002a64:	8082                	ret

0000000080002a66 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002a66:	7179                	add	sp,sp,-48
    80002a68:	f406                	sd	ra,40(sp)
    80002a6a:	f022                	sd	s0,32(sp)
    80002a6c:	ec26                	sd	s1,24(sp)
    80002a6e:	e84a                	sd	s2,16(sp)
    80002a70:	e44e                	sd	s3,8(sp)
    80002a72:	e052                	sd	s4,0(sp)
    80002a74:	1800                	add	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002a76:	00005597          	auipc	a1,0x5
    80002a7a:	b1a58593          	add	a1,a1,-1254 # 80007590 <syscalls+0x100>
    80002a7e:	00013517          	auipc	a0,0x13
    80002a82:	e8a50513          	add	a0,a0,-374 # 80015908 <bcache>
    80002a86:	89afe0ef          	jal	80000b20 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002a8a:	0001b797          	auipc	a5,0x1b
    80002a8e:	e7e78793          	add	a5,a5,-386 # 8001d908 <bcache+0x8000>
    80002a92:	0001b717          	auipc	a4,0x1b
    80002a96:	0de70713          	add	a4,a4,222 # 8001db70 <bcache+0x8268>
    80002a9a:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002a9e:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002aa2:	00013497          	auipc	s1,0x13
    80002aa6:	e7e48493          	add	s1,s1,-386 # 80015920 <bcache+0x18>
    b->next = bcache.head.next;
    80002aaa:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002aac:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002aae:	00005a17          	auipc	s4,0x5
    80002ab2:	aeaa0a13          	add	s4,s4,-1302 # 80007598 <syscalls+0x108>
    b->next = bcache.head.next;
    80002ab6:	2b893783          	ld	a5,696(s2)
    80002aba:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002abc:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002ac0:	85d2                	mv	a1,s4
    80002ac2:	01048513          	add	a0,s1,16
    80002ac6:	1f6010ef          	jal	80003cbc <initsleeplock>
    bcache.head.next->prev = b;
    80002aca:	2b893783          	ld	a5,696(s2)
    80002ace:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002ad0:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002ad4:	45848493          	add	s1,s1,1112
    80002ad8:	fd349fe3          	bne	s1,s3,80002ab6 <binit+0x50>
  }
}
    80002adc:	70a2                	ld	ra,40(sp)
    80002ade:	7402                	ld	s0,32(sp)
    80002ae0:	64e2                	ld	s1,24(sp)
    80002ae2:	6942                	ld	s2,16(sp)
    80002ae4:	69a2                	ld	s3,8(sp)
    80002ae6:	6a02                	ld	s4,0(sp)
    80002ae8:	6145                	add	sp,sp,48
    80002aea:	8082                	ret

0000000080002aec <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002aec:	7179                	add	sp,sp,-48
    80002aee:	f406                	sd	ra,40(sp)
    80002af0:	f022                	sd	s0,32(sp)
    80002af2:	ec26                	sd	s1,24(sp)
    80002af4:	e84a                	sd	s2,16(sp)
    80002af6:	e44e                	sd	s3,8(sp)
    80002af8:	1800                	add	s0,sp,48
    80002afa:	892a                	mv	s2,a0
    80002afc:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002afe:	00013517          	auipc	a0,0x13
    80002b02:	e0a50513          	add	a0,a0,-502 # 80015908 <bcache>
    80002b06:	89afe0ef          	jal	80000ba0 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002b0a:	0001b497          	auipc	s1,0x1b
    80002b0e:	0b64b483          	ld	s1,182(s1) # 8001dbc0 <bcache+0x82b8>
    80002b12:	0001b797          	auipc	a5,0x1b
    80002b16:	05e78793          	add	a5,a5,94 # 8001db70 <bcache+0x8268>
    80002b1a:	02f48b63          	beq	s1,a5,80002b50 <bread+0x64>
    80002b1e:	873e                	mv	a4,a5
    80002b20:	a021                	j	80002b28 <bread+0x3c>
    80002b22:	68a4                	ld	s1,80(s1)
    80002b24:	02e48663          	beq	s1,a4,80002b50 <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002b28:	449c                	lw	a5,8(s1)
    80002b2a:	ff279ce3          	bne	a5,s2,80002b22 <bread+0x36>
    80002b2e:	44dc                	lw	a5,12(s1)
    80002b30:	ff3799e3          	bne	a5,s3,80002b22 <bread+0x36>
      b->refcnt++;
    80002b34:	40bc                	lw	a5,64(s1)
    80002b36:	2785                	addw	a5,a5,1
    80002b38:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002b3a:	00013517          	auipc	a0,0x13
    80002b3e:	dce50513          	add	a0,a0,-562 # 80015908 <bcache>
    80002b42:	8f6fe0ef          	jal	80000c38 <release>
      acquiresleep(&b->lock);
    80002b46:	01048513          	add	a0,s1,16
    80002b4a:	1a8010ef          	jal	80003cf2 <acquiresleep>
      return b;
    80002b4e:	a889                	j	80002ba0 <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002b50:	0001b497          	auipc	s1,0x1b
    80002b54:	0684b483          	ld	s1,104(s1) # 8001dbb8 <bcache+0x82b0>
    80002b58:	0001b797          	auipc	a5,0x1b
    80002b5c:	01878793          	add	a5,a5,24 # 8001db70 <bcache+0x8268>
    80002b60:	00f48863          	beq	s1,a5,80002b70 <bread+0x84>
    80002b64:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002b66:	40bc                	lw	a5,64(s1)
    80002b68:	cb91                	beqz	a5,80002b7c <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002b6a:	64a4                	ld	s1,72(s1)
    80002b6c:	fee49de3          	bne	s1,a4,80002b66 <bread+0x7a>
  panic("bget: no buffers");
    80002b70:	00005517          	auipc	a0,0x5
    80002b74:	a3050513          	add	a0,a0,-1488 # 800075a0 <syscalls+0x110>
    80002b78:	be7fd0ef          	jal	8000075e <panic>
      b->dev = dev;
    80002b7c:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002b80:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002b84:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002b88:	4785                	li	a5,1
    80002b8a:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002b8c:	00013517          	auipc	a0,0x13
    80002b90:	d7c50513          	add	a0,a0,-644 # 80015908 <bcache>
    80002b94:	8a4fe0ef          	jal	80000c38 <release>
      acquiresleep(&b->lock);
    80002b98:	01048513          	add	a0,s1,16
    80002b9c:	156010ef          	jal	80003cf2 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002ba0:	409c                	lw	a5,0(s1)
    80002ba2:	cb89                	beqz	a5,80002bb4 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002ba4:	8526                	mv	a0,s1
    80002ba6:	70a2                	ld	ra,40(sp)
    80002ba8:	7402                	ld	s0,32(sp)
    80002baa:	64e2                	ld	s1,24(sp)
    80002bac:	6942                	ld	s2,16(sp)
    80002bae:	69a2                	ld	s3,8(sp)
    80002bb0:	6145                	add	sp,sp,48
    80002bb2:	8082                	ret
    virtio_disk_rw(b, 0);
    80002bb4:	4581                	li	a1,0
    80002bb6:	8526                	mv	a0,s1
    80002bb8:	073020ef          	jal	8000542a <virtio_disk_rw>
    b->valid = 1;
    80002bbc:	4785                	li	a5,1
    80002bbe:	c09c                	sw	a5,0(s1)
  return b;
    80002bc0:	b7d5                	j	80002ba4 <bread+0xb8>

0000000080002bc2 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002bc2:	1101                	add	sp,sp,-32
    80002bc4:	ec06                	sd	ra,24(sp)
    80002bc6:	e822                	sd	s0,16(sp)
    80002bc8:	e426                	sd	s1,8(sp)
    80002bca:	1000                	add	s0,sp,32
    80002bcc:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002bce:	0541                	add	a0,a0,16
    80002bd0:	1a0010ef          	jal	80003d70 <holdingsleep>
    80002bd4:	c911                	beqz	a0,80002be8 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002bd6:	4585                	li	a1,1
    80002bd8:	8526                	mv	a0,s1
    80002bda:	051020ef          	jal	8000542a <virtio_disk_rw>
}
    80002bde:	60e2                	ld	ra,24(sp)
    80002be0:	6442                	ld	s0,16(sp)
    80002be2:	64a2                	ld	s1,8(sp)
    80002be4:	6105                	add	sp,sp,32
    80002be6:	8082                	ret
    panic("bwrite");
    80002be8:	00005517          	auipc	a0,0x5
    80002bec:	9d050513          	add	a0,a0,-1584 # 800075b8 <syscalls+0x128>
    80002bf0:	b6ffd0ef          	jal	8000075e <panic>

0000000080002bf4 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002bf4:	1101                	add	sp,sp,-32
    80002bf6:	ec06                	sd	ra,24(sp)
    80002bf8:	e822                	sd	s0,16(sp)
    80002bfa:	e426                	sd	s1,8(sp)
    80002bfc:	e04a                	sd	s2,0(sp)
    80002bfe:	1000                	add	s0,sp,32
    80002c00:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002c02:	01050913          	add	s2,a0,16
    80002c06:	854a                	mv	a0,s2
    80002c08:	168010ef          	jal	80003d70 <holdingsleep>
    80002c0c:	c135                	beqz	a0,80002c70 <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    80002c0e:	854a                	mv	a0,s2
    80002c10:	128010ef          	jal	80003d38 <releasesleep>

  acquire(&bcache.lock);
    80002c14:	00013517          	auipc	a0,0x13
    80002c18:	cf450513          	add	a0,a0,-780 # 80015908 <bcache>
    80002c1c:	f85fd0ef          	jal	80000ba0 <acquire>
  b->refcnt--;
    80002c20:	40bc                	lw	a5,64(s1)
    80002c22:	37fd                	addw	a5,a5,-1
    80002c24:	0007871b          	sext.w	a4,a5
    80002c28:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002c2a:	e71d                	bnez	a4,80002c58 <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002c2c:	68b8                	ld	a4,80(s1)
    80002c2e:	64bc                	ld	a5,72(s1)
    80002c30:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002c32:	68b8                	ld	a4,80(s1)
    80002c34:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002c36:	0001b797          	auipc	a5,0x1b
    80002c3a:	cd278793          	add	a5,a5,-814 # 8001d908 <bcache+0x8000>
    80002c3e:	2b87b703          	ld	a4,696(a5)
    80002c42:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002c44:	0001b717          	auipc	a4,0x1b
    80002c48:	f2c70713          	add	a4,a4,-212 # 8001db70 <bcache+0x8268>
    80002c4c:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002c4e:	2b87b703          	ld	a4,696(a5)
    80002c52:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002c54:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002c58:	00013517          	auipc	a0,0x13
    80002c5c:	cb050513          	add	a0,a0,-848 # 80015908 <bcache>
    80002c60:	fd9fd0ef          	jal	80000c38 <release>
}
    80002c64:	60e2                	ld	ra,24(sp)
    80002c66:	6442                	ld	s0,16(sp)
    80002c68:	64a2                	ld	s1,8(sp)
    80002c6a:	6902                	ld	s2,0(sp)
    80002c6c:	6105                	add	sp,sp,32
    80002c6e:	8082                	ret
    panic("brelse");
    80002c70:	00005517          	auipc	a0,0x5
    80002c74:	95050513          	add	a0,a0,-1712 # 800075c0 <syscalls+0x130>
    80002c78:	ae7fd0ef          	jal	8000075e <panic>

0000000080002c7c <bpin>:

void
bpin(struct buf *b) {
    80002c7c:	1101                	add	sp,sp,-32
    80002c7e:	ec06                	sd	ra,24(sp)
    80002c80:	e822                	sd	s0,16(sp)
    80002c82:	e426                	sd	s1,8(sp)
    80002c84:	1000                	add	s0,sp,32
    80002c86:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002c88:	00013517          	auipc	a0,0x13
    80002c8c:	c8050513          	add	a0,a0,-896 # 80015908 <bcache>
    80002c90:	f11fd0ef          	jal	80000ba0 <acquire>
  b->refcnt++;
    80002c94:	40bc                	lw	a5,64(s1)
    80002c96:	2785                	addw	a5,a5,1
    80002c98:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002c9a:	00013517          	auipc	a0,0x13
    80002c9e:	c6e50513          	add	a0,a0,-914 # 80015908 <bcache>
    80002ca2:	f97fd0ef          	jal	80000c38 <release>
}
    80002ca6:	60e2                	ld	ra,24(sp)
    80002ca8:	6442                	ld	s0,16(sp)
    80002caa:	64a2                	ld	s1,8(sp)
    80002cac:	6105                	add	sp,sp,32
    80002cae:	8082                	ret

0000000080002cb0 <bunpin>:

void
bunpin(struct buf *b) {
    80002cb0:	1101                	add	sp,sp,-32
    80002cb2:	ec06                	sd	ra,24(sp)
    80002cb4:	e822                	sd	s0,16(sp)
    80002cb6:	e426                	sd	s1,8(sp)
    80002cb8:	1000                	add	s0,sp,32
    80002cba:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002cbc:	00013517          	auipc	a0,0x13
    80002cc0:	c4c50513          	add	a0,a0,-948 # 80015908 <bcache>
    80002cc4:	eddfd0ef          	jal	80000ba0 <acquire>
  b->refcnt--;
    80002cc8:	40bc                	lw	a5,64(s1)
    80002cca:	37fd                	addw	a5,a5,-1
    80002ccc:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002cce:	00013517          	auipc	a0,0x13
    80002cd2:	c3a50513          	add	a0,a0,-966 # 80015908 <bcache>
    80002cd6:	f63fd0ef          	jal	80000c38 <release>
}
    80002cda:	60e2                	ld	ra,24(sp)
    80002cdc:	6442                	ld	s0,16(sp)
    80002cde:	64a2                	ld	s1,8(sp)
    80002ce0:	6105                	add	sp,sp,32
    80002ce2:	8082                	ret

0000000080002ce4 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002ce4:	1101                	add	sp,sp,-32
    80002ce6:	ec06                	sd	ra,24(sp)
    80002ce8:	e822                	sd	s0,16(sp)
    80002cea:	e426                	sd	s1,8(sp)
    80002cec:	e04a                	sd	s2,0(sp)
    80002cee:	1000                	add	s0,sp,32
    80002cf0:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002cf2:	00d5d59b          	srlw	a1,a1,0xd
    80002cf6:	0001b797          	auipc	a5,0x1b
    80002cfa:	2ee7a783          	lw	a5,750(a5) # 8001dfe4 <sb+0x1c>
    80002cfe:	9dbd                	addw	a1,a1,a5
    80002d00:	dedff0ef          	jal	80002aec <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002d04:	0074f713          	and	a4,s1,7
    80002d08:	4785                	li	a5,1
    80002d0a:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    80002d0e:	14ce                	sll	s1,s1,0x33
    80002d10:	90d9                	srl	s1,s1,0x36
    80002d12:	00950733          	add	a4,a0,s1
    80002d16:	05874703          	lbu	a4,88(a4)
    80002d1a:	00e7f6b3          	and	a3,a5,a4
    80002d1e:	c29d                	beqz	a3,80002d44 <bfree+0x60>
    80002d20:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80002d22:	94aa                	add	s1,s1,a0
    80002d24:	fff7c793          	not	a5,a5
    80002d28:	8f7d                	and	a4,a4,a5
    80002d2a:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002d2e:	6bf000ef          	jal	80003bec <log_write>
  brelse(bp);
    80002d32:	854a                	mv	a0,s2
    80002d34:	ec1ff0ef          	jal	80002bf4 <brelse>
}
    80002d38:	60e2                	ld	ra,24(sp)
    80002d3a:	6442                	ld	s0,16(sp)
    80002d3c:	64a2                	ld	s1,8(sp)
    80002d3e:	6902                	ld	s2,0(sp)
    80002d40:	6105                	add	sp,sp,32
    80002d42:	8082                	ret
    panic("freeing free block");
    80002d44:	00005517          	auipc	a0,0x5
    80002d48:	88450513          	add	a0,a0,-1916 # 800075c8 <syscalls+0x138>
    80002d4c:	a13fd0ef          	jal	8000075e <panic>

0000000080002d50 <balloc>:
{
    80002d50:	711d                	add	sp,sp,-96
    80002d52:	ec86                	sd	ra,88(sp)
    80002d54:	e8a2                	sd	s0,80(sp)
    80002d56:	e4a6                	sd	s1,72(sp)
    80002d58:	e0ca                	sd	s2,64(sp)
    80002d5a:	fc4e                	sd	s3,56(sp)
    80002d5c:	f852                	sd	s4,48(sp)
    80002d5e:	f456                	sd	s5,40(sp)
    80002d60:	f05a                	sd	s6,32(sp)
    80002d62:	ec5e                	sd	s7,24(sp)
    80002d64:	e862                	sd	s8,16(sp)
    80002d66:	e466                	sd	s9,8(sp)
    80002d68:	1080                	add	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80002d6a:	0001b797          	auipc	a5,0x1b
    80002d6e:	2627a783          	lw	a5,610(a5) # 8001dfcc <sb+0x4>
    80002d72:	cff1                	beqz	a5,80002e4e <balloc+0xfe>
    80002d74:	8baa                	mv	s7,a0
    80002d76:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002d78:	0001bb17          	auipc	s6,0x1b
    80002d7c:	250b0b13          	add	s6,s6,592 # 8001dfc8 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002d80:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    80002d82:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002d84:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80002d86:	6c89                	lui	s9,0x2
    80002d88:	a0b5                	j	80002df4 <balloc+0xa4>
        bp->data[bi/8] |= m;  // Mark block in use.
    80002d8a:	97ca                	add	a5,a5,s2
    80002d8c:	8e55                	or	a2,a2,a3
    80002d8e:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002d92:	854a                	mv	a0,s2
    80002d94:	659000ef          	jal	80003bec <log_write>
        brelse(bp);
    80002d98:	854a                	mv	a0,s2
    80002d9a:	e5bff0ef          	jal	80002bf4 <brelse>
  bp = bread(dev, bno);
    80002d9e:	85a6                	mv	a1,s1
    80002da0:	855e                	mv	a0,s7
    80002da2:	d4bff0ef          	jal	80002aec <bread>
    80002da6:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002da8:	40000613          	li	a2,1024
    80002dac:	4581                	li	a1,0
    80002dae:	05850513          	add	a0,a0,88
    80002db2:	ec3fd0ef          	jal	80000c74 <memset>
  log_write(bp);
    80002db6:	854a                	mv	a0,s2
    80002db8:	635000ef          	jal	80003bec <log_write>
  brelse(bp);
    80002dbc:	854a                	mv	a0,s2
    80002dbe:	e37ff0ef          	jal	80002bf4 <brelse>
}
    80002dc2:	8526                	mv	a0,s1
    80002dc4:	60e6                	ld	ra,88(sp)
    80002dc6:	6446                	ld	s0,80(sp)
    80002dc8:	64a6                	ld	s1,72(sp)
    80002dca:	6906                	ld	s2,64(sp)
    80002dcc:	79e2                	ld	s3,56(sp)
    80002dce:	7a42                	ld	s4,48(sp)
    80002dd0:	7aa2                	ld	s5,40(sp)
    80002dd2:	7b02                	ld	s6,32(sp)
    80002dd4:	6be2                	ld	s7,24(sp)
    80002dd6:	6c42                	ld	s8,16(sp)
    80002dd8:	6ca2                	ld	s9,8(sp)
    80002dda:	6125                	add	sp,sp,96
    80002ddc:	8082                	ret
    brelse(bp);
    80002dde:	854a                	mv	a0,s2
    80002de0:	e15ff0ef          	jal	80002bf4 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80002de4:	015c87bb          	addw	a5,s9,s5
    80002de8:	00078a9b          	sext.w	s5,a5
    80002dec:	004b2703          	lw	a4,4(s6)
    80002df0:	04eaff63          	bgeu	s5,a4,80002e4e <balloc+0xfe>
    bp = bread(dev, BBLOCK(b, sb));
    80002df4:	41fad79b          	sraw	a5,s5,0x1f
    80002df8:	0137d79b          	srlw	a5,a5,0x13
    80002dfc:	015787bb          	addw	a5,a5,s5
    80002e00:	40d7d79b          	sraw	a5,a5,0xd
    80002e04:	01cb2583          	lw	a1,28(s6)
    80002e08:	9dbd                	addw	a1,a1,a5
    80002e0a:	855e                	mv	a0,s7
    80002e0c:	ce1ff0ef          	jal	80002aec <bread>
    80002e10:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002e12:	004b2503          	lw	a0,4(s6)
    80002e16:	000a849b          	sext.w	s1,s5
    80002e1a:	8762                	mv	a4,s8
    80002e1c:	fca4f1e3          	bgeu	s1,a0,80002dde <balloc+0x8e>
      m = 1 << (bi % 8);
    80002e20:	00777693          	and	a3,a4,7
    80002e24:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80002e28:	41f7579b          	sraw	a5,a4,0x1f
    80002e2c:	01d7d79b          	srlw	a5,a5,0x1d
    80002e30:	9fb9                	addw	a5,a5,a4
    80002e32:	4037d79b          	sraw	a5,a5,0x3
    80002e36:	00f90633          	add	a2,s2,a5
    80002e3a:	05864603          	lbu	a2,88(a2)
    80002e3e:	00c6f5b3          	and	a1,a3,a2
    80002e42:	d5a1                	beqz	a1,80002d8a <balloc+0x3a>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002e44:	2705                	addw	a4,a4,1
    80002e46:	2485                	addw	s1,s1,1
    80002e48:	fd471ae3          	bne	a4,s4,80002e1c <balloc+0xcc>
    80002e4c:	bf49                	j	80002dde <balloc+0x8e>
  printf("balloc: out of blocks\n");
    80002e4e:	00004517          	auipc	a0,0x4
    80002e52:	79250513          	add	a0,a0,1938 # 800075e0 <syscalls+0x150>
    80002e56:	e48fd0ef          	jal	8000049e <printf>
  return 0;
    80002e5a:	4481                	li	s1,0
    80002e5c:	b79d                	j	80002dc2 <balloc+0x72>

0000000080002e5e <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80002e5e:	7179                	add	sp,sp,-48
    80002e60:	f406                	sd	ra,40(sp)
    80002e62:	f022                	sd	s0,32(sp)
    80002e64:	ec26                	sd	s1,24(sp)
    80002e66:	e84a                	sd	s2,16(sp)
    80002e68:	e44e                	sd	s3,8(sp)
    80002e6a:	e052                	sd	s4,0(sp)
    80002e6c:	1800                	add	s0,sp,48
    80002e6e:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80002e70:	47ad                	li	a5,11
    80002e72:	02b7e663          	bltu	a5,a1,80002e9e <bmap+0x40>
    if((addr = ip->addrs[bn]) == 0){
    80002e76:	02059793          	sll	a5,a1,0x20
    80002e7a:	01e7d593          	srl	a1,a5,0x1e
    80002e7e:	00b504b3          	add	s1,a0,a1
    80002e82:	0504a903          	lw	s2,80(s1)
    80002e86:	06091663          	bnez	s2,80002ef2 <bmap+0x94>
      addr = balloc(ip->dev);
    80002e8a:	4108                	lw	a0,0(a0)
    80002e8c:	ec5ff0ef          	jal	80002d50 <balloc>
    80002e90:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80002e94:	04090f63          	beqz	s2,80002ef2 <bmap+0x94>
        return 0;
      ip->addrs[bn] = addr;
    80002e98:	0524a823          	sw	s2,80(s1)
    80002e9c:	a899                	j	80002ef2 <bmap+0x94>
    }
    return addr;
  }
  bn -= NDIRECT;
    80002e9e:	ff45849b          	addw	s1,a1,-12
    80002ea2:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80002ea6:	0ff00793          	li	a5,255
    80002eaa:	06e7eb63          	bltu	a5,a4,80002f20 <bmap+0xc2>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80002eae:	08052903          	lw	s2,128(a0)
    80002eb2:	00091b63          	bnez	s2,80002ec8 <bmap+0x6a>
      addr = balloc(ip->dev);
    80002eb6:	4108                	lw	a0,0(a0)
    80002eb8:	e99ff0ef          	jal	80002d50 <balloc>
    80002ebc:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    80002ec0:	02090963          	beqz	s2,80002ef2 <bmap+0x94>
        return 0;
      ip->addrs[NDIRECT] = addr;
    80002ec4:	0929a023          	sw	s2,128(s3)
    }
    bp = bread(ip->dev, addr);
    80002ec8:	85ca                	mv	a1,s2
    80002eca:	0009a503          	lw	a0,0(s3)
    80002ece:	c1fff0ef          	jal	80002aec <bread>
    80002ed2:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80002ed4:	05850793          	add	a5,a0,88
    if((addr = a[bn]) == 0){
    80002ed8:	02049713          	sll	a4,s1,0x20
    80002edc:	01e75593          	srl	a1,a4,0x1e
    80002ee0:	00b784b3          	add	s1,a5,a1
    80002ee4:	0004a903          	lw	s2,0(s1)
    80002ee8:	00090e63          	beqz	s2,80002f04 <bmap+0xa6>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80002eec:	8552                	mv	a0,s4
    80002eee:	d07ff0ef          	jal	80002bf4 <brelse>
    return addr;
  }

  panic("bmap: out of range");
}
    80002ef2:	854a                	mv	a0,s2
    80002ef4:	70a2                	ld	ra,40(sp)
    80002ef6:	7402                	ld	s0,32(sp)
    80002ef8:	64e2                	ld	s1,24(sp)
    80002efa:	6942                	ld	s2,16(sp)
    80002efc:	69a2                	ld	s3,8(sp)
    80002efe:	6a02                	ld	s4,0(sp)
    80002f00:	6145                	add	sp,sp,48
    80002f02:	8082                	ret
      addr = balloc(ip->dev);
    80002f04:	0009a503          	lw	a0,0(s3)
    80002f08:	e49ff0ef          	jal	80002d50 <balloc>
    80002f0c:	0005091b          	sext.w	s2,a0
      if(addr){
    80002f10:	fc090ee3          	beqz	s2,80002eec <bmap+0x8e>
        a[bn] = addr;
    80002f14:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80002f18:	8552                	mv	a0,s4
    80002f1a:	4d3000ef          	jal	80003bec <log_write>
    80002f1e:	b7f9                	j	80002eec <bmap+0x8e>
  panic("bmap: out of range");
    80002f20:	00004517          	auipc	a0,0x4
    80002f24:	6d850513          	add	a0,a0,1752 # 800075f8 <syscalls+0x168>
    80002f28:	837fd0ef          	jal	8000075e <panic>

0000000080002f2c <iget>:
{
    80002f2c:	7179                	add	sp,sp,-48
    80002f2e:	f406                	sd	ra,40(sp)
    80002f30:	f022                	sd	s0,32(sp)
    80002f32:	ec26                	sd	s1,24(sp)
    80002f34:	e84a                	sd	s2,16(sp)
    80002f36:	e44e                	sd	s3,8(sp)
    80002f38:	e052                	sd	s4,0(sp)
    80002f3a:	1800                	add	s0,sp,48
    80002f3c:	89aa                	mv	s3,a0
    80002f3e:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80002f40:	0001b517          	auipc	a0,0x1b
    80002f44:	0a850513          	add	a0,a0,168 # 8001dfe8 <itable>
    80002f48:	c59fd0ef          	jal	80000ba0 <acquire>
  empty = 0;
    80002f4c:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80002f4e:	0001b497          	auipc	s1,0x1b
    80002f52:	0b248493          	add	s1,s1,178 # 8001e000 <itable+0x18>
    80002f56:	0001d697          	auipc	a3,0x1d
    80002f5a:	b3a68693          	add	a3,a3,-1222 # 8001fa90 <log>
    80002f5e:	a039                	j	80002f6c <iget+0x40>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80002f60:	02090963          	beqz	s2,80002f92 <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80002f64:	08848493          	add	s1,s1,136
    80002f68:	02d48863          	beq	s1,a3,80002f98 <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    80002f6c:	449c                	lw	a5,8(s1)
    80002f6e:	fef059e3          	blez	a5,80002f60 <iget+0x34>
    80002f72:	4098                	lw	a4,0(s1)
    80002f74:	ff3716e3          	bne	a4,s3,80002f60 <iget+0x34>
    80002f78:	40d8                	lw	a4,4(s1)
    80002f7a:	ff4713e3          	bne	a4,s4,80002f60 <iget+0x34>
      ip->ref++;
    80002f7e:	2785                	addw	a5,a5,1
    80002f80:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80002f82:	0001b517          	auipc	a0,0x1b
    80002f86:	06650513          	add	a0,a0,102 # 8001dfe8 <itable>
    80002f8a:	caffd0ef          	jal	80000c38 <release>
      return ip;
    80002f8e:	8926                	mv	s2,s1
    80002f90:	a02d                	j	80002fba <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80002f92:	fbe9                	bnez	a5,80002f64 <iget+0x38>
    80002f94:	8926                	mv	s2,s1
    80002f96:	b7f9                	j	80002f64 <iget+0x38>
  if(empty == 0)
    80002f98:	02090a63          	beqz	s2,80002fcc <iget+0xa0>
  ip->dev = dev;
    80002f9c:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80002fa0:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80002fa4:	4785                	li	a5,1
    80002fa6:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80002faa:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80002fae:	0001b517          	auipc	a0,0x1b
    80002fb2:	03a50513          	add	a0,a0,58 # 8001dfe8 <itable>
    80002fb6:	c83fd0ef          	jal	80000c38 <release>
}
    80002fba:	854a                	mv	a0,s2
    80002fbc:	70a2                	ld	ra,40(sp)
    80002fbe:	7402                	ld	s0,32(sp)
    80002fc0:	64e2                	ld	s1,24(sp)
    80002fc2:	6942                	ld	s2,16(sp)
    80002fc4:	69a2                	ld	s3,8(sp)
    80002fc6:	6a02                	ld	s4,0(sp)
    80002fc8:	6145                	add	sp,sp,48
    80002fca:	8082                	ret
    panic("iget: no inodes");
    80002fcc:	00004517          	auipc	a0,0x4
    80002fd0:	64450513          	add	a0,a0,1604 # 80007610 <syscalls+0x180>
    80002fd4:	f8afd0ef          	jal	8000075e <panic>

0000000080002fd8 <fsinit>:
fsinit(int dev) {
    80002fd8:	7179                	add	sp,sp,-48
    80002fda:	f406                	sd	ra,40(sp)
    80002fdc:	f022                	sd	s0,32(sp)
    80002fde:	ec26                	sd	s1,24(sp)
    80002fe0:	e84a                	sd	s2,16(sp)
    80002fe2:	e44e                	sd	s3,8(sp)
    80002fe4:	1800                	add	s0,sp,48
    80002fe6:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80002fe8:	4585                	li	a1,1
    80002fea:	b03ff0ef          	jal	80002aec <bread>
    80002fee:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80002ff0:	0001b997          	auipc	s3,0x1b
    80002ff4:	fd898993          	add	s3,s3,-40 # 8001dfc8 <sb>
    80002ff8:	02000613          	li	a2,32
    80002ffc:	05850593          	add	a1,a0,88
    80003000:	854e                	mv	a0,s3
    80003002:	ccffd0ef          	jal	80000cd0 <memmove>
  brelse(bp);
    80003006:	8526                	mv	a0,s1
    80003008:	bedff0ef          	jal	80002bf4 <brelse>
  if(sb.magic != FSMAGIC)
    8000300c:	0009a703          	lw	a4,0(s3)
    80003010:	102037b7          	lui	a5,0x10203
    80003014:	04078793          	add	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003018:	02f71063          	bne	a4,a5,80003038 <fsinit+0x60>
  initlog(dev, &sb);
    8000301c:	0001b597          	auipc	a1,0x1b
    80003020:	fac58593          	add	a1,a1,-84 # 8001dfc8 <sb>
    80003024:	854a                	mv	a0,s2
    80003026:	1c5000ef          	jal	800039ea <initlog>
}
    8000302a:	70a2                	ld	ra,40(sp)
    8000302c:	7402                	ld	s0,32(sp)
    8000302e:	64e2                	ld	s1,24(sp)
    80003030:	6942                	ld	s2,16(sp)
    80003032:	69a2                	ld	s3,8(sp)
    80003034:	6145                	add	sp,sp,48
    80003036:	8082                	ret
    panic("invalid file system");
    80003038:	00004517          	auipc	a0,0x4
    8000303c:	5e850513          	add	a0,a0,1512 # 80007620 <syscalls+0x190>
    80003040:	f1efd0ef          	jal	8000075e <panic>

0000000080003044 <iinit>:
{
    80003044:	7179                	add	sp,sp,-48
    80003046:	f406                	sd	ra,40(sp)
    80003048:	f022                	sd	s0,32(sp)
    8000304a:	ec26                	sd	s1,24(sp)
    8000304c:	e84a                	sd	s2,16(sp)
    8000304e:	e44e                	sd	s3,8(sp)
    80003050:	1800                	add	s0,sp,48
  initlock(&itable.lock, "itable");
    80003052:	00004597          	auipc	a1,0x4
    80003056:	5e658593          	add	a1,a1,1510 # 80007638 <syscalls+0x1a8>
    8000305a:	0001b517          	auipc	a0,0x1b
    8000305e:	f8e50513          	add	a0,a0,-114 # 8001dfe8 <itable>
    80003062:	abffd0ef          	jal	80000b20 <initlock>
  for(i = 0; i < NINODE; i++) {
    80003066:	0001b497          	auipc	s1,0x1b
    8000306a:	faa48493          	add	s1,s1,-86 # 8001e010 <itable+0x28>
    8000306e:	0001d997          	auipc	s3,0x1d
    80003072:	a3298993          	add	s3,s3,-1486 # 8001faa0 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003076:	00004917          	auipc	s2,0x4
    8000307a:	5ca90913          	add	s2,s2,1482 # 80007640 <syscalls+0x1b0>
    8000307e:	85ca                	mv	a1,s2
    80003080:	8526                	mv	a0,s1
    80003082:	43b000ef          	jal	80003cbc <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80003086:	08848493          	add	s1,s1,136
    8000308a:	ff349ae3          	bne	s1,s3,8000307e <iinit+0x3a>
}
    8000308e:	70a2                	ld	ra,40(sp)
    80003090:	7402                	ld	s0,32(sp)
    80003092:	64e2                	ld	s1,24(sp)
    80003094:	6942                	ld	s2,16(sp)
    80003096:	69a2                	ld	s3,8(sp)
    80003098:	6145                	add	sp,sp,48
    8000309a:	8082                	ret

000000008000309c <ialloc>:
{
    8000309c:	7139                	add	sp,sp,-64
    8000309e:	fc06                	sd	ra,56(sp)
    800030a0:	f822                	sd	s0,48(sp)
    800030a2:	f426                	sd	s1,40(sp)
    800030a4:	f04a                	sd	s2,32(sp)
    800030a6:	ec4e                	sd	s3,24(sp)
    800030a8:	e852                	sd	s4,16(sp)
    800030aa:	e456                	sd	s5,8(sp)
    800030ac:	e05a                	sd	s6,0(sp)
    800030ae:	0080                	add	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    800030b0:	0001b717          	auipc	a4,0x1b
    800030b4:	f2472703          	lw	a4,-220(a4) # 8001dfd4 <sb+0xc>
    800030b8:	4785                	li	a5,1
    800030ba:	04e7f463          	bgeu	a5,a4,80003102 <ialloc+0x66>
    800030be:	8aaa                	mv	s5,a0
    800030c0:	8b2e                	mv	s6,a1
    800030c2:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    800030c4:	0001ba17          	auipc	s4,0x1b
    800030c8:	f04a0a13          	add	s4,s4,-252 # 8001dfc8 <sb>
    800030cc:	00495593          	srl	a1,s2,0x4
    800030d0:	018a2783          	lw	a5,24(s4)
    800030d4:	9dbd                	addw	a1,a1,a5
    800030d6:	8556                	mv	a0,s5
    800030d8:	a15ff0ef          	jal	80002aec <bread>
    800030dc:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800030de:	05850993          	add	s3,a0,88
    800030e2:	00f97793          	and	a5,s2,15
    800030e6:	079a                	sll	a5,a5,0x6
    800030e8:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    800030ea:	00099783          	lh	a5,0(s3)
    800030ee:	cb9d                	beqz	a5,80003124 <ialloc+0x88>
    brelse(bp);
    800030f0:	b05ff0ef          	jal	80002bf4 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    800030f4:	0905                	add	s2,s2,1
    800030f6:	00ca2703          	lw	a4,12(s4)
    800030fa:	0009079b          	sext.w	a5,s2
    800030fe:	fce7e7e3          	bltu	a5,a4,800030cc <ialloc+0x30>
  printf("ialloc: no inodes\n");
    80003102:	00004517          	auipc	a0,0x4
    80003106:	54650513          	add	a0,a0,1350 # 80007648 <syscalls+0x1b8>
    8000310a:	b94fd0ef          	jal	8000049e <printf>
  return 0;
    8000310e:	4501                	li	a0,0
}
    80003110:	70e2                	ld	ra,56(sp)
    80003112:	7442                	ld	s0,48(sp)
    80003114:	74a2                	ld	s1,40(sp)
    80003116:	7902                	ld	s2,32(sp)
    80003118:	69e2                	ld	s3,24(sp)
    8000311a:	6a42                	ld	s4,16(sp)
    8000311c:	6aa2                	ld	s5,8(sp)
    8000311e:	6b02                	ld	s6,0(sp)
    80003120:	6121                	add	sp,sp,64
    80003122:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80003124:	04000613          	li	a2,64
    80003128:	4581                	li	a1,0
    8000312a:	854e                	mv	a0,s3
    8000312c:	b49fd0ef          	jal	80000c74 <memset>
      dip->type = type;
    80003130:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    80003134:	8526                	mv	a0,s1
    80003136:	2b7000ef          	jal	80003bec <log_write>
      brelse(bp);
    8000313a:	8526                	mv	a0,s1
    8000313c:	ab9ff0ef          	jal	80002bf4 <brelse>
      return iget(dev, inum);
    80003140:	0009059b          	sext.w	a1,s2
    80003144:	8556                	mv	a0,s5
    80003146:	de7ff0ef          	jal	80002f2c <iget>
    8000314a:	b7d9                	j	80003110 <ialloc+0x74>

000000008000314c <iupdate>:
{
    8000314c:	1101                	add	sp,sp,-32
    8000314e:	ec06                	sd	ra,24(sp)
    80003150:	e822                	sd	s0,16(sp)
    80003152:	e426                	sd	s1,8(sp)
    80003154:	e04a                	sd	s2,0(sp)
    80003156:	1000                	add	s0,sp,32
    80003158:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000315a:	415c                	lw	a5,4(a0)
    8000315c:	0047d79b          	srlw	a5,a5,0x4
    80003160:	0001b597          	auipc	a1,0x1b
    80003164:	e805a583          	lw	a1,-384(a1) # 8001dfe0 <sb+0x18>
    80003168:	9dbd                	addw	a1,a1,a5
    8000316a:	4108                	lw	a0,0(a0)
    8000316c:	981ff0ef          	jal	80002aec <bread>
    80003170:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003172:	05850793          	add	a5,a0,88
    80003176:	40d8                	lw	a4,4(s1)
    80003178:	8b3d                	and	a4,a4,15
    8000317a:	071a                	sll	a4,a4,0x6
    8000317c:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    8000317e:	04449703          	lh	a4,68(s1)
    80003182:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003186:	04649703          	lh	a4,70(s1)
    8000318a:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    8000318e:	04849703          	lh	a4,72(s1)
    80003192:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003196:	04a49703          	lh	a4,74(s1)
    8000319a:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    8000319e:	44f8                	lw	a4,76(s1)
    800031a0:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800031a2:	03400613          	li	a2,52
    800031a6:	05048593          	add	a1,s1,80
    800031aa:	00c78513          	add	a0,a5,12
    800031ae:	b23fd0ef          	jal	80000cd0 <memmove>
  log_write(bp);
    800031b2:	854a                	mv	a0,s2
    800031b4:	239000ef          	jal	80003bec <log_write>
  brelse(bp);
    800031b8:	854a                	mv	a0,s2
    800031ba:	a3bff0ef          	jal	80002bf4 <brelse>
}
    800031be:	60e2                	ld	ra,24(sp)
    800031c0:	6442                	ld	s0,16(sp)
    800031c2:	64a2                	ld	s1,8(sp)
    800031c4:	6902                	ld	s2,0(sp)
    800031c6:	6105                	add	sp,sp,32
    800031c8:	8082                	ret

00000000800031ca <idup>:
{
    800031ca:	1101                	add	sp,sp,-32
    800031cc:	ec06                	sd	ra,24(sp)
    800031ce:	e822                	sd	s0,16(sp)
    800031d0:	e426                	sd	s1,8(sp)
    800031d2:	1000                	add	s0,sp,32
    800031d4:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800031d6:	0001b517          	auipc	a0,0x1b
    800031da:	e1250513          	add	a0,a0,-494 # 8001dfe8 <itable>
    800031de:	9c3fd0ef          	jal	80000ba0 <acquire>
  ip->ref++;
    800031e2:	449c                	lw	a5,8(s1)
    800031e4:	2785                	addw	a5,a5,1
    800031e6:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800031e8:	0001b517          	auipc	a0,0x1b
    800031ec:	e0050513          	add	a0,a0,-512 # 8001dfe8 <itable>
    800031f0:	a49fd0ef          	jal	80000c38 <release>
}
    800031f4:	8526                	mv	a0,s1
    800031f6:	60e2                	ld	ra,24(sp)
    800031f8:	6442                	ld	s0,16(sp)
    800031fa:	64a2                	ld	s1,8(sp)
    800031fc:	6105                	add	sp,sp,32
    800031fe:	8082                	ret

0000000080003200 <ilock>:
{
    80003200:	1101                	add	sp,sp,-32
    80003202:	ec06                	sd	ra,24(sp)
    80003204:	e822                	sd	s0,16(sp)
    80003206:	e426                	sd	s1,8(sp)
    80003208:	e04a                	sd	s2,0(sp)
    8000320a:	1000                	add	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    8000320c:	c105                	beqz	a0,8000322c <ilock+0x2c>
    8000320e:	84aa                	mv	s1,a0
    80003210:	451c                	lw	a5,8(a0)
    80003212:	00f05d63          	blez	a5,8000322c <ilock+0x2c>
  acquiresleep(&ip->lock);
    80003216:	0541                	add	a0,a0,16
    80003218:	2db000ef          	jal	80003cf2 <acquiresleep>
  if(ip->valid == 0){
    8000321c:	40bc                	lw	a5,64(s1)
    8000321e:	cf89                	beqz	a5,80003238 <ilock+0x38>
}
    80003220:	60e2                	ld	ra,24(sp)
    80003222:	6442                	ld	s0,16(sp)
    80003224:	64a2                	ld	s1,8(sp)
    80003226:	6902                	ld	s2,0(sp)
    80003228:	6105                	add	sp,sp,32
    8000322a:	8082                	ret
    panic("ilock");
    8000322c:	00004517          	auipc	a0,0x4
    80003230:	43450513          	add	a0,a0,1076 # 80007660 <syscalls+0x1d0>
    80003234:	d2afd0ef          	jal	8000075e <panic>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003238:	40dc                	lw	a5,4(s1)
    8000323a:	0047d79b          	srlw	a5,a5,0x4
    8000323e:	0001b597          	auipc	a1,0x1b
    80003242:	da25a583          	lw	a1,-606(a1) # 8001dfe0 <sb+0x18>
    80003246:	9dbd                	addw	a1,a1,a5
    80003248:	4088                	lw	a0,0(s1)
    8000324a:	8a3ff0ef          	jal	80002aec <bread>
    8000324e:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003250:	05850593          	add	a1,a0,88
    80003254:	40dc                	lw	a5,4(s1)
    80003256:	8bbd                	and	a5,a5,15
    80003258:	079a                	sll	a5,a5,0x6
    8000325a:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000325c:	00059783          	lh	a5,0(a1)
    80003260:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003264:	00259783          	lh	a5,2(a1)
    80003268:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000326c:	00459783          	lh	a5,4(a1)
    80003270:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003274:	00659783          	lh	a5,6(a1)
    80003278:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000327c:	459c                	lw	a5,8(a1)
    8000327e:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003280:	03400613          	li	a2,52
    80003284:	05b1                	add	a1,a1,12
    80003286:	05048513          	add	a0,s1,80
    8000328a:	a47fd0ef          	jal	80000cd0 <memmove>
    brelse(bp);
    8000328e:	854a                	mv	a0,s2
    80003290:	965ff0ef          	jal	80002bf4 <brelse>
    ip->valid = 1;
    80003294:	4785                	li	a5,1
    80003296:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    80003298:	04449783          	lh	a5,68(s1)
    8000329c:	f3d1                	bnez	a5,80003220 <ilock+0x20>
      panic("ilock: no type");
    8000329e:	00004517          	auipc	a0,0x4
    800032a2:	3ca50513          	add	a0,a0,970 # 80007668 <syscalls+0x1d8>
    800032a6:	cb8fd0ef          	jal	8000075e <panic>

00000000800032aa <iunlock>:
{
    800032aa:	1101                	add	sp,sp,-32
    800032ac:	ec06                	sd	ra,24(sp)
    800032ae:	e822                	sd	s0,16(sp)
    800032b0:	e426                	sd	s1,8(sp)
    800032b2:	e04a                	sd	s2,0(sp)
    800032b4:	1000                	add	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800032b6:	c505                	beqz	a0,800032de <iunlock+0x34>
    800032b8:	84aa                	mv	s1,a0
    800032ba:	01050913          	add	s2,a0,16
    800032be:	854a                	mv	a0,s2
    800032c0:	2b1000ef          	jal	80003d70 <holdingsleep>
    800032c4:	cd09                	beqz	a0,800032de <iunlock+0x34>
    800032c6:	449c                	lw	a5,8(s1)
    800032c8:	00f05b63          	blez	a5,800032de <iunlock+0x34>
  releasesleep(&ip->lock);
    800032cc:	854a                	mv	a0,s2
    800032ce:	26b000ef          	jal	80003d38 <releasesleep>
}
    800032d2:	60e2                	ld	ra,24(sp)
    800032d4:	6442                	ld	s0,16(sp)
    800032d6:	64a2                	ld	s1,8(sp)
    800032d8:	6902                	ld	s2,0(sp)
    800032da:	6105                	add	sp,sp,32
    800032dc:	8082                	ret
    panic("iunlock");
    800032de:	00004517          	auipc	a0,0x4
    800032e2:	39a50513          	add	a0,a0,922 # 80007678 <syscalls+0x1e8>
    800032e6:	c78fd0ef          	jal	8000075e <panic>

00000000800032ea <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800032ea:	7179                	add	sp,sp,-48
    800032ec:	f406                	sd	ra,40(sp)
    800032ee:	f022                	sd	s0,32(sp)
    800032f0:	ec26                	sd	s1,24(sp)
    800032f2:	e84a                	sd	s2,16(sp)
    800032f4:	e44e                	sd	s3,8(sp)
    800032f6:	e052                	sd	s4,0(sp)
    800032f8:	1800                	add	s0,sp,48
    800032fa:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    800032fc:	05050493          	add	s1,a0,80
    80003300:	08050913          	add	s2,a0,128
    80003304:	a021                	j	8000330c <itrunc+0x22>
    80003306:	0491                	add	s1,s1,4
    80003308:	01248b63          	beq	s1,s2,8000331e <itrunc+0x34>
    if(ip->addrs[i]){
    8000330c:	408c                	lw	a1,0(s1)
    8000330e:	dde5                	beqz	a1,80003306 <itrunc+0x1c>
      bfree(ip->dev, ip->addrs[i]);
    80003310:	0009a503          	lw	a0,0(s3)
    80003314:	9d1ff0ef          	jal	80002ce4 <bfree>
      ip->addrs[i] = 0;
    80003318:	0004a023          	sw	zero,0(s1)
    8000331c:	b7ed                	j	80003306 <itrunc+0x1c>
    }
  }

  if(ip->addrs[NDIRECT]){
    8000331e:	0809a583          	lw	a1,128(s3)
    80003322:	ed91                	bnez	a1,8000333e <itrunc+0x54>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003324:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003328:	854e                	mv	a0,s3
    8000332a:	e23ff0ef          	jal	8000314c <iupdate>
}
    8000332e:	70a2                	ld	ra,40(sp)
    80003330:	7402                	ld	s0,32(sp)
    80003332:	64e2                	ld	s1,24(sp)
    80003334:	6942                	ld	s2,16(sp)
    80003336:	69a2                	ld	s3,8(sp)
    80003338:	6a02                	ld	s4,0(sp)
    8000333a:	6145                	add	sp,sp,48
    8000333c:	8082                	ret
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000333e:	0009a503          	lw	a0,0(s3)
    80003342:	faaff0ef          	jal	80002aec <bread>
    80003346:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003348:	05850493          	add	s1,a0,88
    8000334c:	45850913          	add	s2,a0,1112
    80003350:	a021                	j	80003358 <itrunc+0x6e>
    80003352:	0491                	add	s1,s1,4
    80003354:	01248963          	beq	s1,s2,80003366 <itrunc+0x7c>
      if(a[j])
    80003358:	408c                	lw	a1,0(s1)
    8000335a:	dde5                	beqz	a1,80003352 <itrunc+0x68>
        bfree(ip->dev, a[j]);
    8000335c:	0009a503          	lw	a0,0(s3)
    80003360:	985ff0ef          	jal	80002ce4 <bfree>
    80003364:	b7fd                	j	80003352 <itrunc+0x68>
    brelse(bp);
    80003366:	8552                	mv	a0,s4
    80003368:	88dff0ef          	jal	80002bf4 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    8000336c:	0809a583          	lw	a1,128(s3)
    80003370:	0009a503          	lw	a0,0(s3)
    80003374:	971ff0ef          	jal	80002ce4 <bfree>
    ip->addrs[NDIRECT] = 0;
    80003378:	0809a023          	sw	zero,128(s3)
    8000337c:	b765                	j	80003324 <itrunc+0x3a>

000000008000337e <iput>:
{
    8000337e:	1101                	add	sp,sp,-32
    80003380:	ec06                	sd	ra,24(sp)
    80003382:	e822                	sd	s0,16(sp)
    80003384:	e426                	sd	s1,8(sp)
    80003386:	e04a                	sd	s2,0(sp)
    80003388:	1000                	add	s0,sp,32
    8000338a:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    8000338c:	0001b517          	auipc	a0,0x1b
    80003390:	c5c50513          	add	a0,a0,-932 # 8001dfe8 <itable>
    80003394:	80dfd0ef          	jal	80000ba0 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003398:	4498                	lw	a4,8(s1)
    8000339a:	4785                	li	a5,1
    8000339c:	02f70163          	beq	a4,a5,800033be <iput+0x40>
  ip->ref--;
    800033a0:	449c                	lw	a5,8(s1)
    800033a2:	37fd                	addw	a5,a5,-1
    800033a4:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800033a6:	0001b517          	auipc	a0,0x1b
    800033aa:	c4250513          	add	a0,a0,-958 # 8001dfe8 <itable>
    800033ae:	88bfd0ef          	jal	80000c38 <release>
}
    800033b2:	60e2                	ld	ra,24(sp)
    800033b4:	6442                	ld	s0,16(sp)
    800033b6:	64a2                	ld	s1,8(sp)
    800033b8:	6902                	ld	s2,0(sp)
    800033ba:	6105                	add	sp,sp,32
    800033bc:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800033be:	40bc                	lw	a5,64(s1)
    800033c0:	d3e5                	beqz	a5,800033a0 <iput+0x22>
    800033c2:	04a49783          	lh	a5,74(s1)
    800033c6:	ffe9                	bnez	a5,800033a0 <iput+0x22>
    acquiresleep(&ip->lock);
    800033c8:	01048913          	add	s2,s1,16
    800033cc:	854a                	mv	a0,s2
    800033ce:	125000ef          	jal	80003cf2 <acquiresleep>
    release(&itable.lock);
    800033d2:	0001b517          	auipc	a0,0x1b
    800033d6:	c1650513          	add	a0,a0,-1002 # 8001dfe8 <itable>
    800033da:	85ffd0ef          	jal	80000c38 <release>
    itrunc(ip);
    800033de:	8526                	mv	a0,s1
    800033e0:	f0bff0ef          	jal	800032ea <itrunc>
    ip->type = 0;
    800033e4:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    800033e8:	8526                	mv	a0,s1
    800033ea:	d63ff0ef          	jal	8000314c <iupdate>
    ip->valid = 0;
    800033ee:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800033f2:	854a                	mv	a0,s2
    800033f4:	145000ef          	jal	80003d38 <releasesleep>
    acquire(&itable.lock);
    800033f8:	0001b517          	auipc	a0,0x1b
    800033fc:	bf050513          	add	a0,a0,-1040 # 8001dfe8 <itable>
    80003400:	fa0fd0ef          	jal	80000ba0 <acquire>
    80003404:	bf71                	j	800033a0 <iput+0x22>

0000000080003406 <iunlockput>:
{
    80003406:	1101                	add	sp,sp,-32
    80003408:	ec06                	sd	ra,24(sp)
    8000340a:	e822                	sd	s0,16(sp)
    8000340c:	e426                	sd	s1,8(sp)
    8000340e:	1000                	add	s0,sp,32
    80003410:	84aa                	mv	s1,a0
  iunlock(ip);
    80003412:	e99ff0ef          	jal	800032aa <iunlock>
  iput(ip);
    80003416:	8526                	mv	a0,s1
    80003418:	f67ff0ef          	jal	8000337e <iput>
}
    8000341c:	60e2                	ld	ra,24(sp)
    8000341e:	6442                	ld	s0,16(sp)
    80003420:	64a2                	ld	s1,8(sp)
    80003422:	6105                	add	sp,sp,32
    80003424:	8082                	ret

0000000080003426 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003426:	1141                	add	sp,sp,-16
    80003428:	e422                	sd	s0,8(sp)
    8000342a:	0800                	add	s0,sp,16
  st->dev = ip->dev;
    8000342c:	411c                	lw	a5,0(a0)
    8000342e:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003430:	415c                	lw	a5,4(a0)
    80003432:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003434:	04451783          	lh	a5,68(a0)
    80003438:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    8000343c:	04a51783          	lh	a5,74(a0)
    80003440:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003444:	04c56783          	lwu	a5,76(a0)
    80003448:	e99c                	sd	a5,16(a1)
}
    8000344a:	6422                	ld	s0,8(sp)
    8000344c:	0141                	add	sp,sp,16
    8000344e:	8082                	ret

0000000080003450 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003450:	457c                	lw	a5,76(a0)
    80003452:	0cd7ef63          	bltu	a5,a3,80003530 <readi+0xe0>
{
    80003456:	7159                	add	sp,sp,-112
    80003458:	f486                	sd	ra,104(sp)
    8000345a:	f0a2                	sd	s0,96(sp)
    8000345c:	eca6                	sd	s1,88(sp)
    8000345e:	e8ca                	sd	s2,80(sp)
    80003460:	e4ce                	sd	s3,72(sp)
    80003462:	e0d2                	sd	s4,64(sp)
    80003464:	fc56                	sd	s5,56(sp)
    80003466:	f85a                	sd	s6,48(sp)
    80003468:	f45e                	sd	s7,40(sp)
    8000346a:	f062                	sd	s8,32(sp)
    8000346c:	ec66                	sd	s9,24(sp)
    8000346e:	e86a                	sd	s10,16(sp)
    80003470:	e46e                	sd	s11,8(sp)
    80003472:	1880                	add	s0,sp,112
    80003474:	8b2a                	mv	s6,a0
    80003476:	8bae                	mv	s7,a1
    80003478:	8a32                	mv	s4,a2
    8000347a:	84b6                	mv	s1,a3
    8000347c:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    8000347e:	9f35                	addw	a4,a4,a3
    return 0;
    80003480:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003482:	08d76663          	bltu	a4,a3,8000350e <readi+0xbe>
  if(off + n > ip->size)
    80003486:	00e7f463          	bgeu	a5,a4,8000348e <readi+0x3e>
    n = ip->size - off;
    8000348a:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    8000348e:	080a8f63          	beqz	s5,8000352c <readi+0xdc>
    80003492:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003494:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003498:	5c7d                	li	s8,-1
    8000349a:	a80d                	j	800034cc <readi+0x7c>
    8000349c:	020d1d93          	sll	s11,s10,0x20
    800034a0:	020ddd93          	srl	s11,s11,0x20
    800034a4:	05890613          	add	a2,s2,88
    800034a8:	86ee                	mv	a3,s11
    800034aa:	963a                	add	a2,a2,a4
    800034ac:	85d2                	mv	a1,s4
    800034ae:	855e                	mv	a0,s7
    800034b0:	ccffe0ef          	jal	8000217e <either_copyout>
    800034b4:	05850763          	beq	a0,s8,80003502 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800034b8:	854a                	mv	a0,s2
    800034ba:	f3aff0ef          	jal	80002bf4 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800034be:	013d09bb          	addw	s3,s10,s3
    800034c2:	009d04bb          	addw	s1,s10,s1
    800034c6:	9a6e                	add	s4,s4,s11
    800034c8:	0559f163          	bgeu	s3,s5,8000350a <readi+0xba>
    uint addr = bmap(ip, off/BSIZE);
    800034cc:	00a4d59b          	srlw	a1,s1,0xa
    800034d0:	855a                	mv	a0,s6
    800034d2:	98dff0ef          	jal	80002e5e <bmap>
    800034d6:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800034da:	c985                	beqz	a1,8000350a <readi+0xba>
    bp = bread(ip->dev, addr);
    800034dc:	000b2503          	lw	a0,0(s6)
    800034e0:	e0cff0ef          	jal	80002aec <bread>
    800034e4:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800034e6:	3ff4f713          	and	a4,s1,1023
    800034ea:	40ec87bb          	subw	a5,s9,a4
    800034ee:	413a86bb          	subw	a3,s5,s3
    800034f2:	8d3e                	mv	s10,a5
    800034f4:	2781                	sext.w	a5,a5
    800034f6:	0006861b          	sext.w	a2,a3
    800034fa:	faf671e3          	bgeu	a2,a5,8000349c <readi+0x4c>
    800034fe:	8d36                	mv	s10,a3
    80003500:	bf71                	j	8000349c <readi+0x4c>
      brelse(bp);
    80003502:	854a                	mv	a0,s2
    80003504:	ef0ff0ef          	jal	80002bf4 <brelse>
      tot = -1;
    80003508:	59fd                	li	s3,-1
  }
  return tot;
    8000350a:	0009851b          	sext.w	a0,s3
}
    8000350e:	70a6                	ld	ra,104(sp)
    80003510:	7406                	ld	s0,96(sp)
    80003512:	64e6                	ld	s1,88(sp)
    80003514:	6946                	ld	s2,80(sp)
    80003516:	69a6                	ld	s3,72(sp)
    80003518:	6a06                	ld	s4,64(sp)
    8000351a:	7ae2                	ld	s5,56(sp)
    8000351c:	7b42                	ld	s6,48(sp)
    8000351e:	7ba2                	ld	s7,40(sp)
    80003520:	7c02                	ld	s8,32(sp)
    80003522:	6ce2                	ld	s9,24(sp)
    80003524:	6d42                	ld	s10,16(sp)
    80003526:	6da2                	ld	s11,8(sp)
    80003528:	6165                	add	sp,sp,112
    8000352a:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    8000352c:	89d6                	mv	s3,s5
    8000352e:	bff1                	j	8000350a <readi+0xba>
    return 0;
    80003530:	4501                	li	a0,0
}
    80003532:	8082                	ret

0000000080003534 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003534:	457c                	lw	a5,76(a0)
    80003536:	0ed7ea63          	bltu	a5,a3,8000362a <writei+0xf6>
{
    8000353a:	7159                	add	sp,sp,-112
    8000353c:	f486                	sd	ra,104(sp)
    8000353e:	f0a2                	sd	s0,96(sp)
    80003540:	eca6                	sd	s1,88(sp)
    80003542:	e8ca                	sd	s2,80(sp)
    80003544:	e4ce                	sd	s3,72(sp)
    80003546:	e0d2                	sd	s4,64(sp)
    80003548:	fc56                	sd	s5,56(sp)
    8000354a:	f85a                	sd	s6,48(sp)
    8000354c:	f45e                	sd	s7,40(sp)
    8000354e:	f062                	sd	s8,32(sp)
    80003550:	ec66                	sd	s9,24(sp)
    80003552:	e86a                	sd	s10,16(sp)
    80003554:	e46e                	sd	s11,8(sp)
    80003556:	1880                	add	s0,sp,112
    80003558:	8aaa                	mv	s5,a0
    8000355a:	8bae                	mv	s7,a1
    8000355c:	8a32                	mv	s4,a2
    8000355e:	8936                	mv	s2,a3
    80003560:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003562:	00e687bb          	addw	a5,a3,a4
    80003566:	0cd7e463          	bltu	a5,a3,8000362e <writei+0xfa>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    8000356a:	00043737          	lui	a4,0x43
    8000356e:	0cf76263          	bltu	a4,a5,80003632 <writei+0xfe>
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003572:	0a0b0a63          	beqz	s6,80003626 <writei+0xf2>
    80003576:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003578:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    8000357c:	5c7d                	li	s8,-1
    8000357e:	a825                	j	800035b6 <writei+0x82>
    80003580:	020d1d93          	sll	s11,s10,0x20
    80003584:	020ddd93          	srl	s11,s11,0x20
    80003588:	05848513          	add	a0,s1,88
    8000358c:	86ee                	mv	a3,s11
    8000358e:	8652                	mv	a2,s4
    80003590:	85de                	mv	a1,s7
    80003592:	953a                	add	a0,a0,a4
    80003594:	c35fe0ef          	jal	800021c8 <either_copyin>
    80003598:	05850a63          	beq	a0,s8,800035ec <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    8000359c:	8526                	mv	a0,s1
    8000359e:	64e000ef          	jal	80003bec <log_write>
    brelse(bp);
    800035a2:	8526                	mv	a0,s1
    800035a4:	e50ff0ef          	jal	80002bf4 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800035a8:	013d09bb          	addw	s3,s10,s3
    800035ac:	012d093b          	addw	s2,s10,s2
    800035b0:	9a6e                	add	s4,s4,s11
    800035b2:	0569f063          	bgeu	s3,s6,800035f2 <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    800035b6:	00a9559b          	srlw	a1,s2,0xa
    800035ba:	8556                	mv	a0,s5
    800035bc:	8a3ff0ef          	jal	80002e5e <bmap>
    800035c0:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    800035c4:	c59d                	beqz	a1,800035f2 <writei+0xbe>
    bp = bread(ip->dev, addr);
    800035c6:	000aa503          	lw	a0,0(s5)
    800035ca:	d22ff0ef          	jal	80002aec <bread>
    800035ce:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800035d0:	3ff97713          	and	a4,s2,1023
    800035d4:	40ec87bb          	subw	a5,s9,a4
    800035d8:	413b06bb          	subw	a3,s6,s3
    800035dc:	8d3e                	mv	s10,a5
    800035de:	2781                	sext.w	a5,a5
    800035e0:	0006861b          	sext.w	a2,a3
    800035e4:	f8f67ee3          	bgeu	a2,a5,80003580 <writei+0x4c>
    800035e8:	8d36                	mv	s10,a3
    800035ea:	bf59                	j	80003580 <writei+0x4c>
      brelse(bp);
    800035ec:	8526                	mv	a0,s1
    800035ee:	e06ff0ef          	jal	80002bf4 <brelse>
  }

  if(off > ip->size)
    800035f2:	04caa783          	lw	a5,76(s5)
    800035f6:	0127f463          	bgeu	a5,s2,800035fe <writei+0xca>
    ip->size = off;
    800035fa:	052aa623          	sw	s2,76(s5)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    800035fe:	8556                	mv	a0,s5
    80003600:	b4dff0ef          	jal	8000314c <iupdate>

  return tot;
    80003604:	0009851b          	sext.w	a0,s3
}
    80003608:	70a6                	ld	ra,104(sp)
    8000360a:	7406                	ld	s0,96(sp)
    8000360c:	64e6                	ld	s1,88(sp)
    8000360e:	6946                	ld	s2,80(sp)
    80003610:	69a6                	ld	s3,72(sp)
    80003612:	6a06                	ld	s4,64(sp)
    80003614:	7ae2                	ld	s5,56(sp)
    80003616:	7b42                	ld	s6,48(sp)
    80003618:	7ba2                	ld	s7,40(sp)
    8000361a:	7c02                	ld	s8,32(sp)
    8000361c:	6ce2                	ld	s9,24(sp)
    8000361e:	6d42                	ld	s10,16(sp)
    80003620:	6da2                	ld	s11,8(sp)
    80003622:	6165                	add	sp,sp,112
    80003624:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003626:	89da                	mv	s3,s6
    80003628:	bfd9                	j	800035fe <writei+0xca>
    return -1;
    8000362a:	557d                	li	a0,-1
}
    8000362c:	8082                	ret
    return -1;
    8000362e:	557d                	li	a0,-1
    80003630:	bfe1                	j	80003608 <writei+0xd4>
    return -1;
    80003632:	557d                	li	a0,-1
    80003634:	bfd1                	j	80003608 <writei+0xd4>

0000000080003636 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003636:	1141                	add	sp,sp,-16
    80003638:	e406                	sd	ra,8(sp)
    8000363a:	e022                	sd	s0,0(sp)
    8000363c:	0800                	add	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    8000363e:	4639                	li	a2,14
    80003640:	f00fd0ef          	jal	80000d40 <strncmp>
}
    80003644:	60a2                	ld	ra,8(sp)
    80003646:	6402                	ld	s0,0(sp)
    80003648:	0141                	add	sp,sp,16
    8000364a:	8082                	ret

000000008000364c <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    8000364c:	7139                	add	sp,sp,-64
    8000364e:	fc06                	sd	ra,56(sp)
    80003650:	f822                	sd	s0,48(sp)
    80003652:	f426                	sd	s1,40(sp)
    80003654:	f04a                	sd	s2,32(sp)
    80003656:	ec4e                	sd	s3,24(sp)
    80003658:	e852                	sd	s4,16(sp)
    8000365a:	0080                	add	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    8000365c:	04451703          	lh	a4,68(a0)
    80003660:	4785                	li	a5,1
    80003662:	00f71a63          	bne	a4,a5,80003676 <dirlookup+0x2a>
    80003666:	892a                	mv	s2,a0
    80003668:	89ae                	mv	s3,a1
    8000366a:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    8000366c:	457c                	lw	a5,76(a0)
    8000366e:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003670:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003672:	e39d                	bnez	a5,80003698 <dirlookup+0x4c>
    80003674:	a095                	j	800036d8 <dirlookup+0x8c>
    panic("dirlookup not DIR");
    80003676:	00004517          	auipc	a0,0x4
    8000367a:	00a50513          	add	a0,a0,10 # 80007680 <syscalls+0x1f0>
    8000367e:	8e0fd0ef          	jal	8000075e <panic>
      panic("dirlookup read");
    80003682:	00004517          	auipc	a0,0x4
    80003686:	01650513          	add	a0,a0,22 # 80007698 <syscalls+0x208>
    8000368a:	8d4fd0ef          	jal	8000075e <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    8000368e:	24c1                	addw	s1,s1,16
    80003690:	04c92783          	lw	a5,76(s2)
    80003694:	04f4f163          	bgeu	s1,a5,800036d6 <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003698:	4741                	li	a4,16
    8000369a:	86a6                	mv	a3,s1
    8000369c:	fc040613          	add	a2,s0,-64
    800036a0:	4581                	li	a1,0
    800036a2:	854a                	mv	a0,s2
    800036a4:	dadff0ef          	jal	80003450 <readi>
    800036a8:	47c1                	li	a5,16
    800036aa:	fcf51ce3          	bne	a0,a5,80003682 <dirlookup+0x36>
    if(de.inum == 0)
    800036ae:	fc045783          	lhu	a5,-64(s0)
    800036b2:	dff1                	beqz	a5,8000368e <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    800036b4:	fc240593          	add	a1,s0,-62
    800036b8:	854e                	mv	a0,s3
    800036ba:	f7dff0ef          	jal	80003636 <namecmp>
    800036be:	f961                	bnez	a0,8000368e <dirlookup+0x42>
      if(poff)
    800036c0:	000a0463          	beqz	s4,800036c8 <dirlookup+0x7c>
        *poff = off;
    800036c4:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    800036c8:	fc045583          	lhu	a1,-64(s0)
    800036cc:	00092503          	lw	a0,0(s2)
    800036d0:	85dff0ef          	jal	80002f2c <iget>
    800036d4:	a011                	j	800036d8 <dirlookup+0x8c>
  return 0;
    800036d6:	4501                	li	a0,0
}
    800036d8:	70e2                	ld	ra,56(sp)
    800036da:	7442                	ld	s0,48(sp)
    800036dc:	74a2                	ld	s1,40(sp)
    800036de:	7902                	ld	s2,32(sp)
    800036e0:	69e2                	ld	s3,24(sp)
    800036e2:	6a42                	ld	s4,16(sp)
    800036e4:	6121                	add	sp,sp,64
    800036e6:	8082                	ret

00000000800036e8 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    800036e8:	711d                	add	sp,sp,-96
    800036ea:	ec86                	sd	ra,88(sp)
    800036ec:	e8a2                	sd	s0,80(sp)
    800036ee:	e4a6                	sd	s1,72(sp)
    800036f0:	e0ca                	sd	s2,64(sp)
    800036f2:	fc4e                	sd	s3,56(sp)
    800036f4:	f852                	sd	s4,48(sp)
    800036f6:	f456                	sd	s5,40(sp)
    800036f8:	f05a                	sd	s6,32(sp)
    800036fa:	ec5e                	sd	s7,24(sp)
    800036fc:	e862                	sd	s8,16(sp)
    800036fe:	e466                	sd	s9,8(sp)
    80003700:	1080                	add	s0,sp,96
    80003702:	84aa                	mv	s1,a0
    80003704:	8b2e                	mv	s6,a1
    80003706:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003708:	00054703          	lbu	a4,0(a0)
    8000370c:	02f00793          	li	a5,47
    80003710:	00f70e63          	beq	a4,a5,8000372c <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003714:	926fe0ef          	jal	8000183a <myproc>
    80003718:	15053503          	ld	a0,336(a0)
    8000371c:	aafff0ef          	jal	800031ca <idup>
    80003720:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003722:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80003726:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003728:	4b85                	li	s7,1
    8000372a:	a871                	j	800037c6 <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    8000372c:	4585                	li	a1,1
    8000372e:	4505                	li	a0,1
    80003730:	ffcff0ef          	jal	80002f2c <iget>
    80003734:	8a2a                	mv	s4,a0
    80003736:	b7f5                	j	80003722 <namex+0x3a>
      iunlockput(ip);
    80003738:	8552                	mv	a0,s4
    8000373a:	ccdff0ef          	jal	80003406 <iunlockput>
      return 0;
    8000373e:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003740:	8552                	mv	a0,s4
    80003742:	60e6                	ld	ra,88(sp)
    80003744:	6446                	ld	s0,80(sp)
    80003746:	64a6                	ld	s1,72(sp)
    80003748:	6906                	ld	s2,64(sp)
    8000374a:	79e2                	ld	s3,56(sp)
    8000374c:	7a42                	ld	s4,48(sp)
    8000374e:	7aa2                	ld	s5,40(sp)
    80003750:	7b02                	ld	s6,32(sp)
    80003752:	6be2                	ld	s7,24(sp)
    80003754:	6c42                	ld	s8,16(sp)
    80003756:	6ca2                	ld	s9,8(sp)
    80003758:	6125                	add	sp,sp,96
    8000375a:	8082                	ret
      iunlock(ip);
    8000375c:	8552                	mv	a0,s4
    8000375e:	b4dff0ef          	jal	800032aa <iunlock>
      return ip;
    80003762:	bff9                	j	80003740 <namex+0x58>
      iunlockput(ip);
    80003764:	8552                	mv	a0,s4
    80003766:	ca1ff0ef          	jal	80003406 <iunlockput>
      return 0;
    8000376a:	8a4e                	mv	s4,s3
    8000376c:	bfd1                	j	80003740 <namex+0x58>
  len = path - s;
    8000376e:	40998633          	sub	a2,s3,s1
    80003772:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    80003776:	099c5063          	bge	s8,s9,800037f6 <namex+0x10e>
    memmove(name, s, DIRSIZ);
    8000377a:	4639                	li	a2,14
    8000377c:	85a6                	mv	a1,s1
    8000377e:	8556                	mv	a0,s5
    80003780:	d50fd0ef          	jal	80000cd0 <memmove>
    80003784:	84ce                	mv	s1,s3
  while(*path == '/')
    80003786:	0004c783          	lbu	a5,0(s1)
    8000378a:	01279763          	bne	a5,s2,80003798 <namex+0xb0>
    path++;
    8000378e:	0485                	add	s1,s1,1
  while(*path == '/')
    80003790:	0004c783          	lbu	a5,0(s1)
    80003794:	ff278de3          	beq	a5,s2,8000378e <namex+0xa6>
    ilock(ip);
    80003798:	8552                	mv	a0,s4
    8000379a:	a67ff0ef          	jal	80003200 <ilock>
    if(ip->type != T_DIR){
    8000379e:	044a1783          	lh	a5,68(s4)
    800037a2:	f9779be3          	bne	a5,s7,80003738 <namex+0x50>
    if(nameiparent && *path == '\0'){
    800037a6:	000b0563          	beqz	s6,800037b0 <namex+0xc8>
    800037aa:	0004c783          	lbu	a5,0(s1)
    800037ae:	d7dd                	beqz	a5,8000375c <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    800037b0:	4601                	li	a2,0
    800037b2:	85d6                	mv	a1,s5
    800037b4:	8552                	mv	a0,s4
    800037b6:	e97ff0ef          	jal	8000364c <dirlookup>
    800037ba:	89aa                	mv	s3,a0
    800037bc:	d545                	beqz	a0,80003764 <namex+0x7c>
    iunlockput(ip);
    800037be:	8552                	mv	a0,s4
    800037c0:	c47ff0ef          	jal	80003406 <iunlockput>
    ip = next;
    800037c4:	8a4e                	mv	s4,s3
  while(*path == '/')
    800037c6:	0004c783          	lbu	a5,0(s1)
    800037ca:	01279763          	bne	a5,s2,800037d8 <namex+0xf0>
    path++;
    800037ce:	0485                	add	s1,s1,1
  while(*path == '/')
    800037d0:	0004c783          	lbu	a5,0(s1)
    800037d4:	ff278de3          	beq	a5,s2,800037ce <namex+0xe6>
  if(*path == 0)
    800037d8:	cb8d                	beqz	a5,8000380a <namex+0x122>
  while(*path != '/' && *path != 0)
    800037da:	0004c783          	lbu	a5,0(s1)
    800037de:	89a6                	mv	s3,s1
  len = path - s;
    800037e0:	4c81                	li	s9,0
    800037e2:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    800037e4:	01278963          	beq	a5,s2,800037f6 <namex+0x10e>
    800037e8:	d3d9                	beqz	a5,8000376e <namex+0x86>
    path++;
    800037ea:	0985                	add	s3,s3,1
  while(*path != '/' && *path != 0)
    800037ec:	0009c783          	lbu	a5,0(s3)
    800037f0:	ff279ce3          	bne	a5,s2,800037e8 <namex+0x100>
    800037f4:	bfad                	j	8000376e <namex+0x86>
    memmove(name, s, len);
    800037f6:	2601                	sext.w	a2,a2
    800037f8:	85a6                	mv	a1,s1
    800037fa:	8556                	mv	a0,s5
    800037fc:	cd4fd0ef          	jal	80000cd0 <memmove>
    name[len] = 0;
    80003800:	9cd6                	add	s9,s9,s5
    80003802:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80003806:	84ce                	mv	s1,s3
    80003808:	bfbd                	j	80003786 <namex+0x9e>
  if(nameiparent){
    8000380a:	f20b0be3          	beqz	s6,80003740 <namex+0x58>
    iput(ip);
    8000380e:	8552                	mv	a0,s4
    80003810:	b6fff0ef          	jal	8000337e <iput>
    return 0;
    80003814:	4a01                	li	s4,0
    80003816:	b72d                	j	80003740 <namex+0x58>

0000000080003818 <dirlink>:
{
    80003818:	7139                	add	sp,sp,-64
    8000381a:	fc06                	sd	ra,56(sp)
    8000381c:	f822                	sd	s0,48(sp)
    8000381e:	f426                	sd	s1,40(sp)
    80003820:	f04a                	sd	s2,32(sp)
    80003822:	ec4e                	sd	s3,24(sp)
    80003824:	e852                	sd	s4,16(sp)
    80003826:	0080                	add	s0,sp,64
    80003828:	892a                	mv	s2,a0
    8000382a:	8a2e                	mv	s4,a1
    8000382c:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    8000382e:	4601                	li	a2,0
    80003830:	e1dff0ef          	jal	8000364c <dirlookup>
    80003834:	e52d                	bnez	a0,8000389e <dirlink+0x86>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003836:	04c92483          	lw	s1,76(s2)
    8000383a:	c48d                	beqz	s1,80003864 <dirlink+0x4c>
    8000383c:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000383e:	4741                	li	a4,16
    80003840:	86a6                	mv	a3,s1
    80003842:	fc040613          	add	a2,s0,-64
    80003846:	4581                	li	a1,0
    80003848:	854a                	mv	a0,s2
    8000384a:	c07ff0ef          	jal	80003450 <readi>
    8000384e:	47c1                	li	a5,16
    80003850:	04f51b63          	bne	a0,a5,800038a6 <dirlink+0x8e>
    if(de.inum == 0)
    80003854:	fc045783          	lhu	a5,-64(s0)
    80003858:	c791                	beqz	a5,80003864 <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    8000385a:	24c1                	addw	s1,s1,16
    8000385c:	04c92783          	lw	a5,76(s2)
    80003860:	fcf4efe3          	bltu	s1,a5,8000383e <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80003864:	4639                	li	a2,14
    80003866:	85d2                	mv	a1,s4
    80003868:	fc240513          	add	a0,s0,-62
    8000386c:	d10fd0ef          	jal	80000d7c <strncpy>
  de.inum = inum;
    80003870:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003874:	4741                	li	a4,16
    80003876:	86a6                	mv	a3,s1
    80003878:	fc040613          	add	a2,s0,-64
    8000387c:	4581                	li	a1,0
    8000387e:	854a                	mv	a0,s2
    80003880:	cb5ff0ef          	jal	80003534 <writei>
    80003884:	1541                	add	a0,a0,-16
    80003886:	00a03533          	snez	a0,a0
    8000388a:	40a00533          	neg	a0,a0
}
    8000388e:	70e2                	ld	ra,56(sp)
    80003890:	7442                	ld	s0,48(sp)
    80003892:	74a2                	ld	s1,40(sp)
    80003894:	7902                	ld	s2,32(sp)
    80003896:	69e2                	ld	s3,24(sp)
    80003898:	6a42                	ld	s4,16(sp)
    8000389a:	6121                	add	sp,sp,64
    8000389c:	8082                	ret
    iput(ip);
    8000389e:	ae1ff0ef          	jal	8000337e <iput>
    return -1;
    800038a2:	557d                	li	a0,-1
    800038a4:	b7ed                	j	8000388e <dirlink+0x76>
      panic("dirlink read");
    800038a6:	00004517          	auipc	a0,0x4
    800038aa:	e0250513          	add	a0,a0,-510 # 800076a8 <syscalls+0x218>
    800038ae:	eb1fc0ef          	jal	8000075e <panic>

00000000800038b2 <namei>:

struct inode*
namei(char *path)
{
    800038b2:	1101                	add	sp,sp,-32
    800038b4:	ec06                	sd	ra,24(sp)
    800038b6:	e822                	sd	s0,16(sp)
    800038b8:	1000                	add	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    800038ba:	fe040613          	add	a2,s0,-32
    800038be:	4581                	li	a1,0
    800038c0:	e29ff0ef          	jal	800036e8 <namex>
}
    800038c4:	60e2                	ld	ra,24(sp)
    800038c6:	6442                	ld	s0,16(sp)
    800038c8:	6105                	add	sp,sp,32
    800038ca:	8082                	ret

00000000800038cc <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    800038cc:	1141                	add	sp,sp,-16
    800038ce:	e406                	sd	ra,8(sp)
    800038d0:	e022                	sd	s0,0(sp)
    800038d2:	0800                	add	s0,sp,16
    800038d4:	862e                	mv	a2,a1
  return namex(path, 1, name);
    800038d6:	4585                	li	a1,1
    800038d8:	e11ff0ef          	jal	800036e8 <namex>
}
    800038dc:	60a2                	ld	ra,8(sp)
    800038de:	6402                	ld	s0,0(sp)
    800038e0:	0141                	add	sp,sp,16
    800038e2:	8082                	ret

00000000800038e4 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    800038e4:	1101                	add	sp,sp,-32
    800038e6:	ec06                	sd	ra,24(sp)
    800038e8:	e822                	sd	s0,16(sp)
    800038ea:	e426                	sd	s1,8(sp)
    800038ec:	e04a                	sd	s2,0(sp)
    800038ee:	1000                	add	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    800038f0:	0001c917          	auipc	s2,0x1c
    800038f4:	1a090913          	add	s2,s2,416 # 8001fa90 <log>
    800038f8:	01892583          	lw	a1,24(s2)
    800038fc:	02892503          	lw	a0,40(s2)
    80003900:	9ecff0ef          	jal	80002aec <bread>
    80003904:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003906:	02c92603          	lw	a2,44(s2)
    8000390a:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    8000390c:	00c05f63          	blez	a2,8000392a <write_head+0x46>
    80003910:	0001c717          	auipc	a4,0x1c
    80003914:	1b070713          	add	a4,a4,432 # 8001fac0 <log+0x30>
    80003918:	87aa                	mv	a5,a0
    8000391a:	060a                	sll	a2,a2,0x2
    8000391c:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    8000391e:	4314                	lw	a3,0(a4)
    80003920:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003922:	0711                	add	a4,a4,4
    80003924:	0791                	add	a5,a5,4
    80003926:	fec79ce3          	bne	a5,a2,8000391e <write_head+0x3a>
  }
  bwrite(buf);
    8000392a:	8526                	mv	a0,s1
    8000392c:	a96ff0ef          	jal	80002bc2 <bwrite>
  brelse(buf);
    80003930:	8526                	mv	a0,s1
    80003932:	ac2ff0ef          	jal	80002bf4 <brelse>
}
    80003936:	60e2                	ld	ra,24(sp)
    80003938:	6442                	ld	s0,16(sp)
    8000393a:	64a2                	ld	s1,8(sp)
    8000393c:	6902                	ld	s2,0(sp)
    8000393e:	6105                	add	sp,sp,32
    80003940:	8082                	ret

0000000080003942 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003942:	0001c797          	auipc	a5,0x1c
    80003946:	17a7a783          	lw	a5,378(a5) # 8001fabc <log+0x2c>
    8000394a:	08f05f63          	blez	a5,800039e8 <install_trans+0xa6>
{
    8000394e:	7139                	add	sp,sp,-64
    80003950:	fc06                	sd	ra,56(sp)
    80003952:	f822                	sd	s0,48(sp)
    80003954:	f426                	sd	s1,40(sp)
    80003956:	f04a                	sd	s2,32(sp)
    80003958:	ec4e                	sd	s3,24(sp)
    8000395a:	e852                	sd	s4,16(sp)
    8000395c:	e456                	sd	s5,8(sp)
    8000395e:	e05a                	sd	s6,0(sp)
    80003960:	0080                	add	s0,sp,64
    80003962:	8b2a                	mv	s6,a0
    80003964:	0001ca97          	auipc	s5,0x1c
    80003968:	15ca8a93          	add	s5,s5,348 # 8001fac0 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000396c:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    8000396e:	0001c997          	auipc	s3,0x1c
    80003972:	12298993          	add	s3,s3,290 # 8001fa90 <log>
    80003976:	a829                	j	80003990 <install_trans+0x4e>
    brelse(lbuf);
    80003978:	854a                	mv	a0,s2
    8000397a:	a7aff0ef          	jal	80002bf4 <brelse>
    brelse(dbuf);
    8000397e:	8526                	mv	a0,s1
    80003980:	a74ff0ef          	jal	80002bf4 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003984:	2a05                	addw	s4,s4,1
    80003986:	0a91                	add	s5,s5,4
    80003988:	02c9a783          	lw	a5,44(s3)
    8000398c:	04fa5463          	bge	s4,a5,800039d4 <install_trans+0x92>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003990:	0189a583          	lw	a1,24(s3)
    80003994:	014585bb          	addw	a1,a1,s4
    80003998:	2585                	addw	a1,a1,1
    8000399a:	0289a503          	lw	a0,40(s3)
    8000399e:	94eff0ef          	jal	80002aec <bread>
    800039a2:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    800039a4:	000aa583          	lw	a1,0(s5)
    800039a8:	0289a503          	lw	a0,40(s3)
    800039ac:	940ff0ef          	jal	80002aec <bread>
    800039b0:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    800039b2:	40000613          	li	a2,1024
    800039b6:	05890593          	add	a1,s2,88
    800039ba:	05850513          	add	a0,a0,88
    800039be:	b12fd0ef          	jal	80000cd0 <memmove>
    bwrite(dbuf);  // write dst to disk
    800039c2:	8526                	mv	a0,s1
    800039c4:	9feff0ef          	jal	80002bc2 <bwrite>
    if(recovering == 0)
    800039c8:	fa0b18e3          	bnez	s6,80003978 <install_trans+0x36>
      bunpin(dbuf);
    800039cc:	8526                	mv	a0,s1
    800039ce:	ae2ff0ef          	jal	80002cb0 <bunpin>
    800039d2:	b75d                	j	80003978 <install_trans+0x36>
}
    800039d4:	70e2                	ld	ra,56(sp)
    800039d6:	7442                	ld	s0,48(sp)
    800039d8:	74a2                	ld	s1,40(sp)
    800039da:	7902                	ld	s2,32(sp)
    800039dc:	69e2                	ld	s3,24(sp)
    800039de:	6a42                	ld	s4,16(sp)
    800039e0:	6aa2                	ld	s5,8(sp)
    800039e2:	6b02                	ld	s6,0(sp)
    800039e4:	6121                	add	sp,sp,64
    800039e6:	8082                	ret
    800039e8:	8082                	ret

00000000800039ea <initlog>:
{
    800039ea:	7179                	add	sp,sp,-48
    800039ec:	f406                	sd	ra,40(sp)
    800039ee:	f022                	sd	s0,32(sp)
    800039f0:	ec26                	sd	s1,24(sp)
    800039f2:	e84a                	sd	s2,16(sp)
    800039f4:	e44e                	sd	s3,8(sp)
    800039f6:	1800                	add	s0,sp,48
    800039f8:	892a                	mv	s2,a0
    800039fa:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800039fc:	0001c497          	auipc	s1,0x1c
    80003a00:	09448493          	add	s1,s1,148 # 8001fa90 <log>
    80003a04:	00004597          	auipc	a1,0x4
    80003a08:	cb458593          	add	a1,a1,-844 # 800076b8 <syscalls+0x228>
    80003a0c:	8526                	mv	a0,s1
    80003a0e:	912fd0ef          	jal	80000b20 <initlock>
  log.start = sb->logstart;
    80003a12:	0149a583          	lw	a1,20(s3)
    80003a16:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    80003a18:	0109a783          	lw	a5,16(s3)
    80003a1c:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    80003a1e:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    80003a22:	854a                	mv	a0,s2
    80003a24:	8c8ff0ef          	jal	80002aec <bread>
  log.lh.n = lh->n;
    80003a28:	4d30                	lw	a2,88(a0)
    80003a2a:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    80003a2c:	00c05f63          	blez	a2,80003a4a <initlog+0x60>
    80003a30:	87aa                	mv	a5,a0
    80003a32:	0001c717          	auipc	a4,0x1c
    80003a36:	08e70713          	add	a4,a4,142 # 8001fac0 <log+0x30>
    80003a3a:	060a                	sll	a2,a2,0x2
    80003a3c:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003a3e:	4ff4                	lw	a3,92(a5)
    80003a40:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003a42:	0791                	add	a5,a5,4
    80003a44:	0711                	add	a4,a4,4
    80003a46:	fec79ce3          	bne	a5,a2,80003a3e <initlog+0x54>
  brelse(buf);
    80003a4a:	9aaff0ef          	jal	80002bf4 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003a4e:	4505                	li	a0,1
    80003a50:	ef3ff0ef          	jal	80003942 <install_trans>
  log.lh.n = 0;
    80003a54:	0001c797          	auipc	a5,0x1c
    80003a58:	0607a423          	sw	zero,104(a5) # 8001fabc <log+0x2c>
  write_head(); // clear the log
    80003a5c:	e89ff0ef          	jal	800038e4 <write_head>
}
    80003a60:	70a2                	ld	ra,40(sp)
    80003a62:	7402                	ld	s0,32(sp)
    80003a64:	64e2                	ld	s1,24(sp)
    80003a66:	6942                	ld	s2,16(sp)
    80003a68:	69a2                	ld	s3,8(sp)
    80003a6a:	6145                	add	sp,sp,48
    80003a6c:	8082                	ret

0000000080003a6e <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003a6e:	1101                	add	sp,sp,-32
    80003a70:	ec06                	sd	ra,24(sp)
    80003a72:	e822                	sd	s0,16(sp)
    80003a74:	e426                	sd	s1,8(sp)
    80003a76:	e04a                	sd	s2,0(sp)
    80003a78:	1000                	add	s0,sp,32
  acquire(&log.lock);
    80003a7a:	0001c517          	auipc	a0,0x1c
    80003a7e:	01650513          	add	a0,a0,22 # 8001fa90 <log>
    80003a82:	91efd0ef          	jal	80000ba0 <acquire>
  while(1){
    if(log.committing){
    80003a86:	0001c497          	auipc	s1,0x1c
    80003a8a:	00a48493          	add	s1,s1,10 # 8001fa90 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80003a8e:	4979                	li	s2,30
    80003a90:	a029                	j	80003a9a <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003a92:	85a6                	mv	a1,s1
    80003a94:	8526                	mv	a0,s1
    80003a96:	b8cfe0ef          	jal	80001e22 <sleep>
    if(log.committing){
    80003a9a:	50dc                	lw	a5,36(s1)
    80003a9c:	fbfd                	bnez	a5,80003a92 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    80003a9e:	5098                	lw	a4,32(s1)
    80003aa0:	2705                	addw	a4,a4,1
    80003aa2:	0027179b          	sllw	a5,a4,0x2
    80003aa6:	9fb9                	addw	a5,a5,a4
    80003aa8:	0017979b          	sllw	a5,a5,0x1
    80003aac:	54d4                	lw	a3,44(s1)
    80003aae:	9fb5                	addw	a5,a5,a3
    80003ab0:	00f95763          	bge	s2,a5,80003abe <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003ab4:	85a6                	mv	a1,s1
    80003ab6:	8526                	mv	a0,s1
    80003ab8:	b6afe0ef          	jal	80001e22 <sleep>
    80003abc:	bff9                	j	80003a9a <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003abe:	0001c517          	auipc	a0,0x1c
    80003ac2:	fd250513          	add	a0,a0,-46 # 8001fa90 <log>
    80003ac6:	d118                	sw	a4,32(a0)
      release(&log.lock);
    80003ac8:	970fd0ef          	jal	80000c38 <release>
      break;
    }
  }
}
    80003acc:	60e2                	ld	ra,24(sp)
    80003ace:	6442                	ld	s0,16(sp)
    80003ad0:	64a2                	ld	s1,8(sp)
    80003ad2:	6902                	ld	s2,0(sp)
    80003ad4:	6105                	add	sp,sp,32
    80003ad6:	8082                	ret

0000000080003ad8 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003ad8:	7139                	add	sp,sp,-64
    80003ada:	fc06                	sd	ra,56(sp)
    80003adc:	f822                	sd	s0,48(sp)
    80003ade:	f426                	sd	s1,40(sp)
    80003ae0:	f04a                	sd	s2,32(sp)
    80003ae2:	ec4e                	sd	s3,24(sp)
    80003ae4:	e852                	sd	s4,16(sp)
    80003ae6:	e456                	sd	s5,8(sp)
    80003ae8:	0080                	add	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003aea:	0001c497          	auipc	s1,0x1c
    80003aee:	fa648493          	add	s1,s1,-90 # 8001fa90 <log>
    80003af2:	8526                	mv	a0,s1
    80003af4:	8acfd0ef          	jal	80000ba0 <acquire>
  log.outstanding -= 1;
    80003af8:	509c                	lw	a5,32(s1)
    80003afa:	37fd                	addw	a5,a5,-1
    80003afc:	0007891b          	sext.w	s2,a5
    80003b00:	d09c                	sw	a5,32(s1)
  if(log.committing)
    80003b02:	50dc                	lw	a5,36(s1)
    80003b04:	ef9d                	bnez	a5,80003b42 <end_op+0x6a>
    panic("log.committing");
  if(log.outstanding == 0){
    80003b06:	04091463          	bnez	s2,80003b4e <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80003b0a:	0001c497          	auipc	s1,0x1c
    80003b0e:	f8648493          	add	s1,s1,-122 # 8001fa90 <log>
    80003b12:	4785                	li	a5,1
    80003b14:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003b16:	8526                	mv	a0,s1
    80003b18:	920fd0ef          	jal	80000c38 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003b1c:	54dc                	lw	a5,44(s1)
    80003b1e:	04f04b63          	bgtz	a5,80003b74 <end_op+0x9c>
    acquire(&log.lock);
    80003b22:	0001c497          	auipc	s1,0x1c
    80003b26:	f6e48493          	add	s1,s1,-146 # 8001fa90 <log>
    80003b2a:	8526                	mv	a0,s1
    80003b2c:	874fd0ef          	jal	80000ba0 <acquire>
    log.committing = 0;
    80003b30:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    80003b34:	8526                	mv	a0,s1
    80003b36:	b38fe0ef          	jal	80001e6e <wakeup>
    release(&log.lock);
    80003b3a:	8526                	mv	a0,s1
    80003b3c:	8fcfd0ef          	jal	80000c38 <release>
}
    80003b40:	a00d                	j	80003b62 <end_op+0x8a>
    panic("log.committing");
    80003b42:	00004517          	auipc	a0,0x4
    80003b46:	b7e50513          	add	a0,a0,-1154 # 800076c0 <syscalls+0x230>
    80003b4a:	c15fc0ef          	jal	8000075e <panic>
    wakeup(&log);
    80003b4e:	0001c497          	auipc	s1,0x1c
    80003b52:	f4248493          	add	s1,s1,-190 # 8001fa90 <log>
    80003b56:	8526                	mv	a0,s1
    80003b58:	b16fe0ef          	jal	80001e6e <wakeup>
  release(&log.lock);
    80003b5c:	8526                	mv	a0,s1
    80003b5e:	8dafd0ef          	jal	80000c38 <release>
}
    80003b62:	70e2                	ld	ra,56(sp)
    80003b64:	7442                	ld	s0,48(sp)
    80003b66:	74a2                	ld	s1,40(sp)
    80003b68:	7902                	ld	s2,32(sp)
    80003b6a:	69e2                	ld	s3,24(sp)
    80003b6c:	6a42                	ld	s4,16(sp)
    80003b6e:	6aa2                	ld	s5,8(sp)
    80003b70:	6121                	add	sp,sp,64
    80003b72:	8082                	ret
  for (tail = 0; tail < log.lh.n; tail++) {
    80003b74:	0001ca97          	auipc	s5,0x1c
    80003b78:	f4ca8a93          	add	s5,s5,-180 # 8001fac0 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003b7c:	0001ca17          	auipc	s4,0x1c
    80003b80:	f14a0a13          	add	s4,s4,-236 # 8001fa90 <log>
    80003b84:	018a2583          	lw	a1,24(s4)
    80003b88:	012585bb          	addw	a1,a1,s2
    80003b8c:	2585                	addw	a1,a1,1
    80003b8e:	028a2503          	lw	a0,40(s4)
    80003b92:	f5bfe0ef          	jal	80002aec <bread>
    80003b96:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003b98:	000aa583          	lw	a1,0(s5)
    80003b9c:	028a2503          	lw	a0,40(s4)
    80003ba0:	f4dfe0ef          	jal	80002aec <bread>
    80003ba4:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003ba6:	40000613          	li	a2,1024
    80003baa:	05850593          	add	a1,a0,88
    80003bae:	05848513          	add	a0,s1,88
    80003bb2:	91efd0ef          	jal	80000cd0 <memmove>
    bwrite(to);  // write the log
    80003bb6:	8526                	mv	a0,s1
    80003bb8:	80aff0ef          	jal	80002bc2 <bwrite>
    brelse(from);
    80003bbc:	854e                	mv	a0,s3
    80003bbe:	836ff0ef          	jal	80002bf4 <brelse>
    brelse(to);
    80003bc2:	8526                	mv	a0,s1
    80003bc4:	830ff0ef          	jal	80002bf4 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003bc8:	2905                	addw	s2,s2,1
    80003bca:	0a91                	add	s5,s5,4
    80003bcc:	02ca2783          	lw	a5,44(s4)
    80003bd0:	faf94ae3          	blt	s2,a5,80003b84 <end_op+0xac>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80003bd4:	d11ff0ef          	jal	800038e4 <write_head>
    install_trans(0); // Now install writes to home locations
    80003bd8:	4501                	li	a0,0
    80003bda:	d69ff0ef          	jal	80003942 <install_trans>
    log.lh.n = 0;
    80003bde:	0001c797          	auipc	a5,0x1c
    80003be2:	ec07af23          	sw	zero,-290(a5) # 8001fabc <log+0x2c>
    write_head();    // Erase the transaction from the log
    80003be6:	cffff0ef          	jal	800038e4 <write_head>
    80003bea:	bf25                	j	80003b22 <end_op+0x4a>

0000000080003bec <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003bec:	1101                	add	sp,sp,-32
    80003bee:	ec06                	sd	ra,24(sp)
    80003bf0:	e822                	sd	s0,16(sp)
    80003bf2:	e426                	sd	s1,8(sp)
    80003bf4:	e04a                	sd	s2,0(sp)
    80003bf6:	1000                	add	s0,sp,32
    80003bf8:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003bfa:	0001c917          	auipc	s2,0x1c
    80003bfe:	e9690913          	add	s2,s2,-362 # 8001fa90 <log>
    80003c02:	854a                	mv	a0,s2
    80003c04:	f9dfc0ef          	jal	80000ba0 <acquire>
  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    80003c08:	02c92603          	lw	a2,44(s2)
    80003c0c:	47f5                	li	a5,29
    80003c0e:	06c7c363          	blt	a5,a2,80003c74 <log_write+0x88>
    80003c12:	0001c797          	auipc	a5,0x1c
    80003c16:	e9a7a783          	lw	a5,-358(a5) # 8001faac <log+0x1c>
    80003c1a:	37fd                	addw	a5,a5,-1
    80003c1c:	04f65c63          	bge	a2,a5,80003c74 <log_write+0x88>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003c20:	0001c797          	auipc	a5,0x1c
    80003c24:	e907a783          	lw	a5,-368(a5) # 8001fab0 <log+0x20>
    80003c28:	04f05c63          	blez	a5,80003c80 <log_write+0x94>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003c2c:	4781                	li	a5,0
    80003c2e:	04c05f63          	blez	a2,80003c8c <log_write+0xa0>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003c32:	44cc                	lw	a1,12(s1)
    80003c34:	0001c717          	auipc	a4,0x1c
    80003c38:	e8c70713          	add	a4,a4,-372 # 8001fac0 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80003c3c:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003c3e:	4314                	lw	a3,0(a4)
    80003c40:	04b68663          	beq	a3,a1,80003c8c <log_write+0xa0>
  for (i = 0; i < log.lh.n; i++) {
    80003c44:	2785                	addw	a5,a5,1
    80003c46:	0711                	add	a4,a4,4
    80003c48:	fef61be3          	bne	a2,a5,80003c3e <log_write+0x52>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003c4c:	0621                	add	a2,a2,8
    80003c4e:	060a                	sll	a2,a2,0x2
    80003c50:	0001c797          	auipc	a5,0x1c
    80003c54:	e4078793          	add	a5,a5,-448 # 8001fa90 <log>
    80003c58:	97b2                	add	a5,a5,a2
    80003c5a:	44d8                	lw	a4,12(s1)
    80003c5c:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80003c5e:	8526                	mv	a0,s1
    80003c60:	81cff0ef          	jal	80002c7c <bpin>
    log.lh.n++;
    80003c64:	0001c717          	auipc	a4,0x1c
    80003c68:	e2c70713          	add	a4,a4,-468 # 8001fa90 <log>
    80003c6c:	575c                	lw	a5,44(a4)
    80003c6e:	2785                	addw	a5,a5,1
    80003c70:	d75c                	sw	a5,44(a4)
    80003c72:	a80d                	j	80003ca4 <log_write+0xb8>
    panic("too big a transaction");
    80003c74:	00004517          	auipc	a0,0x4
    80003c78:	a5c50513          	add	a0,a0,-1444 # 800076d0 <syscalls+0x240>
    80003c7c:	ae3fc0ef          	jal	8000075e <panic>
    panic("log_write outside of trans");
    80003c80:	00004517          	auipc	a0,0x4
    80003c84:	a6850513          	add	a0,a0,-1432 # 800076e8 <syscalls+0x258>
    80003c88:	ad7fc0ef          	jal	8000075e <panic>
  log.lh.block[i] = b->blockno;
    80003c8c:	00878693          	add	a3,a5,8
    80003c90:	068a                	sll	a3,a3,0x2
    80003c92:	0001c717          	auipc	a4,0x1c
    80003c96:	dfe70713          	add	a4,a4,-514 # 8001fa90 <log>
    80003c9a:	9736                	add	a4,a4,a3
    80003c9c:	44d4                	lw	a3,12(s1)
    80003c9e:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80003ca0:	faf60fe3          	beq	a2,a5,80003c5e <log_write+0x72>
  }
  release(&log.lock);
    80003ca4:	0001c517          	auipc	a0,0x1c
    80003ca8:	dec50513          	add	a0,a0,-532 # 8001fa90 <log>
    80003cac:	f8dfc0ef          	jal	80000c38 <release>
}
    80003cb0:	60e2                	ld	ra,24(sp)
    80003cb2:	6442                	ld	s0,16(sp)
    80003cb4:	64a2                	ld	s1,8(sp)
    80003cb6:	6902                	ld	s2,0(sp)
    80003cb8:	6105                	add	sp,sp,32
    80003cba:	8082                	ret

0000000080003cbc <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80003cbc:	1101                	add	sp,sp,-32
    80003cbe:	ec06                	sd	ra,24(sp)
    80003cc0:	e822                	sd	s0,16(sp)
    80003cc2:	e426                	sd	s1,8(sp)
    80003cc4:	e04a                	sd	s2,0(sp)
    80003cc6:	1000                	add	s0,sp,32
    80003cc8:	84aa                	mv	s1,a0
    80003cca:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80003ccc:	00004597          	auipc	a1,0x4
    80003cd0:	a3c58593          	add	a1,a1,-1476 # 80007708 <syscalls+0x278>
    80003cd4:	0521                	add	a0,a0,8
    80003cd6:	e4bfc0ef          	jal	80000b20 <initlock>
  lk->name = name;
    80003cda:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80003cde:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003ce2:	0204a423          	sw	zero,40(s1)
}
    80003ce6:	60e2                	ld	ra,24(sp)
    80003ce8:	6442                	ld	s0,16(sp)
    80003cea:	64a2                	ld	s1,8(sp)
    80003cec:	6902                	ld	s2,0(sp)
    80003cee:	6105                	add	sp,sp,32
    80003cf0:	8082                	ret

0000000080003cf2 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80003cf2:	1101                	add	sp,sp,-32
    80003cf4:	ec06                	sd	ra,24(sp)
    80003cf6:	e822                	sd	s0,16(sp)
    80003cf8:	e426                	sd	s1,8(sp)
    80003cfa:	e04a                	sd	s2,0(sp)
    80003cfc:	1000                	add	s0,sp,32
    80003cfe:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003d00:	00850913          	add	s2,a0,8
    80003d04:	854a                	mv	a0,s2
    80003d06:	e9bfc0ef          	jal	80000ba0 <acquire>
  while (lk->locked) {
    80003d0a:	409c                	lw	a5,0(s1)
    80003d0c:	c799                	beqz	a5,80003d1a <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80003d0e:	85ca                	mv	a1,s2
    80003d10:	8526                	mv	a0,s1
    80003d12:	910fe0ef          	jal	80001e22 <sleep>
  while (lk->locked) {
    80003d16:	409c                	lw	a5,0(s1)
    80003d18:	fbfd                	bnez	a5,80003d0e <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80003d1a:	4785                	li	a5,1
    80003d1c:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80003d1e:	b1dfd0ef          	jal	8000183a <myproc>
    80003d22:	591c                	lw	a5,48(a0)
    80003d24:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80003d26:	854a                	mv	a0,s2
    80003d28:	f11fc0ef          	jal	80000c38 <release>
}
    80003d2c:	60e2                	ld	ra,24(sp)
    80003d2e:	6442                	ld	s0,16(sp)
    80003d30:	64a2                	ld	s1,8(sp)
    80003d32:	6902                	ld	s2,0(sp)
    80003d34:	6105                	add	sp,sp,32
    80003d36:	8082                	ret

0000000080003d38 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80003d38:	1101                	add	sp,sp,-32
    80003d3a:	ec06                	sd	ra,24(sp)
    80003d3c:	e822                	sd	s0,16(sp)
    80003d3e:	e426                	sd	s1,8(sp)
    80003d40:	e04a                	sd	s2,0(sp)
    80003d42:	1000                	add	s0,sp,32
    80003d44:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80003d46:	00850913          	add	s2,a0,8
    80003d4a:	854a                	mv	a0,s2
    80003d4c:	e55fc0ef          	jal	80000ba0 <acquire>
  lk->locked = 0;
    80003d50:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003d54:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80003d58:	8526                	mv	a0,s1
    80003d5a:	914fe0ef          	jal	80001e6e <wakeup>
  release(&lk->lk);
    80003d5e:	854a                	mv	a0,s2
    80003d60:	ed9fc0ef          	jal	80000c38 <release>
}
    80003d64:	60e2                	ld	ra,24(sp)
    80003d66:	6442                	ld	s0,16(sp)
    80003d68:	64a2                	ld	s1,8(sp)
    80003d6a:	6902                	ld	s2,0(sp)
    80003d6c:	6105                	add	sp,sp,32
    80003d6e:	8082                	ret

0000000080003d70 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80003d70:	7179                	add	sp,sp,-48
    80003d72:	f406                	sd	ra,40(sp)
    80003d74:	f022                	sd	s0,32(sp)
    80003d76:	ec26                	sd	s1,24(sp)
    80003d78:	e84a                	sd	s2,16(sp)
    80003d7a:	e44e                	sd	s3,8(sp)
    80003d7c:	1800                	add	s0,sp,48
    80003d7e:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    80003d80:	00850913          	add	s2,a0,8
    80003d84:	854a                	mv	a0,s2
    80003d86:	e1bfc0ef          	jal	80000ba0 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80003d8a:	409c                	lw	a5,0(s1)
    80003d8c:	ef89                	bnez	a5,80003da6 <holdingsleep+0x36>
    80003d8e:	4481                	li	s1,0
  release(&lk->lk);
    80003d90:	854a                	mv	a0,s2
    80003d92:	ea7fc0ef          	jal	80000c38 <release>
  return r;
}
    80003d96:	8526                	mv	a0,s1
    80003d98:	70a2                	ld	ra,40(sp)
    80003d9a:	7402                	ld	s0,32(sp)
    80003d9c:	64e2                	ld	s1,24(sp)
    80003d9e:	6942                	ld	s2,16(sp)
    80003da0:	69a2                	ld	s3,8(sp)
    80003da2:	6145                	add	sp,sp,48
    80003da4:	8082                	ret
  r = lk->locked && (lk->pid == myproc()->pid);
    80003da6:	0284a983          	lw	s3,40(s1)
    80003daa:	a91fd0ef          	jal	8000183a <myproc>
    80003dae:	5904                	lw	s1,48(a0)
    80003db0:	413484b3          	sub	s1,s1,s3
    80003db4:	0014b493          	seqz	s1,s1
    80003db8:	bfe1                	j	80003d90 <holdingsleep+0x20>

0000000080003dba <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80003dba:	1141                	add	sp,sp,-16
    80003dbc:	e406                	sd	ra,8(sp)
    80003dbe:	e022                	sd	s0,0(sp)
    80003dc0:	0800                	add	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80003dc2:	00004597          	auipc	a1,0x4
    80003dc6:	95658593          	add	a1,a1,-1706 # 80007718 <syscalls+0x288>
    80003dca:	0001c517          	auipc	a0,0x1c
    80003dce:	e0e50513          	add	a0,a0,-498 # 8001fbd8 <ftable>
    80003dd2:	d4ffc0ef          	jal	80000b20 <initlock>
}
    80003dd6:	60a2                	ld	ra,8(sp)
    80003dd8:	6402                	ld	s0,0(sp)
    80003dda:	0141                	add	sp,sp,16
    80003ddc:	8082                	ret

0000000080003dde <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80003dde:	1101                	add	sp,sp,-32
    80003de0:	ec06                	sd	ra,24(sp)
    80003de2:	e822                	sd	s0,16(sp)
    80003de4:	e426                	sd	s1,8(sp)
    80003de6:	1000                	add	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80003de8:	0001c517          	auipc	a0,0x1c
    80003dec:	df050513          	add	a0,a0,-528 # 8001fbd8 <ftable>
    80003df0:	db1fc0ef          	jal	80000ba0 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80003df4:	0001c497          	auipc	s1,0x1c
    80003df8:	dfc48493          	add	s1,s1,-516 # 8001fbf0 <ftable+0x18>
    80003dfc:	0001d717          	auipc	a4,0x1d
    80003e00:	d9470713          	add	a4,a4,-620 # 80020b90 <disk>
    if(f->ref == 0){
    80003e04:	40dc                	lw	a5,4(s1)
    80003e06:	cf89                	beqz	a5,80003e20 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80003e08:	02848493          	add	s1,s1,40
    80003e0c:	fee49ce3          	bne	s1,a4,80003e04 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80003e10:	0001c517          	auipc	a0,0x1c
    80003e14:	dc850513          	add	a0,a0,-568 # 8001fbd8 <ftable>
    80003e18:	e21fc0ef          	jal	80000c38 <release>
  return 0;
    80003e1c:	4481                	li	s1,0
    80003e1e:	a809                	j	80003e30 <filealloc+0x52>
      f->ref = 1;
    80003e20:	4785                	li	a5,1
    80003e22:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80003e24:	0001c517          	auipc	a0,0x1c
    80003e28:	db450513          	add	a0,a0,-588 # 8001fbd8 <ftable>
    80003e2c:	e0dfc0ef          	jal	80000c38 <release>
}
    80003e30:	8526                	mv	a0,s1
    80003e32:	60e2                	ld	ra,24(sp)
    80003e34:	6442                	ld	s0,16(sp)
    80003e36:	64a2                	ld	s1,8(sp)
    80003e38:	6105                	add	sp,sp,32
    80003e3a:	8082                	ret

0000000080003e3c <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80003e3c:	1101                	add	sp,sp,-32
    80003e3e:	ec06                	sd	ra,24(sp)
    80003e40:	e822                	sd	s0,16(sp)
    80003e42:	e426                	sd	s1,8(sp)
    80003e44:	1000                	add	s0,sp,32
    80003e46:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80003e48:	0001c517          	auipc	a0,0x1c
    80003e4c:	d9050513          	add	a0,a0,-624 # 8001fbd8 <ftable>
    80003e50:	d51fc0ef          	jal	80000ba0 <acquire>
  if(f->ref < 1)
    80003e54:	40dc                	lw	a5,4(s1)
    80003e56:	02f05063          	blez	a5,80003e76 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80003e5a:	2785                	addw	a5,a5,1
    80003e5c:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80003e5e:	0001c517          	auipc	a0,0x1c
    80003e62:	d7a50513          	add	a0,a0,-646 # 8001fbd8 <ftable>
    80003e66:	dd3fc0ef          	jal	80000c38 <release>
  return f;
}
    80003e6a:	8526                	mv	a0,s1
    80003e6c:	60e2                	ld	ra,24(sp)
    80003e6e:	6442                	ld	s0,16(sp)
    80003e70:	64a2                	ld	s1,8(sp)
    80003e72:	6105                	add	sp,sp,32
    80003e74:	8082                	ret
    panic("filedup");
    80003e76:	00004517          	auipc	a0,0x4
    80003e7a:	8aa50513          	add	a0,a0,-1878 # 80007720 <syscalls+0x290>
    80003e7e:	8e1fc0ef          	jal	8000075e <panic>

0000000080003e82 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80003e82:	7139                	add	sp,sp,-64
    80003e84:	fc06                	sd	ra,56(sp)
    80003e86:	f822                	sd	s0,48(sp)
    80003e88:	f426                	sd	s1,40(sp)
    80003e8a:	f04a                	sd	s2,32(sp)
    80003e8c:	ec4e                	sd	s3,24(sp)
    80003e8e:	e852                	sd	s4,16(sp)
    80003e90:	e456                	sd	s5,8(sp)
    80003e92:	0080                	add	s0,sp,64
    80003e94:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80003e96:	0001c517          	auipc	a0,0x1c
    80003e9a:	d4250513          	add	a0,a0,-702 # 8001fbd8 <ftable>
    80003e9e:	d03fc0ef          	jal	80000ba0 <acquire>
  if(f->ref < 1)
    80003ea2:	40dc                	lw	a5,4(s1)
    80003ea4:	04f05963          	blez	a5,80003ef6 <fileclose+0x74>
    panic("fileclose");
  if(--f->ref > 0){
    80003ea8:	37fd                	addw	a5,a5,-1
    80003eaa:	0007871b          	sext.w	a4,a5
    80003eae:	c0dc                	sw	a5,4(s1)
    80003eb0:	04e04963          	bgtz	a4,80003f02 <fileclose+0x80>
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80003eb4:	0004a903          	lw	s2,0(s1)
    80003eb8:	0094ca83          	lbu	s5,9(s1)
    80003ebc:	0104ba03          	ld	s4,16(s1)
    80003ec0:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    80003ec4:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80003ec8:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80003ecc:	0001c517          	auipc	a0,0x1c
    80003ed0:	d0c50513          	add	a0,a0,-756 # 8001fbd8 <ftable>
    80003ed4:	d65fc0ef          	jal	80000c38 <release>

  if(ff.type == FD_PIPE){
    80003ed8:	4785                	li	a5,1
    80003eda:	04f90363          	beq	s2,a5,80003f20 <fileclose+0x9e>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80003ede:	3979                	addw	s2,s2,-2
    80003ee0:	4785                	li	a5,1
    80003ee2:	0327e663          	bltu	a5,s2,80003f0e <fileclose+0x8c>
    begin_op();
    80003ee6:	b89ff0ef          	jal	80003a6e <begin_op>
    iput(ff.ip);
    80003eea:	854e                	mv	a0,s3
    80003eec:	c92ff0ef          	jal	8000337e <iput>
    end_op();
    80003ef0:	be9ff0ef          	jal	80003ad8 <end_op>
    80003ef4:	a829                	j	80003f0e <fileclose+0x8c>
    panic("fileclose");
    80003ef6:	00004517          	auipc	a0,0x4
    80003efa:	83250513          	add	a0,a0,-1998 # 80007728 <syscalls+0x298>
    80003efe:	861fc0ef          	jal	8000075e <panic>
    release(&ftable.lock);
    80003f02:	0001c517          	auipc	a0,0x1c
    80003f06:	cd650513          	add	a0,a0,-810 # 8001fbd8 <ftable>
    80003f0a:	d2ffc0ef          	jal	80000c38 <release>
  }
}
    80003f0e:	70e2                	ld	ra,56(sp)
    80003f10:	7442                	ld	s0,48(sp)
    80003f12:	74a2                	ld	s1,40(sp)
    80003f14:	7902                	ld	s2,32(sp)
    80003f16:	69e2                	ld	s3,24(sp)
    80003f18:	6a42                	ld	s4,16(sp)
    80003f1a:	6aa2                	ld	s5,8(sp)
    80003f1c:	6121                	add	sp,sp,64
    80003f1e:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80003f20:	85d6                	mv	a1,s5
    80003f22:	8552                	mv	a0,s4
    80003f24:	2e8000ef          	jal	8000420c <pipeclose>
    80003f28:	b7dd                	j	80003f0e <fileclose+0x8c>

0000000080003f2a <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80003f2a:	715d                	add	sp,sp,-80
    80003f2c:	e486                	sd	ra,72(sp)
    80003f2e:	e0a2                	sd	s0,64(sp)
    80003f30:	fc26                	sd	s1,56(sp)
    80003f32:	f84a                	sd	s2,48(sp)
    80003f34:	f44e                	sd	s3,40(sp)
    80003f36:	0880                	add	s0,sp,80
    80003f38:	84aa                	mv	s1,a0
    80003f3a:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80003f3c:	8fffd0ef          	jal	8000183a <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80003f40:	409c                	lw	a5,0(s1)
    80003f42:	37f9                	addw	a5,a5,-2
    80003f44:	4705                	li	a4,1
    80003f46:	02f76f63          	bltu	a4,a5,80003f84 <filestat+0x5a>
    80003f4a:	892a                	mv	s2,a0
    ilock(f->ip);
    80003f4c:	6c88                	ld	a0,24(s1)
    80003f4e:	ab2ff0ef          	jal	80003200 <ilock>
    stati(f->ip, &st);
    80003f52:	fb840593          	add	a1,s0,-72
    80003f56:	6c88                	ld	a0,24(s1)
    80003f58:	cceff0ef          	jal	80003426 <stati>
    iunlock(f->ip);
    80003f5c:	6c88                	ld	a0,24(s1)
    80003f5e:	b4cff0ef          	jal	800032aa <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80003f62:	46e1                	li	a3,24
    80003f64:	fb840613          	add	a2,s0,-72
    80003f68:	85ce                	mv	a1,s3
    80003f6a:	05093503          	ld	a0,80(s2)
    80003f6e:	d7efd0ef          	jal	800014ec <copyout>
    80003f72:	41f5551b          	sraw	a0,a0,0x1f
      return -1;
    return 0;
  }
  return -1;
}
    80003f76:	60a6                	ld	ra,72(sp)
    80003f78:	6406                	ld	s0,64(sp)
    80003f7a:	74e2                	ld	s1,56(sp)
    80003f7c:	7942                	ld	s2,48(sp)
    80003f7e:	79a2                	ld	s3,40(sp)
    80003f80:	6161                	add	sp,sp,80
    80003f82:	8082                	ret
  return -1;
    80003f84:	557d                	li	a0,-1
    80003f86:	bfc5                	j	80003f76 <filestat+0x4c>

0000000080003f88 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80003f88:	7179                	add	sp,sp,-48
    80003f8a:	f406                	sd	ra,40(sp)
    80003f8c:	f022                	sd	s0,32(sp)
    80003f8e:	ec26                	sd	s1,24(sp)
    80003f90:	e84a                	sd	s2,16(sp)
    80003f92:	e44e                	sd	s3,8(sp)
    80003f94:	1800                	add	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80003f96:	00854783          	lbu	a5,8(a0)
    80003f9a:	cbc1                	beqz	a5,8000402a <fileread+0xa2>
    80003f9c:	84aa                	mv	s1,a0
    80003f9e:	89ae                	mv	s3,a1
    80003fa0:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80003fa2:	411c                	lw	a5,0(a0)
    80003fa4:	4705                	li	a4,1
    80003fa6:	04e78363          	beq	a5,a4,80003fec <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80003faa:	470d                	li	a4,3
    80003fac:	04e78563          	beq	a5,a4,80003ff6 <fileread+0x6e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80003fb0:	4709                	li	a4,2
    80003fb2:	06e79663          	bne	a5,a4,8000401e <fileread+0x96>
    ilock(f->ip);
    80003fb6:	6d08                	ld	a0,24(a0)
    80003fb8:	a48ff0ef          	jal	80003200 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80003fbc:	874a                	mv	a4,s2
    80003fbe:	5094                	lw	a3,32(s1)
    80003fc0:	864e                	mv	a2,s3
    80003fc2:	4585                	li	a1,1
    80003fc4:	6c88                	ld	a0,24(s1)
    80003fc6:	c8aff0ef          	jal	80003450 <readi>
    80003fca:	892a                	mv	s2,a0
    80003fcc:	00a05563          	blez	a0,80003fd6 <fileread+0x4e>
      f->off += r;
    80003fd0:	509c                	lw	a5,32(s1)
    80003fd2:	9fa9                	addw	a5,a5,a0
    80003fd4:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80003fd6:	6c88                	ld	a0,24(s1)
    80003fd8:	ad2ff0ef          	jal	800032aa <iunlock>
  } else {
    panic("fileread");
  }

  return r;
}
    80003fdc:	854a                	mv	a0,s2
    80003fde:	70a2                	ld	ra,40(sp)
    80003fe0:	7402                	ld	s0,32(sp)
    80003fe2:	64e2                	ld	s1,24(sp)
    80003fe4:	6942                	ld	s2,16(sp)
    80003fe6:	69a2                	ld	s3,8(sp)
    80003fe8:	6145                	add	sp,sp,48
    80003fea:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80003fec:	6908                	ld	a0,16(a0)
    80003fee:	34a000ef          	jal	80004338 <piperead>
    80003ff2:	892a                	mv	s2,a0
    80003ff4:	b7e5                	j	80003fdc <fileread+0x54>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80003ff6:	02451783          	lh	a5,36(a0)
    80003ffa:	03079693          	sll	a3,a5,0x30
    80003ffe:	92c1                	srl	a3,a3,0x30
    80004000:	4725                	li	a4,9
    80004002:	02d76663          	bltu	a4,a3,8000402e <fileread+0xa6>
    80004006:	0792                	sll	a5,a5,0x4
    80004008:	0001c717          	auipc	a4,0x1c
    8000400c:	b3070713          	add	a4,a4,-1232 # 8001fb38 <devsw>
    80004010:	97ba                	add	a5,a5,a4
    80004012:	639c                	ld	a5,0(a5)
    80004014:	cf99                	beqz	a5,80004032 <fileread+0xaa>
    r = devsw[f->major].read(1, addr, n);
    80004016:	4505                	li	a0,1
    80004018:	9782                	jalr	a5
    8000401a:	892a                	mv	s2,a0
    8000401c:	b7c1                	j	80003fdc <fileread+0x54>
    panic("fileread");
    8000401e:	00003517          	auipc	a0,0x3
    80004022:	71a50513          	add	a0,a0,1818 # 80007738 <syscalls+0x2a8>
    80004026:	f38fc0ef          	jal	8000075e <panic>
    return -1;
    8000402a:	597d                	li	s2,-1
    8000402c:	bf45                	j	80003fdc <fileread+0x54>
      return -1;
    8000402e:	597d                	li	s2,-1
    80004030:	b775                	j	80003fdc <fileread+0x54>
    80004032:	597d                	li	s2,-1
    80004034:	b765                	j	80003fdc <fileread+0x54>

0000000080004036 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    80004036:	00954783          	lbu	a5,9(a0)
    8000403a:	10078063          	beqz	a5,8000413a <filewrite+0x104>
{
    8000403e:	715d                	add	sp,sp,-80
    80004040:	e486                	sd	ra,72(sp)
    80004042:	e0a2                	sd	s0,64(sp)
    80004044:	fc26                	sd	s1,56(sp)
    80004046:	f84a                	sd	s2,48(sp)
    80004048:	f44e                	sd	s3,40(sp)
    8000404a:	f052                	sd	s4,32(sp)
    8000404c:	ec56                	sd	s5,24(sp)
    8000404e:	e85a                	sd	s6,16(sp)
    80004050:	e45e                	sd	s7,8(sp)
    80004052:	e062                	sd	s8,0(sp)
    80004054:	0880                	add	s0,sp,80
    80004056:	892a                	mv	s2,a0
    80004058:	8b2e                	mv	s6,a1
    8000405a:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    8000405c:	411c                	lw	a5,0(a0)
    8000405e:	4705                	li	a4,1
    80004060:	02e78263          	beq	a5,a4,80004084 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004064:	470d                	li	a4,3
    80004066:	02e78363          	beq	a5,a4,8000408c <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    8000406a:	4709                	li	a4,2
    8000406c:	0ce79163          	bne	a5,a4,8000412e <filewrite+0xf8>
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    80004070:	08c05f63          	blez	a2,8000410e <filewrite+0xd8>
    int i = 0;
    80004074:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    80004076:	6b85                	lui	s7,0x1
    80004078:	c00b8b93          	add	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    8000407c:	6c05                	lui	s8,0x1
    8000407e:	c00c0c1b          	addw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    80004082:	a8b5                	j	800040fe <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    80004084:	6908                	ld	a0,16(a0)
    80004086:	1de000ef          	jal	80004264 <pipewrite>
    8000408a:	a071                	j	80004116 <filewrite+0xe0>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    8000408c:	02451783          	lh	a5,36(a0)
    80004090:	03079693          	sll	a3,a5,0x30
    80004094:	92c1                	srl	a3,a3,0x30
    80004096:	4725                	li	a4,9
    80004098:	0ad76363          	bltu	a4,a3,8000413e <filewrite+0x108>
    8000409c:	0792                	sll	a5,a5,0x4
    8000409e:	0001c717          	auipc	a4,0x1c
    800040a2:	a9a70713          	add	a4,a4,-1382 # 8001fb38 <devsw>
    800040a6:	97ba                	add	a5,a5,a4
    800040a8:	679c                	ld	a5,8(a5)
    800040aa:	cfc1                	beqz	a5,80004142 <filewrite+0x10c>
    ret = devsw[f->major].write(1, addr, n);
    800040ac:	4505                	li	a0,1
    800040ae:	9782                	jalr	a5
    800040b0:	a09d                	j	80004116 <filewrite+0xe0>
      if(n1 > max)
    800040b2:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    800040b6:	9b9ff0ef          	jal	80003a6e <begin_op>
      ilock(f->ip);
    800040ba:	01893503          	ld	a0,24(s2)
    800040be:	942ff0ef          	jal	80003200 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800040c2:	8756                	mv	a4,s5
    800040c4:	02092683          	lw	a3,32(s2)
    800040c8:	01698633          	add	a2,s3,s6
    800040cc:	4585                	li	a1,1
    800040ce:	01893503          	ld	a0,24(s2)
    800040d2:	c62ff0ef          	jal	80003534 <writei>
    800040d6:	84aa                	mv	s1,a0
    800040d8:	00a05763          	blez	a0,800040e6 <filewrite+0xb0>
        f->off += r;
    800040dc:	02092783          	lw	a5,32(s2)
    800040e0:	9fa9                	addw	a5,a5,a0
    800040e2:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800040e6:	01893503          	ld	a0,24(s2)
    800040ea:	9c0ff0ef          	jal	800032aa <iunlock>
      end_op();
    800040ee:	9ebff0ef          	jal	80003ad8 <end_op>

      if(r != n1){
    800040f2:	009a9f63          	bne	s5,s1,80004110 <filewrite+0xda>
        // error from writei
        break;
      }
      i += r;
    800040f6:	013489bb          	addw	s3,s1,s3
    while(i < n){
    800040fa:	0149db63          	bge	s3,s4,80004110 <filewrite+0xda>
      int n1 = n - i;
    800040fe:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    80004102:	0004879b          	sext.w	a5,s1
    80004106:	fafbd6e3          	bge	s7,a5,800040b2 <filewrite+0x7c>
    8000410a:	84e2                	mv	s1,s8
    8000410c:	b75d                	j	800040b2 <filewrite+0x7c>
    int i = 0;
    8000410e:	4981                	li	s3,0
    }
    ret = (i == n ? n : -1);
    80004110:	033a1b63          	bne	s4,s3,80004146 <filewrite+0x110>
    80004114:	8552                	mv	a0,s4
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004116:	60a6                	ld	ra,72(sp)
    80004118:	6406                	ld	s0,64(sp)
    8000411a:	74e2                	ld	s1,56(sp)
    8000411c:	7942                	ld	s2,48(sp)
    8000411e:	79a2                	ld	s3,40(sp)
    80004120:	7a02                	ld	s4,32(sp)
    80004122:	6ae2                	ld	s5,24(sp)
    80004124:	6b42                	ld	s6,16(sp)
    80004126:	6ba2                	ld	s7,8(sp)
    80004128:	6c02                	ld	s8,0(sp)
    8000412a:	6161                	add	sp,sp,80
    8000412c:	8082                	ret
    panic("filewrite");
    8000412e:	00003517          	auipc	a0,0x3
    80004132:	61a50513          	add	a0,a0,1562 # 80007748 <syscalls+0x2b8>
    80004136:	e28fc0ef          	jal	8000075e <panic>
    return -1;
    8000413a:	557d                	li	a0,-1
}
    8000413c:	8082                	ret
      return -1;
    8000413e:	557d                	li	a0,-1
    80004140:	bfd9                	j	80004116 <filewrite+0xe0>
    80004142:	557d                	li	a0,-1
    80004144:	bfc9                	j	80004116 <filewrite+0xe0>
    ret = (i == n ? n : -1);
    80004146:	557d                	li	a0,-1
    80004148:	b7f9                	j	80004116 <filewrite+0xe0>

000000008000414a <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    8000414a:	7179                	add	sp,sp,-48
    8000414c:	f406                	sd	ra,40(sp)
    8000414e:	f022                	sd	s0,32(sp)
    80004150:	ec26                	sd	s1,24(sp)
    80004152:	e84a                	sd	s2,16(sp)
    80004154:	e44e                	sd	s3,8(sp)
    80004156:	e052                	sd	s4,0(sp)
    80004158:	1800                	add	s0,sp,48
    8000415a:	84aa                	mv	s1,a0
    8000415c:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    8000415e:	0005b023          	sd	zero,0(a1)
    80004162:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004166:	c79ff0ef          	jal	80003dde <filealloc>
    8000416a:	e088                	sd	a0,0(s1)
    8000416c:	cd35                	beqz	a0,800041e8 <pipealloc+0x9e>
    8000416e:	c71ff0ef          	jal	80003dde <filealloc>
    80004172:	00aa3023          	sd	a0,0(s4)
    80004176:	c52d                	beqz	a0,800041e0 <pipealloc+0x96>
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004178:	959fc0ef          	jal	80000ad0 <kalloc>
    8000417c:	892a                	mv	s2,a0
    8000417e:	cd31                	beqz	a0,800041da <pipealloc+0x90>
    goto bad;
  pi->readopen = 1;
    80004180:	4985                	li	s3,1
    80004182:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004186:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000418a:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    8000418e:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004192:	00003597          	auipc	a1,0x3
    80004196:	5c658593          	add	a1,a1,1478 # 80007758 <syscalls+0x2c8>
    8000419a:	987fc0ef          	jal	80000b20 <initlock>
  (*f0)->type = FD_PIPE;
    8000419e:	609c                	ld	a5,0(s1)
    800041a0:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    800041a4:	609c                	ld	a5,0(s1)
    800041a6:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800041aa:	609c                	ld	a5,0(s1)
    800041ac:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800041b0:	609c                	ld	a5,0(s1)
    800041b2:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    800041b6:	000a3783          	ld	a5,0(s4)
    800041ba:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    800041be:	000a3783          	ld	a5,0(s4)
    800041c2:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    800041c6:	000a3783          	ld	a5,0(s4)
    800041ca:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800041ce:	000a3783          	ld	a5,0(s4)
    800041d2:	0127b823          	sd	s2,16(a5)
  return 0;
    800041d6:	4501                	li	a0,0
    800041d8:	a005                	j	800041f8 <pipealloc+0xae>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    800041da:	6088                	ld	a0,0(s1)
    800041dc:	e501                	bnez	a0,800041e4 <pipealloc+0x9a>
    800041de:	a029                	j	800041e8 <pipealloc+0x9e>
    800041e0:	6088                	ld	a0,0(s1)
    800041e2:	c11d                	beqz	a0,80004208 <pipealloc+0xbe>
    fileclose(*f0);
    800041e4:	c9fff0ef          	jal	80003e82 <fileclose>
  if(*f1)
    800041e8:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800041ec:	557d                	li	a0,-1
  if(*f1)
    800041ee:	c789                	beqz	a5,800041f8 <pipealloc+0xae>
    fileclose(*f1);
    800041f0:	853e                	mv	a0,a5
    800041f2:	c91ff0ef          	jal	80003e82 <fileclose>
  return -1;
    800041f6:	557d                	li	a0,-1
}
    800041f8:	70a2                	ld	ra,40(sp)
    800041fa:	7402                	ld	s0,32(sp)
    800041fc:	64e2                	ld	s1,24(sp)
    800041fe:	6942                	ld	s2,16(sp)
    80004200:	69a2                	ld	s3,8(sp)
    80004202:	6a02                	ld	s4,0(sp)
    80004204:	6145                	add	sp,sp,48
    80004206:	8082                	ret
  return -1;
    80004208:	557d                	li	a0,-1
    8000420a:	b7fd                	j	800041f8 <pipealloc+0xae>

000000008000420c <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    8000420c:	1101                	add	sp,sp,-32
    8000420e:	ec06                	sd	ra,24(sp)
    80004210:	e822                	sd	s0,16(sp)
    80004212:	e426                	sd	s1,8(sp)
    80004214:	e04a                	sd	s2,0(sp)
    80004216:	1000                	add	s0,sp,32
    80004218:	84aa                	mv	s1,a0
    8000421a:	892e                	mv	s2,a1
  acquire(&pi->lock);
    8000421c:	985fc0ef          	jal	80000ba0 <acquire>
  if(writable){
    80004220:	02090763          	beqz	s2,8000424e <pipeclose+0x42>
    pi->writeopen = 0;
    80004224:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004228:	21848513          	add	a0,s1,536
    8000422c:	c43fd0ef          	jal	80001e6e <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004230:	2204b783          	ld	a5,544(s1)
    80004234:	e785                	bnez	a5,8000425c <pipeclose+0x50>
    release(&pi->lock);
    80004236:	8526                	mv	a0,s1
    80004238:	a01fc0ef          	jal	80000c38 <release>
    kfree((char*)pi);
    8000423c:	8526                	mv	a0,s1
    8000423e:	fb0fc0ef          	jal	800009ee <kfree>
  } else
    release(&pi->lock);
}
    80004242:	60e2                	ld	ra,24(sp)
    80004244:	6442                	ld	s0,16(sp)
    80004246:	64a2                	ld	s1,8(sp)
    80004248:	6902                	ld	s2,0(sp)
    8000424a:	6105                	add	sp,sp,32
    8000424c:	8082                	ret
    pi->readopen = 0;
    8000424e:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004252:	21c48513          	add	a0,s1,540
    80004256:	c19fd0ef          	jal	80001e6e <wakeup>
    8000425a:	bfd9                	j	80004230 <pipeclose+0x24>
    release(&pi->lock);
    8000425c:	8526                	mv	a0,s1
    8000425e:	9dbfc0ef          	jal	80000c38 <release>
}
    80004262:	b7c5                	j	80004242 <pipeclose+0x36>

0000000080004264 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004264:	711d                	add	sp,sp,-96
    80004266:	ec86                	sd	ra,88(sp)
    80004268:	e8a2                	sd	s0,80(sp)
    8000426a:	e4a6                	sd	s1,72(sp)
    8000426c:	e0ca                	sd	s2,64(sp)
    8000426e:	fc4e                	sd	s3,56(sp)
    80004270:	f852                	sd	s4,48(sp)
    80004272:	f456                	sd	s5,40(sp)
    80004274:	f05a                	sd	s6,32(sp)
    80004276:	ec5e                	sd	s7,24(sp)
    80004278:	e862                	sd	s8,16(sp)
    8000427a:	1080                	add	s0,sp,96
    8000427c:	84aa                	mv	s1,a0
    8000427e:	8aae                	mv	s5,a1
    80004280:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004282:	db8fd0ef          	jal	8000183a <myproc>
    80004286:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004288:	8526                	mv	a0,s1
    8000428a:	917fc0ef          	jal	80000ba0 <acquire>
  while(i < n){
    8000428e:	09405c63          	blez	s4,80004326 <pipewrite+0xc2>
  int i = 0;
    80004292:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004294:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004296:	21848c13          	add	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    8000429a:	21c48b93          	add	s7,s1,540
    8000429e:	a81d                	j	800042d4 <pipewrite+0x70>
      release(&pi->lock);
    800042a0:	8526                	mv	a0,s1
    800042a2:	997fc0ef          	jal	80000c38 <release>
      return -1;
    800042a6:	597d                	li	s2,-1
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    800042a8:	854a                	mv	a0,s2
    800042aa:	60e6                	ld	ra,88(sp)
    800042ac:	6446                	ld	s0,80(sp)
    800042ae:	64a6                	ld	s1,72(sp)
    800042b0:	6906                	ld	s2,64(sp)
    800042b2:	79e2                	ld	s3,56(sp)
    800042b4:	7a42                	ld	s4,48(sp)
    800042b6:	7aa2                	ld	s5,40(sp)
    800042b8:	7b02                	ld	s6,32(sp)
    800042ba:	6be2                	ld	s7,24(sp)
    800042bc:	6c42                	ld	s8,16(sp)
    800042be:	6125                	add	sp,sp,96
    800042c0:	8082                	ret
      wakeup(&pi->nread);
    800042c2:	8562                	mv	a0,s8
    800042c4:	babfd0ef          	jal	80001e6e <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    800042c8:	85a6                	mv	a1,s1
    800042ca:	855e                	mv	a0,s7
    800042cc:	b57fd0ef          	jal	80001e22 <sleep>
  while(i < n){
    800042d0:	05495c63          	bge	s2,s4,80004328 <pipewrite+0xc4>
    if(pi->readopen == 0 || killed(pr)){
    800042d4:	2204a783          	lw	a5,544(s1)
    800042d8:	d7e1                	beqz	a5,800042a0 <pipewrite+0x3c>
    800042da:	854e                	mv	a0,s3
    800042dc:	d7ffd0ef          	jal	8000205a <killed>
    800042e0:	f161                	bnez	a0,800042a0 <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    800042e2:	2184a783          	lw	a5,536(s1)
    800042e6:	21c4a703          	lw	a4,540(s1)
    800042ea:	2007879b          	addw	a5,a5,512
    800042ee:	fcf70ae3          	beq	a4,a5,800042c2 <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    800042f2:	4685                	li	a3,1
    800042f4:	01590633          	add	a2,s2,s5
    800042f8:	faf40593          	add	a1,s0,-81
    800042fc:	0509b503          	ld	a0,80(s3)
    80004300:	aa4fd0ef          	jal	800015a4 <copyin>
    80004304:	03650263          	beq	a0,s6,80004328 <pipewrite+0xc4>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004308:	21c4a783          	lw	a5,540(s1)
    8000430c:	0017871b          	addw	a4,a5,1
    80004310:	20e4ae23          	sw	a4,540(s1)
    80004314:	1ff7f793          	and	a5,a5,511
    80004318:	97a6                	add	a5,a5,s1
    8000431a:	faf44703          	lbu	a4,-81(s0)
    8000431e:	00e78c23          	sb	a4,24(a5)
      i++;
    80004322:	2905                	addw	s2,s2,1
    80004324:	b775                	j	800042d0 <pipewrite+0x6c>
  int i = 0;
    80004326:	4901                	li	s2,0
  wakeup(&pi->nread);
    80004328:	21848513          	add	a0,s1,536
    8000432c:	b43fd0ef          	jal	80001e6e <wakeup>
  release(&pi->lock);
    80004330:	8526                	mv	a0,s1
    80004332:	907fc0ef          	jal	80000c38 <release>
  return i;
    80004336:	bf8d                	j	800042a8 <pipewrite+0x44>

0000000080004338 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004338:	715d                	add	sp,sp,-80
    8000433a:	e486                	sd	ra,72(sp)
    8000433c:	e0a2                	sd	s0,64(sp)
    8000433e:	fc26                	sd	s1,56(sp)
    80004340:	f84a                	sd	s2,48(sp)
    80004342:	f44e                	sd	s3,40(sp)
    80004344:	f052                	sd	s4,32(sp)
    80004346:	ec56                	sd	s5,24(sp)
    80004348:	e85a                	sd	s6,16(sp)
    8000434a:	0880                	add	s0,sp,80
    8000434c:	84aa                	mv	s1,a0
    8000434e:	892e                	mv	s2,a1
    80004350:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004352:	ce8fd0ef          	jal	8000183a <myproc>
    80004356:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80004358:	8526                	mv	a0,s1
    8000435a:	847fc0ef          	jal	80000ba0 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000435e:	2184a703          	lw	a4,536(s1)
    80004362:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004366:	21848993          	add	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000436a:	02f71363          	bne	a4,a5,80004390 <piperead+0x58>
    8000436e:	2244a783          	lw	a5,548(s1)
    80004372:	cf99                	beqz	a5,80004390 <piperead+0x58>
    if(killed(pr)){
    80004374:	8552                	mv	a0,s4
    80004376:	ce5fd0ef          	jal	8000205a <killed>
    8000437a:	e149                	bnez	a0,800043fc <piperead+0xc4>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    8000437c:	85a6                	mv	a1,s1
    8000437e:	854e                	mv	a0,s3
    80004380:	aa3fd0ef          	jal	80001e22 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004384:	2184a703          	lw	a4,536(s1)
    80004388:	21c4a783          	lw	a5,540(s1)
    8000438c:	fef701e3          	beq	a4,a5,8000436e <piperead+0x36>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004390:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004392:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004394:	05505263          	blez	s5,800043d8 <piperead+0xa0>
    if(pi->nread == pi->nwrite)
    80004398:	2184a783          	lw	a5,536(s1)
    8000439c:	21c4a703          	lw	a4,540(s1)
    800043a0:	02f70c63          	beq	a4,a5,800043d8 <piperead+0xa0>
    ch = pi->data[pi->nread++ % PIPESIZE];
    800043a4:	0017871b          	addw	a4,a5,1
    800043a8:	20e4ac23          	sw	a4,536(s1)
    800043ac:	1ff7f793          	and	a5,a5,511
    800043b0:	97a6                	add	a5,a5,s1
    800043b2:	0187c783          	lbu	a5,24(a5)
    800043b6:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    800043ba:	4685                	li	a3,1
    800043bc:	fbf40613          	add	a2,s0,-65
    800043c0:	85ca                	mv	a1,s2
    800043c2:	050a3503          	ld	a0,80(s4)
    800043c6:	926fd0ef          	jal	800014ec <copyout>
    800043ca:	01650763          	beq	a0,s6,800043d8 <piperead+0xa0>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800043ce:	2985                	addw	s3,s3,1
    800043d0:	0905                	add	s2,s2,1
    800043d2:	fd3a93e3          	bne	s5,s3,80004398 <piperead+0x60>
    800043d6:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    800043d8:	21c48513          	add	a0,s1,540
    800043dc:	a93fd0ef          	jal	80001e6e <wakeup>
  release(&pi->lock);
    800043e0:	8526                	mv	a0,s1
    800043e2:	857fc0ef          	jal	80000c38 <release>
  return i;
}
    800043e6:	854e                	mv	a0,s3
    800043e8:	60a6                	ld	ra,72(sp)
    800043ea:	6406                	ld	s0,64(sp)
    800043ec:	74e2                	ld	s1,56(sp)
    800043ee:	7942                	ld	s2,48(sp)
    800043f0:	79a2                	ld	s3,40(sp)
    800043f2:	7a02                	ld	s4,32(sp)
    800043f4:	6ae2                	ld	s5,24(sp)
    800043f6:	6b42                	ld	s6,16(sp)
    800043f8:	6161                	add	sp,sp,80
    800043fa:	8082                	ret
      release(&pi->lock);
    800043fc:	8526                	mv	a0,s1
    800043fe:	83bfc0ef          	jal	80000c38 <release>
      return -1;
    80004402:	59fd                	li	s3,-1
    80004404:	b7cd                	j	800043e6 <piperead+0xae>

0000000080004406 <flags2perm>:
#include "elf.h"

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

int flags2perm(int flags)
{
    80004406:	1141                	add	sp,sp,-16
    80004408:	e422                	sd	s0,8(sp)
    8000440a:	0800                	add	s0,sp,16
    8000440c:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    8000440e:	8905                	and	a0,a0,1
    80004410:	050e                	sll	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    80004412:	8b89                	and	a5,a5,2
    80004414:	c399                	beqz	a5,8000441a <flags2perm+0x14>
      perm |= PTE_W;
    80004416:	00456513          	or	a0,a0,4
    return perm;
}
    8000441a:	6422                	ld	s0,8(sp)
    8000441c:	0141                	add	sp,sp,16
    8000441e:	8082                	ret

0000000080004420 <exec>:

int
exec(char *path, char **argv)
{
    80004420:	df010113          	add	sp,sp,-528
    80004424:	20113423          	sd	ra,520(sp)
    80004428:	20813023          	sd	s0,512(sp)
    8000442c:	ffa6                	sd	s1,504(sp)
    8000442e:	fbca                	sd	s2,496(sp)
    80004430:	f7ce                	sd	s3,488(sp)
    80004432:	f3d2                	sd	s4,480(sp)
    80004434:	efd6                	sd	s5,472(sp)
    80004436:	ebda                	sd	s6,464(sp)
    80004438:	e7de                	sd	s7,456(sp)
    8000443a:	e3e2                	sd	s8,448(sp)
    8000443c:	ff66                	sd	s9,440(sp)
    8000443e:	fb6a                	sd	s10,432(sp)
    80004440:	f76e                	sd	s11,424(sp)
    80004442:	0c00                	add	s0,sp,528
    80004444:	892a                	mv	s2,a0
    80004446:	dea43c23          	sd	a0,-520(s0)
    8000444a:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    8000444e:	becfd0ef          	jal	8000183a <myproc>
    80004452:	84aa                	mv	s1,a0

  begin_op();
    80004454:	e1aff0ef          	jal	80003a6e <begin_op>

  if((ip = namei(path)) == 0){
    80004458:	854a                	mv	a0,s2
    8000445a:	c58ff0ef          	jal	800038b2 <namei>
    8000445e:	c12d                	beqz	a0,800044c0 <exec+0xa0>
    80004460:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004462:	d9ffe0ef          	jal	80003200 <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004466:	04000713          	li	a4,64
    8000446a:	4681                	li	a3,0
    8000446c:	e5040613          	add	a2,s0,-432
    80004470:	4581                	li	a1,0
    80004472:	8552                	mv	a0,s4
    80004474:	fddfe0ef          	jal	80003450 <readi>
    80004478:	04000793          	li	a5,64
    8000447c:	00f51a63          	bne	a0,a5,80004490 <exec+0x70>
    goto bad;

  if(elf.magic != ELF_MAGIC)
    80004480:	e5042703          	lw	a4,-432(s0)
    80004484:	464c47b7          	lui	a5,0x464c4
    80004488:	57f78793          	add	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000448c:	02f70e63          	beq	a4,a5,800044c8 <exec+0xa8>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004490:	8552                	mv	a0,s4
    80004492:	f75fe0ef          	jal	80003406 <iunlockput>
    end_op();
    80004496:	e42ff0ef          	jal	80003ad8 <end_op>
  }
  return -1;
    8000449a:	557d                	li	a0,-1
}
    8000449c:	20813083          	ld	ra,520(sp)
    800044a0:	20013403          	ld	s0,512(sp)
    800044a4:	74fe                	ld	s1,504(sp)
    800044a6:	795e                	ld	s2,496(sp)
    800044a8:	79be                	ld	s3,488(sp)
    800044aa:	7a1e                	ld	s4,480(sp)
    800044ac:	6afe                	ld	s5,472(sp)
    800044ae:	6b5e                	ld	s6,464(sp)
    800044b0:	6bbe                	ld	s7,456(sp)
    800044b2:	6c1e                	ld	s8,448(sp)
    800044b4:	7cfa                	ld	s9,440(sp)
    800044b6:	7d5a                	ld	s10,432(sp)
    800044b8:	7dba                	ld	s11,424(sp)
    800044ba:	21010113          	add	sp,sp,528
    800044be:	8082                	ret
    end_op();
    800044c0:	e18ff0ef          	jal	80003ad8 <end_op>
    return -1;
    800044c4:	557d                	li	a0,-1
    800044c6:	bfd9                	j	8000449c <exec+0x7c>
  if((pagetable = proc_pagetable(p)) == 0)
    800044c8:	8526                	mv	a0,s1
    800044ca:	c1efd0ef          	jal	800018e8 <proc_pagetable>
    800044ce:	8b2a                	mv	s6,a0
    800044d0:	d161                	beqz	a0,80004490 <exec+0x70>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800044d2:	e7042d03          	lw	s10,-400(s0)
    800044d6:	e8845783          	lhu	a5,-376(s0)
    800044da:	0e078863          	beqz	a5,800045ca <exec+0x1aa>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800044de:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800044e0:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    800044e2:	6c85                	lui	s9,0x1
    800044e4:	fffc8793          	add	a5,s9,-1 # fff <_entry-0x7ffff001>
    800044e8:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    800044ec:	6a85                	lui	s5,0x1
    800044ee:	a085                	j	8000454e <exec+0x12e>
      panic("loadseg: address should exist");
    800044f0:	00003517          	auipc	a0,0x3
    800044f4:	27050513          	add	a0,a0,624 # 80007760 <syscalls+0x2d0>
    800044f8:	a66fc0ef          	jal	8000075e <panic>
    if(sz - i < PGSIZE)
    800044fc:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    800044fe:	8726                	mv	a4,s1
    80004500:	012c06bb          	addw	a3,s8,s2
    80004504:	4581                	li	a1,0
    80004506:	8552                	mv	a0,s4
    80004508:	f49fe0ef          	jal	80003450 <readi>
    8000450c:	2501                	sext.w	a0,a0
    8000450e:	20a49a63          	bne	s1,a0,80004722 <exec+0x302>
  for(i = 0; i < sz; i += PGSIZE){
    80004512:	012a893b          	addw	s2,s5,s2
    80004516:	03397363          	bgeu	s2,s3,8000453c <exec+0x11c>
    pa = walkaddr(pagetable, va + i);
    8000451a:	02091593          	sll	a1,s2,0x20
    8000451e:	9181                	srl	a1,a1,0x20
    80004520:	95de                	add	a1,a1,s7
    80004522:	855a                	mv	a0,s6
    80004524:	a69fc0ef          	jal	80000f8c <walkaddr>
    80004528:	862a                	mv	a2,a0
    if(pa == 0)
    8000452a:	d179                	beqz	a0,800044f0 <exec+0xd0>
    if(sz - i < PGSIZE)
    8000452c:	412984bb          	subw	s1,s3,s2
    80004530:	0004879b          	sext.w	a5,s1
    80004534:	fcfcf4e3          	bgeu	s9,a5,800044fc <exec+0xdc>
    80004538:	84d6                	mv	s1,s5
    8000453a:	b7c9                	j	800044fc <exec+0xdc>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    8000453c:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004540:	2d85                	addw	s11,s11,1
    80004542:	038d0d1b          	addw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    80004546:	e8845783          	lhu	a5,-376(s0)
    8000454a:	08fdd163          	bge	s11,a5,800045cc <exec+0x1ac>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    8000454e:	2d01                	sext.w	s10,s10
    80004550:	03800713          	li	a4,56
    80004554:	86ea                	mv	a3,s10
    80004556:	e1840613          	add	a2,s0,-488
    8000455a:	4581                	li	a1,0
    8000455c:	8552                	mv	a0,s4
    8000455e:	ef3fe0ef          	jal	80003450 <readi>
    80004562:	03800793          	li	a5,56
    80004566:	1af51c63          	bne	a0,a5,8000471e <exec+0x2fe>
    if(ph.type != ELF_PROG_LOAD)
    8000456a:	e1842783          	lw	a5,-488(s0)
    8000456e:	4705                	li	a4,1
    80004570:	fce798e3          	bne	a5,a4,80004540 <exec+0x120>
    if(ph.memsz < ph.filesz)
    80004574:	e4043483          	ld	s1,-448(s0)
    80004578:	e3843783          	ld	a5,-456(s0)
    8000457c:	1af4ec63          	bltu	s1,a5,80004734 <exec+0x314>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80004580:	e2843783          	ld	a5,-472(s0)
    80004584:	94be                	add	s1,s1,a5
    80004586:	1af4ea63          	bltu	s1,a5,8000473a <exec+0x31a>
    if(ph.vaddr % PGSIZE != 0)
    8000458a:	df043703          	ld	a4,-528(s0)
    8000458e:	8ff9                	and	a5,a5,a4
    80004590:	1a079863          	bnez	a5,80004740 <exec+0x320>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80004594:	e1c42503          	lw	a0,-484(s0)
    80004598:	e6fff0ef          	jal	80004406 <flags2perm>
    8000459c:	86aa                	mv	a3,a0
    8000459e:	8626                	mv	a2,s1
    800045a0:	85ca                	mv	a1,s2
    800045a2:	855a                	mv	a0,s6
    800045a4:	d41fc0ef          	jal	800012e4 <uvmalloc>
    800045a8:	e0a43423          	sd	a0,-504(s0)
    800045ac:	18050d63          	beqz	a0,80004746 <exec+0x326>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    800045b0:	e2843b83          	ld	s7,-472(s0)
    800045b4:	e2042c03          	lw	s8,-480(s0)
    800045b8:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    800045bc:	00098463          	beqz	s3,800045c4 <exec+0x1a4>
    800045c0:	4901                	li	s2,0
    800045c2:	bfa1                	j	8000451a <exec+0xfa>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    800045c4:	e0843903          	ld	s2,-504(s0)
    800045c8:	bfa5                	j	80004540 <exec+0x120>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800045ca:	4901                	li	s2,0
  iunlockput(ip);
    800045cc:	8552                	mv	a0,s4
    800045ce:	e39fe0ef          	jal	80003406 <iunlockput>
  end_op();
    800045d2:	d06ff0ef          	jal	80003ad8 <end_op>
  p = myproc();
    800045d6:	a64fd0ef          	jal	8000183a <myproc>
    800045da:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    800045dc:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    800045e0:	6985                	lui	s3,0x1
    800045e2:	19fd                	add	s3,s3,-1 # fff <_entry-0x7ffff001>
    800045e4:	99ca                	add	s3,s3,s2
    800045e6:	77fd                	lui	a5,0xfffff
    800045e8:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    800045ec:	4691                	li	a3,4
    800045ee:	6609                	lui	a2,0x2
    800045f0:	964e                	add	a2,a2,s3
    800045f2:	85ce                	mv	a1,s3
    800045f4:	855a                	mv	a0,s6
    800045f6:	ceffc0ef          	jal	800012e4 <uvmalloc>
    800045fa:	892a                	mv	s2,a0
    800045fc:	e0a43423          	sd	a0,-504(s0)
    80004600:	e509                	bnez	a0,8000460a <exec+0x1ea>
  if(pagetable)
    80004602:	e1343423          	sd	s3,-504(s0)
    80004606:	4a01                	li	s4,0
    80004608:	aa29                	j	80004722 <exec+0x302>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    8000460a:	75f9                	lui	a1,0xffffe
    8000460c:	95aa                	add	a1,a1,a0
    8000460e:	855a                	mv	a0,s6
    80004610:	eb3fc0ef          	jal	800014c2 <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    80004614:	7bfd                	lui	s7,0xfffff
    80004616:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    80004618:	e0043783          	ld	a5,-512(s0)
    8000461c:	6388                	ld	a0,0(a5)
    8000461e:	cd39                	beqz	a0,8000467c <exec+0x25c>
    80004620:	e9040993          	add	s3,s0,-368
    80004624:	f9040c13          	add	s8,s0,-112
    80004628:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    8000462a:	fc0fc0ef          	jal	80000dea <strlen>
    8000462e:	0015079b          	addw	a5,a0,1
    80004632:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004636:	ff07f913          	and	s2,a5,-16
    if(sp < stackbase)
    8000463a:	11796963          	bltu	s2,s7,8000474c <exec+0x32c>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    8000463e:	e0043d03          	ld	s10,-512(s0)
    80004642:	000d3a03          	ld	s4,0(s10)
    80004646:	8552                	mv	a0,s4
    80004648:	fa2fc0ef          	jal	80000dea <strlen>
    8000464c:	0015069b          	addw	a3,a0,1
    80004650:	8652                	mv	a2,s4
    80004652:	85ca                	mv	a1,s2
    80004654:	855a                	mv	a0,s6
    80004656:	e97fc0ef          	jal	800014ec <copyout>
    8000465a:	0e054b63          	bltz	a0,80004750 <exec+0x330>
    ustack[argc] = sp;
    8000465e:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80004662:	0485                	add	s1,s1,1
    80004664:	008d0793          	add	a5,s10,8
    80004668:	e0f43023          	sd	a5,-512(s0)
    8000466c:	008d3503          	ld	a0,8(s10)
    80004670:	c909                	beqz	a0,80004682 <exec+0x262>
    if(argc >= MAXARG)
    80004672:	09a1                	add	s3,s3,8
    80004674:	fb899be3          	bne	s3,s8,8000462a <exec+0x20a>
  ip = 0;
    80004678:	4a01                	li	s4,0
    8000467a:	a065                	j	80004722 <exec+0x302>
  sp = sz;
    8000467c:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    80004680:	4481                	li	s1,0
  ustack[argc] = 0;
    80004682:	00349793          	sll	a5,s1,0x3
    80004686:	f9078793          	add	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffde2c0>
    8000468a:	97a2                	add	a5,a5,s0
    8000468c:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004690:	00148693          	add	a3,s1,1
    80004694:	068e                	sll	a3,a3,0x3
    80004696:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    8000469a:	ff097913          	and	s2,s2,-16
  sz = sz1;
    8000469e:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    800046a2:	f77960e3          	bltu	s2,s7,80004602 <exec+0x1e2>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    800046a6:	e9040613          	add	a2,s0,-368
    800046aa:	85ca                	mv	a1,s2
    800046ac:	855a                	mv	a0,s6
    800046ae:	e3ffc0ef          	jal	800014ec <copyout>
    800046b2:	0a054163          	bltz	a0,80004754 <exec+0x334>
  p->trapframe->a1 = sp;
    800046b6:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    800046ba:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    800046be:	df843783          	ld	a5,-520(s0)
    800046c2:	0007c703          	lbu	a4,0(a5)
    800046c6:	cf11                	beqz	a4,800046e2 <exec+0x2c2>
    800046c8:	0785                	add	a5,a5,1
    if(*s == '/')
    800046ca:	02f00693          	li	a3,47
    800046ce:	a039                	j	800046dc <exec+0x2bc>
      last = s+1;
    800046d0:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    800046d4:	0785                	add	a5,a5,1
    800046d6:	fff7c703          	lbu	a4,-1(a5)
    800046da:	c701                	beqz	a4,800046e2 <exec+0x2c2>
    if(*s == '/')
    800046dc:	fed71ce3          	bne	a4,a3,800046d4 <exec+0x2b4>
    800046e0:	bfc5                	j	800046d0 <exec+0x2b0>
  safestrcpy(p->name, last, sizeof(p->name));
    800046e2:	4641                	li	a2,16
    800046e4:	df843583          	ld	a1,-520(s0)
    800046e8:	158a8513          	add	a0,s5,344
    800046ec:	eccfc0ef          	jal	80000db8 <safestrcpy>
  oldpagetable = p->pagetable;
    800046f0:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    800046f4:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    800046f8:	e0843783          	ld	a5,-504(s0)
    800046fc:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    80004700:	058ab783          	ld	a5,88(s5)
    80004704:	e6843703          	ld	a4,-408(s0)
    80004708:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    8000470a:	058ab783          	ld	a5,88(s5)
    8000470e:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004712:	85e6                	mv	a1,s9
    80004714:	a58fd0ef          	jal	8000196c <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004718:	0004851b          	sext.w	a0,s1
    8000471c:	b341                	j	8000449c <exec+0x7c>
    8000471e:	e1243423          	sd	s2,-504(s0)
    proc_freepagetable(pagetable, sz);
    80004722:	e0843583          	ld	a1,-504(s0)
    80004726:	855a                	mv	a0,s6
    80004728:	a44fd0ef          	jal	8000196c <proc_freepagetable>
  return -1;
    8000472c:	557d                	li	a0,-1
  if(ip){
    8000472e:	d60a07e3          	beqz	s4,8000449c <exec+0x7c>
    80004732:	bbb9                	j	80004490 <exec+0x70>
    80004734:	e1243423          	sd	s2,-504(s0)
    80004738:	b7ed                	j	80004722 <exec+0x302>
    8000473a:	e1243423          	sd	s2,-504(s0)
    8000473e:	b7d5                	j	80004722 <exec+0x302>
    80004740:	e1243423          	sd	s2,-504(s0)
    80004744:	bff9                	j	80004722 <exec+0x302>
    80004746:	e1243423          	sd	s2,-504(s0)
    8000474a:	bfe1                	j	80004722 <exec+0x302>
  ip = 0;
    8000474c:	4a01                	li	s4,0
    8000474e:	bfd1                	j	80004722 <exec+0x302>
    80004750:	4a01                	li	s4,0
  if(pagetable)
    80004752:	bfc1                	j	80004722 <exec+0x302>
  sz = sz1;
    80004754:	e0843983          	ld	s3,-504(s0)
    80004758:	b56d                	j	80004602 <exec+0x1e2>

000000008000475a <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    8000475a:	7179                	add	sp,sp,-48
    8000475c:	f406                	sd	ra,40(sp)
    8000475e:	f022                	sd	s0,32(sp)
    80004760:	ec26                	sd	s1,24(sp)
    80004762:	e84a                	sd	s2,16(sp)
    80004764:	1800                	add	s0,sp,48
    80004766:	892e                	mv	s2,a1
    80004768:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    8000476a:	fdc40593          	add	a1,s0,-36
    8000476e:	fc9fd0ef          	jal	80002736 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004772:	fdc42703          	lw	a4,-36(s0)
    80004776:	47bd                	li	a5,15
    80004778:	02e7e963          	bltu	a5,a4,800047aa <argfd+0x50>
    8000477c:	8befd0ef          	jal	8000183a <myproc>
    80004780:	fdc42703          	lw	a4,-36(s0)
    80004784:	01a70793          	add	a5,a4,26
    80004788:	078e                	sll	a5,a5,0x3
    8000478a:	953e                	add	a0,a0,a5
    8000478c:	611c                	ld	a5,0(a0)
    8000478e:	c385                	beqz	a5,800047ae <argfd+0x54>
    return -1;
  if(pfd)
    80004790:	00090463          	beqz	s2,80004798 <argfd+0x3e>
    *pfd = fd;
    80004794:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004798:	4501                	li	a0,0
  if(pf)
    8000479a:	c091                	beqz	s1,8000479e <argfd+0x44>
    *pf = f;
    8000479c:	e09c                	sd	a5,0(s1)
}
    8000479e:	70a2                	ld	ra,40(sp)
    800047a0:	7402                	ld	s0,32(sp)
    800047a2:	64e2                	ld	s1,24(sp)
    800047a4:	6942                	ld	s2,16(sp)
    800047a6:	6145                	add	sp,sp,48
    800047a8:	8082                	ret
    return -1;
    800047aa:	557d                	li	a0,-1
    800047ac:	bfcd                	j	8000479e <argfd+0x44>
    800047ae:	557d                	li	a0,-1
    800047b0:	b7fd                	j	8000479e <argfd+0x44>

00000000800047b2 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800047b2:	1101                	add	sp,sp,-32
    800047b4:	ec06                	sd	ra,24(sp)
    800047b6:	e822                	sd	s0,16(sp)
    800047b8:	e426                	sd	s1,8(sp)
    800047ba:	1000                	add	s0,sp,32
    800047bc:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    800047be:	87cfd0ef          	jal	8000183a <myproc>
    800047c2:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    800047c4:	0d050793          	add	a5,a0,208
    800047c8:	4501                	li	a0,0
    800047ca:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    800047cc:	6398                	ld	a4,0(a5)
    800047ce:	cb19                	beqz	a4,800047e4 <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    800047d0:	2505                	addw	a0,a0,1
    800047d2:	07a1                	add	a5,a5,8
    800047d4:	fed51ce3          	bne	a0,a3,800047cc <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    800047d8:	557d                	li	a0,-1
}
    800047da:	60e2                	ld	ra,24(sp)
    800047dc:	6442                	ld	s0,16(sp)
    800047de:	64a2                	ld	s1,8(sp)
    800047e0:	6105                	add	sp,sp,32
    800047e2:	8082                	ret
      p->ofile[fd] = f;
    800047e4:	01a50793          	add	a5,a0,26
    800047e8:	078e                	sll	a5,a5,0x3
    800047ea:	963e                	add	a2,a2,a5
    800047ec:	e204                	sd	s1,0(a2)
      return fd;
    800047ee:	b7f5                	j	800047da <fdalloc+0x28>

00000000800047f0 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    800047f0:	715d                	add	sp,sp,-80
    800047f2:	e486                	sd	ra,72(sp)
    800047f4:	e0a2                	sd	s0,64(sp)
    800047f6:	fc26                	sd	s1,56(sp)
    800047f8:	f84a                	sd	s2,48(sp)
    800047fa:	f44e                	sd	s3,40(sp)
    800047fc:	f052                	sd	s4,32(sp)
    800047fe:	ec56                	sd	s5,24(sp)
    80004800:	e85a                	sd	s6,16(sp)
    80004802:	0880                	add	s0,sp,80
    80004804:	8b2e                	mv	s6,a1
    80004806:	89b2                	mv	s3,a2
    80004808:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    8000480a:	fb040593          	add	a1,s0,-80
    8000480e:	8beff0ef          	jal	800038cc <nameiparent>
    80004812:	84aa                	mv	s1,a0
    80004814:	10050763          	beqz	a0,80004922 <create+0x132>
    return 0;

  ilock(dp);
    80004818:	9e9fe0ef          	jal	80003200 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    8000481c:	4601                	li	a2,0
    8000481e:	fb040593          	add	a1,s0,-80
    80004822:	8526                	mv	a0,s1
    80004824:	e29fe0ef          	jal	8000364c <dirlookup>
    80004828:	8aaa                	mv	s5,a0
    8000482a:	c131                	beqz	a0,8000486e <create+0x7e>
    iunlockput(dp);
    8000482c:	8526                	mv	a0,s1
    8000482e:	bd9fe0ef          	jal	80003406 <iunlockput>
    ilock(ip);
    80004832:	8556                	mv	a0,s5
    80004834:	9cdfe0ef          	jal	80003200 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004838:	4789                	li	a5,2
    8000483a:	02fb1563          	bne	s6,a5,80004864 <create+0x74>
    8000483e:	044ad783          	lhu	a5,68(s5)
    80004842:	37f9                	addw	a5,a5,-2
    80004844:	17c2                	sll	a5,a5,0x30
    80004846:	93c1                	srl	a5,a5,0x30
    80004848:	4705                	li	a4,1
    8000484a:	00f76d63          	bltu	a4,a5,80004864 <create+0x74>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    8000484e:	8556                	mv	a0,s5
    80004850:	60a6                	ld	ra,72(sp)
    80004852:	6406                	ld	s0,64(sp)
    80004854:	74e2                	ld	s1,56(sp)
    80004856:	7942                	ld	s2,48(sp)
    80004858:	79a2                	ld	s3,40(sp)
    8000485a:	7a02                	ld	s4,32(sp)
    8000485c:	6ae2                	ld	s5,24(sp)
    8000485e:	6b42                	ld	s6,16(sp)
    80004860:	6161                	add	sp,sp,80
    80004862:	8082                	ret
    iunlockput(ip);
    80004864:	8556                	mv	a0,s5
    80004866:	ba1fe0ef          	jal	80003406 <iunlockput>
    return 0;
    8000486a:	4a81                	li	s5,0
    8000486c:	b7cd                	j	8000484e <create+0x5e>
  if((ip = ialloc(dp->dev, type)) == 0){
    8000486e:	85da                	mv	a1,s6
    80004870:	4088                	lw	a0,0(s1)
    80004872:	82bfe0ef          	jal	8000309c <ialloc>
    80004876:	8a2a                	mv	s4,a0
    80004878:	cd0d                	beqz	a0,800048b2 <create+0xc2>
  ilock(ip);
    8000487a:	987fe0ef          	jal	80003200 <ilock>
  ip->major = major;
    8000487e:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    80004882:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80004886:	4905                	li	s2,1
    80004888:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    8000488c:	8552                	mv	a0,s4
    8000488e:	8bffe0ef          	jal	8000314c <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004892:	032b0563          	beq	s6,s2,800048bc <create+0xcc>
  if(dirlink(dp, name, ip->inum) < 0)
    80004896:	004a2603          	lw	a2,4(s4)
    8000489a:	fb040593          	add	a1,s0,-80
    8000489e:	8526                	mv	a0,s1
    800048a0:	f79fe0ef          	jal	80003818 <dirlink>
    800048a4:	06054363          	bltz	a0,8000490a <create+0x11a>
  iunlockput(dp);
    800048a8:	8526                	mv	a0,s1
    800048aa:	b5dfe0ef          	jal	80003406 <iunlockput>
  return ip;
    800048ae:	8ad2                	mv	s5,s4
    800048b0:	bf79                	j	8000484e <create+0x5e>
    iunlockput(dp);
    800048b2:	8526                	mv	a0,s1
    800048b4:	b53fe0ef          	jal	80003406 <iunlockput>
    return 0;
    800048b8:	8ad2                	mv	s5,s4
    800048ba:	bf51                	j	8000484e <create+0x5e>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    800048bc:	004a2603          	lw	a2,4(s4)
    800048c0:	00003597          	auipc	a1,0x3
    800048c4:	ec058593          	add	a1,a1,-320 # 80007780 <syscalls+0x2f0>
    800048c8:	8552                	mv	a0,s4
    800048ca:	f4ffe0ef          	jal	80003818 <dirlink>
    800048ce:	02054e63          	bltz	a0,8000490a <create+0x11a>
    800048d2:	40d0                	lw	a2,4(s1)
    800048d4:	00003597          	auipc	a1,0x3
    800048d8:	eb458593          	add	a1,a1,-332 # 80007788 <syscalls+0x2f8>
    800048dc:	8552                	mv	a0,s4
    800048de:	f3bfe0ef          	jal	80003818 <dirlink>
    800048e2:	02054463          	bltz	a0,8000490a <create+0x11a>
  if(dirlink(dp, name, ip->inum) < 0)
    800048e6:	004a2603          	lw	a2,4(s4)
    800048ea:	fb040593          	add	a1,s0,-80
    800048ee:	8526                	mv	a0,s1
    800048f0:	f29fe0ef          	jal	80003818 <dirlink>
    800048f4:	00054b63          	bltz	a0,8000490a <create+0x11a>
    dp->nlink++;  // for ".."
    800048f8:	04a4d783          	lhu	a5,74(s1)
    800048fc:	2785                	addw	a5,a5,1
    800048fe:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004902:	8526                	mv	a0,s1
    80004904:	849fe0ef          	jal	8000314c <iupdate>
    80004908:	b745                	j	800048a8 <create+0xb8>
  ip->nlink = 0;
    8000490a:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    8000490e:	8552                	mv	a0,s4
    80004910:	83dfe0ef          	jal	8000314c <iupdate>
  iunlockput(ip);
    80004914:	8552                	mv	a0,s4
    80004916:	af1fe0ef          	jal	80003406 <iunlockput>
  iunlockput(dp);
    8000491a:	8526                	mv	a0,s1
    8000491c:	aebfe0ef          	jal	80003406 <iunlockput>
  return 0;
    80004920:	b73d                	j	8000484e <create+0x5e>
    return 0;
    80004922:	8aaa                	mv	s5,a0
    80004924:	b72d                	j	8000484e <create+0x5e>

0000000080004926 <sys_dup>:
{
    80004926:	7179                	add	sp,sp,-48
    80004928:	f406                	sd	ra,40(sp)
    8000492a:	f022                	sd	s0,32(sp)
    8000492c:	ec26                	sd	s1,24(sp)
    8000492e:	e84a                	sd	s2,16(sp)
    80004930:	1800                	add	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004932:	fd840613          	add	a2,s0,-40
    80004936:	4581                	li	a1,0
    80004938:	4501                	li	a0,0
    8000493a:	e21ff0ef          	jal	8000475a <argfd>
    return -1;
    8000493e:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004940:	00054f63          	bltz	a0,8000495e <sys_dup+0x38>
  if((fd=fdalloc(f)) < 0)
    80004944:	fd843903          	ld	s2,-40(s0)
    80004948:	854a                	mv	a0,s2
    8000494a:	e69ff0ef          	jal	800047b2 <fdalloc>
    8000494e:	84aa                	mv	s1,a0
    return -1;
    80004950:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004952:	00054663          	bltz	a0,8000495e <sys_dup+0x38>
  filedup(f);
    80004956:	854a                	mv	a0,s2
    80004958:	ce4ff0ef          	jal	80003e3c <filedup>
  return fd;
    8000495c:	87a6                	mv	a5,s1
}
    8000495e:	853e                	mv	a0,a5
    80004960:	70a2                	ld	ra,40(sp)
    80004962:	7402                	ld	s0,32(sp)
    80004964:	64e2                	ld	s1,24(sp)
    80004966:	6942                	ld	s2,16(sp)
    80004968:	6145                	add	sp,sp,48
    8000496a:	8082                	ret

000000008000496c <sys_read>:
{
    8000496c:	7179                	add	sp,sp,-48
    8000496e:	f406                	sd	ra,40(sp)
    80004970:	f022                	sd	s0,32(sp)
    80004972:	1800                	add	s0,sp,48
  argaddr(1, &p);
    80004974:	fd840593          	add	a1,s0,-40
    80004978:	4505                	li	a0,1
    8000497a:	dd9fd0ef          	jal	80002752 <argaddr>
  argint(2, &n);
    8000497e:	fe440593          	add	a1,s0,-28
    80004982:	4509                	li	a0,2
    80004984:	db3fd0ef          	jal	80002736 <argint>
  if(argfd(0, 0, &f) < 0)
    80004988:	fe840613          	add	a2,s0,-24
    8000498c:	4581                	li	a1,0
    8000498e:	4501                	li	a0,0
    80004990:	dcbff0ef          	jal	8000475a <argfd>
    80004994:	87aa                	mv	a5,a0
    return -1;
    80004996:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004998:	0007ca63          	bltz	a5,800049ac <sys_read+0x40>
  return fileread(f, p, n);
    8000499c:	fe442603          	lw	a2,-28(s0)
    800049a0:	fd843583          	ld	a1,-40(s0)
    800049a4:	fe843503          	ld	a0,-24(s0)
    800049a8:	de0ff0ef          	jal	80003f88 <fileread>
}
    800049ac:	70a2                	ld	ra,40(sp)
    800049ae:	7402                	ld	s0,32(sp)
    800049b0:	6145                	add	sp,sp,48
    800049b2:	8082                	ret

00000000800049b4 <sys_write>:
{
    800049b4:	7179                	add	sp,sp,-48
    800049b6:	f406                	sd	ra,40(sp)
    800049b8:	f022                	sd	s0,32(sp)
    800049ba:	1800                	add	s0,sp,48
  argaddr(1, &p);
    800049bc:	fd840593          	add	a1,s0,-40
    800049c0:	4505                	li	a0,1
    800049c2:	d91fd0ef          	jal	80002752 <argaddr>
  argint(2, &n);
    800049c6:	fe440593          	add	a1,s0,-28
    800049ca:	4509                	li	a0,2
    800049cc:	d6bfd0ef          	jal	80002736 <argint>
  if(argfd(0, 0, &f) < 0)
    800049d0:	fe840613          	add	a2,s0,-24
    800049d4:	4581                	li	a1,0
    800049d6:	4501                	li	a0,0
    800049d8:	d83ff0ef          	jal	8000475a <argfd>
    800049dc:	87aa                	mv	a5,a0
    return -1;
    800049de:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    800049e0:	0007ca63          	bltz	a5,800049f4 <sys_write+0x40>
  return filewrite(f, p, n);
    800049e4:	fe442603          	lw	a2,-28(s0)
    800049e8:	fd843583          	ld	a1,-40(s0)
    800049ec:	fe843503          	ld	a0,-24(s0)
    800049f0:	e46ff0ef          	jal	80004036 <filewrite>
}
    800049f4:	70a2                	ld	ra,40(sp)
    800049f6:	7402                	ld	s0,32(sp)
    800049f8:	6145                	add	sp,sp,48
    800049fa:	8082                	ret

00000000800049fc <sys_close>:
{
    800049fc:	1101                	add	sp,sp,-32
    800049fe:	ec06                	sd	ra,24(sp)
    80004a00:	e822                	sd	s0,16(sp)
    80004a02:	1000                	add	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004a04:	fe040613          	add	a2,s0,-32
    80004a08:	fec40593          	add	a1,s0,-20
    80004a0c:	4501                	li	a0,0
    80004a0e:	d4dff0ef          	jal	8000475a <argfd>
    return -1;
    80004a12:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004a14:	02054063          	bltz	a0,80004a34 <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004a18:	e23fc0ef          	jal	8000183a <myproc>
    80004a1c:	fec42783          	lw	a5,-20(s0)
    80004a20:	07e9                	add	a5,a5,26
    80004a22:	078e                	sll	a5,a5,0x3
    80004a24:	953e                	add	a0,a0,a5
    80004a26:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004a2a:	fe043503          	ld	a0,-32(s0)
    80004a2e:	c54ff0ef          	jal	80003e82 <fileclose>
  return 0;
    80004a32:	4781                	li	a5,0
}
    80004a34:	853e                	mv	a0,a5
    80004a36:	60e2                	ld	ra,24(sp)
    80004a38:	6442                	ld	s0,16(sp)
    80004a3a:	6105                	add	sp,sp,32
    80004a3c:	8082                	ret

0000000080004a3e <sys_fstat>:
{
    80004a3e:	1101                	add	sp,sp,-32
    80004a40:	ec06                	sd	ra,24(sp)
    80004a42:	e822                	sd	s0,16(sp)
    80004a44:	1000                	add	s0,sp,32
  argaddr(1, &st);
    80004a46:	fe040593          	add	a1,s0,-32
    80004a4a:	4505                	li	a0,1
    80004a4c:	d07fd0ef          	jal	80002752 <argaddr>
  if(argfd(0, 0, &f) < 0)
    80004a50:	fe840613          	add	a2,s0,-24
    80004a54:	4581                	li	a1,0
    80004a56:	4501                	li	a0,0
    80004a58:	d03ff0ef          	jal	8000475a <argfd>
    80004a5c:	87aa                	mv	a5,a0
    return -1;
    80004a5e:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004a60:	0007c863          	bltz	a5,80004a70 <sys_fstat+0x32>
  return filestat(f, st);
    80004a64:	fe043583          	ld	a1,-32(s0)
    80004a68:	fe843503          	ld	a0,-24(s0)
    80004a6c:	cbeff0ef          	jal	80003f2a <filestat>
}
    80004a70:	60e2                	ld	ra,24(sp)
    80004a72:	6442                	ld	s0,16(sp)
    80004a74:	6105                	add	sp,sp,32
    80004a76:	8082                	ret

0000000080004a78 <sys_link>:
{
    80004a78:	7169                	add	sp,sp,-304
    80004a7a:	f606                	sd	ra,296(sp)
    80004a7c:	f222                	sd	s0,288(sp)
    80004a7e:	ee26                	sd	s1,280(sp)
    80004a80:	ea4a                	sd	s2,272(sp)
    80004a82:	1a00                	add	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004a84:	08000613          	li	a2,128
    80004a88:	ed040593          	add	a1,s0,-304
    80004a8c:	4501                	li	a0,0
    80004a8e:	ce1fd0ef          	jal	8000276e <argstr>
    return -1;
    80004a92:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004a94:	0c054663          	bltz	a0,80004b60 <sys_link+0xe8>
    80004a98:	08000613          	li	a2,128
    80004a9c:	f5040593          	add	a1,s0,-176
    80004aa0:	4505                	li	a0,1
    80004aa2:	ccdfd0ef          	jal	8000276e <argstr>
    return -1;
    80004aa6:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004aa8:	0a054c63          	bltz	a0,80004b60 <sys_link+0xe8>
  begin_op();
    80004aac:	fc3fe0ef          	jal	80003a6e <begin_op>
  if((ip = namei(old)) == 0){
    80004ab0:	ed040513          	add	a0,s0,-304
    80004ab4:	dfffe0ef          	jal	800038b2 <namei>
    80004ab8:	84aa                	mv	s1,a0
    80004aba:	c525                	beqz	a0,80004b22 <sys_link+0xaa>
  ilock(ip);
    80004abc:	f44fe0ef          	jal	80003200 <ilock>
  if(ip->type == T_DIR){
    80004ac0:	04449703          	lh	a4,68(s1)
    80004ac4:	4785                	li	a5,1
    80004ac6:	06f70263          	beq	a4,a5,80004b2a <sys_link+0xb2>
  ip->nlink++;
    80004aca:	04a4d783          	lhu	a5,74(s1)
    80004ace:	2785                	addw	a5,a5,1
    80004ad0:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004ad4:	8526                	mv	a0,s1
    80004ad6:	e76fe0ef          	jal	8000314c <iupdate>
  iunlock(ip);
    80004ada:	8526                	mv	a0,s1
    80004adc:	fcefe0ef          	jal	800032aa <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004ae0:	fd040593          	add	a1,s0,-48
    80004ae4:	f5040513          	add	a0,s0,-176
    80004ae8:	de5fe0ef          	jal	800038cc <nameiparent>
    80004aec:	892a                	mv	s2,a0
    80004aee:	c921                	beqz	a0,80004b3e <sys_link+0xc6>
  ilock(dp);
    80004af0:	f10fe0ef          	jal	80003200 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004af4:	00092703          	lw	a4,0(s2)
    80004af8:	409c                	lw	a5,0(s1)
    80004afa:	02f71f63          	bne	a4,a5,80004b38 <sys_link+0xc0>
    80004afe:	40d0                	lw	a2,4(s1)
    80004b00:	fd040593          	add	a1,s0,-48
    80004b04:	854a                	mv	a0,s2
    80004b06:	d13fe0ef          	jal	80003818 <dirlink>
    80004b0a:	02054763          	bltz	a0,80004b38 <sys_link+0xc0>
  iunlockput(dp);
    80004b0e:	854a                	mv	a0,s2
    80004b10:	8f7fe0ef          	jal	80003406 <iunlockput>
  iput(ip);
    80004b14:	8526                	mv	a0,s1
    80004b16:	869fe0ef          	jal	8000337e <iput>
  end_op();
    80004b1a:	fbffe0ef          	jal	80003ad8 <end_op>
  return 0;
    80004b1e:	4781                	li	a5,0
    80004b20:	a081                	j	80004b60 <sys_link+0xe8>
    end_op();
    80004b22:	fb7fe0ef          	jal	80003ad8 <end_op>
    return -1;
    80004b26:	57fd                	li	a5,-1
    80004b28:	a825                	j	80004b60 <sys_link+0xe8>
    iunlockput(ip);
    80004b2a:	8526                	mv	a0,s1
    80004b2c:	8dbfe0ef          	jal	80003406 <iunlockput>
    end_op();
    80004b30:	fa9fe0ef          	jal	80003ad8 <end_op>
    return -1;
    80004b34:	57fd                	li	a5,-1
    80004b36:	a02d                	j	80004b60 <sys_link+0xe8>
    iunlockput(dp);
    80004b38:	854a                	mv	a0,s2
    80004b3a:	8cdfe0ef          	jal	80003406 <iunlockput>
  ilock(ip);
    80004b3e:	8526                	mv	a0,s1
    80004b40:	ec0fe0ef          	jal	80003200 <ilock>
  ip->nlink--;
    80004b44:	04a4d783          	lhu	a5,74(s1)
    80004b48:	37fd                	addw	a5,a5,-1
    80004b4a:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004b4e:	8526                	mv	a0,s1
    80004b50:	dfcfe0ef          	jal	8000314c <iupdate>
  iunlockput(ip);
    80004b54:	8526                	mv	a0,s1
    80004b56:	8b1fe0ef          	jal	80003406 <iunlockput>
  end_op();
    80004b5a:	f7ffe0ef          	jal	80003ad8 <end_op>
  return -1;
    80004b5e:	57fd                	li	a5,-1
}
    80004b60:	853e                	mv	a0,a5
    80004b62:	70b2                	ld	ra,296(sp)
    80004b64:	7412                	ld	s0,288(sp)
    80004b66:	64f2                	ld	s1,280(sp)
    80004b68:	6952                	ld	s2,272(sp)
    80004b6a:	6155                	add	sp,sp,304
    80004b6c:	8082                	ret

0000000080004b6e <sys_unlink>:
{
    80004b6e:	7151                	add	sp,sp,-240
    80004b70:	f586                	sd	ra,232(sp)
    80004b72:	f1a2                	sd	s0,224(sp)
    80004b74:	eda6                	sd	s1,216(sp)
    80004b76:	e9ca                	sd	s2,208(sp)
    80004b78:	e5ce                	sd	s3,200(sp)
    80004b7a:	1980                	add	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80004b7c:	08000613          	li	a2,128
    80004b80:	f3040593          	add	a1,s0,-208
    80004b84:	4501                	li	a0,0
    80004b86:	be9fd0ef          	jal	8000276e <argstr>
    80004b8a:	12054b63          	bltz	a0,80004cc0 <sys_unlink+0x152>
  begin_op();
    80004b8e:	ee1fe0ef          	jal	80003a6e <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80004b92:	fb040593          	add	a1,s0,-80
    80004b96:	f3040513          	add	a0,s0,-208
    80004b9a:	d33fe0ef          	jal	800038cc <nameiparent>
    80004b9e:	84aa                	mv	s1,a0
    80004ba0:	c54d                	beqz	a0,80004c4a <sys_unlink+0xdc>
  ilock(dp);
    80004ba2:	e5efe0ef          	jal	80003200 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80004ba6:	00003597          	auipc	a1,0x3
    80004baa:	bda58593          	add	a1,a1,-1062 # 80007780 <syscalls+0x2f0>
    80004bae:	fb040513          	add	a0,s0,-80
    80004bb2:	a85fe0ef          	jal	80003636 <namecmp>
    80004bb6:	10050a63          	beqz	a0,80004cca <sys_unlink+0x15c>
    80004bba:	00003597          	auipc	a1,0x3
    80004bbe:	bce58593          	add	a1,a1,-1074 # 80007788 <syscalls+0x2f8>
    80004bc2:	fb040513          	add	a0,s0,-80
    80004bc6:	a71fe0ef          	jal	80003636 <namecmp>
    80004bca:	10050063          	beqz	a0,80004cca <sys_unlink+0x15c>
  if((ip = dirlookup(dp, name, &off)) == 0)
    80004bce:	f2c40613          	add	a2,s0,-212
    80004bd2:	fb040593          	add	a1,s0,-80
    80004bd6:	8526                	mv	a0,s1
    80004bd8:	a75fe0ef          	jal	8000364c <dirlookup>
    80004bdc:	892a                	mv	s2,a0
    80004bde:	0e050663          	beqz	a0,80004cca <sys_unlink+0x15c>
  ilock(ip);
    80004be2:	e1efe0ef          	jal	80003200 <ilock>
  if(ip->nlink < 1)
    80004be6:	04a91783          	lh	a5,74(s2)
    80004bea:	06f05463          	blez	a5,80004c52 <sys_unlink+0xe4>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80004bee:	04491703          	lh	a4,68(s2)
    80004bf2:	4785                	li	a5,1
    80004bf4:	06f70563          	beq	a4,a5,80004c5e <sys_unlink+0xf0>
  memset(&de, 0, sizeof(de));
    80004bf8:	4641                	li	a2,16
    80004bfa:	4581                	li	a1,0
    80004bfc:	fc040513          	add	a0,s0,-64
    80004c00:	874fc0ef          	jal	80000c74 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004c04:	4741                	li	a4,16
    80004c06:	f2c42683          	lw	a3,-212(s0)
    80004c0a:	fc040613          	add	a2,s0,-64
    80004c0e:	4581                	li	a1,0
    80004c10:	8526                	mv	a0,s1
    80004c12:	923fe0ef          	jal	80003534 <writei>
    80004c16:	47c1                	li	a5,16
    80004c18:	08f51563          	bne	a0,a5,80004ca2 <sys_unlink+0x134>
  if(ip->type == T_DIR){
    80004c1c:	04491703          	lh	a4,68(s2)
    80004c20:	4785                	li	a5,1
    80004c22:	08f70663          	beq	a4,a5,80004cae <sys_unlink+0x140>
  iunlockput(dp);
    80004c26:	8526                	mv	a0,s1
    80004c28:	fdefe0ef          	jal	80003406 <iunlockput>
  ip->nlink--;
    80004c2c:	04a95783          	lhu	a5,74(s2)
    80004c30:	37fd                	addw	a5,a5,-1
    80004c32:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004c36:	854a                	mv	a0,s2
    80004c38:	d14fe0ef          	jal	8000314c <iupdate>
  iunlockput(ip);
    80004c3c:	854a                	mv	a0,s2
    80004c3e:	fc8fe0ef          	jal	80003406 <iunlockput>
  end_op();
    80004c42:	e97fe0ef          	jal	80003ad8 <end_op>
  return 0;
    80004c46:	4501                	li	a0,0
    80004c48:	a079                	j	80004cd6 <sys_unlink+0x168>
    end_op();
    80004c4a:	e8ffe0ef          	jal	80003ad8 <end_op>
    return -1;
    80004c4e:	557d                	li	a0,-1
    80004c50:	a059                	j	80004cd6 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    80004c52:	00003517          	auipc	a0,0x3
    80004c56:	b3e50513          	add	a0,a0,-1218 # 80007790 <syscalls+0x300>
    80004c5a:	b05fb0ef          	jal	8000075e <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004c5e:	04c92703          	lw	a4,76(s2)
    80004c62:	02000793          	li	a5,32
    80004c66:	f8e7f9e3          	bgeu	a5,a4,80004bf8 <sys_unlink+0x8a>
    80004c6a:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004c6e:	4741                	li	a4,16
    80004c70:	86ce                	mv	a3,s3
    80004c72:	f1840613          	add	a2,s0,-232
    80004c76:	4581                	li	a1,0
    80004c78:	854a                	mv	a0,s2
    80004c7a:	fd6fe0ef          	jal	80003450 <readi>
    80004c7e:	47c1                	li	a5,16
    80004c80:	00f51b63          	bne	a0,a5,80004c96 <sys_unlink+0x128>
    if(de.inum != 0)
    80004c84:	f1845783          	lhu	a5,-232(s0)
    80004c88:	ef95                	bnez	a5,80004cc4 <sys_unlink+0x156>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004c8a:	29c1                	addw	s3,s3,16
    80004c8c:	04c92783          	lw	a5,76(s2)
    80004c90:	fcf9efe3          	bltu	s3,a5,80004c6e <sys_unlink+0x100>
    80004c94:	b795                	j	80004bf8 <sys_unlink+0x8a>
      panic("isdirempty: readi");
    80004c96:	00003517          	auipc	a0,0x3
    80004c9a:	b1250513          	add	a0,a0,-1262 # 800077a8 <syscalls+0x318>
    80004c9e:	ac1fb0ef          	jal	8000075e <panic>
    panic("unlink: writei");
    80004ca2:	00003517          	auipc	a0,0x3
    80004ca6:	b1e50513          	add	a0,a0,-1250 # 800077c0 <syscalls+0x330>
    80004caa:	ab5fb0ef          	jal	8000075e <panic>
    dp->nlink--;
    80004cae:	04a4d783          	lhu	a5,74(s1)
    80004cb2:	37fd                	addw	a5,a5,-1
    80004cb4:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004cb8:	8526                	mv	a0,s1
    80004cba:	c92fe0ef          	jal	8000314c <iupdate>
    80004cbe:	b7a5                	j	80004c26 <sys_unlink+0xb8>
    return -1;
    80004cc0:	557d                	li	a0,-1
    80004cc2:	a811                	j	80004cd6 <sys_unlink+0x168>
    iunlockput(ip);
    80004cc4:	854a                	mv	a0,s2
    80004cc6:	f40fe0ef          	jal	80003406 <iunlockput>
  iunlockput(dp);
    80004cca:	8526                	mv	a0,s1
    80004ccc:	f3afe0ef          	jal	80003406 <iunlockput>
  end_op();
    80004cd0:	e09fe0ef          	jal	80003ad8 <end_op>
  return -1;
    80004cd4:	557d                	li	a0,-1
}
    80004cd6:	70ae                	ld	ra,232(sp)
    80004cd8:	740e                	ld	s0,224(sp)
    80004cda:	64ee                	ld	s1,216(sp)
    80004cdc:	694e                	ld	s2,208(sp)
    80004cde:	69ae                	ld	s3,200(sp)
    80004ce0:	616d                	add	sp,sp,240
    80004ce2:	8082                	ret

0000000080004ce4 <sys_open>:

uint64
sys_open(void)
{
    80004ce4:	7131                	add	sp,sp,-192
    80004ce6:	fd06                	sd	ra,184(sp)
    80004ce8:	f922                	sd	s0,176(sp)
    80004cea:	f526                	sd	s1,168(sp)
    80004cec:	f14a                	sd	s2,160(sp)
    80004cee:	ed4e                	sd	s3,152(sp)
    80004cf0:	0180                	add	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80004cf2:	f4c40593          	add	a1,s0,-180
    80004cf6:	4505                	li	a0,1
    80004cf8:	a3ffd0ef          	jal	80002736 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80004cfc:	08000613          	li	a2,128
    80004d00:	f5040593          	add	a1,s0,-176
    80004d04:	4501                	li	a0,0
    80004d06:	a69fd0ef          	jal	8000276e <argstr>
    80004d0a:	87aa                	mv	a5,a0
    return -1;
    80004d0c:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80004d0e:	0807cc63          	bltz	a5,80004da6 <sys_open+0xc2>

  begin_op();
    80004d12:	d5dfe0ef          	jal	80003a6e <begin_op>

  if(omode & O_CREATE){
    80004d16:	f4c42783          	lw	a5,-180(s0)
    80004d1a:	2007f793          	and	a5,a5,512
    80004d1e:	cfd9                	beqz	a5,80004dbc <sys_open+0xd8>
    ip = create(path, T_FILE, 0, 0);
    80004d20:	4681                	li	a3,0
    80004d22:	4601                	li	a2,0
    80004d24:	4589                	li	a1,2
    80004d26:	f5040513          	add	a0,s0,-176
    80004d2a:	ac7ff0ef          	jal	800047f0 <create>
    80004d2e:	84aa                	mv	s1,a0
    if(ip == 0){
    80004d30:	c151                	beqz	a0,80004db4 <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80004d32:	04449703          	lh	a4,68(s1)
    80004d36:	478d                	li	a5,3
    80004d38:	00f71763          	bne	a4,a5,80004d46 <sys_open+0x62>
    80004d3c:	0464d703          	lhu	a4,70(s1)
    80004d40:	47a5                	li	a5,9
    80004d42:	0ae7e863          	bltu	a5,a4,80004df2 <sys_open+0x10e>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80004d46:	898ff0ef          	jal	80003dde <filealloc>
    80004d4a:	892a                	mv	s2,a0
    80004d4c:	cd4d                	beqz	a0,80004e06 <sys_open+0x122>
    80004d4e:	a65ff0ef          	jal	800047b2 <fdalloc>
    80004d52:	89aa                	mv	s3,a0
    80004d54:	0a054663          	bltz	a0,80004e00 <sys_open+0x11c>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80004d58:	04449703          	lh	a4,68(s1)
    80004d5c:	478d                	li	a5,3
    80004d5e:	0af70b63          	beq	a4,a5,80004e14 <sys_open+0x130>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80004d62:	4789                	li	a5,2
    80004d64:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80004d68:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80004d6c:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80004d70:	f4c42783          	lw	a5,-180(s0)
    80004d74:	0017c713          	xor	a4,a5,1
    80004d78:	8b05                	and	a4,a4,1
    80004d7a:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80004d7e:	0037f713          	and	a4,a5,3
    80004d82:	00e03733          	snez	a4,a4
    80004d86:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80004d8a:	4007f793          	and	a5,a5,1024
    80004d8e:	c791                	beqz	a5,80004d9a <sys_open+0xb6>
    80004d90:	04449703          	lh	a4,68(s1)
    80004d94:	4789                	li	a5,2
    80004d96:	08f70663          	beq	a4,a5,80004e22 <sys_open+0x13e>
    itrunc(ip);
  }

  iunlock(ip);
    80004d9a:	8526                	mv	a0,s1
    80004d9c:	d0efe0ef          	jal	800032aa <iunlock>
  end_op();
    80004da0:	d39fe0ef          	jal	80003ad8 <end_op>

  return fd;
    80004da4:	854e                	mv	a0,s3
}
    80004da6:	70ea                	ld	ra,184(sp)
    80004da8:	744a                	ld	s0,176(sp)
    80004daa:	74aa                	ld	s1,168(sp)
    80004dac:	790a                	ld	s2,160(sp)
    80004dae:	69ea                	ld	s3,152(sp)
    80004db0:	6129                	add	sp,sp,192
    80004db2:	8082                	ret
      end_op();
    80004db4:	d25fe0ef          	jal	80003ad8 <end_op>
      return -1;
    80004db8:	557d                	li	a0,-1
    80004dba:	b7f5                	j	80004da6 <sys_open+0xc2>
    if((ip = namei(path)) == 0){
    80004dbc:	f5040513          	add	a0,s0,-176
    80004dc0:	af3fe0ef          	jal	800038b2 <namei>
    80004dc4:	84aa                	mv	s1,a0
    80004dc6:	c115                	beqz	a0,80004dea <sys_open+0x106>
    ilock(ip);
    80004dc8:	c38fe0ef          	jal	80003200 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80004dcc:	04449703          	lh	a4,68(s1)
    80004dd0:	4785                	li	a5,1
    80004dd2:	f6f710e3          	bne	a4,a5,80004d32 <sys_open+0x4e>
    80004dd6:	f4c42783          	lw	a5,-180(s0)
    80004dda:	d7b5                	beqz	a5,80004d46 <sys_open+0x62>
      iunlockput(ip);
    80004ddc:	8526                	mv	a0,s1
    80004dde:	e28fe0ef          	jal	80003406 <iunlockput>
      end_op();
    80004de2:	cf7fe0ef          	jal	80003ad8 <end_op>
      return -1;
    80004de6:	557d                	li	a0,-1
    80004de8:	bf7d                	j	80004da6 <sys_open+0xc2>
      end_op();
    80004dea:	ceffe0ef          	jal	80003ad8 <end_op>
      return -1;
    80004dee:	557d                	li	a0,-1
    80004df0:	bf5d                	j	80004da6 <sys_open+0xc2>
    iunlockput(ip);
    80004df2:	8526                	mv	a0,s1
    80004df4:	e12fe0ef          	jal	80003406 <iunlockput>
    end_op();
    80004df8:	ce1fe0ef          	jal	80003ad8 <end_op>
    return -1;
    80004dfc:	557d                	li	a0,-1
    80004dfe:	b765                	j	80004da6 <sys_open+0xc2>
      fileclose(f);
    80004e00:	854a                	mv	a0,s2
    80004e02:	880ff0ef          	jal	80003e82 <fileclose>
    iunlockput(ip);
    80004e06:	8526                	mv	a0,s1
    80004e08:	dfefe0ef          	jal	80003406 <iunlockput>
    end_op();
    80004e0c:	ccdfe0ef          	jal	80003ad8 <end_op>
    return -1;
    80004e10:	557d                	li	a0,-1
    80004e12:	bf51                	j	80004da6 <sys_open+0xc2>
    f->type = FD_DEVICE;
    80004e14:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80004e18:	04649783          	lh	a5,70(s1)
    80004e1c:	02f91223          	sh	a5,36(s2)
    80004e20:	b7b1                	j	80004d6c <sys_open+0x88>
    itrunc(ip);
    80004e22:	8526                	mv	a0,s1
    80004e24:	cc6fe0ef          	jal	800032ea <itrunc>
    80004e28:	bf8d                	j	80004d9a <sys_open+0xb6>

0000000080004e2a <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80004e2a:	7175                	add	sp,sp,-144
    80004e2c:	e506                	sd	ra,136(sp)
    80004e2e:	e122                	sd	s0,128(sp)
    80004e30:	0900                	add	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80004e32:	c3dfe0ef          	jal	80003a6e <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80004e36:	08000613          	li	a2,128
    80004e3a:	f7040593          	add	a1,s0,-144
    80004e3e:	4501                	li	a0,0
    80004e40:	92ffd0ef          	jal	8000276e <argstr>
    80004e44:	02054363          	bltz	a0,80004e6a <sys_mkdir+0x40>
    80004e48:	4681                	li	a3,0
    80004e4a:	4601                	li	a2,0
    80004e4c:	4585                	li	a1,1
    80004e4e:	f7040513          	add	a0,s0,-144
    80004e52:	99fff0ef          	jal	800047f0 <create>
    80004e56:	c911                	beqz	a0,80004e6a <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80004e58:	daefe0ef          	jal	80003406 <iunlockput>
  end_op();
    80004e5c:	c7dfe0ef          	jal	80003ad8 <end_op>
  return 0;
    80004e60:	4501                	li	a0,0
}
    80004e62:	60aa                	ld	ra,136(sp)
    80004e64:	640a                	ld	s0,128(sp)
    80004e66:	6149                	add	sp,sp,144
    80004e68:	8082                	ret
    end_op();
    80004e6a:	c6ffe0ef          	jal	80003ad8 <end_op>
    return -1;
    80004e6e:	557d                	li	a0,-1
    80004e70:	bfcd                	j	80004e62 <sys_mkdir+0x38>

0000000080004e72 <sys_mknod>:

uint64
sys_mknod(void)
{
    80004e72:	7135                	add	sp,sp,-160
    80004e74:	ed06                	sd	ra,152(sp)
    80004e76:	e922                	sd	s0,144(sp)
    80004e78:	1100                	add	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80004e7a:	bf5fe0ef          	jal	80003a6e <begin_op>
  argint(1, &major);
    80004e7e:	f6c40593          	add	a1,s0,-148
    80004e82:	4505                	li	a0,1
    80004e84:	8b3fd0ef          	jal	80002736 <argint>
  argint(2, &minor);
    80004e88:	f6840593          	add	a1,s0,-152
    80004e8c:	4509                	li	a0,2
    80004e8e:	8a9fd0ef          	jal	80002736 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80004e92:	08000613          	li	a2,128
    80004e96:	f7040593          	add	a1,s0,-144
    80004e9a:	4501                	li	a0,0
    80004e9c:	8d3fd0ef          	jal	8000276e <argstr>
    80004ea0:	02054563          	bltz	a0,80004eca <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80004ea4:	f6841683          	lh	a3,-152(s0)
    80004ea8:	f6c41603          	lh	a2,-148(s0)
    80004eac:	458d                	li	a1,3
    80004eae:	f7040513          	add	a0,s0,-144
    80004eb2:	93fff0ef          	jal	800047f0 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80004eb6:	c911                	beqz	a0,80004eca <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80004eb8:	d4efe0ef          	jal	80003406 <iunlockput>
  end_op();
    80004ebc:	c1dfe0ef          	jal	80003ad8 <end_op>
  return 0;
    80004ec0:	4501                	li	a0,0
}
    80004ec2:	60ea                	ld	ra,152(sp)
    80004ec4:	644a                	ld	s0,144(sp)
    80004ec6:	610d                	add	sp,sp,160
    80004ec8:	8082                	ret
    end_op();
    80004eca:	c0ffe0ef          	jal	80003ad8 <end_op>
    return -1;
    80004ece:	557d                	li	a0,-1
    80004ed0:	bfcd                	j	80004ec2 <sys_mknod+0x50>

0000000080004ed2 <sys_chdir>:

uint64
sys_chdir(void)
{
    80004ed2:	7135                	add	sp,sp,-160
    80004ed4:	ed06                	sd	ra,152(sp)
    80004ed6:	e922                	sd	s0,144(sp)
    80004ed8:	e526                	sd	s1,136(sp)
    80004eda:	e14a                	sd	s2,128(sp)
    80004edc:	1100                	add	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80004ede:	95dfc0ef          	jal	8000183a <myproc>
    80004ee2:	892a                	mv	s2,a0
  
  begin_op();
    80004ee4:	b8bfe0ef          	jal	80003a6e <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80004ee8:	08000613          	li	a2,128
    80004eec:	f6040593          	add	a1,s0,-160
    80004ef0:	4501                	li	a0,0
    80004ef2:	87dfd0ef          	jal	8000276e <argstr>
    80004ef6:	04054163          	bltz	a0,80004f38 <sys_chdir+0x66>
    80004efa:	f6040513          	add	a0,s0,-160
    80004efe:	9b5fe0ef          	jal	800038b2 <namei>
    80004f02:	84aa                	mv	s1,a0
    80004f04:	c915                	beqz	a0,80004f38 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80004f06:	afafe0ef          	jal	80003200 <ilock>
  if(ip->type != T_DIR){
    80004f0a:	04449703          	lh	a4,68(s1)
    80004f0e:	4785                	li	a5,1
    80004f10:	02f71863          	bne	a4,a5,80004f40 <sys_chdir+0x6e>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80004f14:	8526                	mv	a0,s1
    80004f16:	b94fe0ef          	jal	800032aa <iunlock>
  iput(p->cwd);
    80004f1a:	15093503          	ld	a0,336(s2)
    80004f1e:	c60fe0ef          	jal	8000337e <iput>
  end_op();
    80004f22:	bb7fe0ef          	jal	80003ad8 <end_op>
  p->cwd = ip;
    80004f26:	14993823          	sd	s1,336(s2)
  return 0;
    80004f2a:	4501                	li	a0,0
}
    80004f2c:	60ea                	ld	ra,152(sp)
    80004f2e:	644a                	ld	s0,144(sp)
    80004f30:	64aa                	ld	s1,136(sp)
    80004f32:	690a                	ld	s2,128(sp)
    80004f34:	610d                	add	sp,sp,160
    80004f36:	8082                	ret
    end_op();
    80004f38:	ba1fe0ef          	jal	80003ad8 <end_op>
    return -1;
    80004f3c:	557d                	li	a0,-1
    80004f3e:	b7fd                	j	80004f2c <sys_chdir+0x5a>
    iunlockput(ip);
    80004f40:	8526                	mv	a0,s1
    80004f42:	cc4fe0ef          	jal	80003406 <iunlockput>
    end_op();
    80004f46:	b93fe0ef          	jal	80003ad8 <end_op>
    return -1;
    80004f4a:	557d                	li	a0,-1
    80004f4c:	b7c5                	j	80004f2c <sys_chdir+0x5a>

0000000080004f4e <sys_exec>:

uint64
sys_exec(void)
{
    80004f4e:	7121                	add	sp,sp,-448
    80004f50:	ff06                	sd	ra,440(sp)
    80004f52:	fb22                	sd	s0,432(sp)
    80004f54:	f726                	sd	s1,424(sp)
    80004f56:	f34a                	sd	s2,416(sp)
    80004f58:	ef4e                	sd	s3,408(sp)
    80004f5a:	eb52                	sd	s4,400(sp)
    80004f5c:	0380                	add	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80004f5e:	e4840593          	add	a1,s0,-440
    80004f62:	4505                	li	a0,1
    80004f64:	feefd0ef          	jal	80002752 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80004f68:	08000613          	li	a2,128
    80004f6c:	f5040593          	add	a1,s0,-176
    80004f70:	4501                	li	a0,0
    80004f72:	ffcfd0ef          	jal	8000276e <argstr>
    80004f76:	87aa                	mv	a5,a0
    return -1;
    80004f78:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    80004f7a:	0a07c463          	bltz	a5,80005022 <sys_exec+0xd4>
  }
  memset(argv, 0, sizeof(argv));
    80004f7e:	10000613          	li	a2,256
    80004f82:	4581                	li	a1,0
    80004f84:	e5040513          	add	a0,s0,-432
    80004f88:	cedfb0ef          	jal	80000c74 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80004f8c:	e5040493          	add	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    80004f90:	89a6                	mv	s3,s1
    80004f92:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80004f94:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80004f98:	00391513          	sll	a0,s2,0x3
    80004f9c:	e4040593          	add	a1,s0,-448
    80004fa0:	e4843783          	ld	a5,-440(s0)
    80004fa4:	953e                	add	a0,a0,a5
    80004fa6:	f06fd0ef          	jal	800026ac <fetchaddr>
    80004faa:	02054663          	bltz	a0,80004fd6 <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    80004fae:	e4043783          	ld	a5,-448(s0)
    80004fb2:	cf8d                	beqz	a5,80004fec <sys_exec+0x9e>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80004fb4:	b1dfb0ef          	jal	80000ad0 <kalloc>
    80004fb8:	85aa                	mv	a1,a0
    80004fba:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80004fbe:	cd01                	beqz	a0,80004fd6 <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80004fc0:	6605                	lui	a2,0x1
    80004fc2:	e4043503          	ld	a0,-448(s0)
    80004fc6:	f30fd0ef          	jal	800026f6 <fetchstr>
    80004fca:	00054663          	bltz	a0,80004fd6 <sys_exec+0x88>
    if(i >= NELEM(argv)){
    80004fce:	0905                	add	s2,s2,1
    80004fd0:	09a1                	add	s3,s3,8
    80004fd2:	fd4913e3          	bne	s2,s4,80004f98 <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004fd6:	f5040913          	add	s2,s0,-176
    80004fda:	6088                	ld	a0,0(s1)
    80004fdc:	c131                	beqz	a0,80005020 <sys_exec+0xd2>
    kfree(argv[i]);
    80004fde:	a11fb0ef          	jal	800009ee <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004fe2:	04a1                	add	s1,s1,8
    80004fe4:	ff249be3          	bne	s1,s2,80004fda <sys_exec+0x8c>
  return -1;
    80004fe8:	557d                	li	a0,-1
    80004fea:	a825                	j	80005022 <sys_exec+0xd4>
      argv[i] = 0;
    80004fec:	0009079b          	sext.w	a5,s2
    80004ff0:	078e                	sll	a5,a5,0x3
    80004ff2:	fd078793          	add	a5,a5,-48
    80004ff6:	97a2                	add	a5,a5,s0
    80004ff8:	e807b023          	sd	zero,-384(a5)
  int ret = exec(path, argv);
    80004ffc:	e5040593          	add	a1,s0,-432
    80005000:	f5040513          	add	a0,s0,-176
    80005004:	c1cff0ef          	jal	80004420 <exec>
    80005008:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000500a:	f5040993          	add	s3,s0,-176
    8000500e:	6088                	ld	a0,0(s1)
    80005010:	c511                	beqz	a0,8000501c <sys_exec+0xce>
    kfree(argv[i]);
    80005012:	9ddfb0ef          	jal	800009ee <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005016:	04a1                	add	s1,s1,8
    80005018:	ff349be3          	bne	s1,s3,8000500e <sys_exec+0xc0>
  return ret;
    8000501c:	854a                	mv	a0,s2
    8000501e:	a011                	j	80005022 <sys_exec+0xd4>
  return -1;
    80005020:	557d                	li	a0,-1
}
    80005022:	70fa                	ld	ra,440(sp)
    80005024:	745a                	ld	s0,432(sp)
    80005026:	74ba                	ld	s1,424(sp)
    80005028:	791a                	ld	s2,416(sp)
    8000502a:	69fa                	ld	s3,408(sp)
    8000502c:	6a5a                	ld	s4,400(sp)
    8000502e:	6139                	add	sp,sp,448
    80005030:	8082                	ret

0000000080005032 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005032:	7139                	add	sp,sp,-64
    80005034:	fc06                	sd	ra,56(sp)
    80005036:	f822                	sd	s0,48(sp)
    80005038:	f426                	sd	s1,40(sp)
    8000503a:	0080                	add	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    8000503c:	ffefc0ef          	jal	8000183a <myproc>
    80005040:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005042:	fd840593          	add	a1,s0,-40
    80005046:	4501                	li	a0,0
    80005048:	f0afd0ef          	jal	80002752 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    8000504c:	fc840593          	add	a1,s0,-56
    80005050:	fd040513          	add	a0,s0,-48
    80005054:	8f6ff0ef          	jal	8000414a <pipealloc>
    return -1;
    80005058:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    8000505a:	0a054463          	bltz	a0,80005102 <sys_pipe+0xd0>
  fd0 = -1;
    8000505e:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005062:	fd043503          	ld	a0,-48(s0)
    80005066:	f4cff0ef          	jal	800047b2 <fdalloc>
    8000506a:	fca42223          	sw	a0,-60(s0)
    8000506e:	08054163          	bltz	a0,800050f0 <sys_pipe+0xbe>
    80005072:	fc843503          	ld	a0,-56(s0)
    80005076:	f3cff0ef          	jal	800047b2 <fdalloc>
    8000507a:	fca42023          	sw	a0,-64(s0)
    8000507e:	06054063          	bltz	a0,800050de <sys_pipe+0xac>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005082:	4691                	li	a3,4
    80005084:	fc440613          	add	a2,s0,-60
    80005088:	fd843583          	ld	a1,-40(s0)
    8000508c:	68a8                	ld	a0,80(s1)
    8000508e:	c5efc0ef          	jal	800014ec <copyout>
    80005092:	00054e63          	bltz	a0,800050ae <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005096:	4691                	li	a3,4
    80005098:	fc040613          	add	a2,s0,-64
    8000509c:	fd843583          	ld	a1,-40(s0)
    800050a0:	0591                	add	a1,a1,4
    800050a2:	68a8                	ld	a0,80(s1)
    800050a4:	c48fc0ef          	jal	800014ec <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800050a8:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800050aa:	04055c63          	bgez	a0,80005102 <sys_pipe+0xd0>
    p->ofile[fd0] = 0;
    800050ae:	fc442783          	lw	a5,-60(s0)
    800050b2:	07e9                	add	a5,a5,26
    800050b4:	078e                	sll	a5,a5,0x3
    800050b6:	97a6                	add	a5,a5,s1
    800050b8:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800050bc:	fc042783          	lw	a5,-64(s0)
    800050c0:	07e9                	add	a5,a5,26
    800050c2:	078e                	sll	a5,a5,0x3
    800050c4:	94be                	add	s1,s1,a5
    800050c6:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    800050ca:	fd043503          	ld	a0,-48(s0)
    800050ce:	db5fe0ef          	jal	80003e82 <fileclose>
    fileclose(wf);
    800050d2:	fc843503          	ld	a0,-56(s0)
    800050d6:	dadfe0ef          	jal	80003e82 <fileclose>
    return -1;
    800050da:	57fd                	li	a5,-1
    800050dc:	a01d                	j	80005102 <sys_pipe+0xd0>
    if(fd0 >= 0)
    800050de:	fc442783          	lw	a5,-60(s0)
    800050e2:	0007c763          	bltz	a5,800050f0 <sys_pipe+0xbe>
      p->ofile[fd0] = 0;
    800050e6:	07e9                	add	a5,a5,26
    800050e8:	078e                	sll	a5,a5,0x3
    800050ea:	97a6                	add	a5,a5,s1
    800050ec:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    800050f0:	fd043503          	ld	a0,-48(s0)
    800050f4:	d8ffe0ef          	jal	80003e82 <fileclose>
    fileclose(wf);
    800050f8:	fc843503          	ld	a0,-56(s0)
    800050fc:	d87fe0ef          	jal	80003e82 <fileclose>
    return -1;
    80005100:	57fd                	li	a5,-1
}
    80005102:	853e                	mv	a0,a5
    80005104:	70e2                	ld	ra,56(sp)
    80005106:	7442                	ld	s0,48(sp)
    80005108:	74a2                	ld	s1,40(sp)
    8000510a:	6121                	add	sp,sp,64
    8000510c:	8082                	ret
	...

0000000080005110 <kernelvec>:
    80005110:	7111                	add	sp,sp,-256
    80005112:	e006                	sd	ra,0(sp)
    80005114:	e40a                	sd	sp,8(sp)
    80005116:	e80e                	sd	gp,16(sp)
    80005118:	ec12                	sd	tp,24(sp)
    8000511a:	f016                	sd	t0,32(sp)
    8000511c:	f41a                	sd	t1,40(sp)
    8000511e:	f81e                	sd	t2,48(sp)
    80005120:	e4aa                	sd	a0,72(sp)
    80005122:	e8ae                	sd	a1,80(sp)
    80005124:	ecb2                	sd	a2,88(sp)
    80005126:	f0b6                	sd	a3,96(sp)
    80005128:	f4ba                	sd	a4,104(sp)
    8000512a:	f8be                	sd	a5,112(sp)
    8000512c:	fcc2                	sd	a6,120(sp)
    8000512e:	e146                	sd	a7,128(sp)
    80005130:	edf2                	sd	t3,216(sp)
    80005132:	f1f6                	sd	t4,224(sp)
    80005134:	f5fa                	sd	t5,232(sp)
    80005136:	f9fe                	sd	t6,240(sp)
    80005138:	c84fd0ef          	jal	800025bc <kerneltrap>
    8000513c:	6082                	ld	ra,0(sp)
    8000513e:	6122                	ld	sp,8(sp)
    80005140:	61c2                	ld	gp,16(sp)
    80005142:	7282                	ld	t0,32(sp)
    80005144:	7322                	ld	t1,40(sp)
    80005146:	73c2                	ld	t2,48(sp)
    80005148:	6526                	ld	a0,72(sp)
    8000514a:	65c6                	ld	a1,80(sp)
    8000514c:	6666                	ld	a2,88(sp)
    8000514e:	7686                	ld	a3,96(sp)
    80005150:	7726                	ld	a4,104(sp)
    80005152:	77c6                	ld	a5,112(sp)
    80005154:	7866                	ld	a6,120(sp)
    80005156:	688a                	ld	a7,128(sp)
    80005158:	6e6e                	ld	t3,216(sp)
    8000515a:	7e8e                	ld	t4,224(sp)
    8000515c:	7f2e                	ld	t5,232(sp)
    8000515e:	7fce                	ld	t6,240(sp)
    80005160:	6111                	add	sp,sp,256
    80005162:	10200073          	sret
	...

000000008000516e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000516e:	1141                	add	sp,sp,-16
    80005170:	e422                	sd	s0,8(sp)
    80005172:	0800                	add	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005174:	0c0007b7          	lui	a5,0xc000
    80005178:	4705                	li	a4,1
    8000517a:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    8000517c:	c3d8                	sw	a4,4(a5)
}
    8000517e:	6422                	ld	s0,8(sp)
    80005180:	0141                	add	sp,sp,16
    80005182:	8082                	ret

0000000080005184 <plicinithart>:

void
plicinithart(void)
{
    80005184:	1141                	add	sp,sp,-16
    80005186:	e406                	sd	ra,8(sp)
    80005188:	e022                	sd	s0,0(sp)
    8000518a:	0800                	add	s0,sp,16
  int hart = cpuid();
    8000518c:	e7cfc0ef          	jal	80001808 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005190:	0085171b          	sllw	a4,a0,0x8
    80005194:	0c0027b7          	lui	a5,0xc002
    80005198:	97ba                	add	a5,a5,a4
    8000519a:	40200713          	li	a4,1026
    8000519e:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800051a2:	00d5151b          	sllw	a0,a0,0xd
    800051a6:	0c2017b7          	lui	a5,0xc201
    800051aa:	97aa                	add	a5,a5,a0
    800051ac:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800051b0:	60a2                	ld	ra,8(sp)
    800051b2:	6402                	ld	s0,0(sp)
    800051b4:	0141                	add	sp,sp,16
    800051b6:	8082                	ret

00000000800051b8 <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800051b8:	1141                	add	sp,sp,-16
    800051ba:	e406                	sd	ra,8(sp)
    800051bc:	e022                	sd	s0,0(sp)
    800051be:	0800                	add	s0,sp,16
  int hart = cpuid();
    800051c0:	e48fc0ef          	jal	80001808 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    800051c4:	00d5151b          	sllw	a0,a0,0xd
    800051c8:	0c2017b7          	lui	a5,0xc201
    800051cc:	97aa                	add	a5,a5,a0
  return irq;
}
    800051ce:	43c8                	lw	a0,4(a5)
    800051d0:	60a2                	ld	ra,8(sp)
    800051d2:	6402                	ld	s0,0(sp)
    800051d4:	0141                	add	sp,sp,16
    800051d6:	8082                	ret

00000000800051d8 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    800051d8:	1101                	add	sp,sp,-32
    800051da:	ec06                	sd	ra,24(sp)
    800051dc:	e822                	sd	s0,16(sp)
    800051de:	e426                	sd	s1,8(sp)
    800051e0:	1000                	add	s0,sp,32
    800051e2:	84aa                	mv	s1,a0
  int hart = cpuid();
    800051e4:	e24fc0ef          	jal	80001808 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    800051e8:	00d5151b          	sllw	a0,a0,0xd
    800051ec:	0c2017b7          	lui	a5,0xc201
    800051f0:	97aa                	add	a5,a5,a0
    800051f2:	c3c4                	sw	s1,4(a5)
}
    800051f4:	60e2                	ld	ra,24(sp)
    800051f6:	6442                	ld	s0,16(sp)
    800051f8:	64a2                	ld	s1,8(sp)
    800051fa:	6105                	add	sp,sp,32
    800051fc:	8082                	ret

00000000800051fe <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    800051fe:	1141                	add	sp,sp,-16
    80005200:	e406                	sd	ra,8(sp)
    80005202:	e022                	sd	s0,0(sp)
    80005204:	0800                	add	s0,sp,16
  if(i >= NUM)
    80005206:	479d                	li	a5,7
    80005208:	04a7ca63          	blt	a5,a0,8000525c <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    8000520c:	0001c797          	auipc	a5,0x1c
    80005210:	98478793          	add	a5,a5,-1660 # 80020b90 <disk>
    80005214:	97aa                	add	a5,a5,a0
    80005216:	0187c783          	lbu	a5,24(a5)
    8000521a:	e7b9                	bnez	a5,80005268 <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    8000521c:	00451693          	sll	a3,a0,0x4
    80005220:	0001c797          	auipc	a5,0x1c
    80005224:	97078793          	add	a5,a5,-1680 # 80020b90 <disk>
    80005228:	6398                	ld	a4,0(a5)
    8000522a:	9736                	add	a4,a4,a3
    8000522c:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005230:	6398                	ld	a4,0(a5)
    80005232:	9736                	add	a4,a4,a3
    80005234:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005238:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    8000523c:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005240:	97aa                	add	a5,a5,a0
    80005242:	4705                	li	a4,1
    80005244:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005248:	0001c517          	auipc	a0,0x1c
    8000524c:	96050513          	add	a0,a0,-1696 # 80020ba8 <disk+0x18>
    80005250:	c1ffc0ef          	jal	80001e6e <wakeup>
}
    80005254:	60a2                	ld	ra,8(sp)
    80005256:	6402                	ld	s0,0(sp)
    80005258:	0141                	add	sp,sp,16
    8000525a:	8082                	ret
    panic("free_desc 1");
    8000525c:	00002517          	auipc	a0,0x2
    80005260:	57450513          	add	a0,a0,1396 # 800077d0 <syscalls+0x340>
    80005264:	cfafb0ef          	jal	8000075e <panic>
    panic("free_desc 2");
    80005268:	00002517          	auipc	a0,0x2
    8000526c:	57850513          	add	a0,a0,1400 # 800077e0 <syscalls+0x350>
    80005270:	ceefb0ef          	jal	8000075e <panic>

0000000080005274 <virtio_disk_init>:
{
    80005274:	1101                	add	sp,sp,-32
    80005276:	ec06                	sd	ra,24(sp)
    80005278:	e822                	sd	s0,16(sp)
    8000527a:	e426                	sd	s1,8(sp)
    8000527c:	e04a                	sd	s2,0(sp)
    8000527e:	1000                	add	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005280:	00002597          	auipc	a1,0x2
    80005284:	57058593          	add	a1,a1,1392 # 800077f0 <syscalls+0x360>
    80005288:	0001c517          	auipc	a0,0x1c
    8000528c:	a3050513          	add	a0,a0,-1488 # 80020cb8 <disk+0x128>
    80005290:	891fb0ef          	jal	80000b20 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005294:	100017b7          	lui	a5,0x10001
    80005298:	4398                	lw	a4,0(a5)
    8000529a:	2701                	sext.w	a4,a4
    8000529c:	747277b7          	lui	a5,0x74727
    800052a0:	97678793          	add	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800052a4:	12f71f63          	bne	a4,a5,800053e2 <virtio_disk_init+0x16e>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800052a8:	100017b7          	lui	a5,0x10001
    800052ac:	43dc                	lw	a5,4(a5)
    800052ae:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800052b0:	4709                	li	a4,2
    800052b2:	12e79863          	bne	a5,a4,800053e2 <virtio_disk_init+0x16e>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800052b6:	100017b7          	lui	a5,0x10001
    800052ba:	479c                	lw	a5,8(a5)
    800052bc:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800052be:	12e79263          	bne	a5,a4,800053e2 <virtio_disk_init+0x16e>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    800052c2:	100017b7          	lui	a5,0x10001
    800052c6:	47d8                	lw	a4,12(a5)
    800052c8:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800052ca:	554d47b7          	lui	a5,0x554d4
    800052ce:	55178793          	add	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800052d2:	10f71863          	bne	a4,a5,800053e2 <virtio_disk_init+0x16e>
  *R(VIRTIO_MMIO_STATUS) = status;
    800052d6:	100017b7          	lui	a5,0x10001
    800052da:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    800052de:	4705                	li	a4,1
    800052e0:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800052e2:	470d                	li	a4,3
    800052e4:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    800052e6:	4b98                	lw	a4,16(a5)
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    800052e8:	c7ffe6b7          	lui	a3,0xc7ffe
    800052ec:	75f68693          	add	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff47fdda8f>
    800052f0:	8f75                	and	a4,a4,a3
    800052f2:	d398                	sw	a4,32(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800052f4:	472d                	li	a4,11
    800052f6:	dbb8                	sw	a4,112(a5)
  status = *R(VIRTIO_MMIO_STATUS);
    800052f8:	5bbc                	lw	a5,112(a5)
    800052fa:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    800052fe:	8ba1                	and	a5,a5,8
    80005300:	0e078763          	beqz	a5,800053ee <virtio_disk_init+0x17a>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005304:	100017b7          	lui	a5,0x10001
    80005308:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    8000530c:	43fc                	lw	a5,68(a5)
    8000530e:	2781                	sext.w	a5,a5
    80005310:	0e079563          	bnez	a5,800053fa <virtio_disk_init+0x186>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005314:	100017b7          	lui	a5,0x10001
    80005318:	5bdc                	lw	a5,52(a5)
    8000531a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000531c:	0e078563          	beqz	a5,80005406 <virtio_disk_init+0x192>
  if(max < NUM)
    80005320:	471d                	li	a4,7
    80005322:	0ef77863          	bgeu	a4,a5,80005412 <virtio_disk_init+0x19e>
  disk.desc = kalloc();
    80005326:	faafb0ef          	jal	80000ad0 <kalloc>
    8000532a:	0001c497          	auipc	s1,0x1c
    8000532e:	86648493          	add	s1,s1,-1946 # 80020b90 <disk>
    80005332:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005334:	f9cfb0ef          	jal	80000ad0 <kalloc>
    80005338:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000533a:	f96fb0ef          	jal	80000ad0 <kalloc>
    8000533e:	87aa                	mv	a5,a0
    80005340:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80005342:	6088                	ld	a0,0(s1)
    80005344:	cd69                	beqz	a0,8000541e <virtio_disk_init+0x1aa>
    80005346:	0001c717          	auipc	a4,0x1c
    8000534a:	85273703          	ld	a4,-1966(a4) # 80020b98 <disk+0x8>
    8000534e:	cb61                	beqz	a4,8000541e <virtio_disk_init+0x1aa>
    80005350:	c7f9                	beqz	a5,8000541e <virtio_disk_init+0x1aa>
  memset(disk.desc, 0, PGSIZE);
    80005352:	6605                	lui	a2,0x1
    80005354:	4581                	li	a1,0
    80005356:	91ffb0ef          	jal	80000c74 <memset>
  memset(disk.avail, 0, PGSIZE);
    8000535a:	0001c497          	auipc	s1,0x1c
    8000535e:	83648493          	add	s1,s1,-1994 # 80020b90 <disk>
    80005362:	6605                	lui	a2,0x1
    80005364:	4581                	li	a1,0
    80005366:	6488                	ld	a0,8(s1)
    80005368:	90dfb0ef          	jal	80000c74 <memset>
  memset(disk.used, 0, PGSIZE);
    8000536c:	6605                	lui	a2,0x1
    8000536e:	4581                	li	a1,0
    80005370:	6888                	ld	a0,16(s1)
    80005372:	903fb0ef          	jal	80000c74 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005376:	100017b7          	lui	a5,0x10001
    8000537a:	4721                	li	a4,8
    8000537c:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    8000537e:	4098                	lw	a4,0(s1)
    80005380:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80005384:	40d8                	lw	a4,4(s1)
    80005386:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    8000538a:	6498                	ld	a4,8(s1)
    8000538c:	0007069b          	sext.w	a3,a4
    80005390:	08d7a823          	sw	a3,144(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005394:	9701                	sra	a4,a4,0x20
    80005396:	08e7aa23          	sw	a4,148(a5)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    8000539a:	6898                	ld	a4,16(s1)
    8000539c:	0007069b          	sext.w	a3,a4
    800053a0:	0ad7a023          	sw	a3,160(a5)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    800053a4:	9701                	sra	a4,a4,0x20
    800053a6:	0ae7a223          	sw	a4,164(a5)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    800053aa:	4705                	li	a4,1
    800053ac:	c3f8                	sw	a4,68(a5)
    disk.free[i] = 1;
    800053ae:	00e48c23          	sb	a4,24(s1)
    800053b2:	00e48ca3          	sb	a4,25(s1)
    800053b6:	00e48d23          	sb	a4,26(s1)
    800053ba:	00e48da3          	sb	a4,27(s1)
    800053be:	00e48e23          	sb	a4,28(s1)
    800053c2:	00e48ea3          	sb	a4,29(s1)
    800053c6:	00e48f23          	sb	a4,30(s1)
    800053ca:	00e48fa3          	sb	a4,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    800053ce:	00496913          	or	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    800053d2:	0727a823          	sw	s2,112(a5)
}
    800053d6:	60e2                	ld	ra,24(sp)
    800053d8:	6442                	ld	s0,16(sp)
    800053da:	64a2                	ld	s1,8(sp)
    800053dc:	6902                	ld	s2,0(sp)
    800053de:	6105                	add	sp,sp,32
    800053e0:	8082                	ret
    panic("could not find virtio disk");
    800053e2:	00002517          	auipc	a0,0x2
    800053e6:	41e50513          	add	a0,a0,1054 # 80007800 <syscalls+0x370>
    800053ea:	b74fb0ef          	jal	8000075e <panic>
    panic("virtio disk FEATURES_OK unset");
    800053ee:	00002517          	auipc	a0,0x2
    800053f2:	43250513          	add	a0,a0,1074 # 80007820 <syscalls+0x390>
    800053f6:	b68fb0ef          	jal	8000075e <panic>
    panic("virtio disk should not be ready");
    800053fa:	00002517          	auipc	a0,0x2
    800053fe:	44650513          	add	a0,a0,1094 # 80007840 <syscalls+0x3b0>
    80005402:	b5cfb0ef          	jal	8000075e <panic>
    panic("virtio disk has no queue 0");
    80005406:	00002517          	auipc	a0,0x2
    8000540a:	45a50513          	add	a0,a0,1114 # 80007860 <syscalls+0x3d0>
    8000540e:	b50fb0ef          	jal	8000075e <panic>
    panic("virtio disk max queue too short");
    80005412:	00002517          	auipc	a0,0x2
    80005416:	46e50513          	add	a0,a0,1134 # 80007880 <syscalls+0x3f0>
    8000541a:	b44fb0ef          	jal	8000075e <panic>
    panic("virtio disk kalloc");
    8000541e:	00002517          	auipc	a0,0x2
    80005422:	48250513          	add	a0,a0,1154 # 800078a0 <syscalls+0x410>
    80005426:	b38fb0ef          	jal	8000075e <panic>

000000008000542a <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    8000542a:	7159                	add	sp,sp,-112
    8000542c:	f486                	sd	ra,104(sp)
    8000542e:	f0a2                	sd	s0,96(sp)
    80005430:	eca6                	sd	s1,88(sp)
    80005432:	e8ca                	sd	s2,80(sp)
    80005434:	e4ce                	sd	s3,72(sp)
    80005436:	e0d2                	sd	s4,64(sp)
    80005438:	fc56                	sd	s5,56(sp)
    8000543a:	f85a                	sd	s6,48(sp)
    8000543c:	f45e                	sd	s7,40(sp)
    8000543e:	f062                	sd	s8,32(sp)
    80005440:	ec66                	sd	s9,24(sp)
    80005442:	e86a                	sd	s10,16(sp)
    80005444:	1880                	add	s0,sp,112
    80005446:	8a2a                	mv	s4,a0
    80005448:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    8000544a:	00c52c83          	lw	s9,12(a0)
    8000544e:	001c9c9b          	sllw	s9,s9,0x1
    80005452:	1c82                	sll	s9,s9,0x20
    80005454:	020cdc93          	srl	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    80005458:	0001c517          	auipc	a0,0x1c
    8000545c:	86050513          	add	a0,a0,-1952 # 80020cb8 <disk+0x128>
    80005460:	f40fb0ef          	jal	80000ba0 <acquire>
  for(int i = 0; i < 3; i++){
    80005464:	4901                	li	s2,0
  for(int i = 0; i < NUM; i++){
    80005466:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005468:	0001bb17          	auipc	s6,0x1b
    8000546c:	728b0b13          	add	s6,s6,1832 # 80020b90 <disk>
  for(int i = 0; i < 3; i++){
    80005470:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005472:	0001cc17          	auipc	s8,0x1c
    80005476:	846c0c13          	add	s8,s8,-1978 # 80020cb8 <disk+0x128>
    8000547a:	a8b1                	j	800054d6 <virtio_disk_rw+0xac>
      disk.free[i] = 0;
    8000547c:	00fb0733          	add	a4,s6,a5
    80005480:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80005484:	c11c                	sw	a5,0(a0)
    if(idx[i] < 0){
    80005486:	0207c563          	bltz	a5,800054b0 <virtio_disk_rw+0x86>
  for(int i = 0; i < 3; i++){
    8000548a:	2605                	addw	a2,a2,1 # 1001 <_entry-0x7fffefff>
    8000548c:	0591                	add	a1,a1,4
    8000548e:	05560963          	beq	a2,s5,800054e0 <virtio_disk_rw+0xb6>
    idx[i] = alloc_desc();
    80005492:	852e                	mv	a0,a1
  for(int i = 0; i < NUM; i++){
    80005494:	0001b717          	auipc	a4,0x1b
    80005498:	6fc70713          	add	a4,a4,1788 # 80020b90 <disk>
    8000549c:	87ca                	mv	a5,s2
    if(disk.free[i]){
    8000549e:	01874683          	lbu	a3,24(a4)
    800054a2:	fee9                	bnez	a3,8000547c <virtio_disk_rw+0x52>
  for(int i = 0; i < NUM; i++){
    800054a4:	2785                	addw	a5,a5,1
    800054a6:	0705                	add	a4,a4,1
    800054a8:	fe979be3          	bne	a5,s1,8000549e <virtio_disk_rw+0x74>
    idx[i] = alloc_desc();
    800054ac:	57fd                	li	a5,-1
    800054ae:	c11c                	sw	a5,0(a0)
      for(int j = 0; j < i; j++)
    800054b0:	00c05c63          	blez	a2,800054c8 <virtio_disk_rw+0x9e>
    800054b4:	060a                	sll	a2,a2,0x2
    800054b6:	01360d33          	add	s10,a2,s3
        free_desc(idx[j]);
    800054ba:	0009a503          	lw	a0,0(s3)
    800054be:	d41ff0ef          	jal	800051fe <free_desc>
      for(int j = 0; j < i; j++)
    800054c2:	0991                	add	s3,s3,4
    800054c4:	ffa99be3          	bne	s3,s10,800054ba <virtio_disk_rw+0x90>
    sleep(&disk.free[0], &disk.vdisk_lock);
    800054c8:	85e2                	mv	a1,s8
    800054ca:	0001b517          	auipc	a0,0x1b
    800054ce:	6de50513          	add	a0,a0,1758 # 80020ba8 <disk+0x18>
    800054d2:	951fc0ef          	jal	80001e22 <sleep>
  for(int i = 0; i < 3; i++){
    800054d6:	f9040993          	add	s3,s0,-112
{
    800054da:	85ce                	mv	a1,s3
  for(int i = 0; i < 3; i++){
    800054dc:	864a                	mv	a2,s2
    800054de:	bf55                	j	80005492 <virtio_disk_rw+0x68>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800054e0:	f9042503          	lw	a0,-112(s0)
    800054e4:	00a50713          	add	a4,a0,10
    800054e8:	0712                	sll	a4,a4,0x4

  if(write)
    800054ea:	0001b797          	auipc	a5,0x1b
    800054ee:	6a678793          	add	a5,a5,1702 # 80020b90 <disk>
    800054f2:	00e786b3          	add	a3,a5,a4
    800054f6:	01703633          	snez	a2,s7
    800054fa:	c690                	sw	a2,8(a3)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    800054fc:	0006a623          	sw	zero,12(a3)
  buf0->sector = sector;
    80005500:	0196b823          	sd	s9,16(a3)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80005504:	f6070613          	add	a2,a4,-160
    80005508:	6394                	ld	a3,0(a5)
    8000550a:	96b2                	add	a3,a3,a2
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000550c:	00870593          	add	a1,a4,8
    80005510:	95be                	add	a1,a1,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005512:	e28c                	sd	a1,0(a3)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005514:	0007b803          	ld	a6,0(a5)
    80005518:	9642                	add	a2,a2,a6
    8000551a:	46c1                	li	a3,16
    8000551c:	c614                	sw	a3,8(a2)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    8000551e:	4585                	li	a1,1
    80005520:	00b61623          	sh	a1,12(a2)
  disk.desc[idx[0]].next = idx[1];
    80005524:	f9442683          	lw	a3,-108(s0)
    80005528:	00d61723          	sh	a3,14(a2)

  disk.desc[idx[1]].addr = (uint64) b->data;
    8000552c:	0692                	sll	a3,a3,0x4
    8000552e:	9836                	add	a6,a6,a3
    80005530:	058a0613          	add	a2,s4,88
    80005534:	00c83023          	sd	a2,0(a6)
  disk.desc[idx[1]].len = BSIZE;
    80005538:	0007b803          	ld	a6,0(a5)
    8000553c:	96c2                	add	a3,a3,a6
    8000553e:	40000613          	li	a2,1024
    80005542:	c690                	sw	a2,8(a3)
  if(write)
    80005544:	001bb613          	seqz	a2,s7
    80005548:	0016161b          	sllw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    8000554c:	00166613          	or	a2,a2,1
    80005550:	00c69623          	sh	a2,12(a3)
  disk.desc[idx[1]].next = idx[2];
    80005554:	f9842603          	lw	a2,-104(s0)
    80005558:	00c69723          	sh	a2,14(a3)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    8000555c:	00250693          	add	a3,a0,2
    80005560:	0692                	sll	a3,a3,0x4
    80005562:	96be                	add	a3,a3,a5
    80005564:	58fd                	li	a7,-1
    80005566:	01168823          	sb	a7,16(a3)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    8000556a:	0612                	sll	a2,a2,0x4
    8000556c:	9832                	add	a6,a6,a2
    8000556e:	f9070713          	add	a4,a4,-112
    80005572:	973e                	add	a4,a4,a5
    80005574:	00e83023          	sd	a4,0(a6)
  disk.desc[idx[2]].len = 1;
    80005578:	6398                	ld	a4,0(a5)
    8000557a:	9732                	add	a4,a4,a2
    8000557c:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    8000557e:	4609                	li	a2,2
    80005580:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[2]].next = 0;
    80005584:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005588:	00ba2223          	sw	a1,4(s4)
  disk.info[idx[0]].b = b;
    8000558c:	0146b423          	sd	s4,8(a3)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005590:	6794                	ld	a3,8(a5)
    80005592:	0026d703          	lhu	a4,2(a3)
    80005596:	8b1d                	and	a4,a4,7
    80005598:	0706                	sll	a4,a4,0x1
    8000559a:	96ba                	add	a3,a3,a4
    8000559c:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    800055a0:	0ff0000f          	fence

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    800055a4:	6798                	ld	a4,8(a5)
    800055a6:	00275783          	lhu	a5,2(a4)
    800055aa:	2785                	addw	a5,a5,1
    800055ac:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    800055b0:	0ff0000f          	fence

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800055b4:	100017b7          	lui	a5,0x10001
    800055b8:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    800055bc:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    800055c0:	0001b917          	auipc	s2,0x1b
    800055c4:	6f890913          	add	s2,s2,1784 # 80020cb8 <disk+0x128>
  while(b->disk == 1) {
    800055c8:	4485                	li	s1,1
    800055ca:	00b79a63          	bne	a5,a1,800055de <virtio_disk_rw+0x1b4>
    sleep(b, &disk.vdisk_lock);
    800055ce:	85ca                	mv	a1,s2
    800055d0:	8552                	mv	a0,s4
    800055d2:	851fc0ef          	jal	80001e22 <sleep>
  while(b->disk == 1) {
    800055d6:	004a2783          	lw	a5,4(s4)
    800055da:	fe978ae3          	beq	a5,s1,800055ce <virtio_disk_rw+0x1a4>
  }

  disk.info[idx[0]].b = 0;
    800055de:	f9042903          	lw	s2,-112(s0)
    800055e2:	00290713          	add	a4,s2,2
    800055e6:	0712                	sll	a4,a4,0x4
    800055e8:	0001b797          	auipc	a5,0x1b
    800055ec:	5a878793          	add	a5,a5,1448 # 80020b90 <disk>
    800055f0:	97ba                	add	a5,a5,a4
    800055f2:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    800055f6:	0001b997          	auipc	s3,0x1b
    800055fa:	59a98993          	add	s3,s3,1434 # 80020b90 <disk>
    800055fe:	00491713          	sll	a4,s2,0x4
    80005602:	0009b783          	ld	a5,0(s3)
    80005606:	97ba                	add	a5,a5,a4
    80005608:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    8000560c:	854a                	mv	a0,s2
    8000560e:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005612:	bedff0ef          	jal	800051fe <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005616:	8885                	and	s1,s1,1
    80005618:	f0fd                	bnez	s1,800055fe <virtio_disk_rw+0x1d4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    8000561a:	0001b517          	auipc	a0,0x1b
    8000561e:	69e50513          	add	a0,a0,1694 # 80020cb8 <disk+0x128>
    80005622:	e16fb0ef          	jal	80000c38 <release>
}
    80005626:	70a6                	ld	ra,104(sp)
    80005628:	7406                	ld	s0,96(sp)
    8000562a:	64e6                	ld	s1,88(sp)
    8000562c:	6946                	ld	s2,80(sp)
    8000562e:	69a6                	ld	s3,72(sp)
    80005630:	6a06                	ld	s4,64(sp)
    80005632:	7ae2                	ld	s5,56(sp)
    80005634:	7b42                	ld	s6,48(sp)
    80005636:	7ba2                	ld	s7,40(sp)
    80005638:	7c02                	ld	s8,32(sp)
    8000563a:	6ce2                	ld	s9,24(sp)
    8000563c:	6d42                	ld	s10,16(sp)
    8000563e:	6165                	add	sp,sp,112
    80005640:	8082                	ret

0000000080005642 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005642:	1101                	add	sp,sp,-32
    80005644:	ec06                	sd	ra,24(sp)
    80005646:	e822                	sd	s0,16(sp)
    80005648:	e426                	sd	s1,8(sp)
    8000564a:	1000                	add	s0,sp,32
  acquire(&disk.vdisk_lock);
    8000564c:	0001b497          	auipc	s1,0x1b
    80005650:	54448493          	add	s1,s1,1348 # 80020b90 <disk>
    80005654:	0001b517          	auipc	a0,0x1b
    80005658:	66450513          	add	a0,a0,1636 # 80020cb8 <disk+0x128>
    8000565c:	d44fb0ef          	jal	80000ba0 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005660:	10001737          	lui	a4,0x10001
    80005664:	533c                	lw	a5,96(a4)
    80005666:	8b8d                	and	a5,a5,3
    80005668:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    8000566a:	0ff0000f          	fence

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    8000566e:	689c                	ld	a5,16(s1)
    80005670:	0204d703          	lhu	a4,32(s1)
    80005674:	0027d783          	lhu	a5,2(a5)
    80005678:	04f70663          	beq	a4,a5,800056c4 <virtio_disk_intr+0x82>
    __sync_synchronize();
    8000567c:	0ff0000f          	fence
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005680:	6898                	ld	a4,16(s1)
    80005682:	0204d783          	lhu	a5,32(s1)
    80005686:	8b9d                	and	a5,a5,7
    80005688:	078e                	sll	a5,a5,0x3
    8000568a:	97ba                	add	a5,a5,a4
    8000568c:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    8000568e:	00278713          	add	a4,a5,2
    80005692:	0712                	sll	a4,a4,0x4
    80005694:	9726                	add	a4,a4,s1
    80005696:	01074703          	lbu	a4,16(a4) # 10001010 <_entry-0x6fffeff0>
    8000569a:	e321                	bnez	a4,800056da <virtio_disk_intr+0x98>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    8000569c:	0789                	add	a5,a5,2
    8000569e:	0792                	sll	a5,a5,0x4
    800056a0:	97a6                	add	a5,a5,s1
    800056a2:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    800056a4:	00052223          	sw	zero,4(a0)
    wakeup(b);
    800056a8:	fc6fc0ef          	jal	80001e6e <wakeup>

    disk.used_idx += 1;
    800056ac:	0204d783          	lhu	a5,32(s1)
    800056b0:	2785                	addw	a5,a5,1
    800056b2:	17c2                	sll	a5,a5,0x30
    800056b4:	93c1                	srl	a5,a5,0x30
    800056b6:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    800056ba:	6898                	ld	a4,16(s1)
    800056bc:	00275703          	lhu	a4,2(a4)
    800056c0:	faf71ee3          	bne	a4,a5,8000567c <virtio_disk_intr+0x3a>
  }

  release(&disk.vdisk_lock);
    800056c4:	0001b517          	auipc	a0,0x1b
    800056c8:	5f450513          	add	a0,a0,1524 # 80020cb8 <disk+0x128>
    800056cc:	d6cfb0ef          	jal	80000c38 <release>
}
    800056d0:	60e2                	ld	ra,24(sp)
    800056d2:	6442                	ld	s0,16(sp)
    800056d4:	64a2                	ld	s1,8(sp)
    800056d6:	6105                	add	sp,sp,32
    800056d8:	8082                	ret
      panic("virtio_disk_intr status");
    800056da:	00002517          	auipc	a0,0x2
    800056de:	1de50513          	add	a0,a0,478 # 800078b8 <syscalls+0x428>
    800056e2:	87cfb0ef          	jal	8000075e <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	sll	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	8282                	jr	t0

000000008000609c <userret>:
    8000609c:	12000073          	sfence.vma
    800060a0:	18051073          	csrw	satp,a0
    800060a4:	12000073          	sfence.vma
    800060a8:	02000537          	lui	a0,0x2000
    800060ac:	357d                	addw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060ae:	0536                	sll	a0,a0,0xd
    800060b0:	02853083          	ld	ra,40(a0)
    800060b4:	03053103          	ld	sp,48(a0)
    800060b8:	03853183          	ld	gp,56(a0)
    800060bc:	04053203          	ld	tp,64(a0)
    800060c0:	04853283          	ld	t0,72(a0)
    800060c4:	05053303          	ld	t1,80(a0)
    800060c8:	05853383          	ld	t2,88(a0)
    800060cc:	7120                	ld	s0,96(a0)
    800060ce:	7524                	ld	s1,104(a0)
    800060d0:	7d2c                	ld	a1,120(a0)
    800060d2:	6150                	ld	a2,128(a0)
    800060d4:	6554                	ld	a3,136(a0)
    800060d6:	6958                	ld	a4,144(a0)
    800060d8:	6d5c                	ld	a5,152(a0)
    800060da:	0a053803          	ld	a6,160(a0)
    800060de:	0a853883          	ld	a7,168(a0)
    800060e2:	0b053903          	ld	s2,176(a0)
    800060e6:	0b853983          	ld	s3,184(a0)
    800060ea:	0c053a03          	ld	s4,192(a0)
    800060ee:	0c853a83          	ld	s5,200(a0)
    800060f2:	0d053b03          	ld	s6,208(a0)
    800060f6:	0d853b83          	ld	s7,216(a0)
    800060fa:	0e053c03          	ld	s8,224(a0)
    800060fe:	0e853c83          	ld	s9,232(a0)
    80006102:	0f053d03          	ld	s10,240(a0)
    80006106:	0f853d83          	ld	s11,248(a0)
    8000610a:	10053e03          	ld	t3,256(a0)
    8000610e:	10853e83          	ld	t4,264(a0)
    80006112:	11053f03          	ld	t5,272(a0)
    80006116:	11853f83          	ld	t6,280(a0)
    8000611a:	7928                	ld	a0,112(a0)
    8000611c:	10200073          	sret
	...
