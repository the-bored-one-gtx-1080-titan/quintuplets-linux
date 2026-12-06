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
# Disable 32-bit VDSO — VDSO32 code references pt_regs members (ds, es,
# fs, gs) that don't exist in x86_64's struct pt_regs, causing build
# failures in arch/x86/entry/vdso/vdso32/. IA32 emulation stays on since
# core kernel code (signal.c, etc.) references ia32_setup_* functions.
# VDSO fully disabled because CONFIG_IA32_EMULATION=y forces VDSO32 on
# via Kconfig dependencies even with CONFIG_VDSO32=n.
CONFIG_IA32_EMULATION=y
CONFIG_VDSO32=n
CONFIG_VDSO=n
# Disable stack protector on x86_64 — the VDSO links with -nostdlib so
# __stack_chk_fail (emitted by -fstack-protector-strong) has no provider,
# causing the vdso64.so link to fail. Also passed via KBUILD_CFLAGS in recipe.yml.
CONFIG_CC_STACKPROTECTOR_NONE=y
CONFIG_CC_STACKPROTECTOR_STRONG=n

# Disable i915 DRM driver — intel_wakeref.h header is not generated in minimal
# build, causing fatal error in drivers/gpu/drm/i915/i915_driver.c with GCC 14.
CONFIG_DRM_I915=n
CONFIG_DRM=n

# Disable wireless subsystem — GCC 14's -Wbad-bitfield-mask triggers __bad_mask
# attribute error in net/wireless/util.c (ieee80211_get_vht_max_nss).
CONFIG_WIRELESS=n
CONFIG_CFG80211=n
CONFIG_MAC80211=n

# Enable EFI — x86_64 setup code references efi, efi_init, efi_mem_type,
# efi_memblock_x86_reserve_range unconditionally, so CONFIG_EFI=n causes
# undefined references at link time. EFI_STUB must be y because
# CONFIG_EFI_MIXED=y in x86_64_defconfig depends on it, and EFI_MIXED builds
# efi_thunk_64.o which defines __efi64_thunk, __efi64_thunk_ret_tramp,
# efi_mixed_mode_stack_pa.
CONFIG_EFI=y
CONFIG_EFI_STUB=y

# Enable subsystems whose symbols are referenced by always-compiled core
# kernel code but left at default (n), causing undefined references at the
# vmlinux link.
CONFIG_MICROCODE=y
CONFIG_BLK_CRYPTO=y
CONFIG_DM_ZONED=y
CONFIG_DAX=y
CONFIG_MEMCG=y
CONFIG_BPF=y
CONFIG_CRC32C=y
CONFIG_TRANSPARENT_HUGEPAGE=y
CONFIG_ZONE_DEVICE=y
CONFIG_DMA_COHERENT_POOL=y
CONFIG_BOUNCE=y
CONFIG_MEMORY_FAILURE=y

# Explicitly disable CFI — requires Clang (CONFIG_CFI_CLANG), we build with
# GCC. alternative.c unconditionally references __cfi_sites/__cfi_sites_end
# which are only defined as linker symbols under CONFIG_FINEIBT.
CONFIG_FINEIBT=n

# Explicitly disable X32 ABI — signal.c unconditionally calls x32_setup_rt_frame
# which is only compiled under CONFIG_X86_X32_ABI.
CONFIG_X86_X32_ABI=n

# Disable Hyper-V guest support — mshyperv.c references isolation_type_snp/
# isolation_type_tdx static keys that are only defined when CONFIG_STATIC_KEYS
# is properly set up, and we don't need Hyper-V for a minimal kernel.
CONFIG_HYPERVISOR_GUEST=n
CONFIG_HYPERV=n