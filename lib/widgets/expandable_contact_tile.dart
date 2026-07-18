import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/contact.dart';
import '../services/launcher_service.dart';
import 'app_avatar.dart';
import 'highlighted_text.dart';

/// A contact row that expands in place to preview department/division and
/// quick call/email actions, without leaving the list. Tapping "View full
/// profile" still opens [onOpenDetail] for editing/deleting.
class ExpandableContactTile extends StatefulWidget {
  final Contact contact;
  final VoidCallback onOpenDetail;

  /// When non-empty, matching substrings in the name/department/division
  /// are visually highlighted (used by the search screen).
  final String searchQuery;

  const ExpandableContactTile({
    super.key,
    required this.contact,
    required this.onOpenDetail,
    this.searchQuery = '',
  });

  @override
  State<ExpandableContactTile> createState() => _ExpandableContactTileState();
}

class _ExpandableContactTileState extends State<ExpandableContactTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final contact = widget.contact;
    final query = widget.searchQuery;
    final subtitleParts = [contact.department, contact.division].where((e) => e.trim().isNotEmpty).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  AppAvatar(imageUrl: contact.imageUrl, initials: contact.initials, radius: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HighlightedText(
                          text: contact.name,
                          query: query,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitleParts.isNotEmpty)
                          HighlightedText(
                            text: subtitleParts.join(' • '),
                            query: query,
                            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: _ExpandedDetails(contact: contact, onOpenDetail: widget.onOpenDetail),
          ),
        ],
      ),
    );
  }
}

class _ExpandedDetails extends StatelessWidget {
  final Contact contact;
  final VoidCallback onOpenDetail;
  const _ExpandedDetails({required this.contact, required this.onOpenDetail});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasQuickInfo = contact.mobileNumbers.isNotEmpty ||
        contact.localNumbers.isNotEmpty ||
        contact.emails.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          if (hasQuickInfo) ...[
            Text(
              context.tr('quickActions'),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // Mobile numbers are callable.
                for (final n in contact.mobileNumbers)
                  _QuickChip(
                    icon: Icons.call_rounded,
                    label: n,
                    onTap: () => LauncherService.call(context, n),
                  ),
                // Local/office numbers are shown for reference only -- not
                // dialable from this app (they're typically internal
                // extensions the device's dialer can't reach directly).
                for (final n in contact.localNumbers)
                  _QuickChip(
                    icon: Icons.dialpad_rounded,
                    label: n,
                    onTap: null,
                    tooltip: context.tr('localNumberNotCallable'),
                  ),
                for (final e in contact.emails)
                  _QuickChip(
                    icon: Icons.mail_outline_rounded,
                    label: e,
                    onTap: () => LauncherService.email(context, e),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onOpenDetail,
              icon: const Icon(Icons.person_outline_rounded, size: 18),
              label: Text(context.tr('viewFullProfile')),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(40)),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? tooltip;
  const _QuickChip({required this.icon, required this.label, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isActionable = onTap != null;

    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: isActionable ? 0.6 : 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: isActionable ? scheme.primary : scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, color: isActionable ? null : scheme.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    if (!isActionable) {
      return tooltip != null ? Tooltip(message: tooltip, child: chip) : chip;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: chip,
    );
  }
}
