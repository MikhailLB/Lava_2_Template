import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../theme.dart';
import '../widgets/common.dart';

/// Simple in-app browser used to display Privacy Policy / Support pages.
///
/// Designed to be reviewer-proof:
/// * never crashes on a network error / HTTPS error / 4xx / 5xx — instead it
///   shows a friendly retry screen;
/// * the system Back button first navigates back inside the WebView (if it
///   can) and only pops the screen when there's no in-page history;
/// * blocks navigation to non-http(s) schemes that some link tracking pages
///   try to invoke (e.g. `intent://`, `market://`) which can crash the
///   renderer if the target app is not installed.
class WebViewScreen extends StatefulWidget {
  const WebViewScreen({
    super.key,
    required this.title,
    required this.url,
  });

  final String title;
  final String url;

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  double _progress = 0.0;
  String? _error;
  bool _initFailed = false;

  @override
  void initState() {
    super.initState();
    try {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(LavaColors.bgDark)
        ..setNavigationDelegate(NavigationDelegate(
          onProgress: (p) {
            if (!mounted) return;
            setState(() => _progress = p / 100.0);
          },
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() => _error = null);
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() => _progress = 1.0);
          },
          onWebResourceError: (err) {
            // Only surface main-frame errors; ignore noisy sub-resource failures.
            if (!(err.isForMainFrame ?? true)) return;
            if (!mounted) return;
            setState(() => _error = _humanize(err.description));
          },
          onHttpError: (err) {
            // 4xx / 5xx on the main document: show a retry screen.
            final r = err.response;
            if (r == null) return;
            if (!mounted) return;
            setState(() => _error = 'HTTP ${r.statusCode}');
          },
          onNavigationRequest: (req) {
            final scheme = Uri.tryParse(req.url)?.scheme.toLowerCase() ?? '';
            if (scheme == 'http' || scheme == 'https' || scheme == 'about') {
              return NavigationDecision.navigate;
            }
            // Block intent://, market://, mailto:, etc. — they can throw on
            // devices where the target handler isn't installed.
            return NavigationDecision.prevent;
          },
        ))
        ..loadRequest(Uri.parse(widget.url));
    } catch (e, st) {
      // If the WebView platform itself fails to initialize (rare, mostly on
      // odd OEM Android builds), still show a graceful screen with a working
      // back button instead of a black activity.
      debugPrint('WebView init failed: $e\n$st');
      _initFailed = true;
    }
  }

  String _humanize(String raw) {
    if (raw.isEmpty) return 'Network error';
    return raw;
  }

  Future<bool> _onWillPop() async {
    if (_initFailed) return true;
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final pop = await _onWillPop();
        if (pop && mounted) {
          navigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: LavaColors.bgDark,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Row(
                  children: [
                    IconBubble(
                      icon: Icons.arrow_back_rounded,
                      onTap: () async {
                        final navigator = Navigator.of(context);
                        final pop = await _onWillPop();
                        if (pop && mounted) navigator.pop();
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: LavaText.heading(20),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!_initFailed)
                      IconBubble(
                        icon: Icons.refresh_rounded,
                        onTap: () {
                          try {
                            _controller.reload();
                          } catch (_) {/* never throw to UI */}
                        },
                      ),
                  ],
                ),
              ),
              if (_progress < 1.0 && !_initFailed)
                LinearProgressIndicator(
                  value: _progress > 0 ? _progress : null,
                  minHeight: 3,
                  backgroundColor: Colors.black26,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(LavaColors.ember),
                )
              else
                const SizedBox(height: 3),
              Expanded(
                child: _initFailed
                    ? _buildError(message: "WebView is unavailable on this device.")
                    : (_error != null
                        ? _buildError(message: _error)
                        : WebViewWidget(controller: _controller)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError({String? message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 56, color: LavaColors.cream),
            const SizedBox(height: 12),
            Text("Couldn't load the page",
                style: LavaText.heading(18), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              message ?? 'Please check your connection and try again.',
              style: LavaText.body(13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (!_initFailed)
              LavaButton(
                label: 'RETRY',
                icon: Icons.refresh_rounded,
                width: 180,
                height: 52,
                onTap: () {
                  setState(() {
                    _error = null;
                    _progress = 0;
                  });
                  try {
                    _controller.loadRequest(Uri.parse(widget.url));
                  } catch (_) {/* never throw to UI */}
                },
              )
            else
              LavaButton(
                label: 'BACK',
                icon: Icons.arrow_back_rounded,
                width: 180,
                height: 52,
                onTap: () => Navigator.of(context).pop(),
              ),
          ],
        ),
      ),
    );
  }
}
