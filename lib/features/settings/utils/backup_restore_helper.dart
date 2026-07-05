import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../../core/database/database_helper.dart';

class BackupRestoreHelper {
  static const String _dbName = 'finara_db.db';

  Future<bool> backupData() async {
    try {
      final dbFolder = await getApplicationDocumentsDirectory();
      final dbPath = path.join(dbFolder.path, _dbName);
      final dbFile = File(dbPath);

      if (!await dbFile.exists()) {
        return false;
      }

      String? selectedDirectory = await FilePicker.getDirectoryPath();

      if (selectedDirectory == null) {
        return false;
      }

      final backupFile = File(path.join(selectedDirectory, 'finara_backup_\${DateTime.now().millisecondsSinceEpoch}.db'));
      await dbFile.copy(backupFile.path);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> restoreData() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.any,
      );

      if (result != null && result.files.single.path != null) {
        final backupPath = result.files.single.path!;
        
        if (!backupPath.endsWith('.db')) {
          return false;
        }

        await DatabaseHelper.instance.replaceDatabase(backupPath);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
