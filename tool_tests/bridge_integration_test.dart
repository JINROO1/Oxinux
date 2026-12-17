import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:oxinux/src/rust/api/terminal.dart';
import 'package:oxinux/src/rust/frb_generated.dart';

void main() {
  test('Dart opens a real PTY through the generated Rust bridge', () async {
    final library = File('rust/target/debug/libbk_bridge.so').absolute.path;
    await RustLib.init(externalLibrary: ExternalLibrary.open(library));
    final session = await openTerminal(program: '/bin/sh', rows: 24, cols: 80);
    try {
      await session.resize(rows: 30, cols: 100);
      await session.write(data: utf8.encode("printf 'frb-%s\\n' pty-ok\n"));
      final output = <int>[];
      while (!utf8.decode(output, allowMalformed: true).contains('frb-pty-ok')) {
        final chunk = await session.read(maxBytes: 4096);
        if (chunk.isEmpty) fail('PTY closed before producing the expected output');
        output.addAll(chunk);
        if (output.length > 65536) fail('Unexpected amount of PTY output');
      }
      expect(utf8.decode(output, allowMalformed: true), contains('frb-pty-ok'));
    } finally {
      await session.close();
    }
  }, timeout: const Timeout(Duration(seconds: 30)));
}
