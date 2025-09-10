import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.System;

using Toybox.WatchUi as Ui;

class MotionTrackerDelegate extends WatchUi.BehaviorDelegate {
    private var _view as MotionTrackerView;

    function initialize(view as MotionTrackerView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    // Handle touchscreen tap or select button (primary action)
    function onSelect() as Boolean {
        if (_view.isTracking()) {
            _view.stopTracking();
            System.println("Stopping tracking via button");
        } else {
            _view.startTracking();
            System.println("Starting tracking via button");
        }
        return true;
    }

    // Handle menu button or long press (secondary action)  
    function onMenu() as Boolean {
        System.println("Menu button pressed");
        
        var menu = new WatchUi.Menu2({:title=>"Motion Tracker"});
        
        if (_view.isTracking()) {
            menu.addItem(new WatchUi.MenuItem(
                "Stop Tracking",
                null,
                :stop_tracking,
                {}
            ));
        } else {
            menu.addItem(new WatchUi.MenuItem(
                "Start Tracking", 
                null,
                :start_tracking,
                {}
            ));
        }
        
        menu.addItem(new WatchUi.MenuItem(
            "Reset Data",
            null,
            :reset_data,
            {}
        ));
        
        menu.addItem(new WatchUi.MenuItem(
            "Calibrate",
            null,
            :calibrate,
            {}
        ));

        menu.addItem(new WatchUi.MenuItem(
            "Cycle Mode",
            null,
            :cycle_mode,
            {}
        ));

        WatchUi.pushView(menu, new MotionTrackerMenuDelegate(_view), WatchUi.SLIDE_UP);
        return true;
    }

    // Handle back button press - exit app
    function onBack() as Boolean {
        if (_view.isTracking()) {
            _view.stopTracking();
            System.println("Stopping tracking on back");
        }
        return false; // Allow default back behavior (exit app)
    }

    // Handle key press events for physical buttons
    function onKey(key) as Boolean {
        System.println("Key pressed: " + key);
        
        if (key == WatchUi.KEY_ENTER) {
            // Main button pressed - toggle tracking
            return onSelect();
        } else if (key == WatchUi.KEY_DOWN) {
            // Down button - cycle display mode
            _view.cycleDisplayMode();
            return true;
        }
        
        return false;
    }
}

class MotionTrackerMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _view as MotionTrackerView;

    function initialize(view as MotionTrackerView) {
        Menu2InputDelegate.initialize();
        _view = view;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        
        if (id == :start_tracking) {
            _view.startTracking();
        } else if (id == :stop_tracking) {
            _view.stopTracking();
        } else if (id == :reset_data) {
            _view.resetData();
        } else if (id == :calibrate) {
            _view.calibrate();
        } else if (id == :cycle_mode) {
            _view.cycleDisplayMode();
        }
        
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}