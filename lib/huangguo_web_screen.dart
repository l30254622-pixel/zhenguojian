import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class HuangguoWebScreen extends StatefulWidget {
  const HuangguoWebScreen({super.key});

  static const String homeUrl = 'https://drdrdrrddrdr.github.io/huangguo-web/';

  @override
  State<HuangguoWebScreen> createState() => _HuangguoWebScreenState();
}

class _HuangguoWebScreenState extends State<HuangguoWebScreen> {
  WebViewController? _controller;
  bool _loading = true;
  bool _canGoBack = false;
  String? _error;

  bool get _supportedPlatform => Platform.isAndroid || Platform.isIOS;

  @override
  void initState() {
    super.initState();
    if (!_supportedPlatform) {
      _loading = false;
      return;
    }
    late final WebViewController controller;
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF0D0E12))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _loading = true;
              _error = null;
            });
          },
          onPageFinished: (_) async {
            final back = await controller.canGoBack();
            if (!mounted) return;
            setState(() {
              _loading = false;
              _canGoBack = back;
            });
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame != true || !mounted) return;
            setState(() {
              _loading = false;
              _error = error.description;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(HuangguoWebScreen.homeUrl));
    _controller = controller;
  }

  Future<void> _goBack() async {
    final controller = _controller;
    if (controller == null) return;
    if (await controller.canGoBack()) {
      await controller.goBack();
      final back = await controller.canGoBack();
      if (mounted) setState(() => _canGoBack = back);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_supportedPlatform) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('当前平台不支持内嵌 WebView，请在浏览器打开'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(HuangguoWebScreen.homeUrl),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.open_in_new),
              label: const Text('打开黄果解析站'),
            ),
          ],
        ),
      );
    }

    final controller = _controller!;
    return PopScope(
      canPop: !_canGoBack,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _goBack();
      },
      child: Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  IconButton(
                    tooltip: '后退',
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
                    onPressed: _canGoBack ? _goBack : null,
                  ),
                  IconButton(
                    tooltip: '回到黄果首页',
                    icon: const Icon(Icons.home_outlined, size: 20),
                    onPressed: () => controller.loadRequest(
                      Uri.parse(HuangguoWebScreen.homeUrl),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      '黄果解析站',
                      style: TextStyle(fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    IconButton(
                      tooltip: '刷新',
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      onPressed: () => controller.reload(),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '页面加载失败：$_error',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () => controller.loadRequest(
                              Uri.parse(HuangguoWebScreen.homeUrl),
                            ),
                            child: const Text('重试'),
                          ),
                        ],
                      ),
                    ),
                  )
                : WebViewWidget(controller: controller),
          ),
        ],
      ),
    );
  }
}
