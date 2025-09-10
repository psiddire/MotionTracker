import Toybox.Lang;
import Toybox.WatchUi;

class MotionTrackerDelegate extends WatchUi.BehaviorDelegate {
    private var _view as MotionTrackerView;

    function initialize(view as MotionTrackerView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    // Handle menu button press
    function onMenu() as Boolean {
        var menu = new WatchUi.Menu2({:title=>"Motion Tracker"});
        
        if (_view.isTracking()) {
            menu.addItem(new WatchUi.MenuItem(
                Rez.Strings.StopTracking,
                null,
                :stop_tracking,
                {}
            ));
        } else {
            menu.addItem(new WatchUi.MenuItem(
                Rez.Strings.StartTracking,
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

        WatchUi.pushView(menu, new MotionTrackerMenuDelegate(_view), WatchUi.SLIDE_UP);
        return true;
    }

    // Handle select button press
    function onSelect() as Boolean {
        if (_view.isTracking()) {
            _view.stopTracking();
        } else {
            _view.startTracking();
        }
        return true;
    }

    // Handle back button press
    function onBack() as Boolean {
        if (_view.isTracking()) {
            _view.stopTracking();
        }
        return false; // Allow default back behavior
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
        }
        
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}