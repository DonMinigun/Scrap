import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mornye/controllers/clickable_metadata.dart';
import 'package:mornye/l10n/l10n.dart';
import 'package:mornye/providers/local_library_provider.dart';
import 'package:mornye/providers/settings_provider.dart';
import 'package:mornye/screens/library_artist_screen.dart';
import 'package:mornye/services/shell_navigation_service.dart';
import 'package:mornye/theme/mornye_theme.dart';
import 'package:mornye/utils/nav_bar_inset.dart';
import 'package:mornye/widgets/app_search_field.dart';
import 'package:mornye/widgets/app_sliver_header.dart';
import 'package:mornye/widgets/library_search_results.dart';

/// Device-local search tab: searches songs, albums, artists, playlists and
/// lyrics stored on the device without relying on extensions.
class LocalSearchTab extends ConsumerStatefulWidget {
  const LocalSearchTab({super.key});

  @override
  ConsumerState<LocalSearchTab> createState() => _LocalSearchTabState();
}

class _LocalSearchTabState extends ConsumerState<LocalSearchTab> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    ShellNavigationService.searchRequests.addListener(_onSearchRequest);
    WidgetsBinding.instance.addPostFrameCallback((_) => _consumePendingQuery());
  }

  @override
  void dispose() {
    ShellNavigationService.searchRequests.removeListener(_onSearchRequest);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchRequest() {
    if (!mounted) return;
    _consumePendingQuery(requestFocus: true);
  }

  void _consumePendingQuery({bool requestFocus = false}) {
    final pending = ShellNavigationService.takePendingSearchQuery();
    if (pending != null && pending.isNotEmpty) {
      _controller.text = pending;
      _controller.selection = TextSelection.collapsed(offset: pending.length);
      setState(() => _query = pending);
    } else if (requestFocus) {
      _focusNode.requestFocus();
    }
  }

  void _onChanged(String value) {
    final trimmed = value.trim();
    if (trimmed != _query) {
      setState(() => _query = trimmed);
    }
  }

  void _clear() {
    _controller.clear();
    if (_query.isNotEmpty) {
      setState(() => _query = '');
    }
  }

  void _openArtist(String artist) {
    pushPage<void>(context, (_) => LibraryArtistScreen(artist: artist));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final horizontalInset = context.isMornye ? 20.0 : 16.0;
    final bottomInset = context.navBarBottomInset;
    final isScanning = ref.watch(
      localLibraryProvider.select((state) => state.isScanning),
    );
    final sortMode = ref.watch(
      settingsProvider.select((s) => s.historySortMode),
    );
    final includeLocal = ref.watch(
      settingsProvider.select((s) => s.localLibraryEnabled),
    );

    return Scaffold(
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          AppSliverHeader.tabRoot(title: l10n.mornyeSearch),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalInset,
              8,
              horizontalInset,
              12,
            ),
            sliver: SliverToBoxAdapter(
              child: AppSearchField(
                controller: _controller,
                focusNode: _focusNode,
                hintText: l10n.librarySearchHint,
                clearTooltip: l10n.dialogClear,
                onChanged: _onChanged,
                onClear: _clear,
              ),
            ),
          ),
          if (_query.isNotEmpty)
            LibrarySearchResults(
              query: _query,
              songList: (
                filterMode: 'all',
                sortMode: sortMode,
                source: null,
                quality: null,
                format: null,
                metadata: null,
                includeLocal: includeLocal,
              ),
              onOpenArtist: _openArtist,
            )
          else
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(32, 24, 32, bottomInset + 48),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.manage_search_rounded,
                        size: 56,
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.7,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.librarySearchHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isScanning
                            ? 'Escaneando la música del dispositivo…'
                            : 'Busca canciones, álbumes, artistas o playlists en tu dispositivo',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: bottomInset + 24)),
        ],
      ),
    );
  }
}
