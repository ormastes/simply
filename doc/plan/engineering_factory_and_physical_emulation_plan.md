# Simple engineering, industrial automation, and physical simulation plan

**Final design proposal · December 23, 2026 KST**

Build one engineering workbench with profiles for general CAD/CAE, road-vehicle design, civil aviation, commercial ships, factory engineering, and electronics. Build the automotive service workflow on Simple ERP. Share geometry, device boundaries, model execution, assets, workflow, and evidence where their contracts fit. Keep product-specific models and numerical acceptance rules with their domain owners.

The smallest production sequence is a CAD assembly with a known load case, then a simulated factory cell driven by an ERP order. Those workflows exercise different parts of the shared platform and can advance independently after the artifact, units and workflow contracts are stable. The existing engineering roadmap supplies the Wave 6 science and CAD dependencies, the Wave 7 industrial vertical, and the Wave 10 civil-vehicle composition model. [Simply implementation map][map] · [Universal Software Infrastructure §12–13][universal]

## Evidence and planned software

The companion delivery tracker uses CAD-BASE, CAD-CAR, CAD-AIR, CAD-SHIP, CAR-REPAIR, FACTORY-DESIGN, FACTORY-OPS, EDA-CHIP, SIM-GAME, and individual SIM-* evidence rows. Tests on current donor source and tests of a new product scope are separate.

Baseline inspected on December 23 uses Simply `d5d68fe`, Simple release `38b17c1` and Simple RISC-V `9465fb3`. Simply currently maps I31–I36 to planned suites. A15 has a mapped RTL unit suite and a limited named simulator path. An adjacent component or an emulator receipt does not promote a whole engineering application. Grades are **0 unconfirmed, 1 foundation, 2 implemented, 3 scoped test, 4 installed workflow, 5 qualified**. The work state describes the stated target workflow. A grade on a supporting component is noted separately where useful. Parent-grade evidence does not advance the new specialist workflow. [Capability registry][registry] · [Test mapping][tests] · [RISC-V status][riscv]

| Software or workflow | Grade and work state | Evidence and production scope | Reference products and standards |
|---|---|---|---|
| General mechanical CAD and assemblies | **1 · planned** | Existing scene, mesh and workbench code can serve presentation. The CAD plan calls for exact dimensional sketches, constraints, tolerances, B-rep and STEP/IGES. Sketch solver, revisioned assemblies and independent round-trip gate still need implementation evidence. | [FreeCAD][freecad], [Open CASCADE Technology][occt], [NIST STEP analyzer][step] |
| Road-vehicle CAD/CAE profile | **0 · not_started** | A17 is a roadmap domain. First workflow is an original non-safety-critical road-vehicle service-access housing. Capture design parameters, packaging envelope, mass, attachment interfaces, BOM and revisioned export. | [FreeCAD][freecad], [NIST STEP analyzer][step] |
| Civil aircraft CAD/CAE profile | **0 · not_started** | A21 is a roadmap domain. Start with a civil cabin layout and non-flight-critical enclosure, with independently checked clearances, part identity and mass properties. A later airframe solver profile has its own validation contract. | [OpenVSP][openvsp], [FreeCAD][freecad] |
| Commercial vessel CAD/CAE profile | **0 · not_started** | A19 is a roadmap domain. First workflow imports or creates a civilian example hull, checks geometry quality, compares a basic hydrostatic result with an independent reference, and exports the revision. | [FreeCAD Ship Workbench][ship] |
| Automotive repair and workshop operations | **0 · not_started** | ERP’s documented stock, quoting, invoicing and audit functions support the design. No opened vehicle-to-work-order service workflow was evidenced. Scope includes inspection, parts and labor estimates, customer approval, read-only diagnostic import, repair-reference links, QA, and reconciliation. | [Tekmetric][tekmetric], [Mitchell 1 ProDemand][prodemand], [NHTSA vPIC][vpic] |
| Factory design, CAM and production planning | **0 · not_started** | Simply names CAD/CAM, PLM and industrial workflow foundations. Define plant layout, process and fixture designs, machine and buffer capacity, offline CAM review, revisioned work instructions and maintenance. No evidence was located for this combined workflow. | [FreeCAD][freecad], [Siemens Plant Simulation][plant], [NIST digital twins][nist] |
| Factory MES, HMI/SCADA and cell twin | **1 · planned** | Wave 7 defines the ERP → MES → controller → inspection → inventory/accounting cycle and targets simulation, hardware-in-the-loop (HIL) and equipment adapters. ERP documents a running small-company application. The cell/MES workflow needs dedicated evidence. | [OPC UA companion specifications][opc], [Eclipse 4diac][fourdiac], [NIST digital twins][nist] |
| PCB schematic/layout and electronic simulation | **1 · planned** | I34 includes schematic, PCB and SPICE. Goals include symbol/footprint validation, editable board revisions, rule-check reports, manufacturing export, and a low-risk circuit simulation profile. The reviewed work lacks an end-to-end board-design receipt. | [KiCad][kicad] |
| Digital RTL verification and physical design | **3 · evidence_pending** | The separate RISC-V README identifies GHDL as the verified route for its handwritten RV32I core. The scoped grade applies to that RTL lane. Simulator → synthesis → placed/routed educational design, STA, verification, and physical-board evidence need separate receipts. | [GHDL][ghdl], [OpenROAD Flow Scripts][openroad] |
| Mechanics and multibody simulation | **1 · planned** | Wave 6 calls for rigid, soft and engineering solvers. The game plan documents engine source and historical regression work. Adopt a mechanical reference case, units and parameter provenance, and validation by load case before using a solver for engineering claims. | [Project Chrono][chrono], [Elmer FEM][elmer], [OpenModelica][modelica] |
| Structural, thermal, fluid and acoustic simulation | **1 · planned** | I32/I34 name ODE/PDE, thermal, fluids, acoustics, FEA/CFD and co-simulation. Start with a separate case for each solver and record its mesh, time step, boundaries and tolerances. The catalog’s mapped verification remains planned. | [Elmer FEM][elmer], [Code_Aster][aster], [OpenFOAM][foam], [FMI][fmi] |
| Weather and environmental simulation | **0 · not_started** | Atmospheric and ocean modeling and an Earth digital twin are in the roadmap. Start with a historical research hindcast, archived reference observations, a replayable configuration and a reproducible result report. | [WRF][wrf], [METplus][met], [netCDF][nc] |
| Original games and interactive physics | **2 · in_progress** | Game physics source and development plans exist. Carbon plans Coin Garden 2D and Sky Steps 3D. A production game fixture verifies its own replay, feel, event and frame budgets. | [Simple game master plan][game], [Collision physics plan][collision], [Godot documentation][godot] |

