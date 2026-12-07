# SRAM-PUF: Reliability Enhancement and Challenge-Response Generation

## Overview

This project presents a SystemVerilog-based SRAM Physical Unclonable Function (SRAM-PUF) architecture for hardware identification and security applications.

The design utilizes SRAM startup-state variations as a source of device-specific entropy. It incorporates a majority-voting mechanism to improve response reproducibility, an LFSR-based challenge-response generation stage, XOR-based response extraction, Error-Correcting Code (ECC) encoding, and UART communication for response transmission.

A simulation-based environmental variation model is also implemented to investigate the effects of temperature and supply-voltage variations on SRAM response reliability.

The project focuses on developing a modular RTL architecture that integrates SRAM-based entropy acquisition, response generation, reliability enhancement, and data communication.

## Key Features

- **SRAM-based Entropy Source:** Uses SRAM memory initialization values as the basis for PUF response generation.
- **Majority Voting:** Performs repeated SRAM reads and bitwise majority voting to improve response reproducibility.
- **LFSR-based Challenge Processing:** Generates challenge-dependent responses using an LFSR architecture with seed and gate inputs.
- **XOR-based Response Extraction:** Accumulates majority-voted SRAM outputs using XOR logic to derive seed and gate values.
- **ECC Encoding:** Implements parity generation and encoded response construction using a Hamming-style parity-position arrangement.
- **UART Communication:** Serializes the encoded PUF response for external communication.
- **Environmental Variation Model:** Simulates SRAM bit corruption under different temperature and supply-voltage conditions.
- **Reliability Evaluation:** Provides a simulation framework for evaluating intra-device distance, inter-device distance, reproducibility, uniformity, and uniqueness.

## System Architecture

The architecture consists of two primary subsystems:

1. **PUF Response Generation:** SRAM acquisition, majority voting, XOR accumulation, and LFSR-based response generation.
2. **Response Encoding and Transmission:** ECC encoding followed by UART serial communication.

### Architecture Block Diagram

```text
             Challenge Input
                    |
                    v
            +-------------------+
            |   SRAM PUF Core   |
            +-------------------+
                    |
                    v
            +-------------------+
            |  SRAM Controller |
            +-------------------+
                    |
                    v
            +-------------------+
            |   SRAM Memory    |
            |  Entropy Source  |
            +-------------------+
                    |
               Repeated Reads
                    |
                    v
            +-------------------+
            |  Majority Voting |
            +-------------------+
                    |
                    v
            +-------------------+
            |     XOR Logic    |
            +-------------------+
                    |
              Seed and Gate
                    |
                    v
            +-------------------+
            |  LFSR Generator  |
            +-------------------+
                    |
                    v
               PUF Response
                    |
                    v
            +-------------------+
            |   ECC Encoder    |
            +-------------------+
                    |
                    v
            +-------------------+
            | UART Transmitter |
            +-------------------+
                    |
                    v
                Serial TX
```

## Design Modules

The architecture is implemented using independent SystemVerilog modules for modularity and easier verification.

| Module | Function |
|---|---|
| `SRAM.sv` | Implements the behavioral SRAM memory model and simulation-based environmental corruption. |
| `SRAM_CTRL.sv` | Controls SRAM addressing, repeated read operations, and data transfer to the majority-voting stage. |
| `majority_voting.sv` | Implements bitwise majority voting across repeated SRAM samples. |
| `XOR_OP.sv` | Accumulates majority-voted outputs using XOR logic to derive PUF seed and gate values. |
| `LFSR.sv` | Generates challenge-dependent PUF responses using the extracted seed and gate values. |
| `PUF_CONTROL.sv` | Coordinates SRAM acquisition, majority voting, and LFSR operations. |
| `PUF_TOP.sv` | Integrates the complete SRAM-PUF response generation subsystem. |
| `ECC_encoder.sv` | Generates parity bits and constructs the encoded PUF response. |
| `TOP_CONTROL.sv` | Coordinates PUF generation, ECC encoding, and UART transmission. |
| `UART.sv` | Implements UART serial transmission of the encoded response. |
| `TOP.sv` | Integrates the complete PUF, ECC, and UART architecture. |
| `PUF_PARAMS.sv` | Implements simulation-based evaluation of PUF reliability and statistical parameters. |
| `TOP_TB.sv` | Testbench for validating the integrated PUF-to-UART data path. |

## Design Methodology

