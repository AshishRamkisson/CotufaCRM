import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../../models/lead.dart';
import '../../models/interaction.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';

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

  late TextEditingController _subjectController;
  late TextEditingController _notesController;
  late DateTime _followUpDate;
  bool _isLoading = false;

  bool get _isEditMode => widget.interactionToEdit != null;

  @override
  void initState() {
    super.initState();
    // Initialize with existing data if editing, otherwise empty
    _subjectController = TextEditingController(
      text: widget.interactionToEdit?.subject ?? '',
    );
    _notesController = TextEditingController(
      text: widget.interactionToEdit?.notes ?? '',
    );
    _followUpDate = widget.interactionToEdit?.followUpDate ?? 
                     DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _notesController.dispose();
    super.dispose();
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

      if (_isEditMode) {
        // Update existing interaction
        final updatedInteraction = widget.interactionToEdit!.copyWith(
          subject: _subjectController.text.trim(),
          notes: _notesController.text.trim(),
          followUpDate: _followUpDate,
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
}
