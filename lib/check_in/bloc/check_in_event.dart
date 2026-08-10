
abstract class CheckInEvent {}

class ChildCheckedIn extends CheckInEvent {}

class ChildCheckedOut extends CheckInEvent {}

class CheckInReset extends CheckInEvent {}