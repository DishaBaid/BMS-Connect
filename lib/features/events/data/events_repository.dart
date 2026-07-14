import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/event_model.dart';

final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  return EventsRepository(ref.read(firestoreProvider));
});

class EventsRepository {
  final FirebaseFirestore _firestore;

  EventsRepository(this._firestore);

  DocumentReference get _collegeRef =>
      _firestore.collection('colleges').doc('bmsce');

  // Stream active events
  Stream<List<EventModel>> getEvents() {
    return _collegeRef
        .collection('events')
        .orderBy('date', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => EventModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // Submit RSVP toggle
  Future<void> submitRSVP({
    required String eventId,
    required String userId,
    required String status, // 'yes', 'maybe', 'no'
  }) async {
    final batch = _firestore.batch();

    final rsvpRef = _collegeRef
        .collection('events')
        .doc(eventId)
        .collection('rsvps')
        .doc(userId);

    batch.set(rsvpRef, {
      'rsvpStatus': status,
      'checkedIn': false,
      'checkedInAt': null,
    }, SetOptions(merge: true));

    // Increment overall event counter
    final eventRef = _collegeRef.collection('events').doc(eventId);
    batch.update(eventRef, {'rsvpCount': FieldValue.increment(1)});

    await batch.commit();
  }

  // QR code verification check-in
  Future<void> verifyQRCheckIn({
    required String eventId,
    required String userId,
  }) async {
    final rsvpRef = _collegeRef
        .collection('events')
        .doc(eventId)
        .collection('rsvps')
        .doc(userId);

    await rsvpRef.update({
      'checkedIn': true,
      'checkedInAt': FieldValue.serverTimestamp(),
    });
  }

  // Create event
  Future<void> createEvent({
    required String title,
    required String description,
    required DateTime date,
    required String location,
    required String coordinator,
    String category = 'workshop',
  }) async {
    await _collegeRef.collection('events').add({
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date),
      'location': location,
      'coordinator': coordinator,
      'category': category,
      'rsvpCount': 0,
    });
  }
}
