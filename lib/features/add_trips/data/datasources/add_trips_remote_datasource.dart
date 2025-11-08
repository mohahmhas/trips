// lib/features/add_trips/data/datasources/add_trips_remote_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../trips/domain/entities/trip.dart';

abstract class AddTripsRemoteDataSource {
  Future<void> addTrip(Trip trip);
  Future<void> updateTrip(Trip trip);
  Future<void> deleteTrip(String tripId);
}

class AddTripsRemoteDataSourceImpl implements AddTripsRemoteDataSource {
  final FirebaseFirestore firestore;

  AddTripsRemoteDataSourceImpl(this.firestore);

  @override
  Future<void> addTrip(Trip trip) async {
    try {
      final tripRef = firestore.collection('trips').doc(trip.id);

      // Add main trip document
      await tripRef.set({
        'id': trip.id,
        'status': trip.status,
        'title': trip.title,
        'dates': {
          'start': trip.dates.start,
          'end': trip.dates.end,
        },
        'unfinished_tasks': trip.unfinishedTasks,
        'cover_image': trip.coverImage,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Add participants as subcollection
      if (trip.participants.isNotEmpty) {
        final participantsRef = tripRef.collection('participants');
        final batch = firestore.batch();

        for (var participant in trip.participants) {
          final docRef = participantsRef.doc();
          batch.set(docRef, {
            'name': participant.name,
            'avatar_url': participant.avatarUrl,
          });
        }

        await batch.commit();
      }
    } on FirebaseException catch (e) {
      throw Exception('Firebase error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to add trip: ${e.toString()}');
    }
  }

  @override
  Future<void> updateTrip(Trip trip) async {
    try {
      final tripRef = firestore.collection('trips').doc(trip.id);

      await tripRef.update({
        'status': trip.status,
        'title': trip.title,
        'dates': {
          'start': trip.dates.start,
          'end': trip.dates.end,
        },
        'unfinished_tasks': trip.unfinishedTasks,
        'cover_image': trip.coverImage,
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Update participants
      final participantsRef = tripRef.collection('participants');

      // Delete existing participants
      final existingDocs = await participantsRef.get();
      final batch = firestore.batch();

      for (var doc in existingDocs.docs) {
        batch.delete(doc.reference);
      }

      // Add updated participants
      for (var participant in trip.participants) {
        final docRef = participantsRef.doc();
        batch.set(docRef, {
          'name': participant.name,
          'avatar_url': participant.avatarUrl,
        });
      }

      await batch.commit();
    } on FirebaseException catch (e) {
      throw Exception('Firebase error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update trip: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteTrip(String tripId) async {
    try {
      final tripRef = firestore.collection('trips').doc(tripId);

      // Delete participants subcollection first
      final participantsRef = tripRef.collection('participants');
      final participantDocs = await participantsRef.get();
      final batch = firestore.batch();

      for (var doc in participantDocs.docs) {
        batch.delete(doc.reference);
      }

      // Delete main trip document
      batch.delete(tripRef);

      await batch.commit();
    } on FirebaseException catch (e) {
      throw Exception('Firebase error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to delete trip: ${e.toString()}');
    }
  }
}