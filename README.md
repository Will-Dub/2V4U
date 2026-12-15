# 2V4U
 
A gas gokart converted to electric. It's a 51V/100A project with a 2kW motor.

Right now the full system is running on a motor test stand I made. Next step is mounting it to the kart, I am aiming for a first drive in spring 2027.
 
## System
 
![Signal wiring](Docs/Images/SystemArchitecture.png)

| Part | What |
|---|---|
| Battery | 16S LiFePO4, ~51 V 31 Ah |
| BMS | JBD SP16S020, max of 100 A, comm over UART |
| Motor controller | Flipsky FSESC 75100 (VESC), comm over CAN |
| Motor | QS120 V3 60H, 2 kW |
| VCU | STM32G431 |
| Dashboard | RPi 3B+, Qt/QML app |
 
## VCU state machine

![Signal wiring](Docs/Images/StateDiagram.png)

## Repo layout
 
```
Software/VCU         Code for the VCU
Software/VCU/Tests   GoogleTest units
Software/Dashboard   Dashboard
Software/Shared      Fault codes and shared data
Hardware/            KiCad schematic and PCB
Docs/                Architecture, state diagram, wiring, BOM, images
Other/vesc.dbc       VESC CAN messages
```
 
## Build
 
**VCU** (need `arm-none-eabi-gcc`, CMake, Ninja):
 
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
 
**Dashboard** (need Qt 6 with SerialPort): open `Software/Dashboard/CMakeLists.txt` in Qt Creator
 
## Hardware
 
| VCU (protoboard) | Schematic |
|---|---|
| ![VCU protoboard](Docs/Images/vcu-protoboard.jpg) | ![VCU schematic](Docs/Images/VCU_Schema_Top.png) |

| Motor test stand | Signal wiring |
|---|---|
| ![Test stand](Docs/Images/test-stand.jpg) | ![Signal wiring](Docs/Images/SignalWiring.png)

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
