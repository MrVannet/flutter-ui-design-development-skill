---
name: flutter-ui-design-development
description: Build, migrate, audit and validate Flutter design systems and the screens on top of them. Covers design tokens, Material 3 light/dark themes, English and Khmer typography, shared components, tapform_widget_components buttons and form fields, adaptive phone and tablet layouts, forms, loading/empty/error states, accessibility, motion, glass-inspired surfaces and BLoC/Cubit MVVM views. Use for Flutter screens, UI redesigns and refactors, theme setup, replacing hardcoded colors and spacing, component libraries, form fields, responsive layouts and UI reviews, while preserving existing architecture and behavior.
license: MIT
metadata:
  author: VANNET
  version: "1.1.0"
---

# Flutter UI Design & Development

## 1. Pick the track and mode
| Track | Mode | Result |
|---|---|---|
| Screen | **Design** | Specification, layout, state matrix and interactions; no file changes |
| Screen | **Implement** | New screen or widget in the existing structure |
| Screen | **Refactor** | Better design, responsiveness or reuse; same behavior |
| Design system | **Bootstrap** | New tokens, themes, components and preview |
| Design system | **Extend** | Only the requested tokens or components, with preview states and tests |
| Design system | **Migrate** | Hardcoded values replaced in small slices |
| Either | **Audit** | Read-only findings |
| Either | **Validate** | Scoped checks and a report; no fixes |

**A screen request stays a screen request.** Never install the design system, replace the app theme or add a package unless the user asks for it or approves it. If a screen would benefit, finish the screen with what the app has and suggest the rest in one line.

## 2. Read only what the task needs
| Mode | Start with |
|---|---|
| Design | [Screen planning](references/screen-planning.md), [UI states](references/ui-states.md) |
| Implement, Refactor | [Components](references/components.md), [UI states](references/ui-states.md), [testing](references/testing.md) |
| Bootstrap, Extend | [Tokens and theme](references/tokens-and-theme.md), [components](references/components.md), [testing](references/testing.md) |
| Migrate | [Migration](references/migration.md), [tokens and theme](references/tokens-and-theme.md) |
| Audit | [Audit](references/audit.md) |
| Validate | [Testing](references/testing.md) |

Add by topic:
- `Tapform*` buttons or fields, or any form in an app that has the package: [Tapform components](references/tapform-components.md)
- Keyboard, tablets, navigation bar or rail: [responsive](references/responsive.md)
- Khmer, fonts, text scaling: [typography](references/typography.md)
- Labels, contrast, RTL, screen readers: [accessibility](references/accessibility.md)
- Animation: [motion](references/motion.md)
- Blur or translucency: [glass](references/glass.md)
- Cupertino, desktop: [platform adaptation](references/platform-adaptation.md)
- Cubit/BLoC or feature folders: [BLoC MVVM](references/bloc-mvvm.md)
- Jank, large lists, images: [performance](references/performance.md)

## 3. Workflow
1. **Inspect** CLAUDE.md, AGENTS.md, working-tree status, pubspec.yaml and lock, SDK, theme, fonts, localization, routing, shared widgets and packages, feature folders and BLoC contracts. Record existing analyzer and test failures. Ask only about decisions that block safe work, such as brand colors or missing behavior.
2. **Plan** the audience, primary action, states and constraints for a screen; the roles, component states and first slice for a design system. In screenshots, separate requirements from decoration.
3. **Choose components** once per app: its own `App*` widgets, else `Tapform*`, else `Ds*`. See [components](references/components.md).
4. **Bootstrap only:** dry-run the generator, resolve conflicts with the user, then add `--apply`. Connect `AppTheme` in `MaterialApp`. Run it before formatting, because a rerun treats reformatted files as conflicts. If the app's SDK constraint starts below Dart 3.7, [format the new files](references/testing.md) once afterwards.
5. **Build** from local constraints (compact <600, medium 600–839, expanded >=840 px) with theme roles and tokens. Keep views declarative: render state, send intents; the Cubit/BLoC is the ViewModel.
6. **Test** states, retry, disabled actions, narrow and wide layouts, 2x text, light and dark, semantics, and real English and Khmer copy.
7. **Report** changed files, reasons, commands actually run with results, and what was not checked. Self-check with the [checklist](references/audit.md#checklist).

## Non-negotiable
- Preserve user edits, business rules, analytics, widget keys, permissions, routes, navigation, DI and dependency constraints. Ask before broad migrations, upgrades or new packages.
- Never invent backend contracts, credentials, URLs, policies or data. Label demo data.
- No networking, storage, authorization or domain rules in widgets.
- Localize every visible and screen-reader string, including component defaults, which are English.
- Don't disable text scaling, semantics, keyboard traversal or focus. No fixed heights that clip text, and no status shown by color alone.
- Guard repeated submissions. Show safe, actionable errors, never raw exceptions.
- Blur is opt-in, clipped, and has an opaque fallback. Never promise native Liquid Glass.
- Never claim a device, accessibility or compile check that was not run.

## Tools
`${CLAUDE_SKILL_DIR}` is this skill's folder. If your agent does not fill it in, use the folder that contains this file.

| Command: `python3 "${CLAUDE_SKILL_DIR}/scripts/..."` | Purpose |
|---|---|
| `generate_design_system.py --project APP [--components tapform\|builtin] [--apply]` | Install the design system. Dry run by default; never overwrites. Without `--components`, uses `tapform` if the app depends on the package, otherwise `builtin`. |
| `validate_skill.py --project APP` | Check imports of an installed design system |
| `validate_flutter.py APP` | pub get, format check, analysis and tests; approved projects only |
| `materialize_demo.py NEW_FOLDER [--dry-run]` | Create the demo app: catalog screen with Cubit, all UI states, English and Khmer |

To maintain the skill itself, see the [README](README.md) and [validation record](VALIDATION.md).
