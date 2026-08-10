
import 'package:flutter_bloc/flutter_bloc.dart';

import 'check_in_event.dart';
import 'check_in_state.dart';

// BLOC
// ----
// Bloc<Event, State> listens for events, runs the business rule for each one,
// then emits the next state. It does not know anything about buttons or layout.
class CheckInBloc extends Bloc<CheckInEvent, CheckInState> {
  // `super(...)` gives the Bloc its first state: no children checked in.
  CheckInBloc() : super(const CheckInState(childrenCheckedIn: 0)) {
    // Register the rule for a check-in event.
    on<ChildCheckedIn>((event, emit) {
      // Read the current state, add one, and publish a brand-new state.
      emit(CheckInState(childrenCheckedIn: state.childrenCheckedIn + 1));
    });

    // Register the rule for a check-out event.
    on<ChildCheckedOut>((event, emit) {
      // A count cannot be negative. If it is already zero, keep it at zero.
      final nextCount = state.childrenCheckedIn > 0
          ? state.childrenCheckedIn - 1
          : 0;

      // Tell all listeners (such as BlocBuilder) about the new count.
      emit(CheckInState(childrenCheckedIn: nextCount));
    });

    // Register the rule for starting a new check-in session.
    on<CheckInReset>((event, emit) {
      emit(const CheckInState(childrenCheckedIn: 0));
    });
  }
}
