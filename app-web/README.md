# Published web bundle

Static output of `flutter build web --release` for Cursor Apps hosting.
Rebuild after app changes:

```bash
flutter build web --release
rm -rf app-web && mkdir app-web && cp -a build/web/. app-web/
```
