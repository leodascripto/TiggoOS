# CAOA Chery Tiggo 5X Pro (Brazil) head unit: hardware inventory

Scope: factory infotainment head unit (and cluster) of the Brazilian CAOA Chery Tiggo 5X Pro, MY2026/2027, from public web sources only. Date: 2026-11-15.

Bottom line: no public source names the supplier, SoC, RAM, storage, OS or kernel of this unit. Press coverage gives screen size, wireless CarPlay/Android Auto and cameras. Everything below the "Screen" row is UNKNOWN until someone reads it from the car itself (Settings > About) or from a certification record.

## 1. Brazilian MY2026/2027 head unit

| Component | Value | Source (URL) | Confidence | Relevance to TiggoOS |
|---|---|---|---|---|
| Head unit supplier / part number | UNKNOWN. No public source found. Chery's known cockpit suppliers on OTHER models: Desay SV (Fulwin A9L), Autolink/车联天下 AL-C1 on SA8155P (China Tiggo 8, Jetour). Not confirmed for Tiggo 5X. | https://www.marklines.com/cn/news/333100 ; https://www.marklines.com/en/news/329318 | LOW (for any Tiggo 5X link) | Supplier sets the BSP, bootloader and update tooling |
| Screen size / resolution | MY2026 Pro and Pro Hybrid Max Drive: 10.25 in horizontal touchscreen, with a separate 7 in digital cluster. MY2026 Sport keeps the older unit. MY2027 (facelift; Brazilian trims Sport and Pro): a 20.5 in "Full HD" panoramic panel combining cluster and multimedia, reported as 2 x 10.25 in. Exact resolution UNKNOWN. | https://autopapo.com.br/noticia/caoa-chery-tiggo-5x-2026/ ; https://www.autoo.com.br/caoa-chery-lanca-linha-2027-do-tiggo-5x-saiba-precos-e-detalhes/ ; https://www.cnnbrasil.com.br/auto/caoa-chery-tiggo-5x-2027-o-que-esperar-do-suv-renovado/ | HIGH for size, LOW for resolution | Sets the UI layout target. One aggregator says 12.3 in; that conflicts with the other sources and was discarded |
| SoC | UNKNOWN. For MY2026 the press only says "processador mais rápido" (new, faster processor). No BR press for MY2027 names a chip. Candidates seen on OTHER Chery models (not confirmed here): Qualcomm SA8155P (Lion 5.0 on Tiggo 7 PLUS/PRO), SemiDrive X9 series (CN OMODA 5 2022, CN Tiggo 7 高能版 1.5T = X9SP) | https://autopapo.com.br/noticia/caoa-chery-tiggo-5x-2026/ ; https://www.marklines.com/en/news/272418 ; https://www.semidrive.com/news/view-NDM3NDU=.html | n/a (BR); LOW (candidates) | Critical. Decides kernel, GPU stack and drivers |
| CPU | UNKNOWN | none | n/a | Critical |
| GPU | UNKNOWN | none | n/a | Critical (graphics stack) |
| RAM | UNKNOWN | none | n/a | Sets the memory budget |
| Storage | UNKNOWN | none | n/a | Partition layout |
| Factory OS | UNKNOWN. CarPlay/Android Auto are phone projection only and say nothing about the unit's own OS. A Chinese counterpart (see section 2) markets "Lion 5.0 AI cockpit"; the underlying OS is not stated | https://www.autohome.com.cn/news/202412/1303013.html | LOW | Critical |
| Kernel version | UNKNOWN | none | n/a | Critical |
| Bootloader / secure boot | UNKNOWN. Assume locked or verified boot until proven otherwise | none | n/a | Blocking. Do not attempt to bypass |
| Display controller / interface (LVDS/MIPI/FPD-Link/GMSL) | UNKNOWN | none | n/a | Needed for any display driver work |
| Touch controller | UNKNOWN | none | n/a | Input driver |
| Audio codec / amp | UNKNOWN for this unit. Speaker count and brand also UNKNOWN for the BR trims | none | n/a | Audio HAL |
| Wi-Fi / BT module | UNKNOWN. Bluetooth is confirmed. Wi-Fi is implied by wireless CarPlay/AA (Pro trims). Module part number UNKNOWN; no ANATEL record found by web search (see section 4) | https://autopapo.com.br/noticia/caoa-chery-tiggo-5x-2026/ | HIGH (that BT/Wi-Fi exist); module UNKNOWN | Connectivity drivers. ANATEL lookup is the best lead |
| Cameras interface | Rear camera with dynamic guidelines (MY2027 Sport); 360 deg HD camera (MY2027 Pro, part of MAXDRIVE 2.0). Physical interface (AHD/CVBS/LVDS/GMSL) UNKNOWN | https://tabelacarros.com/post/caoa-chery-tiggo-5x-2027-precos-versoes-e-novidades ; https://www.cnnbrasil.com.br/auto/caoa-chery-tiggo-5x-2027-o-que-esperar-do-suv-renovado/ | MEDIUM | 360 view is safety-relevant. It may run on a separate ECU |
| Vehicle bus interface | UNKNOWN. Typical designs put an MCU on CAN between the vehicle and the SoC; not confirmed for this unit | none | n/a | Vehicle data access. Read-only only |
| Cluster SoC | MY2026: separate 7 in cluster, ECU UNKNOWN. MY2027: one 20.5 in panel, so a shared cockpit SoC is plausible but UNCONFIRMED | (see Screen row) | LOW | If shared, the cluster is safety-critical. Never touch it |
| Public BSP / GPL source | None found. No GPL/kernel source release by Chery, CAOA or a supplier located | none | MEDIUM (that none was found) | A GPL request can be made once the OS (Linux/Android) is confirmed |
| Firmware update method | UNKNOWN. No public CAOA USB/dealer update package or OTA claim found for Tiggo 5X. OTHER MARKET: Chery Philippines enabled Android Auto on Tiggo 7 Pro through a dealer appointment | https://www.zigwheels.ph/car-news/android-auto-now-available-for-chery-tiggo-7-pro | LOW | Updates appear to be dealer-controlled |
| CarPlay / Android Auto | Wireless on MY2026 Pro / Pro Hybrid Max Drive and on MY2027. Older units (2022-2025 Pro) used a cable | https://autopapo.com.br/noticia/caoa-chery-tiggo-5x-2026/ ; https://autopapo.com.br/noticia/caoa-chery-tiggo-5x-pro-preco-equipamentos-fotos-video/ | HIGH | Projection is a ready-made path that needs no firmware change |

