# Patched FEX for kernels older than 4.11 (Pixel 2)

Untested on a device. Why: on your Pixel 2 (Linux 4.4.302) FEX crashes at startup with "Illegal instruction",
even on `ldconfig`. FEX reads `MIDR_EL1` and the `ID_AA64*` registers directly; kernels before 4.11 do not allow
that from userspace (no `HWCAP_CPUID`; your `/proc/cpuinfo` features lack `cpuid`).

## What the patch does
`fex-fix/0090-old-kernels-no-id-register-reads.patch` changes `Source/Common/HostFeatures.cpp`:
- if the kernel lacks `HWCAP_CPUID`, the feature registers are built from `AT_HWCAP/AT_HWCAP2` (for your CPU:
  AES, PMULL, SHA1, SHA2, CRC32, FP, AdvSIMD; no LSE) and `DCZID_EL0` (always readable);
- `MIDR_EL1` is taken from sysfs if the kernel has it, else 0 (no errata workarounds);
- kernels that allow the reads behave exactly as before.

Checked: applies on FEX-2612 after DroidDeck's 29 patches; compiles for aarch64 (clang syntax check, no new
diagnostics); FEX's own register readers give the right features for the Pixel 2's HWCAP bits.
Not checked: a full FEX build, or running it on a phone.

## Build
1. Upload `.github/workflows/build-fex.yml` and the `fex-fix/` folder to your GitHub repo (public).
2. Actions -> "Build patched FEX" -> Run workflow (about 1 to 2 hours). Errors show as annotations on the run page.
3. Download the `fex-patched` artifact: `fex.tzst`, `fex.tar`, `fex.tzst.sha256`.

## Use it
DroidDeck only installs FEX builds listed in its own catalog (the URL must be in Droid-Deck/DroidDeck-Components),
so the app cannot load this one by itself.
- **Rooted phone:** `install-fex-root.sh` (see its header). Untested.
- **Not rooted:** send the patch to the DroidDeck developers; they can include it in the next FEX release.
  Suggested text is in the chat.
