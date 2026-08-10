import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'check_in/bloc/check_in_bloc.dart';
import 'check_in/check_in_screen.dart';

void main() {
  runApp(
    BlocProvider(
      create: (_) => CheckInBloc(),
      child: const KidsClubApp(),
    ),
  );
}

class KidsClubApp extends StatelessWidget {
  const KidsClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const CheckInScreen(),
    );
  }
}