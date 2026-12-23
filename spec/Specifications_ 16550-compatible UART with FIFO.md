**Specifications: 16550-compatible UART with FIFO**  

**Register Table**

| Offset | DLAB | Register | Reset | Description |
| ----- | ----- | ----- | ----- | :---- |
| 0 | 0 | RBR | N/A | Receive Buffer Register. Reading it retrieves a byte from the receive FIFO |
| 0 | 0 | THR | N/A | Transmitter Holding Register. Writing a byte sends it to Transmit FIFO |
| 0 | 1 | DLL | 00000001 | Divisor Latch Low. Stores the lower 8 bits of baud-rate divisor. |
| 1 | 1 | DLM | 00000000 | Divisor Latch High. Stores the upper 8 bits of the baud-rate divisor.  |
| 1 | 0 | IER | 00000000 | Enables or disables individual UART interrupt sources.  |
| 2 | X | IIR (Interrupt Identification Register) | 00000001 | Identifies the highest-priority pending interrupt and indicates whether FIFOs are enabled.  |
| 2 | X | FCR (FIFO Control Register)  | 00000000 | Enables, disables, and resets the transmit and receive FIFOs, and selects the receive FIFO trigger level.  |
| 3 | X | LCR | 00000000 | Configures the UART serial communication format, including character length, stop bits, and parity. Bit 7 also controls access to the baud-rate divisor registers.  |
| 4 | X | MCR | 00000000 | Drives modem/handshake outputs, auxiliary outputs and internal loopback test mode.  |
| 5 | X | LSR | 01100000 | Contains the various error flags like Overrun Error, Parity Error and Framing Error along with THRE and TEMT status flags. |
| 6 | X | MSR | 00000000 | Reports the current modem input states and changes in those states  |
| 7 | X | SCR | 00000000 | An 8-bit read/write register intended for temporary data storage. It does not affect UART transmission or reception functionality.  |

Divisor {DLM,DLL} is initialised to 16’b1 to avoid zero division error on startup and to not alter the base clock frequency unless explicitly reset.

**Bit Level Specifications**

1. **Line Control Register (LCR)**  
     
   The system programmer specifies the format of the asynchronous data communications exchange and sets the Divisor Latch Access bit through the Line Control Register (LCR). The programmer can also read the contents of the Line Control Register. The detailed Bit-wise breakdown is given below.

   **Bits 0 and 1-** Specify the number of bits in each transmitted or received data packet between start and stop bits. The encoding is as follows-

| Bit 1 | Bit 0 | No of data bits per packet |
| :---: | :---: | :---: |
| 0 | 0 | 5 |
| 0 | 1 | 6 |
| 1\. | 0 | 7 |
| 1 | 1 | 8 |

   **Bit 2-** Specifies the number of stop bit(s) per packet. If 0, there is one stop bit per packet. If 1 and character data bits are 5, then one and a half stop bits are generated. Otherwise 2 stop bits are generated whenever bit 2 is high. The receiver looks for only one stop bit regardless of the no of stop bit generated.

   **Bit 3-** This is the parity bit. Whenever this is high, a parity bit is generated between the last data bit and stop bit.

   **Bit 4-** This bit is the Even Parity Select bit. When bit 3 is a logic 1 and bit 4 is a logic 0, an odd number of logic 1s is transmitted or checked in the data word bits and Parity bit. When bit 3 is a logic 1 and bit 4 is a logic 1, an even number of logic 1s is transmitted or checked. 

   **Bit 5-** This bit is the Stick Parity bit. When bits 3, 4 and 5 are logic 1 the Parity bit is transmitted and checked as a logic 0\. If bits 3 and 5 are 1 and bit 4 is a logic 0 then the Parity bit is transmitted and checked as a logic 1\. If bit 5 is a logic 0 Stick Parity is disabled. 

   **Bit 6-** This bit is the Break Control bit. It causes a break condition to be transmitted to the receiving UART. When it is set to a logic 1, the serial output (SOUT) is forced to the Spacing (logic 0\) state. The break is disabled by setting bit 6 to a logic 0\. The Break Control bit acts only on SOUT and has no effect on the transmitter logic. 

   **Bit 7-** This is the Divisor Latch Access Bit (DLAB). It is set high to access the Divisor latches (DLL and DLM) of the Baud Generator during Read or Write Operations. It is set low to access the Receiver Buffer, Transmitter Holding Buffer or the Interrupt Enable Register.

   

