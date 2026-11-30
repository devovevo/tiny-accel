ENTRY(_start)

MEMORY
{
  RAM (rwx) : ORIGIN = 0x00000000, LENGTH = 64K
}

SECTIONS
{
  .text.boot 0x00000000 :
  {
    KEEP(*(.text.boot))
  } > RAM

  .text :
  {
    *(.text .text.*)
    *(.rodata .rodata.*)
  } > RAM

  .data :
  {
    *(.data .data.*)
  } > RAM

  .bss (NOLOAD) :
  {
    __bss_start = .;
    *(.bss .bss.*)
    *(COMMON)
    __bss_end = .;
  } > RAM

  _stack_top = ORIGIN(RAM) + LENGTH(RAM);
}