## 2. Other model years / markets (not assumed to apply)

| Model / market | What is known | Source | Confidence |
|---|---|---|---|
| BR Tiggo 5X Pro 2022-2025 | 10.25 in floating screen and 7 in cluster; wired Android Auto/CarPlay; Bluetooth. Hardware UNKNOWN | https://autopapo.com.br/noticia/caoa-chery-tiggo-5x-pro-preco-equipamentos-fotos-video/ | MEDIUM |
| BR Tiggo 5X 2020-2021 | 9 in head unit, Android Auto/CarPlay, Bluetooth | https://mecanicaonline.com.br/2020/02/tiggo-5x-ganha-mais-tecnologia-na-linha-2021/ | MEDIUM |
| CN Chery Tiggo 5x 高能版 (Dec 2024) | 20.5 in "星云环绕屏" (Nebula surround screen; chery.cn config table says 20.7 in); Lion 5.0 AI cockpit; HiCar + CarPlay; 4G, OTA; 540 deg panoramic camera. Chip, RAM and OS not on chery.cn. It is the renamed CN OMODA 5/C5 (different body from the BR Tiggo 5X), so the "design origin of the BR MY2027 panel" link is weaker than assumed (UNCONFIRMED) | https://www.autohome.com.cn/news/202412/1303013.html ; https://www.chery.cn/vehicles/tiggo5xgaoneng/ ; https://en.wikipedia.org/wiki/Omoda_C5 | MEDIUM |
| CN Tiggo 5x 高能版: chip rumour | Autohome forum owner thread asks "MediaTek or Qualcomm?"; says online videos claim Qualcomm 8155 but Chery never states it; no replies or About-screen evidence. Autohome config pages are JS-rendered and could not be read | https://club.m.autohome.com.cn/bbs/thread/0c9bff37ad577ae5/110532392-1.html | LOW |
| CN OMODA 5 (2022 launch) | MarkLines: "OMODA 5 SUV has adopted SemiDrive's X9 series automotive SoC" (variant and Tier 1 not named; paywalled). Export OMODA 5 SHS-H reviews say Qualcomm 8155; UK brochure only says "Snapdragon". Market/year split UNKNOWN | https://www.marklines.com/en/news/272418 ; https://en.actualidadmotor.com/Omoda-5-shs-h-connectivity-screens/ | MEDIUM (X9 in CN 2022), LOW (8155 export) |
| CN Tiggo 7 高能版 (Jun 2025) | 1.5T trims use SemiDrive X9SP cockpit chip, 13.2 in screen (SemiDrive press release). Shows Chery uses X9SP in budget Tiggo cockpits | https://www.semidrive.com/news/view-NDM3NDU=.html | HIGH (for that model) |
| CN Tiggo 7 PLUS 2025 / Tiggo 7 冠军版 | Lion 5.0 with Qualcomm 8155 | https://news.qq.com/rain/a/20241023A02L0I00 ; https://www.163.com/dy/article/JG05H6780527BEOF.html | MEDIUM |
| CN Tiggo 8 / Tiggo 8 PLUS Champion | Autolink AL-C1 cockpit domain controller on Qualcomm SA8155P | https://www.marklines.com/cn/news/333100 | MEDIUM |
| Tiggo 8 PRO (older) | Conflicting reports: Snapdragon 8155 (Bitauto) vs Horizon Journey 3 for HMI (Gasgoo) | https://www.bitauto.com/global/news/100199243435.html ; https://autonews.gasgoo.com/articles/news/chery-autos-tiggo-8-pro-adopts-horizon-robotics-intelligent-solution-70020455 | LOW |
| Unnamed Chery SUV | AutoChips AC8015 cockpit SoC "scheduled" for one Chery SUV (2023); model not named | https://autonews.gasgoo.com/articles/ICV/navinfo-backed-autochips-to-build-auto-chip-lab-with-chery-auto-70021997 | LOW |
| AU Tiggo 4 Pro 2025 | 10.25 in centre screen and 10.25 in cluster; wireless CarPlay/AA; Sony 6-speaker (Ultimate); voice assistant. OS/chip not listed | https://www.carexpert.com.au/chery/tiggo-4-pro/2025/technology | MEDIUM |
| RU Tiggo 4 Pro (restyle) | CarPlay/AA wired only, no native navigation | auto.ru review (search result) | LOW |
| Older Tiggo (pre-2015, unknown year) | Hobby project tmpdo/tiggo_mmcu (GPL-2.0, not a Chery release) lists TDA7342 audio mux, TDA7385 amp, TEF6606T tuner | https://github.com/tmpdo/tiggo_mmcu | LOW |

