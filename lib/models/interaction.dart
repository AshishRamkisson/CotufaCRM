import 'package:cloud_firestore/cloud_firestore.dart';

class Interaction {
  final String id;
  final String leadId;
  final String subject;
  final String notes;
  final DateTime followUpDate;
  final String createdBy; // User ID who created the interaction
  final String createdByEmail;
  final DateTime createdAt;

  Interaction({
    required this.id,
    required this.leadId,
    required this.subject,
    required this.notes,
    required this.followUpDate,
    required this.createdBy,
    required this.createdByEmail,
    required this.createdAt,
  });

  factory Interaction.fromFirestore(Map<String, dynamic> data, String id) {
    return Interaction(
      id: id,
      leadId: data['lead_id'] as String? ?? '',
      subject: data['subject'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      followUpDate: (data['follow_up_date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: data['created_by'] as String? ?? '',
      createdByEmail: data['created_by_email'] as String? ?? '',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'lead_id': leadId,
      'subject': subject,
      'notes': notes,
      'follow_up_date': Timestamp.fromDate(followUpDate),
      'created_by': createdBy,
      'created_by_email': createdByEmail,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  // Create a copy with updated fields
  Interaction copyWith({
    String? id,
    String? leadId,
    String? subject,
    String? notes,
    DateTime? followUpDate,
    String? createdBy,
    String? createdByEmail,
    DateTime? createdAt,
  }) {
    return Interaction(
      id: id ?? this.id,
      leadId: leadId ?? this.leadId,
      subject: subject ?? this.subject,
      notes: notes ?? this.notes,
      followUpDate: followUpDate ?? this.followUpDate,
      createdBy: createdBy ?? this.createdBy,
      createdByEmail: createdByEmail ?? this.createdByEmail,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
