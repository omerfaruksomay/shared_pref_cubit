import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_pref/services/trip_service.dart';
import 'package:shared_pref/viewmodels/trip_cubit.dart';
import 'package:shared_pref/views/trips_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<TripService>(
      create: (context) => SharedPrefsTripService(),
      child: BlocProvider(
        create: (context) => TripCubit(
          context.read<TripService>(),
        ),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Flutter Demo',
          theme: ThemeData(
            useMaterial3: true,
          ),
          home: const TripsPage(),
        ),
      ),
    );
  }
}
