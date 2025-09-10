import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Sensor;
import Toybox.Timer;
import Toybox.Math;
import Toybox.Time;
import Toybox.Application.Storage;

class MotionTrackerView extends WatchUi.View {
    private var _isTracking as Boolean = false;
    private var _timer as Timer.Timer?;
    private var _sensorInfo as SensorInfo?;
    
    // Current motion data
    private var _currentAccelX as Float = 0.0;
    private var _currentAccelY as Float = 0.0;
    private var _currentAccelZ as Float = 0.0;
    private var _velocityX as Float = 0.0;
    private var _velocityY as Float = 0.0;
    private var _velocityZ as Float = 0.0;
    private var _totalVelocity as Float = 0.0;
    
    // Previous values for integration
    private var _prevAccelX as Float = 0.0;
    private var _prevAccelY as Float = 0.0;
    private var _prevAccelZ as Float = 0.0;
    private var _lastUpdateTime as Time.Moment?;
    
    // Calibration offsets
    private var _offsetX as Float = 0.0;
    private var _offsetY as Float = 0.0;
    private var _offsetZ as Float = 0.0;
    private var _isCalibrated as Boolean = false;
    private var _calibrationCount as Number = 0;
    private var _calibrationSumX as Float = 0.0;
    private var _calibrationSumY as Float = 0.0;
    private var _calibrationSumZ as Float = 0.0;
    
    // Data logging
    private var _dataLog as Array<Dictionary> = [] as Array<Dictionary>;
    private var _maxLogEntries as Number = 1000; // Limit log size
    
    // Display state
    private var _displayMode as Number = 0; // 0=main, 1=velocity, 2=raw
    private var _statusMessage as String = "";

    function initialize() {
        View.initialize();
        
        // Initialize sensor
        if (Sensor has :registerSensorDataListener) {
            try {
                Sensor.registerSensorDataListener(method(:onSensorData), {
                    :period => 1,  // 1 second between readings
                    :accelerometer => {
                        :enabled => true,
                        :sampleRate => 25  // 25 Hz sampling rate
                    }
                });
            } catch (ex) {
                _statusMessage = "Sensor init failed";
                System.println("Sensor registration failed: " + ex.getErrorMessage());
            }
        } else {
            _statusMessage = Rez.Strings.NoSensor;
        }
        
        // Load calibration data
        loadCalibrationData();
    }

    // Called when app layout is loaded
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    // Called when this View is brought to the foreground
    function onShow() as Void {
        // Start the update timer
        _timer = new Timer.Timer();
        _timer.start(method(:onTimer), 100, true); // Update 10 times per second
    }

