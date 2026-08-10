# Kids Club Check-in

A small Flutter app for practising Bloc. Tap **Check in** to add a child, **Check out** to remove the latest child, and the reset button to clear the session.

![Kids Club Check-in screen](docs/images/kids-club-check-in-screen.png)

## Run it

From this folder:

```bash
flutter pub get
flutter run
```

If Flutter asks where to run it, pick your phone, emulator, or Chrome. While it is running, save a file and press `r` in the terminal to see the change straight away.

To check the project before you are done:

```bash
flutter analyze
flutter test
```

## Where to look first

```text
lib/
├── main.dart                         starts the app and provides the Bloc
└── check_in/
    ├── check_in_screen.dart          the visible screen
    └── bloc/
        ├── check_in_event.dart       things the staff can do
        ├── check_in_state.dart       the current check-in count
        └── check_in_bloc.dart        the rules for changing that count
```

The code is deliberately commented for a first-time Bloc learner.

## Tutorial

Read [TUTORIAL.md](TUTORIAL.md) and work through it in order. It explains the app from a blank Flutter project, including the image, Bloc flow, and the test.
