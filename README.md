# 16550-Compatible UART on AMD FPGA

A Verilog implementation of a UART based on the software-visible register interface of the **16550 UART**, targeting an AMD FPGA and developed with **AMD Vivado** and **XSim**.

The project aims to receive serial data from a host PC, buffer it in a 16-byte receive FIFO, and transmit the received data back to the host through a 16-byte transmit FIFO.

> **Project status:** In progress. The register specification and internal bus timing are being prepared, and RTL development is underway. Simulation, FPGA implementation, and hardware results will be added as they are completed.

## Project goals

- Implement a 16550-style, software-visible register map.
- Support 16-byte receive and transmit FIFOs.
- Receive and transmit 8-bit serial data.
- Support no parity, even parity, and odd parity.
- Support one stop bit.
- Implement receive-data-available, transmitter-holding-register-empty, and receiver-line-status interrupts, with 16550 priority.
- Support loopback mode.
- Simulate the design and validate it on FPGA hardware.

## Planned feature scope

### Level 1 features

| Feature | Planned behaviour |
|---|---|
| Register interface | 16550 register offsets and DLAB-based register banking |
| Receive FIFO | 16-byte FIFO |
| Transmit FIFO | 16-byte FIFO |
| Data format | 8 data bits |
| Parity | None, even, or odd |
| Stop bits | One |
| Interrupts | Receive data available, transmitter holding register empty, receiver line status |
| Interrupt priority | According to the 16550 specification |
| Loopback | Supported |
| FIFO control | Enable, reset, and programmable receive trigger levels |

### Out of scope for this implementation

- DMA mode selection
- External modem-control pins (RTS, CTS, DTR, DSR, RI, and DCD)
- RS-232 line drivers

The MCR and MSR register entries are retained for the required register interface and loopback behaviour. Full external modem-control functionality is not part of the project.

### Optional extensions

The project description identifies the following as extensions beyond the Level 1 baseline:

- Two stop bits
- 5-, 6-, or 7-bit data formats
- Receive character-timeout interrupt
- A soft processor running a real polled 16550 driver

## Register map

The register interface uses a 3-bit address. Some addresses select different registers depending on the Divisor Latch Access Bit (DLAB) in the Line Control Register (LCR).

| Offset | DLAB | Register | Access |
|---:|:---:|---|---|
| 0 | 0 | RBR (read) / THR (write) | Read / Write by operation |
| 0 | 1 | DLL | Read / Write |
| 1 | 0 | IER | Read / Write |
| 1 | 1 | DLM | Read / Write |
| 2 | X | IIR (read) / FCR (write) | Read / Write by operation |
| 3 | X | LCR | Read / Write |
| 4 | X | MCR | Read / Write |
| 5 | X | LSR | Read-only |
| 6 | X | MSR | Read-only |
| 7 | X | SCR | Read / Write |

The PC16550D datasheet is the reference for register meanings, bit definitions, and applicable reset behaviour. Design-selected reset values are documented separately in the project specification.

## Internal register bus

The FPGA design uses a simplified synchronous internal register bus:

| Signal | Direction | Purpose |
|---|---|---|
| `clk` | Input | System clock |
| `reset` | Input | Reset |
| `addr[2:0]` | Input | Register address |
| `wr_data[7:0]` | Input | Data written to the UART |
| `rd_data[7:0]` | Output | Data read from the UART |
| `wr_en` | Input | Write enable |
| `rd_en` | Input | Read enable |
| `irq` | Output | Interrupt request |

The read-data and write-data paths are separate. This is an FPGA-internal interface, not the original 16550 processor-side bus.

## Baud-rate configuration

The UART uses the conventional 16-times baud-rate divisor:

\[
D = \frac{f_{\mathrm{clk}}}{16 \times \mathrm{baud\ rate}}
\]

For a 100 MHz input clock, the planned divisor settings are:

