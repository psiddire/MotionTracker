# Motion Tracker - Garmin Connect IQ App

A Garmin Connect IQ app that tracks hand movement in real-time, displaying XYZ acceleration values and calculating velocity from motion data.

<img width="377" height="556" alt="Screenshot 2025-09-10 at 10 30 35 AM" src="https://github.com/user-attachments/assets/9a18e4c6-8dbb-4cc1-9306-a263ac746a73" />

## Features

### 📊 Real-time Motion Tracking
- **X, Y, Z acceleration** display in m/s²
- **Velocity calculation** from acceleration integration
- **Total velocity magnitude** computation
- **Multiple display modes**: Main, Velocity Components, Raw Data

### 🎯 Calibration System
- **Automatic calibration** to eliminate sensor bias
- **Gravity compensation** for accurate measurements
- **Persistent calibration** storage between sessions

### 📱 User Interface
- **START/STOP tracking** with select button
- **Menu system** for advanced options
- **Real-time data updates** at 10 Hz
- **Status indicators** for tracking and calibration states

### 📈 Data Logging
- **Internal data logging** up to 1000 data points
- **Timestamps** for all measurements
- **Session persistence** using Garmin storage

## Controls

### Basic Operations
- **SELECT button**: Start/Stop tracking
- **MENU button**: Open options menu
- **BACK button**: Stop tracking and return

### Menu Options
- **Start/Stop Tracking**: Toggle motion tracking
- **Reset Data**: Clear all velocity and log data
- **Calibrate**: Recalibrate accelerometer offsets

## Technical Details

### Sensor Configuration
- **Accelerometer sampling**: 25 Hz
- **UI update rate**: 10 Hz  
- **Data precision**: Float values with 2 decimal places
- **Velocity integration**: Trapezoidal rule with decay compensation

### Calibration Process
- Collects 50 samples while watch is stationary
- Calculates average offsets for X, Y, Z axes
- Compensates for gravity on Z-axis (9.80665 m/s²)
- Stores calibration persistently

### Data Processing
1. **Raw sensor data** (milli-G) → **m/s²** conversion
2. **Calibration offset** subtraction
3. **Velocity integration** using acceleration
4. **Drift compensation** with decay factor
5. **Magnitude calculation** for total velocity

## Supported Devices

Compatible with modern Garmin devices including:
- Vivoactive 3/4/5 series
- Venu 1/2/3 series  
- Fenix 6/7 series
- Forerunner 245/255/265/955/965
- MARQ 2 series

## Build Requirements

- Garmin Connect IQ SDK 4.0+
- Devices with accelerometer support
- Sensor permissions in manifest

## Usage Instructions

1. **First Launch**: App will prompt for calibration
2. **Calibration**: Hold watch completely still, select "Calibrate" from menu
3. **Start Tracking**: Press SELECT button or use menu
4. **View Data**: Cycle through display modes to see different metrics
5. **Stop Tracking**: Press SELECT again or use BACK button

## Data Display Modes

### Mode 0: Main View
- X, Y, Z acceleration values
- Total velocity magnitude
- Primary tracking interface

### Mode 1: Velocity Components  
- Individual velocity components (Vx, Vy, Vz)
- Total velocity magnitude
- Detailed velocity analysis

### Mode 2: Raw Data
- Uncalibrated sensor readings
- Useful for debugging and calibration verification
- Shows raw accelerometer values before offset correction

## Performance Notes

- **Memory efficient**: Limited data logging to prevent memory issues
- **Battery optimized**: Sensor polling optimized for battery life  
- **Precision**: 2 decimal place display for readability
- **Stability**: Velocity decay prevents integration drift

---

*Built with Garmin Connect IQ SDK for motion analysis and hand tracking applications.*