2. **Line Status Register (LSR)**  
     
    Provides status information to the CPU regarding data transfer.  
     
   **Bit 0-** Receiver Data Ready Indicator. Set to logic 1 when a data byte is received and transferred into the Receiver Buffer Register (RBR) or the FIFO. Set to 0 when the data in Receiver Buffer Register is read.  
   **Bit 1-** This bit is the Overrun Error (OE) indicator. Bit 1 indicates that data in the Receiver Buffer Register was not read by the CPU before the next character was transferred into the Receiver Buffer Register, thereby destroying the previous character.The OE indicator is set to a logic 1 upon detection of an overrun condition and reset whenever the CPU reads the contents of the Line Status Register.   
   **Bit 2-** This bit is the Parity Error (PE) Indicator. Bit 2 at logic 1 indicates a parity error with reference to the odd-even parity as defined by Bits 3 and 4 of the LCR. The parity bit is set to 0 after the CPU reads the contents of LSR.  
   **Bit 3-** This bit is the Framing Error (FE) indicator.Bit 3 indicates that the received character did not have a valid Stop bit. Bit 3 is set to a logic 1 whenever the Stop bit following the last data bit or parity bit is detected as a logic 0 bit (Spacing level).The FE indicator is reset whenever the CPU reads the contents of the Line Status Register.  
   **Bit 4-** This bit is the Break Interrupt (BI) indicator.Bit 4 is set to a logic 1 whenever the received data input is held in the Spacing (logic 0\) state for longer than a full word transmission time (that is, the total time of Start bit+ data bits+Parity+Stop bits).The BI indicator is reset whenever the CPU reads the contents of the Line Status Register.   
   **Bit 5-** This bit is the Transmitter Holding Register Empty (THRE) indicator. Bit 5 indicates that the UART is ready to accept a new character for transmission. In addition, this bit causes the UART to issue an interrupt to the CPU when the Transmit Holding Register Empty Interrupt enable is set high. The THRE bit is set to a logic 1 when a character is transferred from the Transmitter Holding Register into the Transmitter Shift Register. The bit is reset to logic 0 concur- rently with the loading of the Transmitter Holding Register by the CPU. In the FIFO mode this bit is set when the XMIT FIFO is empty; it is cleared when at least 1 byte is written to the XMIT FIFO.   
   **Bit 6-** This bit is the Transmitter Empty (TEMT) indicator. Bit 6 is set to a logic 1 whenever the Transmitter Holding Register (THR) and the Transmitter Shift Register (TSR) are both empty. It is reset to a logic 0 whenever either the THR or TSR contains a data character. In the FIFO mode this bit is set to one whenever the transmitter FIFO and shift register are both empty.   
   **Bit 7-** In the 16450 Mode this is a 0\. In the FIFO mode LSR7 is set when there is at least one parity error, framing error or break indication in the FIFO. LSR7 is cleared when the CPU reads the LSR, if there are no subsequent errors in the FIFO.

 

