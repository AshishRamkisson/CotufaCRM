import 'package:cloud_firestore/cloud_firestore.dart';

class InteractionAttachment {
  final String fileName;
  final String fileUrl;
  final String fileType; // image, document, audio, etc.
  final int fileSize;

  InteractionAttachment({
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    required this.fileSize,
  });

  Map<String, dynamic> toMap() {
    return {
      'file_name': fileName,
      'file_url': fileUrl,
      'file_type': fileType,
      'file_size': fileSize,
    };
  }

  factory InteractionAttachment.fromMap(Map<String, dynamic> map) {
    return InteractionAttachment(
      fileName: map['file_name'] as String? ?? '',
      fileUrl: map['file_url'] as String? ?? '',
      fileType: map['file_type'] as String? ?? '',
      fileSize: map['file_size'] as int? ?? 0,
    );
  }
}

class Interaction {
  final String id;
  final String leadId;
  final String subject;
  final String notes;
  final DateTime followUpDate;
  final String createdBy; // User ID who created the interaction
  final String createdByEmail;
  final DateTime createdAt;
  final List<InteractionAttachment> attachments;

  Interaction({
    required this.id,
    required this.leadId,
    required this.subject,
    required this.notes,
    required this.followUpDate,
    required this.createdBy,
    required this.createdByEmail,
    required this.createdAt,
    this.attachments = const [],
  });

  factory Interaction.fromFirestore(Map<String, dynamic> data, String id) {
    List<InteractionAttachment> attachments = [];
    if (data['attachments'] != null) {
      final attachmentsList = data['attachments'] as List<dynamic>;
      attachments = attachmentsList
          .map((item) => InteractionAttachment.fromMap(item as Map<String, dynamic>))
          .toList();
    }

    return Interaction(
      id: id,
      leadId: data['lead_id'] as String? ?? '',
      subject: data['subject'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      followUpDate: (data['follow_up_date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: data['created_by'] as String? ?? '',
      createdByEmail: data['created_by_email'] as String? ?? '',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      attachments: attachments,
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
      'attachments': attachments.map((a) => a.toMap()).toList(),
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
    List<InteractionAttachment>? attachments,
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
      attachments: attachments ?? this.attachments,
    );
  }
}
