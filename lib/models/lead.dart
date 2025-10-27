import 'package:cloud_firestore/cloud_firestore.dart';

class Lead {
  final String id;
  final String companyName;
  final String contactName;
  final String leadDescription;
  final String status; // New, Ongoing, Closed Hit, Closed Miss
  final DateTime date;
  final String ownerId; // User who created the lead
  final String ownerEmail;
  final DateTime createdAt;
  final DateTime updatedAt;

  Lead({
    required this.id,
    required this.companyName,
    required this.contactName,
    required this.leadDescription,
    required this.status,
    required this.date,
    required this.ownerId,
    required this.ownerEmail,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Lead.fromFirestore(Map<String, dynamic> data, String id) {
    return Lead(
      id: id,
      companyName: data['company_name'] as String? ?? '',
      contactName: data['contact_name'] as String? ?? '',
      leadDescription: data['lead_description'] as String? ?? '',
      status: data['status'] as String? ?? 'New',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      ownerId: data['owner_id'] as String? ?? '',
      ownerEmail: data['owner_email'] as String? ?? '',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'company_name': companyName,
      'contact_name': contactName,
      'lead_description': leadDescription,
      'status': status,
      'date': Timestamp.fromDate(date),
      'owner_id': ownerId,
      'owner_email': ownerEmail,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  Lead copyWith({
    String? id,
    String? companyName,
    String? contactName,
    String? leadDescription,
    String? status,
    DateTime? date,
    String? ownerId,
    String? ownerEmail,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Lead(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      contactName: contactName ?? this.contactName,
      leadDescription: leadDescription ?? this.leadDescription,
      status: status ?? this.status,
      date: date ?? this.date,
      ownerId: ownerId ?? this.ownerId,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
