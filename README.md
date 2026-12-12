# AeroLink Drone Ground Station

A drone ground control station (GCS) written in **C++17 / Qt 6**. The app talks to a flight controller over a serial port (USB, UART, or a LoRa module in transparent mode) using **MAVLink** (ArduPilot) or **MSP** (Betaflight/INAV, telemetry read-only).

```
PC App <-> COM/USB <-> LoRa ground <-> LoRa air <-> UART/TELEM <-> Flight Controller
```

## Features

- **Connection:** detects MAVLink or MSP automatically on the same port, reconnects when the device is unplugged and plugged back in, and remembers the last port and baud rate.
- **Flight commands (MAVLink):** ARM, DISARM, TAKE OFF, LAND, RETURN HOME, GO TO coordinates.
- **Safety:**
  - Flight buttons are enabled only when connected.
  - ARM, DISARM and TAKE OFF ask for confirmation.
  - Coordinates and altitude are validated before sending.
  - A **HEARTBEAT LOST** warning appears when the link is silent for more than 5 seconds.
- **Telemetry:** battery (% and V), GPS (fix, satellites), position, relative altitude, speed, roll/pitch/yaw, flight mode, ARMED/DISARMED state, radio RSSI.
- **Link health:** RX/TX B/s, packets/s, age of the last heartbeat and last message.
- **OpenStreetMap map:** zoom with the scroll wheel, drag to pan. Tiles are cached on disk, so areas you have already viewed still show without a network connection.
- **Attitude chart:** roll, pitch and yaw in real time.
- **Event log:** COMMAND_ACK, STATUSTEXT and the commands that were sent.

## Requirements

- Qt 6 with the **Widgets, SerialPort and Network** modules
- CMake 3.16+
- A C++17 compiler compatible with your Qt install (MinGW or MSVC on Windows, GCC or Clang on Linux)

## Build and run

### Windows (included script)

```bat
run_cpp.bat
```

The script configures, builds, runs the parser tests and then opens the app. By default it looks for Qt and MinGW in the repository's `tools\qt` and `tools\mingw` folders, and for CMake and Ninja on `PATH`. If Qt and MinGW are installed elsewhere, use a compatible pair and set their folders before running:

```bat
set "QT_DIR=<Qt-mingw_64-folder>"
set "MINGW_DIR=<compatible-MinGW-folder>"
run_cpp.bat
```

You can also set `CMAKE_EXE` and `NINJA_EXE` to point to the executables.

### CMake (any OS)

```bash
cmake -S . -B build -DCMAKE_PREFIX_PATH=<path-to-Qt>
cmake --build build --config Release
ctest --test-dir build --output-on-failure   # MAVLink/MSP parser tests
```

The executable is `build/DroneAutomationCpp` (Windows: `build\DroneAutomationCpp.exe`, or `build\Release\...` with a multi-config generator). You can also open `CMakeLists.txt` in Qt Creator.

## Try it without a drone (simulator)

`test_mavlink.py` simulates a drone that sends HEARTBEAT, ATTITUDE, GPS, position and battery messages.

1. Create a pair of linked virtual COM ports, for example with [com0com](https://com0com.sourceforge.net/) on Windows (COM7 ↔ COM8) or `socat` on Linux.
2. Run the simulator on one end:
   ```bash
   pip install pymavlink pyserial
   python test_mavlink.py COM7
   ```
3. In the app, select the other end (COM8), set the baud rate to `115200` and click **Connect**.

The simulator only sends telemetry and does not answer commands, so the ARM and TAKE OFF buttons will not receive an ACK.

## Usage

1. Click **Refresh**, choose the COM port and the baud rate (usually 57600 or 115200), then click **Connect**.
2. Wait for the status to change to **Connected** and for Link Health to report **Healthy**.
3. **TAKE OFF:** the app switches to GUIDED mode by itself. The altitude comes from the Altitude field (default 5 m, limited to 0–120 m, relative to home).
4. **GO TO TARGET:** enter latitude, longitude and altitude, then click the button. The drone is switched to GUIDED and flies to that point.
5. **DISARM** stops the motors immediately. If the drone is airborne, it will **fall**, so use it only in an emergency or after landing.

> ⚠️ Always try the app first with a drone that has its **propellers removed**. Check the failsafes on the flight controller and follow local flight regulations. The 120 m limit is `MaxAltitudeM` in `main.cpp`.

A screen-by-screen guide is in [APP_USAGE_GUIDE_VI.txt](APP_USAGE_GUIDE_VI.txt). An explanation of the code and of the connection options (LoRa, USB, telemetry radio) is in [CODE_AND_CONNECTION_GUIDE_VI.txt](CODE_AND_CONNECTION_GUIDE_VI.txt). Both guides are written in Vietnamese.

## Supported MAVLink messages

| Received from the drone | Sent to the drone |
|---|---|
| HEARTBEAT, SYS_STATUS, GPS_RAW_INT, GLOBAL_POSITION_INT, ATTITUDE, RADIO_STATUS, COMMAND_ACK, STATUSTEXT | HEARTBEAT (GCS), REQUEST_DATA_STREAM, COMMAND_LONG (ARM/DISARM, TAKEOFF, LAND, RTL), SET_MODE, SET_POSITION_TARGET_GLOBAL_INT |

Both MAVLink v1 and v2 are accepted on receive; the app sends v1. Flight mode names follow the **ArduCopter** table.

MSP (read-only): API/FC version, STATUS, ATTITUDE, ALTITUDE, RAW_GPS, ANALOG, BATTERY_STATE.

## Source layout

```
main.cpp                 Qt UI, MavlinkWorker (runs in its own QThread), map, charts
mavlink_protocol.h       MAVLink + MSP parser/encoder (CRC, framing, resync)
tests/test_protocol.cpp  Parser unit tests, using sample frames generated with pymavlink
test_mavlink.py          Simulated drone
run_cpp.bat              Build-and-run script for Windows
```

## Current limitations

- Flight commands work only with ArduPilot over MAVLink. The MSP link is telemetry-only.
- Not implemented yet: automatic baud detection, a raw MAVLink packet view, log export to a file, mission upload.
