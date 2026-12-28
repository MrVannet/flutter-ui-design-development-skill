# Motion
Motion communicates status, not decoration.
- Use `DsMotion.duration(context, fast: true)` (150 ms) for micro-interactions and `DsMotion.duration(context)` (250 ms) for larger transitions. Both return zero with reduced motion or accessible navigation. In an app with its own motion system, follow that; otherwise stay within 120–250 ms, ease-out for entrances and ease-in for exits.
- Prefer `AnimatedSwitcher` with stable keys, `AnimatedContainer` and `AnimatedOpacity`. Use a controller only when needed, and dispose it.
- `DsMotion.fade` also hides invisible content from touch and screen readers.
- Never block an action to finish an animation. No flashing and no endless decorative loops, including `animateGradient` on Tapform buttons.
- Keep Material ripple and focus feedback. Use haptics only for meaningful success or selection.
- Test interrupted transitions, repeated input, reduced motion, route disposal and large text.
