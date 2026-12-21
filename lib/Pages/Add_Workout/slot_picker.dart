import 'package:exercise_app/Pages/Routines/routines_draft_notifier.dart';
import 'package:exercise_app/Providers/providers.dart';
import 'package:exercise_app/utils.dart'; // getDisplayName
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// "3 x 8-10", or an empty string when nothing is planned.
String targetLabel(({String sets, String reps}) target) {
  if (target.sets.isEmpty && target.reps.isEmpty) return '';
  String show(String value) => value.isEmpty ? '–' : value;
  return '${show(target.sets)} x ${show(target.reps)}';
}

class PendingSlotCard extends StatelessWidget {
  const PendingSlotCard({
    super.key,
    required this.slot,
    required this.exercises,
    required this.onPick,
    required this.onSkip,
  });

  final RoutineSlot slot;

  final Map exercises;
  final ValueChanged<String> onPick;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final title = slot.title.trim();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Material(
        color: colors.surfaceContainerLow,
        clipBehavior: Clip.antiAlias, // keeps ripples inside the corners
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title.isEmpty ? 'Choose an exercise' : title,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton(onPressed: onSkip, child: const Text('Skip')),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: colors.outlineVariant.withAlpha(200),
              indent: 14,
              endIndent: 14,
            ),
            for (final option in slot.options)
              SlotOptionTile(
                exercise: option.exercise,
                name: getDisplayName(exercises, option.exercise),
                option: option,
                target: slot.targetFor(option),
                onTap: () => onPick(option.exercise),
              ),
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 2, 14, 10),
              child: Text(
                'Tap the one you want to use.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SlotOptionTile extends StatelessWidget {
  const SlotOptionTile({
    super.key,
    required this.exercise,
    required this.name,
    required this.option,
    required this.target,
    required this.onTap,
    this.selected = false,
  });

  final String exercise;
  final String name;
  final RoutineOption option;
  final ({String sets, String reps}) target;
  final VoidCallback onTap;

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final inherited = TextStyle(color: colors.onSurfaceVariant, fontSize: 15);
    final custom = TextStyle(
      color: colors.primary,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );
    String show(String value) => value.isEmpty ? '–' : value;
    final hasTarget = target.sets.isNotEmpty || target.reps.isNotEmpty;

    return Material(
      color: selected ? Colors.grey.withAlpha(50) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/Exercises/$exercise.png',
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(Icons.fitness_center, size: 20, color: colors.onSurfaceVariant),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16),
                    ),
                    if (option.note.isNotEmpty)
                      Text(
                        option.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (hasTarget)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: show(target.sets),
                        style: option.sets != null ? custom : inherited,
                      ),
                      TextSpan(text: ' x ', style: inherited),
                      TextSpan(
                        text: show(target.reps),
                        style: option.reps != null ? custom : inherited,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<String?> showExerciseSwitcher(
  BuildContext context, {
  required String current,
  required Map exercises,
  RoutineSlot? slot,
  Map? groupMembers,
}) {
  final routine = (slot != null && slot.options.length > 1) ? slot : null;
  final group = (groupMembers != null && groupMembers.length > 1) ? groupMembers : null;
  if (routine == null && group == null) return Future.value(null);

  return showModalBottomSheet<String>(
    context: context,
    builder: (sheetContext) => _ExerciseSwitcherSheet(
      current: current,
      exercises: exercises,
      slot: routine,
      groupMembers: group,
    ),
  );
}

enum _SwitchSource { routine, group }
enum SortType { 
  alphabetical('alphabetical'), 
  frequency('frequency');

  const SortType(this.storageKey);
  final String storageKey;
}

class _ExerciseSwitcherSheet extends ConsumerStatefulWidget {
  const _ExerciseSwitcherSheet({
    required this.current,
    required this.exercises,
    this.slot,
    this.groupMembers,
  });

  final String current;
  final Map exercises;
  final RoutineSlot? slot;
  final Map? groupMembers;

  @override
  ConsumerState<_ExerciseSwitcherSheet> createState() => _ExerciseSwitcherSheetState();
}

class _ExerciseSwitcherSheetState extends ConsumerState<_ExerciseSwitcherSheet> {
  late _SwitchSource _source = widget.slot != null ? _SwitchSource.routine : _SwitchSource.group;

  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(String label) => label.toLowerCase().contains(_query.toLowerCase().trim());

  /// exercise id -> number of days it appears in the history.
  Map<String, int> _usageCounts(Map? history) {
    final counts = <String, int>{};
    if (history == null) return counts;
    for (final day in history.values) {
      final sets = day is Map ? day['sets'] : null;
      if (sets is! Map) continue;
      for (final id in sets.keys) {
        final key = id.toString();
        counts[key] = (counts[key] ?? 0) + 1;
      }
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final slot = widget.slot;
    final group = widget.groupMembers;
    final hasBoth = slot != null && group != null;
    final sortType = ref.watch(settingsProvider.select((data)=>data.value?['groupPopupSort'])) ?? SortType.alphabetical;

    // null while loading; _usageCounts handles that.
    final history = ref.watch(workoutDataProvider).value;

    // Keep the id and label next to each tile so we can sort on them.
    final entries = <({String id, String label, Widget tile})>[];

    if (_source == _SwitchSource.routine && slot != null) {
      for (final option in slot.options) {
        final name = getDisplayName(widget.exercises, option.exercise);
        final label = name.toString();
        if (!_matches(label)) continue;
        entries.add((
          id: option.exercise,
          label: label,
          tile: SlotOptionTile(
            exercise: option.exercise,
            name: name,
            option: option,
            target: slot.targetFor(option),
            selected: option.exercise == widget.current,
            onTap: () => Navigator.pop(context, option.exercise),
          ),
        ));
      }
    } else if (group != null) {
      for (final member in group.entries) {
        final label = member.key.toString();
        if (!_matches(label)) continue;
        entries.add((
          id: member.value.toString(),
          label: label,
          tile: _GroupMemberTile(
            exercise: member.value.toString(),
            label: label,
            selected: member.value == widget.current,
            onTap: () => Navigator.pop(context, member.value.toString()),
          ),
        ));
      }
    }

    int byName(
      ({String id, String label, Widget tile}) a,
      ({String id, String label, Widget tile}) b,
    ) => a.label.toLowerCase().compareTo(b.label.toLowerCase());

    switch (sortType) {
      case SortType.alphabetical:
        entries.sort(byName);
      case SortType.frequency:
        final counts = _usageCounts(history);
        entries.sort((a, b) {
          final diff = (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0);
          return diff != 0 ? diff : byName(a, b); // ties fall back to A-Z
        });
    }

    final tiles = entries.map((e) => e.tile).toList();

    return Padding(
      // keeps the sheet above the keyboard
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              const SizedBox(height: 16),
              if (hasBoth)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: SegmentedButton<_SwitchSource>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(visualDensity: VisualDensity.compact),
                    segments: const [
                      ButtonSegment(
                        value: _SwitchSource.routine,
                        label: Text('Routine options'),
                      ),
                      ButtonSegment(
                        value: _SwitchSource.group,
                        label: Text('Same group'),
                      ),
                    ],
                    selected: {_source},
                    onSelectionChanged: (selection) =>
                        setState(() => _source = selection.first),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'Search exercises',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                          filled: true,
                          fillColor: theme.colorScheme.surfaceContainerHighest
                              .withAlpha(120),
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // todo figure out why PopupMenu swiped to the next page on click. 
                    // MenuAnchor is subsituting for now
                    MenuAnchor( 
                      alignmentOffset: Offset(-50, -50),
                      menuChildren: [
                        MenuItemButton(
                          onPressed: () => ref.read(settingsProvider.notifier).setGroupPopupFilter(SortType.alphabetical),
                          child: const Text('Alphabetical'),
                        ),
                        MenuItemButton(
                          onPressed: () => ref.read(settingsProvider.notifier).setGroupPopupFilter(SortType.frequency),
                          child: const Text('Most used'),
                        ),
                      ],
                      builder: (context, controller, _) => IconButton(
                        icon: const Icon(Icons.filter_list),
                        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: tiles.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off_rounded,
                              size: 48, color: theme.hintColor),
                          const SizedBox(height: 8),
                          Text('No exercises found',
                              style: TextStyle(color: theme.hintColor)),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      children: tiles,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupMemberTile extends StatelessWidget {
  const _GroupMemberTile({
    required this.exercise,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String exercise;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: selected ? Colors.grey.withAlpha(50) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Image.asset(
                  'assets/Exercises/$exercise.png',
                  height: 50,
                  width: 50,
                  errorBuilder: (context, error, stackTrace) => SizedBox(
                    height: 50,
                    width: 50,
                    child: Icon(Icons.fitness_center, size: 22, color: colors.onSurfaceVariant),
                  ),
                ),
              ),
              Expanded(child: Text(label)),
            ],
          ),
        ),
      ),
    );
  }
}