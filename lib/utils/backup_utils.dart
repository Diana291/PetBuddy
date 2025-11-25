import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BackupUtils {
  static String _timestamped(String base) {
    final now = DateTime.now();
    final ts =
        '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    return '${base}_$ts.csv';
  }

  static Future<Directory> _appDocsDir() async {
    return await getApplicationDocumentsDirectory();
  }

  static Future<Directory> _appExternalBackupsDir() async {
    if (Platform.isAndroid) {
      final d = await getExternalStorageDirectory();
      final target = Directory('${d!.path}/PetBuddyBackups');
      if (!await target.exists()) {
        await target.create(recursive: true);
      }
      return target;
    }
    return _appDocsDir();
  }

  static Future<File> _writeFile(
    Directory dir,
    String filename,
    List<int> bytes,
  ) async {
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  static Future<Map<String, dynamic>> exportCsvAutoSave({
    required List<Map<String, dynamic>> rows,
    String baseName = 'respaldo_mascotas',
  }) async {
    final filename = _timestamped(baseName);

    String csvStr;
    if (rows.isEmpty) {
      // CSV vacío
      csvStr = const ListToCsvConverter().convert(const []);
    } else {
      final headers = rows.first.keys.toList();
      final data = <List<dynamic>>[
        headers,
        ...rows.map((r) => headers.map((h) => r[h]).toList()),
      ];
      csvStr = const ListToCsvConverter().convert(data);
    }
    final bytes = csvStr.codeUnits;
    final docs = await _appDocsDir();
    final internal = await _writeFile(docs, filename, bytes);
    final extDir = await _appExternalBackupsDir();
    final external = await _writeFile(extDir, filename, bytes);
    final preferred = Platform.isAndroid ? external : internal;

    return {
      'filename': filename,
      'internal': internal.path,
      'external': external.path,
      'shareFile': preferred,
    };
  }

  /// Compartir un archivo .csv ya creado
  static Future<void> shareCsvFile(File file) async {
    if (await file.exists()) {
      await Share.shareXFiles([XFile(file.path)], text: 'Respaldo de PetBuddy');
    } else {
      throw Exception('El archivo no existe: ${file.path}');
    }
  }
}
