// Worker do banco local na versão web (Drift + SQLite em WebAssembly).
// Compilado para web/drift_worker.js por tool/build_web.sh.
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
