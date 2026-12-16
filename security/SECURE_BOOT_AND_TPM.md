# Secure Boot, TPM 2.0, and Firmware Integrity

## 1. UEFI Secure Boot

- **Baseline Policy:** Keep UEFI Secure Boot **enabled** in normal operation across Ubuntu 24.04 LTS, NVIDIA DGX Spark, and NVIDIA DGX Station GB300.
- **Canonical Signed Drivers:** On DGX Spark Founders Edition, NVIDIA ships Canonical-signed R580 kernel modules (`580.178.04`) compatible with Secure Boot.
- **Recovery Caveat (DGX Spark):** Per NVIDIA's official *System Recovery* documentation, if a DGX Spark fails to boot a recovery USB under Boot Override, an operator may temporarily set `Security -> Secure Boot -> Disabled` during factory recovery; NVIDIA documents that Secure Boot is **automatically re-enabled** after recovery completes. Always verify Secure Boot status after any maintenance event.

## 2. Trusted Platform Module (TPM 2.0)

- **DGX Spark Founders Edition:** Ships with integrated TPM firmware (verified version `7.516.1` in Dec 2026 release notes).
- **DGX Station GB300:** Supports UEFI Secure Boot and TPM 2.0 attestation (ON by default) alongside BMC-backed firmware signing.
- **Ubuntu 24.04 Experimental TPM FDE Note:** Canonical's Ubuntu 24.04 release notes explicitly warn that Ubuntu Desktop's experimental TPM-backed full-disk encryption (FDE) does **not** currently support external kernel modules such as NVIDIA GPU drivers. Do not enable experimental Ubuntu Desktop TPM-FDE on NVIDIA GPU workstations without explicit upstream support verification.

## 3. Firmware Integrity & Delivery Mechanisms

| Platform | Firmware Delivery Mechanism | Signing / Verification |
| --- | --- | --- |
| **DGX Spark Founders Edition** | `fwupd` / LVFS (`fwupdmgr`) + `nvidia-spark-mlnx-firmware-manager` | JCat signatures (`.jcat`) on LVFS metadata; `OnlyTrusted=true` by default |
| **DGX Station GB300** | BMC Redfish `UpdateService` + UEFI capsule updates | OEM-signed production keys and BMC attestation |
| **Enterprise DGX Servers** | NVIDIA Firmware Update Container (requires Docker CE) | Signed NVIDIA firmware containers |
| **Generic Ubuntu 24.04** | `fwupd` / LVFS + `linux-firmware` APT package | LVFS JCat + APT GPG signatures |

> **Baseline Safety Rule:** No script or CI workflow in `DAYSTROM-OS-Baseline` automatically runs `fwupdmgr update`, flashes UEFI/EC/TPM/NIC firmware, or executes NVMe PSID reverts.

## 4. Self-Encrypting Drives (SED)

- DGX Spark ships with an M.2 NVMe SSD supporting TCG Storage self-encryption.
- Resetting a forgotten TCG password requires the physical 32-character PSID printed on the SSD Data Matrix label and `sedutil-cli --yesIreallywanttoERASEALLmydatausingthePSID` from an ARM64 Ubuntu live USB, which **permanently erases all data**. Document and store drive credentials securely prior to enabling SED.
