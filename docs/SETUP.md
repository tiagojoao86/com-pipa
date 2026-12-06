# Setup do Ambiente de Desenvolvimento

## Ambiente

| Item | Localização | Status |
|---|---|---|
| Flutter SDK | `~/programas/flutter` | ✅ Instalado (3.44.1 stable) |
| Android SDK | `~/programas/Android/Sdk` | ✅ Instalado (API 35) |
| Java (JDK) | `/usr/bin/java` (OpenJDK 22) | ✅ OK |
| Projeto Flutter | `com-pipa/app/` | ✅ Criado e configurado |

## Variáveis de ambiente necessárias no `~/.bashrc`

```bash
export PATH="$HOME/programas/flutter/bin:$PATH"
export ANDROID_HOME="$HOME/programas/Android/Sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
```

Após editar: `source ~/.bashrc`

## Comando Flutter (sempre usar caminho completo se PATH não estiver carregado)

```bash
~/programas/flutter/bin/flutter <comando>
```

## Comandos úteis do dia a dia

```bash
cd ~/Documentos/projetos/git/com-pipa/app

# Rodar no dispositivo conectado
~/programas/flutter/bin/flutter run

# Rodar em dispositivo específico (listar com flutter devices)
~/programas/flutter/bin/flutter devices
~/programas/flutter/bin/flutter run -d <device-id>

# Analisar código
~/programas/flutter/bin/flutter analyze

# Rodar testes
~/programas/flutter/bin/flutter test

# Instalar/atualizar dependências
~/programas/flutter/bin/flutter pub get

# Gerar código (Riverpod, Drift, Freezed)
~/programas/flutter/bin/flutter pub run build_runner build --delete-conflicting-outputs
```

---

## O que está pronto ✅

- [x] Flutter e Android SDK instalados
- [x] Projeto criado em `app/` com org `br.com.pipa`
- [x] Dependências configuradas no `pubspec.yaml`
- [x] Clean Architecture: pastas de todos os módulos criadas
- [x] Android configurado: `minSdk 29`, permissões (internet, câmera, mídia)
- [x] `main.dart`: ProviderScope + orientações tablet
- [x] `app.dart`: MaterialApp.router + tema Material 3
- [x] Roteamento base com go_router (`/login`, `/player`, `/editor`)
- [x] Tema base com botões grandes (acessibilidade)
- [x] Falhas tipadas (`NetworkFailure`, `CacheFailure`, etc.)
- [x] Pasta `assets/image-bank/` declarada no pubspec
- [x] `flutter analyze` sem erros

---

## O que ainda precisa ser feito ⏳

### Configurações de ambiente (fazer uma vez)

- [x] ~~**Supabase**~~: substituído pelo backend próprio (`backend/`, ver `docs/PORTAL_DESENVOLVIMENTO.md`)
- [ ] **fal.ai**: criar conta e API key em [fal.ai/dashboard/keys](https://fal.ai/dashboard/keys)
- [ ] **Variáveis de API**: criar arquivo `app/.env` (não versionado) ou configurar via `--dart-define`

Variáveis em `app/.dart_defines.json` (não versionado):
```json
{
  "PIPA_API_URL": "http://10.0.2.2:8088",
  "PIPA_EXPORT_KEY": "<base64 de 32 bytes>"
}
```
```bash
flutter run --dart-define-from-file=.dart_defines.json
```
Sem `PIPA_API_URL`, o app roda offline (sem login/sync) com prancha de exemplo.

- [ ] **Ícone do app**: substituir ícone padrão Flutter (usar `flutter_launcher_icons`)
- [ ] **Splash screen**: configurar tela de carregamento (usar `flutter_native_splash`)
- [ ] **Signing Android**: configurar keystore para builds de release

### Configurações de código (durante o desenvolvimento)

- [ ] Configurar banco de dados local com Drift (schema das pranchas)
- [ ] Configurar flutter_tts
- [ ] Criar `AppRouter` com guards de autenticação
- [ ] Configurar tema completo (cores, tipografia, tamanhos para tablet)

---

## Estrutura do projeto

```
com-pipa/
  app/                          ← projeto Flutter
    lib/
      main.dart                 ← entry point
      app.dart                  ← MaterialApp.router
      core/
        constants/              ← AppConstants (grid sizes, etc.)
        errors/                 ← Failures tipadas
        theme/                  ← AppTheme
        router/                 ← AppRouter (go_router)
      features/
        player/                 ← módulo de uso das pranchas
        editor/                 ← módulo de edição
        auth/                   ← autenticação
        image_bank/             ← banco de imagens bundled
        sync/                   ← sincronização com Supabase
      shared/
        widgets/                ← widgets reutilizáveis
        models/                 ← modelos compartilhados
    assets/
      image-bank/               ← pictogramas bundled (gerados via pipeline)
    android/
      app/build.gradle.kts      ← minSdk 29, applicationId br.com.pipa
      app/src/main/
        AndroidManifest.xml     ← internet, câmera, TTS
  docs/
    PRD-v1.md                   ← requisitos e stack
    BANCO_IMAGENS.md            ← decisões sobre geração de imagens
    SETUP.md                    ← este arquivo
  scripts/
    test_image_generation.py    ← teste comparativo de modelos
```

---

## Dependências instaladas

| Pacote | Finalidade |
|---|---|
| `flutter_riverpod` | State management |
| `riverpod_annotation` + `riverpod_generator` | Code gen para Riverpod |
| `go_router` | Navegação declarativa |
| `drift` + `drift_flutter` | ORM SQLite local |
| `sqlite3_flutter_libs` | SQLite nativo |
| `path_provider` + `path` | Acesso ao filesystem |
| `flutter_tts` | TTS offline |
| `supabase_flutter` | Backend, auth e sync |
| `image_picker` | Câmera e galeria |
| `equatable` | Comparação de objetos |
| `freezed_annotation` + `freezed` | Data classes imutáveis |
| `json_annotation` + `json_serializable` | Serialização JSON |
| `build_runner` | Code generation |
