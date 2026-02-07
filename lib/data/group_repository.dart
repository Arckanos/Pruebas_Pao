import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../domain/models/group.dart';

class GroupRepository {
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<Directory> get _groupsDirectory async {
    final path = await _localPath;
    final dir = Directory('$path/groups');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<List<Group>> getAllGroups() async {
    final dir = await _groupsDirectory;
    final List<Group> groups = [];
    final List<FileSystemEntity> files = dir.listSync();

    for (var file in files) {
      if (file is File && file.path.endsWith('.json')) {
        try {
          final content = await file.readAsString();
          groups.add(Group.fromJson(jsonDecode(content)));
        } catch (e) {
          print('Error loading group from ${file.path}: $e');
        }
      }
    }
    return groups;
  }

  Future<void> saveGroup(Group group) async {
    final dir = await _groupsDirectory;
    final file = File('${dir.path}/${group.id}.json');
    await file.writeAsString(jsonEncode(group.toJson()));
  }

  Future<void> deleteGroup(String groupId) async {
    final dir = await _groupsDirectory;
    final file = File('${dir.path}/$groupId.json');
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<Group?> getGroup(String groupId) async {
    final dir = await _groupsDirectory;
    final file = File('${dir.path}/$groupId.json');
    if (await file.exists()) {
      final content = await file.readAsString();
      return Group.fromJson(jsonDecode(content));
    }
    return null;
  }
}
