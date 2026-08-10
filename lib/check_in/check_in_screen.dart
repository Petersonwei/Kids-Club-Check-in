import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/check_in_bloc.dart';
import 'bloc/check_in_event.dart';
import 'bloc/check_in_state.dart';

// This screen only displays state and sends events. The check-in rules live in
// CheckInBloc, which keeps UI code separate from business logic.
class CheckInScreen extends StatelessWidget {
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kids Club Check-in'),
        centerTitle: true,
      ),

      // BlocBuilder listens to CheckInBloc. Whenever the Bloc emits a new
      // CheckInState, only this builder runs again with the latest state.
      body: BlocBuilder<CheckInBloc, CheckInState>(
        builder: (context, state) {
          // Pull the value out once so the UI code below is easier to read.
          final count = state.childrenCheckedIn;
          final countLabel = count == 1
              ? 'child checked in'
              : 'children checked in';

          return Column(
            children: [
              // This top card displays the total attendance.
              Card(
                margin: const EdgeInsets.all(24),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        '$count',
                        key: const Key('checkedInCount'),
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      Text(
                        countLabel,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),

              // Expanded fills the remaining vertical space with either an
              // empty message or one visual card for each checked-in child.
              Expanded(
                child: count == 0
                    ? const Center(
                        child: Text(
                          'No children are checked in yet.',
                          key: Key('emptyCheckInState'),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        // `itemCount` determines how many child cards appear.
                        itemCount: count,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemBuilder: (context, index) {
                          // Grid indexes start at 0, but people expect labels
                          // to start at 1.
                          final childNumber = index + 1;

                          return Card(
                            key: Key('childCard$childNumber'),
                            color: Theme.of(
                              context,
                            ).colorScheme.secondaryContainer,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Image.asset = load the bundled child photo.
                                // It appears once on each child card so staff
                                // can see a visual card for every check-in.
                                ClipOval(
                                  child: Image.asset(
                                    'assets/kid-check-in.jpg',
                                    width: 64,
                                    height: 64,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('Child $childNumber'),
                                const Text('Checked in'),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),

      // These two main action buttons remain visible at the bottom.
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('checkInButton'),
                // read<CheckInBloc>() finds the Bloc provided in main.dart.
                // add(...) sends the event; the Bloc handles the count change.
                onPressed: () =>
                    context.read<CheckInBloc>().add(ChildCheckedIn()),
                icon: const Icon(Icons.add),
                label: const Text('Check in'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('checkOutButton'),
                onPressed: () =>
                    context.read<CheckInBloc>().add(ChildCheckedOut()),
                icon: const Icon(Icons.remove),
                label: const Text('Check out'),
              ),
            ),
          ],
        ),
      ),

      // Reset is a smaller separate action: it clears every visual child card
      // because it emits a state with a count of zero.
      floatingActionButton: FloatingActionButton.small(
        key: const Key('resetButton'),
        tooltip: 'Reset check-in count',
        onPressed: () => context.read<CheckInBloc>().add(CheckInReset()),
        child: const Icon(Icons.restart_alt),
      ),
    );
  }
}
