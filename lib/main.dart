import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

void main() {
  if (WebViewPlatform.instance == null) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      WebViewPlatform.instance = AndroidWebViewPlatform();
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      WebViewPlatform.instance = WebKitWebViewPlatform();
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
        home: Scaffold(
          body: SafeArea(child: MyWebView()),
        ));
  }
}

class MyWebView extends StatefulWidget {
  const MyWebView({super.key});

  @override
  State<MyWebView> createState() => _MyWebViewState();
}

class _MyWebViewState extends State<MyWebView> {
  late final WebViewController controller;
  String url = "https://gifts.gogreenup.net/greenup-wall/";

  String GreenupSecret = "05e98782776b44acb34d7f59d417f89b";
  String GreenupAppId = "T801001";
  String GreenupPlacementId = "T801001G05";
  String GreenupUserId = "99999999";

  Future<void> _launchUrl(Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $uri');
    }
  }

  @override
  void initState() {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('initUser', onMessageReceived: (message) {
        if (jsonDecode(message.message)["init"] == "init") {
          int time = DateTime.now().millisecondsSinceEpoch;
          Map<String, dynamic> userData = {
            "appId": GreenupAppId,
            "userId": GreenupUserId,
            "time": time,
            "countryCode": "CN",
            "language": "en",
            "extra": "",
            "placementId": GreenupPlacementId
          };

          var sortedKeys = userData.keys.toList()..sort();

          StringBuffer buffer = StringBuffer();
          for (var key in sortedKeys) {
            buffer.write('$key=${userData[key]}&');
          }

          String concatenatedString = buffer.toString().substring(0, buffer.length - 1) + GreenupSecret;

          print("print json data $concatenatedString");

          var bytes = utf8.encode(concatenatedString); // 将字符串转换为字节数组
          var md5Digest = md5.convert(bytes); // 执行 MD5 加密
          String md5String = md5Digest.toString(); // 获取 MD5 字符串

          userData["sign"] = md5String;

          print(md5String);
          print("print json data ${json.encode(userData)}");

          controller.runJavaScript('flutterInitUserResponse(${json.encode(userData)});');
        }
      })
      ..addJavaScriptChannel('openBrowser', onMessageReceived: (message) {
        print("demo openBrowser ${jsonDecode(message.message)["openUrl"]}");
        String url = jsonDecode(message.message)["openUrl"];
        _launchUrl(Uri.parse(url));
      })
      ..addJavaScriptChannel('closePage', onMessageReceived: (message) {
        print("demo closePage ${jsonDecode(message.message)["page"]}");
      })
      ..loadRequest(Uri.parse(url));

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: WebViewWidget(controller: controller),
    );
  }
}