### Mechanical design and engineering data

- **CAD document.** Store project, revision, component and occurrence IDs, typed dimensions, unit system, coordinate frame, material revision, tolerance policy and constraint graph. Keep provider-specific topology handles scoped to the geometry revision. Preserve semantic labels, BOM links and author edits across save/reopen. Report ambiguous subshape references after edits for resolution. Exchange model geometry and supported metadata through qualified STEP profiles, with explicit unsupported-field reports.
- **Manufacturing and engineering design.** Bind manufacturing fixtures, layout, process plans, work instructions, assembly steps, CAM job inputs, quality points and maintenance schedules to design and BOM revisions. Derive simulation meshes, collision proxies or rendering meshes through versioned transforms. Keep the original CAD system of record attached to exported results.
- **Road, civil air and commercial marine profiles.** Reuse the same workbench interactions, inspection, document model and export facade. The vehicle profile owns dimensions, assembly checks, domain terms and admissible load-case definitions. Model verification, isolated benchmark agreement and regulated release evidence have separate scopes.
- **Design for factory operation.** Start with a layout planner for stations, buffers, fixtures and inspection areas. Add process routing, calendars, estimated cycle times, work-in-process and maintenance. Compare alternative layouts in discrete-event simulation. Offline CAM reviews and equipment-approved posts have their own artifacts and qualifications.

### Automotive service application

Use Simple ERP accounts, customer, item, inventory, quotation, work-order and posting services. A service profile owns vehicle/variant identity, mileage, condition and inspection data, estimates, parts fitment metadata, maintenance history, source references and technician sign-off. Treat a VIN decoder such as vPIC as a market-scoped provider. Separate vehicle identity from repair-guidance licensing and VIN applicability. Keep repair references as licensed links with source, revision, guidance scope and fitment confirmation. The tool presents reference provenance and captures operator decisions.

**First workflow.** Intake a synthetic vehicle → import a recorded read-only diagnostic result → record inspection findings and photos → quote parts/labor → capture approval → issue work order and reserve parts → record completion and QA → create invoice and reconcile stock/posting. The initial artifact uses a synthetic fault record and fixture catalog. Its adapter reads and normalizes observations. It leaves vehicle configuration and modification functions outside the contract. Separate quotes, accepted work, historical observations and approved repairs, with permissions and an audit record for each state transition.

