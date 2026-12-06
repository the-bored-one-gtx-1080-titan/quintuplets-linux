#!/bin/sh
# Patch arch/x86/kernel/vmlinux.lds.S for orphan section handling
# Discard .eh_frame* and .comment* (orphan sections not needed by kallsyms)
perl -i -pe 'if (/^DISCARDS$/) { $_ = "DISCARD/ : { *(.eh_frame*) *(.comment*) }\n" . $_; }' arch/x86/kernel/vmlinux.lds.S
# Place .data.rel* sections inside .data section (kallsyms needs them)
perl -i -pe 'if (/^DATA_DATA$/) { $_ .= "\t\t*(.data.rel*)\n"; }' arch/x86/kernel/vmlinux.lds.S
