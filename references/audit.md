# Audit
Read-only. Do not edit files, run the generator with `--apply`, or run `dart format` without `--output=none`.

Pick the scope first: **screen**, **design system**, or both. For the design system, start with the [inventory](migration.md#inventory).

## Report
Order findings by severity, one entry each:

`[High] lib/features/cart/view/cart_screen.dart:42 → Pay button is hidden behind the keyboard at 320 px → Make the form scrollable → read in code`

- **Critical:** primary task impossible, data loss, or sensitive data exposed.
- **High:** a state, common device size or assistive technology is unusable, such as unreadable contrast, an unlabeled control or overflow at 2x text; duplicate submissions.
- **Medium:** noticeable friction, a hardcoded color that fails in dark mode, a duplicate component, or a missing non-blocking state.
- **Low:** polish or drift, such as 15 px where the scale has 16.

End each finding with its evidence: read in code, reproduced by a test, or seen on a device. Mark anything unconfirmed "needs check". Group repeats with a count. Don't list style preferences as defects.

Finish with a count per severity, the suggested order of fixes (smallest useful slices first), and what was not checked and why. If nothing is found, say so.

## Checklist
Also use this to self-check your own changes.
- [ ] Architecture, routes, DI, keys, business rules and user changes preserved.
- [ ] One clear primary action; consistent theme and brand; no unnecessary labels.
- [ ] Colors, text styles, spacing and motion come from the theme and tokens.
- [ ] One button and field family; no new duplicate of an existing widget.
- [ ] Width, safe areas, keyboard, orientation, large text and locale handled.
- [ ] Loading, empty, error, retry, disabled, and refresh or offline states where relevant; every load, retry and refresh shows progress.
- [ ] Labels, contrast, 48 px targets, focus, reduced motion and dark theme checked; tappable cards are announced as buttons.
- [ ] Every visible and screen-reader string is localized, including component defaults.
- [ ] Cubit/BLoC owns async state; duplicate requests guarded; disposal safe.
- [ ] Glass is optional and clipped, with an opaque fallback.
- [ ] Dependencies approved and verified; no raw exceptions, credentials or invented API details.
- [ ] Format, analysis and tests run, or exact blockers listed; device and golden checks reported only if run.
