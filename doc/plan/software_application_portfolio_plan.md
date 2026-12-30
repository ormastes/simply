# Software application portfolio

Planning baseline 2026-12-30 KST. This portfolio prepares **49 software families and 56 detailed profiles** with roles for existing repositories, candidate owners and verifiable feature scopes. The [implementation map](implementation_map.md) and [shared infrastructure plan](shared_infrastructure_api_and_repository_plan.md) define the current ecosystem. The [world software delivery plan](world_software_delivery_plan.md) tracks existing evidence.

## Repository and evidence policy

- Simply owns the catalog, plan links and evidence. Product repositories own code, tests and installable releases. Existing app entries keep their owner and ID until migration criteria are met.
- A candidate module should begin with a named owner, normal app entry point, a declared data/provider boundary and one testable feature. Use a separate repository when lifecycle or distribution requires it.
- Scope releases by app, target, source revision, exact artifact and fixtures. Record install, workflow, recovery, compatibility and measured limits. Qualify each app in a suite independently.
- Use existing implementation and scope evidence in the [delivery tracker](../../data/software_delivery_plan.sdn). Proposed APP IDs identify preparation work. Add accepted delivery scope to the tracker when it has an owner and testable evidence.
- P0 prepares core SDK, Office and shared services. P1 prepares collaboration, creative, business and operational tools. P2 prepares specialized products using their own reference fixtures. P3 prepares domain-specific applications and acceptance.

## Application families

