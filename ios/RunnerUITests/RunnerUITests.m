// Add this file to the RunnerUITests Xcode UI-testing target described in
// docs/patrol-spike.md. Patrol uses this Objective-C macro to bridge Xcode's
// UI-test runner to the same Dart tests in patrol_test/ used by Android.
@import XCTest;
@import patrol;
@import ObjectiveC.runtime;

PATROL_INTEGRATION_TEST_IOS_RUNNER(RunnerUITests)
