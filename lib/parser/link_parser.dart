import 'dart:convert';

import '../models/proxy_server.dart';

class LinkParser {
  static ProxyServer? parse(String link) {
    final trimmed = link.trim();
    if (!trimmed.contains('://')) return null;
    final scheme = trimmed.substring(0, trimmed.indexOf('://')).toLowerCase();

    try {
      switch (scheme) {
        case 'vmess':
          return _parseVmess(trimmed);
        case 'ss':
          return _parseShadowsocks(trimmed);
        case 'vless':
          return _parseUriBased(trimmed, 'vless');
        case 'trojan':
          return _parseUriBased(trimmed, 'trojan');
        case 'hysteria2':
        case 'hy2':
          return _parseUriBased(trimmed, 'hysteria2');
        case 'tuic':
          return _parseUriBased(trimmed, 'tuic');
        default:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  static List<ProxyServer> parseMany(String text) {
    return text
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map(parse)
        .whereType<ProxyServer>()
        .toList();
  }

  static List<int> base64Decode(String input) {
    var s = input.trim().replaceAll('-', '+').replaceAll('_', '/');
    while (s.length % 4 != 0) {
      s += '=';
    }
    return base64.decode(s);
  }

  static ProxyServer _parseVmess(String link) {
    final body = link.substring('vmess://'.length);
    final json = jsonDecode(utf8.decode(base64Decode(body)))
        as Map<String, dynamic>;

    final host = json['add'].toString();
    final port = int.parse(json['port'].toString());

    return ProxyServer(
      name: (json['ps'] ?? '$host:$port').toString(),
      protocol: 'vmess',
      host: host,
      port: port,
      options: {
        'id': json['id'],
        'aid': json['aid'] ?? 0,
        'scy': json['scy'] ?? 'auto',
        'net': json['net'] ?? 'tcp',
        'type': json['type'],
        'host': json['host'],
        'path': json['path'],
        'tls': json['tls'],
        'sni': json['sni'],
        'alpn': json['alpn'],
        'fp': json['fp'],
      },
      raw: link,
    );
  }

  static ProxyServer _parseShadowsocks(String link) {
    final body = link.substring('ss://'.length);

    final hashIndex = body.indexOf('#');
    final name = hashIndex >= 0
        ? Uri.decodeComponent(body.substring(hashIndex + 1))
        : null;
    var main = hashIndex >= 0 ? body.substring(0, hashIndex) : body;

    var query = '';
    final queryIndex = main.indexOf('?');
    if (queryIndex >= 0) {
      query = main.substring(queryIndex + 1);
      main = main.substring(0, queryIndex);
    }

    String userinfo;
    String hostPort;
    final at = main.lastIndexOf('@');

    if (at >= 0) {
      userinfo = main.substring(0, at);
      hostPort = main.substring(at + 1);
      if (!userinfo.contains(':')) {
        userinfo = utf8.decode(base64Decode(userinfo));
      }
    } else {
      final decoded = utf8.decode(base64Decode(main));
      final decodedAt = decoded.lastIndexOf('@');
      userinfo = decoded.substring(0, decodedAt);
      hostPort = decoded.substring(decodedAt + 1);
    }

    final colon = userinfo.indexOf(':');
    final method = userinfo.substring(0, colon);
    final password = Uri.decodeComponent(userinfo.substring(colon + 1));

    final hp = _splitHostPort(hostPort);

    return ProxyServer(
      name: name ?? '${hp.$1}:${hp.$2}',
      protocol: 'shadowsocks',
      host: hp.$1,
      port: hp.$2,
      options: {
        'method': method,
        'password': password,
        'query': query,
      },
      raw: link,
    );
  }

  static ProxyServer _parseUriBased(String link, String protocol) {
    final uri = Uri.parse(link);
    final host = uri.host;
    final port = uri.hasPort ? uri.port : 443;
    final name = uri.fragment.isNotEmpty
        ? Uri.decodeComponent(uri.fragment)
        : '$host:$port';

    return ProxyServer(
      name: name,
      protocol: protocol,
      host: host,
      port: port,
      options: {
        ...uri.queryParameters,
        'userinfo': uri.userInfo,
      },
      raw: link,
    );
  }

  static (String, int) _splitHostPort(String s) {
    final idx = s.lastIndexOf(':');
    var host = s.substring(0, idx);
    if (host.startsWith('[') && host.endsWith(']')) {
      host = host.substring(1, host.length - 1);
    }
    return (host, int.parse(s.substring(idx + 1)));
  }
}
