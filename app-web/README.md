# Published web bundle

Static output of `flutter build web --release` for Cursor Apps hosting.
Do not put API keys here. Rebuild and replace this folder after app changes:

```bash
flutter build web --release
rm -rf app-web && mkdir app-web && cp -a build/web/. app-web/
```
