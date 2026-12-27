import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mornye/services/notification_controls_prefs.dart';
import 'package:mornye/utils/nav_bar_inset.dart';
import 'package:mornye/widgets/app_sliver_header.dart';
import 'package:mornye/widgets/settings_group.dart';

/// Lets the user pick and reorder the buttons shown in the Android playback
/// notification. Changes apply immediately to any active notification.
class NotificationButtonsPage extends ConsumerWidget {
  const NotificationButtonsPage({super.key});

  static IconData _iconFor(NotificationControlId id) => switch (id) {
    NotificationControlId.favorite => Icons.star_outline_rounded,
    NotificationControlId.previous => Icons.skip_previous_rounded,
    NotificationControlId.playPause => Icons.play_arrow_rounded,
    NotificationControlId.next => Icons.skip_next_rounded,
    NotificationControlId.shuffle => Icons.shuffle_rounded,
    NotificationControlId.repeat => Icons.repeat_rounded,
    NotificationControlId.rewind => Icons.fast_rewind_rounded,
    NotificationControlId.fastForward => Icons.fast_forward_rounded,
    NotificationControlId.stop => Icons.stop_rounded,
  };

  static String _labelFor(NotificationControlId id) => switch (id) {
    NotificationControlId.favorite => 'Favorito',
    NotificationControlId.previous => 'Anterior',
    NotificationControlId.playPause => 'Reproducir / Pausar',
    NotificationControlId.next => 'Siguiente',
    NotificationControlId.shuffle => 'Aleatorio',
    NotificationControlId.repeat => 'Repetir',
    NotificationControlId.rewind => 'Retroceder',
    NotificationControlId.fastForward => 'Adelantar',
    NotificationControlId.stop => 'Detener',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(notificationControlsProvider);
    final notifier = ref.read(notificationControlsProvider.notifier);
    final inactive = [
      for (final id in NotificationControlId.values)
        if (!active.contains(id)) id,
    ];
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = context.navBarBottomInset;
    final canAddMore = active.length < NotificationControlsPrefs.maxControls;

    void move(int index, int delta) {
      final target = index + delta;
      if (target < 0 || target >= active.length) return;
      final updated = List<NotificationControlId>.of(active);
      final moved = updated.removeAt(index);
      updated.insert(target, moved);
      notifier.setControls(updated);
    }

    void toggle(NotificationControlId id, bool enable) {
      if (id == NotificationControlId.playPause) return;
      final updated = List<NotificationControlId>.of(active);
      if (enable) {
        if (updated.length >= NotificationControlsPrefs.maxControls) return;
        updated.add(id);
      } else {
        if (updated.length <= NotificationControlsPrefs.minControls) return;
        updated.remove(id);
      }
      notifier.setControls(updated);
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          AppSliverHeader.page(
            title: 'Botones de notificación',
            actions: [
              IconButton(
                tooltip: 'Restablecer',
                icon: const Icon(Icons.restart_alt_rounded),
                onPressed: notifier.reset,
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vista previa (${active.length}/${NotificationControlsPrefs.maxControls})',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final id in active)
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: id == NotificationControlId.playPause
                                      ? colorScheme.primaryContainer
                                      : colorScheme.surfaceContainerHighest,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _iconFor(id),
                                  size: 22,
                                  color: id == NotificationControlId.playPause
                                      ? colorScheme.onPrimaryContainer
                                      : colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _labelFor(id).split(' ').first,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SettingsSectionHeader(title: 'Botones activos (orden)'),
          ),
          SliverToBoxAdapter(
            child: SettingsGroup(
              children: [
                for (var i = 0; i < active.length; i++)
                  _NotificationButtonTile(
                    key: ValueKey('active-${active[i].name}'),
                    icon: _iconFor(active[i]),
                    label: _labelFor(active[i]),
                    subtitle: active[i] == NotificationControlId.playPause
                        ? 'Obligatorio en la notificación'
                        : 'Posición ${i + 1}',
                    canMoveUp: i > 0,
                    canMoveDown: i < active.length - 1,
                    canRemove:
                        active[i] != NotificationControlId.playPause &&
                        active.length > NotificationControlsPrefs.minControls,
                    onMoveUp: () => move(i, -1),
                    onMoveDown: () => move(i, 1),
                    onRemove: () => toggle(active[i], false),
                    showDivider: i < active.length - 1,
                  ),
              ],
            ),
          ),
          if (inactive.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: SettingsSectionHeader(title: 'Botones disponibles'),
            ),
            SliverToBoxAdapter(
              child: SettingsGroup(
                children: [
                  for (var i = 0; i < inactive.length; i++)
                    SettingsItem(
                      icon: _iconFor(inactive[i]),
                      title: _labelFor(inactive[i]),
                      subtitle: canAddMore
                          ? 'Toca para agregar a la notificación'
                          : 'Quita un botón activo para agregar este (máx. 5)',
                      showChevron: false,
                      trailing: Icon(
                        Icons.add_circle_outline_rounded,
                        color: canAddMore
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.4,
                              ),
                      ),
                      onTap: canAddMore
                          ? () => toggle(inactive[i], true)
                          : null,
                      showDivider: i < inactive.length - 1,
                    ),
                ],
              ),
            ),
          ],
          SliverToBoxAdapter(child: SizedBox(height: bottomInset + 24)),
        ],
      ),
    );
  }
}

class _NotificationButtonTile extends StatelessWidget {
  const _NotificationButtonTile({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.canRemove,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
    required this.showDivider,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool canMoveUp;
  final bool canMoveDown;
  final bool canRemove;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 2,
          ),
          leading: Icon(icon, color: colorScheme.primary),
          title: Text(label),
          subtitle: Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Subir',
                icon: const Icon(Icons.arrow_upward_rounded, size: 20),
                onPressed: canMoveUp ? onMoveUp : null,
              ),
              IconButton(
                tooltip: 'Bajar',
                icon: const Icon(Icons.arrow_downward_rounded, size: 20),
                onPressed: canMoveDown ? onMoveDown : null,
              ),
              IconButton(
                tooltip: 'Quitar',
                icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
                onPressed: canRemove ? onRemove : null,
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 56,
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
      ],
    );
  }
}