## 3. Open questions (and non-invasive ways to resolve them)

- **SoC / CPU / GPU / RAM / storage / OS / kernel**: photograph Settings > About (system, software, MCU and kernel version strings) on the actual car. Do not use hidden engineering menus or factory passwords.
- **Supplier and part number**: ask the CAOA Chery dealer for the part number and supplier from the parts catalogue, or ask for photos of the unit label if the unit is ever removed by a professional for unrelated service. Do not open it ourselves.
- **Wi-Fi/BT module**: search ANATEL SCH (sistemas.anatel.gov.br/sch) by applicant "Chery", "CAOA" or a candidate supplier (Desay, Autolink/车联天下, Joyson, Hangsheng, Yuanfeng). The certificate PDFs often include internal photos and the module ID.
- **MY2026 vs MY2027 differences**: check whether the BR MY2027 20.5 in panel is the CN Tiggo 5x 高能版 / Lion 5.0 unit. Compare the About screen and the UI on both.
- **Chip for CN Lion 5.0 entry cockpit**: Chinese config sheets (autohome/dongchedi "车机智能芯片" field) for 瑞虎5x 高能版. Not found in this pass.
- **Update method and OTA**: ask the dealer whether updates are USB or OTA and whether there are campaign bulletins (recalls/TSBs) for the multimedia unit; also check the CAOA Chery owner manual PDF.
- **GPL source**: once Linux/Android is confirmed, send a written GPL source request to CAOA Chery and the supplier. Legal, and needs no access to the car.
- **Display/touch/camera interfaces, CAN path, secure boot**: only answerable from supplier documentation or certification photos. Treat secure boot as enabled; never flash firmware or bypass security.
- **Forums**: no 4pda, XDA, Reddit or Brazilian owner thread with hardware details was found. Recheck 4pda for Tiggo 4/7 Pro "штатная ГУ" and Brazilian owner groups after the About screen strings are known.

