import 'dart:io';

import 'package:cuadrante/features/backup/domain/backup_codec.dart';
import 'package:flutter_test/flutter_test.dart';

import 'backup_test_support.dart';

/// A real backup exported by Android 0.13.0 (format 5, same swap model as
/// 0.12.1) with an applied swap, an unapplied one and overtime. iPhone 1.3.0
/// must restore it exactly (QA 1.3.0).
void main() {
  test('an Android format 5 backup with an applied swap restores exactly',
      () async {
    final bytes = File(
      'test/fixtures/golden_backup/android_0130_applied_swap.cuadrante',
    ).readAsBytesSync();
    final file = const BackupCodec().decode(bytes);
    expect(file.schemaVersion, 5);

    final json = file.data.toJson();
    final swaps = (json['shiftSwaps'] as List).cast<Map<String, Object?>>();
    expect(swaps.map((s) => s['colleague']), containsAll(['Eva', 'Ana']));
    final applications =
        (json['swapApplications'] as List).cast<Map<String, Object?>>();
    expect(applications, isNotEmpty);

    final db = openMemoryDatabase();
    addTearDown(db.close);
    final repository = makeRepository(db, makeTempDir('android-v5'));
    await repository.restore(file.data);
    final restored = await repository.readAll();
    expect(restored, file.data);
  });
}
