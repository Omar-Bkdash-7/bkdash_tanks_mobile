import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bkdash_design_system/bkdash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

/// A 1x1 transparent PNG, enough for the real image decoder in widget tests.
final Uint8List _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class _FakeHttpHeaders implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpRequest implements HttpClientRequest {
  _FakeHttpRequest(this.body, {this.statusCode = HttpStatus.ok});

  final List<int> body;
  final int statusCode;

  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _FakeHttpResponse(body, statusCode: statusCode);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpResponse extends Stream<List<int>> implements HttpClientResponse {
  _FakeHttpResponse(this.body, {this.statusCode = HttpStatus.ok});

  final List<int> body;

  @override
  final int statusCode;

  @override
  int get contentLength => body.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(body)
        .listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClient implements HttpClient {
  _FakeHttpClient(this.onGetUrl);

  final Future<HttpClientRequest> Function(Uri url) onGetUrl;

  @override
  bool autoUncompress = false;

  @override
  Future<HttpClientRequest> getUrl(Uri url) => onGetUrl(url);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Installs [client] for `NetworkImage` while [body] runs and clears the
/// painting debug hook before the test body returns (the framework checks it
/// before tear-down callbacks run).
Future<void> _withNetworkClient(_FakeHttpClient client, Future<void> Function() body) async {
  debugNetworkImageHttpClientProvider = () => client;
  try {
    await body();
  } finally {
    debugNetworkImageHttpClientProvider = null;
  }
}

void _clearImageCache() {
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
}

void main() {
  tearDown(_clearImageCache);

  group('BkdItemImage', () {
    testWidgets('shows the quiet placeholder when no picture is available', (tester) async {
      await pumpBkd(tester, const BkdItemImage());

      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      expect(find.byType(BkdShimmer), findsNothing);
      expect(find.byType(RawImage), findsNothing);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(BkdItemImage)), const Size(48, 48));
    });

    testWidgets('honours custom dimensions, radius and fallback icon', (tester) async {
      await pumpBkd(
        tester,
        const BkdItemImage(
          width: 160,
          height: 80,
          borderRadius: 20,
          fallbackIcon: Icons.inventory_2_outlined,
        ),
      );

      expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
      expect(tester.getSize(find.byType(BkdItemImage)), const Size(160, 80));
      expect(
        tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
        BorderRadius.circular(20),
      );
    });

    testWidgets('shimmers while a remote picture is loading', (tester) async {
      final Completer<HttpClientRequest> pending = Completer<HttpClientRequest>();
      final _FakeHttpClient client = _FakeHttpClient((_) => pending.future);

      await _withNetworkClient(client, () async {
        await pumpBkd(
          tester,
          const BkdItemImage(url: 'https://media.test/items/tank.jpg', size: 120),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(BkdShimmer), findsOneWidget);
        expect(find.byType(ShaderMask), findsOneWidget);
        expect(tester.binding.transientCallbackCount, greaterThan(0));
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('rests on a still skeleton when animations are disabled', (tester) async {
      final Completer<HttpClientRequest> pending = Completer<HttpClientRequest>();
      final _FakeHttpClient client = _FakeHttpClient((_) => pending.future);

      await _withNetworkClient(client, () async {
        await pumpBkd(
          tester,
          const BkdItemImage(url: 'https://media.test/items/tank.jpg', size: 120),
          disableAnimations: true,
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(BkdShimmer), findsOneWidget);
        expect(find.byType(ShaderMask), findsNothing);
        expect(tester.binding.transientCallbackCount, 0);
      });
    });

    testWidgets('builds its loading shimmer in both reading directions', (tester) async {
      final Completer<HttpClientRequest> pending = Completer<HttpClientRequest>();
      final _FakeHttpClient client = _FakeHttpClient((_) => pending.future);

      await _withNetworkClient(client, () async {
        for (final Locale locale in <Locale>[ar, en]) {
          await pumpBkd(
            tester,
            const BkdItemImage(url: 'https://media.test/items/tank.jpg', size: 120),
            locale: locale,
          );
          await tester.pump(const Duration(milliseconds: 300));

          final ShaderMask mask = tester.widget(find.byType(ShaderMask));
          final Rect bounds = Offset.zero & tester.getSize(find.byType(ShaderMask));
          expect(mask.shaderCallback(bounds), isA<Shader>(), reason: '$locale');
          expect(tester.takeException(), isNull);
        }
      });
    });

    testWidgets('shows the downloaded picture once its first frame arrives', (tester) async {
      final _FakeHttpClient client = _FakeHttpClient((_) async => _FakeHttpRequest(_tinyPng));

      await _withNetworkClient(client, () async {
        await pumpBkd(
          tester,
          const BkdItemImage(url: 'https://media.test/items/tank.png', size: 120),
        );
        expect(find.byType(BkdShimmer), findsOneWidget);

        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pump();
        await tester.pump();

        expect(find.byType(RawImage), findsOneWidget);
        expect(find.byType(BkdShimmer), findsNothing);
        expect(find.byType(ShaderMask), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('falls back quietly when the network is offline', (tester) async {
      final _FakeHttpClient client = _FakeHttpClient(
        (_) => Future<HttpClientRequest>.error(const SocketException('offline')),
      );

      await _withNetworkClient(client, () async {
        await pumpBkd(
          tester,
          const BkdItemImage(
            url: 'https://media.test/items/tank.png',
            size: 120,
            fallbackIcon: Icons.inventory_2_outlined,
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
        expect(find.byType(ShaderMask), findsNothing);
        expect(find.byType(RawImage), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('falls back quietly when the remote server answers with an error', (tester) async {
      final _FakeHttpClient client = _FakeHttpClient(
        (_) async => _FakeHttpRequest(const <int>[], statusCode: HttpStatus.notFound),
      );

      await _withNetworkClient(client, () async {
        await pumpBkd(
          tester,
          const BkdItemImage(url: 'https://media.test/items/missing.png', size: 64),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.byIcon(Icons.image_outlined), findsOneWidget);
        expect(find.byType(ShaderMask), findsNothing);
        expect(find.byType(RawImage), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('shows local bytes and falls back on bytes that cannot decode', (tester) async {
      await pumpBkd(
        tester,
        BkdItemImage(bytes: _tinyPng, size: 120, semanticLabel: 'Selected tank'),
      );
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(find.byType(RawImage), findsOneWidget);
      expect(find.byType(BkdShimmer), findsNothing);
      expect(tester.takeException(), isNull);

      await pumpBkd(
        tester,
        BkdItemImage(
          bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
          size: 120,
          fallbackIcon: Icons.broken_image_outlined,
        ),
      );
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(find.byType(RawImage), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('labels the picture for screen readers', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      try {
        await pumpBkd(
          tester,
          const BkdItemImage(
            url: 'https://media.test/items/tank.png',
            semanticLabel: '\u062e\u0632\u0627\u0646 \u0645\u064a\u0627\u0647',
          ),
        );

        final SemanticsNode node = tester.getSemantics(
          find.bySemanticsLabel('\u062e\u0632\u0627\u0646 \u0645\u064a\u0627\u0647'),
        );
        expect(node.flagsCollection.isImage, isTrue);
      } finally {
        handle.dispose();
      }
    });
  });
}
