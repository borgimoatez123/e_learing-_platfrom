import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/assignment.dart';
import '../../utils/constants/api_constant.dart' as api_constant;
import '../../widgets/image_upload_widget.dart';
import 'pdf_viewer_screen.dart';
class AssignmentDetailsScreen extends StatefulWidget {
  final Assignment assignment;

  const AssignmentDetailsScreen({super.key, required this.assignment});

  @override
  State<AssignmentDetailsScreen> createState() =>
      _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState extends State<AssignmentDetailsScreen> {
  String _formatDate(DateTime? dt) {
    if (dt == null) return '—';
    return DateFormat('yyyy-MM-dd HH:mm').format(dt.toLocal());
  }

  String _resolveResourceUrl(String rawPath) {
    // Normalize slashes
    final normalized = rawPath.replaceAll('\\', '/');

    // If already absolute URL, return as-is
    if (normalized.startsWith('http://') || normalized.startsWith('https://')) {
      // Map localhost to emulator if needed — here we assume constants already not using localhost
      return normalized;
    }

    // Build from base host by removing trailing /api from the base URL if present
    // e.g. http://192.168.x.x:5000/api/ -> http://192.168.x.x:5000
    final base = api_constant.url.replaceFirst(RegExp(r'/api/?$'), '');
    if (normalized.startsWith('/')) {
      return '$base$normalized';
    }
    return '$base/$normalized';
  }

  Widget _buildField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyMedium,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget _buildResources(List<AssignmentResource> resources) {
    if (resources.isEmpty) {
      return const Text('No resources.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: resources.map((r) {
        if (r.isPdf) {
          final url = _resolveResourceUrl(r.fileUrl);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text('PDF Resource'),
              subtitle: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(r.fileUrl, softWrap: false),
              ),
              trailing: const Icon(Icons.open_in_new),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PdfViewerScreen(pdfUrl: url, title: 'PDF'),
                  ),
                );
              },
            ),
          );
        } else if (r.isText) {
          // Interpret fileUrl as text content (per requirement to display text in a scrollable box)
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: SizedBox(
                height: 150,
                child: SingleChildScrollView(child: Text(r.fileUrl)),
              ),
            ),
          );
        } else {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: const Text('Unknown resource type'),
              subtitle: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(r.fileUrl, softWrap: false),
              ),
            ),
          );
        }
      }).toList(),
    );
  }

  Widget _statusChip(bool isOverdue) {
    final color = isOverdue ? Colors.redAccent : Colors.green;
    final text = isOverdue ? 'Overdue' : 'On track';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOverdue ? Icons.warning_amber : Icons.check_circle,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.assignment;
    final now = DateTime.now();
    final isOverdue = a.dueDate != null && a.dueDate!.isBefore(now);
    final description = (a.description.isNotEmpty)
        ? a.description
        : 'No description';

    return Scaffold(
      appBar: AppBar(title: Text(a.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card with title, due date and status chip
            Card(
              elevation: 2,
              shadowColor: Colors.black12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(
                        0xFF5A2BA9,
                      ).withOpacity(0.12),
                      child: const Icon(
                        Icons.assignment_rounded,
                        color: Color(0xFF5A2BA9),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.event,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _formatDate(a.dueDate),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false,
                                ),
                              ),
                              const SizedBox(width: 10),
                              _statusChip(isOverdue),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Description section
            Card(
              elevation: 1,
              shadowColor: Colors.black12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.notes_rounded, size: 18, color: Colors.grey),
                        SizedBox(width: 6),
                        Text(
                          'Description',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(description),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Resources
            Text('Resources', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _buildResources(a.resources),

            const SizedBox(height: 24),

            // Image Upload Widget
            if (a.id != null)
              ImageUploadWidget(
                assignmentId: a.id!,
                onUploadSuccess: () {
                  // Handle successful upload
                  print('Assignment submitted successfully!');
                },
                onUploadError: (error) {
                  // Handle upload error
                  print('Upload failed: $error');
                },
              ),
          ],
        ),
      ),
    );
  }
}
