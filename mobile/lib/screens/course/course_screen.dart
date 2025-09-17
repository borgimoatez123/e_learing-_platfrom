import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import '../../controllers/course_controller.dart';
import '../../models/course.dart';
import '../../utils/constants/colors.dart';
import 'course_details_screen.dart';

class CourseScreen extends StatefulWidget {
  final String subjectId;
  final String subjectName;
  final String? classId;

  const CourseScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
    this.classId,
  });

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen>
    with TickerProviderStateMixin {
  late CourseController _courseController;
  late TabController _tabController;
  Map<String, YoutubePlayerController> _youtubeControllers = {};

  // Resource filter options
  final List<String> _resourceTabs = [
    'All',
    'Videos',
    'Text',
    'Images',
    'PDFs',
  ];
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _courseController = CourseController();
    _tabController = TabController(length: _resourceTabs.length, vsync: this);
    _loadCourses();
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (var controller in _youtubeControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCourses() async {
    // Validate IDs before making API calls
    if (!_courseController.isValidObjectId(widget.subjectId)) {
      _showErrorDialog(
        'Invalid Subject ID',
        'The subject ID format is invalid. Please contact support.',
      );
      return;
    }

    if (widget.classId != null &&
        !_courseController.isValidObjectId(widget.classId!)) {
      _showErrorDialog(
        'Invalid Class ID',
        'The class ID format is invalid. Please contact support.',
      );
      return;
    }

    if (widget.classId != null) {
      await _courseController.fetchCoursesBySubjectAndClass(
        widget.subjectId,
        widget.classId!,
      );
    } else {
      await _courseController.fetchCoursesBySubject(widget.subjectId);
    }

    // Initialize YouTube controllers for video resources
    _initializeYouTubeControllers();
  }

  bool _isYouTubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to previous screen
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subjectName),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: AnimatedBuilder(
        animation: _courseController,
        builder: (context, child) {
          if (_courseController.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_courseController.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading courses',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _courseController.errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadCourses,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (_courseController.courses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 64,
                    color: Theme.of(context).disabledColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No courses found',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'There are no courses available for this subject.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _courseController.courses.length,
            itemBuilder: (context, index) {
              final course = _courseController.courses[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  onTap: () => _showCourseDetails(course),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                course.isOnline ? Icons.computer : Icons.school,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    course.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  if (course.description.isNotEmpty)
                                    Text(
                                      course.description,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color:
                                                Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? TColors.textwhite.withOpacity(
                                                    0.7,
                                                  )
                                                : TColors.textSecondary
                                                      .withOpacity(0.8),
                                          ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (course.teacher != null)
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.person,
                                      size: 16,
                                      color: TColors.info,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        course.teacher!.name,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (course.classInfo != null)
                              Expanded(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.class_,
                                      size: 16,
                                      color: TColors.success,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        course.classInfo!.name,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: course.isOnline
                                    ? TColors.success.withOpacity(0.2)
                                    : TColors.info.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                course.isOnline ? 'Online' : 'Offline',
                                style: TextStyle(
                                  color: course.isOnline
                                      ? TColors.success
                                      : TColors.info,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '${course.resources.length} resources',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showCourseDetails(Course course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseDetailsScreen(course: course),
      ),
    );
  }

  Widget _buildInfoCard(
    String title,
    String content,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(
          Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.1,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(
            Theme.of(context).brightness == Brightness.dark ? 0.5 : 0.3,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  content,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<CourseResource> _getFilteredResources(
    List<CourseResource> resources,
    String filter,
  ) {
    switch (filter) {
      case 'Videos':
        return resources.where((r) => r.type == 'video').toList();
      case 'Text':
        return resources.where((r) => r.type == 'text').toList();
      case 'Images':
        return resources.where((r) => r.type == 'image').toList();
      case 'PDFs':
        return resources.where((r) => r.type == 'pdf').toList();
      default:
        return resources;
    }
  }

  Widget _buildResourcesList(List<CourseResource> resources) {
    if (resources.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 48,
              color: Theme.of(context).disabledColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No resources in this category',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).disabledColor,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: resources.length,
      itemBuilder: (context, index) {
        final resource = resources[index];
        return _buildResourceWidget(resource, index);
      },
    );
  }

  Widget _buildResourceWidget(CourseResource resource, int index) {
    switch (resource.type) {
      case 'video':
        return _buildVideoResource(resource, index);
      case 'text':
        return _buildTextResource(resource); // Remove the index parameter
      case 'image':
        return _buildImageResource(resource, index);
      case 'pdf':
        return _buildPdfResource(resource, index);
      default:
        return _buildGenericResource(resource, index);
    }
  }

  Widget _buildVideoResource(CourseResource resource, int index) {
    if (_isYouTubeUrl(resource.url)) {
      final controller = _youtubeControllers[resource.url];
      if (controller != null) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8.0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: YoutubePlayer(
              controller: controller,
              showVideoProgressIndicator: true,
              progressIndicatorColor: Theme.of(context).primaryColor,
              onReady: () {
                // Video is ready
              },
              onEnded: (data) {
                // Video ended
              },
            ),
          ),
        );
      }
    }

    // Fallback for non-YouTube videos or failed YouTube videos
    return _buildResourceCard(
      'Video Resource',
      'Tap to open video',
      Icons.play_circle_outline,
      TColors.error,
      () => _launchUrl(resource.url),
      index,
    );
  }

  Widget _buildTextResource(CourseResource resource) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Text(
        resource.url, // Display the actual text content from url field
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : Colors.black,
        ),
      ),
    );
  }

  Widget _buildImageResource(CourseResource resource, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          resource.url,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return _buildResourceCard(
              'Image Resource',
              'Failed to load image',
              Icons.broken_image,
              TColors.error,
              () => _launchUrl(resource.url),
              index,
            );
          },
        ),
      ),
    );
  }

  Widget _buildPdfResource(CourseResource resource, int index) {
    return FutureBuilder<bool>(
      future: _checkPdfUrl(resource.url),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            height: 200,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || snapshot.data != true) {
          return _buildResourceCard(
            'PDF Resource',
            'Failed to load PDF',
            Icons.picture_as_pdf,
            TColors.error,
            () => _launchUrl(resource.url),
            index,
          );
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 400,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8.0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SfPdfViewer.network(
              resource.url,
              onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
                // Handle PDF load failure
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to load PDF: ${details.error}'),
                    backgroundColor: TColors.error,
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildGenericResource(CourseResource resource, int index) {
    IconData icon;
    Color color;
    String title;

    switch (resource.type) {
      case 'video':
        icon = Icons.play_circle_outline;
        color = TColors.error;
        title = 'Video Resource';
        break;
      case 'image':
        icon = Icons.image;
        color = TColors.warning;
        title = 'Image Resource';
        break;
      case 'pdf':
        icon = Icons.picture_as_pdf;
        color = TColors.error;
        title = 'PDF Resource';
        break;
      default:
        icon = Icons.link;
        color = TColors.info;
        title = 'Resource';
    }

    return _buildResourceCard(
      title,
      'Tap to open',
      icon,
      color,
      () => _launchUrl(resource.url),
      index,
    );
  }

  Widget _buildResourceCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        elevation: 2,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Theme.of(context).disabledColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _checkPdfUrl(String url) async {
    try {
      final response = await http.head(Uri.parse(url));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<void> _launchUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not launch $url'),
              backgroundColor: TColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error launching URL: $e'),
            backgroundColor: TColors.error,
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  void _initializeYouTubeControllers() {
    for (var course in _courseController.courses) {
      // Change _courses to _courseController.courses
      for (var resource in course.resources) {
        if (resource.type == 'video' && _isYouTubeUrl(resource.url)) {
          final videoId = YoutubePlayer.convertUrlToId(resource.url);
          if (videoId != null) {
            _youtubeControllers[resource.url] = YoutubePlayerController(
              initialVideoId: videoId,
              flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
            );
          }
        }
      }
    }
  }
}
