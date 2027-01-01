import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../import/timetable_parser.dart';
import '../l10n/strings.dart';
import '../store/app_store.dart';
import '../widgets/cards.dart';
import '../widgets/palette.dart';
import 'import_review_page.dart';

Future<void> openImportPage(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (_) => const ImportPage(),
      ),
    );

/// 補上 `https://` 並檢查網址，不正確時回傳 null。
Uri? schoolUri(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty || trimmed.contains(RegExp(r'\s'))) return null;
  final uri = Uri.tryParse(
    trimmed.contains('://') ? trimmed : 'https://$trimmed',
  );
  if (uri == null || uri.host.isEmpty) return null;
  return uri.isScheme('http') || uri.isScheme('https') ? uri : null;
}

/// 取得網頁和裡面每個同網站框架的 HTML。只讀取，不改動網頁。
const _collectPages = '''
(function () {
  function collect(w) {
    var pages = [];
    try {
      pages.push(w.document.documentElement.outerHTML);
      for (var i = 0; i < w.frames.length; i++) {
        pages = pages.concat(collect(w.frames[i]));
      }
    } catch (e) {}
    return pages;
  }
  return JSON.stringify(collect(window));
})()
''';

/// 解開 WebView 傳回的結果。Android 會多包一層 JSON 字串。
List<String> decodePages(Object result) {
  Object? value = result;
  for (var i = 0; i < 2 && value is String; i++) {
    value = jsonDecode(value);
  }
  return (value! as List).cast<String>();
}

/// 打開學校的教務系統，讓使用者自己登入，再從課表頁面讀出課程。
class ImportPage extends StatefulWidget {
  const ImportPage({super.key});

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  final _url = TextEditingController();
  WebViewController? _web;
  Uri? _current;
  bool _loading = false;
  bool _failed = false;
  bool _importing = false;
  bool _ready = false;

  /// 使用者沒有寫明 https 時，連不上就改試一次 http。很多校內系統只有 http。
  Uri? _httpFallback;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    _url.text = AppScope.of(context).importUrl;
  }

  @override
  void dispose() {
    _url.dispose();
    // 不留下教務系統的登入狀態和快取。
    if (_web case final web?) {
      WebViewCookieManager().clearCookies().ignore();
      web.clearLocalStorage().ignore();
      web.clearCache().ignore();
    }
    super.dispose();
  }

  void _alert(String title, [String? body]) {
    final strings = Strings.of(context);
    showCupertinoDialog<void>(
      context: context,
      builder: (dialog) => CupertinoAlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(dialog),
            child: Text(strings.ok),
          ),
        ],
      ),
    );
  }

  void _open() {
    final uri = schoolUri(_url.text);
    if (uri == null) {
      _alert(Strings.of(context).invalidUrl);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    AppScope.of(context).setImportUrl(_url.text.trim());
    _httpFallback = _url.text.contains('://')
        ? null
        : uri.replace(scheme: 'http');
    final web = _web ?? _createWebView();
    setState(() {
      _web = web;
      _current = uri;
      _loading = true;
      _failed = false;
    });
    web.loadRequest(uri);
  }

  WebViewController _createWebView() => WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        // 只在網頁裡瀏覽，不打開其他 app。
        onNavigationRequest: (request) =>
            request.url.startsWith(RegExp('https?:|about:'))
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
        onPageStarted: (url) => _update(() {
          _loading = true;
          _failed = false;
          _current = Uri.tryParse(url);
        }),
        onPageFinished: (_) => _update(() => _loading = false),
        onUrlChange: (change) => _update(() {
          if (change.url case final url?) _current = Uri.tryParse(url);
        }),
        onWebResourceError: (error) {
          if (error.isForMainFrame != true) return;
          final fallback = _httpFallback;
          _httpFallback = null;
          if (fallback != null) {
            _web?.loadRequest(fallback);
          } else {
            _update(() {
              _loading = false;
              _failed = true;
            });
          }
        },
      ),
    )
    // 教務系統常用網頁對話框顯示「密碼錯誤」之類的訊息。
    ..setOnJavaScriptAlertDialog((request) async {
      if (mounted) _alert(request.message);
    })
    ..setOnJavaScriptConfirmDialog((request) async {
      if (!mounted) return false;
      final strings = Strings.of(context);
      final answer = await showCupertinoDialog<bool>(
        context: context,
        builder: (dialog) => CupertinoAlertDialog(
          content: Text(request.message),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(strings.cancel),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(strings.ok),
            ),
          ],
        ),
      );
      return answer ?? false;
    });

  void _update(VoidCallback change) {
    if (mounted) setState(change);
  }

  Future<void> _import() async {
    final strings = Strings.of(context);
    setState(() => _importing = true);
    var found = const <ParsedCourse>[];
    try {
      final result = await _web!.runJavaScriptReturningResult(_collectPages);
      found = parseTimetable(decodePages(result));
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
    }
    if (!mounted) return;
    setState(() => _importing = false);
    if (found.isEmpty) {
      _alert(strings.nothingFound, strings.nothingFoundBody);
      return;
    }
    final imported = await Navigator.of(context).push(
      CupertinoPageRoute<bool>(builder: (_) => ImportReviewPage(found: found)),
    );
    if (imported == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final web = _web;
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        transitionBetweenRoutes: false,
        automaticallyImplyLeading: false,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(strings.close),
        ),
        middle: Text(strings.importTitle),
        trailing: web == null
            ? null
            : CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () async {
                  if (await web.canGoBack()) await web.goBack();
                },
                child: Icon(
                  CupertinoIcons.chevron_back,
                  semanticLabel: strings.back,
                ),
              ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoTextField(
                      controller: _url,
                      placeholder: strings.schoolUrl,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.go,
                      autocorrect: false,
                      enableSuggestions: false,
                      clearButtonMode: OverlayVisibilityMode.editing,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Palette.card.resolveFrom(context),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(12),
                        ),
                      ),
                      onSubmitted: (_) => _open(),
                    ),
                  ),
                  CupertinoButton(
                    padding: const EdgeInsets.only(left: 12),
                    onPressed: _open,
                    child: Text(strings.open),
                  ),
                ],
              ),
            ),
            if (_current?.isScheme('http') ?? false)
              _Notice(icon: CupertinoIcons.lock_open, text: strings.insecure),
            Expanded(
              child: web == null
                  ? const _Guide()
                  : _failed
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          strings.pageFailed,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : Stack(
                      children: [
                        WebViewWidget(controller: web),
                        if (_loading)
                          const Center(child: CupertinoActivityIndicator()),
                      ],
                    ),
            ),
            if (web != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox(
                  width: double.infinity,
                  child: PillButton(
                    label: strings.importThisPage,
                    onPressed: _loading || _failed || _importing
                        ? null
                        : _import,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 還沒打開網頁前的說明。
class _Guide extends StatelessWidget {
  const _Guide();

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        Text(
          strings.importSteps,
          style: TextStyle(
            fontSize: 17,
            height: 1.6,
            letterSpacing: 0,
            color: Palette.label.resolveFrom(context),
          ),
        ),
        const SizedBox(height: 16),
        _Notice(icon: CupertinoIcons.lock, text: strings.importPrivacy),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Palette.secondaryLabel.resolveFrom(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                letterSpacing: 0,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
