# Contributing to Motion Canvas

Contributions are welcome! Please follow these guidelines to keep the package clean, fast, and maintainable.

## Development Setup

```bash
flutter pub get
flutter analyze
flutter test
```

## Code Standards

1. Run `dart format .` before committing.
2. Ensure `flutter analyze` passes with zero warnings or info messages.
3. Document all public classes, constructors, methods, and properties (`public_member_api_docs`).
4. Avoid allocating `Paint`, `Path`, or `List` objects inside `CustomPainter.paint` loops.
5. Add unit and widget tests for any new effect, parameter, or bug fix.

## Pull Requests

1. Fork the repository and create a feature branch.
2. Keep changes focused and well-scoped.
3. Verify both the root package tests (`flutter test`) and the example app (`cd example && flutter analyze && flutter test`) pass.