    // Called when this View is removed from the screen
    function onHide() as Void {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        // Clear the screen
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;
        
        // Set text color
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        
        // Display title
        dc.drawText(centerX, 20, Graphics.FONT_MEDIUM, "Motion Tracker", Graphics.TEXT_JUSTIFY_CENTER);
        
        if (_statusMessage.length() > 0) {
            dc.drawText(centerX, centerY, Graphics.FONT_SMALL, _statusMessage, Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }
        
        // Display tracking status
        var statusText = _isTracking ? "TRACKING" : "STOPPED";
        var statusColor = _isTracking ? Graphics.COLOR_GREEN : Graphics.COLOR_RED;
        dc.setColor(statusColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, 50, Graphics.FONT_SMALL, statusText, Graphics.TEXT_JUSTIFY_CENTER);
        
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        
        // Display mode indicator
        var modeText = "Mode: ";
        if (_displayMode == 0) {
            modeText += "Main";
        } else if (_displayMode == 1) {
            modeText += "Velocity";
        } else {
            modeText += "Raw";
        }
        dc.drawText(centerX, 75, Graphics.FONT_TINY, modeText, Graphics.TEXT_JUSTIFY_CENTER);
        
        if (_displayMode == 0) {
            // Main display: Acceleration + Total Velocity
            dc.drawText(centerX, centerY - 40, Graphics.FONT_SMALL, 
                "X: " + _currentAccelX.format("%.2f") + " m/s²", Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, centerY - 15, Graphics.FONT_SMALL, 
                "Y: " + _currentAccelY.format("%.2f") + " m/s²", Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, centerY + 10, Graphics.FONT_SMALL, 
                "Z: " + _currentAccelZ.format("%.2f") + " m/s²", Graphics.TEXT_JUSTIFY_CENTER);
            
            // Total velocity
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, centerY + 40, Graphics.FONT_MEDIUM, 
                "V: " + _totalVelocity.format("%.2f") + " m/s", Graphics.TEXT_JUSTIFY_CENTER);
                
        } else if (_displayMode == 1) {
            // Velocity components
            dc.drawText(centerX, centerY - 40, Graphics.FONT_SMALL, 
                "Vx: " + _velocityX.format("%.2f") + " m/s", Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, centerY - 15, Graphics.FONT_SMALL, 
                "Vy: " + _velocityY.format("%.2f") + " m/s", Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, centerY + 10, Graphics.FONT_SMALL, 
                "Vz: " + _velocityZ.format("%.2f") + " m/s", Graphics.TEXT_JUSTIFY_CENTER);
            
            // Total velocity
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, centerY + 40, Graphics.FONT_MEDIUM, 
                "Total: " + _totalVelocity.format("%.2f") + " m/s", Graphics.TEXT_JUSTIFY_CENTER);
                
        } else {
            // Raw accelerometer data (before calibration)
            var rawX = _currentAccelX + _offsetX;
            var rawY = _currentAccelY + _offsetY;
            var rawZ = _currentAccelZ + _offsetZ;
            
            dc.drawText(centerX, centerY - 40, Graphics.FONT_SMALL, 
                "Raw X: " + rawX.format("%.2f"), Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, centerY - 15, Graphics.FONT_SMALL, 
                "Raw Y: " + rawY.format("%.2f"), Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, centerY + 10, Graphics.FONT_SMALL, 
                "Raw Z: " + rawZ.format("%.2f"), Graphics.TEXT_JUSTIFY_CENTER);
        }
        
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        
        // Display calibration status
        var calibText = _isCalibrated ? "Calibrated" : "Not Calibrated";
        var calibColor = _isCalibrated ? Graphics.COLOR_GREEN : Graphics.COLOR_ORANGE;
        dc.setColor(calibColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height - 40, Graphics.FONT_TINY, calibText, Graphics.TEXT_JUSTIFY_CENTER);
        
        // Instructions
        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height - 20, Graphics.FONT_TINY, 
            _isTracking ? "SELECT=Stop  MENU=Options" : "SELECT=Start  MENU=Options", 
            Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Timer callback for UI updates
    function onTimer() as Void {
        WatchUi.requestUpdate();
    }

    // Sensor data callback
    function onSensorData(sensorData as SensorData) as Void {
        if (sensorData.accelerometerData != null) {
            var accelData = sensorData.accelerometerData;
            if (accelData.x != null && accelData.y != null && accelData.z != null) {
                var currentTime = Time.now();
                
                // Convert from milli-G to m/s² (1 mG = 0.00980665 m/s²)
                var rawX = (accelData.x as Float) * 0.00980665;
                var rawY = (accelData.y as Float) * 0.00980665;
                var rawZ = (accelData.z as Float) * 0.00980665;
                
                // Apply calibration offsets
                _currentAccelX = rawX - _offsetX;
                _currentAccelY = rawY - _offsetY;
                _currentAccelZ = rawZ - _offsetZ;
                
                // Calculate velocity if tracking
                if (_isTracking && _lastUpdateTime != null) {
                    var deltaTime = currentTime.subtract(_lastUpdateTime).value();
                    if (deltaTime > 0) {
                        var dt = deltaTime.toFloat();
                        
                        // Integrate acceleration to get velocity (using trapezoidal rule)
                        _velocityX += (_currentAccelX + _prevAccelX) * dt * 0.5;
                        _velocityY += (_currentAccelY + _prevAccelY) * dt * 0.5;
                        _velocityZ += (_currentAccelZ + _prevAccelZ) * dt * 0.5;
                        
                        // Calculate total velocity magnitude
                        _totalVelocity = Math.sqrt(
                            _velocityX * _velocityX + 
                            _velocityY * _velocityY + 
                            _velocityZ * _velocityZ
                        ).toFloat();
                        
                        // Apply velocity decay to prevent drift
                        var decayFactor = 0.999; // Slight decay
                        _velocityX *= decayFactor;
                        _velocityY *= decayFactor;
                        _velocityZ *= decayFactor;
                        
                        // Log data if tracking
                        logDataPoint(currentTime);
                    }
                }
                
                // Store for next iteration
                _prevAccelX = _currentAccelX;
                _prevAccelY = _currentAccelY;
                _prevAccelZ = _currentAccelZ;
                _lastUpdateTime = currentTime;
                
                // Handle calibration
                if (_calibrationCount > 0) {
                    _calibrationSumX += rawX;
                    _calibrationSumY += rawY;
                    _calibrationSumZ += rawZ;
                    _calibrationCount--;
                    
                    if (_calibrationCount == 0) {
                        // Complete calibration
                        var samples = 50.0; // Number of calibration samples
                        _offsetX = _calibrationSumX / samples;
                        _offsetY = _calibrationSumY / samples;
                        _offsetZ = _calibrationSumZ / samples - 9.80665; // Subtract gravity
                        
                        _isCalibrated = true;
                        _statusMessage = "";
                        
                        // Save calibration
                        saveCalibrationData();
                        
                        System.println("Calibration complete: X=" + _offsetX + ", Y=" + _offsetY + ", Z=" + _offsetZ);
                    } else {
                        _statusMessage = "Calibrating... " + _calibrationCount;
                    }
                }
            }
        }
    }

