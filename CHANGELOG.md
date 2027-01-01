## [2.0.0] - 2027-01-01

### ⚠️ Breaking Changes
- **Moved to `material_ui`**: The package now uses [`material_ui`](https://pub.dev/packages/material_ui) instead of `package:flutter/material.dart`, which is deprecated as of Flutter 3.50
- **Higher minimum versions**: Now requires Flutter 3.47.0 and Dart 3.13.0 or later
- **`decoration` type**: `InputDecoration` now comes from `material_ui`, so one created from `package:flutter/material.dart` is no longer accepted
- **`dialogShape` no longer shows items as chips**: It now only sets the dialog's shape. Set `useChipsForSelection: true` if you want chips

### ✨ Features
- **`open(context)`**: `MultiSelectorDialogField.open` and `MultiSelectorBottomSheetField.open` open the selector from a button returned by `buttonBuilder`

### 🐛 Fixes
- **`initialValue`**: Changing it from the parent no longer throws "setState() or markNeedsBuild() called during build"
- **`buttonBuilder`**: Tapping your custom widget now opens the selector
- **`Form.reset()`**: Now also updates the chips below the field
- **Keyboard**: The bottom sheet moves above the keyboard, so its buttons stay visible while searching
- **Short screens**: The dialog and bottom sheet no longer overflow while searching in landscape. The controls above the list scroll when space is tight
- **`fieldShape`**: Shapes that aren't an `OutlinedBorder`, such as `Border.all()`, no longer crash the field. The chips keep their default shape
- **Long labels**: A long `buttonText` now wraps, and the dialog's buttons stack when their labels don't fit side by side
- **Validation messages**: Now appear below the field when it has no `decoration` or uses `buttonBuilder`
- **`onSelectionChanged`**: Now also runs when a different selection is confirmed
- **`dialogPadding`**: Is now applied to the dialog
- **README**: The custom styling example now includes the required `onConfirm`
- **API docs**: The `MultiSelectorItem` example now uses `MultiSelectorItem.named(...)` for named parameters
- **Example app**: Updated the outdated smoke test

### 💎 Documentation
- **New documentation site**: Rebuilt [`documentation`](https://softayush.github.io/flutter_multi_selector) with a live demo, a searchable list of every parameter, copy buttons, and light and dark themes
- **Fixed examples**: Corrected the install step, which used an invalid version (`^latest`), and the validation example, which never showed its error message

### Migration from 1.2.x
- Upgrade to Flutter 3.47.0 or later
- Move your app to `material_ui`:
  1. Run `flutter pub add material_ui`
  2. Run `dart fix --apply --code=migrate_design_widgets`, or replace `package:flutter/material.dart` with `package:material_ui/material_ui.dart` yourself
- If you set `dialogShape` and want to keep showing items as chips, add `useChipsForSelection: true`
- If you wrapped `MultiSelectorBottomSheet` in your own padding for the keyboard, remove it
- If you already update your state in both `onConfirm` and `onSelectionChanged`, note that both now run on confirm
- Not ready to move your app? Stay on `^1.2.0+1`. In an app that still uses `package:flutter/material.dart`, version 2 ignores your theme and can fail with "No MaterialLocalizations found". See [Flutter's migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui#using-migrated-dependencies-in-an-unmigrated-app)

---

## [1.2.0+1] - 2026-03-25

### 💎 Documentation Overhaul
- **Complete Redesign**: Transformed `README.md` and `docs/index.html` with a premium, aesthetic.
- **Beginner Friendly**: Added "Your First Widget" guide and a 4-step tutorial for quick setup.
- **Deep Dive into Data**: Added detailed guides on using custom objects with `MultiSelectorItem`.
- **Fully Responsive**: Documentation site now features a mobile-optimized navigation drawer.
- **API Reference**: Improved parameter descriptions with clear, beginner-friendly explanations.
- **FAQ Section**: Added answers to common questions about styling, search, and pre-selection.

---

## [1.2.0] - 2026-03-19

### ✨ Features
- **MultiSelectorBottomSheet**: New bottom sheet selection dialog with Material 3 styling
  - Drag handle at the top for intuitive interaction
  - Rounded top corners (20px radius)
  - Built-in search with filled text field and clear button
  - Select All / Clear All toggle with contextual icons
  - Checkbox and chip selection modes (`useChipsForSelection`)
  - Empty state with icon + text
  - Configurable height via `heightFraction` (defaults to 60%)
  - Done (FilledButton) and Cancel (OutlinedButton) action buttons
- **MultiSelectorBottomSheetField**: FormField wrapper for the bottom sheet
  - Full form validation support (`validator`, `autovalidateMode`)
  - Deletable chip display below the field
  - `isDismissible` and `enableDrag` parameters
  - Custom `buttonBuilder` support
  - All styling parameters from `MultiSelectorDialogField`

### 🐛 Fixes
- **Chip rebuild bug**: Fixed missing `setState` in `MultiSelectorDialogField` — chips now properly rebuild after dialog closes
- **Memory allocation**: Fixed `ListEquality()` being allocated on every list comparison call; now uses `listEquals` from `foundation.dart`

### 🔧 Improvements
- **Removed `collection` dependency**: Replaced `firstWhereOrNull` with a manual null-safe lookup, reducing package footprint
- **Removed dead code**: Deleted unused `MultiSelectorActions` mixin (126 lines)
- **Dark mode support**: Replaced hardcoded colors (`Colors.black87`, `Colors.grey`, etc.) with theme-aware alternatives (`theme.hintColor`, `theme.dividerColor`, `theme.colorScheme.onSurface`)
- **Performance**: Avoided unnecessary `List.from()` copy in controller when search is empty
- **Performance**: Resolved `Theme.of(context)` once per build instead of per list item
- **Controller cleanup**: Added proper `dispose()` override to `MultiSelectorController`
- **Example app**: Added two new BottomSheet examples (searchable list + chip mode with colors)

### ⚠️ Breaking Changes
- Removed `MultiSelectorActions` mixin from public API (was never used internally)
- Removed `collection` dependency — consumers relying on it transitively should add it directly

### Migration from 1.1.x
- If you imported `MultiSelectorActions`, remove the import (the mixin was unused)
- If you depended on `collection` transitively, add it to your own `pubspec.yaml`
- All other APIs remain backward compatible

---

## [1.1.0] - 2025-11-28

### Added
- **isDismissible parameter**: Control whether dialog can be dismissed by tapping outside (defaults to `true`)
- **Positional constructor for MultiSelectorItem**: Simpler API - `MultiSelectorItem(value, label)`
- **Named constructor for MultiSelectorItem**: Alternative syntax - `MultiSelectorItem.named(value: ..., label: ...)`
- **copyWith method for MultiSelectorItem**: Create modified copies of items
- **Equality operators for MultiSelectorItem**: Proper `==` and `hashCode` implementation
- **toString method for MultiSelectorItem**: Better debugging experience

### Fixed
- **Select All with Search**: Fixed issue where "Select All" would select hidden items when searching. Now it only selects the visible (filtered) items.
- **Validation Timing**: Fixed validation triggering immediately on build. Now it respects `AutovalidateMode` correctly (e.g., `onUserInteraction`).
- **Error Styling**: Fixed issue where the field text color didn't change to the error color when validation failed.
- **Form validation display**: Errors now show when form is submitted without user interaction
- **AutovalidateMode support**: All modes work correctly (disabled, always, onUserInteraction, onUnfocus)
- **Import Errors**: Fixed `Target of URI doesn't exist` errors by correcting import paths to match snake_case filenames.

### Changed
- **MultiSelectorItem API**: Supports both positional and named constructors
- **Example app**: Updated to use simpler positional constructor syntax

### Migration from 1.0.x
Fully backward compatible. Optionally simplify code:
```dart
// Before: MultiSelectorItem(value: 'a', label: 'A')
// After:  MultiSelectorItem('a', 'A')
```

## [1.0.5] - 2025-11-24

### Optimized
- **State Management**: Refactored internal logic to use `MultiSelectorController` for better performance and separation of concerns.
- **Performance**: Improved rendering efficiency by replacing `setState` with `AnimatedBuilder` in `MultiSelectorDialog`.
- **Code Quality**: Reduced boilerplate and improved readability.

### Fixed
- **MultiSelectorDialogField**: Added missing parameters `useChipsForSelection` and `separateSelectedItems` to the field widget.
- **UI Overlap**: Fixed issue where "Select" text overlapped with label when selection was empty.
- **Error Styling**: "Select" text now turns red when validation fails.

## [1.0.4] - 2025-01-24

### Fixes
- **Auto validateMode behavior**: Fixed `AutovalidateMode.onUserInteraction` to properly respect user interaction state
  - Error borders now only appear after user has interacted with the field, not immediately on app startup
  - Follows Flutter's standard FormField validation behavior
  - Resolves issue where validation errors were shown prematurely
- **User interaction tracking**: Implemented proper interaction state management for validation timing

## [1.0.3] - 2025-08-01

### Fixes
- Fixed auto-back bug when item selected
- Enhanced and optimized code

## [1.0.2] - 2025-08-01

### Fixes
- Fixed dialog constraints: Resolved BoxConstraints normalization error by ensuring minWidth ≤ maxWidth
- Dialog dimensions: Corrected dialogHeight and dialogWidth parameter handling
- Padding: Fixed dialogPadding not being properly applied to dialog content
- Elevation: Ensured dialogElevation is correctly passed to the Dialog widget
- State management: Improved handling of initialValue updates

## [1.0.1] - 2025-06-19

### Fixed
- Duplicate values in MultiSelect: Resolved an issue where selected items appeared multiple times
- Spacing issue: Fixed unwanted additional spacing below the MultiSelect widget
- State initialization: Improved handling of `initialValue` and `state.value` to prevent conflicts

### Notes
- Backward compatible with v1.0.0
- No migration steps required

## [1.0.0] - 2025-06-18

### ⚠️ Breaking Changes
- Flutter SDK requirement updated to `>=3.27.0` (requires Dart `^3.7.0`)
- `InputDecoration` support added
- "Deselect All" text customization introduced

### Fixes & Improvements
- Select All / Deselect All text now accepts only `String` for better consistency
- Codebase optimized with minor refinements and cleanup

## [0.0.3] - 2025-06-17
- Added MIT License

## [0.0.2] - 2025-06-17
- Updated changelog

## [0.0.1] - 2025-06-17
- Initial release of flutter_multi_selector package
