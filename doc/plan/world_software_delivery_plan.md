# World software delivery plan

Baseline 2026-12-23 KST. This plan extends the [implementation map](implementation_map.md) and uses the existing catalog and evidence registry. [Delivery tracker](../../data/software_delivery_plan.sdn) · [Catalog seed](../../data/software_catalog_seed.sql) · [Evidence criteria](completion_criteria.md)

## Scope and status

The tracker has one row for each catalog kind plus explicit rows for specialized workflows. A general kind and a specialized workflow can legitimately report different grades. For example, an existing ERP sales workflow does not qualify country-specific tax, car repair, or a table kiosk. The tracker records the next verification event for every row. Planned profiles and product owners in this document are proposals.

| Grade | Evidence scope |
|---|---|
| E0 | Implementation unconfirmed for this row. |
| E1 | Plan, scaffold or relevant foundation. |
| E2 | Functional implementation is documented. |
| E3 | A recorded test or a narrowly scoped use case passed. |
| E4 | A workflow ran through a clean installation of the shipped artifact on a declared target. |
| E5 | Required workflows, recovery, interoperability and performance gates passed on the declared matrix. |

Work states are independent. `unassessed` means the audit could not establish scope evidence. `not_started` is used for a defined new work package whose requested workflow was unestablished at the baseline. `planned` denotes a named existing roadmap commitment. `in_progress`, `evidence_pending` and `qualified` denote implementation, pending promotion evidence and accepted qualification respectively. An older audit percentage or a marketplace listing never advances a grade.

The existing 77 subject nodes and 110 external/reference and ecosystem software records remain catalog data. The tracker supplements the three tables without altering their identities. `subjects` → `software_kinds` → `software_products` remains the catalog join. The work package filter connects a delivery record to one or more existing kinds and keeps each profile testable.

## Related delivery and data plans

The [Ubuntu and common userland feature and quality matrix](userland_feature_and_quality_matrix.md) tracks command, library and app coverage. The [GNU command baseline](../../data/userland_coreutils_baseline.tsv) records the first per-command scope. The P0 inventory expands it to pinned installed Ubuntu profiles.

Full planning documents: [world software master plan](world_software_master_plan.md) · [software application portfolio](software_application_portfolio_plan.md) · [engineering, factory and physical emulation](engineering_factory_and_physical_emulation_plan.md) · [medical applications](medical_application_development_plan.md) · [shared infrastructure, APIs and repositories](shared_infrastructure_api_and_repository_plan.md).

The [connectivity, firmware, and gateway plan](connectivity_firmware_and_gateway_plan.md) adds 16 work packages for Wi-Fi, Bluetooth, USB, Type-C/PD, USB4/Thunderbolt and OPNsense-style router/firewall features. The [implementation progress database plan](software_implementation_progress_db_plan.md) defines a fourth catalog table for kind, repo, implementation state and scoped quality. The current tracker includes 101 kind rows and 72 specialized work packages, with 31 packages marked not started. The December 23 baseline included 62 work packages. Ten userland profiles were added on December 24.

## Reconciled existing work

