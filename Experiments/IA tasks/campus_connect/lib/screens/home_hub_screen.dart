import 'package:flutter/material.dart';
import '../models/event.dart';
import '../routes/app_router.dart';
import '../state/campus_app_state.dart';
import '../utils/app_localizations.dart';
import '../utils/date_and_search_helpers.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/event_card.dart';
import '../widgets/event_grid_tile.dart';
import '../widgets/note_tile.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/sticky_header_delegate.dart';

class HomeHubScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final CampusAppState state;
  final Function(Locale)? onLocaleChange;
  final Locale? currentLocale;

  const HomeHubScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
    required this.state,
    this.onLocaleChange,
    this.currentLocale,
  });

  @override
  State<HomeHubScreen> createState() => _HomeHubScreenState();
}

class _HomeHubScreenState extends State<HomeHubScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _categories = ['All', 'Tech', 'Sports', 'Cultural', 'Academic'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final realtimeService = widget.state.realtimeService;

        return Scaffold(
          drawer: _buildAppDrawer(context, loc, isDark),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('fab_add_action'),
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            icon: Icon(_tabController.index == 2 ? Icons.edit_note_rounded : Icons.add_circle_outline_rounded),
            label: Text(_tabController.index == 2 ? loc.translate('new_note') : loc.translate('create_event')),
            onPressed: () {
              if (_tabController.index == 2) {
                Navigator.pushNamed(context, AppRouter.noteEditor);
              } else {
                Navigator.pushNamed(context, AppRouter.createEvent);
              }
            },
          ),
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                // CustomScrollView SliverAppBar (CO5)
                SliverAppBar(
                  expandedHeight: 180.0,
                  floating: false,
                  pinned: true,
                  title: Text(
                    loc.translate('app_title'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.primary.withValues(alpha: 0.75),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: 20,
                            top: 40,
                            child: Icon(
                              Icons.school_rounded,
                              size: 100,
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          Positioned(
                            left: 16,
                            bottom: 60,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.translate('tagline'),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: realtimeService.isOffline ? Colors.orange : Colors.green,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            realtimeService.isOffline ? Icons.cloud_off : Icons.cloud_done,
                                            size: 12,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            realtimeService.isOffline ? 'Offline Mode' : 'Cloud Connected',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    // Network Toggle Button (Simulate Offline / Online)
                    IconButton(
                      icon: Icon(realtimeService.isOffline ? Icons.wifi_off : Icons.wifi),
                      tooltip: realtimeService.isOffline ? 'Go Online' : 'Go Offline',
                      onPressed: () {
                        setState(() {
                          realtimeService.toggleNetwork(!realtimeService.isOffline);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              realtimeService.isOffline
                                  ? 'Offline mode active (Optimistic writes queued)'
                                  : 'Online: Synced local writes to cloud',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    // Language Selector
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.language_rounded),
                      tooltip: loc.translate('language'),
                      onSelected: (code) {
                        widget.onLocaleChange?.call(Locale(code));
                      },
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(value: 'en', child: Text('🇺🇸 English')),
                        const PopupMenuItem(value: 'es', child: Text('🇪🇸 Español')),
                        const PopupMenuItem(value: 'hi', child: Text('🇮🇳 हिन्दी')),
                      ],
                    ),
                    // Theme Toggle
                    IconButton(
                      key: const Key('theme_toggle_btn'),
                      icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
                      tooltip: loc.translate('dark_mode'),
                      onPressed: widget.onToggleTheme,
                    ),
                  ],
                  bottom: TabBar(
                    controller: _tabController,
                    tabs: [
                      Tab(icon: const Icon(Icons.event_outlined), text: loc.translate('upcoming')),
                      Tab(icon: const Icon(Icons.bookmark_added_outlined), text: loc.translate('my_events')),
                      Tab(icon: const Icon(Icons.note_alt_outlined), text: loc.translate('notes')),
                    ],
                  ),
                ),
              ];
            },
            body: Column(
              children: [
                // Search Input Row
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: TextField(
                    key: const Key('search_input_field'),
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: _tabController.index == 2
                          ? 'Search notes by topic or tag...'
                          : 'Search events by title or venue...',
                      prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ),

                // Category Filter Chips
                if (_tabController.index != 2)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    child: Row(
                      children: _categories.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            key: Key('filter_chip_$cat'),
                            label: Text(cat == 'All' ? loc.translate('all') : cat),
                            selected: isSelected,
                            selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
                            checkmarkColor: theme.colorScheme.primary,
                            onSelected: (_) => setState(() => _selectedCategory = cat),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                // TabBarView Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildUpcomingComplexCustomScrollView(loc, theme),
                      _buildMyEventsTab(loc),
                      _buildNotesTab(loc),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Complex Home Layout: CustomScrollView + Sticky Headers + StreamBuilder + Mixed Grid/List
  Widget _buildUpcomingComplexCustomScrollView(AppLocalizations loc, ThemeData theme) {
    return CustomScrollView(
      slivers: [
        // 1. Sticky Category Header for Real-time Firestore Events
        SliverPersistentHeader(
          pinned: true,
          delegate: StickyHeaderDelegate(
            title: '⚡ REAL-TIME CAMPUS EVENTS (FIRESTORE)',
            trailing: const Icon(Icons.stream, size: 18, color: Colors.teal),
          ),
        ),

        // StreamBuilder for Real-time Firestore Events
        StreamBuilder<List<Event>>(
          stream: widget.state.realtimeService.eventStream,
          initialData: widget.state.realtimeService.currentEvents,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }

            final items = snapshot.data ?? [];
            final filtered = SearchHelper.filterEvents(items, _searchQuery, category: _selectedCategory);

            if (filtered.isEmpty) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: Text('No real-time events available.')),
                ),
              );
            }

            // Mixed Grid: 2-column Grid for real-time events
            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.95,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final ev = filtered[index];
                    return EventGridTile(
                      event: ev,
                      onTap: () => Navigator.pushNamed(context, AppRouter.eventDetail, arguments: ev),
                      onToggleRsvp: () => widget.state.realtimeService.toggleRsvp(ev.id),
                    );
                  },
                  childCount: filtered.length,
                ),
              ),
            );
          },
        ),

        // 2. Sticky Header for Public API Events
        SliverPersistentHeader(
          pinned: true,
          delegate: StickyHeaderDelegate(
            title: '🌐 PUBLIC EVENTS (REST API)',
            trailing: IconButton(
              icon: const Icon(Icons.refresh, size: 18),
              tooltip: 'Reload API Events',
              onPressed: () => widget.state.fetchApiEvents(),
            ),
          ),
        ),

        // API Loading Skeleton Loaders or Error State
        if (widget.state.isApiLoading)
          SliverToBoxAdapter(
            child: Column(
              children: List.generate(3, (index) => const EventCardSkeleton()),
            ),
          )
        else if (widget.state.apiError != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'API Error: ${widget.state.apiError}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.state.fetchApiEvents(),
                        child: const Text('RETRY'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          // Mixed List: Traditional ListView Sliver for Public Events
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final ev = widget.state.apiEvents[index];
                return EventCard(
                  event: ev,
                  onTap: () => Navigator.pushNamed(context, AppRouter.eventDetail, arguments: ev),
                  onToggleRsvp: () => widget.state.toggleRsvp(ev.id),
                );
              },
              childCount: widget.state.apiEvents.length,
            ),
          ),

        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  Widget _buildMyEventsTab(AppLocalizations loc) {
    final rsvps = widget.state.rsvpEvents;
    final filtered = SearchHelper.filterEvents(rsvps, _searchQuery, category: _selectedCategory);

    if (filtered.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.bookmark_border_rounded,
        title: loc.translate('no_rsvp_yet'),
        message: 'Explore campus events and tap RSVP to add them to your schedule.',
        actionLabel: 'Browse Events',
        onAction: () => _tabController.animateTo(0),
      );
    }

    return ListView.builder(
      key: const Key('my_events_list_view'),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final event = filtered[index];
        return EventCard(
          event: event,
          onTap: () => Navigator.pushNamed(context, AppRouter.eventDetail, arguments: event),
          onToggleRsvp: () => widget.state.toggleRsvp(event.id),
        );
      },
    );
  }

  Widget _buildNotesTab(AppLocalizations loc) {
    final filtered = SearchHelper.filterNotes(widget.state.notes, _searchQuery);

    if (filtered.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.note_alt_outlined,
        title: loc.translate('no_notes_found'),
        message: 'Keep track of your study materials, exam dates, and ideas.',
        actionLabel: 'Write First Note',
        onAction: () => Navigator.pushNamed(context, AppRouter.noteEditor),
      );
    }

    return ListView.builder(
      key: const Key('notes_list_view'),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final note = filtered[index];
        return NoteTile(
          note: note,
          onEdit: () => Navigator.pushNamed(context, AppRouter.noteEditor, arguments: note),
          onDelete: () => widget.state.deleteNote(note.id),
        );
      },
    );
  }

  Widget _buildAppDrawer(BuildContext context, AppLocalizations loc, bool isDark) {
    final theme = Theme.of(context);
    return Drawer(
      key: const Key('app_drawer'),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [theme.colorScheme.primary, theme.colorScheme.primary.withValues(alpha: 0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            accountName: Text(loc.translate('app_title'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            accountEmail: Text(loc.translate('tagline')),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.school_rounded, size: 40, color: Colors.teal),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.event_available_rounded),
            title: Text(loc.translate('upcoming')),
            selected: _tabController.index == 0,
            onTap: () {
              Navigator.pop(context);
              _tabController.animateTo(0);
            },
          ),
          ListTile(
            leading: const Icon(Icons.bookmark_added_rounded),
            title: Text(loc.translate('my_events')),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(12)),
              child: Text('${widget.state.rsvpEvents.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
            selected: _tabController.index == 1,
            onTap: () {
              Navigator.pop(context);
              _tabController.animateTo(1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.note_alt_rounded),
            title: Text(loc.translate('notes')),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(12)),
              child: Text('${widget.state.notes.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
            selected: _tabController.index == 2,
            onTap: () {
              Navigator.pop(context);
              _tabController.animateTo(2);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.storage_rounded, color: Colors.teal),
            title: Text(loc.translate('preferences_synced')),
            subtitle: Text('RSVP Status: ${widget.state.rsvpEvents.length} items'),
            dense: true,
          ),
          ListTile(
            leading: const Icon(Icons.cloud_sync_rounded, color: Colors.indigo),
            title: const Text('Real-Time Firestore Sync'),
            subtitle: Text('Status: ${widget.state.realtimeService.isOffline ? "Offline" : "Connected"}'),
            dense: true,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_rounded, color: Colors.blueGrey),
            title: const Text('Profile & Settings'),
            subtitle: const Text('Theme, language & storage management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRouter.settingsRoute);
            },
          ),
          ListTile(
            leading: Icon(widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            title: Text(loc.translate('dark_mode')),
            trailing: Switch(
              value: widget.isDarkMode,
              onChanged: (_) => widget.onToggleTheme(),
            ),
          ),
        ],
      ),
    );
  }
}
