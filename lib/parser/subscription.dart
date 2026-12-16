import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/proxy_server.dart';
import 'link_parser.dart';

class Subscription {
  static Future<List<ProxyServer>> fetch(String url) async {
    final response = await http
        .get(Uri.parse(url), headers: {'User-Agent': 'meov2ray/1.0'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    return decode(response.body);
  }

  static List<ProxyServer> decode(String body) {
    var text = body.trim();

    if (!text.contains('://')) {
      try {
        text = utf8.decode(LinkParser.base64Decode(text));
      } catch (_) {
        // اگر base64 نبود، همان متن خام پردازش می‌شود
      }
    }
    return LinkParser.parseMany(text);
  }
}
