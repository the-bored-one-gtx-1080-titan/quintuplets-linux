#!/bin/sh
# Patch arch/x86/kernel/vmlinux.lds.S for orphan section handling
# Discard .eh_frame* and .comment* (orphan sections not needed by kallsyms)
perl -i -pe 'if (/^\s*DISCARDS\s*$/) { $_ = "\tDISCARD/ : { *(.eh_frame*) *(.comment*) }\n" . $_; }' arch/x86/kernel/vmlinux.lds.S
# Place .data.rel* sections inside .data section (kallsyms needs them)
perl -i -pe 'if (/^\s*DATA_DATA\s*$/) { $_ .= "\t\t*(.data.rel*)\n"; }' arch/x86/kernel/vmlinux.lds.S
