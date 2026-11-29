import 'package:flutter/material.dart';

/// In-app privacy policy — no third-party placeholder URL.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('隐私政策')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Workplace EQ 隐私说明', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Text(
            '本应用为职场沟通练习沙盒。当前 Web / 发布版使用本地 mock 对话与评估，练习内容在你的设备/浏览器会话中处理。',
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
          const SizedBox(height: 12),
          Text(
            '我们不要求账号登录，不向第三方发送对话内容或 API 密钥。设置中的引擎说明仅描述运行方式。',
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
          const SizedBox(height: 12),
          Text(
            '若后续接入真实大模型，将通过服务端代理并另行更新本说明；不会在浏览器包中嵌入密钥。',
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
          const SizedBox(height: 12),
          Text(
            '如有问题，请通过应用发布者在 GitHub / Cursor 的联系方式反馈。',
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}
