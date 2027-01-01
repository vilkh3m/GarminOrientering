import Toybox.Activity;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Test;

// Unit tests, compiled only with the -t option of monkeyc

// One degree of latitude (or of longitude on the equator) in meters
(:test)
const ONE_DEGREE_M = 111194.93d;

// Exposes the values calculated by the view, with helpers for the tests
// (outside a class the helpers would be run as tests themselves)
(:test)
class TestableView extends VilkOrienteeringView {

    function initialize() {
        VilkOrienteeringView.initialize();
    }

    function getDistance() as Double {
        return distance;
    }

    function getBearing() as Double {
        return bearing;
    }

    function getTotal() as Double {
        return totalDistanceFromLap;
    }

    function getResetCount() as Number {
        return resetCount;
    }

    // Simulate one second of the activity at the given position
    function moveTo(latitude as Double, longitude as Double, timerState as Activity.TimerState) as Void {
        var info = new Activity.Info();
        info.timerState = timerState;
        info.elapsedTime = 1000;
        info.currentLocation = testLocation(latitude, longitude);
        compute(info);
    }

    static function testLocation(latitude as Double, longitude as Double) as Position.Location {
        return new Position.Location({:latitude => latitude, :longitude => longitude, :format => :degrees});
    }

    static function assertNear(actual as Double, expected as Double, tolerance as Double) as Void {
        Test.assertMessage((actual - expected).abs() <= tolerance, "Expected " + expected + ", got " + actual);
    }
}

(:test)
function distanceOfOneDegree(logger as Test.Logger) as Boolean {
    var view = new TestableView();
    TestableView.assertNear(view.calculateDistance(TestableView.testLocation(0.0d, 0.0d), TestableView.testLocation(1.0d, 0.0d)), ONE_DEGREE_M, 1.0d);
    TestableView.assertNear(view.calculateDistance(TestableView.testLocation(0.0d, 0.0d), TestableView.testLocation(0.0d, 1.0d)), ONE_DEGREE_M, 1.0d);
    TestableView.assertNear(view.calculateDistance(TestableView.testLocation(54.0d, 18.0d), TestableView.testLocation(54.0d, 18.0d)), 0.0d, 0.01d);
    return true;
}

(:test)
function bearingInFourDirections(logger as Test.Logger) as Boolean {
    var view = new TestableView();
    var origin = TestableView.testLocation(0.0d, 0.0d);
    TestableView.assertNear(view.calculateBearing(origin, TestableView.testLocation(1.0d, 0.0d)), 0.0d, 0.01d);
    TestableView.assertNear(view.calculateBearing(origin, TestableView.testLocation(0.0d, 1.0d)), 90.0d, 0.01d);
    TestableView.assertNear(view.calculateBearing(origin, TestableView.testLocation(-1.0d, 0.0d)), 180.0d, 0.01d);
    TestableView.assertNear(view.calculateBearing(origin, TestableView.testLocation(0.0d, -1.0d)), 270.0d, 0.01d);
    return true;
}

(:test)
function nothingIsMeasuredBeforeStart(logger as Test.Logger) as Boolean {
    var view = new TestableView();
    view.moveTo(0.0d, 0.0d, Activity.TIMER_STATE_OFF);
    view.moveTo(1.0d, 0.0d, Activity.TIMER_STATE_OFF);
    TestableView.assertNear(view.getDistance(), 0.0d, 0.01d);
    TestableView.assertNear(view.getTotal(), 0.0d, 0.01d);
    return true;
}

(:test)
function totalIsNotCountedWhilePaused(logger as Test.Logger) as Boolean {
    var view = new TestableView();
    view.moveTo(0.0d, 0.0d, Activity.TIMER_STATE_ON);
    view.moveTo(1.0d, 0.0d, Activity.TIMER_STATE_ON);
    view.moveTo(2.0d, 0.0d, Activity.TIMER_STATE_PAUSED);
    TestableView.assertNear(view.getDistance(), 2 * ONE_DEGREE_M, 1.0d);
    TestableView.assertNear(view.getTotal(), ONE_DEGREE_M, 1.0d);

    // The part covered during the pause is not added after resuming
    view.moveTo(3.0d, 0.0d, Activity.TIMER_STATE_ON);
    TestableView.assertNear(view.getTotal(), 2 * ONE_DEGREE_M, 1.0d);
    return true;
}

(:test)
function lapSetsNewReferencePoint(logger as Test.Logger) as Boolean {
    var view = new TestableView();
    view.moveTo(0.0d, 0.0d, Activity.TIMER_STATE_ON);
    view.moveTo(1.0d, 0.0d, Activity.TIMER_STATE_ON);
    view.onTimerLap();
    view.moveTo(1.0d, 0.0d, Activity.TIMER_STATE_ON);
    TestableView.assertNear(view.getDistance(), 0.0d, 0.01d);
    TestableView.assertNear(view.getTotal(), 0.0d, 0.01d);
    Test.assertEqual(view.getResetCount(), 1);

    view.moveTo(0.0d, 0.0d, Activity.TIMER_STATE_ON);
    TestableView.assertNear(view.getDistance(), ONE_DEGREE_M, 1.0d);
    TestableView.assertNear(view.getBearing(), 180.0d, 0.01d);
    return true;
}

(:test)
function timerResetClearsEverything(logger as Test.Logger) as Boolean {
    var view = new TestableView();
    view.moveTo(0.0d, 0.0d, Activity.TIMER_STATE_ON);
    view.onTimerLap();
    view.moveTo(1.0d, 0.0d, Activity.TIMER_STATE_ON);
    view.moveTo(2.0d, 0.0d, Activity.TIMER_STATE_ON);
    view.onTimerReset();
    TestableView.assertNear(view.getDistance(), 0.0d, 0.01d);
    TestableView.assertNear(view.getTotal(), 0.0d, 0.01d);
    Test.assertEqual(view.getResetCount(), 0);
    return true;
}