3. **FIFO Control Register (FCR)**  
     
   This is a write only register at the same location as the IIR (the IIR is a read only register). This register is used to en- able the FIFOs, clear the FIFOs, set the RCVR FIFO trigger level, and select the type of DMA signalling.   
     
   **Bit 0-** Enables the XMIT and RCV FIFO at logic (1). At logic 0, both FIFO’s are disabled and cleared. During a change from FIFO mode to 16450 mode or vice versa, both FIFO’s are cleared by default. Must be enabled high when writing to other bits in the FIFO.  
   **Bit 1-** Clears the RCVR FIFO and sets its counter to 0 when high.The shift register is not cleared. The bit is self-clearing in nature.  
   **Bit 2-** Clears the XMIT FIFO and sets its counter to 0 when high.The shift register is not cleared. The bit is self-clearing in nature  
   **Bit 3-**Selects how TXRDY and RXRDY handshake signals behave (Mode 0 vs. Mode 1\) when a DMA controller services the UART.   
   **Bit 4,5-** Reserved for future implementation as per 16550 datasheet.  
   **Bit 6,7-** Set the trigger level for the RCVR FIFO interrupt.  
     
   

| Bit 7 | Bit 6 | RCVR FIFO Trigger Level (interrupt) |
| :---: | :---: | :---: |
| 0 | 0 | 01 |
| 0 | 1 | 04 |
| 1 | 0 | 08 |
| 1 | 1 | 14 |

   

   

4. **Interrupt Identification Register (IIR)**  
     
   The UART prioritizes interrupts into four levels and records them in IIR. The priority order from highest to lowest are Receiver Line Status; Received Data Ready, Transmitter Holding Data Empty and MODEM status. When the CPU accesses the IIR, the UART freezes all interrupts and indicates the highest priority pending interrupt to the CPU.    
     
   **Bit 0-** Used to indicate if an interrupt is pending. When bit 0 is a logic 0, an interrupt is pending and the IIR contents may be used as a pointer to the appropriate interrupt service routine. When bit 0 is a logic 1, no interrupt is pending.   
   **Bit 1, 2-** Used to find the highest priority interrupt pending.   
   **Bit 3-** In the 16540 mode, this bit is set to 0\. In FIFO mode, it is set along with Bit 2 whenever there is a timeout interrupt.   
   **Bit 4, 5-** Always set to logic 0\.  
   **Bit 6, 7-** Set when Bit 0 of FCR is 1\.  
     
5. **Interrupt Enable register (IER)**  
     
   This register enables the five types of UART interrupts. Each interrupt can individually activate the interrupt (INTR) output signal. It is possible to totally disable the interrupt system by resetting bits 0 through 3 of the Interrupt Enable Register (IER). Similarly, setting bits of the IER register to a logic 1, enables the selected interrupt(s). Disabling an interrupt prevents it from being indicated as active in the IIR and from activating the INTR output signal. All other system functions operate in their normal manner, including the set- ting of the Line Status and MODEM Status Registers.   
     
   **Bit 0-** This bit enables the Received Data Available Interrupt (and timeout interrupts in the FIFO mode) when set to logic 1\.   
   **Bit 1-** This bit enables the Transmitter Holding Register Empty Interrupt when set to logic 1\.   
   **Bit 2-** Enables the Receiver Line Status Interrupt (which triggers on Overrun Error, Parity Error, Framing Error, or Break Interrupt).   
   **Bit 3-** This bit enables the MODEM Status Interrupt when set to logic 1\.   
   **Bit 4 to 7-** These four bits are always logic 0\.  
     
