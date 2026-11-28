# Workplace EQ（职场情商训练 / AI 职场沟通模拟器）

Flutter iOS-ready MVP：低风险职场对话沙盒——**练临场反应，不背标准答案**。

| | |
| --- | --- |
| **Display name** | Workplace EQ |
| **Bundle ID** | `com.a7345678.workplaceeq` |
| **iOS** | 16.0+ |
| **Repo** | https://github.com/a7345678/AI-Workplace-Training |

产品方案见 Project 文档 `docs/workplace-eq-plan.md`（App Factory 仓库）。本仓库实现 MVP 闭环。

## MVP 已实现

1. **10 个结构化场景**（向上沟通 5 + 平级协作 5）→ `assets/scenes/*.json`  
   含：背景、角色人设、双方目标、情绪基线、成功标准、雷区、开场白。
2. **对话引擎**（与评估分离）  
   - **Web / 发布版**：固定 **mock**（情绪状态机 + 雷区 + 人设）；不嵌入任何 API 密钥  
   - **原生（可选）**：非 web 目标可用 `--dart-define=OPENAI_API_KEY=...`；失败回退 mock  
3. **练习中提示开关**：事实-影响-诉求 / NVC；使用次数写入复盘。
4. **复盘报告**：过程分 + 结果分、逐句标注、五维雷达、一条行动计划。

暂不做（与方案一致）：语音、自定义场景、成长曲线、多人、单一情商分噱头。

## 关键路径

- 场景库 → `lib/screens/scene_list_screen.dart`
- 多轮对话 → `lib/screens/chat_screen.dart`
- 复盘报告 → `lib/screens/debrief_screen.dart`
- 场景 JSON → `assets/scenes/`
- 角色引擎 → `lib/engine/`（`role_engine_factory*.dart` 按平台分流）
- 评估模块 → `lib/assessment/`（对话结束后才调用）

## Run

```bash
flutter pub get
flutter run
```

Web 演示（mock only）：

```bash
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8080
```

原生真模型（可选，**禁止**用于 web / Cursor Apps 发布）：

```bash
flutter run -d macos \
  --dart-define=OPENAI_API_KEY=$OPENAI_API_KEY \
  --dart-define=OPENAI_BASE_URL=https://api.openai.com/v1 \
  --dart-define=OPENAI_MODEL=gpt-4o-mini
```

校验：

```bash
flutter analyze
flutter test
flutter build ios --release --no-codesign   # 需 macOS + Xcode
```

Xcode：`open ios/Runner.xcworkspace`

## Mock vs Live AI

| 能力 | Mock（Web / 默认） | Live LLM（仅原生） |
| --- | --- | --- |
| 对手回应 | 规则 + 情绪/雷区模板 | Chat Completions + 结构化 system prompt |
| 雷区 / 情绪机 | 本地显式维护 | 本地维护后注入 prompt |
| 复盘评分 | 规则评估（绑定原话） | 同左（MVP 未接 LLM 评分） |
| 密钥 | 无 | 仅本机 dart-define；永不打进 Web 包 |

Web 发布始终 mock；以后若要上真模型，需服务端代理 + 鉴权，而不是浏览器直连。

## App Store 下一步

1. Apple Developer App ID = `com.a7345678.workplaceeq`；证书与描述文件  
2. 托管真实隐私政策，替换 `lib/app.dart` 中 URL  
3. 核对 `ios/Runner/PrivacyInfo.xcprivacy`  
4. 替换 App Icon；准备截图与审核说明（模拟对话、无追踪）  
5. 评估口径与人工样例对齐后再考虑 LLM 评分  
6. 仓库名可在 GitHub 改名为 `WorkplaceEQ`（当前复用空仓 `AI-Workplace-Training`）

## 模板来源

iOS 16 / `PrivacyInfo.xcprivacy` 等上架取向参考 [ruancanghui-hub/lessdo](https://github.com/ruancanghui-hub/lessdo)，未复制其产品功能。

## Cursor Apps publish

Host needs `index.html` at the published root. Use folder **`app-web/`** (checked-in Flutter web release build). Rebuild before republishing:

```bash
flutter build web --release
rm -rf app-web && mkdir app-web && cp -a build/web/. app-web/
git add app-web && git commit && git push
```
