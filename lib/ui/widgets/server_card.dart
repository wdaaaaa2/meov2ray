import 'package:flutter/material.dart';

import '../../models/proxy_server.dart';

class ServerCard extends StatelessWidget {
  final ProxyServer server;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ServerCard({
    super.key,
    required this.server,
    required this.selected,
    required this.onTap,
    required this.onDelete,
  });

  Color _accent(ColorScheme scheme) {
    switch (server.protocol) {
      case 'vmess':
        return scheme.primary;
      case 'vless':
        return scheme.tertiary;
      case 'trojan':
        return scheme.secondary;
      case 'shadowsocks':
        return scheme.inversePrimary;
      default:
        return scheme.outline;
    }
  }

  String get _badge {
    switch (server.protocol) {
      case 'shadowsocks':
        return 'SS';
      case 'hysteria2':
        return 'HY';
      default:
        return server.protocol.substring(0, 2).toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = _accent(scheme);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: selected
            ? accent.withValues(alpha: 0.14)
            : scheme.surfaceContainerHigh,
        border: Border.all(
          color: selected ? accent : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.18),
                  ),
                  child: Text(
                    _badge,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        server.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: accent.withValues(alpha: 0.2),
                            ),
                            child: Text(
                              server.protocol,
                              style: TextStyle(
                                color: accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${server.host}:${server.port}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, color: accent)
                else
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: onDelete,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
