import 'package:access_track/app_localizations.dart';
import 'package:access_track/core/api/access_track_api.dart';
import 'package:access_track/core/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

// ═══════════════════════════════════════════════════════
//  MODEL
// ═══════════════════════════════════════════════════════
enum NCategory { task, system, alert, update }

class NItem {
  final String id, titleAr, titleEn, bodyAr, bodyEn;
  final NCategory cat;
  final DateTime time;
  bool read;
  final String? code, actionAr, actionEn;

  NItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.cat,
    required this.time,
    this.read = false,
    this.code,
    this.actionAr,
    this.actionEn,
  });

  String title(bool ar) => ar ? titleAr : titleEn;
  String body(bool ar) => ar ? bodyAr : bodyEn;
  String? action(bool ar) => ar ? actionAr : actionEn;
}

// ═══════════════════════════════════════════════════════
//  SCREEN
// ═══════════════════════════════════════════════════════
NCategory _categoryFromApi(String? type) {
  switch (type) {
    case 'TASK_ASSIGNMENT':
    case 'TASK':
      return NCategory.task;
    case 'ALERT':
    case 'URGENT':
      return NCategory.alert;
    case 'UPDATE':
      return NCategory.update;
    default:
      return NCategory.system;
  }
}

class NotificationsScreen extends StatefulWidget {
  final AccessTrackApi api;

  const NotificationsScreen({super.key, required this.api});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'all';
  List<NItem> _items = [];
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final raw = await widget.api.fetchMyNotifications();
      final list = <NItem>[];
      for (final e in raw) {
        if (e is! Map) continue;
        final m = Map<String, dynamic>.from(e);
        final id = '${m['id'] ?? ''}';
        final createdAt = m['createdAt'] as String?;
        final t = createdAt != null ? DateTime.tryParse(createdAt) ?? DateTime.now() : DateTime.now();
        list.add(
          NItem(
            id: id,
            titleAr: m['title'] as String? ?? '',
            titleEn: m['title'] as String? ?? '',
            bodyAr: m['body'] as String? ?? '',
            bodyEn: m['body'] as String? ?? '',
            cat: _categoryFromApi(m['type'] as String?),
            time: t,
            read: m['isRead'] == true,
            code: m['referenceId'] != null ? '${m['referenceId']}' : null,
          ),
        );
      }
      if (mounted) {
        setState(() {
          _items = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadError = e.toString();
          _loading = false;
          _items = [];
        });
      }
    }
  }

  List<NItem> get _filtered {
    if (_filter == 'all') return _items;
    final map = {
      'task': NCategory.task,
      'system': NCategory.system,
      'alert': NCategory.alert
    };
    return _items.where((n) => n.cat == map[_filter]).toList();
  }

  int get _unread => _items.where((n) => !n.read).length;

  void _markAllRead() => setState(() {
    for (final n in _items) n.read = true;
  });
  void _markRead(String id) =>
      setState(() => _items.firstWhere((n) => n.id == id).read = true);
  void _remove(String id) =>
      setState(() => _items.removeWhere((n) => n.id == id));

  Map<String, List<NItem>> _grouped(AppLocalizations l) {
    final now = DateTime.now();
    final m = <String, List<NItem>>{};
    for (final n in _filtered) {
      final diff = now.difference(n.time).inDays;
      String key;
      if (diff == 0)
        key = 'اليوم';
      else if (diff == 1)
        key = 'أمس';
      else
        key = l.isAr ? 'منذ $diff أيام' : '$diff days ago';
      m.putIfAbsent(key, () => []).add(n);
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.surfaceGrey,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text('الإشعارات', style: AppText.h4.copyWith(color: Colors.white)),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return Scaffold(
        backgroundColor: AppColors.surfaceGrey,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('الإشعارات', style: AppText.h4.copyWith(color: Colors.white)),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                TextButton(onPressed: _load, child: const Text('إعادة المحاولة')),
              ],
            ),
          ),
        ),
      );
    }
    final grouped = _grouped(l);

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: CustomScrollView(
        slivers: [
          // ── AppBar ───────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.primary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                Text('الإشعارات',
                    style: AppText.h4.copyWith(color: Colors.white)),
                if (_unread > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(12)),
                    child: Text('$_unread',
                        style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                ],
              ],
            ),
            actions: [
              if (_unread > 0)
                TextButton(
                  onPressed: _markAllRead,
                  child: const Text('تعيين الكل كمقروء',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600)),
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: Container(
                color: AppColors.primary,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: _FilterRow(
                    current: _filter,
                    onSelect: (f) => setState(() => _filter = f),
                    l: l),
              ),
            ),
          ),

          // ── Empty ─────────────────────────────────────
          if (_filtered.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.notifications_none_rounded,
                          size: 64, color: AppColors.textHint),
                      const SizedBox(height: 12),
                      Text('لا توجد إشعارات',
                          style: AppText.body
                              .copyWith(color: AppColors.textSecondary)),
                    ]),
              ),
            ),

          // ── Groups ───────────────────────────────────
          ...grouped.entries.map((group) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Day label
                  Row(children: [
                    Container(
                        width: 3,
                        height: 14,
                        color: AppColors.accent,
                        margin: const EdgeInsets.only(left: 8, right: 8)),
                    Text(group.key,
                        style: AppText.smallBold
                            .copyWith(color: AppColors.textSecondary)),
                  ]),
                  const SizedBox(height: 10),
                  ...group.value.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _NCard(
                      item: e.value,
                      l: l,
                      onTap: () => _markRead(e.value.id),
                      onDelete: () => _remove(e.value.id),
                    )
                        .animate(
                            delay: Duration(milliseconds: e.key * 50))
                        .fadeIn(duration: 300.ms)
                        .slideX(begin: l.isAr ? 0.04 : -0.04),
                  )),
                ],
              ),
            ),
          )),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

