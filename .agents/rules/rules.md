---
trigger: always_on
---

Antigravity Project Rules & Standards

This document outlines the core architectural rules, tech stack choices, and coding standards for the Antigravity project. All contributors and AI coding assistants must strictly adhere to these guidelines.

1. Tech Stack & Framework

Framework: The project must be built entirely using Flutter and Dart.

Compatibility: Ensure UI components and logic remain robust, responsive, and cross-platform compatible.

2. State Management (Riverpod)

Exclusive State Solution: Use Riverpod (flutter_riverpod) for both state management and dependency injection.

Modern Syntax: Leverage Riverpod code generation (@riverpod annotations), Notifier, and AsyncNotifier patterns for clean, type-safe, and testable reactive states.

Prohibitions: Avoid legacy Provider patterns, global variables, or raw setState for business logic handling.

3. Architecture & Standardization (MVVM)

Design Pattern: Adopt the Model-View-ViewModel (MVVM) architectural pattern, structured alongside clean architecture layering.

Layer Responsibilities:

View (presentation/): Stateless or stateful widgets dedicated exclusively to UI rendering and user input dispatch.

ViewModel (presentation/ or view-models): Riverpod Notifiers that manage UI states (typically wrapped in AsyncValue), process user intentions, and interact with data providers.

Model (domain/ & data/): Immutable data entities and data transfer objects (DTOs), preferably leveraging freezed and json_serializable.

4. Code Quality & Best Practices

State Representation: Always handle loading, error, and data states explicitly using AsyncValue methods (when, maybeWhen, etc.) in the UI layer.

Folder Structure: Organize code by features (Feature-First architecture) containing distinct layers for data, domain, and presentation where appropriate.

Linting: Follow standard flutter_lints guidelines with zero warning tolerances.

5. Clickable & Ripple Feedback

Clickable Elements: All interactive / clickable components (cards, list tiles, filter chips, action pills, icons) must provide visual touch feedback using Material ripple (InkWell supported by a Material ancestor).

Action Buttons: Use standard Flutter buttons (ElevatedButton, FilledButton, OutlinedButton, TextButton, IconButton) for action triggers instead of raw gesture detectors.

No Raw Tap Gestures: Avoid using GestureDetector(onTap: ...) for clickable items. Reserve GestureDetector only for non-tap gestures (pan, zoom, scale, or drag sheet handles).
