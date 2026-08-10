# Build the Kids Club Check-in app

This is a small project, but it covers the useful bits of Flutter Bloc: buttons send events, a Bloc changes state, and the screen redraws from that state.

At the end, checking in a child adds a card to the screen. Checking out removes the last card. Reset clears everything.

## 1. Make a Flutter project

In a terminal, move to wherever you keep projects and run:

```bash
flutter create kids_club_check_in
cd kids_club_check_in
flutter pub add flutter_bloc
```

`flutter_bloc` gives us `BlocProvider`, `BlocBuilder`, and the `Bloc` class.

## 2. Add the picture

Make an `assets` folder. Put the supplied picture in it and call it `kid-check-in.jpg`.

```text
kids_club_check_in/
└── assets/
    └── kid-check-in.jpg
```

In `pubspec.yaml`, add the asset below `uses-material-design`:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/kid-check-in.jpg
```

Then run:

```bash
flutter pub get
```

If you use a different filename, change the filename here and in `Image.asset` in the screen file. They must match exactly.

## 3. Make the folders

Inside `lib`, make this structure:

```text
lib/
├── main.dart
└── check_in/
    ├── check_in_screen.dart
    └── bloc/
        ├── check_in_event.dart
        ├── check_in_state.dart
        └── check_in_bloc.dart
```

Keep these jobs separate:

- `check_in_screen.dart` is the UI.
- `check_in_event.dart` lists what a staff member did.
- `check_in_state.dart` holds what the screen currently needs to know.
- `check_in_bloc.dart` contains the rules.

The working versions of all five files are already in this project. Type them in yourself if you are learning, then compare your version with these files. Read the comments as you go; they explain the important Dart and Bloc words beside the code that uses them.

## 4. Start with the events

Open `lib/check_in/bloc/check_in_event.dart`.

There are three events:

```dart
class ChildCheckedIn extends CheckInEvent {}
class ChildCheckedOut extends CheckInEvent {}
class CheckInReset extends CheckInEvent {}
```

An **event** is just a message saying what happened. It does not change the count by itself. For example, the Check in button sends `ChildCheckedIn`.

`extends` means each of those classes belongs to the `CheckInEvent` family. That lets one Bloc receive all three kinds of event.

## 5. Look at the state

Open `lib/check_in/bloc/check_in_state.dart`.

The state has one value:

```dart
final int childrenCheckedIn;
```

This is the current count. `final` means that one state object cannot be changed after it has been created. Instead of changing an old state, Bloc makes a new one. That is why the UI stays predictable.

`const CheckInState(childrenCheckedIn: 0)` is the starting state: no children are checked in.

## 6. Follow the Bloc rules

Open `lib/check_in/bloc/check_in_bloc.dart`.

The important shape is:

```dart
class CheckInBloc extends Bloc<CheckInEvent, CheckInState> {
```

It reads as: “this Bloc takes `CheckInEvent`s and gives out `CheckInState`s.”

Each `on<...>` block handles one event:

```text
ChildCheckedIn   → current count + 1
ChildCheckedOut  → current count - 1, but never below 0
CheckInReset     → 0
```

`emit(...)` is the key word here. It publishes the next state. When the Bloc emits a state, widgets listening with `BlocBuilder` rebuild themselves.

## 7. Connect the Bloc to Flutter

Open `lib/main.dart`.

`BlocProvider` creates `CheckInBloc` once and puts it above the rest of the app. Any widget below it can then find that Bloc.

```dart
BlocProvider(
  create: (_) => CheckInBloc(),
  child: const KidsClubApp(),
)
```

The `_` is an unused parameter. Dart uses it to say “this value exists, but I do not need it here.”

## 8. Build the screen

Open `lib/check_in/check_in_screen.dart`.

There are two important directions of communication:

```text
Button → context.read<CheckInBloc>().add(ChildCheckedIn())
Bloc   → BlocBuilder<CheckInBloc, CheckInState> → rebuilt UI
```

### What happens when staff press **Check in**

This is the same pattern shown in the Bloc diagram, using this app's actual files:

```mermaid
flowchart LR
    UI([UI<br/>CheckInScreen])
    B{{Bloc<br/>CheckInBloc}}
    D[Data<br/>Future repository, database, or API]

