import 'package:audio_service/audio_service.dart';
import 'package:mornye/services/media_kind.dart';
import 'package:mornye/services/notification_controls_prefs.dart';

/// Presentation only; every transport action still uses the audio handler.
class PlaybackNotification {
  static const favoriteAction = 'mornye.favorite';
  static const shuffleAction = 'mornye.shuffle';
  static const repeatAction = 'mornye.repeat';
  static const rewindAction = 'mornye.rewind';
  static const fastForwardAction = 'mornye.fast_forward';

  final bool mornye;
  final String? mediaId;
  final String? source;
  final bool loved;
  final String favoriteLabel;
  final String unfavoriteLabel;
  final String shuffleOnLabel;
  final String shuffleOffLabel;
  final List<NotificationControlId> songControls;

  const PlaybackNotification({
    this.mornye = false,
    this.mediaId,
    this.source,
    this.loved = false,
    this.favoriteLabel = 'Favorite',
    this.unfavoriteLabel = 'Remove from favorites',
    this.shuffleOnLabel = 'Shuffle on',
    this.shuffleOffLabel = 'Shuffle off',
    this.songControls = defaultNotificationControls,
  });

  String get favoriteActionLabel => loved ? unfavoriteLabel : favoriteLabel;

  /// Whether [item] is the song this presentation knows to be loved.
  bool isLoved(MediaItem? item) =>
      loved && item?.id == mediaId && item?.extras?['source'] == source;

  PlaybackNotification withFavorite(MediaItem item, bool loved) =>
      PlaybackNotification(
        mornye: mornye,
        mediaId: item.id,
        source: item.extras?['source']?.toString(),
        loved: loved,
        favoriteLabel: favoriteLabel,
        unfavoriteLabel: unfavoriteLabel,
        shuffleOnLabel: shuffleOnLabel,
        shuffleOffLabel: shuffleOffLabel,
        songControls: songControls,
      );

  /// The controls the compact notification shows, as indices into
  /// [controls] for the same [item].
  List<int> compactIndices(MediaItem? item) {
    if (!mediaKindOf(item).isSong) return const [0, 1, 2];
    final active = songControls.isEmpty
        ? defaultNotificationControls
        : songControls;
    if (active.length <= 3) {
      return List<int>.generate(active.length, (i) => i);
    }
    final playIdx = active.indexOf(NotificationControlId.playPause);
    if (playIdx <= 0) return const [0, 1, 2];
    if (playIdx == active.length - 1) {
      return [active.length - 3, active.length - 2, active.length - 1];
    }
    return [playIdx - 1, playIdx, playIdx + 1];
  }

  /// Builds the ordered media notification controls for [item].
  List<MediaControl> controls({
    required bool playing,
    required MediaItem? item,
    bool shuffle = false,
    AudioServiceRepeatMode repeatMode = AudioServiceRepeatMode.none,
  }) {
    final starred = isLoved(item);
    final kind = mediaKindOf(item);
    if (!kind.isSong) {
      return [
        if (kind.isSpoken) MediaControl.rewind else _previous,
        _playPause(playing),
        if (kind.isSpoken) MediaControl.fastForward,
        _next,
      ];
    }
    final active = songControls.isEmpty
        ? defaultNotificationControls
        : songControls;
    return [
      for (final id in active)
        _buildSongControl(
          id,
          playing: playing,
          starred: starred,
          shuffle: shuffle,
          repeatMode: repeatMode,
        ),
    ];
  }

  MediaControl _buildSongControl(
    NotificationControlId id, {
    required bool playing,
    required bool starred,
    required bool shuffle,
    required AudioServiceRepeatMode repeatMode,
  }) => switch (id) {
    NotificationControlId.favorite => MediaControl.custom(
      name: favoriteAction,
      androidIcon: starred
          ? 'drawable/ic_notification_star_filled'
          : 'drawable/ic_notification_star',
      label: starred ? unfavoriteLabel : favoriteLabel,
    ),
    NotificationControlId.previous => _previous,
    NotificationControlId.playPause => _playPause(playing),
    NotificationControlId.next => _next,
    NotificationControlId.shuffle => MediaControl.custom(
      name: shuffleAction,
      androidIcon: shuffle
          ? 'drawable/ic_notification_shuffle_on'
          : 'drawable/ic_notification_shuffle',
      label: shuffle ? shuffleOnLabel : shuffleOffLabel,
    ),
    NotificationControlId.repeat => MediaControl.custom(
      name: repeatAction,
      androidIcon: switch (repeatMode) {
        AudioServiceRepeatMode.one => 'drawable/ic_widget_repeat_one',
        AudioServiceRepeatMode.all ||
        AudioServiceRepeatMode.group => 'drawable/ic_widget_repeat',
        AudioServiceRepeatMode.none => 'drawable/ic_notification_repeat_off',
      },
      label: switch (repeatMode) {
        AudioServiceRepeatMode.one => 'Repeat one',
        AudioServiceRepeatMode.all ||
        AudioServiceRepeatMode.group => 'Repeat all',
        AudioServiceRepeatMode.none => 'Repeat off',
      },
    ),
    NotificationControlId.rewind => MediaControl.custom(
      name: rewindAction,
      androidIcon: 'drawable/ic_notification_rewind',
      label: 'Rewind',
    ),
    NotificationControlId.fastForward => MediaControl.custom(
      name: fastForwardAction,
      androidIcon: 'drawable/ic_notification_fast_forward',
      label: 'Fast forward',
    ),
    NotificationControlId.stop => MediaControl.stop.copyWith(
      androidIcon: 'drawable/ic_notification_stop',
    ),
  };

  MediaControl get _previous => mornye
      ? MediaControl.skipToPrevious.copyWith(
          androidIcon: 'drawable/ic_widget_previous',
        )
      : MediaControl.skipToPrevious;

  MediaControl get _next => mornye
      ? MediaControl.skipToNext.copyWith(androidIcon: 'drawable/ic_widget_next')
      : MediaControl.skipToNext;

  MediaControl _playPause(bool playing) {
    final control = playing ? MediaControl.pause : MediaControl.play;
    if (!mornye) return control;
    return control.copyWith(
      androidIcon: playing
          ? 'drawable/ic_widget_pause'
          : 'drawable/ic_widget_play',
    );
  }
}
