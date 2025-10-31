import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload a file to Firebase Storage
  /// Returns the download URL
  /// Accepts PlatformFile (works on both web and mobile)
  Future<String> uploadFile({
    required PlatformFile file,
    required String userId,
    required String leadId,
    required String interactionId,
    String folder = 'attachments',
  }) async {
    try {
      final fileName = file.name;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '$folder/$userId/$leadId/$interactionId/${timestamp}_$fileName';

      if (kDebugMode) {
        debugPrint('📤 Uploading file to: $filePath');
      }

      final ref = _storage.ref().child(filePath);
      
      // Upload based on platform
      UploadTask uploadTask;
      if (kIsWeb) {
        // Web platform: use bytes
        if (file.bytes == null) {
          throw Exception('File bytes are null on web platform');
        }
        uploadTask = ref.putData(file.bytes!);
      } else {
        // Mobile platform: use File path
        if (file.path == null) {
          throw Exception('File path is null on mobile platform');
        }
        uploadTask = ref.putFile(File(file.path!));
      }
      
      final uploadSnapshot = await uploadTask;
      final downloadUrl = await uploadSnapshot.ref.getDownloadURL();

      if (kDebugMode) {
        debugPrint('✅ File uploaded successfully: $downloadUrl');
      }

      return downloadUrl;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error uploading file: $e');
      }
      rethrow;
    }
  }

  /// Upload audio file (voice note) - mobile only
  Future<String> uploadAudioFile({
    required dynamic audioFile,
    required String userId,
    required String leadId,
    required String interactionId,
  }) async {
    try {
      if (kIsWeb) {
        throw Exception('Audio recording not supported on web platform');
      }
      
      final file = audioFile as File;
      final fileName = file.path.split('/').last;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = 'voice_notes/$userId/$leadId/$interactionId/${timestamp}_$fileName';

      if (kDebugMode) {
        debugPrint('📤 Uploading audio to: $filePath');
      }

      final ref = _storage.ref().child(filePath);
      final uploadTask = await ref.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      if (kDebugMode) {
        debugPrint('✅ Audio uploaded successfully: $downloadUrl');
      }

      return downloadUrl;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error uploading audio: $e');
      }
      rethrow;
    }
  }

  /// Delete a file from Firebase Storage
  Future<void> deleteFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
      
      if (kDebugMode) {
        debugPrint('🗑️ File deleted: $fileUrl');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error deleting file: $e');
      }
      rethrow;
    }
  }

  /// Get file size from URL
  Future<int> getFileSize(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      final metadata = await ref.getMetadata();
      return metadata.size ?? 0;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error getting file size: $e');
      }
      return 0;
    }
  }
}
