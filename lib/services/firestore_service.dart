import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/lead.dart';
import '../models/interaction.dart';
import '../models/lead_share.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ========== LEAD OPERATIONS ==========

  // Create a new lead
  Future<String> createLead(Lead lead) async {
    try {
      final docRef = await _db.collection('leads').add(lead.toFirestore());
      if (kDebugMode) {
        debugPrint('Lead created with ID: ${docRef.id}');
      }
      return docRef.id;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error creating lead: $e');
      }
      rethrow;
    }
  }

  // Update a lead
  Future<void> updateLead(String leadId, Lead lead) async {
    try {
      await _db.collection('leads').doc(leadId).update(lead.toFirestore());
      if (kDebugMode) {
        debugPrint('Lead updated: $leadId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error updating lead: $e');
      }
      rethrow;
    }
  }

  // Delete a lead and its interactions
  Future<void> deleteLead(String leadId) async {
    try {
      // Delete all interactions for this lead
      final interactions = await _db
          .collection('interactions')
          .where('lead_id', isEqualTo: leadId)
          .get();
      
      for (var doc in interactions.docs) {
        await doc.reference.delete();
      }

      // Delete all shares for this lead
      final shares = await _db
          .collection('lead_shares')
          .where('lead_id', isEqualTo: leadId)
          .get();
      
      for (var doc in shares.docs) {
        await doc.reference.delete();
      }

      // Delete the lead
      await _db.collection('leads').doc(leadId).delete();
      
      if (kDebugMode) {
        debugPrint('Lead and related data deleted: $leadId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error deleting lead: $e');
      }
      rethrow;
    }
  }

  // Get leads owned by or shared with the user
  Stream<List<Lead>> getUserLeads(String userId, String userEmail) {
    try {
      // Create a stream controller for the combined results
      late StreamController<List<Lead>> controller;
      List<Lead> ownedLeads = [];
      List<Lead> sharedLeads = [];
      
      void emitCombined() {
        final allLeads = [...ownedLeads, ...sharedLeads];
        
        // Remove duplicates based on lead ID
        final uniqueLeads = <String, Lead>{};
        for (var lead in allLeads) {
          uniqueLeads[lead.id] = lead;
        }
        
        controller.add(uniqueLeads.values.toList());
      }
      
      // Stream of leads owned by the user
      final ownedLeadsStream = _db
          .collection('leads')
          .where('owner_id', isEqualTo: userId)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => Lead.fromFirestore(doc.data(), doc.id))
              .toList());

      // Stream of shared leads
      final sharedLeadsStream = _db
          .collection('lead_shares')
          .where('shared_with_email', isEqualTo: userEmail)
          .snapshots()
          .asyncMap((shareSnapshot) async {
        List<Lead> leads = [];
        for (var shareDoc in shareSnapshot.docs) {
          final leadId = shareDoc.data()['lead_id'] as String;
          final leadDoc = await _db.collection('leads').doc(leadId).get();
          if (leadDoc.exists) {
            leads.add(Lead.fromFirestore(leadDoc.data()!, leadDoc.id));
          }
        }
        return leads;
      });

      // Subscribe to both streams
      StreamSubscription? ownedSub;
      StreamSubscription? sharedSub;
      
      controller = StreamController<List<Lead>>(
        onListen: () {
          ownedSub = ownedLeadsStream.listen(
            (leads) {
              ownedLeads = leads;
              emitCombined();
            },
            onError: controller.addError,
          );
          
          sharedSub = sharedLeadsStream.listen(
            (leads) {
              sharedLeads = leads;
              emitCombined();
            },
            onError: controller.addError,
          );
        },
        onCancel: () {
          ownedSub?.cancel();
          sharedSub?.cancel();
        },
      );
      
      return controller.stream;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error getting user leads: $e');
      }
      rethrow;
    }
  }

  // Get a single lead
  Future<Lead?> getLead(String leadId) async {
    try {
      final doc = await _db.collection('leads').doc(leadId).get();
      if (doc.exists) {
        return Lead.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error getting lead: $e');
      }
      rethrow;
    }
  }

  // ========== INTERACTION OPERATIONS ==========

  // Create a new interaction
  Future<String> createInteraction(Interaction interaction) async {
    try {
      final docRef = await _db.collection('interactions').add(interaction.toFirestore());
      if (kDebugMode) {
        debugPrint('Interaction created with ID: ${docRef.id}');
      }
      return docRef.id;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error creating interaction: $e');
      }
      rethrow;
    }
  }

  // Update an existing interaction
  Future<void> updateInteraction(String interactionId, Interaction interaction) async {
    try {
      await _db.collection('interactions').doc(interactionId).update(interaction.toFirestore());
      if (kDebugMode) {
        debugPrint('Interaction updated: $interactionId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error updating interaction: $e');
      }
      rethrow;
    }
  }

  // Delete an interaction
  Future<void> deleteInteraction(String interactionId) async {
    try {
      await _db.collection('interactions').doc(interactionId).delete();
      if (kDebugMode) {
        debugPrint('Interaction deleted: $interactionId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error deleting interaction: $e');
      }
      rethrow;
    }
  }

  // Get interactions for a lead
  Stream<List<Interaction>> getLeadInteractions(String leadId) {
    try {
      return _db
          .collection('interactions')
          .where('lead_id', isEqualTo: leadId)
          .snapshots()
          .map((snapshot) {
        final interactions = snapshot.docs
            .map((doc) => Interaction.fromFirestore(doc.data(), doc.id))
            .toList();
        
        // Sort by created_at descending (newest first)
        interactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        
        return interactions;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error getting lead interactions: $e');
      }
      rethrow;
    }
  }

  // Get all interactions for user's leads (for dashboard)
  Stream<List<Interaction>> getAllUserInteractions(String userId, String userEmail) {
    try {
      return getUserLeads(userId, userEmail).asyncMap((leads) async {
        if (leads.isEmpty) return <Interaction>[];

        final leadIds = leads.map((lead) => lead.id).toList();
        
        // Get all interactions for these leads
        final interactions = <Interaction>[];
        for (var leadId in leadIds) {
          final snapshot = await _db
              .collection('interactions')
              .where('lead_id', isEqualTo: leadId)
              .get();
          
          interactions.addAll(
            snapshot.docs.map((doc) => Interaction.fromFirestore(doc.data(), doc.id))
          );
        }

        // Sort by follow_up_date ascending (nearest first)
        interactions.sort((a, b) => a.followUpDate.compareTo(b.followUpDate));

        return interactions;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error getting user interactions: $e');
      }
      rethrow;
    }
  }

  // ========== LEAD SHARING OPERATIONS ==========

  // Share a lead with another user by email
  Future<void> shareLead(LeadShare share) async {
    try {
      // Check if already shared with this email
      final existing = await _db
          .collection('lead_shares')
          .where('lead_id', isEqualTo: share.leadId)
          .where('shared_with_email', isEqualTo: share.sharedWithEmail)
          .get();

      if (existing.docs.isEmpty) {
        await _db.collection('lead_shares').add(share.toFirestore());
        if (kDebugMode) {
          debugPrint('Lead shared with: ${share.sharedWithEmail}');
        }
      } else {
        if (kDebugMode) {
          debugPrint('Lead already shared with: ${share.sharedWithEmail}');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error sharing lead: $e');
      }
      rethrow;
    }
  }

  // Get shares for a specific lead
  Stream<List<LeadShare>> getLeadShares(String leadId) {
    try {
      return _db
          .collection('lead_shares')
          .where('lead_id', isEqualTo: leadId)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => LeadShare.fromFirestore(doc.data(), doc.id))
              .toList());
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error getting lead shares: $e');
      }
      rethrow;
    }
  }

  // Remove a share
  Future<void> removeShare(String shareId) async {
    try {
      await _db.collection('lead_shares').doc(shareId).delete();
      if (kDebugMode) {
        debugPrint('Share removed: $shareId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error removing share: $e');
      }
      rethrow;
    }
  }
}