| Baud rate | Divisor | Actual baud rate | Error |
|---:|---:|---:|---:|
| 115200 | 54 | 115741 | +0.47% |
| 230400 | 27 | 231481 | +0.47% |
| 921600* | 7 | 892857 | -3.12% |

\*921600 baud is an extrapolation/stretch target. The required hardware baud rates are 115200 and 230400.

## Design approach

The design is being developed as separate functional blocks, including:

- Register block and bus interface
- Baud-rate timing generator
- UART transmitter
- UART receiver
- Receive and transmit FIFOs
- Interrupt identification and prioritisation
- Loopback logic

For Level 1 hardware operation, the FPGA does not require an embedded processor. A small on-board state machine is intended to perform the UART initialisation sequence and poll line status to transfer received bytes from the RX FIFO to the TX FIFO. In simulation, the testbench acts as the bus master.

## Verification plan

The project specification defines tests covering:

- Reset values and register read/write behaviour
- DLAB register banking
- UART initialisation
- Single-byte transmission and reception
- Parity generation and checking
- Framing errors and break detection
- Back-to-back byte reception
- FIFO-full and overrun behaviour
- Receive FIFO trigger levels
- FIFO reset
- Interrupt identification, priority, and clearing
- Loopback
- Random-data stress testing

The hardware validation plan includes sending and receiving 10,000 random bytes at the required baud rates and checking for errors. Test results will be recorded here after they have been run.

## Tools

- **HDL:** Verilog
- **FPGA design suite:** AMD Vivado
- **Simulation:** Vivado XSim
- **Hardware debug:** Integrated Logic Analyzer (ILA)
- **Host-side testing:** Python and pySerial

The exact FPGA board and device should be recorded here once selected.

## Repository layout

A possible repository organisation is:

```text
.
├── rtl/             # Verilog design modules
├── sim/             # Testbench and simulation files
├── constraints/     # FPGA pin and timing constraints (XDC)
├── scripts/         # Build and rebuild scripts
├── host/            # Python serial test utilities
├── docs/            # Register specification, timing diagrams, report
└── README.md
```

Update this tree to match the files actually present in the repository.

## Compatibility

The goal is software-level compatibility with the 16550 register interface for the feature set implemented by this project. The design does **not** claim complete pin-level or hardware compatibility with the original 16550 device.

## References

- Texas Instruments, **PC16550D Universal Asynchronous Receiver/Transmitter with FIFOs** (SNLS378C) — primary reference for the register map, bit definitions, and UART behaviour.
- Project brief: **I-2 — A 16550-compatible UART on an AMD FPGA**.

## Progress

- [x] Initial register-map specification
- [x] Register access-permission and reset-value table
- [x] Baud-rate divisor calculations
- [x] Internal bus signal definition
- [x] Read and write bus timing diagrams
- [ ] Complete register bit-field specification
- [ ] RTL implementation
- [ ] Self-checking simulation testbench
- [ ] FPGA synthesis and implementation
- [ ] Timing-constraint and timing-closure checks
- [ ] On-board UART echo test
- [ ] ILA capture and final report

---

This README describes the intended project scope and current development stage. Feature checkboxes and test claims should be updated only after the corresponding work has been completed and verified.

## AI Use Statement
ChatGPT was used during the development of this project primarily as a supplementary learning resource. I used it to clarify technical doubts regarding the PC16550D UART, understand certain aspects of its specifications and operation, and occasionally seek assistance in debugging my Verilog implementation. This included identifying errors that were difficult to trace independently and resolving timing-related issues, such as the incorrect use of blocking and non-blocking assignments.

The design and implementation of the project, including the development of the RTL modules and their testing, were carried out by me. ChatGPT was used only to support my understanding and troubleshooting process, and not as a source of pre-written project code.

## LICENSE

Copyright (C) 2026 Md Imbisat Azim

This project is licensed under the GNU General Public License v3.0 (GPLv3). See the [LICENSE](LICENSE) file for details.
