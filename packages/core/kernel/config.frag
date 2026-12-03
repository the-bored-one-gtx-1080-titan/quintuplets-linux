CONFIG_MODULES=y
CONFIG_MODULE_UNLOAD=y
CONFIG_MODVERSIONS=y
CONFIG_KALLSYMS=y
CONFIG_PRINTK=y
CONFIG_BLK_DEV_INITRD=y
CONFIG_RD_GZIP=y
CONFIG_RD_ZSTD=y
CONFIG_CC_OPTIMIZE_FOR_SIZE=y
CONFIG_STRIP_ASM_SYMS=y
CONFIG_DEBUG_INFO=n
CONFIG_DEBUG_INFO_DWARF4=n
CONFIG_DEBUG_INFO_BTF=n
# Disable 32-bit emulation on x86_64 — VDSO32 code references pt_regs
# members (ds, es, fs, gs) that don't exist in x86_64's struct pt_regs,
# causing build failures in arch/x86/entry/vdso/vdso32/.
CONFIG_IA32_EMULATION=n
CONFIG_VDSO32=n
# Disable stack protector on x86_64 — the VDSO links with -nostdlib so
# __stack_chk_fail (emitted by -fstack-protector-strong) has no provider,
# causing the vdso64.so link to fail. Also passed via KBUILD_CFLAGS in recipe.yml.
CONFIG_CC_STACKPROTECTOR_NONE=y
CONFIG_CC_STACKPROTECTOR_STRONG=n