// ── Filter Row ───────────────────────────────────────────
class _FilterRow extends StatelessWidget {
  final String current;
  final Function(String) onSelect;
  final AppLocalizations l;

  const _FilterRow(
      {required this.current,
      required this.onSelect,
      required this.l});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('all', 'الكل', null),
      ('task', 'مهام', Icons.assignment_rounded),
      ('alert', 'تنبيهات', Icons.warning_amber_rounded),
      ('system', 'النظام', Icons.settings_rounded),
    ];
    return Row(
      children: items.map((f) {
        final sel = current == f.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(f.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: sel
                    ? AppColors.accent
                    : Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (f.$3 != null)
                  Icon(f.$3!,
                      size: 14,
                      color: sel ? AppColors.primary : Colors.white60),
                if (f.$3 != null) const SizedBox(height: 2),
                Text(f.$2,
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                        color: sel ? AppColors.primary : Colors.white70)),
              ]),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Notification Card ────────────────────────────────────
class _NCard extends StatelessWidget {
  final NItem item;
  final AppLocalizations l;
  final VoidCallback onTap, onDelete;

  const _NCard({
    required this.item,
    required this.l,
    required this.onTap,
    required this.onDelete,
  });

  Color get _cc {
    switch (item.cat) {
      case NCategory.task:
        return AppColors.info;
      case NCategory.system:
        return AppColors.success;
      case NCategory.alert:
        return AppColors.error;
      case NCategory.update:
        return AppColors.accent;
    }
  }

  IconData get _ci {
    switch (item.cat) {
      case NCategory.task:
        return Icons.assignment_rounded;
      case NCategory.system:
        return Icons.settings_rounded;
      case NCategory.alert:
        return Icons.warning_amber_rounded;
      case NCategory.update:
        return Icons.system_update_rounded;
    }
  }

  String get _tLabel {
    final diff = DateTime.now().difference(item.time);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دق';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return 'منذ ${diff.inDays} أيام';
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
            color: AppColors.error, borderRadius: BorderRadius.circular(16)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.delete_rounded, color: Colors.white),
          const SizedBox(height: 4),
          const Text('حذف',
              style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  color: Colors.white)),
        ]),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: item.read
                ? AppColors.surfaceCard
                : _cc.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: item.read
                    ? AppColors.border
                    : _cc.withOpacity(0.25)),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                item.read ? 14 : 10, 12, 14, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left accent bar (unread only)
                if (!item.read)
                  Container(
                    width: 4,
                    height: 90,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: _cc,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header: Icon + Title + Time
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: _cc.withOpacity(0.12),
                              borderRadius:
                                  BorderRadius.circular(11),
                            ),
                            child: Icon(_ci,
                                color: _cc, size: 19),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title(l.isAr),
                                        style: AppText.bodyMed
                                            .copyWith(
                                          fontWeight: item.read
                                              ? FontWeight.w500
                                              : FontWeight.w700,
                                        ),
                                        maxLines: 1,
                                        overflow:
                                            TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (!item.read)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: _cc,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _tLabel,
                                  style: AppText.caption
                                      .copyWith(
                                    color:
                                        AppColors.textHint,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Body text
                      Text(
                        item.body(l.isAr),
                        style: AppText.small.copyWith(
                          height: 1.4,
                          color: item.read
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Footer: code + action
                      if (item.code != null ||
                          item.action(l.isAr) != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            if (item.code != null)
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceGrey,
                                  borderRadius:
                                      BorderRadius.circular(8),
                                  border: Border.all(
                                      color: AppColors.border),
                                ),
                                child: Text(
                                  item.code!,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    fontWeight:
                                        FontWeight.w600,
                                    color:
                                        AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            const Spacer(),
                            if (item.action(l.isAr) != null)
                              GestureDetector(
                                onTap: onTap,
                                child: Container(
                                  padding: const EdgeInsets
                                      .symmetric(
                                      horizontal: 12,
                                      vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _cc,
                                    borderRadius:
                                        BorderRadius.circular(
                                            8),
                                  ),
                                  child: Text(
                                    item.action(l.isAr)!,
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 12,
                                      fontWeight:
                                          FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}