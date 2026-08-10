
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'check_in/bloc/check_in_bloc.dart';
import 'check_in/check_in_screen.dart';

// Every Flutter app starts in main(). runApp puts the first widget on screen.
void main() {
  runApp(
    // BlocProvider creates one CheckInBloc and shares it with every widget
    // below it in the widget tree, including CheckInScreen.
    BlocProvider(
      // `_` is the BuildContext parameter. We do not need it here.
      create: (_) => CheckInBloc(),
      child: const KidsClubApp(),
    ),
  );
}

// A StatelessWidget has no changing data of its own. The changing count lives
// in CheckInBloc instead, so this app-shell widget can stay stateless.
class KidsClubApp extends StatelessWidget {
  const KidsClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Hide Flutter's red DEBUG banner for a cleaner learning app.
      debugShowCheckedModeBanner: false,
      // Supply a consistent Material Design colour scheme across the app.
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      // The first screen Flutter displays.
      home: const CheckInScreen(),
    );
  }
}
