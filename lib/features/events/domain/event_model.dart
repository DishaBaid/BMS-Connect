import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final String bannerUrl;
  final DateTime date;
  final String location;
  final String category; // 'academic', 'cultural', 'sports', 'workshop'
  final String? registrationLink;
  final int rsvpCount;
  final String createdBy;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.bannerUrl,
    required this.date,
    required this.location,
    required this.category,
    this.registrationLink,
    required this.rsvpCount,
    required this.createdBy,
  });

  factory EventModel.fromMap(Map<String, dynamic> map, String id) {
    return EventModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      bannerUrl: map['bannerUrl'] ?? '',
      date: map['date'] != null
          ? (map['date'] as Timestamp).toDate()
          : DateTime.now(),
      location: map['location'] ?? '',
      category: map['category'] ?? 'cultural',
      registrationLink: map['registrationLink'],
      rsvpCount: map['rsvpCount'] ?? 0,
      createdBy: map['createdBy'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'bannerUrl': bannerUrl,
      'date': Timestamp.fromDate(date),
      'location': location,
      'category': category,
      'registrationLink': registrationLink,
      'rsvpCount': rsvpCount,
      'createdBy': createdBy,
    };
  }
}
