# 2V4U
 
A gas gokart converted to electric. It has a 52V 31Ah battery with a 2kW motor.

Right now the full system is running on a motor test stand I made. Next step is mounting it to the kart, I am aiming for a first drive in spring 2027.
 
## System
 
![System architecture](Docs/Images/SystemArchitecture.png)
 
| Part | What |
|---|---|
| Battery | 16S LiFePO4, ~51 V, 31 Ah |
| BMS | JBD SP16S020, 100 A max, over UART |
| Motor controller | Flipsky FSESC 75100 (VESC), over CAN |
| Motor | QS120 V3 60H, 2 kW |
| VCU | STM32G431, C++17 |
| Dashboard | Raspberry Pi 5, Qt/QML, over UART |
 
The dashboard UI was made with the help of AI.
 
## VCU state machine
 
![VCU state machine](Docs/Images/StateDiagram.png)
 
## Hardware
 
| VCU (protoboard) | Schematic |
|---|---|
| ![VCU protoboard](Docs/Images/vcu-protoboard.jpg) | ![VCU schematic](Docs/Images/VCU_Board.svg) |
 
| Motor test stand | Signal wiring |
|---|---|
| ![Motor test stand](Docs/Images/test-stand.jpg) | ![Signal wiring](Docs/Images/SignalWiring.png) |
 
More in [Docs/wiring.md](Docs/wiring.md).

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

## Repo layout
 
```
Software/VCU         VCU firmware
Software/VCU/Tests   GoogleTest unit and integration tests
Software/Dashboard   Qt/QML dashboard
Software/Shared      Fault codes and shared data
Hardware/            KiCad schematic and PCB
Docs/                Architecture, state diagram, wiring, BOM, images
Other/vesc.dbc       VESC CAN messages
```
 
## Build
 
**VCU**:
 
```bash
cd Software/VCU
cp build.config.exemple.json build.config.json
cmake --preset Debug
cmake --build --preset Debug
```
 
**Tests**:
 
```bash
cd Software/VCU/Tests
cmake -B build && cmake --build build
ctest --test-dir build
```
 
 ## Things that went wrong

- One cell kept dropping under load. The dashboard showed it, and it was two bad contacts in the battery pack
- Killed a Raspberry Pi by shorting 5 V to 3.3 V