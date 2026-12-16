import 'package:flutter/material.dart';

import '../models/proxy_server.dart';
import '../parser/link_parser.dart';
import '../parser/subscription.dart';
import '../ui/widgets/connect_button.dart';
import '../ui/widgets/server_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<ProxyServer> _servers = [];
  int _selected = -1;
  bool _connected = false;

  ProxyServer? get _selectedServer =>
      (_selected >= 0 && _selected < _servers.length)
          ? _servers[_selected]
          : null;

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _toggleConnection() {
    if (_selectedServer == null) {
      _showSnack('ابتدا یک سرور انتخاب کنید');
      return;
    }
    setState(() => _connected = !_connected);
    // مرحله دوم: اتصال واقعی از طریق sing-box
  }

  void _removeAt(int index) {
    setState(() {
      _servers.removeAt(index);
      if (_servers.isEmpty || _selected == index) {
        _selected = -1;
        _connected = false;
      } else if (_selected > index) {
        _selected--;
      }
    });
  }

  Future<void> _openAddSheet() async {
    final added = await showModalBottomSheet<List<ProxyServer>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddServerSheet(),
    );

    if (added != null && added.isNotEmpty) {
      setState(() {
        _servers.addAll(added);
        if (_selected < 0) _selected = 0;
      });
      _showSnack('${added.length} سرور اضافه شد');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _selectedServer;

    final statusText = _connected
        ? 'متصل به ${selected?.name ?? ''}'
        : _servers.isEmpty
            ? 'هنوز سروری اضافه نشده'
            : 'آماده اتصال';

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              scheme.primaryContainer.withValues(alpha: 0.6),
              scheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                centerTitle: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                title: Text(
                  'meov2ray',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      ConnectButton(
                        connected: _connected,
                        onTap: _toggleConnection,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        statusText,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_servers.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.dns_outlined,
                          size: 64,
                          color: scheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'لینک سرور یا اشتراک را اضافه کنید',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  sliver: SliverList.builder(
                    itemCount: _servers.length,
                    itemBuilder: (context, i) {
                      final server = _servers[i];
                      return ServerCard(
                        server: server,
                        selected: i == _selected,
                        onTap: () => setState(() => _selected = i),
                        onDelete: () => _removeAt(i),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('افزودن سرور'),
      ),
    );
  }
}

class _AddServerSheet extends StatefulWidget {
  const _AddServerSheet();

  @override
  State<_AddServerSheet> createState() => _AddServerSheetState();
}

class _AddServerSheetState extends State<_AddServerSheet> {
  final _controller = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final input = _controller.text.trim();
    if (input.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      List<ProxyServer> found;
      if (input.startsWith('http://') || input.startsWith('https://')) {
        found = await Subscription.fetch(input);
      } else {
        final single = LinkParser.parse(input);
        found = single == null ? <ProxyServer>[] : <ProxyServer>[single];
      }

      if (!mounted) return;

      if (found.isEmpty) {
        setState(() {
          _loading = false;
          _error = 'هیچ سروری پیدا نشد';
        });
        return;
      }
      Navigator.pop(context, found);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'خطا در وارد کردن: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'افزودن سرور',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'لینک تک‌سرور یا آدرس اشتراک را وارد کنید',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'vless://... یا https://...',
              errorText: _error,
              prefixIcon: const Icon(Icons.link_rounded),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _loading ? null : _submit,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_rounded),
              label: const Text('افزودن'),
            ),
          ),
        ],
      ),
    );
  }
}