6. **Modem Control Register**  
     
   This register controls the interface with the MODEM or data set (or a peripheral device emulating a MODEM).   
     
   **Bit 0:** This bit controls the Data Terminal Ready (DTR bar) output. When bit 0 is set to a logic 1, the DTR bar output is forced to a logic 0\. When bit 0 is reset to a logic 0, the DTR bar output is forced to a logic 1\.   
   **Bit 1-** This bit controls the Request to Send (RTS bar) output. Bit 1 affects the RTS output in a manner identical to that described above for bit 0\.   
   **Bit 2-** This bit controls the Output 1 (OUT 1 bar) signal, which is an auxiliary user-designated output. Bit 2 affects the OUT 1 bar output in a manner identical to that described above for bit 0\.   
   **Bit 3-** This bit controls the Output 2 (OUT 2 bar) signal, which is an auxiliary user-designated output. Bit 3 affects the OUT 2 bar output in a manner identical to that described above for bit 0\.  
   **Bit 4-** Used for diagnostic testing and to isolate faults. When bit 4 is set to logic 1, the following occur the transmitter Serial Output (SOUT) is set to the Marking (logic 1\) state; the receiver Serial Input (SIN) is disconnected; the output of the Transmitter Shift Register is ‘‘looped back’’ into the Receiver Shift Register input; the four MODEM Control inputs (DSR, CTS, RI, and DCD) are disconnected; and the four MODEM Control outputs (DTR, RTS, OUT 1, and OUT 2\) are internally connected to the four MODEM Control inputs, and the MODEM Control output pins are forced to their inactive state (high). In the loopback mode, data that is transmitted is immediately received. This feature allows the processor to verify the transmit-and received data paths of the UART.    
   **Bit 5 to 7-** These bits are permanently 0\.

7. **Modem Status Register**  
     
   This register provides the current state of the control lines from the MODEM (or peripheral device) to the CPU. In addition to this current-state information, four bits of the MODEM Status Register provide change information. These bits are set to a logic 1 whenever a control input from the MODEM changes state. They are reset to logic 0 whenever the CPU reads the MODEM Status Register.   
     
   **Bit 0-** This bit is the Delta Clear to Send (DCTS) indicator. Bit 0 indicates that the CTS (bar) input to the chip has changed state since the last time it was read by the CPU.   
   **Bit 1-** This bit is the Delta Data Set Ready (DDSR) indicator. Bit 1 indicates that the DSR input to the chip has changed state since the last time it was read by the CPU.   
   **Bit 2-** This bit is the Trailing Edge of Ring Indicator (TERI) detector. Bit 2 indicates that the RI (bar) input to the chip has changed from a low to a high state.   
   **Bit 3-** This bit is the Delta Data Carrier Detect (DDCD) indicator. Bit 3 indicates that the DCD (bar) input to the chip has changed state.   
   **Bit 4-** This bit is the complement of the Clear to Send (CTS (bar)) input. If bit 4 (loop) of the MCR is set to a 1, this bit is equivalent to RTS in the MCR.   
   **Bit 5-** This bit is the complement of the Data Set Ready (DSR (bar)) input. If bit 4 of the MCR is set to a 1, this bit is equivalent to DTR in the MCR.   
   **Bit 6-** This bit is the complement of the Ring Indicator (RI (bar)) input. If bit 4 of the MCR is set to a 1, this bit is equivalent to OUT 1 in the MCR.   
   **Bit 7**\- This bit is the complement of the Data Carrier Detect (DCD (bar)) input. If bit 4 of the MCR is set to a 1, this bit is equivalent to OUT 2 in the MCR.   
     
8. **Scratchpad Register**  
   

This 8-bit Read/Write Register does not control the UART in any way. It is intended as a scratchpad register to be used by the programmer to hold data temporarily. 

**Access Permissions**

| Register | Offset | Access Permission | Reset Value |
| :---: | :---: | :---: | :---: |
| RBR | 0 | Read Only | No meaningful value |
| THR | 0 | Write-Only | No meaningful value |
| DLL | 0 | Read/Write when DLAB=1 | 00000001 |
| DLM | 1 | Read/Write when DLAB=1 | 00000000 |
| IER | 1 | Read/Write when DLAB=0 | 00000000 |
| IIR | 2 | Read-Only | 00000001 |
|  FCR | 2 | Write-Only | 00000000 |
| LCR | 3 | Read/Write | 00000000 |
| MCR | 4 | Read/Write | 00000000 |
| LSR | 5 | Read Only | 01100000 |
| MSR | 6 | Read Only | 00000000 |
| SCR | 7 | Read/Write | 00000000 |

