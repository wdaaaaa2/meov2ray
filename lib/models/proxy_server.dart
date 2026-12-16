class ProxyServer {
  final String name;
  final String protocol;
  final String host;
  final int port;
  final Map<String, dynamic> options;
  final String raw;

  const ProxyServer({
    required this.name,
    required this.protocol,
    required this.host,
    required this.port,
    required this.options,
    required this.raw,
  });
}
