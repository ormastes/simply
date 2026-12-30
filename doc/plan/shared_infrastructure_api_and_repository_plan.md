# Simply shared infrastructure, APIs, and repository plan

**Final planning baseline · December 23, 2026 KST**

Keep one Simple SDK and compatible product repositories. Share time, documents, geometry, scene/rendering, volume data, jobs, device access, and verification primitives. Product owners retain business and domain semantics. Simply owns the index and evidence links. The names ending in `PortV1` below are **proposed contracts** unless a source explicitly establishes a current interface.

The existing architecture is the starting point. The Universal Software Infrastructure plan already joins typed command facades, a reusable GUI/workbench and shared media/geometry owners. The two-phase split places source ownership with the product and cuts over callers after qualification. The plugin inventory already identifies different host-specific plugin ports. Preserve their call paths and add the smallest common metadata and conformance layer needed for reuse. [Universal infrastructure plan][universal] · [Simply implementation map][map] · Split-plan baseline (unpublished) · Plugin inventory (unpublished)

## Architecture and dependency direction

```mermaid
flowchart TD
    U["Product UI, CLI, service"] --> D["Domain workflow and policy"]
    D --> P["Versioned SDK contracts"]
    P --> R["Pure algorithms and runtime"]
    P --> A["Selected provider adapter"]
    A --> X["OS, device, solver or external API"]
    D --> E["Workflow evidence and catalog"]
    A --> E
```

| Layer | Owns | Reuse boundary |
|---|---|---|
| Simple compiler, runtime and SPM | Language execution, package resolution, ABI, tested toolchain artifacts | Product repos consume a versioned SDK. Bootstrap and developer SDK are separate release roles. |
| Shared SDK primitives | Types, units/time, resource handles, scheduler primitives, documents, geometry, math, media, rendering and low-level ports | Keep algorithms pure where practical. Keep host bindings behind SFFI/provider adapters. |
| Domain modules | Medical records and research profiles, engineering models, cell and manufacturing policy, ERP ledger, checkout, note semantics | Call shared capabilities and own domain validation, format mappings and acceptance criteria. |
| Presentation and integration | Native, web, TUI, headless CLI, import/export, approved integrations | Share typed actions and views. Keep product-specific UI and each protocol adapter in its owning repo. |
| Evidence and ecosystem | Project/subject/kind/product IDs, provenance, target matrix, qualification receipts and generated site | Remain downstream of sources. Catalog assertions require linked evidence. |

**Source of truth.** One authoritative owner per concern. ERP owns journal entries and stock movements. The payment library owns provider tender state. The restaurant owns a table order. Engineering owns authoritative CAD and simulation revisions. A rendering mesh, PDF, diagnostic import, medical preview or derived report is a projection with input revision references. A workflow can reference several owners and use a process manager with recorded compensations when an external step fails.

## Interface inventory and adoption order

Each signature is a contract sketch. Names and value shapes should be frozen with two consuming workflows, tested under applicable runtime profiles, and then linked in Simply.

