# Simply world software development master plan

**Planning baseline · December 23, 2026 KST**

The catalog has 101 software kinds, 77 Library of Congress subject nodes and 110 named software records. The baseline records 55 kinds with functional source or higher evidence, including 12 with a scoped test. The revised plan adds 62 specialized delivery work packages. 31 have an explicit new acceptance event and a not-started workflow status. The additional rows are delivery work packages and may overlap existing kinds. [Merged catalog](https://github.com/ormastes/simply/pull/31) · [Implementation map](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md)

Use this document with the final [Engineering and Physical Emulation](engineering_factory_and_physical_emulation_plan.md), [Medical Development](medical_application_development_plan.md), and [Shared Infrastructure](shared_infrastructure_api_and_repository_plan.md) plans. The Simply repository update keeps this scope in a machine-readable delivery tracker and links it from the implementation map.

## How to read progress

| Quality grade | Evidence |
|---:|---|
| E0 | Implementation unconfirmed for the named workflow. |
| E1 | Roadmap, scaffold or supporting foundation. |
| E2 | Functional source or documented component. |
| E3 | A scoped test passed, with the workload or platform limited to the receipt. |
| E4 | Clean installed workflow proved on a declared target. |
| E5 | Required product workflows, recovery and performance qualified for the stated support matrix. |

Work state is independent. `not_started` marks a new scoped work package where the requested workflow has no established implementation in this review. `unassessed` is used for a catalog kind where this audit could not confirm a status. `planned` records a roadmap or foundation. `in_progress` and `evidence_pending` record source work or pending promotion checks. The earlier audited grades were carried forward against the same seed and registry snapshot. Specialized rows were reviewed against existing plans and partial implementations. The December inspection reviewed published records and did not rerun product tests.

## Plan and source consistency

| Item | Evidence retained | Resolution in the final plan |
|---|---|---|
| Old physical emulation | September SimpleEMU ladder and host NAND/controller results, July scalar RV32 QEMU smoke, separate RV32I GHDL lane. | Track capability IDs, exact payload, executor, timing and device. Numeric F3–F5 labels vary across the old plans. Full same-source native, hybrid/full RTL, FPGA and physical SSD evidence are separate. [Old SimpleEMU plan](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simpleemu_unified_emulator_nvme_riscv_test_infra_plan.md) · [Firmware build status](https://github.com/ormastes/simple/blob/release/1.0.0/examples/09_embedded/simpleos_nvme_fw/fw/BUILD_STATUS.md) |
| Game and factory physics | Game collision/physics code and factory/engineering roadmaps. | Share units, geometry, time and evidence. Keep game replay, continuous solver accuracy, cell throughput and hardware timing separate. [Collision plan](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/app/game_engine/collision_physics_plan.md) |
| Vehicle design and service | Shared engineering/CAD plans and ERP inventory, tax and quoting implementation. | Distinguish CAD car/aircraft/ship, licensed-source automotive service tools, and factory layout/process/fixture design. Each gets an original test workflow. [ERP server](https://github.com/ormastes/simple-erp/blob/main/doc/07_guide/erp_server.md) |
| Medical | A05 roadmap, image and geometry donors, external health software references. | Name administrative exchange, research volume/segmentation and synthetic preview as separate work packages. Clinical qualification is a separate future decision. [Wave 9](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| Kiosk, tax and payments | Generic kiosk work, mock restaurant checkout, line tax and payment connector source. | Track terminal and QR independently. US/KR first; the additional eight markets require explicit selection and independent tax and payment provider tests. [Restaurant](https://github.com/ormastes/simple-restaurant) · [Payment API decision](https://github.com/ormastes/simple-payment/blob/main/doc/05_design/payment_public_api_decision.md) |
| SDK and apps | rc.82 lists four qualified bootstrap target variants and zero qualified Developer SDKs. | The first install gate covers actual bundled SPM and external build/test. Keep app scope grades independent of bootstrap availability. [Simply downloads](https://ormastes.github.io/simply/downloads/) |

## Priority and ownership

| Phase | Delivery emphasis |
|---|---|
| P0 | One clean Linux Developer SDK workflow and auditable package receipts. |
| P1 | Reusable infrastructure and installed product foundations. Notes, Planner, Mail, game physics, old SimpleEMU rungs, kiosk host and ERP posting. |
| P2 | Medical admin and offline research imaging, CAD base, factory simulated cell and design, repair shop, table kiosk, initial payment/tax markets, DAW. |
| P3 | Civil vehicle CAD profiles, verified domain solvers, expanded markets, device targets and medical research features. |
| P4 | Weather research, physical target and specialized qualification, optional factoring, separately governed clinical evaluation. |

All new profile owners shown below are proposals. Keep common contracts in Simple SDK and product policy in the owning app. Simply records IDs, evidence and design links. Factory-related planning is core scope. Invoice factoring is an optional ERP profile, recorded separately to cover the ambiguous wording.

## Focused delivery work packages

| ID / workflow | Phase | Work state | Quality | Proposed or existing owner | Next verification event |
|---|---|---|---:|---|---|
| `SDK-LINUX` · Linux Developer SDK clean install | P0 | evidence_pending | E3 | simple | Install the sealed archive on a clean host, run bundled SPM, build and test an external project, then record a release receipt. [Baseline](https://ormastes.github.io/simply/downloads/) |
| `OS-DESKTOP` · SimpleOS desktop release | P1 | evidence_pending | E3 | simple-os | Boot the installed x86-64 image, use persistent files, deliver keyboard and pointer input, and verify recovery. [Baseline](https://github.com/ormastes/simple-os/pull/83) |
| `EMU-LADDER` · SimpleEMU host-to-board evidence ladder | P1 | in_progress | E3 | simple-mllvm-qemu-rtl + simple | Bind canonical capability and target IDs to receipts and run the same board ELF across the declared compatible target stages. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/nvme_emu_first_increment_plan.md) |
| `FW-NVME` · OS-less NVMe controller firmware | P1 | in_progress | E3 | simple | Run the typed controller workflow with emulated NAND, then record target-specific native and physical results separately. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/examples/09_embedded/simpleos_nvme_fw/fw/BUILD_STATUS.md) |
| `FW-UEFI` · Simple PC firmware or UEFI implementation | P4 | not_started | E0 | simple-os | Choose an explicit firmware scope and capable lab board, then prove a benign boot handoff using a recovery-capable fixture. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/examples/09_embedded/simpleos_nvme_fw/fw/BUILD_STATUS.md) |
| `FW-KEYBOARD` · Keyboard MCU firmware | P3 | not_started | E0 | simple | Prove input scan-to-HID reporting on one named development board, with repeatable input fixture and rollback. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/examples/09_embedded/simpleos_nvme_fw/fw/BUILD_STATUS.md) |
| `FW-BOARD` · Additional no-OS device profiles | P3 | planned | E1 | simple | Publish profiles and target tests for an MCU sensor, a small display and serial I/O separately. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/examples/09_embedded/simpleos_nvme_fw/fw/BUILD_STATUS.md) |
| `KIOSK-HOST` · Single-app kiosk runtime | P1 | in_progress | E2 | simple-os | Run one installed app through input, crash restart and operator recovery in kiosk mode. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/agent_tasks/tiny_ui_web_wm.md) |
| `KIOSK-TABLE` · Restaurant table ordering kiosk | P2 | not_started | E0 | simple-restaurant | Identify a table, order, acknowledge at kitchen, retry offline, split the bill, pay in a sandbox and reconcile. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/agent_tasks/tiny_ui_web_wm.md) |
| `PAY-GATEWAY` · Regional payment-provider packs | P2 | in_progress | E2 | simple-payment | Pass sandbox idempotency, acknowledgement, refund and reconciliation for each named provider and market. [Baseline](https://github.com/ormastes/simple-payment/blob/main/doc/03_plan/payment/payment_plan.md) |
| `PAY-TERMINAL` · EMV chip, NFC and magnetic reader integration | P2 | in_progress | E2 | simple-payment | Use a supported terminal provider, exercise each declared payment method in its test environment and retain token-only evidence. [Baseline](https://github.com/ormastes/simple-payment/blob/main/doc/03_plan/payment/payment_plan.md) |
| `PAY-QR` · QR payment route | P2 | not_started | E0 | simple-payment | Prove dynamic payment reference, acknowledgement, expiry, retry and reconciliation with a sandbox provider. [Baseline](https://github.com/ormastes/simple-payment/blob/main/doc/03_plan/payment/payment_plan.md) |
| `ERP-TAX-BASE` · ERP invoice tax and posting | P1 | in_progress | E2 | simple-erp | Record repeatable line rounding, exemption input, credit adjustment and ledger reconciliation with reference cases. [Baseline](https://github.com/ormastes/simple-erp/blob/main/doc/07_guide/erp_server.md) |
| `ERP-TAX-US` · United States transaction tax localization | P2 | not_started | E0 | simple-erp | Version an explicitly scoped rules provider and validate test invoices against authorized cases before publishing support. [Baseline](https://github.com/ormastes/simple-erp/blob/main/doc/07_guide/erp_server.md) |
| `ERP-TAX-KR` · Korean VAT and e-invoice localization | P2 | not_started | E0 | simple-erp | Validate tax posting, domestic invoice outputs and a supported test exchange against jurisdiction-reviewed fixtures. [Baseline](https://github.com/ormastes/simple-erp/blob/main/doc/07_guide/erp_server.md) |
| `ERP-TAX-EXT` · Eight additional tax and payment markets | P3 | not_started | E0 | simple-erp + simple-payment | Select eight markets by separately recorded scope and publish individual tax and provider qualification rows. [Baseline](https://github.com/ormastes/simple-erp/blob/main/doc/07_guide/erp_server.md) |
| `ERP-FACTOR` · Optional invoice factoring workflow | P4 | not_started | E0 | simple-erp | Using fictional invoices, reconcile assignment, receivable state and settlement under a finance-domain review. [Baseline](https://github.com/ormastes/simple-erp/blob/main/doc/07_guide/erp_server.md) |
| `NOTE-VAULT` · Obsidian-style Notes | P1 | in_progress | E2 | simple-ide + simple_obsidian_tools | Open an external Markdown vault, edit, update backlinks, watch external changes and preserve metadata on reopen. [Baseline](https://github.com/ormastes/simple_obsidian_tools) |
| `PLAN-CALENDAR` · Calendar, tasks, recurrence and scheduler | P1 | in_progress | E2 | simple-ide | Create a recurring task, persist exceptions, import/export ICS and prove offline conflict handling. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/app/universal_platform/simple_universal_software_infrastructure_plan_2026-12-08.md) |
| `MAIL-CLIENT` · Office email | P1 | in_progress | E2 | simple-ide | Test inbox sync, compose, offline outbox and retry handling on known fixture servers and one authorized provider route. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/app/universal_platform/simple_universal_software_infrastructure_plan_2026-12-08.md#8-mail-reuse-existing-imapsmtp-and-caret-libraries) |
| `CHAT-CARE` · Caret messaging and transport | P1 | in_progress | E2 | simple-caret-suite | Repeat identity-bound delivery, reconnect and failure handling against a pinned protocol fixture. [Baseline](https://github.com/ormastes/simple-caret-suite) |
| `CHAT-TEAM` · Team channels, DMs and contextual threads | P2 | planned | E1 | simple-ide + simple-caret-suite | Prove identity, delivery ordering, offline catch-up, search and record-linked messages. [Baseline](https://github.com/ormastes/simple-caret-suite) |
| `MUSIC-DAW` · Music creation, MIDI and virtual instruments | P2 | in_progress | E2 | simple-media-editor | Record or import MIDI, play a software instrument, edit and reopen a session, then export a timed mix. [Baseline](https://github.com/ormastes/simple-media-editor/blob/main/doc/03_plan/simple_media_editor_research_and_implementation_plan.md) |
| `MUSIC-HW` · Dedicated electronic instrument hardware and firmware | P4 | not_started | E0 | simple-media-editor + simple | First prove one supported MIDI device and round-trip audio latency fixture. Scope custom instrument hardware independently. [Baseline](https://github.com/ormastes/simple-media-editor/blob/main/doc/03_plan/simple_media_editor_research_and_implementation_plan.md) |
| `CAD-BASE` · Parametric CAD, assemblies, drawings and PLM | P2 | planned | E1 | engineering profile (proposed) | Edit a constrained model, revise assembly and drawing, export a neutral exchange file and close a BOM diff. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `CAD-CAR` · Civil vehicle part and assembly design | P3 | not_started | E0 | engineering profile (proposed) | Qualify parameter-driven changes, clearances, drawing and BOM generation on a synthetic vehicle assembly. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `CAD-AIR` · Civil airframe structural design workflow | P3 | not_started | E0 | engineering profile (proposed) | Show model revision, mesh and independently verified reference load case on a non-flight test structure. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `CAD-SHIP` · Civil hull and marine assembly design | P3 | not_started | E0 | engineering profile (proposed) | Round-trip a canonical hull fixture and compare geometry-derived hydrostatic outputs to an independent benchmark. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `CAR-REPAIR` · Automotive repair and workshop operations | P2 | not_started | E0 | simple-erp + engineering profile (proposed) | Use a fictional vehicle to prove inspection, read-only diagnostic import, estimate, parts, approval, technician sign-off and invoice. [Baseline](https://github.com/ormastes/simple-erp) |
| `FACTORY-DESIGN` · Factory layout, tooling and process design | P2 | not_started | E0 | engineering profile (proposed) | Revise a layout and fixture, simulate material flow/capacity, and publish versioned work instructions and tooling BOM. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-7--complete-control-robotics-and-industry) |
| `FACTORY-OPS` · Manufacturing ERP, MES and simulated cell control | P2 | planned | E1 | simple-erp + engineering profile (proposed) | Carry a work order through simulation, inspection, quality, inventory and ledger with traceability. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-7--complete-control-robotics-and-industry) |
| `EDA-CHIP` · Semiconductor schematic-to-RTL/EDA workflow | P2 | evidence_pending | E3 | simple-riscv + engineering profile (proposed) | Reproduce scoped GHDL checks, add design exchange and track synthesis, timing and physical design as separate qualifications. [Baseline](https://github.com/ormastes/simple-riscv) |
| `SIM-GAME` · Game rigid-body and scene physics | P1 | in_progress | E2 | simple + simple-ide | Close the original 2D and 3D starter physics workflows with deterministic state and input tests. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `SIM-MECH` · Engineering structures and mechanical dynamics | P2 | planned | E1 | engineering profile (proposed) | Verify an analytic beam and dynamic oscillator, mesh convergence and conservation with a pinned solver. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `SIM-THERMAL` · Heat transfer and thermal analysis | P2 | planned | E1 | engineering profile (proposed) | Compare steady and transient heat fixtures against closed-form or independent results. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `SIM-FLUID` · Fluid dynamics and transport | P3 | planned | E1 | engineering profile (proposed) | Verify one laminar flow case, mass balance, discretization and boundary conditions before scaling. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `SIM-ACOUSTIC` · Physical sound and acoustics simulation | P3 | planned | E1 | engineering profile (proposed) | Verify propagation or room impulse behavior against a benchmark, with an independent signal comparison. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `SIM-WEATHER` · Atmospheric data and weather simulation | P4 | not_started | E0 | engineering profile (proposed) | Select a reference weather model and archived case, then validate ingest, hindcast comparison and uncertainty reporting. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) |
| `MED-ADMIN` · Healthcare administrative workspace | P2 | not_started | E0 | medical profile (proposed) | Create a fictional patient, schedule and record a scoped administrative task, then restore and verify its audit. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| `MED-FHIR` · FHIR administration adapter | P2 | not_started | E0 | medical profile (proposed) | Exchange fictional administrative resources through a pinned FHIR profile and verify validation and provenance. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| `MED-VOLUME` · Research MRI/CT DICOM and volume workstation | P2 | not_started | E0 | medical profile (proposed) | Load public or synthetic images, verify orientation and dimensions, display slices and export an independently checked derivative. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| `MED-INTAKE` · Research DICOMweb and approved dataset intake | P3 | not_started | E0 | medical profile (proposed) | Use a controlled fixture service to test query, retrieve, limits and persistent provenance. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| `MED-SEG` · Research image analysis and segmentation | P3 | not_started | E0 | medical profile (proposed) | Measure segmentation against phantom truth, report error and preserve the source image and provenance. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| `MED-PREVIEW` · Synthetic anatomy and aesthetic visualization | P3 | not_started | E0 | medical profile (proposed) | Build a reproducible non-clinical synthetic mesh preview with measured geometry and visible uncertainty. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| `MED-RELEASE` · Medical-profile recovery and distribution | P3 | not_started | E0 | medical profile (proposed) | Install the exact package on a clean host, run the fictitious research/admin flows, then exercise recovery and verify the manifest and audit. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| `MED-CLINICAL` · Clinical diagnostic or operative planning evaluation | P4 | not_started | E0 | medical profile (proposed) | Open a separately governed intended-use and validation program before proposing any clinical deployment. [Baseline](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| `RADIO-PORT` · Shared radio device boundary and board profiles | P1 | planned | E1 | simple + simple-os | Specify capability, transport, version, events, revocation and no-device results against recorded Wi-Fi and BLE fixtures. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/src/os/services/wireless/wifi_manager.spl) |
| `WIFI-HOST` · SimpleOS Wi-Fi host service and driver | P2 | evidence_pending | E3 | simple-os | Carry the D03 service and fixtures into the owned path, bind one physical station adapter, join, obtain an address and reconnect after link loss. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/.spipe/simpleos_p0_p1_consumer_server/state.md#L75) |
| `WIFI-MODULE` · OS-less Simple host with Wi-Fi module firmware | P2 | not_started | E0 | simple + simple-os | Build one no-OS Simple target with a documented vendor UART module, then prove association, data transfer, reset recovery and image provenance. [Baseline](https://docs.espressif.com/projects/esp-at/en/latest/esp32c3/Get_Started/Hardware_connection.html) |
| `WIFI-CTRL` · Simple-owned Wi-Fi controller firmware feasibility | P4 | not_started | E0 | simple / candidate board owner | Identify a supported programmable target and permitted firmware interfaces, then prove one documented component on an approved lab setup. [Baseline](https://docs.espressif.com/projects/esp-idf/en/stable/esp32/api-guides/coexist.html) |
| `BT-HOST` · SimpleOS Bluetooth host, settings and HID | P2 | planned | E1 | simple-os | Use one recorded BLE HCI controller to connect an approved peripheral, read a GATT value or HID event, reconnect and remove its bond. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/os/simpleos/simpleos_p0_p1_hardware_foundation_desktop_server.md#L264) |
| `BT-MODULE` · OS-less Simple BLE peripheral firmware with existing controller | P2 | not_started | E0 | simple + simple-os | Build one Simple embedded application with an existing controller or vendor stack and verify a test GATT service, reset recovery and power use. [Baseline](https://docs.zephyrproject.org/latest/samples/bluetooth/hci_uart/README.html) |
| `BT-CTRL` · Simple-owned BLE controller firmware feasibility | P4 | not_started | E0 | simple / candidate board owner | Select hardware with documented radio control and boot boundaries, verify HCI and timing in a controlled feature scope, and retain a reference controller path. [Baseline](https://www.bluetooth.com/develop-with-bluetooth/qualify/) |
| `RADIO-COEX` · Wireless coexistence, power and firmware recovery | P3 | not_started | E0 | simple-os + board provider | On one exact module combination, measure Wi-Fi transfer alongside a BLE connection, test sleep/wake, and restore the last approved firmware after interrupted update. [Baseline](https://docs.espressif.com/projects/esp-idf/en/stable/esp32/api-guides/coexist.html) |
| `USB-HOST` · USB host, xHCI, HID and mass storage | P1 | in_progress | E2 | simple-os | Record the pinned QEMU xHCI gate, verify actual bulk I/O and filesystem read, then qualify hotplug on one physical host. [Baseline](https://github.com/ormastes/simple-os/blob/main/drivers/usb/usb_msc.spl) |
| `USB-DEVICE` · USB device firmware on an MCU | P2 | not_started | E0 | simple / embedded board owner | Boot a no-OS program on one board, enumerate a declared CDC-ACM or HID class on a test host and verify reconnect and firmware recovery. [Baseline](https://www.usb.org/documents) |
| `USB-PD` · USB Type-C power delivery and role policy | P3 | not_started | E0 | simple-os + platform provider | Qualify attach, role reporting, negotiated power through a supported controller and safe detach with a declared cable and dock. [Baseline](https://www.usb.org/usb-charger-pd) |
| `USB4-TBT` · USB4 and Thunderbolt dock and device policy | P3 | planned | E1 | simple-os | Exercise a declared USB4 or Thunderbolt dock topology, authorize eligible devices, verify isolation and replug/revoke on a named platform. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/os/simpleos/simpleos_p2_p3_advanced_desktop_server.md#L211) |
| `GATE-BASE` · OPNsense-style routed gateway and firewall | P2 | planned | E1 | simple-os | Boot a two-interface gateway in isolation, verify IPv4/IPv6 routing and stateful policy including recovery and denied-by-default paths. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/doc/09_report/os/simpleos_p0_p1_qualification_report_2026-12-20.md#L52) |
| `GATE-POLICY` · Gateway VLAN, NAT, policy and administration | P2 | planned | E1 | simple-os | Qualify VLAN isolation, selected IPv4 NAT, transactional rules, audit and safe console/config rollback on a pinned fixture. [Baseline](https://docs.opnsense.org/manual/firewall.html) |
| `GATE-SERVICES` · Gateway DHCP, DNS and service monitoring | P2 | planned | E1 | simple-os | Run a scoped DHCP and DNS service through lease renewals, restart and persistence while recording observable routing and client behavior. [Baseline](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/os/simpleos/simpleos_p0_p1_hardware_foundation_desktop_server.md#L272) |
| `GATE-ADV` · Gateway VPN, shaping, multi-WAN and high availability | P4 | not_started | E0 | simple-os + approved providers | Qualify each deployed capability independently, with an established VPN provider and isolated failover and policy restoration tests. [Baseline](https://docs.opnsense.org/) |

Wireless and bus rows distinguish host services, no-OS module integration, controller firmware and physical target evidence. OPNsense is the feature reference for the gateway profile. The fourth-table design extends the existing three-table catalog with repo, work state, quality, target and evidence. [Connectivity plan](https://github.com/ormastes/simply/blob/b9205e8b44c97c7ab3670d7467a5637d2efb9824/doc/plan/connectivity_firmware_and_gateway_plan.md) · [Implementation progress database plan](https://github.com/ormastes/simply/blob/b9205e8b44c97c7ab3670d7467a5637d2efb9824/doc/plan/software_implementation_progress_db_plan.md)

## Software family coverage

| Family | Kinds | Functional source or better | Scoped test or better | Clean installed workflow or higher |
|---|---:|---:|---:|---:|
| System software | 23 | 16 | 6 | 0 |
| Developer software | 10 | 9 | 3 | 0 |
| Data infrastructure | 8 | 4 | 0 | 0 |
| End-user software | 18 | 5 | 1 | 0 |
| Creative software | 10 | 8 | 0 | 0 |
| Business and institutional systems | 11 | 5 | 0 | 0 |
| Scientific and engineering software | 15 | 4 | 1 | 0 |
| Runtime and library components | 6 | 4 | 1 | 0 |

## Every catalog software kind

| Software kind | LCC code | State | Quality | Current evidence | Next event |
|---|---|---|---:|---|---|
| `system` · System software | `QA75.5-QA76.95` | in_progress | E2 | SimpleOS and runtime facilities in source. [Evidence](https://github.com/ormastes/simple-os) | Publish a joined build, install, boot and recovery result. |
| `os` · Operating systems | `QA75.5-QA76.95` | in_progress | E2 | Bootable SimpleOS development targets are documented. [Evidence](https://github.com/ormastes/simple-os) | Qualify install and update on a declared target. |
| `os-general` · General-purpose OS | `QA75.5-QA76.95` | evidence_pending | E3 | SimpleOS x86-64 OVMF/QEMU desktop, graphics and keyboard path recorded. [Evidence](https://github.com/ormastes/simple-os/pull/83) | Prove install, network and recovery on a supported target. |
| `os-desktop` · Desktop OS | `QA75.5-QA76.95` | evidence_pending | E3 | QEMU desktop boot with rendered frame and key-event evidence. [Evidence](https://github.com/ormastes/simple-os/pull/83) | Test full compositor/input persistence plus a real GPU path. |
| `os-server` · Server OS | `QA75.5-QA76.95` | in_progress | E2 | SimpleOS system components and command-line apps. [Evidence](https://github.com/ormastes/simple-os) | Headless installed-service and recovery proof. |
| `os-mobile` · Mobile OS | `QA75.5-QA76.95` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Host applications on phones and tablets. |
| `os-embedded` · Embedded OS | `TK` | in_progress | E2 | Bare-metal and multi-architecture OS development code. [Evidence](https://github.com/ormastes/simple-os) · [Evidence](https://github.com/ormastes/simple-riscv) | Board-specific boot and device-service evidence. |
| `os-rtos` · Real-time OS | `TK` | planned | E1 | Bare-metal and real-time adjacent profiles in the plan. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Prove bounded scheduling and device behavior on a named board. |
| `os-embedded-linux` · Embedded Linux distribution | `TK` | planned | E1 | SimpleOS evidence tracker lists a Buildroot-based RISC-V Linux test path as blocked. [Evidence](https://github.com/ormastes/simple-os) | Demonstrate a reproducible embedded Linux image and boot. |
| `os-kernel` · Operating-system kernel | `QA75.5-QA76.95` | evidence_pending | E3 | QEMU syscall, filesystem execution and framebuffer checks on x86-32, 20/22 boot specs passed. [Evidence](https://github.com/ormastes/simple/pull/19828) | Repeat across promoted images and actual boards. |
| `os-image-build` · OS image build system | `TK` | in_progress | E2 | SimpleOS native image build and OVMF scripts. [Evidence](https://github.com/ormastes/simple-os) | Reproducible image build from the published SDK. |
| `os-firmware` · Firmware and boot environment | `TK` | in_progress | E2 | Boot paths and integration with Limine and OpenSBI. [Evidence](https://github.com/ormastes/simple-os) | Qualify the firmware and boot chain per target. |
| `virtualization` · Virtualization and emulation | `QA75.5-QA76.95` | in_progress | E2 | QEMU-backed runner and recorded OS test material. QEMU supplies virtualization. [Evidence](https://github.com/ormastes/simple-qemu) | Ship a clean-host orchestration workflow. |
| `container-runtime` · Container runtime | `QA75.5-QA76.95` | in_progress | E2 | Namespace, checkpoint and related implementation pieces documented. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Demonstrate a supported OCI image and lifecycle. |
| `container-orchestration` · Container orchestration | `QA75.5-QA76.95` | in_progress | E2 | Caret Orchestrator handles workers, hosts and container panes. [Evidence](https://github.com/ormastes/simple-caret-suite) | Qualify cluster scheduling, reconnection and recovery. |
| `storage` · Storage and filesystem services | `QA75.5-QA76.95` | evidence_pending | E3 | NVFS and DBFS storage suites mapped Unit in I14. [Evidence](https://github.com/ormastes/simply/blob/main/data/registry.sdn) | Installed filesystem and backup/restore workflow. |
| `network-services` · Network and web server services | `QA75.5-QA76.95` | evidence_pending | E3 | HTTP/server source and mapped network Unit evidence in I15. [Evidence](https://github.com/ormastes/simply/blob/main/data/registry.sdn) | Host-grade network and server protocol conformance. |
| `observability` · Observability and monitoring | `QA75.5-QA76.95` | evidence_pending | E3 | Debug, trace and replay coverage mapped Unit in I17. [Evidence](https://github.com/ormastes/simply/blob/main/data/registry.sdn) | End-to-end ingestion, dashboards and signal correlation. |
| `identity` · Identity and access management | `QA75.5-QA76.95` | in_progress | E2 | ERP RBAC and user controls cover a bounded application scope. [Evidence](https://github.com/ormastes/simple-erp) | Shared managed identity and lifecycle across apps. |
| `backup` · Backup and recovery | `QA75.5-QA76.95` | planned | E1 | Snapshot and recovery pieces appear in the implementation map. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | An independent backup, restore and corruption-recovery test. |
| `os-rtos-kernel` · Embedded RTOS kernel | `TK` | planned | E1 | Scheduling and no-allocation infrastructure are foundations for an RTOS kernel. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Prove RTOS task and timer behavior with timing budgets. |
| `os-mobile-source` · Mobile OS source platform | `QA75.5-QA76.95` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Build a mobile OS image from source. |
| `cloud-compute` · Cloud compute service | `QA75.5-QA76.95` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Provision managed compute instances. |
| `developer` · Developer software | `QA75.5-QA76.95` | evidence_pending | E3 | Self-hosted compiler regression receipts and packaged CLI qualification work. [Evidence](https://github.com/ormastes/simple/pull/19812) · [Evidence](https://github.com/ormastes/simple/pull/19820) | Clean-host external project workflow using the published SDK. |
| `compiler` · Compiler and language toolchain | `QA75.5-QA76.95` | evidence_pending | E3 | Stage 2 regression examples and four published rc.82 bootstrap targets. [Evidence](https://github.com/ormastes/simple/pull/19812) · [Evidence](https://ormastes.github.io/simply/downloads/) | Full SDK acceptance and interpreter/native parity. |
| `ide` · IDE and code editor | `QA75.5-QA76.95` | in_progress | E2 | Editor, LSP, DAP, diagnostics and test-runner UI are documented. [Evidence](https://github.com/ormastes/simple-ide) | Installed edit-to-debug-and-test session. |
| `scm` · Version control and forge | `QA75.5-QA76.95` | in_progress | E2 | SCV gateway and source-control verification tools. [Evidence](https://github.com/ormastes/simple-caret-suite) | Full change-review and replay workflow from installed tools. |
| `ci-cd` · Build automation and CI/CD | `QA75.5-QA76.95` | in_progress | E2 | Build runner, SPipe and release tooling are recorded in source inventory. [Evidence](https://github.com/ormastes/simply/blob/main/data/tools.sdn) | Repeat clean cross-repo builds and artifact promotion. |
| `package-manager` · Package manager | `QA75.5-QA76.95` | in_progress | E2 | SPM source routes and watchdog fix. Public registry disabled. [Evidence](https://github.com/ormastes/simple/pull/19833) · [Evidence](https://github.com/ormastes/simple_registry/blob/main/registry.sdn) | Rerun the native SPM matrix and qualify install and upgrade. |
| `test-runner` · Test and verification tools | `QA75.5-QA76.95` | in_progress | E2 | SSpec and native test-runner entrypoints with scoped CLI checks. [Evidence](https://github.com/ormastes/simply/blob/main/data/tools.sdn) · [Evidence](https://github.com/ormastes/simple/pull/19820) | Execute and verify a real suite using the shipped runner. |
| `developer-agent` · Developer agent workbench | `QA75.5-QA76.95` | evidence_pending | E3 | Live Linux worker probe and scoped session/worker tests. [Evidence](https://github.com/ormastes/simple-caret-suite/pull/64) | Close the full command sweep and qualify installed host profiles. |
| `editor-extension` · Editor extension | `QA75.5-QA76.95` | in_progress | E2 | Published Neovim alpha and VS Code integration source. [Evidence](https://github.com/ormastes/simple.nvim) · [Evidence](https://github.com/ormastes/simply/blob/main/data/split_packages.sdn) | Installed editor and LSP compatibility across declared hosts. |
| `ci-action` · Reusable CI action | `QA75.5-QA76.95` | planned | E1 | CI scripts and workflow source provide adjacent infrastructure. [Evidence](https://github.com/ormastes/simply/blob/main/data/tools.sdn) | A versioned reusable action with an external consumer receipt. |
| `data` · Data infrastructure | `QA75.5-QA76.95` | in_progress | E2 | SQL, MVCC, storage and server components documented. [Evidence](https://github.com/ormastes/simple-spostgre) | Integrated service operation and data durability proof. |
| `relational-db` · Relational database | `QA75.5-QA76.95` | in_progress | E2 | SQL, MVCC and PostgreSQL-inspired storage components. [Evidence](https://github.com/ormastes/simple-spostgre) · [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Query compatibility, crash recovery and shipped server evidence. |
| `analytical-db` · Analytical database | `QA75.5-QA76.95` | planned | E1 | Analytics directions and reusable storage/query primitives. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Purpose-built OLAP workflow and reproducible load test. |
| `search-engine` · Search and indexing service | `ZA` | in_progress | E2 | Full-text and vector search components appear in the source audit. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Indexed document retrieval through a shipped API. |
| `message-broker` · Messaging and event streaming | `QA75.5-QA76.95` | planned | E1 | Outbox, messaging and state-machine scaffolding. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Standalone durable broker and restart/duplicate-delivery tests. |
| `workflow-engine` · Workflow orchestration | `QA75.5-QA76.95` | in_progress | E2 | Application workflows and state-machine components. [Evidence](https://github.com/ormastes/simple-erp) · [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | General-purpose durable scheduling and recovery receipt. |
| `data-integration` · Data integration | `QA75.5-QA76.95` | planned | E1 | Connector and ETL-related foundations identified. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | A reproducible external source-to-sink import. |
| `ml-serving` · AI model serving | `QA` | in_progress | E1 | svllm README describes a help-only CLI stub. [Evidence](https://github.com/ormastes/svllm) | Prove model load, generation and service operation. |
| `end-user` · End-user software | `A` | in_progress | E2 | Several app entrypoints and workbench components. [Evidence](https://github.com/ormastes/simple-ide) · [Evidence](https://github.com/ormastes/simple-browser/pull/24) | Qualify released product workflows independently. |
| `browser` · Web browser | `ZA` | evidence_pending | E3 | HTML/CSS/browser source and narrow native cache smoke on Linux AArch64. [Evidence](https://github.com/ormastes/simple-browser/pull/24) | Broad real-site, script, streaming and input workflows. |
| `office-suite` · Office suite | `HF` | in_progress | E2 | Word, Sheets, Slides, Mail and Planner modules. [Evidence](https://github.com/ormastes/simple-ide) | Format fidelity, file reopen and collaboration evidence. |
| `document-editor` · Document and typesetting editor | `Z4-Z115.5` | in_progress | E2 | Markdown editor and source-level Office document tools. [Evidence](https://github.com/ormastes/simple-ide) | WYSIWYG edit, save, reopen and interoperability round trip. |
| `communication` · Communication and collaboration | `TK` | in_progress | E2 | Mail and agent messages in source. [Evidence](https://github.com/ormastes/simple-ide) · [Evidence](https://github.com/ormastes/simple-caret-suite) | Installed cross-user messaging or mail workflow. |
| `file-manager` · File and archive tools | `QA75.5-QA76.95` | in_progress | E1 | IDE explorer is described as a scaffold. SimpleOS has file-oriented components. [Evidence](https://github.com/ormastes/simple-ide) · [Evidence](https://github.com/ormastes/simple-os) | Demonstrate file navigation, mutation and recovery. |
| `project-management` · Project management | `HD` | planned | E1 | Planner component points to a potential user workflow. [Evidence](https://github.com/ormastes/simple-ide) | Durable multi-user project, task and scheduling flow. |
| `library-ils` · Library management system | `Z662-Z1000.5` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Catalog lend and discover holdings. |
| `citation-manager` · Citation and reference manager | `Z` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Organize references and generate citations. |
| `archive-manager` · Archive and collections system | `CD` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Describe preserve and discover records. |
| `translation` · Translation and corpus tools | `P1-P1091` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Translate or analyze text. |
| `learning-management` · Learning management system | `LB` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Author assign submit and grade coursework. |
| `survey` · Survey and research data capture | `HM` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Collect questionnaire and study responses. |
| `game` · Game and interactive entertainment | `GV` | planned | E1 | Simple graphics and game sample work. Catalog game repo uses Unity 6. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Verify a native Simple game release. |
| `learning-drill` · Study and practice tools | `LB` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Review exercises or flashcards. |
| `digital-repository` · Digital repository platform | `ZA` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Deposit and preserve digital works. |
| `crowdsourced-reporting` · Crowdsourced reporting | `J` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Gather and map reports from participants. |
| `accessibility` · Assistive software | `QA75.5-QA76.95` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Enable accessible interaction with digital interfaces. |
| `creative` · Creative software | `N` | in_progress | E2 | Drawing, sound, codecs and scene libraries audited. [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Ship a creator workflow with save/reopen and export. |
| `image-editor` · Raster image editor | `NC` | in_progress | E2 | Layer tree, selection, brushes and raster components. [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Integrated layered document editing and brush-to-pixel proof. |
| `vector-editor` · Vector illustration editor | `NC` | in_progress | E2 | Vector drawing and shape modules audited. [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Edit paths, reopen a project and export compatible SVG. |
| `animation-3d` · 3D and animation editor | `NC` | in_progress | E2 | Mesh editing, skeletal animation and model CLI components. [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Prove authoring, animation playback and asset export. |
| `video-editor` · Video editor | `PN` | in_progress | E2 | Timecode, timeline, container and streaming primitives. [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Frame-accurate trim, project reopen and audio-synced export. |
| `audio-editor` · Audio editor and DAW | `M` | in_progress | E2 | Audio formats, DSP, mixer panels and Sound CLI components. [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | A recorded edit, mix, reopen and export cycle. |
| `media-player` · Media player | `PN` | in_progress | E2 | Codec and HLS/DASH components audited. [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Continuous playback, seek and synchronization receipt. |
| `creative-suite` · Integrated creative workbench | `N` | in_progress | E1 | Simple Media Editor product scaffold and contract fixtures. [Evidence](https://github.com/ormastes/simple-media-editor) | Working composition across media workspace entrypoints. |
| `game-engine` · Game engine/editor | `GV` | in_progress | E2 | Scene, render, sprite and engine components. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) · [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Ship and measure an original playable Simple scene. |
| `stream-recorder` · Recording and streaming | `PN` | planned | E1 | Supporting codec and media pieces are audited. [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Live capture, recording and replay workflow. |
| `business` · Business and institutional systems | `HF` | in_progress | E2 | ERP and restaurant reference server workflows documented. [Evidence](https://github.com/ormastes/simple-erp) · [Evidence](https://github.com/ormastes/simple-restaurant) | Repeat install, business transaction and recovery on a supported SDK. |
| `erp` · ERP and accounting | `HF` | in_progress | E2 | Durable multi-user ERP, one company per database. A release is listed. [Evidence](https://github.com/ormastes/simple-erp) · [Evidence](https://github.com/ormastes/simply/blob/main/data/split_packages.sdn) | Clean-host installed transaction and restart/restore proof. |
| `crm` · CRM | `HF` | in_progress | E2 | Guided CRM and selling within Simple ERP. [Evidence](https://github.com/ormastes/simple-erp) | Standalone contact-to-sale workflow with persistence. |
| `commerce` · Commerce and point of sale | `HF` | in_progress | E2 | Restaurant and store app, ordering, delivery and mock payment. [Evidence](https://github.com/ormastes/simple-restaurant) · [Evidence](https://github.com/ormastes/simply/blob/main/data/split_packages.sdn) | Repeat a production-like purchase and refund workflow. |
| `payments` · Payment software | `HG` | in_progress | E2 | Simple payment library and connector surface. A release is listed. [Evidence](https://github.com/ormastes/simple-payment) · [Evidence](https://github.com/ormastes/simply/blob/main/data/split_packages.sdn) | Independent sandbox receipt with reconciliation. |
| `logistics` · Logistics and fleet management | `HD` | planned | E1 | Delivery status and stock components cover adjacent workflows. [Evidence](https://github.com/ormastes/simple-restaurant) · [Evidence](https://github.com/ormastes/simple-erp) | Warehouse, shipment and dispatch proof. |
| `health-records` · Health records and administration | `R5-R920` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Manage records and practice workflows. |
| `legal-case` · Legal research and case management | `K1-K7720` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Research law and administer cases. |
| `public-records` · Public records and service portals | `J` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Publish data and process public services. |
| `accounting` · Accounting and bookkeeping | `HG` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Maintain accounts and reconcile financial records. |
| `health-information` · Health information management | `RA` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Aggregate and report health program information. |
| `science` · Scientific and engineering software | `Q` | in_progress | E2 | Numerical and engineering foundation identified. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Discipline-specific validated workloads. |
| `notebook` · Research notebook | `QA` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Execute and document computational work. |
| `numerics` · Numerical computing libraries | `QA` | in_progress | E2 | Arrays and BLAS/LAPACK interfaces are documented. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Published numerical accuracy and throughput comparisons. |
| `gis` · GIS and cartography | `GA` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Work with spatial data and maps. |
| `cad-bim` · CAD and BIM | `TA` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Author designs and building models. |
| `eda` · Electronic design automation | `TK` | evidence_pending | E3 | RV32I/VHDL project reports verified GHDL simulation. [Evidence](https://github.com/ormastes/simple-riscv) | Integrated synthesis, timing and real-board acceptance. |
| `simulation` · Simulation and solvers | `QC` | in_progress | E2 | Machine fixtures and partial scientific/physics components. [Evidence](https://github.com/ormastes/simple-qemu) · [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Validated domain solver and reference workload. |
| `robotics` · Robotics frameworks | `TJ` | planned | E1 | Early control and numerical components identified. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Simulated or physical lab workflow with reproducible logs. |
| `industrial` · Industrial operations software | `TS` | planned | E1 | Scheduling and workflow foundations are available. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | An integrated monitoring/production workflow. |
| `agriculture` · Agricultural management | `S1-S972` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Manage fields assets and farm operations. |
| `astronomy` · Astronomy and observation software | `QB` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Model and inspect astronomical observations. |
| `orbit-analysis` · Civil orbital analysis | `TL` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Model civil space trajectories and observations. |
| `climate` · Earth and environmental data tools | `QE` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Analyze environmental datasets. |
| `statistics-env` · Statistical computing environment | `HA` | planned | E1 | Statistical building blocks identified in scientific libraries. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Reproducible data-to-report environment. |
| `lab-notebook` · Electronic lab notebook | `Q` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Record research observations and provenance. |
| `runtime-lib` · Runtime and library components | `QA75.5-QA76.95` | in_progress | E2 | GC/no-GC and reusable stdlib families documented. [Evidence](https://github.com/ormastes/simple/blob/release/1.0.0/README.md) | API, ABI and target matrix for installed library packs. |
| `media-lib` · Media processing library | `PN` | in_progress | E2 | Image, audio, timecode, pixel and container implementations audited. [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Codec and container conformance across supported targets. |
| `graphics-lib` · Graphics and UI library | `NC` | evidence_pending | E3 | Shared UI suite recorded Unit in I25, with audited rendering sources. [Evidence](https://github.com/ormastes/simply/blob/main/data/registry.sdn) · [Evidence](https://github.com/ormastes/simple-media-editor/blob/main/doc/04_architecture/sdk_media_audit_2026-12-22.md) | Multi-backend correctness, accessibility and frame budgets. |
| `geo-lib` · Geospatial processing library | `GA` | unassessed | E0 | Direct implementation evidence unconfirmed in the reviewed sources.  | Identify an owner or fixture for this scope. Process vectors rasters and coordinates. |
| `ml-lib` · Machine learning library | `QA` | in_progress | E2 | Tensor, autograd and training source described. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Executed framework parity and representative benchmark. |
| `telemetry-sdk` · Telemetry SDK and collector | `QA75.5-QA76.95` | planned | E1 | Related diagnostic and telemetry components identified. [Evidence](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md) | Interoperable instrumentation and collector integration. |

## Every library subject

Mapped kinds include primary, secondary and subordinate links in the current seed. E2+ counts distinct kinds for that subject. An unmapped subject needs a catalog fact before it can be assessed. Shared kinds can appear under several nodes.

| LCC | Subject | Functional / mapped kinds | Strongest evidence |
|---|---|---:|---:|
| `A` | General works | 1 / 1 | E2 |
| `B` | Philosophy, psychology, religion | — | Unmapped |
| `C` | Auxiliary sciences of history | 0 / 1 | E0 |
| `D` | World history and history of Europe, Asia, Africa, Australia, New Zealand, etc. | — | Unmapped |
| `E` | History of the Americas | — | Unmapped |
| `F` | History of the Americas | — | Unmapped |
| `G` | Geography, anthropology, recreation | 1 / 4 | E2 |
| `H` | Social sciences | 6 / 12 | E2 |
| `J` | Political science | 0 / 2 | E0 |
| `K` | Law | 0 / 1 | E0 |
| `L` | Education | 0 / 2 | E0 |
| `M` | Music | 1 / 2 | E2 |
| `N` | Fine arts | 5 / 6 | E3 |
| `P` | Language and literature | 3 / 6 | E2 |
| `Q` | Science | 32 / 51 | E3 |
| `R` | Medicine | 0 / 2 | E0 |
| `S` | Agriculture | 0 / 3 | E0 |
| `T` | Technology | 5 / 12 | E3 |
| `U` | Military science | — | Unmapped |
| `V` | Naval science | — | Unmapped |
| `Z` | Bibliography, library science, information resources | 3 / 7 | E3 |
| `AE` | Encyclopedias | — | Unmapped |
| `BF` | Psychology | — | Unmapped |
| `BL` | Religions, mythology, rationalism | — | Unmapped |
| `CD` | Diplomatics, archives, seals | 0 / 1 | E0 |
| `DA` | Great Britain | — | Unmapped |
| `DS` | Asia | — | Unmapped |
| `E11-E143` | America | — | Unmapped |
| `F1201-F3799` | Latin America, Spanish America | — | Unmapped |
| `GA` | Mathematical geography, cartography | 0 / 2 | E0 |
| `GC` | Oceanography | 0 / 2 | E0 |
| `GN` | Anthropology | — | Unmapped |
| `GV` | Recreation, leisure | 1 / 2 | E2 |
| `HA` | Statistics | 0 / 2 | E1 |
| `HD` | Industries, land use, labor | 0 / 2 | E1 |
| `HF` | Commerce | 5 / 5 | E2 |
| `HG` | Finance | 1 / 2 | E2 |
| `HJ` | Public finance | — | Unmapped |
| `HM` | Sociology | 0 / 1 | E0 |
| `JZ` | International relations | — | Unmapped |
| `K1-K7720` | Law in general, comparative and uniform law, jurisprudence | 0 / 1 | E0 |
| `LB` | Theory and practice of education | 0 / 2 | E0 |
| `ML` | Literature on music | — | Unmapped |
| `MT` | Instruction and study of music | — | Unmapped |
| `NA` | Architecture | — | Unmapped |
| `NC` | Drawing, design, illustration | 4 / 4 | E3 |
| `P1-P1091` | Philology, linguistics | 0 / 1 | E0 |
| `PN` | Literature (general) | 3 / 5 | E2 |
| `QA` | Mathematics | 30 / 45 | E3 |
| `QA75.5-QA76.95` | Electronic computers, computer science | 28 / 41 | E3 |
| `QB` | Astronomy | 0 / 2 | E0 |
| `QC` | Physics | 1 / 1 | E2 |
| `QE` | Geology | 0 / 1 | E0 |
| `QH` | Natural history, biology | — | Unmapped |
| `R5-R920` | Medicine (general) | 0 / 1 | E0 |
| `RA` | Public aspects of medicine | 0 / 1 | E0 |
| `S1-S972` | Agriculture (general) | 0 / 3 | E0 |
| `SD` | Forestry | — | Unmapped |
| `T1-T995` | Technology (general) | — | Unmapped |
| `TA` | Engineering (general), civil engineering (general) | 0 / 1 | E0 |
| `TC` | Hydraulic engineering, ocean engineering | — | Unmapped |
| `TD` | Environmental technology, sanitary engineering | — | Unmapped |
| `TE` | Highway engineering, roads and pavements | — | Unmapped |
| `TF` | Railroad engineering and operation | — | Unmapped |
| `TH` | Building construction | — | Unmapped |
| `TJ` | Mechanical engineering and machinery | 0 / 1 | E1 |
| `TK` | Electrical engineering, electronics, nuclear engineering | 5 / 8 | E3 |
| `TL` | Motor vehicles, aeronautics, astronautics | 0 / 1 | E0 |
| `TN` | Mining engineering, metallurgy | — | Unmapped |
| `TP` | Chemical technology | — | Unmapped |
| `TS` | Manufactures | 0 / 1 | E1 |
| `TX` | Home economics | — | Unmapped |
| `U1-U900` | Military science (general) | — | Unmapped |
| `V1-V995` | Naval science (general) | — | Unmapped |
| `Z4-Z115.5` | Books (general), writing, paleography | 1 / 1 | E2 |
| `Z662-Z1000.5` | Libraries | 0 / 2 | E0 |
| `ZA` | Information resources | 2 / 3 | E3 |

## Named ecosystem products and reference software

The grade is for the mapped Simple kind. For a reference product, the link establishes the product identity and can be used for comparison. An ecosystem product row still needs its own release receipt.

| Software | Role in catalog | Primary kind | Simple kind grade | Source |
|---|---|---|---:|---|
| Windows 11 | Reference | `os-desktop` | E3 | [Upstream](https://www.microsoft.com/windows/windows-11) |
| macOS | Reference | `os-desktop` | E3 | [Upstream](https://www.apple.com/os/macos/) |
| Ubuntu | Reference | `os-general` | E3 | [Upstream](https://ubuntu.com/download) |
| FreeBSD | Reference | `os-general` | E3 | [Upstream](https://www.freebsd.org/) |
| Android Open Source Project | Reference | `os-mobile-source` | E0 | [Upstream](https://source.android.com/) |
| iOS | Reference | `os-mobile` | E0 | [Upstream](https://www.apple.com/os/ios/) |
| Linux | Reference | `os-kernel` | E3 | [Upstream](https://www.kernel.org/) |
| Zephyr | Reference | `os-rtos` | E1 | [Upstream](https://docs.zephyrproject.org/latest/) |
| FreeRTOS | Reference | `os-rtos-kernel` | E1 | [Upstream](https://www.freertos.org/) |
| RT-Thread | Reference | `os-rtos` | E1 | [Upstream](https://www.rt-thread.io/document/site/) |
| Apache NuttX | Reference | `os-rtos` | E1 | [Upstream](https://nuttx.apache.org/) |
| VxWorks | Reference | `os-rtos` | E1 | [Upstream](https://www.windriver.com/products/embedded/vxworks) |
| QNX OS | Reference | `os-rtos` | E1 | [Upstream](https://qnx.software/en/software/products-and-solutions/qnx-software-development-platform) |
| Yocto Project | Reference | `os-image-build` | E2 | [Upstream](https://www.yoctoproject.org/) |
| U-Boot | Reference | `os-firmware` | E2 | [Upstream](https://docs.u-boot.org/en/latest/) |
| LibreOffice | Reference | `office-suite` | E2 | [Upstream](https://www.libreoffice.org/discover/libreoffice/) |
| Microsoft 365 | Reference | `office-suite` | E2 | [Upstream](https://www.microsoft.com/microsoft-365) |
| Hancom Office | Reference | `office-suite` | E2 | [Upstream](https://www.hancom.com/en/product/office/hancomOffice) |
| WPS Office | Reference | `office-suite` | E2 | [Upstream](https://www.wps.com/) |
| Zotero | Reference | `citation-manager` | E0 | [Upstream](https://www.zotero.org/) |
| Nextcloud Hub | Reference | `communication` | E2 | [Upstream](https://nextcloud.com/hub/) |
| KakaoTalk | Reference | `communication` | E2 | [Upstream](https://www.kakaocorp.com/page/service/service/KakaoTalk?lang=en) |
| LINE | Reference | `communication` | E2 | [Upstream](https://line.me/en/) |
| Signal | Reference | `communication` | E2 | [Upstream](https://signal.org/) |
| Moodle LMS | Reference | `learning-management` | E0 | [Upstream](https://docs.moodle.org/503/en/About_Moodle) |
| Anki | Reference | `learning-drill` | E0 | [Upstream](https://apps.ankiweb.net/) |
| KoboToolbox | Reference | `survey` | E0 | [Upstream](https://support.kobotoolbox.org/data-collection-tools.html) |
| OpenMRS | Reference | `health-records` | E0 | [Upstream](https://openmrs.org/) |
| DSpace | Reference | `digital-repository` | E0 | [Upstream](https://dspace.org/) |
| Ushahidi | Reference | `crowdsourced-reporting` | E0 | [Upstream](https://www.ushahidi.com/) |
| DHIS2 | Reference | `health-information` | E0 | [Upstream](https://dhis2.org/about-2/) |
| ERPNext | Reference | `erp` | E2 | [Upstream](https://docs.frappe.io/erpnext/introduction) |
| Odoo | Reference | `erp` | E2 | [Upstream](https://www.odoo.com/documentation/19.0/applications.html) |
| Zoho Books | Reference | `accounting` | E0 | [Upstream](https://www.zoho.com/books/) |
| GnuCash | Reference | `accounting` | E0 | [Upstream](https://www.gnucash.org/docs/v5/C/gnucash-manual/intro-to-gnucash.html) |
| Shopify | Reference | `commerce` | E2 | [Upstream](https://www.shopify.com/) |
| Mercado Libre | Reference | `commerce` | E2 | [Upstream](https://news.mercadolibre.com/en/mercadolibre) |
| CiviCRM | Reference | `crm` | E2 | [Upstream](https://civicrm.org/) |
| OpenProject | Reference | `project-management` | E1 | [Upstream](https://www.openproject.org/) |
| GIMP | Reference | `image-editor` | E2 | [Upstream](https://www.gimp.org/) |
| Krita | Reference | `image-editor` | E2 | [Upstream](https://krita.org/en/) |
| Inkscape | Reference | `vector-editor` | E2 | [Upstream](https://inkscape.org/) |
| Blender | Reference | `animation-3d` | E2 | [Upstream](https://www.blender.org/features/) |
| Audacity | Reference | `audio-editor` | E2 | [Upstream](https://www.audacityteam.org/) |
| DaVinci Resolve | Reference | `video-editor` | E2 | [Upstream](https://www.blackmagicdesign.com/products/davinciresolve) |
| OBS Studio | Reference | `stream-recorder` | E1 | [Upstream](https://obsproject.com/) |
| FFmpeg | Reference | `media-lib` | E2 | [Upstream](https://ffmpeg.org/) |
| VLC media player | Reference | `media-player` | E2 | [Upstream](https://github.com/videolan/vlc) |
| Godot | Reference | `game-engine` | E2 | [Upstream](https://godotengine.org/) |
| QGIS | Reference | `gis` | E0 | [Upstream](https://qgis.org/) |
| GDAL | Reference | `geo-lib` | E0 | [Upstream](https://gdal.org/) |
| JupyterLab | Reference | `notebook` | E0 | [Upstream](https://jupyterlab.readthedocs.io/en/stable/) |
| NumPy | Reference | `numerics` | E2 | [Upstream](https://numpy.org/) |
| SciPy | Reference | `numerics` | E2 | [Upstream](https://scipy.org/) |
| R | Reference | `statistics-env` | E1 | [Upstream](https://www.r-project.org/) |
| KiCad | Reference | `eda` | E3 | [Upstream](https://www.kicad.org/) |
| FreeCAD | Reference | `cad-bim` | E0 | [Upstream](https://www.freecad.org/) |
| OpenModelica | Reference | `simulation` | E2 | [Upstream](https://openmodelica.org/) |
| ROS 2 | Reference | `robotics` | E1 | [Upstream](https://github.com/ros2/ros2) |
| CesiumJS | Reference | `geo-lib` | E0 | [Upstream](https://cesium.com/platform/cesiumjs/) |
| PyTorch | Reference | `ml-lib` | E2 | [Upstream](https://pytorch.org/) |
| Visual Studio Code | Reference | `ide` | E2 | [Upstream](https://code.visualstudio.com/) |
| Git | Reference | `scm` | E2 | [Upstream](https://git-scm.com/) |
| GitLab | Reference | `scm` | E2 | [Upstream](https://docs.gitlab.com/) |
| Rust | Reference | `compiler` | E3 | [Upstream](https://rust-lang.org/) |
| LLVM | Reference | `compiler` | E3 | [Upstream](https://llvm.org/) |
| PostgreSQL | Reference | `relational-db` | E2 | [Upstream](https://www.postgresql.org/) |
| SQLite | Reference | `relational-db` | E2 | [Upstream](https://sqlite.org/) |
| Apache Kafka | Reference | `message-broker` | E1 | [Upstream](https://kafka.apache.org/) |
| Kubernetes | Reference | `container-orchestration` | E2 | [Upstream](https://kubernetes.io/) |
| Podman | Reference | `container-runtime` | E2 | [Upstream](https://podman.io/) |
| NGINX Open Source | Reference | `network-services` | E3 | [Upstream](https://nginx.org/) |
| Prometheus | Reference | `observability` | E3 | [Upstream](https://prometheus.io/) |
| Grafana | Reference | `observability` | E3 | [Upstream](https://grafana.com/oss/grafana/) |
| OpenTelemetry | Reference | `telemetry-sdk` | E1 | [Upstream](https://opentelemetry.io/) |
| Apache Airflow | Reference | `workflow-engine` | E2 | [Upstream](https://airflow.apache.org/) |
| Mozilla Firefox | Reference | `browser` | E3 | [Upstream](https://www.firefox.com/en-US/) |
| Alibaba Cloud ECS | Reference | `cloud-compute` | E0 | [Upstream](https://www.alibabacloud.com/en/product/ecs) |
| OpenWrt | Reference | `os-embedded-linux` | E1 | [Upstream](https://github.com/openwrt/openwrt/blob/main/README.md) |
| Buildroot | Reference | `os-image-build` | E2 | [Upstream](https://buildroot.org/downloads/manual/manual.html) |
| OpenHarmony | Reference | `os-embedded` | E2 | [Upstream](https://github.com/openharmony/docs/blob/master/en/OpenHarmony-Overview.md) |
| QEMU | Reference | `virtualization` | E2 | [Upstream](https://www.qemu.org/) |
| Koha | Reference | `library-ils` | E0 | [Upstream](https://koha-community.org/about/) |
| ArchivesSpace | Reference | `archive-manager` | E0 | [Upstream](https://archivesspace.org/about) |
| Omeka S | Reference | `digital-repository` | E0 | [Upstream](https://omeka.org/s/) |
| Stellarium | Reference | `astronomy` | E0 | [Upstream](https://stellarium.org/en/) |
| GMAT | Reference | `orbit-analysis` | E0 | [Upstream](https://software.nasa.gov/software/GSC-19640-1) |
| OpenRefine | Reference | `data-integration` | E1 | [Upstream](https://openrefine.org/) |
| ODK | Reference | `survey` | E0 | [Upstream](https://getodk.org/) |
| eLabFTW | Reference | `lab-notebook` | E0 | [Upstream](https://www.elabftw.net/) |
| OpenSearch | Reference | `search-engine` | E2 | [Upstream](https://opensearch.org/) |
| Keycloak | Reference | `identity` | E2 | [Upstream](https://www.keycloak.org/) |
| restic | Reference | `backup` | E1 | [Upstream](https://restic.net/) |
| Apache NiFi | Reference | `data-integration` | E1 | [Upstream](https://nifi.apache.org/) |
| vLLM | Reference | `ml-serving` | E1 | [Upstream](https://docs.vllm.ai/en/latest/) |
| NVDA | Reference | `accessibility` | E0 | [Upstream](https://www.nvaccess.org/about-nvda/) |
| FlightGear | Reference | `simulation` | E2 | [Upstream](https://www.flightgear.org/about/) |
| OpenTTD | Reference | `game` | E1 | [Upstream](https://www.openttd.org/about) |
| LibreCAD | Reference | `cad-bim` | E0 | [Upstream](https://librecad.org/) |
| EPANET | Reference | `simulation` | E2 | [Upstream](https://www.epa.gov/water-research/epanet) |
| Simple | Simple ecosystem | `compiler` | E3 | [Upstream](https://github.com/ormastes/simple) |
| SimpleOS | Simple ecosystem | `os-general` | E3 | [Upstream](https://github.com/ormastes/simple-os) |
| Simple IDE | Simple ecosystem | `ide` | E2 | [Upstream](https://github.com/ormastes/simple-ide) |
| Simple Browser | Simple ecosystem | `browser` | E3 | [Upstream](https://github.com/ormastes/simple-browser) |
| Simple Caret Suite | Simple ecosystem | `developer-agent` | E3 | [Upstream](https://github.com/ormastes/simple-caret-suite) |
| Simple ERP | Simple ecosystem | `erp` | E2 | [Upstream](https://github.com/ormastes/simple-erp) |
| Simple Media Editor | Simple ecosystem | `creative-suite` | E1 | [Upstream](https://github.com/ormastes/simple-media-editor) |
| Celeste | Reference | `game` | E1 | [Upstream](https://www.celestegame.com/) |
| Python extension for VS Code | Reference | `editor-extension` | E2 | [Upstream](https://marketplace.visualstudio.com/items?itemName=ms-python.python) |
| Checkout | Reference | `ci-action` | E1 | [Upstream](https://github.com/actions/checkout) |

## Original application domains

Retain these legacy IDs and August 2026 estimates for continuity. The current evidence and new profiles are tracked above.

| Application domain | Original estimate | Current registry |
|---|---:|---|
| A01 · Productivity and collaboration | 40% | unproven |
| A02 · Enterprise operations | 30% | unproven |
| A03 · Commerce, hospitality and travel | 24% | unproven |
| A04 · Education and training | 13% | unproven |
| A05 · Healthcare, clinical, biotech and pharma | 6% | unproven |
| A06 · Government, legal and public safety | 9% | unproven |
| A07 · Banking, insurance and capital markets | 18% | unproven |
| A08 · Logistics, supply chain, warehouse and postal | 18% | unproven |
| A09 · Consumer, home, social and personal software | 11% | unproven |
| A10 · Developer and software factory | 71% | source present |
| A11 · IT, cloud, security and managed operations | 26% | unproven |
| A12 · Media, creative and publishing | 11% | unproven |
| A13 · Games, XR and interactive simulation | 17% | unproven |
| A14 · Manufacturing and factory automation | 14% | unproven |
| A15 · Semiconductor design and fabrication | 25% | source present |
| A16 · Robotics and autonomous machines | 7% | unproven |
| A17 · Automotive and road mobility | 6% | unproven |
| A18 · Rail and mass transit | 3% | unproven |
| A19 · Ship, maritime, port and offshore | 4% | unproven |
| A20 · Submarine, AUV, ROV and deep ocean | 3% | unproven |
| A21 · Aircraft, helicopter, UAV and airport | 6% | unproven |
| A22 · Rocket, launch vehicle and launch site | 7% | unproven |
| A23 · Satellite, spacecraft and ground station | 8% | unproven |
| A24 · Deep-space probe, robot and habitat | 4% | unproven |
| A25 · Energy, utilities, nuclear, grid and battery | 5% | unproven |
| A26 · Mining, oil, gas, chemical and process industries | 4% | unproven |
| A27 · Architecture, civil, BIM and smart city | 7% | unproven |
| A28 · Agriculture, food and environment | 5% | unproven |
| A29 · Telecom, radio and network operator | 13% | unproven |
| A30 · Science, HPC, laboratory, Earth and astronomy | 29% | unproven |
| A31 · Safety-critical and mission systems | 20% | source present |

[Simply plan and tracker update](https://github.com/ormastes/simply/pull/32)

[Connectivity and catalog implementation progress update](https://github.com/ormastes/simply/pull/33)
