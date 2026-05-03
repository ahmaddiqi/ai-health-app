# GulaSmart — Development Rules

> Before writing any UI code, read @DESIGN.md

## UI Rules
- NO Material Design components (no AppBar, FAB, BottomNavigationBar, ListTile, Card defaults)
- Build fully custom widgets using Container, ColoredBox, Stack, CustomPainter, or equivalent
- All spacing, colors, and typography MUST come from `lib/core/theme/app_theme.dart`
  - Colors: `AppColors.*`
  - Spacing: `AppSpacing.*`
  - Border radius: `AppRadius.*`
  - Text styles: `AppTextStyles.*`

## Architecture Rules
- Layered: UI → Logic (Riverpod AsyncNotifier) → Data (Service)
- Each feature in `lib/features/<feature_name>/`
- Shared models in `lib/data/models/` — never duplicate or inline
- Service interfaces in `lib/core/services/` — never call http directly from UI or Notifier

## LLM / API Rules
- All LLM calls through `LlmService` interface — never bypass
- Always compress images via `ImageUtils.compress()` before sending
- Always handle `LlmParseException` — show user-friendly error

## TDD — WAJIB
- **Test dulu, baru implementasi** (Red → Green → Refactor)
- Setiap Notifier, Service, dan utility HARUS punya unit test di `test/` yang mirror struktur `lib/`
  - `lib/features/face_analysis/logic/face_analysis_notifier.dart` → `test/features/face_analysis/logic/face_analysis_notifier_test.dart`
  - `lib/core/services/llm_service_impl.dart` → `test/core/services/llm_service_impl_test.dart`
- Gunakan `mocktail` untuk mock dependencies (sudah di pubspec dev_dependencies)
- Jalankan `flutter test` sebelum commit — semua test HARUS hijau
- Minimum coverage per file:
  - Notifier: semua public methods/states
  - Service: happy path + error/exception path
  - JSON parsing: valid input + malformed input

## Code Style
- No comments unless WHY is non-obvious
- No `print()` in production code
- Always `const` constructors where possible
- No `!` force-unwrap without explanation comment

## File Ownership (worktree rules)
- Never edit `pubspec.yaml`, `lib/app.dart`, `lib/data/models/`
- Only edit files inside `lib/features/<your_feature>/` and `lib/core/` if assigned
- Import via: `package:ai_health_app/...`
- Routes: use `AppConstants.route*` constants, call `context.go(AppConstants.routeX)`