| Proposed interface | Operation surface | Data and reliability contract | First adopters and current donor |
|---|---|---|---|
| `DocumentPortV1` | Open, read revision, apply edits, save, export | Stable document and revision IDs, optimistic revision checks, atomic commit and reversible schema migration. Preserve unknown metadata and sharing boundaries. | Notes and report exports. Start with Markdown/document owners in Simple IDE/Office. |
| `WorkflowPortV1` | Create work item, claim/assign, transition, query, cancel | State machine owned by product, actor context, idempotency key, reason, audit references. Ordered per aggregate. Recover from interrupted side effects through persisted outbox. | ERP work order, shop repair order, research/admin task. Existing ERP/Caret work and event components. |
| `SchedulePortV1` | Create/expand recurrence, query availability, reschedule | Zoned calendar values plus explicit DST ambiguity policy, occurrence identity and conflict state. | Planner and resource booking/repair. Real-time scheduling uses monotonic deadlines through runtime facilities. |
| `GeometryPortV1` | Load or create geometry, edit by revision, tessellate and measure | Units, frame and tolerance explicit. Stable entities and typed failures. Exact geometry and render meshes have separate fidelity metadata. | CAD/fixture assembly and synthetic medical mesh visualization. Existing Simple scene and mesh donors cover basic authoring. |
| `VolumePortV1` | Inspect volume metadata, query tiles/slices, write derivative | Immutable volume descriptor and chunk handles, explicit axes/units and reference frame, provenance for transforms, bounded cancellation and access. | Research CT/MRI phantom and engineering scalar field visualization. DICOM is a medical-profile adapter. |
| `ScenePortV1` | Compose scene, pick and render, request viewport readback | Representation uses stable IDs, declared frame and backend caps. Record color space, coordinate transform and supported features. | IDE, Media Editor, CAD viewer and medical viewer. Reuse current render and compositor owners. |
| `SimulationPortV1` | Describe run, validate inputs, step or submit, checkpoint, collect results | Declared solver and fidelity, fixed/randomized seed policy, units, time domain, tolerances, diagnostics, convergence and measured result. Domain profiles supply separate correctness oracles. | Game physics, engineering solvers, factory virtual cell, emulation adapters. |
| `DevicePortV1` | Describe capabilities, bind declared profile, read events, release | Narrow typed handles and bounded queues, timestamp/sequence provenance, explicit unsupported states. Physical state-changing operations remain profile-controlled. | SimpleOS input/display, emulated cell/device, authorized read-only service diagnostics. Static drivers for firmware. |
| `JobPortV1` | Enqueue, progress, cancel, checkpoint, collect artifacts | Bound resources and queue lifespan, explicit cancellation and retry, immutable input/output references, exact provider/target receipt. | Render/export, scientific solve, build and emulation. No I/O on a real-time callback path. |
| `MediaPortV1` | Inspect, decode/read, stream or render, encode/write | Typed timing, negotiated formats, bounded buffers, declared provider/licensing provenance, sealed output with independent readback. | DAW, game audio, browser playback and kiosk media. Reuse audited media, audio and timing components. |
| ERP money, tax and payment boundaries | Quote tax, post invoice, authorize or reconcile tender | Integer minor units or explicit decimal precision, jurisdiction and effective date, provider version, idempotent posting, token references and reconciliation IDs. | ERP, restaurant POS, table kiosk, and optional receivables factoring workflow. Map tax and payment providers separately. |
| Evidence receipt schema | Bind input, artifact, target, test, result and benchmark | Stable kind/work-package IDs, immutable source and artifact references, target/ABI/provider, test and outcome, date and scoped limits. | SSpec, SPipe, Simply catalog and SDK release qualification. Reuse existing receipts and project-proof pipeline. |

### API shape and compatibility

- **One value boundary.** Common typed IDs, `RevisionId`, `ArtifactRef`, `Unit`, `FrameId` and time domains cross products. Avoid an all-purpose domain record. Version profile-specific schemas separately, such as engineering assembly constraints versus research image metadata.
- **Explicit lifetime and transport.** For pure Simple builds, prefer static typed calls. For native plugins, use a versioned SFFI/C boundary with negotiated capabilities and opaque handles. For worker and service adapters, specify messages and bound resource use. Design `nogc`, async and no-allocation providers where the runtime target requires them.
- **Separate observation from action.** A research viewer can inspect a volume. A workshop can view authorized diagnostic exports. A digital twin can replay a scenario. Physical control, live transactions, clinical use and provider credentials require product-specific admission and release evidence.
- **Co-simulation and interfaces.** Preserve world/model unit and time boundaries. Keep FMI at the co-simulation adapter, STEP at engineering interchange, OPC UA at the industrial integration edge, DICOM and FHIR in approved medical profiles, and payment/filing protocols in their regional providers. [FMI][fmi] · [OPC UA][opc] · [STEP][step]
- **Versioned packaging.** Pin minimum and tested Simple SDK, contract and package versions. Check skipped capabilities and dependency closure before activation. Add compatibility adapters for legacy callers, verify consumer builds, then remove frozen duplicates through the two-phase repository split.
- **Conformance and failure.** Test cold install, duplicate requests, missing providers, degraded targets, interrupted writes, version mismatches, cancellation, resource exhaustion and independent output verification. Record units, expected tolerances and original fixtures. Receipts for one provider or workload apply to that declared scope.