**Evidence.** Fixtures cover ambiguous variant, part backorder, rejected quote, revision after approval, missing reference, duplicate callback, interrupted posting, and a returned part. QA includes a deliberate discrepancy between quote, stock movement and invoice, with one clear reconciliation outcome and no duplicate posting. Technical work relies on qualified personnel and licensed repair information.

### Simulation families and validation

| Family | First engineering workflow | Measures and validation |
|---|---|---|
| Mechanics | Small elastic beam, then an articulated teaching assembly | Analytical deflection and eigenfrequency comparisons, physical units, conserved quantities where applicable, mesh and time-step refinement. Check that frame, axis or unit mistakes are detected. |
| Heat | One-dimensional conduction, then steady heat flow in a civilian enclosure | Analytical or manufactured solution, energy balance, convergence, boundary provenance, dimensional checks and tolerances sized to intended use. |
| Fluids | Benchmark channel or cavity flow, then a factory ventilation study | Compare velocity and pressure profiles, enforce acceptable residuals, mass balance and mesh sensitivity. Track method, numerical precision and compute backend. |
| Acoustics | Simple enclosed cavity resonance | Compare natural frequencies and pressure field to analytical and independent results. Audio synthesis and playback can display results while acoustic validation stays with the solver. |
| Discrete-event factory model | Material, queues, capacity, failures and maintenance replay | Pin seeds and calendars. Compare independent hand-counted throughput/WIP outcomes and report variability. Reconcile one job and production trace with ERP/MES. |
| FMI co-simulation | Exchange a civil assembly’s mechanics and heat model through published ports | Validate supported FMI version, parameter units, stepping, event ordering and provider failure. Qualify each supported interface independently. |
| Weather | Historical public dataset ingest, model invocation or import, station/grid comparison and map | Pin dates, reference observations, version, domain and physics configuration. Report declared error metrics, regridding and missing-data behavior. Initial scope supports research replay. |

**Game and engineering share** vectors, transforms, spatial indexing, presentation, asset links, scene exchange, render workers, and a clock abstraction. The game runner owns fixed-step user interaction, responsiveness, deterministic replay and gameplay tolerances. The engineering profile owns solver settings, boundary conditions, numerical convergence, mesh refinement, tolerances, uncertainty and evidence. A game collision proxy can visualize an engineering case through a traceable adapter. Engineering scores come from the engineering benchmark and validated solver configuration.

### Factory cell data flow

```mermaid
flowchart TD
    E["ERP production order"] --> M["MES schedule and revision"]
    M --> S["Simulated cell"]
    M --> H["HIL fixture"]
    M --> D["Authorized device adapter"]
    S --> Q["Inspection and trace"]
    H --> Q
    D --> Q
    Q --> A["Inventory and ledger"]
```

ERP remains the authority for orders, inventory and ledger postings. MES owns production state, schedule and quality records. The factory profile owns cell layout, device maps, stamped recipe revisions and work instruction links. A simulation provider owns the virtual plant and failures. Operators can compare simulated versus recorded evidence. For production trials, use isolated and approved equipment under an authorized site process. Track time synchronization, abort, recovery and trace completeness independently for simulation, HIL and physical profiles.

**Factory acceptance.** Run an original teaching cell with order cancellation, inspection rejection, offline store-and-forward, device loss, restart, duplicate event delivery, and operator review. Confirm a complete order-to-serial-to-ledger trace. A second fixture changes layout and capacity with the same MES and ERP APIs. Read-only simulated telemetry starts earlier than live equipment integration. Source adapters and plans are recorded as such until a receipt names the exact deployed profile and evidence.

### Semiconductor acceptance

Deliver two independent verticals under common provenance:

1. **Board design.** Original benign sensor board fixture → schematic → board and checks → fabrication exchange files and BOM → reopen with independent structural validation. Pin included symbol and footprint versions. Compare exported connectivity and parts after reopening.
2. **Digital design.** A small educational RTL design → licensed lint and simulator → synthesis → timing and placed/routed artifacts → equivalence and verification report. Compare synthesis and route results on a pinned licensed educational PDK with reproducible constraints. GHDL/RISC-V provides a starting verification lane. Design verification, FPGA implementation, board execution and a fabrication-ready claim are tracked separately.

## Shared API and repository boundaries

The API names below are proposed. Use the shared infrastructure document for versioning, cancellation, errors, identity and receipt rules.