## 4. Certification records

| Finding | Source | Confidence | Relevance |
|---|---|---|---|
| No ANATEL certificate for Chery, CAOA, Desay SV, Autolink, Yuanfeng, Hangsheng, Joyson or Foryou automotive modules found through web search. The SCH/Mosaico search is a form-based app that search engines do not index | https://sistemas.anatel.gov.br/mosaico/sch/publicView/listarProdutosHomologados.xhtml | MEDIUM (that web search finds none) | Query it by hand, or use the ANATEL open-data "produtos certificados" CSV (needs approval: download size) |
| ANATEL numbers on Mercado Livre Tiggo 5X listings (157402012620, 193272312523) belong to AFTERMARKET Android units, not the factory head unit | https://produto.mercadolivre.com.br/MLB-2940727951-central-multimidia-chery-tiggo-5x-android-9-_JM | HIGH (aftermarket) | Not relevant; avoid confusion |
| No FCC ID / ISED / CMIIT record found for a Chery/OMODA head unit (Chery does not sell in the US) | web search only | LOW | FCC is unlikely to help |

## 5. Owner observations

| Date | Observation | Source | Confidence | Relevance |
|---|---|---|---|---|
| 2026-11-16 | Settings > "Versão do sistema": Software 02.04.00, Hardware 1.2.0 | Owner photo of head unit screen (model year UNKNOWN, 2026 Pro assumed) | HIGH | Baseline firmware/board revision; track across updates |
| 2026-11-16 | Custom Chery HMI (side dock: voice assistant, media, phone, home); no Android/kernel/SoC info exposed on this screen | Same photo | HIGH | Underlying OS hidden; need other non-invasive leads |
| 2026-11-16 | Head unit settings expose no license/open-source list and no Wi-Fi MAC/BSSID | Owner check on the unit | MEDIUM | Leads 1-2 of the owner checklist are dead ends on this firmware |
| 2026-12-14 | Android Auto head unit identity: headUnitMake "Chery Automobile Co.,Ltd", headUnitModel "Cloudrive22ym", headUnitSoftwareVersion 01.06.00, softwareBuild "multi", AA protocol 1.7, modelYear field 2022 | Phone's own Android Auto state (`dumpsys`, read-only via adb); unit IDs redacted | HIGH | Unit is Chery's in-house "Cloudrive" platform (22ym = 2022 model-year platform, not the car year); no Tier-1 supplier name exposed |
| 2026-12-14 | Display reported to AA: 1920x720 @ 240 dpi; codecs offered 800x480, 1280x720, 1920x1080 @ 60 fps; AA area 1170x720 with 120 px left margin (Chery side dock) | Same | HIGH | Confirms 10.25in 1920x720 panel (prototype profile "10in" is correct); H.264 decode up to 1080p60 |
| 2026-12-14 | AA wireless TLS cert: O=Chery_Automobile_Co_Ltd, L/ST=Anhui Province, C=CN | Same | HIGH | Projection stack certified under Chery itself |
| 2026-12-14 | Wireless AA hotspot on 5 GHz (5745 MHz, ch 149); BSSID is locally administered (random) | Same | HIGH | Wi-Fi 5 GHz capable radio |
| 2026-12-14 | Bluetooth MAC OUI 30:4A:C4 = Barrot Technology Co.,Ltd (Beijing), block registered 2025-06-03; Wi-Fi BSSID uses same OUI with local bit set | Phone bonded-device list + https://maclookup.app/macaddress/304AC4 | MEDIUM | BT (likely BT/Wi-Fi combo) module vendor: Barrot. Points to a cost-optimized Chinese chipset; main SoC still UNKNOWN |

## 6. Cloudrive22ym research (2026-12-14)

Web search (EN/ZH/RU/PT). Result: main SoC still UNKNOWN. No public page found that contains the string "Cloudrive22ym".

