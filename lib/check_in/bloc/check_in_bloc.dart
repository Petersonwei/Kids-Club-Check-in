import 'package:flutter_bloc/flutter_bloc.dart';

import 'check_in_event.dart';
import 'check_in_state.dart';

class CheckInBloc extends Bloc<CheckInEvent, CheckInState> {
  CheckInBloc() : super(const CheckInState(childrenCheckedIn: 0)) {
    on<ChildCheckedIn>((event, emit) {
      emit(CheckInState(childrenCheckedIn: state.childrenCheckedIn + 1));
    });

    on<ChildCheckedOut>((event, emit) {
      final nextCount = state.childrenCheckedIn > 0
          ? state.childrenCheckedIn - 1
          : 0;
      emit(CheckInState(childrenCheckedIn: nextCount));
    });

    on<CheckInReset>((event, emit) {
      emit(const CheckInState(childrenCheckedIn: 0));
    });
  }
}