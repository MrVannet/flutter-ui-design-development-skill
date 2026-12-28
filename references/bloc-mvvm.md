# Feature-first BLoC MVVM
Views render and dispatch intents. Cubit/BLoC is the ViewModel; repositories own data access/coordination; existing sources own HTTP/storage; immutable models and states represent data.
- Preserve existing feature folders, whatever their names. For a new feature with no convention, follow the demo (and flutter-project-structure, if installed): features/<feature>/{model,repository,view,viewmodel}, with viewmodel/<feature>_view_model_{cubit,state}.dart. This is not a migration mandate.
- Use BlocProvider at the owning route, create and dispose through it; use BlocProvider.value only for an existing borrowed instance.
- BlocBuilder renders states, BlocListener handles one-off navigation/snackbar, BlocSelector narrows rendering when measured. Avoid triggering load in build.
- A button that blocks double taps does not replace the guard in the ViewModel: other widgets or a rebuild can still call it.
- Prevent duplicate requests and guard isClosed after await; for search/pagination use cancellation or request ids to reject stale responses.
- Keep purely local ephemeral view state (focus, search text for in-memory filter) in State where appropriate; keep async/business effects in ViewModel.
- Report caught errors with addError(error, stackTrace) so the app's BlocObserver can log them; keep only a safe status in the state.
- Repositories are injected. Do not invent backend API, authentication, data permissions or error contracts.
- Preserve existing auth and routing. Test normal and failed states, duplicate load, retry, and disposal.
