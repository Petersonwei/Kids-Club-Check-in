import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kids_club_check_in/check_in/bloc/check_in_bloc.dart';
import 'package:kids_club_check_in/main.dart';

void main() {
  // `testWidgets` creates a fake Flutter screen where we can test taps and
  // visible text without opening a real emulator or browser.
  testWidgets('staff can check in, check out, and reset children',
      (WidgetTester tester) async {
    // `pumpWidget` builds the app for the test. CheckInScreen needs a
    // BlocProvider above it, just like it does when main.dart runs the app.
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => CheckInBloc(),
        child: const KidsClubApp(),
      ),
    );

    // `expect` checks that something is true. `find.text` looks for text
    // currently visible on screen.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('No children are checked in yet.'), findsOneWidget);

    // `tap` pretends that staff pressed the Check in button. `pump` gives
    // Flutter one frame to redraw after the Bloc emits its new state.
    await tester.tap(find.text('Check in'));
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
    expect(find.text('Child 1'), findsOneWidget);

    // Check in one more child and verify the second visual child card exists.
    await tester.tap(find.text('Check in'));
    await tester.pump();

    expect(find.text('2'), findsOneWidget);
    expect(find.text('Child 2'), findsOneWidget);

    // Check out removes the final child card and reduces the total.
    await tester.tap(find.text('Check out'));
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
    expect(find.text('Child 2'), findsNothing);

    // `byTooltip` finds the reset FloatingActionButton by its tooltip text.
    await tester.tap(find.byTooltip('Reset check-in count'));
    await tester.pump();

    expect(find.text('0'), findsOneWidget);
    expect(find.text('No children are checked in yet.'), findsOneWidget);
  });
}
