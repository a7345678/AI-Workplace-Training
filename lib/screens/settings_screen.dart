import 'package:flutter/foundation.dart';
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
                  kIsWeb
                      ? 'Web / 发布版固定使用本地 mock 引擎（不嵌入 API 密钥）。'
                      : (AppSettings.hasCompileTimeApiKey
                          ? '原生构建已启用 LLM（非 Web）。密钥仅用于本机/桌面，不会打进 Web 包。'
                          : '当前为本地 mock 引擎。真模型仅限原生：flutter run（非 web）并传入 dart-define。'),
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
