# Embedded, firmware and chip gap index

Baseline 2026-12-30 KST. Each row is a consolidated gap from the unpublished 2026-12-30 gap reports: embedded software (EG), firmware (FG), chips (CH) and the chip model work package. The owning repository tracks it in `doc/08_tracking/feature/feature_db.sdn`. Every row is planned; none is a claim of implementation. App features are in the [application portfolio](software_application_portfolio_plan.md).

| Gap | Feature | Phase | Owner | Tracking ID |
|---|---|---|---|---|
| CH01 | RV32IMAC and RV64GC ISA, privilege and trap correctness by profile | P0 | [simple-riscv](https://github.com/ormastes/simple-riscv) | FR-CHIP-1001 |
| CH02 | Named Linux or SimpleOS image boots to userspace on the Simply platform | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1002 |
| CH03 | Pipelined execution, counters and optional RVV with published measurements | P1 | [simple-riscv](https://github.com/ormastes/simple-riscv) | FR-CHIP-1003 |
| CH04 | Coherent SMP memory hierarchy with RVWMO ordering and ECC recovery | P1 | [simple-riscv](https://github.com/ormastes/simple-riscv) | FR-CHIP-1004 |
| CH05 | Power states, wake, suspend and resume with peripheral enumeration | P3 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1005 |
| CH06 | Bus fabric and register contracts with generated drivers and register maps | P0 | [simple](https://github.com/ormastes/simple) | FR-CHIP-1006 |
| CH07 | DMA, IOMMU and interrupt isolation with denied ranges and drain | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1007 |
| CH08 | JTAG debug and reproducible BSP with artifact and trace hashes | P0 | [simple-riscv](https://github.com/ormastes/simple-riscv) | FR-CHIP-1008 |
| CH09 | MCU profile with timers, watchdog, GPIO and serial peripherals on FPGA | P1 | [simple-riscv](https://github.com/ormastes/simple-riscv) | FR-CHIP-1009 |
| CH10 | Deterministic DSP, motor I/O and vector datapaths with cycle bounds | P2 | [simple](https://github.com/ormastes/simple) | FR-CHIP-1010 |
| CH11 | NVMe endpoint with admin and I/O queues enumerated by an unmodified Linux host | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1011 |
| CH12 | FTL and NAND lifecycle that recovers after media faults and power cuts | P1 | [simple](https://github.com/ormastes/simple) | FR-CHIP-1012 |
| CH15 | Packet data and management planes with queues, forwarding and switch tables | P2 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1013 |
| CH17 | Per-version standards declarations listing supported and unsupported operations | P1 | [simple](https://github.com/ormastes/simple) | FR-CHIP-1014 |
| CH18 | FPGA flow with CDC checks, timing closure and reproducible bitstream on a board | P1 | [simple-riscv](https://github.com/ormastes/simple-riscv) | FR-CHIP-1015 |
| CH19 | Licensed or reference media and communications interfaces smoke tested | P2 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1016 |
| CH20 | Board and HIL matrix with pin map, power and reset evidence | P1 | [simple-baremetal](https://github.com/ormastes/simple-baremetal) | FR-CHIP-1017 |
| CH22 | ASIC readiness flow with constrained STA, DFT, DRC and LVS signoff | P4 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1018 |
| CH23 | Accelerator driver, runtime and kernel tooling with measured performance | P2 | [simple](https://github.com/ormastes/simple) | FR-CHIP-1019 |
| CH24 | Wi-Fi client and access point MAC with scan, association, roaming and mesh | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1020 |
| CH25 | Radio PHY, RF and coexistence measurements in a controlled setup | P1 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1021 |
| CH26 | Wireless gateway control plane with bridging, DHCP and policy under client churn | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1022 |
| CH27 | Bluetooth Classic and LE controller and host with HCI and controlled pairing | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1023 |
| CH28 | BLE GATT and 802.15.4 MAC with timing, sleep and resume | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1024 |
| CH29 | Bluetooth audio path with LC3, clock recovery and underrun recovery | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1025 |
| CH30 | Thread, Matter and Zigbee commissioning and interoperability by profile | P2 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1026 |
| CH31 | UWB ranging, NFC, RFID and GNSS validated against known fixtures | P3 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1027 |
| CH32 | Sub-GHz and cellular profiles through approved reference radio setups | P2 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1028 |
| CH33 | DSP fixed and floating arithmetic checked for precision and frame deadlines | P1 | [simple](https://github.com/ormastes/simple) | FR-CHIP-1029 |
| CH34 | Analog audio and microphone stages with loopback noise and distortion checks | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1030 |
| CH35 | Digital audio endpoints for I2S, TDM, PDM, SoundWire, S/PDIF and USB audio | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1031 |
| CH36 | Framebuffer scanout with mode setting, planes and underflow handling | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1032 |
| CH37 | Panel timing, power sequence, scaling and color conversion on a named panel | P1 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1033 |
| CH38 | HDMI, DisplayPort, LVDS and SDI links with training and hotplug checks | P1 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1034 |
| CH39 | MIPI CSI-2 camera and DSI-2 display transport with error accounting | P1 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1035 |
| CH40 | Video codec and ISP hardware checked against reference vectors | P2 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1036 |
| CH42 | UART, SPI and RS-485 transfers verified by logic analyzer and reference peer | P1 | [simple-baremetal](https://github.com/ormastes/simple-baremetal) | FR-CHIP-1037 |
| CH43 | I2C, SMBus and I3C arbitration, recovery and in-band interrupts | P1 | [simple-baremetal](https://github.com/ormastes/simple-baremetal) | FR-CHIP-1038 |
| CH45 | CAN FD, CAN XL, LIN and FlexRay controllers with error recovery | P2 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1039 |
| CH46 | Industrial Ethernet and vehicle protocol timing with bounded deadlines | P2 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1040 |
| CH47 | USB Type-C, Power Delivery contracts and USB4 or Thunderbolt routing | P2 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1041 |
| CH48 | PCIe and CXL root, endpoint, switch and retimer roles with error recovery | P3 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1042 |
| CH49 | SATA and SAS links with AHCI, discovery, hotplug and DMA integrity | P2 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1043 |
| CH50 | SD, SDIO, eMMC and UFS drivers with boot, read, write and recovery | P2 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1044 |
| CH51 | DDR and HBM memory interface with scheduler, training and error injection | P3 | [simple-riscv](https://github.com/ormastes/simple-riscv) | FR-CHIP-1045 |
| CH52 | Disk servo and storage media control model with recovery checks | P3 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1046 |
| CH56 | Avionics, space, metering and biomedical interfaces verified with lab fixtures | P4 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-CHIP-1047 |
| CH57 | Touch, stylus, haptic and always-on wake control with timestamped input | P2 | [simple-os](https://github.com/ormastes/simple-os) | FR-CHIP-1048 |
| CHIP-MODEL | Versioned evidence receipt schema and chip kind catalog with reference traces | P0 | [simple](https://github.com/ormastes/simple) | FR-CHIP-1049 |
| EG05 | Embedded debugger, profiler and repeatable flash and reset lifecycle | P0 | [simple](https://github.com/ormastes/simple) | FR-EMB-1002 |
| EG07 | Driver SDK for buses, DMA and device mapping with observed recovery tests | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1009 |
| EG08 | USB host, device and hub transfers with class devices and reconnect | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1010 |
| EG09 | Physical Ethernet MAC and PHY traffic with network services and reconnect | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1011 |
| EG12 | HMI panel showing exact frames and playing known audio with measured latency | P2 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1018 |
| EG15 | Release packages publish provenance, license manifest and image integrity receipt | P0 | [simple](https://github.com/ormastes/simple) | FR-EMB-1001 |
| EG16 | Safety and compliance evidence with independent qualification per profile | P4 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-FW-1019 |
| FG01 | Installable freestanding SDK with startup, ABI, linker and board packs | P0 | [simple](https://github.com/ormastes/simple) | FR-FW-1001 |
| FG02 | Staged boot with bounded loading, handoff, low-power runtime and recovery | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1002 |
| FG03 | Real-time scheduling with measured IRQ-to-task timing and protection boundaries | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1004 |
| FG04 | Two-image AMP with owned memory, mailbox IPC and isolated reset | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1005 |
| FG05 | Emulator, RTL and device test system with separate evidence receipts | P0 | [simple-mllvm-qemu-rtl](https://github.com/ormastes/simple-mllvm-qemu-rtl) | FR-FW-1006 |
| FG06 | Durable storage data path with DMA buffers, integrity and restart recovery | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1007 |
| FG07 | Storage and fabric interfaces qualified per role, with error and reset paths | P2 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1008 |
| FG08 | Memory, SerDes and chiplet link training with lane telemetry and fallback | P3 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-FW-1014 |
| FG09 | Secure boot, device enrollment, signed update and recovery with test identities | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1003 |
| FG10 | Device telemetry, management sideband and auditable field operations | P2 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1013 |
| FG11 | Deterministic control and sensing against a synthetic plant with safe fallback | P1 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-FW-1016 |
| FG13 | Radio host stack and vendor module support with layer-specific qualification | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1012 |
| FG16 | Hard PHY, analog and external IP closure with characterized evidence | P3 | [simple-engineering](https://github.com/ormastes/simple-engineering) | FR-FW-1015 |
| FG17 | Clock, power, thermal and fan supervision with safe state and recovery | P1 | [simple-os](https://github.com/ormastes/simple-os) | FR-FW-1017 |

Overlapping gaps are merged into one row. The row description in the owning repository names the other gap ids.
