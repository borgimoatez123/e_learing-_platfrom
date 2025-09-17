import 'package:flutter/material.dart';
import '../../controllers/assignment_controller.dart';
import '../../models/assignment.dart';
import 'assignment_details_screen.dart';

class AssignmentsListScreen extends StatefulWidget {
  const AssignmentsListScreen({super.key});

  @override
  State<AssignmentsListScreen> createState() => _AssignmentsListScreenState();
}

class _AssignmentsListScreenState extends State<AssignmentsListScreen> {
  final AssignmentController _controller = AssignmentController();
  late Future<List<Assignment>> _future;

  @override
  void initState() {
    super.initState();
    _future = _controller.getAssignmentsForCurrentClass();
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'No due date';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = d.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final mon = months[local.month - 1];
    return '$day $mon ${local.year}';
  }

  Widget _resourceChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      margin: const EdgeInsets.only(right: 6, top: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }

  Widget _buildAssignmentTile(Assignment a) {
    final resources = a.resources ?? [];
    final pdfCount = resources
        .where((r) => r.type == AssignmentResourceType.pdf)
        .length;
    final textCount = resources
        .where((r) => r.type == AssignmentResourceType.text)
        .length;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: CircleAvatar(
        backgroundColor: const Color(0xFF5A2BA9).withOpacity(0.12),
        child: const Icon(Icons.assignment_rounded, color: Color(0xFF5A2BA9)),
      ),
      title: Text(
        a.title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Due date row (if available)
            Row(
              children: [
                const Icon(Icons.event, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  _formatDate(a.dueDate),
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
            // Resource chips (only show when there are resources)
            if (pdfCount > 0 || textCount > 0)
              Wrap(
                children: [
                  if (pdfCount > 0)
                    _resourceChip(
                      icon: Icons.picture_as_pdf,
                      label: 'PDF $pdfCount',
                      color: Colors.redAccent,
                    ),
                  if (textCount > 0)
                    _resourceChip(
                      icon: Icons.text_snippet_rounded,
                      label: 'Text $textCount',
                      color: Colors.blueAccent,
                    ),
                ],
              ),
          ],
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AssignmentDetailsScreen(assignment: a),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      body: FutureBuilder<List<Assignment>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('No assignments found.'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _future = _controller.getAssignmentsForCurrentClass();
              });
              await _future;
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final a = items[index];
                return Card(
                  elevation: 2,
                  shadowColor: Colors.black12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _buildAssignmentTile(a),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
