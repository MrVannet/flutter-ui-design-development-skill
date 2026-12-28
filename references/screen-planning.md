# Screen planning
- Record goal, audience, primary action, data sensitivity, actual routes and ownership of state.
- Inventory existing screen screenshots, brand colors, fonts, component names, stable keys, accessibility requirements and device targets.
- Define a visual hierarchy: one primary action, descriptive title, predictable navigation, no filler labels. Use content-driven sizing.
- Produce a state matrix before coding: initial, loading, content, empty/no-results, recoverable error, blocked/disabled, refresh with cached content, offline when relevant.
- For forms specify validation, keyboard type, focus traversal, submission rules and success navigation; do not invent required fields.
- For refactoring compare old/new interaction contracts. Preserve analytics, deep links, route params, key names and repository calls.
- Acceptance: primary action reachable; screen readable at narrow width and large text; known states and platform behavior covered.