| App ID | App or infrastructure | Phase | Proposed ownership | Feature scope |
| --- | --- | --- | --- | --- |
| APP-OS | System and desktop workbench | P0 | Extend simple-os and simple-browser | Install and recover one guest, desktop/input and service storage; define x86-64 then RISC-V target board profiles. |
| APP-CLOUD | Private cloud and workload control | P0 | Extend simple-caret-suite / orchestrator and simple-os | Versioned lease, image provenance, resource quotas, network and storage attach, workload restart and audited remote install. |
| APP-DEV | Developer workbench and package tools | P0 | Extend simple, simple-ide, simple-caret-suite and simple_registry | IDE debug, build/test, package lockfiles, extensions, hermetic CI and traceability across a clean SDK. |
| APP-GPU | Accelerated compute SDK | P1 | Extend simple GPU backend and simple_cuda_example | Shared tensor and stream APIs, CPU/accelerator numeric parity, memory transfers, profiling and bounded runtime fallback. |
| APP-AI | Model serving and AI workbench | P1 | Extend slang and simple-caret-suite | Model registry, quota/tenant admission, offline inference, versioned evaluation, resumable jobs, tool approvals and model observability. |
| APP-EDGE | Edge vision, robotics and autonomy lab | P2 | [simple-app-robotics](https://github.com/ormastes/simple-app-robotics): simulated robot and world model, sensor replay and labelling. Solver and scene donors stay in simple-engineering; automotive testbench APP-EDGE-01 stays with simple-engineering and simple-os. | Scene/world, timestamped sensor replay, ROS-style adapter boundaries, simulator/firmware integration and data labeling. |
| APP-DOC | Simple Word | P0 | Extend simple-ide / Simple Office | Structured editing, pagination, styles, footnotes, DOCX/ODT preservation, comments, track-changes authoring and draft recovery. |
| APP-SHEET | Simple Calc | P0 | Extend simple-ide / Simple Office | Formula dependency engine and recalculation, CSV/XLSX/ODS, charts, real pivots, validation and locale-aware formatting. |
| APP-SLIDE | Simple Slides | P0 | Extend simple-ide / Simple Office | PPTX/ODP master/theme support, placeholders, layer order, speaker mode, transitions and PDF export. |
| APP-MAIL | Simple Mail and Calendar | P1 | Extend simple-ide / Simple Office | OAuth provider adapters, IMAP/SMTP, calendar invite lifecycle, timezone, local search, offline queue and retry. |
| APP-NOTES | Office companion apps | P1 | Extend simple-ide / Simple Office | Separate Notes, Forms, Base, Planner and Publisher profiles using shared Office store, editor UI and import/export. |
| APP-COLLAB | Team collaboration and workspace | P1 | [simple-app-collaboration](https://github.com/ormastes/simple-app-collaboration): channels, meetings, shared drive and portal, with Office and Caret adapters. Editors and agent rooms stay where they are. | Chat channels, meeting room setup, workspace drive, permissions, simultaneous document edits and conflict resolution. |
| APP-PDF | PDF workbench and document approval | P1 | Extend simple-ide / document and PDF workspace | Parse/render/mark up PDFs, fill forms, OCR with source coordinates, verify accessibility, integrate an external signature provider. |
| APP-MEDIA | Creative workbench | P1 | Extend simple-media-editor with Drawable and Simple IDE | Raster masks and layers; vector paths; scene/timeline; non-destructive video/audio; cross-app asset references and exports. |
| APP-GAME | Game tools and runtime | P2 | Extend simple_game and existing game repos | 2D/3D asset/scene editor, input, save, controller, repeatable multiplayer sync and accessibility. |
| APP-SEARCH | Search, geodata and routing | P2 | [simple-infra-search](https://github.com/ormastes/simple-infra-search): ingest, places, tiles and query service. Index, ranking and geo maths stay in the SDK; simple-browser gets an adapter. | Structured ingestion, query/filters, ranking, map tiles, POI index, routing and offline updates. |
| APP-DATA | Data, analytics and process workbench | P1 | Extend simple-spostgre; prepare independent analytics modules | Transactions, query and index compatibility, ETL/CDC, table lineage and permissions, metadata, dashboards, ontology and process traces. |
| APP-FLOW | Workflow and connectors | P1 | [simple-infra-workflow](https://github.com/ormastes/simple-infra-workflow): designer, connector catalog and durable runner. The engine stays in the SDK; simple-erp and simple-caret-suite keep their own flows. | Versioned low-code workflows, typed connector scopes, approval state, durable retry and replay, evidence export. |
| APP-OBS | Telemetry and operations insight | P0 | Extend Simple and Caret instrumentation | Metrics, logs and traces, event schemas, span context, collection/backpressure, redaction and resource budgets. |
| APP-OPS | IT service and fleet desk | P1 | Extend simple-caret-suite / orchestrator; prepare ITSM module | Service catalog, CMDB assets, incident/change/ticket flows, endpoint inventory, operator approval and audit. |
| APP-NET | Managed network and access gateway | P1 | [simple-infra-network-management](https://github.com/ormastes/simple-infra-network-management): versioned policy, deploy/verify/rollback and site telemetry. OS network services stay in simple-os. | Versioned routing/firewall policy, DNS, site telemetry, authenticated overlay and recovery using established providers. |
| APP-SEC | Defensive security operations | P1 | [simple-app-security-console](https://github.com/ormastes/simple-app-security-console): defensive event intake, correlation, investigation and approved response, with endpoint/provider adapters. | Endpoint inventory, defensive event intake, correlation, alerts, investigator timeline and human-approved response in lab. |
| APP-ID | Identity, consent and secret access | P0 | Extend Caret and Simple infrastructure with existing trusted providers | Federate sign-in, scope access, consent lifecycle, provider-backed secrets storage, key lifecycle and audit contracts. |
| APP-CRM | CRM, support and campaign desk | P1 | Extend simple-erp / business and Caret connections | Contacts/deals, consent, support queue and SLA, campaign segments, deduplication and follow-ups. |
| APP-ERP | Simple ERP and accounting | P0 | Extend simple-erp and simple-ubs | Multi-entity chart and ledger, purchase/sales, returns/credits, tax adapter boundaries, inventory and manual reconciliation. |
| APP-TAX | Country tax and e-invoice packs | P1 | Prepare versioned jurisdiction packs under simple-erp | Country, taxpayer type and effective date in each pack; rounding, credit corrections, issuer adapters and certified schemas as applicable. |
| APP-HR | People, payroll and workforce desk | P1 | Prepare HR SaaS modules in simple-erp family | Employee permissions, time/shift/leave, payroll preview, approvals and jurisdiction-configured deductions. |
| APP-SCM | Supply chain and logistics workbench | P2 | [simple-app-logistics](https://github.com/ormastes/simple-app-logistics): carriers, customs, landed cost and shipment exceptions. Stock, allocation, replenishment and planning profile APP-SCM-01 stay in simple-erp. | Inventory snapshots, allocation, replenishment, carrier adapter, landed cost, customs docs and shipment exception handling. |
| APP-PAY | Payment and financial services sandbox | P1 | Extend simple-payment with isolated banking/credit profiles | Payment intent/refund, reconciliation, settlement adapter, double-entry subledger and sandbox profiles for accounts, credit and portfolios. |
| APP-INS | Insurance policy and claims profile | P3 | [simple-app-insurance](https://github.com/ormastes/simple-app-insurance): policy, pricing and claim rules. Ledger stays in ERP; the workflow runner is simple-infra-workflow. | Versioned policy and quote, premium scenario inputs, claim lifecycle, payout approval and explainable assumptions. |
| APP-RETAIL | Retail commerce, POS and ordering | P1 | Extend simple-restaurant, simple-payment and simple-erp | Catalog, checkout, POS offline queue, inventory, receipts, returns and payment reconciliation. |
| APP-MARKET | Vertical listings and marketplace | P2 | [simple-app-marketplace](https://github.com/ormastes/simple-app-marketplace): listing feeds, moderation and lead routing. Shares commerce components and the search service. | Listing import, feed validation, geosearch, moderation, availability and reservation lead routing. |
| APP-TRAVEL | Travel, stays and booking | P2 | [simple-app-travel](https://github.com/ormastes/simple-app-travel): itineraries, fares and distribution adapters. Holds stay in the SDK enterprise booking component. | Availability/quote/hold, change/cancel/reschedule, itinerary, policy, refunds and approved distribution adapters. |
| APP-LEGAL | Legal case and knowledge workbench | P3 | [simple-app-legal](https://github.com/ormastes/simple-app-legal): matter permissions, calendar, billing limits and research. Editors stay in Office; ledger stays in ERP. | Case permissions, matter calendar, time and billing, trust-ledger integration, source-linked legal research, export. |
| APP-HEALTH | Health operations, records and imaging | P2 | Extend simple-medical; isolate imaging modules | Patient scheduling, audit/consent, FHIR adapter, safe DICOM import/viewer, synthetic patient records and reconciliation. |
| APP-GOV | Public service and records portal | P3 | [simple-app-public-services](https://github.com/ormastes/simple-app-public-services): service catalog, eligibility, retention and assisted path. Shares the workflow service. | Case/service request, evidence attachment, identity trust boundary, retention policy and accessible assisted path. |
| APP-CAD | Mechanical CAD and CAM | P1 | Extend simple-engineering / Partdown | Sketch constraints, parametric solid operations, assemblies, tolerances, STEP interoperability, associative drawings and CAM preview. |
| APP-BIM | BIM, civil and geospatial design | P2 | Extend simple-engineering; use a dedicated BIM module | IFC entities and units, georeferenced models, clash/checklist, model quantities, view sheets and loss reports. |
| APP-PLM | Product data and lifecycle management | P2 | [simple-app-plm](https://github.com/ormastes/simple-app-plm): part revisions, change control and ERP hand-off. CAD stays in simple-engineering. | Versioned documents, part structures and units, release/approval, role-based change notices, effectivity and ERP handoff. |
| APP-SIM | Engineering simulation workbench | P2 | Extend simple-engineering solver workbench | Import meshes, model units/boundaries, job queue, deterministic result manifests, convergence checks and result visualization. |
| APP-EDA | Electronic design workbench | P2 | Extend simple-engineering with simple, simple-riscv and simple-mllvm-qemu-rtl | Schematic/PCB, HDL and verification, synthesis, timing report, physical design, analog simulation and signoff import each get independent paths. |
| APP-FACTORY | Industrial HMI, historian and production flow | P2 | [simple-app-industrial](https://github.com/ormastes/simple-app-industrial): equipment, tags, alarms, historian, batch and HMI. The virtual cell and simulation adapter stay in simple-engineering. | Historian, alarms, equipment and batch state, simulation adapter, industrial protocol roles and operator audit. |
| APP-HOST | Managed deployment and integration kit | P2 | Extend simple-caret-suite installation and migration profiles | Environment inventory, import adapters, idempotent migration, signed-source package provenance and handover checklist. |
| APP-COMMS | Communications API and messaging gateway | P2 | [simple-lib-communications](https://github.com/ormastes/simple-lib-communications): provider adapters, templates and quotas. The channel port and ledger stay in the SDK. | Per-channel adapters, consent and templating, delivery receipt/event replay, quotas and outbound message approval. |
| APP-TRANS | Translation, speech and localization | P2 | [simple-app-localization](https://github.com/ormastes/simple-app-localization): glossary, translation memory, XLIFF and workbench. Model serving stays in slang. | Language packs, glossaries, text/document round-trip, captions, timestamps and optional speech providers. |
| APP-EDU | Learning and classroom workbench | P2 | [simple-app-learning](https://github.com/ormastes/simple-app-learning): courses, enrolment, grading and progress. Forms stay in simple-ide. | Enrollment, lesson modules, practice, accessibility, progress reports and privacy-separated classroom identities. |
| APP-WEB | Website builder and forms | P1 | [simple-app-web-builder](https://github.com/ormastes/simple-app-web-builder): blocks, themes, publishing and rollback. The renderer stays in simple-browser; the Forms app in simple-ide. | Reusable accessible blocks, preview, themes, publishing history, forms and data export. |
| APP-IOT | Connected device gateway and manager | P2 | Extend simple-os, simple-baremetal and Caret agents | Device enrollment and schema, streamed measurements, offline buffers, remote inventory, signed update integration and redacted logs. |
| APP-PUBLISH | Content library, subscriptions and streaming | P2 | Extend simple-media-editor and simple-browser; prepare publisher module | Asset catalog/metadata, subscriptions, access rules, captions and standard streaming with adaptive playback. |

## Repository groups and names

- Group rule: a repository whose code other repositories import is `lib`; one that other repositories call as a service is `infra`; anything else is `app`.
- Slug: `simple-<group>-<name>`, which is also the package id. A future organization would use `<group>-<name>`. Existing repositories keep their names.
- Catalog groups: `app` is listed under Applications, `lib` under Libraries & Examples and `infra` under Systems & Hardware, the closest of the five fixed groups for operated services.
- These 18 repositories are planning repositories. All are private for now, so their links open only for people with access. No code, release or registry package is claimed for them. Each one keeps its planned features as open rows in its own `doc/08_tracking/feature/feature_db.sdn`.

| Repository | Group | Families | Visibility | Scope |
| --- | --- | --- | --- | --- |
| [simple-app-collaboration](https://github.com/ormastes/simple-app-collaboration) | app (Applications) | APP-COLLAB | private | Planned team workspace with channels, meeting rooms, a shared drive and a portal. |
| [simple-app-industrial](https://github.com/ormastes/simple-app-industrial) | app (Applications) | APP-FACTORY | private | Planned HMI and historian with alarms and batch states for simulated equipment. |
| [simple-app-insurance](https://github.com/ormastes/simple-app-insurance) | app (Applications) | APP-INS | private | Planned synthetic policy, pricing and claims workflow for study and review. |
| [simple-app-learning](https://github.com/ormastes/simple-app-learning) | app (Applications) | APP-EDU | private | Planned classroom workbench with courses, enrolment, attempts, grading and progress reports. |
| [simple-app-legal](https://github.com/ormastes/simple-app-legal) | app (Applications) | APP-LEGAL | private | Planned case and knowledge workbench using fictional matters only. |
| [simple-app-localization](https://github.com/ormastes/simple-app-localization) | app (Applications) | APP-TRANS | private | Planned translation workbench with glossaries, translation memory, XLIFF and captions. |
| [simple-app-logistics](https://github.com/ormastes/simple-app-logistics) | app (Applications) | APP-SCM | private | Planned workbench for carriers, customs documents, landed cost and shipment exceptions. |
| [simple-app-marketplace](https://github.com/ormastes/simple-app-marketplace) | app (Applications) | APP-MARKET | private | Planned vertical listings with feed import, location search, moderation and lead routing. |
| [simple-app-plm](https://github.com/ormastes/simple-app-plm) | app (Applications) | APP-PLM | private | Planned product data and change control with release hand-off to ERP. |
| [simple-app-public-services](https://github.com/ormastes/simple-app-public-services) | app (Applications) | APP-GOV | private | Planned public request and records portal using mock requests only. |
| [simple-app-robotics](https://github.com/ormastes/simple-app-robotics) | app (Applications) | APP-EDGE | private | Planned simulated robotics lab with world models, sensor replay and data labelling. |
| [simple-app-security-console](https://github.com/ormastes/simple-app-security-console) | app (Applications) | APP-SEC | private | Planned defensive console for event intake, correlation, alerts and investigation in a lab. |
| [simple-app-travel](https://github.com/ormastes/simple-app-travel) | app (Applications) | APP-TRAVEL | private | Planned travel reservations with itineraries, fares, changes, refunds and distribution adapters. |
| [simple-app-web-builder](https://github.com/ormastes/simple-app-web-builder) | app (Applications) | APP-WEB | private | Planned website builder with accessible blocks, themes, preview, publishing and rollback. |
| [simple-infra-network-management](https://github.com/ormastes/simple-infra-network-management) | infra (Systems & Hardware) | APP-NET | private | Planned service for versioned network policy with deploy, verify, rollback and site telemetry. |
| [simple-infra-search](https://github.com/ormastes/simple-infra-search) | infra (Systems & Hardware) | APP-SEARCH | private | Planned search service for structured ingestion, queries, map tiles, places and offline routes. |
| [simple-infra-workflow](https://github.com/ormastes/simple-infra-workflow) | infra (Systems & Hardware) | APP-FLOW | private | Planned service with a visual workflow designer, a connector catalog and a durable runner. |
| [simple-lib-communications](https://github.com/ormastes/simple-lib-communications) | lib (Libraries & Examples) | APP-COMMS | private | Planned library of mail, SMS and chat provider adapters with templates, quotas and receipts. |

## Embedded, firmware and chip gaps

The [gap index](embedded_firmware_and_chip_gap_index.md) lists each embedded, firmware and chip gap with its owning repository and tracking ID.

## Shared logic

The [shared component design](https://github.com/ormastes/simple/blob/release/1.0.0/doc/03_plan/app/universal_platform/simply_portfolio_shared_components.md) assigns each shared mechanism an owner. In short:

- A component used by two or more repositories lives in the Simple SDK (the default) or in a `lib` repository.
- An app repository never imports another app or `infra` repository. They exchange versioned records, files or service calls.
- A `lib` repository imports only the SDK and other `lib` repositories. The app entry point chooses the provider adapter.
- Each domain owns its rules; shared code owns the mechanism, such as posting, hold, transition and retry.
- A repository that finds a missing shared function files it with the owner instead of adding a local copy.

## Standalone app and target profiles

| Profile ID | Application or target | First acceptance |
| --- | --- | --- |
| APP-OS-01 | Desktop and server target profiles | Boot fresh guest, start service after reboot, open desktop app (desktop target) and compare written file after recovery. |
| APP-OS-02 | Mobile platform profile | Reproduce target boot to a reference mobile shell, persist one setting and capture suspend/restart evidence per device. |
| APP-DEV-01 | IDE | Open sample, resolve a symbol, set breakpoint and install/disable one extension across a restart. |
| APP-DEV-02 | Forge, CI and package registry | Accept a small project from clean checkout, run SSpec and install the verified build in a clean client. |
| APP-MAIL-01 | Simple Calendar | Read accepted recurring invite in two time zones, move a single instance and reconcile both clients. |
| APP-NOTES-01 | Simple Notes | Restore a previous note revision without losing its attachment or searchable title. |
| APP-NOTES-02 | Simple Base | Enforce a relationship, filter a query and export a report from a clean sample database. |
| APP-NOTES-03 | Simple Forms | Submit both a valid response and an invalid field case, then compare exported rows and redacted fields. |
| APP-NOTES-04 | Simple Planner | Move an assigned task, derive dependencies and prove changes survive restart. |
| APP-NOTES-05 | Simple Publisher | Export a two-page booklet and verify page dimensions, text overflow and supported font embedding. |
| APP-COLLAB-01 | Teams and meetings | Join a lab call from two clients and send private/team messages under leave and reconnect. |
| APP-COLLAB-02 | Shared drive and coauthoring | Edit concurrently from two users, rejoin offline, compare document snapshots and verify external sharing revocation. |
| APP-PDF-01 | PDF editor | Compare known annotations, OCR text and form data after save/reopen. |
| APP-PDF-02 | Document approval | Complete a test-provider envelope, verify receipt display and detect an altered test file. |
| APP-MEDIA-01 | Raster and photo editor | Edit reference image, export expected controlled pixels and re-open layer state. |
| APP-MEDIA-02 | Vector and design editor | Round-trip supported SVG curves with stable geometry and identical render bounds. |
| APP-MEDIA-03 | Scene and animation editor | Import and edit a licensed scene, sample animation at fixed times and compare render reference. |
| APP-MEDIA-04 | Video editing | Edit a test sequence and compare frame timings, captions and audio sync after export. |
| APP-MEDIA-05 | Motion and compositing | Render a reference composition and independently compare output at designated frames. |
| APP-MEDIA-06 | Audio editing | Mix two known sample tracks, check gain/length with fixture and export WAV. |
| APP-DATA-01 | Transactional SQL service | Replay expected DB answers and durably confirm a committed write after restart. |
| APP-DATA-02 | Warehouse, BI and process explorer | Load a test event log, reproduce metrics and explain one process variant across data versions. |
| APP-OPS-01 | Fleet and IT service management | Reconcile one test asset across endpoint restart and approve a related change with a traceable record. |
| APP-ERP-01 | Accounting office | Close a synthetic accounting period and reconcile two entities and an intercompany reversal. |
| APP-ERP-02 | Inventory and production planner | Post an order, reserve materials, receive a production batch and reconcile remaining stock. |
| APP-TAX-01 | Jurisdiction packs | For any planned country promotion, use synthetic data and authority test/schema proof for invoice and correction. |
| APP-HR-01 | HCM and payroll | Approve one synthetic pay run with traceable rules, then revoke an old role and verify no retained access. |
| APP-SCM-01 | Planning and forwarding profiles | Re-plan after a synthetic capacity constraint and reconcile a mock declaration correction. |
| APP-PAY-01 | Merchant gateway | Send duplicate test receipts, reverse once and reconcile one movement. |
| APP-PAY-02 | Core banking and portfolio lab | Check deposit, accrual and reversal against fixture balances. |
| APP-RETAIL-01 | Simple Restaurant and retail POS | Complete a test order in offline mode, then replay and receive exactly one payment/stock update. |
| APP-HEALTH-01 | Clinic operations and records | Schedule, reschedule and export test records with a consent and access receipt. |
| APP-HEALTH-02 | Imaging workbench | Load a synthetic series and validate selective access and displayed metadata. |
| APP-CAD-01 | 2D drafting and reviews | Round-trip a supported DXF and verify dimension lengths and PDF sheet bounds. |
| APP-CAD-02 | Mechanical modeling and assembly | Change a dimension, regenerate assembly and BOM, compare supported STEP in an independent reader. |
| APP-CAD-03 | CAM simulation | Import fixture stock and detect test collisions in simulation with recorded tool/path parameters. |
| APP-BIM-01 | BIM and construction review | Compare quantities and area across two synthetic model/PDF revisions. |
| APP-PLM-01 | PDM and change control | Release a revision and verify BOM uniqueness under duplicate handoff delivery. |
| APP-SIM-01 | CAE and multiphysics | Reproduce a known beam/thermal reference result within its declared numerical tolerance. |
| APP-EDA-01 | PCB and schematic | Run a DRC on an open PCB and compare exported netlist with independent reader. |
| APP-EDA-02 | HDL simulation and verification | Run testbench against an open RTL design and publish matching waveforms/assertion results. |
| APP-EDA-03 | Digital implementation and timing | Generate netlist and timing for an open reference and validate them independently against fixture constraints. |
| APP-EDA-04 | Analog design and SPICE | Simulate a reference circuit and compare a declared waveform with an independent solver. |
| APP-FACTORY-01 | HMI and historian | Replay one virtual line shift and observe expected alarm, acknowledge and recovery receipts. |
| APP-EDGE-01 | Automotive integration testbench | Replay synthetic service traffic, verify diagnostic event and reproduce boot/rollback state in isolated fixtures. |
| APP-TRAVEL-01 | Passenger reservation profile | With a simulated provider, rebook and cancel a reservation, then verify inventory and event consistency. |
| APP-SEC-01 | Defensive endpoint and security event console | Detect controlled fixture event, open case and record approved provider response with trace provenance. |
| APP-NET-01 | Industrial network monitoring | Collect event sequence from a simulated industrial cell and verify role audit and expected alarm. |
| APP-HOST-01 | Migration verification | Replay synthetic transactions into a second environment and compare fields, side effects and audit. |
| APP-NOTES-06 | Diagramming and process maps | Open a flowchart, move a process node and validate connector geometry, labels and exported vector bounds. |
| APP-NOTES-07 | Professional project scheduling | Recalculate a project after a dependency and calendar change and match expected dates and float. |
| APP-COLLAB-03 | Team portal and content library | Restrict one test page to a group, index an approved file and prove access changes propagate to a second client. |
| APP-CRM-01 | Sales and support desk | Convert one test lead, then link an order and route a support case to a second agent. |
| APP-CRM-02 | Campaign manager | Preview a campaign, suppress an unsubscribed fixture account and reconcile test delivery receipts. |
| APP-SIM-02 | Plant design and model-to-material review | Check a virtual equipment revision against the bill of materials and drawing tag list. |
| APP-TRAVEL-02 | Central reservation and distribution | Use the simulated inventory interface to trace one offer through hold, fulfill, amend and revoke. |

## Catalog routing

Use an existing kind when it already describes the scope, add a scoped work package when a parent kind is too broad, and keep repository presence and evidence grade distinct. Potential work packages include office coauthoring, PDF signatures, country tax e-invoices, core banking, insurance, travel reservations, PDM, imaging, industrial historian and carrier communications. [Catalog seed](../../data/software_catalog_seed.sql) · [Completion criteria](completion_criteria.md)
