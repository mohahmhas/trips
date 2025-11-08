//remoteDataSource trips
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/trip_model.dart';

abstract class TripsRemoteDataSource {
  Future<List<TripModel>> getTrips();
  Future<void> addTrip(TripModel trip);
  Future<void> updateTripStatus({required String tripId, required String newStatus});
}

class TripsRemoteDataSourceImpl implements TripsRemoteDataSource {
  final FirebaseFirestore firestore;

  TripsRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<TripModel>> getTrips() async {
    final snapshot = await firestore.collection('trips').get();
    debugPrint('Trips: ${snapshot.docs.length}');
    return snapshot.docs.map((doc) {
      final data = doc.data();
      debugPrint('Trip: $data');
      return TripModel.fromJson(data);
    }).toList();

  }

  @override
  Future<void> addTrip(TripModel trip) async {
    try {
      await firestore.collection('trips').doc(trip.id).set(trip.toJson());
    } catch (e) {
      throw Exception('Failed to add trip: $e');
    }
  }


  @override
  Future<void> updateTripStatus({required String tripId, required String newStatus}) async {
    try {
      await firestore.collection('trips').doc(tripId).update({'status': newStatus});
    } catch (e) {
      throw Exception('Failed to update trip status: $e');
    }
  }
}
