import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils.dart';
import '../models/resource.dart';
import '../providers/language_provider.dart';
import '../providers/resource_provider.dart';

class ResourcesView extends StatefulWidget {
  const ResourcesView({super.key});

  @override
  State<ResourcesView> createState() => _ResourcesViewState();
}

class _ResourcesViewState extends State<ResourcesView>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  static const _subjectIcons = <String, IconData>{
    'Computer Science': Icons.computer,
    'Mathematics': Icons.calculate,
    'Physics': Icons.science,
    'Chemistry': Icons.biotech,
  };

  static const _subjectColors = <String, Color>{
    'Computer Science': Color(0xFF667EEA),
    'Mathematics': Color(0xFF10B981),
    'Physics': Color(0xFFF59E0B),
    'Chemistry': Color(0xFF8B5CF6),
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, ResourceProvider>(
      builder: (context, languageProvider, resourceProvider, child) {
        final isEnglish = languageProvider.currentLanguage == 'en';

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: Text(
              isEnglish ? 'Study Resources' : 'অধ্যয়ন সামগ্রী',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Color(0xFF1F2937)),
                onPressed: resourceProvider.refresh,
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(120),
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Search box — filters server-side (`?search=`), debounced.
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: isEnglish
                              ? 'Search resources...'
                              : 'রিসোর্স খুঁজুন...',
                          hintStyle: TextStyle(color: Colors.grey[500]),
                          border: InputBorder.none,
                          icon: const Icon(Icons.search, color: Color(0xFF667EEA)),
                          suffixIcon: resourceProvider.search.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    resourceProvider.clearFilters();
                                  },
                                ),
                        ),
                        onChanged: resourceProvider.setSearch,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      labelColor: const Color(0xFF667EEA),
                      unselectedLabelColor: Colors.grey[600],
                      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                      indicatorColor: const Color(0xFF667EEA),
                      indicatorWeight: 3,
                      tabs: [
                        Tab(text: isEnglish ? 'All' : 'সব'),
                        Tab(text: isEnglish ? 'Recent' : 'সাম্প্রতিক'),
                        Tab(text: isEnglish ? 'Favorites' : 'পছন্দের'),
                        Tab(text: isEnglish ? 'Downloaded' : 'ডাউনলোড'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildAllResourcesTab(context, resourceProvider, isEnglish),
              _buildListTab(
                context,
                resourceProvider,
                resourceProvider.recent,
                isEnglish,
                Icons.history,
                isEnglish ? 'No recent resources' : 'কোন সাম্প্রতিক রিসোর্স নেই',
              ),
              _buildListTab(
                context,
                resourceProvider,
                resourceProvider.bookmarked,
                isEnglish,
                Icons.favorite_outline,
                isEnglish
                    ? 'Bookmark resources to see them here'
                    : 'রিসোর্স বুকমার্ক করুন এখানে দেখতে',
              ),
              _buildListTab(
                context,
                resourceProvider,
                resourceProvider.downloaded,
                isEnglish,
                Icons.download_outlined,
                isEnglish ? 'No downloaded resources' : 'কোন ডাউনলোড করা রিসোর্স নেই',
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () =>
                _showAddResourceDialog(context, resourceProvider, isEnglish),
            backgroundColor: const Color(0xFF667EEA),
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              isEnglish ? 'Add Resource' : 'রিসোর্স যোগ করুন',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAllResourcesTab(
      BuildContext context, ResourceProvider resourceProvider, bool isEnglish) {
    if (resourceProvider.isLoading && resourceProvider.resources.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: resourceProvider.refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSubjectCategories(context, resourceProvider, isEnglish),
            const SizedBox(height: 24),
            if (resourceProvider.resources.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    isEnglish
                        ? 'No resources match your search'
                        : 'আপনার অনুসন্ধানে কিছু মেলেনি',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              )
            else ...[
              _buildFeaturedSection(context, resourceProvider, isEnglish),
              const SizedBox(height: 24),
              _buildResourcesByType(context, resourceProvider, isEnglish),
            ],
          ],
        ),
      ),
    );
  }

  /// Subject tiles: counts are the real per-subject totals, and tapping one
  /// re-queries the API with `?subject=`.
  Widget _buildSubjectCategories(
      BuildContext context, ResourceProvider resourceProvider, bool isEnglish) {
    final counts = resourceProvider.countsBySubject;
    final subjects = {..._subjectIcons.keys, ...counts.keys}.toList()..sort();
    final selected = resourceProvider.subject;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isEnglish ? 'Browse by Subject' : 'বিষয় অনুযায়ী ব্রাউজ করুন',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            if (selected != 'All')
              TextButton(
                onPressed: resourceProvider.clearFilters,
                child: Text(isEnglish ? 'Clear' : 'মুছুন'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
          ),
          itemCount: subjects.length,
          itemBuilder: (context, index) {
            final subject = subjects[index];
            final color = _subjectColors[subject] ?? const Color(0xFF667EEA);
            final icon = _subjectIcons[subject] ?? Icons.folder_outlined;
            final isSelected = selected == subject;

            return GestureDetector(
              onTap: () => resourceProvider
                  .setSubject(isSelected ? 'All' : subject),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: isSelected ? Border.all(color: color, width: 2) : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(icon, color: color, size: 24),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${counts[subject] ?? 0}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      subject,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      isEnglish ? 'Resources' : 'রিসোর্স',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFeaturedSection(
      BuildContext context, ResourceProvider resourceProvider, bool isEnglish) {
    final featuredResources = resourceProvider.resources.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEnglish ? 'Featured Resources' : 'বিশেষ রিসোর্স',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: featuredResources.length,
            itemBuilder: (context, index) {
              final resource = featuredResources[index];
              final gradient = _getResourceGradientColors(resource.type);

              return GestureDetector(
                onTap: () => resourceProvider.open(resource),
                child: Container(
                  width: 280,
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: gradient[0].withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _getResourceIcon(resource.type),
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              resource.type,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        resource.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        resource.description,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 13,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(
                            Icons.subject,
                            color: Colors.white.withOpacity(0.8),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              resource.subject,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.arrow_forward,
                              color: Colors.white, size: 16),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResourcesByType(
      BuildContext context, ResourceProvider resourceProvider, bool isEnglish) {
    final groupedResources = <String, List<Resource>>{};
    for (final resource in resourceProvider.resources) {
      groupedResources.putIfAbsent(resource.type, () => []).add(resource);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEnglish ? 'All Resources' : 'সকল রিসোর্স',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 16),
        ...groupedResources.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      _getResourceIcon(entry.key),
                      color: const Color(0xFF667EEA),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF667EEA).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${entry.value.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF667EEA),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ...entry.value.map((resource) =>
                  _buildModernResourceCard(context, resourceProvider, resource, isEnglish)),
              const SizedBox(height: 16),
            ],
          );
        }),
      ],
    );
  }

  /// Shared card for every tab. The bookmark and download buttons hit the API
  /// and flip state; tapping the card records an "opened" timestamp.
  Widget _buildModernResourceCard(BuildContext context,
      ResourceProvider resourceProvider, Resource resource, bool isEnglish) {
    return GestureDetector(
      onTap: () => resourceProvider.open(resource),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getResourceColor(resource.type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getResourceIcon(resource.type),
                color: _getResourceColor(resource.type),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resource.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    resource.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          resource.subject,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (resource.lastOpenedAt != null) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.access_time, size: 12, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        // Real "last opened" time, not a hardcoded "2 days ago".
                        Text(
                          AppUtils.getTimeAgo(resource.lastOpenedAt!),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  onPressed: () => resourceProvider.toggleBookmark(resource),
                  icon: Icon(
                    resource.isBookmarked
                        ? Icons.bookmark
                        : Icons.bookmark_outline,
                  ),
                  iconSize: 20,
                  color: resource.isBookmarked
                      ? const Color(0xFFF59E0B)
                      : Colors.grey[600],
                ),
                IconButton(
                  onPressed: () => resourceProvider.toggleDownload(resource),
                  icon: Icon(
                    resource.isDownloaded
                        ? Icons.download_done
                        : Icons.download_outlined,
                  ),
                  iconSize: 20,
                  color: resource.isDownloaded
                      ? const Color(0xFF10B981)
                      : const Color(0xFF667EEA),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Recent / Favorites / Downloaded all render the same list, just a different
  /// server-side filter.
  Widget _buildListTab(
    BuildContext context,
    ResourceProvider resourceProvider,
    List<Resource> items,
    bool isEnglish,
    IconData emptyIcon,
    String emptyMessage,
  ) {
    return RefreshIndicator(
      onRefresh: resourceProvider.refresh,
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 120),
                Icon(emptyIcon, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    emptyMessage,
                    style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) => _buildModernResourceCard(
                context,
                resourceProvider,
                items[index],
                isEnglish,
              ),
            ),
    );
  }

  void _showAddResourceDialog(
      BuildContext context, ResourceProvider resourceProvider, bool isEnglish) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final urlController = TextEditingController();
    var type = 'Study Guide';
    var subject = 'Computer Science';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(isEnglish ? 'Add New Resource' : 'নতুন রিসোর্স যোগ করুন'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: isEnglish ? 'Resource Title' : 'রিসোর্স শিরোনাম',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: isEnglish ? 'Description' : 'বিবরণ',
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(
                    labelText: 'URL',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: InputDecoration(
                    labelText: isEnglish ? 'Type' : 'ধরন',
                    border: const OutlineInputBorder(),
                  ),
                  items: const [
                    'Study Guide',
                    'Tutorial',
                    'Article',
                    'Video',
                    'Practice',
                    'Template',
                  ]
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (value) =>
                      setDialogState(() => type = value ?? 'Study Guide'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: subject,
                  decoration: InputDecoration(
                    labelText: isEnglish ? 'Subject' : 'বিষয়',
                    border: const OutlineInputBorder(),
                  ),
                  items: _subjectIcons.keys
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (value) => setDialogState(
                      () => subject = value ?? 'Computer Science'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(isEnglish ? 'Cancel' : 'বাতিল'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                if (title.isEmpty) return;

                final ok = await resourceProvider.addResource(
                  Resource(
                    title: title,
                    description: descriptionController.text.trim(),
                    type: type,
                    subject: subject,
                    url: urlController.text.trim().isEmpty
                        ? '#'
                        : urlController.text.trim(),
                  ),
                );
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok
                        ? (isEnglish ? 'Resource added' : 'রিসোর্স যোগ হয়েছে')
                        : (isEnglish
                            ? 'Could not add the resource'
                            : 'রিসোর্স যোগ করা যায়নি')),
                    backgroundColor:
                        ok ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  ),
                );
              },
              child: Text(isEnglish ? 'Add' : 'যোগ করুন'),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getResourceGradientColors(String type) {
    switch (type) {
      case 'Study Guide':
        return [const Color(0xFF667EEA), const Color(0xFF764BA2)];
      case 'Tutorial':
        return [const Color(0xFF10B981), const Color(0xFF059669)];
      case 'Article':
        return [const Color(0xFFF59E0B), const Color(0xFFD97706)];
      case 'Video':
        return [const Color(0xFFEF4444), const Color(0xFFDC2626)];
      case 'Practice':
        return [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)];
      case 'Template':
        return [const Color(0xFF06B6D4), const Color(0xFF0891B2)];
      default:
        return [Colors.grey, Colors.grey.shade600];
    }
  }

  Color _getResourceColor(String type) {
    switch (type) {
      case 'Study Guide':
        return const Color(0xFF667EEA);
      case 'Tutorial':
        return const Color(0xFF10B981);
      case 'Article':
        return const Color(0xFFF59E0B);
      case 'Video':
        return const Color(0xFFEF4444);
      case 'Practice':
        return const Color(0xFF8B5CF6);
      case 'Template':
        return const Color(0xFF06B6D4);
      default:
        return Colors.grey;
    }
  }

  IconData _getResourceIcon(String type) {
    switch (type) {
      case 'Study Guide':
        return Icons.book;
      case 'Tutorial':
        return Icons.play_lesson;
      case 'Article':
        return Icons.article;
      case 'Video':
        return Icons.video_library;
      case 'Practice':
        return Icons.quiz;
      case 'Template':
        return Icons.description;
      default:
        return Icons.file_present;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
