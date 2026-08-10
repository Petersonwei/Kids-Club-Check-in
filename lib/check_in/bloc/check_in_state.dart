
// STATE
// -----
// A state is a snapshot of the data the screen needs to show at one moment.
// Each time the count changes, the Bloc creates and emits a NEW state.

class CheckInState {
  // `required` means callers must supply a value for childrenCheckedIn.
  // `const` lets Dart reuse the object when the value is known, such as zero.
  const CheckInState({required this.childrenCheckedIn});

  // `final` prevents this value changing after the state has been created.
  // This makes states predictable: old states always keep their old value.
  final int childrenCheckedIn;
}
