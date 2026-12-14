# Notice 101

Notice 101 is a single-screen Flutter app for school notices in English and Bangla. Students can filter notices, read them in place and keep their read status across restarts.

## Run on Android

Built with Flutter 3.50.1 stable and Dart 3.14.0. Start an Android emulator or connect a phone, then run from the repository root.

```sh
flutter pub get
flutter run
```

## Development

Run `flutter analyze` and `flutter test` to check the project. Generated Dart files are committed. After changing annotated models or providers run `dart run build_runner build`. Use `dart format lib test` before committing.

## Try it

- A fresh install starts with 6 unread notices out of 12. Pull down to refresh. The skeleton lasts five seconds on every fetch.
- Tap a card to expand or collapse it. In Unread, the expanded card stays visible until closed so you can finish reading. The badge updates immediately. Mark all read applies across categories.
- Use the top-right menu for Bangla, dark mode and mock controls. Choose **Fail next save**, then open an unread notice or mark all read. The previous flags return and Retry repeats that operation.
- Choose **Fail next load** and pull down, or disable both Wi-Fi and mobile data. Reconnect and tap Retry. Connectivity checks network interfaces only. A connected router without upstream internet cannot be detected this way.
- **Show empty feed** reloads with an empty response. Toggle it again to restore the data. Mark all read and select Unread to see the caught-up state.
- Restart to check saved flags. Clear the app's storage to reset the fixture.

## Design

The UI reads a generated Riverpod controller. The app entry point injects a Dio repository and configures the single go_router route. The interceptor answers locally from assets/notices.json. The brief specifies five seconds twice for GET, so only POST uses the shorter 500 ms delay. Server time comes from the device clock. The supplied times have no dates, so cards show local clock formatting and preserve fixture order.

Read IDs are stored through shared_preferences before the mock updates memory. Writes run in order. Each optimistic edit tracks its own IDs so rollback preserves other edits. Refresh and bulk actions are guarded during saves. Filters run locally so the badge always reflects the entire board.

English and Bangla strings use easy_localization. Titles and bodies come from the fixture. Bold type and a New label distinguish unread cards without relying on colour. The theme uses a darker teal for text contrast.

## Scope and next steps

Category filters are included. Swipe with undo and attachment chips were left out. The supplied API only supports marking read and the sample has no links. With more time I would add a reversible write endpoint, attachment fixtures and automated accessibility checks on both platforms.

## Android walkthrough

[30-second screen recording](docs/demo.mp4) · [All screenshots](docs/screenshots)

Captured on one Pixel 4 XL Android emulator at 720 × 1520.

| Board | Open in place | Save rollback |
| --- | --- | --- |
| ![Board](docs/screenshots/notices.png) | ![Expanded](docs/screenshots/expanded.png) | ![Retry](docs/screenshots/rollback.png) |
| Loading | Empty | Offline |
| ![Skeletons](docs/screenshots/loading.png) | ![No notices](docs/screenshots/empty.png) | ![Offline](docs/screenshots/error.png) |
| Unread | Caught up | Bangla in dark mode |
| ![Unread](docs/screenshots/unread.png) | ![Caught up](docs/screenshots/caught.png) | ![Bangla](docs/screenshots/bangla.png) |

## AI usage

I used Codex to implement the app from the assessment brief, review the code, run tests, capture the Android walkthrough and prepare the repository. The [prompt log](prompts.md) lists my requests in order, edited for clarity.