| Area | Reusable implementation or result | Evidence boundary and next test |
|---|---|---|
| Toolchain | RC.82 lists four qualified bootstrap target variants. | Zero Developer SDK packages qualified in the inspected snapshot. Prove SDK-LINUX on a clean host with actual bundled SPM, build and test. [Downloads](https://ormastes.github.io/simply/downloads/) |
| SimpleEMU/NVMe | September 1 host controller/NAND Slice B receipts, a historical scalar RV32 QEMU firmware smoke, SimpleEMU machine/backend source and a separate small RV32I GHDL lane. | Preserve historical scope. Reproduce same-source native closure and independently prove ISA/dynamic translation/timing, hybrid/full RTL, FPGA and board runs. Use explicit executor, payload, timing and target dimensions because historical F3–F5 labels vary. [SimpleEMU](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simpleemu_unified_emulator_nvme_riscv_test_infra_plan.md) · [First increment](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/nvme_emu_first_increment_plan.md) · [Firmware build status](https://github.com/ormastes/simple/blob/release/1.0.0/examples/09_embedded/simpleos_nvme_fw/fw/BUILD_STATUS.md) |
| Game and engineering physics | Game engine collision source and hardening plan, common scene and audio facilities. | Share units, jobs, artifacts and rendering. Numerical engineering validation, solver accuracy and HIL are distinct from game replays. [Game physics](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/app/game_engine/collision_physics_plan.md) |
| Medical | A05 and universal application, image and geometry donors. | Four distinct data paths are administration, research volume analysis, synthetic mesh visualization and any separately governed clinical evaluation. Work starts with fictional or approved research fixtures. [Wave 9](implementation_map.md#wave-9--algorithmically-and-regulatorily-deep-domains) |
| Commerce | Existing restaurant mock checkout, ERP per-line tax/posting, payment interfaces, and Tiny WM kiosk work. | Distinguish generic kiosk, table-order checkout, terminal qualification, provider wrappers, QR and each locale. Do not use a general rate or dev connector as country coverage. [ERP operator guide](https://github.com/ormastes/simple-erp/blob/main/doc/07_guide/erp_server.md#limits) · [Payment API status](https://github.com/ormastes/simple-payment/blob/main/doc/05_design/payment_public_api_decision.md) |
| Notes, calendar, mail, chat, music | Obsidian MCP source, Planner and Office/Mail models, Caret messaging, and reusable MIDI, audio and mixer components. | Independent evidence for vault editing/reopen, schedule recurrence, installed client sync, multi-user chat and MIDI-to-export. [Universal plan](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/app/universal_platform/simple_universal_software_infrastructure_plan_2026-12-08.md) |

## Shared API and repository ownership

- **Simple SDK** owns proposed `DocumentPortV1`, `WorkflowPortV1`, `SchedulePortV1`, `GeometryPortV1`, `VolumePortV1`, `ScenePortV1`, `SimulationPortV1`, `DevicePortV1`, `JobPortV1`, and `MediaPortV1` contracts. The contracts are proposed. Reuse current APIs and keep typed IDs, revisions, units/frames, provider support and a bounded lifecycle explicit. Reuse SDK library, plugin and SFFI boundaries.
- **SimpleOS, SimpleEMU, Simple QEMU and Simple RISC-V** own the OS/device, emulator engine, external runner/oracle, and RTL/board providers respectively. The canonical firmware source stays in Simple pending a proven split. The same RISC-V payload is required only across compatible later target lanes.
- **Simple IDE** hosts workbench profiles. **Simple ERP** owns invoices, inventory, ledger and tax posting. **Simple Restaurant** owns orders and the table user flow. **Simple Payment** owns tender state and the regional gateway/terminal adapters. **Simple Media Editor** owns its media project and DAW UX. Notes/vault tooling and Caret own their established product surfaces.
- **simple-engineering** and **simple-medical** are consumers and domain owners; both repositories exist and hold no code yet. Reuse the SDK first. Move a profile into its repository when package ownership, API boundary and installed tests justify it. Every domain owns its canonical validation and data model.
- **Simply** owns the status tracker, catalog crosswalk and display. Domain repos own tested artifacts, scenario fixtures and receipts. Publish provenance, target, backend, date and bounds. Keep technology integration and runtime support separate from production qualification.

## Delivery order and gates

| Phase | Main work | Evidence |
|---|---|---|
| P0 | Linux SDK and common release receipt | Exact archive installs and an external build/test runs on a clean host. |
| P1 | Shared workbench/document/job/device boundaries, old emulation retests, OS and content-tool slices | Two consumers, scoped provider compatibility and replayable fixtures. |
| P2 | Mechanical CAD and factory simulation, automotive service and workshop tools, table kiosk, US/KR tax/payments, research volume and administrative prototypes | End-to-end fictitious or fixture workflow with independently checked outputs and recovery. |
| P3 | Vehicle CAD profiles, solver validation, target profiles, eight additional markets, advanced imaging and media, USB-C/USB4 dock and radio coexistence profiles | Per-product API, artifact, jurisdiction/target, and quality receipts. Scope the eight markets before admission. |
| P4 | Weather research replay, wider industrial/hardware and regulated evaluation, optional receivable factoring | Scope-specific baselines and approvals where required by the domain, supported release gate and audited controls. |

- [x] Reconcile the old catalog, current named workspaces, older physical emulation plans and retained scoped results in the delivery tracker.
- [ ] Confirm owners and proposed contract shapes with two consuming code paths each.
- [ ] Validate tracker IDs, allowable states and evidence before projecting delivery rows into the live site. Import reviewed repo, target, state and grade observations into the fourth table.
- [ ] Link product-owned SSpec and clean-install receipts. Keep failed and expired results visible.
- [ ] Add intake/checklist pages for currently unmapped LCC subjects and maintain dated source snapshots.

The published site continues to use its existing registry and proof pipeline until the tracker projection has its own checks. The tracker is a dated planning baseline with repository evidence. It can advance only after an owner links a test or corrects the scope with evidence.
