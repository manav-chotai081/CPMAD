import 'package:flutter/material.dart';
import '../models/event.dart';
import '../utils/date_and_search_helpers.dart';

class EventGridTile extends StatelessWidget {
  final Event event;
  final VoidCallback onToggleRsvp;
  final VoidCallback? onTap;

  const EventGridTile({
    super.key,
    required this.event,
    required this.onToggleRsvp,
    this.onTap,
  });

  Color _getColor(String cat) {
    switch (cat.toLowerCase()) {
      case 'tech':
        return Colors.indigo;
      case 'sports':
        return Colors.deepOrange;
      case 'cultural':
        return Colors.purple;
      default:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final catColor = _getColor(event.category);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: catColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      event.category,
                      style: TextStyle(color: catColor, fontWeight: FontWeight.bold, fontSize: 10),
                    ),
                  ),
                  if (event.isRsvp)
                    const Icon(Icons.check_circle_rounded, color: Colors.green, size: 16),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.location_on_rounded, size: 12, color: theme.colorScheme.primary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      event.location,
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 28,
                child: OutlinedButton(
                  onPressed: onToggleRsvp,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    side: BorderSide(color: event.isRsvp ? Colors.grey : theme.colorScheme.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    event.isRsvp ? 'Cancel' : 'RSVP',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: event.isRsvp ? Colors.grey : theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

