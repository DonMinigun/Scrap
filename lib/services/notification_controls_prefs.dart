import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Available buttons for the Android media playback notification.
enum NotificationControlId {
  favorite,
  previous,
  playPause,
  next,
  shuffle,
  repeat,
  rewind,
  fastForward,
  stop,
}

const List<NotificationControlId> defaultNotificationControls = [
  NotificationControlId.favorite,
  NotificationControlId.previous,
  NotificationControlId.playPause,
  NotificationControlId.next,
  NotificationControlId.shuffle,
];

/// Persists and exposes the user's chosen media notification buttons.
class NotificationControlsPrefs {
  NotificationControlsPrefs._();

  static const String _prefsKey = 'scrap_notification_controls_v1';
  static const int maxControls = 5;
  static const int minControls = 2;

  static final ValueNotifier<List<NotificationControlId>> notifier =
      ValueNotifier<List<NotificationControlId>>(
        List<NotificationControlId>.unmodifiable(defaultNotificationControls),
      );

  static List<NotificationControlId> get current => notifier.value;

  static List<NotificationControlId> sanitize(
    Iterable<NotificationControlId> raw,
  ) {
    final result = <NotificationControlId>[];
    for (final item in raw) {
      if (!result.contains(item) && result.length < maxControls) {
        result.add(item);
      }
    }
    if (!result.contains(NotificationControlId.playPause)) {
      if (result.length >= maxControls) {
        result[result.length ~/ 2] = NotificationControlId.playPause;
      } else {
        result.insert(result.length ~/ 2, NotificationControlId.playPause);
      }
    }
    if (result.length < minControls) {
      return List<NotificationControlId>.unmodifiable(
        defaultNotificationControls,
      );
    }
    return List<NotificationControlId>.unmodifiable(result);
  }

  static List<NotificationControlId> load(SharedPreferences prefs) {
    final stored = prefs.getStringList(_prefsKey);
    if (stored == null || stored.isEmpty) {
      return current;
    }
    final parsed = <NotificationControlId>[];
    for (final name in stored) {
      for (final value in NotificationControlId.values) {
        if (value.name == name) {
          parsed.add(value);
          break;
        }
      }
    }
    final clean = sanitize(parsed);
    notifier.value = clean;
    return clean;
  }

  static Future<void> save(List<NotificationControlId> controls) async {
    final clean = sanitize(controls);
    notifier.value = clean;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      [for (final id in clean) id.name],
    );
  }

  static Future<void> reset() => save(defaultNotificationControls);
}

class NotificationControlsNotifier extends Notifier<List<NotificationControlId>> {
  @override
  List<NotificationControlId> build() {
    void listener() {
      state = NotificationControlsPrefs.current;
    }

    NotificationControlsPrefs.notifier.addListener(listener);
    ref.onDispose(
      () => NotificationControlsPrefs.notifier.removeListener(listener),
    );
    return NotificationControlsPrefs.current;
  }

  Future<void> setControls(List<NotificationControlId> controls) async {
    await NotificationControlsPrefs.save(controls);
  }

  Future<void> reset() async {
    await NotificationControlsPrefs.reset();
  }
}

final notificationControlsProvider =
    NotifierProvider<NotificationControlsNotifier, List<NotificationControlId>>(
      NotificationControlsNotifier.new,
    );
