# Platform comparison: candidate SoCs x OS platforms

Date: 2026-11-15. Status: PRELIMINARY. The Tiggo 5X Pro head unit SoC is UNKNOWN (see [hardware-inventory.md](../vehicle-hardware/hardware-inventory.md)). Nothing here is a decision; the final choice waits for SoC confirmation from the car's Settings > About screen, a GPL request or a certification record.

Format: Finding | Source | Confidence. "Not verified" means this pass found no primary source either way.

## 1. Candidate SoCs (evidence of use in Chery or other Chinese cars)

Likelihood = chance this SoC is in the BR Tiggo 5X Pro MY2026/27. All likelihood ratings are inference from other Chery models, never direct evidence, so their confidence is LOW.

| SoC | Evidence of automotive use | Source | Conf. (evidence) | Likelihood for Tiggo 5X |
|---|---|---|---|---|
| Qualcomm SA8155P (Gen 3 cockpit, Adreno 640) | Chery Arrizo 8 1.6T (2024) cockpit uses Snapdragon 8155; CN Tiggo 8 / 8 PLUS (Autolink AL-C1); 2025 Tiggo 8 Pro | https://autocango.com/news-detail/chery-2024-arrizo-8-sedan-launch ; https://www.marklines.com/cn/news/333100 ; https://www.bitauto.com/global/news/100199243435.html | HIGH (Chery uses it) | MEDIUM-LOW: used on higher trims/models; cost may be high for an entry SUV |
| Qualcomm SA8255P (Gen 4 cockpit) | 2026 CN Tiggo 8 Plus reported with an "8255" cockpit chip (same article also mentions 8155) | https://carnewschina.com/2026/06/03/chery-brings-highway-noa-to-tiggo-8-plus-champion-family-starts-from-13700-usd/ | MEDIUM | LOW: flagship-class part |
| SemiDrive X9 series (PowerVR Series9XM GPU) | Chery OMODA 5 adopted X9; Chery listed among X9 mass-production OEMs; X9+QNX cluster deployed by Chery | https://www.marklines.com/en/news/272418 ; https://autonews.gasgoo.com/articles/news/semidrive-blackberry-qnxs-collaborative-product-deployed-by-saic-motor-chery-auto-70021905 ; https://www.embedded-computing.com/news/imagination-s-gpu-selected-by-semidrive-for-automotive-chip | HIGH (Chery uses it) | MEDIUM-LOW: OMODA 5 is a similar-segment Chery SUV |
| AutoChips AC8015 (4x A53 + 2x R5F, Mali-T820 MP2) / AC8025 (A76+A55) | Joint chip lab with Chery; AC8015 "scheduled" for an unnamed Chery SUV (2022); AC8025 in an unnamed domestic-brand car | https://autonews.gasgoo.com/articles/icv/navinfo-backed-autochips-to-build-auto-chip-lab-with-chery-auto-70021997 ; https://news.sina.com.cn/sx/2022-12-27/detail-imxycmna3710410.shtml ; https://www.ithome.com/0/782/201.htm | MEDIUM | MEDIUM-LOW: entry-level part, fits the Tiggo 5X price point |
| Horizon Journey 3 | Tiggo 8 PRO HMI functions (conflicts with 8155 report). An AI accelerator, not a general cockpit SoC | https://autonews.gasgoo.com/articles/news/chery-autos-tiggo-8-pro-adopts-horizon-robotics-intelligent-solution-70020455 | LOW | Not a main SoC candidate |
| Rockchip RK3588M / RK3568M | RK3588M+QNX cockpit deployed by "several domestic automakers" (unnamed); OEM list (BYD, GAC...) only from a vendor-style blog | https://autonews.gasgoo.com/articles/news/rockchip-blackberry-qnx-team-up-to-build-advanced-digital-cockpit-platform-70035306 ; https://autonews.gasgoo.com/icv/70021913.html | MEDIUM (Chinese use), none for Chery | LOW |
| NXP i.MX 8QuadMax | Dongfeng Venucia T90 / 3.0 PLUS eCockpit; Changan infotainment agreement | https://www.eejournal.com/industry_news/nxp-dongfeng-venucia-and-hangsheng-electronics-collaboration-achieves-milestone-first-global-mass-production-of-smart-ecockpits/ ; https://www.eenewseurope.com/en/nxp-changan-join-forces-for-infotainment-car-electronics-developments/ | HIGH (Chinese use), none for Chery | LOW |
| MediaTek MT8666 | Only a PATEO platform listing in a market report; no Chery link | https://cn.gii.tw/report/rinc1744401-automotive-intelligent-cockpit-soc-research-report.html | LOW | LOW |

