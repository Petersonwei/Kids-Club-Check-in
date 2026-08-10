import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_club_check_in/check_in/bloc/check_in_bloc.dart';
import 'package:kids_club_check_in/main.dart';
import 'package:patrol/patrol.dart';

// This creates the app the same way main() does, but Patrol must use
// pumpWidgetAndSettle instead of runApp() when it runs on a device.
Future<void> pumpKidsClubApp(PatrolIntegrationTester $) {
  return $.pumpWidgetAndSettle(
    BlocProvider(create: (_) => CheckInBloc(), child: const KidsClubApp()),
  );
}

void main() {
  patrolTest('starts with no children checked in', ($) async {
    await pumpKidsClubApp($);

    expect($(#checkedInCount).text, '0');
    expect($(#emptyCheckInState), findsOneWidget);
  });

  patrolTest('checking in one child shows the first child card', ($) async {
    await pumpKidsClubApp($);

    await $(#checkInButton).tap();

    expect($(#checkedInCount).text, '1');
    expect($(#childCard1), findsOneWidget);
    expect($(#childCard2), findsNothing);
  });

  patrolTest('checking in several children adds one card per child', ($) async {
    await pumpKidsClubApp($);

    await $(#checkInButton).tap();
    await $(#checkInButton).tap();
    await $(#checkInButton).tap();

    expect($(#checkedInCount).text, '3');
    expect($(#childCard1), findsOneWidget);
    expect($(#childCard2), findsOneWidget);

    // GridView.builder creates only cards that are on screen. On a browser the
    // third card can begin below the fold, so scroll until Patrol can see it.
    await $(#childCard3).scrollTo();
    expect($(#childCard3), findsOneWidget);
  });

  patrolTest('checking out removes the latest child card', ($) async {
    await pumpKidsClubApp($);
    await $(#checkInButton).tap();
    await $(#checkInButton).tap();

    await $(#checkOutButton).tap();

    expect($(#checkedInCount).text, '1');
    expect($(#childCard1), findsOneWidget);
    expect($(#childCard2), findsNothing);
  });

  patrolTest('checking out at zero never creates a negative count', ($) async {
    await pumpKidsClubApp($);

    await $(#checkOutButton).tap();

    expect($(#checkedInCount).text, '0');
    expect($(#emptyCheckInState), findsOneWidget);
  });

  patrolTest('reset clears every checked-in child', ($) async {
    await pumpKidsClubApp($);
    await $(#checkInButton).tap();
    await $(#checkInButton).tap();

    await $(#resetButton).tap();

    expect($(#checkedInCount).text, '0');
    expect($(#emptyCheckInState), findsOneWidget);
    expect($(#childCard1), findsNothing);
    expect($(#childCard2), findsNothing);
  });
}
