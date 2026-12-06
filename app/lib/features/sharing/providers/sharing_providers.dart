import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/images/image_providers.dart';
import '../../board/board_providers.dart';
import '../data/export_service.dart';
import '../data/import_service.dart';

final exportServiceProvider = Provider<BoardExportService>(
  (ref) => BoardExportService(ref.watch(userImageStoreProvider)),
);

final importServiceProvider = Provider<BoardImportService>(
  (ref) => BoardImportService(ref.watch(boardRepositoryProvider)),
);