    UI -->|events<br/>ChildCheckedIn<br/>ChildCheckedOut<br/>CheckInReset| B
    B -->|states<br/>CheckInState| UI
    B -.->|future request| D
    D -.->|future response| B
```

Read it from left to right:

1. `main.dart` creates one `CheckInBloc` inside `BlocProvider` and opens `CheckInScreen`.
2. The staff member taps the **Check in** button on `CheckInScreen`.
3. The UI sends `ChildCheckedIn` to the Bloc. The button does not change the number itself.
4. `CheckInBloc` handles that event, adds one to the existing count, and emits a new `CheckInState`.
5. The Bloc sends the state back to the UI. `BlocBuilder` notices it and rebuilds the relevant part of `CheckInScreen`.
6. The count changes and `GridView.builder` creates one more child card.

The dashed **Data** arrows are future work. The current app has no database or API, so `CheckInBloc` currently changes the count in memory only.

The other two actions use the same loop:

| Button | Event | New state |
| --- | --- | --- |
| Check in | `ChildCheckedIn` | Count increases by 1. |
| Check out | `ChildCheckedOut` | Count decreases by 1, never below 0. |
| Reset | `CheckInReset` | Count becomes 0 and the cards disappear. |

### The bigger Bloc architecture picture

![Bloc architecture: UI sends events to Bloc; Bloc returns states to UI; Bloc requests data and receives responses.](docs/images/bloc-architecture-overview.png)

Image based on the [official Bloc architecture guide](https://bloclibrary.dev/architecture/).

The picture shows a larger app with three parts:

```text
UI  →  Bloc  →  Data
↑       ↓        ↑
└─ states ────── responses
```

- **UI** is the screen, buttons, and cards. In this app, that is `CheckInScreen`.
- **Bloc** handles an event and decides which state comes next. In this app, that is `CheckInBloc`.
- **Data** is where a larger app gets or saves information: a database, web API, or local storage.

This check-in app does not have a data layer yet. It keeps the number only in memory, so closing the app returns it to zero. Later, when you save real child names, add a repository and data provider between `CheckInBloc` and the database or API. The UI should still talk only to the Bloc; it should not call the database directly.

`context.read<CheckInBloc>()` finds the Bloc that `main.dart` provided. `.add(...)` sends it an event.

`BlocBuilder` gets the latest `CheckInState`. The screen uses `state.childrenCheckedIn` for both the big number and `GridView.builder`:

```dart
itemCount: count
```

That line is why one extra child card appears with every check-in. When the count returns to zero, the grid is replaced by the “No children” message.

The photo is loaded with:

```dart
Image.asset('assets/kid-check-in.jpg')
```

`Image.asset` means “load an image bundled inside this Flutter app.” `ClipOval` makes the photo round, and `BoxFit.cover` fills that round space without stretching the image.

## 9. Run it

```bash
flutter run
```

Try this sequence:

1. Start at 0.
2. Check in three children.
3. Check out one child and make sure the third card disappears.
4. Press reset and make sure the number and all cards disappear.

If you change code while the app is running, save it and press `r` in the terminal. Use `R` when a full restart is needed.

## 10. Test it without opening the app

Open `test/widget_test.dart`. This is the same user journey written as an automated test.

Run it from the project folder:

```bash
flutter test
```

The test does this:

```text
build app → expect 0 → tap Check in → expect Child 1
          → tap Check in → expect Child 2
          → tap Check out → expect Child 2 is gone
          → tap Reset → expect 0
```

The useful test words are:

- `testWidgets` — one Flutter UI test.
- `WidgetTester` — a pretend user for the test.
- `pumpWidget` — puts the app on the test screen.
- `tap` — presses a button in the test.
- `pump` — gives Flutter a frame to redraw after that tap.
- `find` — locates text, icons, or widgets on screen.
- `expect` — checks that the result is what you expected.
- `findsOneWidget` — exactly one matching item must exist.
- `findsNothing` — no matching item must exist.

## 11. Before you move on

Run both checks:

```bash
flutter analyze
flutter test
```

When this makes sense, the next real step is to store a list of names instead of only a number. That will teach you how state can hold more than one piece of data.
