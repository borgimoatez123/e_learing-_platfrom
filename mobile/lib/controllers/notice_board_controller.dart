import '../models/notice_board.dart';
import '../services/api_service.dart';
import '../controllers/auth_controller.dart';
import 'package:intl/intl.dart';

class NoticeBoardController {
  final ApiService _apiService = ApiService();
  final AuthController _authController = AuthController();

  // Get notices for current user's class using class-specific endpoint
  Future<List<NoticeBoard>> getAllNotices() async {
    try {
      print('=== DEBUG: Starting getAllNotices() ===');

      // Get current user's class ID
      final currentUser = _authController.currentUser;
      print('DEBUG: Current user: $currentUser');
      print('DEBUG: Current user classId: ${currentUser?.classId}');
      print(
        'DEBUG: Current user classId type: ${currentUser?.classId.runtimeType}',
      );

      if (currentUser?.classId == null || currentUser!.classId!.isEmpty) {
        print('ERROR: No class ID found for current user');
        return [];
      }

      print('DEBUG: Fetching notices for class ID: "${currentUser.classId}"');
      print('DEBUG: API endpoint: noticeboard/class/${currentUser.classId}');

      // Use class-specific endpoint
      final result = await _apiService.get(
        'noticeboard/class/${currentUser.classId}',
      );
      print('DEBUG: API result: $result');
      print('DEBUG: API success: ${result['success']}');

      if (result['success']) {
        print('DEBUG: Raw result data: ${result['data']}');

        // Handle different response structures
        dynamic rawNoticesData;
        if (result['data'] is List) {
          rawNoticesData = result['data'];
          print('DEBUG: Data is directly a list');
        } else if (result['data'] is Map && result['data']['notices'] != null) {
          rawNoticesData = result['data']['notices'];
          print('DEBUG: Data has notices property');
        } else {
          rawNoticesData = result['data'];
          print('DEBUG: Using data as-is');
        }

        print('DEBUG: Raw notices data: $rawNoticesData');
        print('DEBUG: Raw notices data type: ${rawNoticesData.runtimeType}');

        if (rawNoticesData is! List) {
          print('ERROR: Expected List but got ${rawNoticesData.runtimeType}');
          return [];
        }

        final List<dynamic> noticesData = rawNoticesData;
        print('DEBUG: Notices count: ${noticesData.length}');

        if (noticesData.isEmpty) {
          print('WARNING: No notices found for class ${currentUser.classId}');
          return [];
        }

        final notices = <NoticeBoard>[];
        for (int i = 0; i < noticesData.length; i++) {
          try {
            print('DEBUG: Processing notice $i: ${noticesData[i]}');
            final notice = _mapToNoticeBoard(noticesData[i]);
            notices.add(notice);
            print('DEBUG: Successfully mapped notice $i: ${notice.title}');
          } catch (e) {
            print('ERROR: Failed to map notice $i: $e');
          }
        }

        print('DEBUG: Final notices count: ${notices.length}');
        return notices;
      } else {
        print('ERROR: API request failed: ${result['message']}');
        print('ERROR: Full result: $result');
        return [];
      }
    } catch (e, stackTrace) {
      print('ERROR: Exception in getAllNotices: $e');
      print('ERROR: Stack trace: $stackTrace');
      return [];
    }
  }

  // Get all notices (without class filter) - keep for backward compatibility
  Future<List<NoticeBoard>> getAllNoticesGlobal() async {
    try {
      print('=== DEBUG: Starting getAllNoticesGlobal() ===');
      final result = await _apiService.get('noticeboard');
      print('DEBUG: Global API result: $result');

      if (result['success']) {
        final List<dynamic> noticesData = result['data']['notices'];
        print('DEBUG: Global notices count: ${noticesData.length}');
        return noticesData.map((notice) => _mapToNoticeBoard(notice)).toList();
      } else {
        print('ERROR: Global API request failed: ${result['message']}');
        return [];
      }
    } catch (e) {
      print('ERROR: Exception in getAllNoticesGlobal: $e');
      return [];
    }
  }

