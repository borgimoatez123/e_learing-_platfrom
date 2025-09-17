import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/notice_board.dart';
import '../../utils/constants/colors.dart';

class TeacherNoticeBoardWidget extends StatelessWidget {
  final List<NoticeBoard> notices;
  final VoidCallback onRefresh;

  const TeacherNoticeBoardWidget({
    super.key,
    required this.notices,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (notices.isEmpty) {
      return _buildEmptyState(context);
    }

    return Column(
      children: [
        // Quick add notice button
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          child: ElevatedButton.icon(
            onPressed: () => _showAddNoticeDialog(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add New Notice'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        // Notice list
        SizedBox(
          height: 300,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: notices.length,
            itemBuilder: (context, index) {
              return _buildNoticeCard(context, notices[index], index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoticeCard(BuildContext context, NoticeBoard notice, int index) {
    final cardColors = [
      TColors.cardGreen,
      TColors.cardBlue,
      TColors.cardPurple,
    ];
    final color = cardColors[index % cardColors.length];

    return Container(
      width: 280,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showNoticeDetails(context, notice),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.campaign_rounded,
                        color: Theme.of(context).primaryColor,
                        size: 20,
                      ),
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      onSelected: (value) => _handleNoticeAction(context, notice, value),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_rounded, size: 18),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_rounded, size: 18, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Delete', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                      child: Icon(
                        Icons.more_vert_rounded,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  notice.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    notice.description ?? 'No description available',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.black54,
                      height: 1.4,
                    ),
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      notice.date,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _getNoticeTypeLabel(notice.type),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.campaign_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No notices yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first notice to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showAddNoticeDialog(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Notice'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddNoticeDialog(BuildContext context) {
    HapticFeedback.mediumImpact();
    // TODO: Implement add notice dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Add notice functionality will be implemented'),
      ),
    );
  }

  void _showNoticeDetails(BuildContext context, NoticeBoard notice) {
    HapticFeedback.selectionClick();
    // TODO: Implement notice details view
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Viewing details for: ${notice.title}'),
      ),
    );
  }

  void _handleNoticeAction(BuildContext context, NoticeBoard notice, String action) {
    HapticFeedback.selectionClick();
    switch (action) {
      case 'edit':
        // TODO: Implement edit functionality
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Edit ${notice.title}')),
        );
        break;
      case 'delete':
        // TODO: Implement delete functionality
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete ${notice.title}')),
        );
        break;
    }
  }

  String _getNoticeTypeLabel(NoticeBoardType type) {
    switch (type) {
      case NoticeBoardType.quiz:
        return 'Quiz';
      case NoticeBoardType.vacation:
        return 'Vacation';
      case NoticeBoardType.exam:
        return 'Exam';
      case NoticeBoardType.course:
        return 'Course';
    }
  }

  String _formatDate(String dateString) {
    // The date is already formatted in the NoticeBoard model
    // Just return it as is, or you can add additional formatting if needed
    return dateString;
  }
}