    // Start motion tracking
    function startTracking() as Void {
        if (!_isCalibrated) {
            _statusMessage = "Please calibrate first";
            return;
        }
        
        _isTracking = true;
        _velocityX = 0.0;
        _velocityY = 0.0;
        _velocityZ = 0.0;
        _totalVelocity = 0.0;
        _lastUpdateTime = Time.now();
        
        System.println("Motion tracking started");
        WatchUi.requestUpdate();
    }

    // Stop motion tracking
    function stopTracking() as Void {
        _isTracking = false;
        System.println("Motion tracking stopped");
        WatchUi.requestUpdate();
    }

    // Check if currently tracking
    function isTracking() as Boolean {
        return _isTracking;
    }

    // Reset all data
    function resetData() as Void {
        _velocityX = 0.0;
        _velocityY = 0.0;
        _velocityZ = 0.0;
        _totalVelocity = 0.0;
        _dataLog = [] as Array<Dictionary>;
        System.println("Data reset");
        WatchUi.requestUpdate();
    }

    // Start calibration
    function calibrate() as Void {
        _calibrationCount = 50; // Collect 50 samples
        _calibrationSumX = 0.0;
        _calibrationSumY = 0.0;
        _calibrationSumZ = 0.0;
        _isCalibrated = false;
        _statusMessage = "Hold watch still...";
        
        System.println("Starting calibration - hold watch still");
        WatchUi.requestUpdate();
    }

    // Cycle through display modes
    function cycleDisplayMode() as Void {
        _displayMode = (_displayMode + 1) % 3;
        WatchUi.requestUpdate();
    }

    // Log data point
    private function logDataPoint(timestamp as Time.Moment) as Void {
        if (_dataLog.size() >= _maxLogEntries) {
            // Remove oldest entry
            _dataLog = _dataLog.slice(1, null) as Array<Dictionary>;
        }
        
        var dataPoint = {
            "time" => timestamp.value(),
            "accelX" => _currentAccelX,
            "accelY" => _currentAccelY,
            "accelZ" => _currentAccelZ,
            "velX" => _velocityX,
            "velY" => _velocityY,
            "velZ" => _velocityZ,
            "totalVel" => _totalVelocity
        } as Dictionary;
        
        _dataLog.add(dataPoint);
    }

    // Save calibration data
    private function saveCalibrationData() as Void {
        var calibData = {
            "offsetX" => _offsetX,
            "offsetY" => _offsetY,
            "offsetZ" => _offsetZ,
            "isCalibrated" => _isCalibrated
        } as Dictionary;
        
        Storage.setValue("calibration", calibData);
    }

    // Load calibration data
    private function loadCalibrationData() as Void {
        var calibData = Storage.getValue("calibration");
        if (calibData != null && calibData instanceof Dictionary) {
            var data = calibData as Dictionary;
            
            var offsetX = data.get("offsetX");
            var offsetY = data.get("offsetY");
            var offsetZ = data.get("offsetZ");
            var isCalibrated = data.get("isCalibrated");
            
            if (offsetX != null && offsetX instanceof Float) {
                _offsetX = offsetX as Float;
            }
            if (offsetY != null && offsetY instanceof Float) {
                _offsetY = offsetY as Float;
            }
            if (offsetZ != null && offsetZ instanceof Float) {
                _offsetZ = offsetZ as Float;
            }
            if (isCalibrated != null && isCalibrated instanceof Boolean) {
                _isCalibrated = isCalibrated as Boolean;
            }
            
            System.println("Calibration loaded: " + _isCalibrated);
        }
    }

    // Get logged data (for export/analysis)
    function getLoggedData() as Array<Dictionary> {
        return _dataLog;
    }
}