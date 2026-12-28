# 🛡️ CYBERSHIELD
### Intelligent Multi-Zone Emergency Detection & Priority Control System

<p align="center">
  <strong>DETECT. PRIORITIZE. PROTECT.</strong>
  <br/>
  An FPGA-Based Real-Time Emergency Detection, Severity Classification & Priority Control System
</p>

<p align="center">
  <img src="https://img.shields.io/badge/HDL-SystemVerilog-blue?style=for-the-badge" />
  <img src="https://img.shields.io/badge/FPGA-Artix--7-orange?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Board-Nexys%20A7-green?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Tool-Xilinx%20Vivado-red?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Clock-100%20MHz-purple?style=for-the-badge" />
</p>

---

## 📑 Table of Contents

- [Project Overview](#-project-overview)
- [Presentation & Demonstration](#-presentation--demonstration)
- [Project Objectives](#-project-objectives)
- [Hardware Platform](#️-hardware-platform)
- [Emergency Detection Zones](#-emergency-detection-zones)
- [Priority-Based Emergency Detection](#-priority-based-emergency-detection)
- [Finite State Machine Architecture](#-finite-state-machine-architecture)
- [System Architecture](#️-system-architecture)
- [Digital Systems Concepts](#-digital-systems-concepts)
- [Project Screenshots](#-project-screenshots)
- [Repository Structure](#-repository-structure)
- [Technologies & Tools](#️-technologies--tools)
- [Getting Started](#-getting-started)
- [Demonstration Scenarios](#-demonstration-scenarios)
- [Future Enhancements](#-future-enhancements)
- [Academic Information](#-academic-information)
- [Author](#-author)
- [License](#-license)

---

## 📌 Project Overview

**CYBERSHIELD** is an FPGA-based intelligent multi-zone emergency detection and priority control system designed to identify multiple emergency conditions, classify their severity, and generate appropriate system responses in real time.

Developed using **SystemVerilog** and implemented on the **Digilent Nexys A7 FPGA development board**, the project demonstrates practical applications of digital logic design, Finite State Machines (FSMs), priority encoders, event detection, counters, and hardware interfacing.

The system uses onboard FPGA switches to simulate different security threats and emergency conditions. When multiple emergency signals are activated simultaneously, a priority encoder identifies the highest-priority event and forwards it to the control unit.

A four-state Moore Finite State Machine manages the overall system status:

| State | Description |
|---|---|
| 🟢 NORMAL | No active emergency |
| 🟡 WARNING | Low-severity security event |
| 🔴 CRITICAL | High-severity emergency |
| 🚨 LOCKDOWN | Highest-priority emergency condition |

The system also incorporates event detection, event counting, LED-based status indication, and a multiplexed seven-segment display.

## 🎬 Presentation & Demonstration

Explore the complete project presentation and watch the actual FPGA hardware implementation.

### 🎞️ CYBERSHIELD PowerPoint Presentation

View the complete project presentation through Microsoft PowerPoint Online.

<p align="center">
  <a href="https://view.officeapps.live.com/op/view.aspx?src=https%3A%2F%2Fraw.githubusercontent.com%2FCodewithAwais05%2FCyber-Shield%2Fmain%2FScreenshots%2FCYBERSHIELD.pptx" target="_blank">
    <img src="https://img.shields.io/badge/OPEN%20PRESENTATION-POWERPOINT%20ONLINE-D83B01?style=for-the-badge&logo=microsoftpowerpoint&logoColor=white" alt="Open CYBERSHIELD PowerPoint Presentation"/>
  </a>
</p>

**[Alternative: Download CYBERSHIELD.pptx](https://github.com/CodewithAwais05/Cyber-Shield/raw/refs/heads/main/Screenshots/CYBERSHIELD.pptx)**

### 🎥 Nexys A7 FPGA Hardware Implementation

Watch CYBERSHIELD operating on the physical Digilent Nexys A7 FPGA development board.

<p align="center">
  <a href="https://raw.githubusercontent.com/CodewithAwais05/Cyber-Shield/main/Screenshots/Nexys-A7-implementation.mp4" target="_blank">
    <img src="https://img.shields.io/badge/WATCH%20DEMONSTRATION-PLAY%20VIDEO-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="Watch Nexys A7 FPGA Implementation"/>
  </a>
</p>

**[Alternative: Open / Download MP4 Video](https://github.com/CodewithAwais05/Cyber-Shield/raw/refs/heads/main/Screenshots/Nexys-A7-implementation.mp4)**

*Note: PowerPoint Online requires access to the publicly available presentation file. Video playback depends on browser support. Both files are hosted in this repository.*

---

## 🎯 Project Objectives

- Design a real-time multi-zone emergency monitoring system.
- Detect multiple emergency conditions through FPGA inputs.
- Implement priority-based emergency classification.
- Develop a Moore FSM for intelligent system-state management.
- Implement edge detection and event counting.
- Display emergency status through onboard LEDs and seven-segment displays.
- Demonstrate synchronous digital system design using SystemVerilog.
- Implement and demonstrate the design on physical FPGA hardware.

## ⚙️ Hardware Platform

| Component | Specification |
|---|---|
| FPGA Development Board | Digilent Nexys A7 |
| FPGA Device | Xilinx Artix-7 XC7A100T |
| FPGA Package | CSG324 |
| Hardware Description Language | SystemVerilog |
| Development Environment | Xilinx Vivado |
| System Clock | 100 MHz |
| Inputs | Onboard switches and buttons |
| Outputs | LEDs and seven-segment display |
| External Hardware | Not required for basic demonstration |

The project is designed to operate using the onboard hardware of the Nexys A7 board. External sensors and additional electronic components are not required for the basic demonstration.

## 🚨 Emergency Detection Zones

Eight onboard switches simulate different emergency detection inputs.

| Switch | Simulated Condition | Severity |
|---|---|---|
| SW0 | Unauthorized Access | WARNING |
| SW1 | Door Forced Open | WARNING |
| SW2 | Power Anomaly | WARNING |
| SW3 | System Tampering | WARNING |
| SW4 | Smoke Detection | CRITICAL |
| SW5 | Fire Detection | CRITICAL |
| SW6 | Cooling System Failure | CRITICAL |
| SW7 | Critical Emergency Override | LOCKDOWN |

These inputs allow the system to simulate different security threats and emergency scenarios without requiring physical sensors.

## 🏆 Priority-Based Emergency Detection

CYBERSHIELD uses an **8-to-3 Priority Encoder with a Valid Output**.

When multiple emergency inputs are activated simultaneously, the encoder identifies the highest-priority active input.

### Priority Order

```text
SW7 > SW6 > SW5 > SW4 > SW3 > SW2 > SW1 > SW0
```

The priority encoder generates:

- A 3-bit encoded emergency identifier.
- A valid signal indicating whether an emergency input is active.

This mechanism ensures that higher-priority emergencies take precedence over lower-priority events.

## 🧠 Finite State Machine Architecture

The core control mechanism is implemented using a four-state Moore Finite State Machine.

### State Representation

| State | Binary Encoding | Description |
|---|---|---|
| NORMAL | 00 | No active emergency |
| WARNING | 01 | Low-severity security event |
| CRITICAL | 10 | High-severity emergency |
| LOCKDOWN | 11 | Highest-priority emergency condition |

### State Behavior

**1. NORMAL**

The system remains in its normal monitoring condition when no emergency is detected.

**2. WARNING**

Activated when a warning-level event is detected.

**3. CRITICAL**

Activated when a critical emergency such as smoke, fire, or cooling failure is detected.

**4. LOCKDOWN**

Activated by the highest-priority emergency override input (SW7). This state remains latched until a system reset is performed.

## 🏗️ System Architecture

The system follows a modular digital hardware architecture.

```mermaid
flowchart TD
    A["Nexys A7 Switch Inputs"] --> B["Input Synchronizer"]
    B --> C["Debouncing"]
    C --> D["8-to-3 Priority Encoder"]
    D --> E["Severity Mapper"]
    E --> F["Moore FSM Controller"]
    F --> G["System State"]
    G --> H["LED Status Indicators"]
    G --> I["Seven-Segment Display"]
    C --> J["Edge Detection"]
    J --> K["Event Counter"]
    K --> I
```

### Processing Pipeline

1. **Input Synchronization:** Synchronizes input signals with the FPGA clock domain.
2. **Debouncing:** Reduces unwanted input transitions.
3. **Priority Encoding:** Determines the highest-priority active emergency.
4. **Severity Mapping:** Converts the encoded input into its corresponding emergency severity.
5. **FSM Controller:** Updates the system state according to emergency conditions.
6. **Edge Detection:** Identifies new emergency activation events.
7. **Event Counter:** Tracks detected events.
8. **Output Display:** Communicates system status through LEDs and seven-segment displays.

## 🧩 Digital Systems Concepts

This project demonstrates several important concepts from Digital Systems and Digital Logic Design.

| Concept | Application |
|---|---|
| Combinational Logic | Priority encoder and severity mapper |
| Sequential Logic | FSM and event counter |
| Moore FSM | Emergency-state management |
| Priority Encoder | Multi-input emergency arbitration |
| Clock Synchronization | Reliable input sampling |
| Debouncing | Stable input detection |
| Edge Detection | New event identification |
| Binary Encoding | State representation |
| Counters | Emergency event tracking |
| Multiplexing | Seven-segment display control |
| Reset Logic | System initialization and recovery |

## 🖼️ Project Screenshots

Explore the visual documentation and hardware design resources included in the repository.

### System Architecture

![CYBERSHIELD Block Diagram](Screenshots/Block_Diagram.png)

### FSM State Diagram

![CYBERSHIELD State Diagram](Screenshots/State_Diagram.png)

### FPGA Development Board

![Nexys A7 FPGA](Screenshots/Nexys-A7.png)

### RTL Schematic

![RTL Schematic](Screenshots/RTL_Schematic.png)

### Synthesis Schematic

![Synthesis Schematic](Screenshots/Synthesis_Schematic.png)

### Simulation Waveform

![Simulation Waveform](Screenshots/WavePaint.png)

### Additional Documentation

- [Questa Simulation Screenshot](Screenshots/Questa.png)
- [Questa Binary Screenshot](Screenshots/Questa_Binary.png)
- [Reports Screenshot](Screenshots/Reports.png)
- [CYBERSHIELD Project Report (DOCX)](Screenshots/CYBERSHIELD_Report.docx)

## 📁 Repository Structure

```text
Cyber-Shield/
│
├── constraints/
│   └── Nexys A7 constraint files
│
├── docs/
│   └── Project documentation and design resources
│
├── rtl/
│   └── SystemVerilog source files
│
├── scripts/
│   └── Build and automation scripts
│
├── sim/
│   └── Simulation and testbench files
│
├── Screenshots/
│   ├── Block_Diagram.png
│   ├── CYBERSHIELD.pptx
│   ├── CYBERSHIELD_Report.docx
│   ├── Nexys-A7-implementation.mp4
│   ├── Nexys-A7.png
│   ├── Questa.png
│   ├── Questa_Binary.png
│   ├── RTL_Schematic.png
│   ├── Reports.png
│   ├── State_Diagram.png
│   ├── Synthesis_Schematic.png
│   └── WavePaint.png
│
├── LICENSE
└── README.md
```

## 🛠️ Technologies & Tools

| Technology | Purpose |
|---|---|
| SystemVerilog | Hardware description and digital logic implementation |
| Xilinx Vivado | RTL development, simulation, synthesis and implementation |
| Digilent Nexys A7 | Physical FPGA development and demonstration |
| Artix-7 FPGA | Target programmable logic device |
| Draw.io | Architecture and FSM diagrams |
| Questa | HDL simulation and verification |

## 🚀 Getting Started

### Prerequisites

- Xilinx Vivado Design Suite.
- Digilent Nexys A7 FPGA development board.
- USB programming connection.
- SystemVerilog source files.
- Nexys A7 XDC constraint file.

### 1. Clone the Repository

```bash
git clone https://github.com/CodewithAwais05/Cyber-Shield.git
```

### 2. Open Vivado

Create a new RTL project and select the target FPGA:

```text
XC7A100T-CSG324-1
```

### 3. Add Source Files

Import the SystemVerilog files from the `rtl/` directory.

### 4. Add Constraints

Import the Nexys A7 pin assignment file from the `constraints/` directory.

### 5. Run Simulation

Verify the emergency detection logic, priority encoder, FSM transitions, and event counter using the simulation testbench.

### 6. Run Synthesis and Implementation

Execute the following Vivado stages:

- Run Synthesis.
- Run Implementation.
- Generate Bitstream.

### 7. Program the FPGA

Connect the Nexys A7 board through USB and program the generated bitstream using Vivado Hardware Manager.

## 🧪 Demonstration Scenarios

The following scenarios can be used to demonstrate the system.

| Scenario | Input | Expected State |
|---|---|---|
| Normal Operation | All switches OFF | NORMAL |
| Unauthorized Access | SW0 ON | WARNING |
| Fire Detection | SW5 ON | CRITICAL |
| Emergency Override | SW7 ON | LOCKDOWN |
| Multiple Emergencies | SW0 + SW5 | CRITICAL |
| Critical Override | SW5 + SW7 | LOCKDOWN |
| Recovery | Reset button | NORMAL |

The system can also be tested with simultaneous emergency inputs to demonstrate priority arbitration.

## 🔮 Future Enhancements

Potential future extensions include:

- Integration with physical smoke, temperature, and motion sensors.
- UART-based emergency notifications.
- Wireless monitoring and remote alerts.
- Real-time event logging.
- Advanced multi-zone monitoring.
- External monitoring dashboard.
- Configurable emergency priority levels.

## 🎓 Academic Information

| Field | Details |
|---|---|
| Project | CYBERSHIELD — Intelligent Multi-Zone Emergency Detection & Priority Control System |
| Course | Digital Systems Laboratory |
| Degree Program | BS Artificial Intelligence |
| Institution | University of Engineering and Technology (UET), Lahore, Pakistan |
| Development Platform | Digilent Nexys A7 |
| Hardware Description Language | SystemVerilog |

## 👨‍💻 Author

**Muhammad Awais Raza Ansari**

AI Student | Machine Learning Developer | Digital Systems & FPGA Enthusiast

- GitHub: [@CodewithAwais05](https://github.com/CodewithAwais05)
- Project Repository: [Cyber-Shield](https://github.com/CodewithAwais05/Cyber-Shield)

## 📜 License

This project is intended for educational and academic purposes.

See the [LICENSE](LICENSE) file for licensing details.

---

<p align="center">
  <strong>🛡️ CYBERSHIELD — Detect. Prioritize. Protect.</strong>
  <br/>
  <sub>Designed with SystemVerilog | Powered by FPGA</sub>
  <br/>
  <sub>University of Engineering and Technology, Lahore</sub>
</p>