### 1. SRAM Startup-State Acquisition

The SRAM module represents a behavioral memory array whose initial contents act as the entropy source for PUF response generation.

The SRAM controller sequentially accesses memory locations and performs repeated read operations.

The acquired samples are forwarded to the majority-voting stage for processing.

**Implementation Note:** The current RTL uses a simulation-initialized behavioral memory model. Physical SRAM power-up characterization and startup-state extraction are future hardware-validation objectives.

### 2. Majority Voting

Repeated SRAM samples are processed using a bitwise majority-voting algorithm.

For each memory bit, the output is determined by the number of times that bit is observed as logic HIGH.

The output bit is set to HIGH when the number of HIGH observations exceeds the majority threshold. Otherwise, it is set to LOW.

This process is repeated across all SRAM locations.

The majority-voting stage is intended to improve the reproducibility of the extracted SRAM response by reducing the influence of inconsistent bit observations.

### 3. XOR-Based Seed and Gate Extraction

The majority-voted outputs are accumulated using XOR logic.

The resulting bit vector is divided into two components:

- **Seed:** Initial LFSR state.
- **Gate:** Feedback-selection mask.

These values are subsequently supplied to the LFSR-based response generator.

### 4. Challenge-Response Generation

The LFSR processes the supplied challenge, seed, and gate values to generate the PUF response.

The initial LFSR state is loaded from the extracted seed.

The feedback operation combines the selected gate-controlled LFSR bits with the corresponding challenge bit using XOR logic.

The LFSR state is updated using the generated feedback bit and the previous register contents.

After processing the challenge bits, the final LFSR state is provided as the PUF response.

### 5. ECC Encoding

The generated PUF response is supplied to the ECC encoder.

The encoder calculates parity bits and constructs an encoded output containing the original response and additional parity information.

The implementation follows a Hamming-style parity-position arrangement, where parity bits occupy designated positions.

The encoder uses a finite-state-machine-based implementation with the following stages:

- IDLE
- GEN_PARITY
- GEN_OUT
- DONE

### 6. UART Transmission

The encoded response is transmitted through the UART interface.

The UART transmitter supports:

- Baud-rate generation.
- Start-bit transmission.
- Serial data transmission.
- Stop-bit transmission.
- Busy indication.
- Transmission completion indication.

The default configuration uses a 100 MHz input clock and a baud rate of 115200 bps.

The UART transmitter sends the encoded data serially, starting with the least significant data bit.

## Environmental Variation Model

A simulation-based corruption model is incorporated into the SRAM module to investigate the influence of environmental conditions on SRAM response reliability.

The model considers:

- Operating temperature.
- Normalized supply voltage.
- Probability of SRAM bit corruption.

The probability of corruption increases as the operating conditions deviate from their reference temperature and voltage values.

A maximum corruption probability is imposed to prevent the simulated error probability from exceeding the configured limit.

Each SRAM bit is independently subjected to a probabilistic corruption process during simulation reads.

The model is used to study the effect of environmental variations on response reproducibility and reliability.

**Note:** This is an experimental simulation model and does not represent a measured physical SRAM failure characteristic.

## PUF Performance Evaluation

The `PUF_PARAMS.sv` module provides a framework for evaluating the statistical characteristics of the PUF architecture.

The evaluation includes the following parameters:

| Parameter | Description | Ideal Target |
|---|---|---|
| Intra-device Hamming distance | Difference between responses from the same PUF under different environmental conditions. | 0 |
| Inter-device Hamming distance | Difference between responses from different PUF instances. | 50% |
| Reproducibility | Consistency of responses from the same PUF. | 100% |
| Uniformity | Proportion of HIGH bits in the response. | 50% |
| Uniqueness | Normalized inter-device response difference. | 50% |

### Intra-Device Hamming Distance

Intra-device distance evaluates response variations for the same PUF instance under different environmental conditions.

A lower intra-device Hamming distance indicates better response reproducibility.

### Inter-Device Hamming Distance

Inter-device distance evaluates the difference between responses from different PUF instances.

An average value close to 50% indicates that different PUF instances produce statistically distinct responses.

### Reproducibility

Reproducibility measures the consistency of responses generated by the same PUF instance under repeated evaluations.

Higher reproducibility indicates better response stability.

### Uniformity

Uniformity measures the percentage of HIGH bits in the generated PUF responses.

An ideal distribution contains approximately equal numbers of HIGH and LOW bits.

