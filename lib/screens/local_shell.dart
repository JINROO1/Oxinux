import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';

import '../src/rust/api/terminal.dart';
import '../src/rust/frb_generated.dart';
import '../theme/bk_theme.dart';

/// A local Android shell for testing the PTY; it is not a Linux distro session.
class BkLocalShell extends StatefulWidget {
  const BkLocalShell({super.key});

  @override
  State<BkLocalShell> createState() => _BkLocalShellState();
}

class _BkLocalShellState extends State<BkLocalShell> {
  static Future<void>? _initialization;
  final Terminal _terminal = Terminal(maxLines: 5000);
  TerminalSession? _session;
  String? _error;
  bool _starting = true;
  bool _disposed = false;
  Future<void> _writes = Future.value();

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      await (_initialization ??= RustLib.init());
      final session =
          await openTerminal(program: '/system/bin/sh', rows: 24, cols: 80);
      if (_disposed) {
        await session.close();
        return;
      }
      _session = session;
      _terminal.onOutput = (text) {
        _writes = _writes
            .then((_) => session.write(data: utf8.encode(text)))
            .catchError((Object error) {
          _showError('No se pudo enviar la entrada.');
        });
      };
      _terminal.onResize = (width, height, pixelWidth, pixelHeight) {
        if (width > 0 && height > 0) {
          session.resize(rows: height, cols: width).catchError((Object error) {
            _showError('No se pudo cambiar el tamaño del terminal.');
          });
        }
      };
      if (_terminal.viewWidth > 0 && _terminal.viewHeight > 0) {
        await session.resize(
            rows: _terminal.viewHeight, cols: _terminal.viewWidth);
      }
      if (_disposed) return;
      setState(() => _starting = false);
      await _readOutput(session);
    } catch (_) {
      _showError('No se pudo iniciar o leer el shell local.');
    }
  }

  Future<void> _readOutput(TerminalSession session) async {
    final bytes = StreamController<List<int>>();
    bytes.stream
        .transform(const Utf8Decoder(allowMalformed: true))
        .listen(_terminal.write);
    try {
      while (!_disposed) {
        final chunk = await session.read(maxBytes: 16384);
        if (chunk.isEmpty) {
          _showError('El shell local terminó.');
          break;
        }
        bytes.add(chunk);
      }
    } finally {
      await bytes.close();
    }
  }

  void _showError(String message) {
    if (!mounted || _disposed) return;
    setState(() {
      _starting = false;
      _error = message;
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _terminal.onOutput = null;
    _terminal.onResize = null;
    final session = _session;
    if (session != null) {
      unawaited(session.close().catchError((Object _) {}));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<BkTokens>()!;
    return Scaffold(
      appBar: AppBar(title: const Text('Shell local de Android')),
      body: SafeArea(
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Sesión local · no es BrowKnow ni proot/chroot'),
          ),
          if (_starting) const LinearProgressIndicator(),
          if (_error != null)
            Padding(padding: const EdgeInsets.all(8), child: Text(_error!)),
          Expanded(
            child: Container(
              color: tokens.seed.terminal,
              child: TerminalView(_terminal, autofocus: true),
            ),
          ),
        ]),
      ),
    );
  }
}
