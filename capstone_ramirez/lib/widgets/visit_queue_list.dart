import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/visit_model.dart';
import '../repositories/visit_repository.dart';
import 'clinic_auth_widgets.dart';

class VisitQueueList extends StatefulWidget {
  const VisitQueueList({
    required this.repository,
    required this.waitingOnly,
    super.key,
  });

  final VisitRepository repository;
  final bool waitingOnly;

  @override
  State<VisitQueueList> createState() => _VisitQueueListState();
}

class _VisitQueueListState extends State<VisitQueueList> {
  late Stream<List<VisitModel>> _visits;
  final Set<String> _busyVisitIds = {};

  @override
  void initState() {
    super.initState();
    _visits = widget.repository.watchAll();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<VisitModel>>(
      stream: _visits,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Unable to load clinic visits.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextButton(onPressed: _retry, child: const Text('Try again')),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: clinicMaroon),
          );
        }

        final today = DateTime.now();
        final visits = snapshot.data!
            .where(
              (visit) =>
                  !widget.waitingOnly ||
                  (visit.status == VisitStatus.waiting &&
                      isSameLocalDate(visit.createdAt, today)),
            )
            .toList(growable: false);
        if (visits.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.waitingOnly ? 'The queue is empty' : 'No visits yet',
                    style: const TextStyle(
                      color: clinicInk,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.waitingOnly
                        ? 'New student check-ins will appear here.'
                        : 'Clinic visits for today will appear here.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: clinicMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
          );
        }

        final todayWaiting = visits
            .where(
              (visit) =>
                  visit.status == VisitStatus.waiting &&
                  isSameLocalDate(visit.createdAt, today),
            )
            .length;
        final todayAttended = visits
            .where(
              (visit) =>
                  visit.status == VisitStatus.attended &&
                  isSameLocalDate(visit.createdAt, today),
            )
            .length;

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          itemCount: visits.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildSummary(todayWaiting, todayAttended);
            }
            return _buildVisitCard(visits[index - 1], index);
          },
        );
      },
    );
  }

  Widget _buildSummary(int waiting, int attended) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: _summaryTile(value: '$waiting', label: 'Waiting now'),
          ),
          const SizedBox(
            height: 42,
            child: VerticalDivider(color: clinicBorder, width: 1),
          ),
          Expanded(
            child: _summaryTile(value: '$attended', label: 'Attended today'),
          ),
        ],
      ),
    );
  }

  Widget _summaryTile({required String value, required String label}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: clinicInk,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: clinicMuted, fontSize: 11)),
      ],
    );
  }

  Widget _buildVisitCard(VisitModel visit, int displayIndex) {
    final isBusy = _busyVisitIds.contains(visit.id);
    final nextStatus = visit.status == VisitStatus.waiting
        ? VisitStatus.attended
        : VisitStatus.waiting;
    final isWaiting = visit.status == VisitStatus.waiting;

    return Card(
      key: Key('visit-${visit.id}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visit.studentName,
                        style: const TextStyle(
                          color: clinicInk,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Student ID  ·  ${visit.studentId}',
                        style: const TextStyle(
                          color: clinicMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isWaiting
                        ? const Color(0xFFF2E9D8)
                        : const Color(0xFFE7EFEA),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    visit.status.label,
                    style: TextStyle(
                      color: isWaiting ? clinicAmber : clinicGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: clinicBorder),
            ),
            const Text(
              'REASON FOR VISIT',
              style: TextStyle(
                color: clinicMuted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              visit.symptom,
              style: const TextStyle(
                color: clinicInk,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (visit.details.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                visit.details,
                style: const TextStyle(
                  color: clinicMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.schedule_outlined,
                      size: 15,
                      color: clinicMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Checked in ${_formatTimestamp(visit.createdAt)}',
                      style: const TextStyle(color: clinicMuted, fontSize: 12),
                    ),
                  ],
                ),
                if (isWaiting)
                  Text(
                    'Queue #$displayIndex',
                    style: const TextStyle(
                      color: clinicMaroon,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (isWaiting)
                  FilledButton.icon(
                    key: Key('visit-status-${visit.id}'),
                    onPressed: isBusy
                        ? null
                        : () => _updateStatus(visit, nextStatus),
                    icon: const Icon(Icons.check, size: 17),
                    label: const Text('Mark attended'),
                  )
                else
                  OutlinedButton.icon(
                    key: Key('visit-status-${visit.id}'),
                    onPressed: isBusy
                        ? null
                        : () => _updateStatus(visit, nextStatus),
                    icon: const Icon(Icons.refresh, size: 17),
                    label: const Text('Return to queue'),
                  ),
                TextButton.icon(
                  key: Key('visit-delete-${visit.id}'),
                  onPressed: isBusy ? null : () => _confirmDelete(visit),
                  icon: const Icon(Icons.delete_outline, size: 17),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFAD3D36),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(VisitModel visit, VisitStatus status) async {
    setState(() => _busyVisitIds.add(visit.id));
    try {
      await widget.repository.update(visit.copyWith(status: status));
    } on FirebaseException catch (error) {
      if (!mounted) return;
      _showError(error, 'Could not update visit');
    } finally {
      if (mounted) {
        setState(() => _busyVisitIds.remove(visit.id));
      }
    }
  }

  Future<void> _confirmDelete(VisitModel visit) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete visit?'),
        content: Text('Delete ${visit.studentName}\'s clinic visit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) {
      return;
    }

    setState(() => _busyVisitIds.add(visit.id));
    try {
      await widget.repository.delete(visit.id);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      _showError(error, 'Could not delete visit');
    } finally {
      if (mounted) {
        setState(() => _busyVisitIds.remove(visit.id));
      }
    }
  }

  void _showError(FirebaseException error, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$action: ${error.message ?? error.code}')),
    );
  }

  void _retry() {
    setState(() {
      _visits = widget.repository.watchAll();
    });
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
