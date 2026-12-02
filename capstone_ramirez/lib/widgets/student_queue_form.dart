import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/dummy_data.dart';
import '../models/user_model.dart';
import '../models/visit_model.dart';
import '../repositories/visit_repository.dart';
import 'clinic_auth_widgets.dart';

class StudentQueueForm extends StatefulWidget {
  const StudentQueueForm({
    required this.repository,
    required this.student,
    super.key,
  });

  final VisitRepository repository;
  final UserModel student;

  @override
  State<StudentQueueForm> createState() => _StudentQueueFormState();
}

class _StudentQueueFormState extends State<StudentQueueForm> {
  final _formKey = GlobalKey<FormState>();
  final _otherSymptomController = TextEditingController();
  final _detailsController = TextEditingController();

  late Stream<List<VisitModel>> _queueVisits;
  String? _selectedSymptom;
  VisitModel? _visit;
  bool _isSubmitting = false;

  bool get _hasJoined => _visit != null;

  @override
  void initState() {
    super.initState();
    _queueVisits = widget.repository.watchAll();
  }

  @override
  void didUpdateWidget(covariant StudentQueueForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _queueVisits = widget.repository.watchAll();
    }
  }

  @override
  void dispose() {
    _otherSymptomController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 32,
            24,
            compact ? 16 : 32,
            32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Student Form:',
                    style: TextStyle(
                      color: clinicInk,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Check in with the clinic and follow your place in line.',
                    style: TextStyle(color: clinicMuted, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: clinicSurface,
                      border: Border.all(color: clinicBorder),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.all(compact ? 18 : 28),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'What brings you in today?',
                            style: TextStyle(
                              color: clinicInk,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Choose one symptom. Your check-in time is recorded automatically.',
                            style: TextStyle(color: clinicMuted, fontSize: 13),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_outlined,
                                color: clinicMuted,
                                size: 17,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _visit == null
                                    ? 'Check-in time will be recorded when you join.'
                                    : 'Checked in at ${_formatTimestamp(_visit!.createdAt)}',
                                style: const TextStyle(
                                  color: clinicMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Divider(height: 1, color: clinicBorder),
                          ),
                          const Text(
                            'Select a symptom',
                            style: TextStyle(
                              color: clinicInk,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 9),
                          FormField<String>(
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (symptom) => symptom == null
                                ? 'Please select a symptom.'
                                : null,
                            builder: (field) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: dummySymptoms
                                      .map(
                                        (symptom) => ChoiceChip(
                                          label: Text(symptom),
                                          selected: _selectedSymptom == symptom,
                                          onSelected: _hasJoined
                                              ? null
                                              : (selected) {
                                                  final value = selected
                                                      ? symptom
                                                      : null;
                                                  field.didChange(value);
                                                  setState(() {
                                                    _selectedSymptom = value;
                                                  });
                                                },
                                          showCheckmark: false,
                                          selectedColor: clinicSoftRose,
                                          backgroundColor: clinicSurface,
                                          side: BorderSide(
                                            color: _selectedSymptom == symptom
                                                ? clinicMaroon
                                                : clinicBorder,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          labelStyle: TextStyle(
                                            color: _selectedSymptom == symptom
                                                ? clinicMaroon
                                                : clinicInk,
                                            fontWeight:
                                                _selectedSymptom == symptom
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 5,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                                if (field.hasError)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 4,
                                      top: 7,
                                    ),
                                    child: Text(
                                      field.errorText!,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (_selectedSymptom == 'Other') ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Describe the symptom',
                              style: TextStyle(
                                color: clinicInk,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _otherSymptomController,
                              enabled: !_hasJoined,
                              decoration: _fieldDecoration(
                                hintText: 'Enter your symptom',
                              ),
                              validator: (value) {
                                if (_selectedSymptom == 'Other' &&
                                    (value == null || value.trim().isEmpty)) {
                                  return 'Please describe your symptom.';
                                }
                                return null;
                              },
                            ),
                          ],
                          const SizedBox(height: 18),
                          const Text(
                            'Additional details  ·  optional',
                            style: TextStyle(
                              color: clinicInk,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 7),
                          TextFormField(
                            controller: _detailsController,
                            enabled: !_hasJoined,
                            minLines: 3,
                            maxLines: 3,
                            textAlignVertical: TextAlignVertical.top,
                            decoration: _fieldDecoration(
                              hintText:
                                  'Add any details that may help the clinic.',
                            ),
                          ),
                          const SizedBox(height: 20),
                          Align(
                            alignment: compact
                                ? Alignment.center
                                : Alignment.centerLeft,
                            child: SizedBox(
                              width: compact ? double.infinity : 220,
                              child: FilledButton(
                                onPressed: _hasJoined || _isSubmitting
                                    ? null
                                    : _joinQueue,
                                child: _isSubmitting
                                    ? const SizedBox(
                                        width: 19,
                                        height: 19,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        _hasJoined
                                            ? 'Joined Queue'
                                            : 'Join Queue',
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_hasJoined)
                            _buildStatusCard()
                          else
                            const Text(
                              "You haven't joined the queue yet.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: clinicMuted,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  InputDecoration _fieldDecoration({String? labelText, String? hintText}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: clinicBorder),
    );

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      filled: true,
      fillColor: clinicCream,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: clinicMaroon, width: 1.5),
      ),
      errorBorder: border.copyWith(
        borderSide: const BorderSide(color: Color(0xFFAD3D36)),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(color: Color(0xFFAD3D36), width: 1.5),
      ),
    );
  }

  Widget _buildStatusCard() {
    return StreamBuilder<List<VisitModel>>(
      stream: _queueVisits,
      builder: (context, snapshot) {
        String queueMessage;
        String statusMessage = _visit!.status.label;
        int? queueNumber;

        if (snapshot.hasError) {
          queueMessage = 'Unable to load your queue number.';
        } else if (!snapshot.hasData) {
          queueMessage = 'Loading your queue number...';
        } else {
          final visits = snapshot.data!;
          final visitIndex = visits.indexWhere(
            (visit) => visit.id == _visit!.id,
          );
          if (visitIndex == -1) {
            queueMessage = 'Your queue entry is no longer available.';
          } else {
            final currentVisit = visits[visitIndex];
            final today = DateTime.now();
            statusMessage = currentVisit.status.label;
            if (currentVisit.status == VisitStatus.attended) {
              queueMessage = 'Attended';
              statusMessage = '';
            } else if (!isSameLocalDate(currentVisit.createdAt, today)) {
              queueMessage = 'This queue entry has expired.';
            } else {
              final waitingVisits = visits
                  .where(
                    (visit) =>
                        visit.status == VisitStatus.waiting &&
                        isSameLocalDate(visit.createdAt, today),
                  )
                  .toList(growable: false);
              final queuePosition = waitingVisits.indexWhere(
                (visit) => visit.id == currentVisit.id,
              );
              queueNumber = queuePosition == -1 ? null : queuePosition + 1;
              queueMessage = queuePosition == -1
                  ? 'Queue position unavailable.'
                  : 'Queue number: ${queuePosition + 1}';
            }
          }
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: clinicCream,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Queue status',
                    style: TextStyle(
                      color: clinicInk,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (statusMessage.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusMessage == 'Waiting'
                            ? const Color(0xFFF2E9D8)
                            : const Color(0xFFE7EFEA),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        statusMessage,
                        style: const TextStyle(
                          color: clinicInk,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (queueNumber != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '$queueNumber',
                      style: const TextStyle(
                        color: clinicMaroon,
                        fontSize: 38,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      queueMessage,
                      key: const Key('student-queue-position'),
                      style: const TextStyle(color: clinicMuted, fontSize: 13),
                    ),
                  ],
                )
              else
                Text(
                  queueMessage,
                  key: const Key('student-queue-position'),
                  style: const TextStyle(
                    color: clinicMuted,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _joinQueue() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final otherSymptom = _selectedSymptom == 'Other'
        ? _otherSymptomController.text.trim()
        : '';
    final details = [
      if (otherSymptom.isNotEmpty) 'Other symptom: $otherSymptom',
      if (_detailsController.text.trim().isNotEmpty)
        _detailsController.text.trim(),
    ].join('\n');

    try {
      final visit = await widget.repository.create(
        studentId: widget.student.id,
        studentName: widget.student.name,
        symptom: _selectedSymptom!,
        details: details,
      );
      if (!mounted) return;
      setState(() => _visit = visit);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message ?? 'Could not join the clinic queue. Please retry.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final localTime = timestamp.toLocal();
    final hour = localTime.hour % 12 == 0 ? 12 : localTime.hour % 12;
    final period = localTime.hour >= 12 ? 'PM' : 'AM';
    return '${localTime.month}/${localTime.day}/${localTime.year} '
        '${_twoDigits(hour)}:${_twoDigits(localTime.minute)} $period';
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
