import 'package:flutter/material.dart';
import '../models/event.dart';
import '../state/campus_app_state.dart';
import '../utils/app_localizations.dart';
import '../utils/date_and_search_helpers.dart';

class EventDetailScreen extends StatelessWidget {
  final Event event;
  final CampusAppState state;

  const EventDetailScreen({
    super.key,
    required this.event,
    required this.state,
  });

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'tech':
        return Colors.indigo;
      case 'sports':
        return Colors.deepOrange;
      case 'cultural':
        return Colors.purple;
      case 'academic':
        return Colors.teal;
      default:
        return Colors.blueGrey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'tech':
        return Icons.code_rounded;
      case 'sports':
        return Icons.sports_soccer_rounded;
      case 'cultural':
        return Icons.music_note_rounded;
      case 'academic':
        return Icons.menu_book_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        // Fetch latest state of this event
        final currentEvent = state.events.firstWhere(
          (e) => e.id == event.id,
          orElse: () => event,
        );

        final catColor = _getCategoryColor(currentEvent.category);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // Hero animated header
              SliverAppBar(
                expandedHeight: 260.0,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    currentEvent.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'event_image_${currentEvent.id}',
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [catColor.withOpacity(0.85), catColor],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              _getCategoryIcon(currentEvent.category),
                              size: 110,
                              color: Colors.white.withOpacity(0.4),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.7),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category badge & RSVP status
                      Row(
                        children: [
                          Chip(
                            avatar: Icon(_getCategoryIcon(currentEvent.category), size: 18, color: catColor),
                            label: Text(
                              currentEvent.category,
                              style: TextStyle(color: catColor, fontWeight: FontWeight.bold),
                            ),
                            backgroundColor: catColor.withOpacity(0.12),
                          ),
                          const Spacer(),
                          if (currentEvent.isRsvp)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.green, width: 1.2),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.check_circle_rounded, size: 16, color: Colors.green),
                                  const SizedBox(width: 6),
                                  Text(
                                    loc.translate('attending'),
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Location & Timing Card
                      Card(
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: theme.colorScheme.primary.withOpacity(0.15),
                                    child: Icon(Icons.calendar_month_rounded, color: theme.colorScheme.primary),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          loc.translate('date_time'),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark ? Colors.white60 : Colors.black54,
                                          ),
                                        ),
                                        Text(
                                          currentEvent.eventDate.toFormattedString(),
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.amber.withOpacity(0.15),
                                    child: const Icon(Icons.location_on_rounded, color: Colors.amber),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          loc.translate('location'),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark ? Colors.white60 : Colors.black54,
                                          ),
                                        ),
                                        Text(
                                          currentEvent.location,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Description
                      Text(
                        loc.translate('description'),
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentEvent.description,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 36),

                      // RSVP Action Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          key: const Key('detail_rsvp_btn'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: currentEvent.isRsvp ? Colors.red.shade700 : theme.colorScheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () {
                            state.toggleRsvp(currentEvent.id);
                          },
                          icon: Icon(currentEvent.isRsvp ? Icons.event_busy_rounded : Icons.event_available_rounded),
                          label: Text(
                            currentEvent.isRsvp ? loc.translate('cancel_rsvp') : loc.translate('rsvp_now'),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
