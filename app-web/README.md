# Published web bundle

Static Flutter web release for Cursor Apps. Rebuild after app changes:

```bash
flutter build web --release
rm -rf app-web && mkdir app-web && cp -a build/web/. app-web/
```
