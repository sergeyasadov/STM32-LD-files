/*
 * GNU ld script for STM32F030F4P6 / STM32F030F4P6TR.
 * Main Flash boot, no application bootloader offset.
 * Compatible with STM32Cube GCC startup_stm32f030x6.s.
 * CMSIS device define: STM32F030x6 (also covers STM32F030x4).
 *
 * Flash: 16 KiB, 0x08000000 .. 0x08003FFF
 * RAM:    4 KiB, 0x20000000 .. 0x20000FFF
 */

OUTPUT_FORMAT("elf32-littlearm")
OUTPUT_ARCH(arm)
ENTRY(Reset_Handler)

MEMORY
{
  FLASH (rx)  : ORIGIN = 0x08000000, LENGTH = 16K
  RAM   (xrw) : ORIGIN = 0x20000000, LENGTH = 4K
}

/* Stack grows downward from the end of RAM; keep 8-byte alignment. */
_estack = ORIGIN(RAM) + LENGTH(RAM);

/* Adjust to the application. These are link-time minimum reservations,
 * not a runtime heap/stack overflow guard. Heap can be 0 if unused. */
_Min_Heap_Size  = 0x200; /* 512 bytes */
_Min_Stack_Size = 0x400; /* 1024 bytes */

__StackTop   = _estack;
__StackLimit = _estack - _Min_Stack_Size;

SECTIONS
{
  /* Reset vector must be at the beginning of main Flash. */
  .isr_vector :
  {
    . = ALIGN(4);
    KEEP(*(.isr_vector))
    . = ALIGN(4);
  } > FLASH

  .text :
  {
    . = ALIGN(4);
    *(.text .text.*)
    *(.glue_7 .glue_7t)
    *(.vfp11_veneer)
    KEEP(*(.init))
    KEEP(*(.fini))
    . = ALIGN(4);
    _etext = .;
  } > FLASH

  .rodata :
  {
    . = ALIGN(4);
    *(.rodata .rodata.*)
    . = ALIGN(4);
  } > FLASH

  .ARM.extab :
  {
    . = ALIGN(4);
    *(.ARM.extab* .gnu.linkonce.armextab.*)
  } > FLASH

  .ARM.exidx :
  {
    . = ALIGN(4);
    __exidx_start = .;
    *(.ARM.exidx*)
    __exidx_end = .;
  } > FLASH

  .preinit_array :
  {
    . = ALIGN(4);
    PROVIDE_HIDDEN(__preinit_array_start = .);
    KEEP(*(.preinit_array*))
    PROVIDE_HIDDEN(__preinit_array_end = .);
  } > FLASH

  .init_array :
  {
    . = ALIGN(4);
    PROVIDE_HIDDEN(__init_array_start = .);
    KEEP(*(SORT_BY_INIT_PRIORITY(.init_array.*)))
    KEEP(*(.init_array))
    PROVIDE_HIDDEN(__init_array_end = .);
  } > FLASH

  .fini_array :
  {
    . = ALIGN(4);
    PROVIDE_HIDDEN(__fini_array_start = .);
    KEEP(*(SORT_BY_INIT_PRIORITY(.fini_array.*)))
    KEEP(*(.fini_array))
    PROVIDE_HIDDEN(__fini_array_end = .);
  } > FLASH

  .data :
  {
    . = ALIGN(4);
    _sdata = .;
    *(.data .data.*)
    *(.RamFunc .RamFunc.*)
    . = ALIGN(4);
    _edata = .;
  } > RAM AT > FLASH

  _sidata = LOADADDR(.data);

  .bss (NOLOAD) :
  {
    . = ALIGN(4);
    _sbss = .;
    __bss_start__ = .;
    *(.bss .bss.*)
    *(COMMON)
    . = ALIGN(4);
    _ebss = .;
    __bss_end__ = .;
  } > RAM

  .noinit (NOLOAD) :
  {
    . = ALIGN(4);
    *(.noinit .noinit.*)
    . = ALIGN(4);
  } > RAM

  ._user_heap_stack (NOLOAD) :
  {
    . = ALIGN(8);
    PROVIDE(end = .);
    PROVIDE(_end = .);
    __HeapBase = .;
    . = . + _Min_Heap_Size;
    . = . + _Min_Stack_Size;
    . = ALIGN(8);
  } > RAM

  __HeapLimit = __StackLimit;

  ASSERT(__HeapBase + _Min_Heap_Size <= __StackLimit,
         "RAM overflow: data/BSS/noinit + minimum heap + stack exceed 4 KiB")
  ASSERT(ADDR(.isr_vector) == ORIGIN(FLASH),
         "Vector table must start at 0x08000000")

  .ARM.attributes 0 :
  {
    *(.ARM.attributes)
  }

  /DISCARD/ :
  {
    *(.note.GNU-stack)
  }
}
