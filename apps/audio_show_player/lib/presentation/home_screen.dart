import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/providers.dart';
import '../domain/app_mode.dart';
import 'edit_mode/edit_view.dart';
import 'playlist/playlist_panel.dart';
import 'show_mode/show_view.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _importFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'aiff', 'aif', 'm4a', 'flac', 'ogg', 'aac'],
    );
    if (result == null) return;
    final paths = result.paths.whereType<String>().toList();
    await ref.read(showControllerProvider.notifier).importPaths(paths);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(showControllerProvider);
    final controller = ref.read(showControllerProvider.notifier);
    final isMobile = defaultTargetPlatform == TargetPlatform.iOS ||
        (MediaQuery.sizeOf(context).width < 700 &&
            defaultTargetPlatform == TargetPlatform.android);

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: controller.handleKey,
      child: Scaffold(
        appBar: AppBar(
          title: Text(state.project.name),
          actions: [
            TextButton.icon(
              onPressed: _importFiles,
              icon: const Icon(Icons.file_upload_outlined),
              label: Text(isMobile ? '' : 'Import'),
            ),
            IconButton(
              onPressed: controller.saveProject,
              icon: const Icon(Icons.save_outlined),
              tooltip: 'Save',
            ),
            IconButton(
              onPressed: controller.loadProject,
              icon: const Icon(Icons.folder_open_outlined),
              tooltip: 'Load',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SegmentedButton<AppMode>(
                segments: AppMode.values
                    .map((m) => ButtonSegment(
                          value: m,
                          label: Text(m.label),
                        ))
                    .toList(),
                selected: {state.appMode},
                onSelectionChanged: (s) => controller.setAppMode(s.first),
              ),
            ),
          ],
        ),
        body: isMobile ? _buildMobileLayout(state) : _buildDesktopLayout(state),
        bottomSheet: state.statusMessage != null
            ? Material(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(state.statusMessage!),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildDesktopLayout(dynamic state) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: const PlaylistPanel(),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 7,
          child: state.appMode == AppMode.show
              ? const ShowView()
              : const EditView(),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(dynamic state) {
    if (state.appMode == AppMode.show) {
      return Column(
        children: [
          const Expanded(child: ShowView()),
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.35,
            child: const PlaylistPanel(),
          ),
        ],
      );
    }
    return Column(
      children: [
        const Expanded(child: EditView()),
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.25,
          child: const PlaylistPanel(),
        ),
      ],
    );
  }
}
