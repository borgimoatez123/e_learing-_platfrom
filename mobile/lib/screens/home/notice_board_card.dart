import 'package:flutter/material.dart';
import '../../utils/constants/colors.dart';
import '../../models/notice_board.dart';

class NoticeBoardCard extends StatelessWidget {
  final NoticeBoard notice;
  final Color backgroundColor;
  const NoticeBoardCard({
    super.key,
    required this.notice,
    required this.backgroundColor,
  });

  IconData _getIconForType(NoticeBoardType type) {
    switch (type) {
      case NoticeBoardType.quiz:
        return Icons.help_outline;
      case NoticeBoardType.vacation:
        return Icons.beach_access;
      case NoticeBoardType.exam:
        return Icons.edit;
      case NoticeBoardType.course:
        return Icons.school;
      
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Display an icon determined by the enum value.
          Icon(
            _getIconForType(notice.type),
            color: TColors.primary,
            size: 32,
          ),
          const SizedBox(height: 12),
          // Notice Board Title
          Text(
            notice.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
              color: TColors.textSecondary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          // Date or additional info
          Text(
            notice.date,
            style: const TextStyle(
              fontSize: 12,
              color: TColors.textgrey,
              fontFamily: 'Poppins',
            ),
          ),
          // Optionally, show description if available.
          if (notice.description != null) ...[
            const SizedBox(height: 8),
            Text(
              notice.description!,
              style: const TextStyle(
                fontSize: 12,
                color: TColors.textgrey,
                fontFamily: 'Poppins',
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ]
        ],
      ),
    );
  }
}