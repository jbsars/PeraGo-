import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/app_data.dart';
import '../models/profile_settings.dart';

/// Simple local, file-based JSON persistence. Each profile is a single
/// JSON document (`profile_<id>.json`); a small index file tracks the
/// list of profiles and which one is active. This doubles as the format
/// used for full-fidelity JSON backup/restore.
class LocalStore {
  static const maxProfiles = 4;

  Future<Directory> _root() async {
    final dir = await getApplicationDocumentsDirectory();
    final peragoDir = Directory('${dir.path}/perago_data');
    if (!await peragoDir.exists()) {
      await peragoDir.create(recursive: true);
    }
    return peragoDir;
  }

  Future<Directory> _snapshotsDir(String profileId) async {
    final root = await _root();
    final dir = Directory('${root.path}/snapshots/$profileId');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _indexFile() async {
    final root = await _root();
    return File('${root.path}/profiles_index.json');
  }

  Future<File> _profileFile(String profileId) async {
    final root = await _root();
    return File('${root.path}/profile_$profileId.json');
  }

  Future<({List<Profile> profiles, String activeProfileId})>
      loadIndex() async {
    final f = await _indexFile();
    if (!await f.exists()) {
      final p = Profile(id: 'default', name: 'My Profile');
      await saveIndex([p], p.id);
      return (profiles: [p], activeProfileId: p.id);
    }
    final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
    final profiles = (j['profiles'] as List)
        .map((e) => Profile.fromJson(e))
        .toList();
    return (
      profiles: profiles,
      activeProfileId: j['activeProfileId'] as String,
    );
  }

  Future<void> saveIndex(List<Profile> profiles, String activeProfileId) async {
    final f = await _indexFile();
    await f.writeAsString(jsonEncode({
      'profiles': profiles.map((e) => e.toJson()).toList(),
      'activeProfileId': activeProfileId,
    }));
  }

  Future<AppData> loadProfileData(String profileId) async {
    final f = await _profileFile(profileId);
    if (!await f.exists()) return AppData();
    try {
      final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      return AppData.fromJson(j);
    } catch (_) {
      return AppData();
    }
  }

  Future<void> saveProfileData(String profileId, AppData data) async {
    final f = await _profileFile(profileId);
    await f.writeAsString(jsonEncode(data.toJson()));
  }

  Future<void> deleteProfile(String profileId) async {
    final f = await _profileFile(profileId);
    if (await f.exists()) await f.delete();
    final snapDir = await _snapshotsDir(profileId);
    if (await snapDir.exists()) await snapDir.delete(recursive: true);
  }

  // ---- Daily automatic snapshots ----

  Future<void> maybeCreateDailySnapshot(String profileId, AppData data) async {
    final dir = await _snapshotsDir(profileId);
    final today = DateTime.now();
    final stamp =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final f = File('${dir.path}/$stamp.json');
    if (await f.exists()) return;
    await f.writeAsString(jsonEncode(data.toJson()));
    // Keep last 30 snapshots.
    final files = dir.listSync().whereType<File>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    if (files.length > 30) {
      for (final old in files.take(files.length - 30)) {
        await old.delete();
      }
    }
  }

  Future<List<File>> listSnapshots(String profileId) async {
    final dir = await _snapshotsDir(profileId);
    final files = dir.listSync().whereType<File>().toList()
      ..sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  Future<AppData> readSnapshot(File file) async {
    final j = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    return AppData.fromJson(j);
  }

  // ---- Import/export helpers ----

  String exportJson(AppData data) => jsonEncode(data.toJson());

  AppData importJson(String content) =>
      AppData.fromJson(jsonDecode(content) as Map<String, dynamic>);
}