### Uniqueness

Uniqueness measures the statistical differences between responses generated by different PUF instances.

An ideal uniqueness value is approximately 50%.

## Default Design Parameters

The principal RTL modules support parameterized configurations.

### PUF Architecture

| Parameter | Default Value | Description |
|---|---:|---|
| N | 8 | LFSR and PUF response width |
| M | 8 | SRAM memory depth |
| K | 9 | Number of repeated SRAM samples |

### UART Configuration

| Parameter | Default Value | Description |
|---|---:|---|
| CLK_SPEED | 100 MHz | Input clock frequency |
| BAUD_RATE | 115200 | UART transmission rate |

### Statistical Evaluation Configuration

The `PUF_PARAMS.sv` module uses a separate default configuration.

| Parameter | Default Value | Description |
|---|---:|---|
| N | 32 | PUF response width |
| M | 32 | SRAM memory depth |
| K | 17 | Repeated SRAM samples |
| NUM_PUF | 50 | Number of PUF instances |
| NUM_CH | 50 | Number of challenges |

The parameters can be modified to investigate different architectural configurations.

## Simulation and Verification

The project is written in SystemVerilog and can be simulated using compatible HDL simulators.

The integrated testbench is `TOP_TB.sv`.

### Testbench Configuration

| Parameter | Default Value |
|---|---:|
| Clock frequency | 100 MHz |
| Clock period | 10 ns |
| Temperature | 65 °C |
| Normalized supply voltage | 0.8 V |
| UART baud rate | 115200 bps |
| PUF response width | 8 bits |
| SRAM depth | 8 |
| Repeated SRAM samples | 8 |

### Simulation Sequence

1. Initialize the clock and reset signals.
2. Initialize the behavioral SRAM memory with random values.
3. Apply the specified temperature and supply-voltage conditions.
4. Initiate the PUF generation process.
5. Acquire repeated SRAM samples.
6. Perform majority voting and XOR-based seed and gate extraction.
7. Generate the challenge-dependent PUF response.
8. Perform ECC encoding.
9. Transmit the encoded response through UART.
10. Monitor the completion signal and simulation timeout.

### Expected Simulation Outputs

The integrated testbench is designed to verify:

- PUF response generation.
- ECC encoded response.
- ECC parity information.
- UART transmission completion.
- Overall transaction completion.

The statistical evaluation module separately calculates the PUF performance metrics.

## Applications

Potential applications of the proposed architecture include:

- Hardware authentication.
- Device identification.
- Hardware-rooted security.
- IoT device authentication.
- FPGA-based security systems.
- SRAM-based hardware fingerprinting.
- Lightweight embedded security applications.

## Current Implementation Scope and Limitations

The current repository contains a behavioral RTL implementation and a simulation framework.

The following limitations should be considered:

- SRAM startup-state behavior is represented using simulation-initialized memory contents.
- Environmental degradation is modeled probabilistically rather than measured from physical SRAM.
- Majority voting improves the consistency of observed samples but may also reduce the contribution of unstable SRAM bits to the PUF response.
- The ECC implementation currently provides encoding logic; an ECC decoder and error-correction mechanism are not included in the current top-level architecture.
- Physical FPGA SRAM startup-state extraction and hardware validation remain future implementation steps.
- ECC control logic and internal state initialization require further verification before claiming complete functional validation.
- Synthesis compatibility, timing closure, resource utilization, and physical implementation must be independently validated for the selected FPGA or ASIC technology.

## Future Enhancements

- Implement and validate physical SRAM startup-state acquisition on FPGA or ASIC hardware.
- Integrate a dedicated SRAM initialization and characterization interface.
- Add ECC decoding and error correction.
- Evaluate response stability across repeated power cycles.
- Perform experimental temperature and supply-voltage characterization.
- Extend the architecture to larger SRAM arrays and configurable PUF response widths.
- Investigate FPGA resource utilization, timing performance, and power consumption.
- Explore hardware authentication interfaces for IoT devices.
- Investigate the suitability of the architecture for ASIC fabrication.

## Technologies Used

- SystemVerilog
- RTL Design
- Finite State Machines
- SRAM Architecture
- Physical Unclonable Functions
- Linear Feedback Shift Registers
- Error-Correcting Codes
- UART Communication
- Digital Hardware Verification
- FPGA Design

**Project Domain:** VLSI Design | Digital Hardware Security | FPGA | RTL Design and Verification

---
