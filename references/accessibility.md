# Accessibility
- Use meaningful labels, headings, semantic status announcements and tooltips for icon-only actions; don't announce decorative icons.
- Aim for 48 logical px touch targets on touch interfaces (adapt to platform guidelines). Keep sufficient spacing between targets.
- Target WCAG AA contrast: 4.5:1 for ordinary text and 3:1 for large text and meaningful graphical controls. Verify actual rendered combinations including disabled and glass states.
- Keep system text scaling enabled; allow labels to wrap, use scroll, avoid clipped content. Do not rely on color alone; add text/icons.
- Use native focus traversal and visible focus, Form validation messages, input labels, and correct keyboard type.
- Respect reduced motion, high contrast and user transparency preferences. Provide RTL-sensitive alignment (EdgeInsetsDirectional etc.) and test Khmer fonts.
- Translate screen-reader text too: `DsFeedback.kindLabel`, `DsButton.loadingLabel`, the `DsTextField` and `DsQuantityStepper` labels, and every `Tapform*` string (see [Tapform components](tapform-components.md#translate-every-default-string)).
- Run Flutter accessibility guideline tests when feasible and manually test TalkBack/VoiceOver, keyboard navigation, 200% text, dark/high contrast. Automated tests are not certification.

## Example: Khmer and RTL text
Khmer is left-to-right, but its stacked marks need vertical room and it is written without spaces between words. Avoid fixed heights, tight `TextStyle.height` and `maxLines: 1` on essential text. For RTL locales use directional insets and alignment, never `left`/`right`.
```dart
class NoticeTile extends StatelessWidget {
  const NoticeTile({super.key, required this.title, required this.message});
  final String title, message;

  @override
  Widget build(BuildContext context) => Container(
        // minHeight, not height: the tile grows with Khmer or large text.
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text(message),
          ],
        ),
      );
}
```
Widget tests use a placeholder font, so check Khmer glyphs and clipping on a device or with the real font loaded.

## Example: tappable card
`DsCard(onTap: ...)` already does this. For your own cards: `InkWell` alone is not announced as a button. Merge the card into one node, give it the role, and check it with `isSemantics(isButton: true, hasTapAction: true)`. Don't merge a card that contains its own buttons; keep those as separate nodes.
```dart
class TappableCard extends StatelessWidget {
  const TappableCard({super.key, required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          button: true,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
        ),
      );
}
```

## Example: heading next to a field
A heading beside a single text field can merge into the field's label for screen readers. Give it its own node, then assert the field's exact label in a test:
```dart
class SearchHeading extends StatelessWidget {
  const SearchHeading({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
      );
}
```
