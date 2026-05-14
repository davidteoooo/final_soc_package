ENTRY(_start)

SECTIONS
{
    . = 0x00000000;

    .text :
    {
        *(.text.startup)
        *(.text*)
        *(.rodata*)
    }

    . = ALIGN(4);
    .data :
    {
        *(.data*)
    }

    .bss :
    {
        *(.bss*)
        *(COMMON)
    }
}
