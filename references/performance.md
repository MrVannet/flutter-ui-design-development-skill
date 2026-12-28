# UI performance
- Profile in profile mode on representative Android/iOS hardware; debug timing is not production evidence.
- Avoid build-time I/O, repeated object churn, oversized images and eager huge lists. Use const when possible, image cache sizing, ListView.builder/slivers and scoped BlocSelector where useful.
- Keep blur clipped and sparse. Use an opaque fallback for lower-cost rendering. Measure raster and UI durations with DevTools.
- Do not apply RepaintBoundary blindly; use only after measuring invalidation/repaint cost.
- Test scrolling, loading, transitions and rapid navigation; monitor frame jank, memory and image loading.
- Baseline and compare the same device, build mode and scenario. Report measured values; never claim a frame rate without measuring.
