import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/lead.dart';
import '../../models/interaction.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';

class CreateInteractionScreen extends StatefulWidget {
  final Lead lead;
  final Interaction? interactionToEdit;

  const CreateInteractionScreen({
    super.key,
    required this.lead,
    this.interactionToEdit,
  });

  @override
  State<CreateInteractionScreen> createState() => _CreateInteractionScreenState();
}

class _CreateInteractionScreenState extends State<CreateInteractionScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  late TextEditingController _subjectController;
  late TextEditingController _notesController;
  late DateTime _followUpDate;
  bool _isLoading = false;

  // File attachments
  final List<PlatformFile> _selectedFiles = [];
  final List<InteractionAttachment> _existingAttachments = [];

  bool get _isEditMode => widget.interactionToEdit != null;

  @override
  void initState() {
    super.initState();
    _subjectController = TextEditingController(
      text: widget.interactionToEdit?.subject ?? '',
    );
    _notesController = TextEditingController(
      text: widget.interactionToEdit?.notes ?? '',
    );
    _followUpDate = widget.interactionToEdit?.followUpDate ??
        DateTime.now().add(const Duration(days: 1));

    // Load existing attachments if editing
    if (_isEditMode) {
      _existingAttachments.addAll(widget.interactionToEdit!.attachments);
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // File picker
  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png', 'txt'],
        withData: kIsWeb, // Load bytes for web platform
      );

      if (result != null) {
        setState(() {
          for (var file in result.files) {
            // On web, file.path is null but file.bytes is available
            // On mobile, file.path is available
            if (kIsWeb && file.bytes != null) {
              _selectedFiles.add(file);
            } else if (!kIsWeb && file.path != null) {
              _selectedFiles.add(file);
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking files: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _selectFollowUpDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _followUpDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _followUpDate) {
      setState(() {
        _followUpDate = picked;
      });
    }
  }

  Future<void> _saveInteraction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('User not logged in');

      List<InteractionAttachment> uploadedAttachments = [];

      // Upload new files if any
      if (_selectedFiles.isNotEmpty) {
        for (var platformFile in _selectedFiles) {
          final fileUrl = await _storageService.uploadFile(
            file: platformFile,
            userId: user.uid,
            leadId: widget.lead.id,
            interactionId: _isEditMode ? widget.interactionToEdit!.id : 'temp_${DateTime.now().millisecondsSinceEpoch}',
          );

          final fileSize = platformFile.size;
          final fileName = platformFile.name;
          final fileType = _getFileType(fileName);

          uploadedAttachments.add(
            InteractionAttachment(
              fileName: fileName,
              fileUrl: fileUrl,
              fileType: fileType,
              fileSize: fileSize,
            ),
          );
        }
      }

      // Combine existing and new attachments
      final allAttachments = [..._existingAttachments, ...uploadedAttachments];

      if (_isEditMode) {
        // Update existing interaction
        final updatedInteraction = widget.interactionToEdit!.copyWith(
          subject: _subjectController.text.trim(),
          notes: _notesController.text.trim(),
          followUpDate: _followUpDate,
          attachments: allAttachments,
        );

        await _firestoreService.updateInteraction(
          widget.interactionToEdit!.id,
          updatedInteraction,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Interaction updated successfully')),
          );
          Navigator.pop(context);
        }
      } else {
        // Create new interaction
        final newInteraction = Interaction(
          id: '',
          leadId: widget.lead.id,
          subject: _subjectController.text.trim(),
          notes: _notesController.text.trim(),
          followUpDate: _followUpDate,
          createdBy: user.uid,
          createdByEmail: user.email ?? '',
          createdAt: DateTime.now(),
          attachments: allAttachments,
        );

        await _firestoreService.createInteraction(newInteraction);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Interaction added successfully')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error saving interaction: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getFileType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif'].contains(extension)) {
      return 'image';
    } else if (['pdf'].contains(extension)) {
      return 'pdf';
    } else if (['doc', 'docx'].contains(extension)) {
      return 'document';
    }
    return 'file';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Interaction' : 'Add Interaction'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Lead info card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Adding interaction for:',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.lead.companyName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.lead.contactName,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Subject
              TextFormField(
                controller: _subjectController,
                decoration: InputDecoration(
                  labelText: 'Subject',
                  hintText: 'e.g., Follow-up call, Meeting notes',
                  prefixIcon: const Icon(Icons.subject),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a subject';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Enter detailed notes about this interaction',
                  prefixIcon: const Icon(Icons.notes),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignLabelWithHint: true,
                ),
                maxLines: 6,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter notes';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Attachments Section
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.attach_file, color: Colors.orange),
                          const SizedBox(width: 8),
                          Text(
                            'Attachments',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // Display selected files
                      if (_selectedFiles.isNotEmpty) ...[
                        ...(_selectedFiles.map((file) {
                          final fileName = file.name;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(_getFileIcon(fileName), size: 24, color: Colors.blue),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    fileName,
                                    style: const TextStyle(fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 20),
                                  onPressed: () {
                                    setState(() {
                                      _selectedFiles.remove(file);
                                    });
                                  },
                                ),
                              ],
                            ),
                          );
                        })),
                        const SizedBox(height: 8),
                      ],
                      
                      // Display existing attachments
                      if (_existingAttachments.isNotEmpty) ...[
                        ...(_existingAttachments.map((attachment) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(_getFileIcon(attachment.fileName), size: 24, color: Colors.green),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    attachment.fileName,
                                    style: const TextStyle(fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 20, color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      _existingAttachments.remove(attachment);
                                    });
                                  },
                                ),
                              ],
                            ),
                          );
                        })),
                        const SizedBox(height: 8),
                      ],
                      
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isLoading ? null : _pickFiles,
                          icon: const Icon(Icons.attach_file),
                          label: const Text('Add Attachments'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Follow-up date picker
              InkWell(
                onTap: () => _selectFollowUpDate(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Follow-up Date',
                    prefixIcon: const Icon(Icons.event),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('EEEE, MMM dd, yyyy').format(_followUpDate),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveInteraction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEditMode ? 'Update Interaction' : 'Add Interaction',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png', 'gif'].contains(extension)) {
      return Icons.image;
    } else if (['pdf'].contains(extension)) {
      return Icons.picture_as_pdf;
    } else if (['doc', 'docx'].contains(extension)) {
      return Icons.description;
    }
    return Icons.insert_drive_file;
  }
}
