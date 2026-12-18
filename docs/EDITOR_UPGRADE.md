# Stage 3 — Editor Upgrade Foundation

## Scope

This stage establishes a safe editor-upgrade baseline without replacing the
existing editor engine or introducing an unverified language-server runtime.

The current project already depends on:

- Sora Editor (common-editor, version 0.23.4-ce8de8e-SNAPSHOT)
- AndroidIDE Tree-sitter libraries, including tree-sitter-kotlin
- Editor API, implementation, and Tree-Sitter modules
- The existing Java and XML language-server modules

The implementation includes a KotlinLanguage class backed by TSLanguageKotlin,
and the editor module depends on the Kotlin Tree-sitter grammar. KotlinLanguage
currently passes the `kt` language type to TreeSitterLanguage. It also declares
`kts` as a constant, but the registration path must be checked to confirm that
Gradle Kotlin scripts are mapped to it.

KotlinLanguage does not override IDELanguage.languageServer. The base class
therefore returns null, so the standard LSP-backed completion and formatting
path is not connected to a Kotlin server.

## Feature boundaries

| Capability | What it needs | Current evidence |
|---|---|---|
| Kotlin syntax parsing | Kotlin Tree-sitter grammar | Dependency declared in editor implementation |
| Kotlin syntax highlighting | Grammar registration, language spans, editor theme | Must be verified in the editor integration |
| Kotlin autocomplete | Kotlin-aware completion provider / language server | No Kotlin LSP implementation found in the inspected source |
| Kotlin diagnostics | Compiler or language-server diagnostics | Not established by the parser dependency |
| Go to definition / references | Semantic index or Kotlin LSP | Not established by the parser dependency |
| Formatting | Kotlin formatter integration | Not established by the parser dependency |

## Upgrade architecture

Keep the existing Sora Editor and editor API as the UI/editor foundation.

1. **Editor language registration**
   - Confirm Kotlin file extensions (.kt, .kts) map to a Kotlin language mode.
   - Confirm the Kotlin Tree-sitter grammar is registered and produces syntax
     spans in the editor.
   - Keep Java, XML, JSON, and plain-text modes unchanged.
2. **Editing quality**
   - Verify line numbers, bracket matching, selection, undo/redo, find/replace,
     and large-file responsiveness.
   - Ensure editor theme colors remain readable in light and dark themes.
3. **Kotlin language intelligence**
   - Design a Kotlin LSP adapter behind the existing language-server API.
   - Keep transport and document lifecycle separate from editor UI.
   - Support open/change/save/close synchronization and cancellation.
   - Add completion, diagnostics, hover, definition, and references only when
     the selected Kotlin server supports them.
4. **Device constraints**
   - Do not start a Kotlin server for non-Kotlin projects.
   - Start lazily when a Kotlin source file is opened.
   - Stop or release it when the project closes.
   - Debounce document changes and cancel stale requests.
   - Avoid loading a second Kotlin compiler distribution if the server already
     bundles the required compiler.
   - Keep server memory use measurable on Android devices.

## Why no Kotlin LSP dependency is added in this stage

A desktop Kotlin language server is not automatically suitable for Android.
Before adding one, verify its license, Android runtime compatibility, JDK
requirements, distribution size, process model, and memory consumption.
Adding a Maven artifact without an Android-compatible runtime would create a
dependency that may compile but fail on the target device.

## Manual verification checklist

- [ ] Open a .kt file and confirm Kotlin mode is selected.
- [ ] Confirm comments, strings, keywords, numbers, and declarations receive
      syntax styling.
- [ ] Open a .kts Gradle script and confirm it is not treated as plain text.
- [ ] Confirm Java and XML highlighting still work.
- [ ] Edit and undo/redo a large Kotlin file without editor crashes.
- [ ] Confirm diagnostics are not presented as available until a real Kotlin
      compiler/LSP provider is connected.
- [ ] Measure app memory before and after opening a Kotlin file.

## Exit criteria

Stage 3 foundation is complete when the existing editor stack and Kotlin
grammar are documented and the implementation path is clear. Kotlin semantic
features remain pending until a compatible provider is selected and tested.
Do not describe Kotlin autocomplete or diagnostics as implemented based only
on Tree-sitter grammar availability.
