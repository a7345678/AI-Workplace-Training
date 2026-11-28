import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../data/app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          return ListView(
            children: [
              ListTile(
                title: const Text('应用名称'),
                subtitle: Text(WorkplaceEqApp.displayName),
              ),
              ListTile(
                title: const Text('Bundle ID'),
                subtitle: Text(WorkplaceEqApp.bundleId),
                trailing: IconButton(
                  icon: const Icon(Icons.copy_outlined),
                  onPressed: () async {
                    await Clipboard.setData(
                      const ClipboardData(text: WorkplaceEqApp.bundleId),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('已复制 Bundle ID')),
                      );
                    }
                  },
                ),
              ),
              SwitchListTile(
                title: const Text('练习中框架提示'),
                subtitle: const Text('事实-影响-诉求 / NVC；使用次数计入复盘'),
                value: settings.hintsEnabled,
                onChanged: settings.setHintsEnabled,
              ),
              ListTile(
                title: const Text('角色引擎'),
                subtitle: Text(
                  AppSettings.hasCompileTimeApiKey
                      ? '已编译入 OPENAI_API_KEY → 优先走 LLM（失败回退 mock）'
                      : '当前为本地 mock 引擎。接入真模型：\nflutter run --dart-define=OPENAI_API_KEY=...',
                ),
                isThreeLine: true,
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('隐私政策 URL 占位'),
                subtitle: Text(WorkplaceEqApp.privacyPolicyUrl),
                onTap: () async {
                  await Clipboard.setData(
                    const ClipboardData(text: WorkplaceEqApp.privacyPolicyUrl),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已复制隐私政策占位 URL')),
                    );
                  }
                },
              ),
              const ListTile(
                title: Text('版本'),
                subtitle: Text('1.0.0+1 MVP'),
              ),
            ],
          );
        },
      ),
    );
  }
}
