
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/check_in_bloc.dart';
import 'bloc/check_in_event.dart';
import 'bloc/check_in_state.dart';

class CheckInScreen extends StatelessWidget {
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kids Club Check-in'),
        centerTitle: true,
      ),
      body: Center(
        child: BlocBuilder<CheckInBloc, CheckInState>(
          builder: (context, state) {
            final count = state.childrenCheckedIn;
            final label = count == 1 ? 'child checked in' : 'children checked in';

            return Column(
              children: [
                Card(
                  margin: const EdgeInsets.all(24),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          '$count',
                          style: Theme.of(context).textTheme.displayLarge,
                        ),
                        Text(label,
                            style: Theme.of(context).textTheme.titleLarge),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: count == 0
                      ? const Center(
                          child: Text('No children are checked in yet.'),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: count,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemBuilder: (context, index) {
                            final childNumber = index + 1;
                            return Card(
                              color: Theme.of(context).colorScheme.secondaryContainer,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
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
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => context
                    .read<CheckInBloc>()
                    .add(ChildCheckedIn()),
                icon: const Icon(Icons.add),
                label: const Text('Check in'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context
                    .read<CheckInBloc>()
                    .add(ChildCheckedOut()),
                icon: const Icon(Icons.remove),
                label: const Text('Check out'),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Reset check-in count',
        onPressed: () => context.read<CheckInBloc>().add(CheckInReset()),
        child: const Icon(Icons.restart_alt),
      ),
    );
  }
}