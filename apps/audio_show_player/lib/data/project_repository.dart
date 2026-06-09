import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../domain/show_project.dart';

class ProjectRepository {
  Future<String?> saveProject(ShowProject project, {String? path}) async {
    final json = const JsonEncoder.withIndent('  ').convert(project.toJson());
    if (path != null) {
      await File(path).writeAsString(json);
      return path;
    }
    final result = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Show',
      fileName: '${project.name}.showaudio',
      type: FileType.custom,
      allowedExtensions: ['showaudio'],
    );
    if (result == null) return null;
    final savePath = result.endsWith('.showaudio') ? result : '$result.showaudio';
    await File(savePath).writeAsString(json);
    return savePath;
  }

  Future<ShowProject?> loadProject() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['showaudio', 'json'],
    );
    if (result == null || result.files.single.path == null) return null;
    final content = await File(result.files.single.path!).readAsString();
    final json = jsonDecode(content) as Map<String, dynamic>;
    return ShowProject.fromJson(json);
  }

  Future<ShowProject?> loadProjectFromPath(String path) async {
    if (!await File(path).exists()) return null;
    final content = await File(path).readAsString();
    final json = jsonDecode(content) as Map<String, dynamic>;
    return ShowProject.fromJson(json);
  }

  String defaultProjectName(String? path) {
    if (path == null) return 'Untitled Show';
    return p.basenameWithoutExtension(path);
  }
}