## Repository ownership

| Repository or proposed profile | Authority | Things it consumes or supplies |
|---|---|---|
| [ormastes/simple][core] | Compiler, interpreter, loader, stdlib, mandatory runners, SPM client, shared typed ports and their tests | Releases the SDK; supplies compatibility shims, reusable libraries and canonical NVMe firmware until a separate cutover has evidence. |
| [ormastes/simply][simply] | World software seed, delivery tracker, legacy crosswalk, project catalog, site and qualification links | Publishes data and reads package manifests/receipts owned by others. |
| [ormastes/simple-os][os] | Kernel, boot/platform providers, HAL, device management, kiosk image and target-level receipts | Implements device/presentation adapters on supported OS targets. |
| [ormastes/simple-mllvm-qemu-rtl][emu] and [ormastes/simple-qemu][qemu] | SimpleEMU execution backend work and QEMU fixture/runner integration, respectively | Select external QEMU and native/emulation engines through adapters with separate provenance. |
| [ormastes/simple-riscv][riscv] | RISC-V RTL, board support, hardware simulation and hardware qualification | Supplies SoC and board profiles and scoped evidence. |
| [ormastes/simple-ide][ide] | Workbench, editors, Notes/Planner/Mail/Office product surface | Hosts engineering and medical profiles through typed commands, docking, diagnostics and rendering contracts. |
| [ormastes/simple_obsidian_tools][obs] | Obsidian interoperability and vault MCP adapter | Reuses Notes document and vault semantics where shared; continues to support external Markdown vaults. |
| [ormastes/simple-media-editor][media] and [ormastes/simple-browser][browser] | Their product models, GUI, composition/playback and quality gates | Share SDK media/scene and OS display/input providers. |
| [ormastes/simple-caret-suite][caret] | Agent workbench, orchestration, messaging, SCV/DevHub product integration | Reuses editor, workflow, provider metadata and evidence tooling. |
| [ormastes/simple-erp][erp], [ormastes/simple-restaurant][restaurant] and [ormastes/simple-payment][payment] | Ledger and localization, ordering/kiosk UX, and tender/provider integrations, respectively | Share money/identities/events. Expose independently testable interfaces for stock, order, tender and reconciliation. |
| [ormastes/simple_registry][registry] | Registry admission policy and index | Accepts released packs via authorized publication. An approved source route is independent of a production binary channel. |
| [ormastes/simple-engineering](https://github.com/ormastes/simple-engineering) (early source) | CAD and domain authoring, validated solver models, factory planning, shop repair connectors | Start with external SDK consumer fixtures and IDE profile. Publish a package only when a clean install, separate owner and package boundary are proven. |
| [ormastes/simple-medical](https://github.com/ormastes/simple-medical) (early source, fictional data only) | Administrative and research profile policies, provenance and authorization, DICOM/FHIR adapters and medical evidence | Begin offline with synthetic/public evidence and shared viewer/geometry/provider contracts. Clinical scope is a separate governed track. |
| App repositories (planning): [simple-app-collaboration](https://github.com/ormastes/simple-app-collaboration), [simple-app-industrial](https://github.com/ormastes/simple-app-industrial), [simple-app-insurance](https://github.com/ormastes/simple-app-insurance) (private), [simple-app-learning](https://github.com/ormastes/simple-app-learning), [simple-app-legal](https://github.com/ormastes/simple-app-legal) (private), [simple-app-localization](https://github.com/ormastes/simple-app-localization), [simple-app-logistics](https://github.com/ormastes/simple-app-logistics), [simple-app-marketplace](https://github.com/ormastes/simple-app-marketplace), [simple-app-plm](https://github.com/ormastes/simple-app-plm), [simple-app-public-services](https://github.com/ormastes/simple-app-public-services) (private), [simple-app-robotics](https://github.com/ormastes/simple-app-robotics), [simple-app-security-console](https://github.com/ormastes/simple-app-security-console), [simple-app-travel](https://github.com/ormastes/simple-app-travel), [simple-app-web-builder](https://github.com/ormastes/simple-app-web-builder) | Domain rules and application entry points for their families | Consume SDK ports and `lib` repositories; exchange versioned records, files or service calls with other apps. |
| Library repository (planning): [simple-lib-communications](https://github.com/ormastes/simple-lib-communications) | Provider adapters, templates, quotas and receipts | Imported by applications; consumes the SDK channel port and ledger. |
| Service repositories (planning): [simple-infra-network-management](https://github.com/ormastes/simple-infra-network-management), [simple-infra-search](https://github.com/ormastes/simple-infra-search), [simple-infra-workflow](https://github.com/ormastes/simple-infra-workflow) | Workflow, search and network-management services | Called by applications as services; build on SDK engines and maths. |

Scope, visibility and boundaries of the planning repositories are listed under [Repository groups and names](software_application_portfolio_plan.md#repository-groups-and-names).

## Build, publish and promote

| Milestone | Work | Acceptance |
|---|---|---|
| **P0 — SDK** | Produce and qualify the Linux x86-64 SDK, SPM, SCV, build/test runners and external project fixture. | Exact archive, clean host, pinned dependency and a completed build/run/test receipt. |
| **P1 — Shared interfaces** | Freeze the first cut of document, work item, scene, job and device contracts against existing consumers. Pin SimpleEMU providers and the firmware fixture. | SDK and two independent consumer paths agree on behavior, errors and post-restart results. Every tier records a target and artifact. |
| **P2 — First product paths** | Build a table-order fixture, automotive repair work order, factory simulated workflow, part/fixture CAD round trip, research CT/MRI viewer and a virtual-instrument mixdown. | End-to-end scenario through the shipped entry point with independent readback and recoverable failure tests. |
| **P3 — Domain depth** | Extend mechanical/thermal/fluid/acoustic solvers, vehicle profiles, supported payment routes, additional markets and bounded medical-research capabilities. | Per-domain conformance and limits, provider review, exact output and performance budgets. |
| **P4 — Platform qualification** | Physical board/cell gates, production locale suites, wider OS/browser and toolchain targets, specialized products and reviewed clinical exploration. | Support matrix includes artifact, profile, environment, mandatory tests and held targets. |

Use a provider substitution check wherever one consumer ships with more than one backend. Keep evidence histories immutable, distinguish expired and failed results, and validate catalog references before generating the site. A release promotes the exact artifact that passed its gate. The first clean-host SDK workflow remains the common dependency for product qualification. [Downloads][downloads] · [Simply completion criteria][criteria]

[universal]: https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/app/universal_platform/simple_universal_software_infrastructure_plan_2026-12-08.md
[map]: https://github.com/ormastes/simply/blob/main/doc/plan/implementation_map.md
[fmi]: https://fmi-standard.org/
[opc]: https://reference.opcfoundation.org/
[step]: https://www.iso.org/standard/84300.html
[core]: https://github.com/ormastes/simple
[simply]: https://github.com/ormastes/simply
[os]: https://github.com/ormastes/simple-os
[emu]: https://github.com/ormastes/simple-mllvm-qemu-rtl
[qemu]: https://github.com/ormastes/simple-qemu
[riscv]: https://github.com/ormastes/simple-riscv
[ide]: https://github.com/ormastes/simple-ide
[obs]: https://github.com/ormastes/simple_obsidian_tools
[media]: https://github.com/ormastes/simple-media-editor
[browser]: https://github.com/ormastes/simple-browser
[caret]: https://github.com/ormastes/simple-caret-suite
[erp]: https://github.com/ormastes/simple-erp
[restaurant]: https://github.com/ormastes/simple-restaurant
[payment]: https://github.com/ormastes/simple-payment
[registry]: https://github.com/ormastes/simple_registry
[downloads]: https://ormastes.github.io/simply/downloads/
[criteria]: https://github.com/ormastes/simply/blob/main/doc/plan/completion_criteria.md

[Simply plan and tracker update](https://github.com/ormastes/simply/pull/32)
