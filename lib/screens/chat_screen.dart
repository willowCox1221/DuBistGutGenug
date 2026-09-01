import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

const String _chatbotUrl =
    'https://chatwith.tools/embed/308658b4-34f1-4ea1-8a0b-ea556327d9d4'
    '?display=popup';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final WebViewController _webViewController;

  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;

            setState(() {
              _isLoading = true;
              _hasError = false;
            });
          },
          onPageFinished: (_) {
            if (!mounted) return;

            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (error) {
            if (!mounted) return;

            setState(() {
              _isLoading = false;
              _hasError = true;
            });

            debugPrint(
              'WebView error: ${error.description}',
            );
          },
        ),
      )
      ..loadRequest(Uri.parse(_chatbotUrl));
  }

  Future<void> _reload() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    await _webViewController.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Out of the Box'),
      ),
      body: Stack(
        children: [
          WebViewWidget(
            controller: _webViewController,
          ),

          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),

          if (_hasError)
            Center(
              child: FilledButton.icon(
                onPressed: _reload,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ),
        ],
      ),
    );
  }
}