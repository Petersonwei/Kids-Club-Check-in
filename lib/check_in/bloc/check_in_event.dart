
// EVENTS
// ------
// An event describes something the user did. Events do not contain UI widgets
// or change data themselves. The Bloc receives them and decides what to do.

// This abstract parent class lets CheckInBloc accept any check-in event.
// You never create CheckInEvent directly; use one of its child classes below.
abstract class CheckInEvent {}

// Sent when staff press the "Check in" button.
class ChildCheckedIn extends CheckInEvent {}

// Sent when staff press the "Check out" button.
class ChildCheckedOut extends CheckInEvent {}

// Sent when staff press the reset button to start a new session.
class CheckInReset extends CheckInEvent {}