Excluded (no evidence found of use in Chery or other Chinese OEM cars in this pass): Allwinner T7/T507 (automotive-grade, sold as IVI modules, no OEM link: https://www.cnx-software.com/2022/07/01/aec-q100-qualified-module-features-allwinner-t507-h-processor-for-automotive-applications ), Renesas R-Car E3/M3/H3 (kept below only as AGL reference hardware), Samsung Exynos Auto, MediaTek MT2712/MT8675, SA6155P (no Chery source found). Confidence that these are absent: LOW (absence of evidence).

## 2. SoC x platform matrix

| SoC | AGL | Yocto / vendor BSP | Android Automotive OS | Ubuntu Core | Mainline kernel | GPU driver |
|---|---|---|---|---|---|---|
| SA8155P | Not an AGL supported target (list: QEMU, R-Car Gen3, RPi 4/5, agl-refhw) [A] HIGH | Qualcomm Linux meta-qcom targets QCS6490, QCS9100/SA8775P, QCS8300, QCS615; SA8155P not listed [B] MEDIUM | Gen 3 platform backed by Google for AAOS; Lantronix dev kit ships Android 10/11, last-time-buy [C] MEDIUM | No (official images: x86, RPi) [D] HIGH | `sa8155p-adp.dts` board in mainline since 2021 (SM8150-based) [E] HIGH | Adreno 640: open (freedreno GL/GLES, turnip Vulkan, a6xx) [F] HIGH |
| SA8255P | Not supported [A] HIGH | Not verified (relation to SA8775P/QCS9100 layer UNKNOWN) | Qualcomm/Google AAOS reference work targets newer Digital Chassis [C] MEDIUM | No [D] HIGH | `sa8255p-ride` DT series v5 posted to LKML 2026-03; merge status not verified [G] MEDIUM | Not verified |
| SemiDrive X9 | Not supported [A] HIGH | Vendor source packages (Linux kernel, Android, Yocto, LK, FreeRTOS) via support portal, not public [H] MEDIUM | X9 cockpit platform pre-certified for AAOS xTS [I] MEDIUM | No [D] | No upstream support found [LOW] | PowerVR Series9XM: blob only; upstream `powervr` DRM supports only AXE-1-16M, BXM-4-64, BXS-4-64 [J] HIGH |
| AutoChips AC8015 | Not supported [A] HIGH | No public BSP found; vendor runs Android + Linux/FreeRTOS under a hypervisor [K] MEDIUM | Android supported by vendor (version not verified) [K] MEDIUM | No [D] | No upstream support found [LOW] | Mali-T820: panfrost supports it (GLES 3.1, no Vulkan) [L] HIGH; kernel/display side is the blocker |
| RK3588M | Not supported [A] | Not verified in this pass | Not verified | No [D] | Not verified in this pass | Mali-G610: panfrost GLES 3.1 / Vulkan 1.4 [L] HIGH |
| i.MX 8QM | Not in current AGL list [A]; AGL had an i.MX8MQ etnaviv template [M] MEDIUM | meta-freescale (OE layer index) MEDIUM | NXP Android BSP exists, not verified here | No [D] | Not verified in this pass | Vivante GC7000: etnaviv, GLES3 "really close" per Igalia talk [N] MEDIUM |
| R-Car H3/M3 (reference only) | AGL reference board (h3ulcb) [A][O] HIGH | meta-renesas-rcar-gen3 public [P] HIGH | Not verified | No [D] | Not verified in this pass | PowerVR: closed-license `gles-user-module`, download via MyRenesas [P] HIGH |

Sources: [A] https://docs.automotivelinux.org/en/trout/02_Hardware_Support/01_Supported_Hardware_Overview/ and https://ci-automotivegradelinux.readthedocs.io/latest/02_Hardware_Support/01_Supported_Hardware_Overview/ ; [B] https://docs.qualcomm.com/bundle/publicresource/80-80022-300/topics/build_critical_release_tags.md and https://dragonwingdocs.qualcomm.com/Key-Documents/Yocto-Guide/meta-qcom ; [C] https://www.qualcomm.com/news/releases/2021/01/third-generation-snapdragon-automotive-cockpit-platforms-power-premium-tier , https://lantronix.com/products/sa8155p-automotive-development-platform , https://www.edge-ai-vision.com/2024/10/qualcomm-announces-multi-year-strategic-collaboration-with-google-to-deliver-generative-ai-digital-cockpit-solutions/ ; [D] https://ubuntu.com/core/docs/supported-platforms ; [E] https://lore.kernel.org/lkml/20210617054548.353293-1-bhupesh.sharma@linaro.org/ ; [F] https://docs.mesa3d.org/drivers/freedreno.html , https://www.phoronix.com/news/Adreno-405-640-650-Linux-5.8 ; [G] https://lkml.iu.edu/hypermail/linux/kernel/2603.0/07940.html ; [H] https://www.semidrive.com/en/product/X9SP ; [I] https://www.automotiveinteriorsworld.com/news/connectivity/semidrives-new-x9-infotainment-platform-is-being-pre-certified-for-android-automotive-os-xts-compliance.html ; [J] https://docs.kernel.org/gpu/imagination/index.html ; [K] https://news.sina.com.cn/sx/2022-12-27/detail-imxycmna3710410.shtml ; [L] https://docs.mesa3d.org/drivers/panfrost.html ; [M] https://jira.automotivelinux.org/browse/SPEC-3520 ; [N] https://indico.freedesktop.org/event/10/contributions/415/attachments/274/362/adapting_etnaviv_to_contemporary_vivante_hardware.pdf ; [O] https://www.renesas.com/en/about/press-room/renesas-r-car-starter-kit-adopted-standard-reference-platform-automotive-grade-linux-accelerate-ivi ; [P] https://git.automotivelinux.org/AGL/meta-renesas-rcar-gen3/tree/meta-rcar-gen3/README.proprietary.md

Key takeaway (MEDIUM): of the Chery-linked SoCs, only SA8155P has a mainline board DT plus an open GPU driver. SemiDrive X9 is blob-and-portal only. AC8015 has an open GPU driver but no public kernel/BSP.

## 3. Platform evaluation

| Criterion | AGL (Yocto-based) | Custom Yocto + vendor BSP | Android Automotive OS | Ubuntu Core |
|---|---|---|---|---|
| Hardware compatibility | Official targets are QEMU, R-Car Gen3, RPi 4/5, agl-refhw [A] HIGH. Any other SoC needs a BSP layer added by us | Whatever the vendor BSP supports; best fit for a Chinese SoC with a vendor Yocto drop [H] MEDIUM | Needs vendor Android BSP + HALs (Vehicle HAL, audio, display); SemiDrive X9 and Qualcomm Gen 3 have them [C][I] MEDIUM | Official images only x86 and Raspberry Pi; other ARM boards need custom gadget + kernel snaps [D] HIGH |
| BSP availability | Rides on the SoC's Yocto layer | Vendor layer usually under NDA (SemiDrive portal, MyRenesas) [H][P] MEDIUM | Vendor Android BSP under NDA; AOSP itself public | Needs a kernel snap we build |
| Driver support | Same as Yocto; open GPU stacks (freedreno, panfrost, etnaviv) or vendor blobs | Same | Vendor blobs are normal and expected | Same kernel problem as Yocto, plus snap confinement |
| Dev complexity | MEDIUM: ready IVI demo images (`agl-ivi-demo-qt`, `-flutter`, `-html5`) [A] MEDIUM | HIGH: we own the whole integration | HIGH: AOSP build is very large (heavy for this host); HAL work per SoC | MEDIUM on supported boards, HIGH elsewhere |
| Infotainment features | Media, BT phone (BlueZ/oFono), navigation, HVAC demo apps in AGL demos (MEDIUM, from AGL docs) | Must assemble ourselves (GStreamer, PipeWire, BlueZ) | Full car stack (CarService, media, telephony, Car App Library) HIGH | None automotive-specific |
| CarPlay / Android Auto | Both need licensing for a product: CarPlay through Apple MFi (specs under NDA, auth chip) [Q] HIGH; Android Auto head units are certified via Google 3PL labs [R] MEDIUM. Open alternative for research: OpenAuto + aasdk (GPL-3.0, AA receiver emulator, reverse-engineered) [S] MEDIUM. No open CarPlay receiver found (LOW) | same | Same licensing; AAOS does not include projection receivers by default (not verified) | same |
| Update strategy | Yocto tooling: RAUC, SWUpdate or Mender, all with A/B (dual-copy) rootfs [T] HIGH | same | `update_engine` A/B (SDV uses non-virtual A/B), Virtual A/B on Android 11+ [U] HIGH | Transactional snap refresh with rollback [D] MEDIUM |

Sources: [Q] https://mfi.apple.com/faqs , https://developer.apple.com/forums/thread/765300 ; [R] https://www.automotiveworld.com/news/google-lets-p3-certify-android-auto-projection-systems/ , https://www.just-auto.com/news/harman-poland-approved-as-3pl-for-android-auto-projection-aap-certification/ ; [S] https://github.com/opencardev/aasdk , https://github.com/openDsh/openauto ; [T] https://rauc.io/ , https://sbabic.github.io/swupdate/ , https://mender.io/ ; [U] https://source.android.com/docs/automotive/sdv/workstreams/core/system-updates , https://source.android.com/docs/core/ota/ab

Note: CarPlay/AA on the real car already work through the factory unit (hardware-inventory, HIGH). Rebuilding them in TiggoOS is only possible for research with OpenAuto (AA only); a shipped product would need Apple/Google licensing.

## 4. Preliminary conclusion (decision waits for SoC confirmation)

| SoC scenario | Preferred platform | Why | Confidence |
|---|---|---|---|
| SA8155P | Yocto/AGL on mainline kernel (sa8155p-adp as starting DT) + freedreno | Only Chery candidate with mainline DT and open GPU [E][F]. Bootloader/secure boot still blocks any real-car use | MEDIUM |
| SA8255P | Same direction, if the LKML series lands; else vendor BSP | Upstream work in progress [G] | LOW |
| SemiDrive X9 | AAOS or vendor Yocto, only with vendor BSP | GPU is blob-only; no public kernel [H][J] | MEDIUM |
| AutoChips AC8015/8025 | Vendor BSP (Android or Linux); open stack not practical | No public kernel/BSP; panfrost alone is not enough [K][L] | LOW |
| RK3588M / i.MX8QM (unlikely for Chery) | Yocto/AGL with open GPU drivers | Good open stacks [L][N] | MEDIUM |

Across all scenarios (HIGH, from the inventory): factory secure boot is assumed locked and must not be bypassed, so running TiggoOS on the car's own unit is likely impossible without vendor cooperation. The realistic product path is a separate, legally installed board or a research-only prototype.

Phase-2 host prototype recommendation (MEDIUM): build the platform-neutral parts on the host first.
- Yocto (current LTS) or AGL on `qemux86-64` / `qemuarm64` with KVM, Wayland compositor, Qt or Flutter HMI, PipeWire, GStreamer, BlueZ. These carry over to any Linux SoC above.
- RAUC A/B update flow tested in QEMU.
- Keep vehicle data behind a read-only abstraction (mock CAN / VSS signals), no car connection.
- Optional parallel track: AAOS emulator image for UX comparison (no full AOSP build on this host).
- Respect host limits (build storage, schedule, thread caps) documented in the untracked CLAUDE.local.md.

Next step to unblock: read Settings > About on the car (SoC/kernel/OS strings), then revisit this table and write an ADR in `decisions/`.