Some reset values initialised are design choices rather than directly taken from the datasheet. The DLL and DLM are initialised to a nonzero divisor, while the SCR and MSR are initialised to zero. RBR and THR do not have meaningful data reset values.

**Internal Register Bus Specification**

The timing waveform contains the following signals

* `clk` — clock  
* `reset` — reset  
* `addr[2:0]` — register address  
* `wr_data[7:0]` — write data  
* `rd_data[7:0]` — read data  
* `wr_en` — write enable  
* `rd_en` — read enable  
* `irq` — interrupt output

The interface uses separate 8-bit read-data and write-data buses, allowing data to be transferred independently in either direction. 

**Bus Waveforms**

1. **Read Cycle**  
   **![][image1]**  
   The Read is accomplished through the following steps, occurring at consecutive clock cycles in sequence-

   The address of the register (offset) is loaded on the address line.  
   rd-en is set to logic 1 at the next clock cycle.  
   The data stored at the offset is loaded on the rd-data wire.

2. **Write Cycle**  
   **![][image2]**  
   The Write is accomplished through the following steps, occurring at consecutive clock cycles in sequence-  
1. The address of the register (offset) is loaded on the address line.  
2. The data to be wriiten is loaded on the wr-data bus at the next clock cycle  
3. wr-en is set high for one-cycle, and the data is written to memory.

**Baud Table**

D=f/(16 x Baud Rate)

f=100 MHz

| Baud Rate | Bits/s | Bit duration | Divisor | Actual Baud Rate | Error |
| :---- | :---- | :---- | :---- | :---- | :---- |
| 115200 | 115200 | 8.68 us | 54 | 115741 | \+0.47% |
| 230400 | 230400 | 4.34 us | 27 | 231481 | \+0.47% |
| \*921600 | 921600 | 1.08 us | 7 | 892857 | \-3.12% |

\*Extrapolation

The UART input clock is 100 MHz. The baud-rate divisor is calculated by dividing the input clock frequency by 16 times the desired baud rate. Since the divisor must be an integer, the calculated value is rounded to the nearest integer. This introduces a small baud-rate error. 

 **16550 Compatibility Statement**

The UART is designed to follow the software-visible register interface of the standard 16550 UART, using the PC16550D datasheet as the reference.

### **Features implemented**

The design supports the standard 16550 register map, including all ten register offsets and DLAB-based register banking.

The following Level 1 features are supported:

* 16-byte receive FIFO and 16-byte transmit FIFO.  
* 8-bit data transmission and reception.  
* No parity, even parity and odd parity.  
* One stop bit.  
* Receive Data Available, Transmitter Holding Register Empty and Receiver Line Status interrupts.  
* Interrupt identification and prioritisation according to the 16550 specification.  
* Loopback mode.  
* FIFO enable, reset and programmable receive trigger levels.

### **Deviations and features not implemented**

The following features are outside the scope of this implementation:

* DMA mode selection.  
* External modem-control input and output pins (RTS, CTS, DTR, DSR, RI and DCD).  
* RS-232 line drivers.  
* Two stop bits.  
* 5-bit, 6-bit and 7-bit data formats.  
* Receive character-timeout interrupt.  
* Soft processor running a real 16550 driver.

The MCR and MSR registers are retained to support the required register interface and loopback behaviour. Full external modem-control functionality is not implemented.

### **Internal bus interface**

The UART uses a simplified synchronous internal register bus with a 3-bit address, 8-bit write-data bus, 8-bit read-data bus, read and write enable signals, and one interrupt output. This is an FPGA-internal interface rather than the original 16550 processor-side bus.

### **Compatibility conclusion**

The design aims to provide software-level compatibility with the standard 16550 register interface for the implemented feature set. It does not claim complete hardware or pin-level compatibility with the original 16550 device.

[image1]: <data:image/png;base64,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>

[image2]: <data:image/png;base64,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>
