import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../viewmodels/trip_cubit.dart';
import '../models/trip.dart';

class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  final TextEditingController _placeCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TripCubit>();

    return Scaffold(
      backgroundColor: Colors.grey[600],
      appBar: AppBar(
        backgroundColor: Colors.grey[600],
        elevation: 4,
        centerTitle: true,
        title: const Text(
          "Add Trip",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // input + save
          Material(
            color: Colors.grey[600],
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _placeCtrl,
                    cursorColor: Colors.white70,
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[800],
                      hintStyle: const TextStyle(color: Colors.white70),
                      hintText: "Place Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    onPressed: () {
                      final text = _placeCtrl.text.trim();
                      if (text.isNotEmpty) {
                        final trip = Trip(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          placeName: text,
                          times: 0,
                          isVisited: false,
                        );
                        cubit.addTrip(trip);
                        _placeCtrl.clear();
                      }
                    },
                    child: const Text(
                      'Save',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Divider(color: Colors.grey[800], height: 1),
              ],
            ),
          ),

          // liste kısmı
          Expanded(
            child: BlocBuilder<TripCubit, TripState>(
              builder: (context, state) {
                if (state.status == TripStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == TripStatus.error) {
                  return Center(
                      child: Text(
                    state.error ?? "Error",
                    style: const TextStyle(color: Colors.redAccent),
                  ));
                }
                if (state.trips.isEmpty) {
                  return const Center(
                    child: Text("No trips yet",
                        style: TextStyle(color: Colors.white70)),
                  );
                }

                final trips = state.trips;
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 10, 8, 16),
                  itemCount: trips.length,
                  physics: const ClampingScrollPhysics(),
                  itemBuilder: (context, index) {
                    final trip = trips[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        tileColor: Colors.grey[800],
                        leading: IconButton(
                          icon: Icon(
                            trip.isVisited
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: Colors.white70,
                          ),
                          onPressed: () => cubit.toggleVisited(trip),
                        ),
                        title: Text(
                          trip.placeName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (child, anim) =>
                              FadeTransition(opacity: anim, child: child),
                          child: trip.isVisited
                              ? Row(
                                  key: const ValueKey('visited'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove,
                                          color: Colors.white70, size: 20),
                                      onPressed: () =>
                                          cubit.decrementTimes(trip),
                                    ),
                                    Text(
                                      '${trip.times} times visited',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 16),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add,
                                          color: Colors.white70, size: 20),
                                      onPressed: () =>
                                          cubit.incrementTimes(trip),
                                    ),
                                  ],
                                )
                              : const Text(
                                  'Not visited yet',
                                  key: ValueKey('notVisited'),
                                  style: TextStyle(color: Colors.white70),
                                ),
                        ),
                        trailing: IconButton(
                          icon:
                              const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => cubit.deleteTrip(trip),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
