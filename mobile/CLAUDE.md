# Mobile

One Flutter workspace, three apps: `apps/customer`, `apps/driver`, `apps/laundry`.

## Commands

```sh
flutter pub get                                    # once, at the workspace root
cd apps/customer && flutter run --dart-define-from-file=env/dev.json
flutter analyze --fatal-infos && dart format .
flutter test                                       # inside a package or an app
dart run build_runner build                        # after changing a model or a table
../scripts/generate-dart-client.sh                 # after changing docs/openapi.yaml
```

## Layout

- `packages/thiyabi_ui`: colors, type, buttons, cards, steppers, badges. The only package that touches Material widgets directly.
- `packages/thiyabi_api`: `lib/src` is generated from `../docs/openapi.yaml`, never edit it. Sign-in, token refresh and errors are written by hand in `lib/session`.
- `packages/thiyabi_core`: formatting, plurals, connectivity, push, analytics, the offline queue.
- `apps/*/lib/features/<feature>`: view, controller and repository of one feature.

## Conventions

- Widgets draw, controllers decide, repositories fetch. A widget never calls the API.
- State is Riverpod. Navigation is go_router. Do not add another way to do either.
- Text comes from the ARB files, Arabic first, French beside it. Use ICU plurals: Arabic has six forms.
- `EdgeInsetsDirectional`, `AlignmentDirectional`, `start`, `end`. Never `left` or `right`.
- Touch targets are at least 48 dp. Text scales to 1.3 without breaking.
- Every screen handles loading, empty, error and offline.
- The driver app writes to its local queue first and sends after. It must work in airplane mode.
- Tokens go in secure storage. Never print a token, a code or a phone number.
- Prices come from the API, already calculated.
- An enum value `unknownDefaultOpenApi` means the API is newer than the app. Show a neutral text and the update button, never crash.