  // Get notices by type for current user's class
  Future<List<NoticeBoard>> getNoticesByType(NoticeBoardType type) async {
    try {
      print('=== DEBUG: Starting getNoticesByType($type) ===');
      final currentUser = _authController.currentUser;
      if (currentUser?.classId == null || currentUser!.classId!.isEmpty) {
        print('ERROR: No class ID found for current user in getNoticesByType');
        return [];
      }

      // Use class-specific endpoint and filter by type
      final result = await _apiService.get(
        'noticeboard/class/${currentUser.classId}',
      );
      print('DEBUG: Type filter API result: $result');

      if (result['success']) {
        final List<dynamic> noticesData =
            result['data']['notices'] ?? result['data'];
        final allNotices = noticesData
            .map((notice) => _mapToNoticeBoard(notice))
            .toList();

        // Filter by type
        final filteredNotices = allNotices.where((notice) {
          return notice.type == type;
        }).toList();

        print(
          'DEBUG: Filtered ${filteredNotices.length} notices of type $type',
        );
        return filteredNotices;
      } else {
        print('ERROR: Type filter API request failed: ${result['message']}');
        return [];
      }
    } catch (e) {
      print('ERROR: Exception in getNoticesByType: $e');
      return [];
    }
  }

  // Helper method to map API response to NoticeBoard model
  NoticeBoard _mapToNoticeBoard(Map<String, dynamic> data) {
    print('DEBUG: Mapping notice data: $data');
    try {
      final normalizedDate = _normalizeDateString(data['date']);
      final notice = NoticeBoard(
        title: data['title'] ?? '',
        date: normalizedDate,
        description: data['description'],
        type: _mapStringToNoticeBoardType(data['type'] ?? 'exam'),
        classIds: _extractClassIds(data['class_ids'] ?? []),
      );
      print('DEBUG: Successfully mapped notice: ${notice.title}');
      return notice;
    } catch (e) {
      print('ERROR: Failed to map notice: $e');
      rethrow;
    }
  }

  // Helper method to extract ObjectIds from class_ids array
  List<String> _extractClassIds(List<dynamic> classIds) {
    print('DEBUG: Extracting class IDs from: $classIds');
    final extracted = classIds.map((classId) {
      if (classId is String) {
        return classId;
      }
      if (classId is Map<String, dynamic> && classId.containsKey('\$oid')) {
        return classId['\$oid'] as String;
      }
      return classId.toString();
    }).toList();
    print('DEBUG: Extracted class IDs: $extracted');
    return extracted;
  }

  // Helper method to convert string to NoticeBoardType enum
  NoticeBoardType _mapStringToNoticeBoardType(String typeStr) {
    print('DEBUG: Mapping type string: $typeStr');
    switch (typeStr.toLowerCase()) {
      case 'quiz':
        return NoticeBoardType.quiz;
      case 'vacation':
        return NoticeBoardType.vacation;
      case 'course':
        return NoticeBoardType.course;
      case 'exam':
      default:
        return NoticeBoardType.exam;
    }
  }

  // Normalize incoming date to 'yyyy-MM-dd' to make calendar comparisons reliable
  String _normalizeDateString(dynamic rawDate) {
    try {
      final dt = _parseDate(rawDate);
      if (dt != null) {
        return DateFormat('yyyy-MM-dd').format(dt.toLocal());
      }
      return (rawDate ?? '').toString();
    } catch (e) {
      print('WARN: Failed to normalize date "$rawDate": $e');
      return (rawDate ?? '').toString();
    }
  }

  // Robust date parser for various possible backend formats
  DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;

    // If already DateTime
    if (raw is DateTime) return raw;

    // Mongo style: {"$date": "..."} where value may be ISO string or epoch
    if (raw is Map<String, dynamic> && raw.containsKey('\$date')) {
      final v = raw['\$date'];
      return _parseDate(v);
    }

    // Epoch numbers
    if (raw is int) {
      // Heuristic: treat as ms if > seconds range
      if (raw > 100000000000) {
        return DateTime.fromMillisecondsSinceEpoch(raw, isUtc: true);
      } else {
        return DateTime.fromMillisecondsSinceEpoch(raw * 1000, isUtc: true);
      }
    }

    if (raw is String) {
      // ISO8601 / common formats
      final iso = DateTime.tryParse(raw);
      if (iso != null) return iso;

      // Try specific patterns
      final patterns = [
        'dd MMMM yyyy',
        'MMM dd, yyyy',
        'yyyy-MM-dd',
        'dd/MM/yyyy',
        'MM/dd/yyyy',
      ];
      for (final p in patterns) {
        try {
          final parsed = DateFormat(p).parse(raw, true);
          return parsed;
        } catch (_) {}
      }
    }

    return null;
  }
}
