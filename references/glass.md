# Glass
Flutter glass is an approximation, not Apple's native Liquid Glass. Use it only when it fits the product, and never app-wide.
- `DsGlassSurface` is opaque by default. Set `allowBlur: true` only after checking contrast and profiling. High contrast and accessible navigation always select the opaque version.
- Flutter cannot detect every reduce-transparency setting, so offer an app setting and pass it to `allowBlur`.
- Keep blur clipped and small, with sigma 8–16. No blur on blur, full-screen filters, or filters around scrolling lists.
- Use a nearly opaque fill, a border and clear text. Don't use it for dense or sensitive content.
- The surface is decoration, not a button. It includes a transparent `Material` so ripples inside stay visible; keep that when adapting it.
- `TapformButton.glass` and Tapform glass fields blur by default. Turn blur off with `TapformGlassStyle(useFallback: true)`, or use another variant.
- Test light, dark, high contrast, images behind the surface, and scrolling on a low-end Android device.
