import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../board/board_providers.dart';
import '../data/export_service.dart';
import '../data/import_service.dart';

final exportServiceProvider = Provider<BoardExportService>(
  (_) => BoardExportService(),
);

final importServiceProvider = Provider<BoardImportService>(
  (ref) => BoardImportService(ref.watch(boardRepositoryProvider)),
);
