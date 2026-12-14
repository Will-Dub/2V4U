# 2V4U
 
A gas go-kart converted to electric: custom vehicle control unit (VCU), Qt dashboard and wiring docs.
 
![The kart](Docs/Images/kart.jpg)
 
## System
 
```mermaid
flowchart LR
    BAT["Battery<br/>16S LiFePO4, 51 V, 31 Ah"] --- BMS["JBD BMS<br/>100 A"]
    BMS -- UART --> VCU["VCU<br/>STM32G431"]
    THR["Throttle<br/>(Hall)"] -- ADC --> VCU
    IMU["IMU"] -- SPI --> VCU
    VCU -- CAN --> VESC["Flipsky 75100<br/>(VESC)"]
    VESC --> MOT["QS120 60H<br/>2 kW hub motor"]
    VCU -- USB --> DASH["Qt dashboard"]
    VCU --> CON["Contactor +<br/>precharge"]
```
 
| Part | What |
|---|---|
| Battery | 16S LiFePO4, ~51 V, 31 Ah |
| BMS | JBD SP16S020, 100 A, read over UART |
| Motor controller | Flipsky FSESC 75100 (VESC), commanded over CAN |
| Motor | QS120 V3 60H, 2 kW |
| VCU | STM32G431 (Nucleo-G431RB) |
| Dashboard | Qt 6 / QML, over USB serial |
 
## VCU state machine

![Signal wiring](Docs/Images/StateDiagram.png)

## Repo layout
 
```
Software/VCU         Code for the VCU
Software/VCU/Tests   GoogleTest units
Software/Dashboard   Dashboard
Software/Shared      Fault codes and shared data
Hardware/            KiCad schematic and PCB
Docs/                Architecture, state diagram, wiring, BOM
Other/vesc.dbc       VESC CAN messages
```
 
## Build
 
**VCU firmware** (needs `arm-none-eabi-gcc`, CMake, Ninja):
 
```bash
cd Software/VCU
cp build.config.exemple.json build.config.json
cmake --preset Debug
cmake --build --preset Debug
```
 
**Tests** (run on your PC, no board needed):
 
```bash
cd Software/VCU/Tests
cmake -B build && cmake --build build
ctest --test-dir build
```
 
**Dashboard** (needs Qt 6 with SerialPort): open `Software/Dashboard/CMakeLists.txt` in Qt Creator, or:
 
```bash
cd Software/Dashboard
cmake -B build && cmake --build build
```
 
## Hardware
 
| VCU (protoboard) | Schematic |
|---|---|
| ![VCU protoboard](Docs/Images/vcu-protoboard.jpg) | ![VCU schematic](Docs/Images/VCU_Schema_Top.png) |

| Motor test stand | Signal wiring |
|---|---|
| ![Test stand](Docs/Images/test-stand.jpg) | ![Signal wiring](Docs/Wiring/signal.png) |

## Status
 
- [x] VCU state machine with fault handling
- [x] BMS over UART, VESC over CAN
- [x] Qt dashboard
- [x] Unit and integration tests
- [x] Motor test stand
- [ ] Motor mounted on the kart
- [ ] Main fuse and precharge on the kart
- [ ] New drivetrain
- [ ] First drive
