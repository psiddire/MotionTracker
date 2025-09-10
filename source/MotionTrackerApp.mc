import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

using Toybox.WatchUi as Ui;

class MotionTrackerApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here  
    function getInitialView() as [Ui.Views] or [Ui.Views, Ui.InputDelegates] {
        var view = new MotionTrackerView();
        var delegate = new MotionTrackerDelegate(view);
        return [ view, delegate ];
    }

}

function getApp() as MotionTrackerApp {
    return Application.getApp() as MotionTrackerApp;
}