| Contract or component | Ownership | Responsibilities |
|---|---|---|
| `GeometryPortV1` | Simple SDK with an engineering provider | Typed frames, shape/tessellation views, revision-aware queries, affine transforms, bounded conversions. Engineering profile owns constraints, tolerances and persisted CAD identities. Candidate SFFI provider is OCCT, with pinned license and packaging requirements. |
| `SimulationPortV1` | Simple SDK with profile-specific providers | Submit a model, run and inspect a job, cancel, stream results, save checkpoints, and return a report. Engineering owns solver configuration, convergence and validation. Candidate providers include FMI, Elmer, OpenFOAM, OpenModelica and WRF. |
| `DevicePortV1` | Simple SDK and SimpleOS device adapters | Declare target capabilities and clock or transport context, read observations, and close resources. Domain profiles own permissions, target-specific semantics and admissible operation sets. Sim fixtures and provider-backed devices use explicit identities. |
| `WorkflowPortV1` | Simple SDK and domain service implementations | Stable command IDs, idempotent submits, snapshot/replay, and evidence links. ERP implements order, stock and ledger effects. Engineering and service profiles implement domain-specific state. |
| CAD/CAE, EDA, industrial and service profile models | [simple-engineering](https://github.com/ormastes/simple-engineering) (created 2026-12-25 KST, no code yet) with an ERP-hosted service integration | Own vertical app source, schema validation, fixture models, bridges and benchmarks. Start together to discover shared boundaries. Extract an independently released provider when ownership and lifecycle justify it. |
| Host interfaces and visualization | Existing [simple-ide][ide], [Simple release][simple] | Docking, projects, typed commands, revisioned assets, inspector, viewport and headless services. Export scientific results to assets with units and axis/frame metadata. |
| Core architecture and hardware | Existing [simple-riscv][riscv], [simple-os][os], and Simple core hardware plans | Own RTL/FPGA and OS drivers or test seams. Reference the legacy emulation and simulation work instead of copying its implementations into a CAD/industrial app. |
| Ledger and workflow integration | Existing [simple-erp][erp] | Own quotes, stock, ordering and accounting. Record an external domain reference and idempotency key for each posting. |
| Catalog and evidence | Existing [simply][repo] | Cross-reference I31–I36 and A14–A21, kind, product and scenario. Publish grade, work state, target and progress receipts independently. |

Contracts exchange IDs, model revisions, quantity and coordinate metadata, supported operations, asynchronous job and error state, and evidence references. A solver run records exact inputs and hashes, provider/version, backend, output/log references, performance scope and validation results. Keep imported jobs cancellable and resource-bounded. Store confidential engineering files and service data in the product’s controlled workspace and publish fixture evidence.

## Delivery stages and exit criteria

| Stage | Scope and first evidence | Dependency and exit |
|---|---|---|
| **E0 · Inventory and API** | Freeze current catalog IDs and baseline source. Confirm maintainers, licensed fixtures, SDK extent, supported hosts and provider compatibility. | Every workflow can be traced to an owner, dependency, fixture and acceptance result. Existing Simple SDK packages and repository-specific release receipts are the packaging authority. |
| **E1 · CAD and verified first solver** | Simple IDE and CLI share project state. Save/reopen a small constrained civil assembly, produce its BOM, independently read qualified STEP output, run a small structural or heat case. | Coordinate/tolerance and unsupported-feature tests, model revision linkage, import/export metadata checks, numerical reference, cancellation, and clean-host package smoke. |
| **E1 parallel · Automotive service** | Read-only diagnostics fixture → ERP quote and approved service task → parts reservation → QA → invoice. | A packaged headless workflow, provider provenance, variant and permission tests, restart and reconciliation tests. |
| **E2 · Factory design and twin** | Layout model and capacity replay; ERP order → simulated cell → recorded quality → stock and posting. | Reproducible process and device timestamps, accepted failure/recovery cases, repeatable accounting and discrete-event report. Maintain distinct simulator, HIL and approved equipment receipts. |
| **E2 parallel · EDA** | One PCB and one educational synthesizable RTL design. | Independent file and connectivity check for PCB. For RTL, source and constraints pinning and separately scoped equivalence, timing and target verification. |
| **E3 · Shared solver suite and profiles** | Mechanics, thermal, fluid and acoustic qualification. Civil road, aircraft and vessel design profiles. Historical weather replay. | Dataset and provider licensing, explicit matrices and error/uncertainty bounds. Shared inputs are reused across separate workflows. |
| **E4 · Installed workflow qualification** | Produce native package profiles and perform clean-host opening, full workflow, crash/recovery and upgrade checks on declared targets. | Grade each claimed entrypoint separately with exact receipts and workload performance. Demonstrate read-only or supervised modes where appropriate. |

### Acceptance receipt and performance

- Pin software commit, SDK and provider version, host and target, model and fixture digests, qualification commands and relevant settings. Attach measured output, scope, failure cases and known gaps.
- CAD measures semantic edit results, valid geometry and tolerance-aware volume/bounds/mass parity. Capture interaction p50/p95, rebuild time by model size, peak RSS, and STEP I/O size and time.
- Solvers measure error against a declared reference, residual/balance status, convergence curves, resource costs, time-to-solution and reproducibility. Set numeric thresholds from a reviewed fixture and accuracy requirement for that solver. Deliberately fail the fixture for a units or boundary mismatch.
- Factory measures sustained throughput, state/event ordering, backlog, recovery time, trace accuracy and accounting reconciliation by deployment tier. Automotive service measures document correctness, variant assignment, fixture-based diagnostic provenance and idempotent order/ledger behavior. Weather measures the declared forecast replay dataset with per-variable, lead-time and geography scope and independently readable outputs.

[map]: https://github.com/ormastes/simply/blob/d5d68feac75d2ca5fd623f359624529e46444986/doc/plan/implementation_map.md
[registry]: https://github.com/ormastes/simply/blob/d5d68feac75d2ca5fd623f359624529e46444986/data/registry.sdn
[tests]: https://github.com/ormastes/simply/blob/d5d68feac75d2ca5fd623f359624529e46444986/data/tests.sdn
[repo]: https://github.com/ormastes/simply
[simple]: https://github.com/ormastes/simple/tree/38b17c1fc9b01f38521dfb42b1e8a54c28bdf10b
[universal]: https://github.com/ormastes/simple/blob/38b17c1fc9b01f38521dfb42b1e8a54c28bdf10b/doc/03_plan/app/universal_platform/simple_universal_software_infrastructure_plan_2026-12-08.md
[riscv]: https://github.com/ormastes/simple-riscv/blob/9465fb3416e668b72d0db80268a6b4cff27a9714/README.md
[ide]: https://github.com/ormastes/simple-ide
[os]: https://github.com/ormastes/simple-os
[erp]: https://github.com/ormastes/simple-erp#status
[game]: https://github.com/ormastes/simple/blob/38b17c1fc9b01f38521dfb42b1e8a54c28bdf10b/doc/03_plan/app/game_platform/game_platform_master_plan.md
[collision]: https://github.com/ormastes/simple/blob/38b17c1fc9b01f38521dfb42b1e8a54c28bdf10b/doc/03_plan/app/game_engine/collision_physics_plan.md
[freecad]: https://www.freecad.org/features/
[occt]: https://occt3d.com/open-cascade-technology/
[step]: https://www.nist.gov/services-resources/software/step-file-analyzer-and-viewer
[openvsp]: https://openvsp.org/
[ship]: https://github.com/FreeCAD/freecad.ship
[tekmetric]: https://www.tekmetric.com/
[prodemand]: https://mitchell1.com/prodemand/
[vpic]: https://vpic.nhtsa.dot.gov/api/
[plant]: https://www.siemens.com/en-us/products/tecnomatix/plant-simulation-software/
[nist]: https://www.nist.gov/programs-projects/digital-twins-advanced-manufacturing
[opc]: https://opcfoundation.org/about/opc-technologies/opc-ua/ua-companion-specifications/
[fourdiac]: https://eclipse.dev/4diac/
[kicad]: https://www.kicad.org/
[ghdl]: https://ghdl.github.io/ghdl/
[openroad]: https://openroad-flow-scripts.readthedocs.io/en/latest/user/UserGuide.html
[chrono]: https://projectchrono.org/
[elmer]: https://docs.csc.fi/apps/elmer/
[modelica]: https://openmodelica.org/
[aster]: https://code-aster.org/en
[foam]: https://openfoam.org/
[fmi]: https://fmi-standard.org/
[wrf]: https://www.mmm.ucar.edu/models/wrf
[met]: https://dtcenter.org/software-tools/metplus
[nc]: https://www.unidata.ucar.edu/software/netcdf
[godot]: https://docs.godotengine.org/

## Wireless and peripheral firmware, USB, and gateway profiles

The SimpleOS D03 Wi-Fi manager has recorded fixture-level tests. A physical station driver and a no-OS module demonstration are separate milestones. D13 plans Bluetooth pairing, headset and HID. Start with one BLE HCI reference controller and one Simple no-OS GATT example over an existing controller/provider. Simple-owned BLE and Wi-Fi controller code get their own board and timing feasibility gates. The proposed routes record which image is built by Simple and which is supplied by the module vendor.

The SimpleOS USB stack already has xHCI, HID and mass-storage source. Its QEMU probe and physical host require separate receipts. Track an MCU USB device image, Type-C/PD controller behavior, and USB4/Thunderbolt dock/device-policy verification independently. Use revisioned supported hardware and record hotplug, reset, replug, suspend and release behavior. Extensions to device policy use the shared SimpleOS grant and driver boundaries.

OPNsense is the reference for the SimpleOS gateway profile. Start with isolated routed interfaces, stateful firewall, NAT, VLAN, DHCP/DNS and rollback. Keep VPN, shaping, multi-WAN and high availability in independent later profiles. The existing seed tests for F06/S11 do not establish an installed gateway receipt.

Use `DevicePortV1`, board/transport providers and the existing SimpleEMU replay model for deterministic scenarios. The radio, dock, buses and gateway product profiles retain separate artifact, lab topology and target reports. [Connectivity plan](https://github.com/ormastes/simply/blob/b9205e8b44c97c7ab3670d7467a5637d2efb9824/doc/plan/connectivity_firmware_and_gateway_plan.md) · [Implementation progress database plan](https://github.com/ormastes/simply/blob/b9205e8b44c97c7ab3670d7467a5637d2efb9824/doc/plan/software_implementation_progress_db_plan.md)

## Physical emulation, simulation, and hardware-in-the-loop audit

**Reviewed December 23, 2026 KST.** The September 1 SimpleEMU plan already defined the hardware emulation architecture. It complements Simply’s Wave 6 engineering simulation and Wave 7 factory plan. The two programs share clocks, schedules, trace formats and evidence tooling. Their numerical solvers, timing claims and hardware qualification remain domain-specific. Within the NVMe layering, **HIL** names the host-interface layer. In test stages below, **HIL** means hardware-in-the-loop. [Original SimpleEMU plan](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simpleemu_unified_emulator_nvme_riscv_test_infra_plan.md) · [Simply waves 6–7](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure)

### What the older work already decided

- Use one canonical NVMe source closure compiled for native host behavioral testing and the target. Different platform bindings can use separate providers. The later target tiers consume one exact target payload digest. The scalar RV32 reference is useful for instruction and boot coverage while the full no-allocation firmware port is integrated. [Same-source contract](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simpleemu_unified_emulator_nvme_riscv_test_infra_plan.md#8-canonical-same-source-nvme-firmware)
- Keep fidelity, scheduling and evidence separate. An experiment can select faster host behavior, deterministic device events, ISA execution, a timing model, hybrid/full RTL, FPGA or a named physical target. The execution receipt carries the mode, workload, target, image and artifact hashes, and timing basis. [Fidelity and scheduling](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simpleemu_unified_emulator_nvme_riscv_test_infra_plan.md#5-fidelity-ladder-fastest-to-silicon)
- Preserve semantic, bus and pin-level assertions through one SSpec scenario with target-specific projections. The earlier plan names the proposed **Simple Verification Artifact Pack (SVAP)**. It reuses SSpec and its existing evidence models, with added typed traces and comparisons when a real consumer needs them. Qualify every projected trace at its own scope. [SVAP workstream](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simple_riscv_production_dft_svap_plan.md)
- Freeze a common register/pin/protocol/memory representation only after a small end-to-end vertical slice. The existing hardware IR workstream is labelled **plan only**. A README or generator proposal is design evidence. [Hardware IR plan](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simple_hardware_ir_single_source_plan.md)

### What ran and what is still open

| Scope | Evidence status and limit | Event that advances it |
|---|---|---|
| **SSD controller and NAND emulation on a host** | **Host behavioral checks recorded.** The September 1 execution log reports NVMe controller Slice B passed 16 assertions, its SSpec wrapper passed two examples, and two negative-control mutations produced red results. It also records a typed NAND slot map and drift check. The controller exercised host commands against modeled media and tested retrieval and recovery behavior within that model. | Reproduce on a pinned current compiler with a retained test manifest. Add a second physical-media or controller model under the same firmware scenario contract. [Execution log](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/nvme_emu_first_increment_plan.md#7-execution-log-2026-09-01) · [Spec](https://github.com/ormastes/simple/blob/release/1.0.0/test/03_system/app/nvme_firmware/nvme_emu_media_slice_b_spec.spl) |
| **OS-less NVMe on RV32 and RV64** | **RV32 scalar smoke reported.** The firmware status records a July 25 direct RV32 QEMU smoke for the scalar reference. The old June silent-255 issue was marked resolved September 13, with an unrelated minimal OS boot result and no new full NVMe run in that issue. The current tree contains a managed RV32 live-check script. The production status still calls the full no-allocation firmware port pending and records a blocked RV64 direct-build lane. | Retest the scalar smoke using the admitted compiler/runtime, then separately boot an ELF built from the canonical no-allocation closure. Record ELF identity, serial verdict and an external completion observation. Keep the RV64 build and boot event separate. [Build status](https://github.com/ormastes/simple/blob/release/1.0.0/examples/09_embedded/simpleos_nvme_fw/fw/BUILD_STATUS.md) · [Resolved compiler issue](https://github.com/ormastes/simple/blob/release/1.0.0/doc/08_tracking/bug/native_build_rv32_baremetal_silent_255_2026-06-30.md) · [Current managed check](https://github.com/ormastes/simple/blob/release/1.0.0/scripts/check/check-nvme-rv32-minimal-live.shs) |
| **Owned SimpleEMU machine and CPU execution** | **Source and integration specs.** The separate `simple-mllvm-qemu-rtl` project exposes guest CPU decoders, shared IR, simulation hooks and RV32/RV64/hybrid integration specs. The older audit calls out a production gap in the bounded machine path, ELF loading, address dispatch and RTL elaboration. The December review did not rerun those tests. | Execute the same small admitted ELF against SimpleEMU and the external QEMU oracle. Compare normalized exits, architected state and device transactions. Publish supported capability flags with results. [Emulator repository](https://github.com/ormastes/simple-mllvm-qemu-rtl) · [Original source audit](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simpleemu_unified_emulator_nvme_riscv_test_infra_plan.md#3-current-state-audit) |
| **Hybrid and full RTL with live storage firmware** | **Script and testbench exist.** The managed GHDL script specifies a simulator verdict and explicit stop status. The old host-path results and the small RV32I GHDL core receipt cover narrower scopes. A current admissible same-payload storage-controller run covering the intended hybrid and full RTL modes was not established in this review. | Boot the admitted firmware into the named bench. Compare behavioral and RTL transactions, retain tool status and waveforms, and exercise independent negative controls. Report the hybrid and full-RTL lanes separately. [Firmware-in-loop script](https://github.com/ormastes/simple/blob/release/1.0.0/scripts/fpga/ghdl_rv32_nvme_fw_in_loop.shs) · [Workstream E](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/nvme_emulation_buildout_plan.md) |
| **FPGA/HIL and physical SSD** | **Reference materials and a separate small-core simulation.** The RISC-V repo reports GHDL coverage of the handwritten RV32I core, lists the ZedBoard files as historical bring-up assets, and labels other board constraints unverified. The firmware report bounds its demonstrated controller behavior to software models. | Qualify a declared FPGA board and target image first, then a segregated physical SSD lab setup. Record board and instrumentation revisions, timing limits and named functional/recovery campaigns. [RISC-V status](https://github.com/ormastes/simple-riscv) · [SSD production boundary](https://github.com/ormastes/simple/blob/release/1.0.0/examples/09_embedded/simpleos_nvme_fw/fw/PRODUCTION_STATUS.md) |
| **General QEMU platform runner** | **External runner and recorded reports.** Simple QEMU documents multi-architecture summaries and a runner example with externally supplied test artifacts. The SimpleOS showcase reports 0 live and 0 historical passes for its selected critical rows. A separate merged desktop PR reports a scoped QEMU/OVMF keyboard/render result. | Collect a small fresh receipt against a pinned SDK and target for each scenario. Preserve the runtime and artifact discovery result. [QEMU project](https://github.com/ormastes/simple-qemu) · [SimpleOS evidence](https://github.com/ormastes/simple-os/blob/main/EVIDENCE_SHOWCASE.md) · [Scoped desktop receipt](https://github.com/ormastes/simple-os/pull/83) |
| **Game collision and interactive physical previews** | **Implemented pieces and explicit hardening plan.** The older 2D/3D physics plan identifies competing world APIs, validation blockers and a continuous-collision pipeline gap. December’s game framework roadmap names 2D and 3D starter products and an installed-SDK playthrough gate. Any clinical or engineering solver requires its own benchmark evidence. | Qualify one 2D and one 3D installed workflow with an input replay, fixed-step collision assertions and a frame-time report. [Collision plan](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/app/game_engine/collision_physics_plan.md) · [Game master plan](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/app/game_platform/game_platform_master_plan.md) |
| **Engineering multiphysics, factory cell and weather** | **Roadmap, with implementation work still to establish.** Simply Wave 6 explicitly calls for ODE/PDE solvers, rigid/soft, thermal, fluids, acoustics, FMI and atmospheric models. Wave 7 defines a common simulated/HIL/physical factory cell. The reviewed plans supply scope and a factory end-to-end goal. I found no qualified reference results spanning that vertical, no general multiphysics validation suite, and no qualified weather workflow. | Start with analytic mechanical, thermal, fluid and acoustic fixtures, one recorded factory cell in simulation, and a separately validated atmospheric sample. Add clocked integration after individual model checks pass. [Engineering roadmap](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-6--complete-science-and-engineering-infrastructure) · [Factory roadmap](https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md#wave-7--complete-control-robotics-and-industry) |

### Reuse the old boundaries across engineering, games, factory, and firmware

| Shared boundary | Owner and contract | Domain responsibility |
|---|---|---|
| **Model identity, units and coordinate frames** | Shared Simple libraries own tagged quantities, transforms, stable object IDs, revisions, and content-hash attachment references. | CAD owns dimensional constraints, games own runtime approximations, scientific projects own mesh/material meanings and error bounds, and device profiles own register/bus semantics. |
| **Experiment, time and scheduled events** | Shared experiment API accepts an immutable run request, declared backend/target, seed or inputs, bounded time budget and cancellation. It returns a typed result, observations and provenance. Use the existing SimpleEMU design for machine-time scheduling and extend the generic contract from real consumers. | Games use fixed-step presentation tests. Continuous-time solvers own integration, convergence and stability. Factory co-simulation owns signal freshness and wiring. Firmware execution owns cycle/IRQ ordering. |
| **Adapters** | Use capability discovery, explicit time/step semantics, and a bounded checkpoint or restart protocol. Use FMI where external model exchange or co-simulation is required. Keep QEMU an external oracle. | A provider declares its supported model modes, accuracy, topology and target. It refuses unsupported claims. FMI model exchange and co-simulation are distinct provider modes. [FMI specification](https://fmi-standard.org/docs/3.0.2/) |
| **Evidence, traces and comparison** | SSpec/SPipe own scenario and receipt semantics. Reuse one immutable manifest with run settings, object hashes and tool/target provenance. Keep raw waveforms/result fields attached. | Firmware uses typed transaction and state assertions. Games use input/frame traces and deterministic state checks. Engineering uses analytic tolerances, conservation and convergence. Factories add ordered task and device events with explicit deadlines. |
| **Ownership** | `simple` evolves common schemas and SSpec/compiler support. `simple-mllvm-qemu-rtl` owns SimpleEMU engines and machine runtime. `simple-riscv` owns the hardware product. `simple-qemu` owns the external runner/oracle. | Retain canonical firmware in `simple` until its source/target closure is proven. Product repos own their sample workloads, operational use, and scenario qualification. Simply records links and quality evidence. [Original ownership split](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simpleemu_unified_emulator_nvme_riscv_test_infra_plan.md#11-product-boundary) |

**Resolve a historical naming mismatch before adding a dashboard gate.** SimpleEMU §5 calls F3 an ISA interpreter, F4 DBT and F5 an ISA timing model. Workstream E §4 used F3 for its machine-plane SFR stage, F4 for the interpreter and F5 for a QEMU system lane. Both use F6 for hybrid RTL. Keep the original label and report revision in historical evidence. New receipts identify the mode explicitly with dimensions such as firmware identity, executor, timing basis, device provider, and hardware target. Separately track the hardening plan’s C0–C6 controller certification sequence. A selected test may advance one dimension at a time. [SimpleEMU modes](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/simpleemu_unified_emulator_nvme_riscv_test_infra_plan.md#51-mode-definitions) · [Workstream E staging](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/nvme_emulation_buildout_plan.md#4-fidelity-ladder-f0-f9--staging) · [Controller hardening](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/hardware/nvme_ssd_firmware_hardening_design_plan.md)

[Simply plan and tracker update](https://github.com/ormastes/simply/pull/32)

[Connectivity and catalog implementation progress update](https://github.com/ormastes/simply/pull/33)