| Finding | Source | Confidence | Relevance |
|---|---|---|---|
| Exact string "Cloudrive22ym" / "Cloudrive22" not indexed anywhere (search engines, GitHub AA projects, XDA, 4pda, drive2) | WebSearch, 2026-12-14 (zero hits) | HIGH (absence) | No AA compatibility list or log leaks it; must be identified from the unit itself |
| "Cloudrive" (智云互联) is Chery's own long-running infotainment/connectivity brand (Cloudrive 2.0 with iFlytek voice on Arrizo 5, then Tiggo 3X), later folded into the "Lion/雄狮" stack | https://www.autohome.com.cn/news/202101/1099885.html ; https://www.ifanr.com/1011910 | MEDIUM | Confirms "Cloudrive" is a Chery software/platform name, not a Tier-1 or SoC name; "22ym" reads as 2022 model-year platform |
| Community video lists "CheryLink/Qdrive/Cloudrive" for a Tiggo 2 firmware update (Android 9 mirroring) | https://www.youtube.com/watch?v=Zc2CpiuV_7A (title only; page not fetchable) | LOW | Cloudrive naming spans low-cost Chery export units (other model, not assumed) |
| Omoda 5 adopted SemiDrive X9 series SoC (vendor announcement; variant/market not stated) | https://www.marklines.com/en/news/272418 | MEDIUM | Other model, NOT assumed for 5X Pro |
| Tiggo 7 PLUS PHEV (China, Lion 5.0) uses Qualcomm SA8155 | https://www.autohome.com.cn/news/202208/1259551.html ; https://autonews.gasgoo.com/articles/news/chery-to-put-tiggo-7-plus-tiggo-8-pro-phevs-onto-market-soon-70022466 | MEDIUM | Other model/market, NOT assumed; Lion 5.0 UI differs from Cloudrive branding |
| Philippines: Tiggo 2/5x/8 used "QD Link" (no AA) while Tiggo 7 Pro got AA via dealer software update (2021) | https://carguide.ph/2021/10/android-auto-connectivity-now-standard.html ; https://www.autodeal.com.ph/articles/car-news-philippines/chery-tiggo-7-pro-now-available-android-auto-connectivity | MEDIUM | Export units share a software-updatable platform; no SoC named |
| CAOA Chery says Tiggo 5X 2026 Pro got a NEW multimedia unit with a "more powerful processor" (chip not named) | https://autopapo.com.br/noticia/caoa-chery-tiggo-5x-2026/ | MEDIUM | Our unit is that 2026 unit; the Barrot OUI block (registered 2025-06-03, sec. 5) fits a 2025+ hardware revision |
| Barrot = BT/Wi-Fi stack + module vendor for automotive; partner of Qualcomm, NXP, MTK; turnkey cockpit kit runs on Snapdragon 8155/8255/8295/8397 with QCA6688/6698/6787/6797, Infineon CYW88570/89570, NXP AW690/692/693, MediaTek 7925/7927 modules | https://www.embedded-world.de/en/exhibitors/barrot-technology-coltd-2460770/digital-cockpit-wireless-turnkey-solution-2445179 ; https://dev007.embeddedcomputing.com/application/industrial/industrial-iot/the-road-to-embedded-world-barrot-expands-bluetooth-connectivity-with-automotive-iot-and-industrial-breakthroughs | MEDIUM | Barrot OUI identifies the radio/module vendor only; it does NOT pin the SoC |
| Barrot stack claims integration with SoCs from Qualcomm, MTK, Telechips, Allwinner, Rockchip, SiEngine, SemiDrive, Autochips, ARK and others | Same embeddedcomputing.com article | MEDIUM | All three earlier leads (SA8155P, SemiDrive X9, AutoChips AC8015) remain compatible with a Barrot radio; no discrimination possible from OUI |
| No teardown, firmware package name, or Anatel record naming the 5X Pro head unit SoC found | Searches incl. Anatel/caoachery.com.br | HIGH (absence) | |

Interpretation (not evidence): 1920x720 panel + H.264 1080p60 + 5 GHz wireless AA fits any of the three candidates; a cost-optimized 2026 refresh with a Barrot module makes AC8015/SemiDrive X9-class more plausible than SA8155P, but this is UNVERIFIED.

Best next lead: Anatel SCH certificate search for the head unit's radio module (holder CAOA/Chery, or Barrot), whose test report/photos usually show the board; or read the unit label/part number behind the dash during any service visit. Non-invasive alternative: Bluetooth/Wi-Fi device-info strings or the AA "vehicle" fields beyond what is already logged.
