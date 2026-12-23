import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/store.dart';
import '../report/export.dart';
import '../ui/profile_page.dart';
import '../ui/record_editor.dart';
import '../ui/widgets.dart';

/// The room map: what each room holds and what it is worth, as bars, because
/// the value of a home is not spread evenly through it.
class SignaturePage extends StatelessWidget {
  const SignaturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    final roomField = c.spec.record.groupField;
    final rooms = <String, List<Map<String, dynamic>>>{};
    for (final r in c.records) {
      final raw = '${r[roomField] ?? ''}'.trim();
      var label = raw;
      if (raw.isNotEmpty) {
        final field = c.spec.field(roomField);
        if (field != null && field.isChoice) {
          for (final option in field.options) {
            if (option.id == raw) label = option.label(arabic);
          }
        }
      } else {
        label = s.t('none');
      }
      rooms.putIfAbsent(label, () => []).add(r);
    }
    final entries = rooms.entries.toList()
      ..sort((a, b) {
        final va = a.value.fold<num>(0, (sum, r) => sum + c.amountOf(r));
        final vb = b.value.fold<num>(0, (sum, r) => sum + c.amountOf(r));
        return vb.compareTo(va);
      });
    final total = c.totalAll();
    final biggest = entries.isEmpty
        ? 0
        : entries.first.value.fold<num>(0, (sum, r) => sum + c.amountOf(r));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RecordEditorPage()),
        ),
        icon: const Icon(Icons.add),
        label: Text(s.t('addRecord')),
      ),
      // The add button floats in the last strip of the screen, so the list
      // stops above it: no card can run under the button.
      body: Padding(
        padding: const EdgeInsets.only(bottom: 92),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          PageHeader(
            kicker: s.t('kickerShort'),
            title: s.t('roomMap'),
            trailing: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ClaimPage()),
              ),
              icon: const Icon(Icons.assignment_outlined, size: 18),
              label: Text(s.t('buildClaim')),
            ),
          ),
          const SizedBox(height: 6),
          Text(s.t('roomMapBody'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 18),
          if (c.spec.profile != null) ...[
            SectionCard(
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.home_work_outlined, color: p.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.t('childCardTitle'),
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(s.t('childCardBody'),
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: p.inkSoft),
                  ],
                ),
              ),
            ),
          ],
          SectionCard(
            child: Row(
              children: [
                Expanded(
                  child: Figure(
                    value: formatAmount(total, c.currency),
                    label: s.t('insuredValue'),
                    size: 26,
                  ),
                ),
                Expanded(
                  child: Figure(
                    value: '${c.records.length}',
                    label: s.tn('itemsCount', c.records.length),
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            SectionCard(
              child: EmptyState(
                title: s.t('homeEmptyTitle'),
                body: s.t('homeEmptyBody'),
                icon: Icons.inventory_2_outlined,
              ),
            )
          else
            for (final entry in entries) ...[
              SectionCard(
                child: InkWell(
                  onTap: () => _openRoom(context, c, entry.key, entry.value),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(entry.key,
                                style: theme.textTheme.titleMedium),
                          ),
                          Text(
                            formatAmount(
                              entry.value.fold<num>(
                                  0, (sum, r) => sum + c.amountOf(r)),
                              c.currency,
                            ),
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final value = entry.value.fold<num>(
                              0, (sum, r) => sum + c.amountOf(r));
                          final ratio = biggest == 0 ? 0.0 : value / biggest;
                          return Stack(
                            children: [
                              Container(
                                height: 10,
                                decoration: BoxDecoration(
                                  color: p.cardDeep,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              Container(
                                height: 10,
                                width: constraints.maxWidth * ratio,
                                decoration: BoxDecoration(
                                  color: p.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.tn('itemsCount', entry.value.length),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openRoom(
    BuildContext context,
    AppController c,
    String room,
    List<Map<String, dynamic>> items,
  ) async {
    final s = c.strings;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(room, style: Theme.of(context).textTheme.titleLarge),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final item in items)
                      ListTile(
                        title: Text('${item[c.spec.record.titleField] ?? ''}'),
                        subtitle: Text(
                          formatAmount(c.amountOf(item), c.currency),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RecordEditorPage(record: item),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(s.t('close')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


/// The claim builder: tick what was lost, see what the policy would pay after
/// the excess, and get a list an assessor can work from. This is the screen
/// the app exists for, and it is why the inventory was worth making.
class ClaimPage extends StatefulWidget {
  const ClaimPage({super.key});

  @override
  State<ClaimPage> createState() => _ClaimPageState();
}

class _ClaimPageState extends State<ClaimPage> {
  final Set<String> _selected = {};
  final TextEditingController _excess = TextEditingController();

  @override
  void dispose() {
    _excess.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);

    final items = c.sortedRecords;
    final selected = items.where((r) => _selected.contains('${r['id']}')).toList();

    // What the pack itself is missing, before anyone has to claim: an item
    // with no receipt, a warranty about to lapse, the rooms that hold the
    // money. These three decide how the claim goes, so they sit above it.
    final today = clock.now();
    final horizon = today.add(const Duration(days: 365));
    var noReceipt = 0;
    var expiring = 0;
    final byRoom = <String, num>{};
    for (final r in items) {
      if ('${r['receipt'] ?? ''}'.trim().isEmpty) noReceipt++;
      final warranty = parseDate(r[c.spec.record.dateField]);
      if (warranty != null &&
          warranty.isAfter(today) &&
          warranty.isBefore(horizon)) {
        expiring++;
      }
      final room = '${r[c.spec.record.groupField] ?? ''}'.trim();
      final label = room.isEmpty ? s.t('none') : room;
      byRoom[label] = (byRoom[label] ?? 0) + c.amountOf(r);
    }
    final rooms = byRoom.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    Future<void> exportPack({required bool pdf}) async {
      final rows = selected.isEmpty ? items : selected;
      final file =
          pdf ? await buildPdfReport(c, rows) : await buildCsvReport(c, rows);
      if (file == null) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.t('exportFailed'))),
        );
        return;
      }
      await shareFile(file, subject: s.t('claimTitle'));
    }
    final gross = selected.fold<num>(0, (sum, r) => sum + c.amountOf(r));
    final excess = num.tryParse(_excess.text.trim()) ?? 0;
    final payout = gross - excess < 0 ? 0 : gross - excess;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('claimTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(s.t('claimBody'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.t('packHealth'), style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: '$noReceipt',
                        label: s.t('claimNoReceipt'),
                        color: noReceipt > 0 ? p.accent : p.ink,
                        size: 20,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: '$expiring',
                        label: s.t('claimExpiring'),
                        color: expiring > 0 ? p.accent : p.ink,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 8,
                  child: CustomPaint(
                    painter: _RoomBarPainter(
                      rooms: rooms,
                      colors: [
                        p.primary,
                        p.accent,
                        p.primarySoft,
                        p.accentSoft,
                        p.cardDeep,
                      ],
                      track: p.cardDeep,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: formatAmount(
                          selected.isEmpty
                              ? items.fold<num>(0, (a, r) => a + c.amountOf(r))
                              : gross,
                          c.currency,
                        ),
                        label: selected.isEmpty
                            ? s.t('claimTotal')
                            : s.t('claimedValue'),
                        size: 22,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value:
                            '${selected.isEmpty ? items.length : selected.length}',
                        label: selected.isEmpty
                            ? s.t('claimItems')
                            : s.t('claimedItems'),
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _excess,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: s.t('policyExcess'),
                    helperText: s.t('excessHint'),
                    // The hint is a sentence: one line truncated it to "See yo…"
                    // at a large text scale.
                    helperMaxLines: 3,
                    prefixText: currencySymbols[c.currency],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  // The label keeps its own width and the value takes what is
                  // left, so "tick what was lost" wraps under itself instead of
                  // running into "Expected payout". At a large text scale or on
                  // a narrow phone that left the hint a column one or two
                  // letters wide - tic / k w / ha - so below that width the two
                  // stack instead and the hint gets the full measure.
                  child: LayoutBuilder(builder: (context, box) {
                    final scale =
                        MediaQuery.textScalerOf(context).scale(16) / 16;
                    final label = Text(s.t('expectedPayout'),
                        style: theme.textTheme.titleMedium);
                    final value = Text(
                      selected.isEmpty
                          ? s.t('payoutWaiting')
                          : formatAmount(payout, c.currency),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: selected.isEmpty ? p.inkSoft : p.primary,
                      ),
                    );
                    if (box.maxWidth < 300 || scale > 1.15) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          label,
                          const SizedBox(height: 6),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: value,
                          ),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label,
                        const SizedBox(width: 12),
                        Expanded(child: value),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => exportPack(pdf: true),
            icon: const Icon(Icons.ios_share),
            label: Text(selected.isEmpty ? s.t('claimExportAll') : s.t('claimExport')),
          ),
          const SizedBox(height: 16),
          Text(s.t('tickWhatWasLost'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final item in items)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _selected.contains('${item['id']}'),
              onChanged: (_) => setState(() {
                final id = '${item['id']}';
                if (!_selected.remove(id)) _selected.add(id);
              }),
              title: Text('${item[c.spec.record.titleField] ?? ''}'),
              subtitle: Text(formatAmount(c.amountOf(item), c.currency)),
            ),
          const SizedBox(height: 12),
          SectionCard(
            child: Text(s.t('claimHint'), style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}


/// Value by room as one bar: which rooms carry the money, before the numbers.
class _RoomBarPainter extends CustomPainter {
  _RoomBarPainter({
    required this.rooms,
    required this.colors,
    required this.track,
  });

  final List<MapEntry<String, num>> rooms;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, radius),
      Paint()..color = track,
    );
    final total = rooms.fold<num>(0, (sum, e) => sum + e.value);
    if (total <= 0) return;
    var x = 0.0;
    for (var i = 0; i < rooms.length; i++) {
      final width = size.width * (rooms[i].value / total);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, width, size.height),
          radius,
        ),
        Paint()..color = colors[i % colors.length],
      );
      x += width;
    }
  }

  @override
  bool shouldRepaint(_RoomBarPainter old) => old.rooms != rooms;
}
