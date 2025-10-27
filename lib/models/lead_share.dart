import 'package:cloud_firestore/cloud_firestore.dart';

class LeadShare {
  final String id;
  final String leadId;
  final String sharedByUserId;
  final String sharedByEmail;
  final String sharedWithEmail;
  final String? sharedWithUserId; // Nullable until user registers
  final DateTime sharedAt;

  LeadShare({
    required this.id,
    required this.leadId,
    required this.sharedByUserId,
    required this.sharedByEmail,
    required this.sharedWithEmail,
    this.sharedWithUserId,
    required this.sharedAt,
  });

  factory LeadShare.fromFirestore(Map<String, dynamic> data, String id) {
    return LeadShare(
      id: id,
      leadId: data['lead_id'] as String? ?? '',
      sharedByUserId: data['shared_by_user_id'] as String? ?? '',
      sharedByEmail: data['shared_by_email'] as String? ?? '',
      sharedWithEmail: data['shared_with_email'] as String? ?? '',
      sharedWithUserId: data['shared_with_user_id'] as String?,
      sharedAt: (data['shared_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'lead_id': leadId,
      'shared_by_user_id': sharedByUserId,
      'shared_by_email': sharedByEmail,
      'shared_with_email': sharedWithEmail,
      'shared_with_user_id': sharedWithUserId,
      'shared_at': Timestamp.fromDate(sharedAt),
    };
  }
}
