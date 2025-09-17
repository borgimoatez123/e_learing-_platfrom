import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import '../../models/course.dart';
import '../../utils/constants/colors.dart';

class CourseDetailsScreen extends StatefulWidget {
  final Course course;

  const CourseDetailsScreen({super.key, required this.course});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen>
    with TickerProviderStateMixin {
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _resourceTabs.length, vsync: this);
    _initializeYouTubeControllers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (var controller in _youtubeControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeYouTubeControllers() {
    for (var resource in widget.course.resources) {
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

  bool _isYouTubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course.title),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Course metadata section (top area)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).primaryColor.withOpacity(0.1),
                    Theme.of(context).primaryColor.withOpacity(0.05),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Course title and icon
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          widget.course.isOnline
                              ? Icons.computer
                              : Icons.school,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.course.title,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: widget.course.isOnline
                                    ? TColors.success.withOpacity(0.2)
                                    : TColors.info.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.course.isOnline
                                    ? 'Online Course'
                                    : 'Offline Course',
                                style: TextStyle(
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? (widget.course.isOnline
                                            ? TColors.success
                                            : TColors.info)
                                      : (widget.course.isOnline
                                            ? TColors.success
                                            : TColors.info),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Course description
                  if (widget.course.description.isNotEmpty) ...[
                    Text(
                      'Description',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.course.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Teacher and class info row
                  Row(
                    children: [
                      if (widget.course.teacher != null) ...[
                        Expanded(
                          child: _buildInfoCard(
                            'Teacher',
                            widget.course.teacher!.name,
                            widget.course.teacher!.email,
                            Icons.person,
                            TColors.info,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Created date
                  _buildInfoCard(
                    'Created',
                    widget.course.createdAt != null
                        ? _formatDate(widget.course.createdAt!)
                        : 'Not available',
                    '',
                    Icons.calendar_today,
                    TColors.warning,
                  ),
                ],
              ),
            ),

            // Resources section
            if (widget.course.resources.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  labelColor: Theme.of(context).primaryColor,
                  unselectedLabelColor: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.color,
                  indicatorColor: Theme.of(context).primaryColor,
                  tabs: _resourceTabs.map((tab) => Tab(text: tab)).toList(),
                ),
              ),

              // Resources content with dynamic height
              SizedBox(
                height:
                    MediaQuery.of(context).size.height * 0.6, // Dynamic height
                child: TabBarView(
                  controller: _tabController,
                  children: _resourceTabs.map((tab) {
                    final filteredResources = _getFilteredResources(
                      widget.course.resources,
                      tab,
                    );
                    return _buildResourcesList(filteredResources);
                  }).toList(),
                ),
              ),
            ] else ...[
              Container(
                height: 300,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.folder_open,
                        size: 64,
                        color: Theme.of(context).disabledColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No resources found',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Theme.of(context).disabledColor),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This course doesn\'t have any resources yet.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).disabledColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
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
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: Theme.of(
                        context,
                      ).textTheme.bodySmall?.color?.withOpacity(0.7),
                    ),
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
        return _buildTextResource(resource, index);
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
            ),
          ),
        );
      }
    }
    return _buildGenericResource(resource, index);
  }

  Widget _buildTextResource(CourseResource resource, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.article, color: TColors.info, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Text Content ${index + 1}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: TColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            resource.url, // Display the actual text content from url field
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: TColors.textSecondary,
              height: 1.5, // Better line spacing for readability
            ),
          ),
        ],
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              resource.url,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  color: Theme.of(context).cardColor,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.broken_image,
                          size: 48,
                          color: Theme.of(context).disabledColor,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Failed to load image',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).disabledColor,
                              ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Container(
              padding: const EdgeInsets.all(12),
              color: Theme.of(context).cardColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resource.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (resource.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      resource.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
          ],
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
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final isValidPdf = snapshot.data ?? false;

        if (isValidPdf) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            height: 300,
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
                onDocumentLoadFailed: (details) {
                  // Handle the error - show a snackbar and log the error
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Failed to load PDF: ${details.description}',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                  // The widget will automatically show an error state
                },
              ),
            ),
          );
        } else {
          return _buildGenericResource(resource, index);
        }
      },
    );
  }

  Widget _buildGenericResource(CourseResource resource, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getResourceColor(resource.type).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getResourceIcon(resource.type),
              color: _getResourceColor(resource.type),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (resource.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    resource.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  resource.type.toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _getResourceColor(resource.type),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _launchUrl(resource.url),
            icon: Icon(
              Icons.open_in_new,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _checkPdfUrl(String url) async {
    try {
      final response = await http.head(Uri.parse(url));
      final contentType = response.headers['content-type'];
      return contentType != null && contentType.contains('pdf');
    } catch (e) {
      return false;
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  IconData _getResourceIcon(String type) {
    switch (type) {
      case 'video':
        return Icons.play_circle_filled;
      case 'text':
        return Icons.article;
      case 'image':
        return Icons.image;
      case 'pdf':
        return Icons.picture_as_pdf;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getResourceColor(String type) {
    switch (type) {
      case 'video':
        return TColors.error;
      case 'text':
        return TColors.info;
      case 'image':
        return TColors.success;
      case 'pdf':
        return TColors.warning;
      default:
        return TColors.info;
    }
  }
}
