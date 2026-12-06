# Testing kit (`packages/testing`)

A `dev_dependency` for both apps and every package: fakes, fixtures and builders
that make a test deterministic. No production code imports it — the boundary
check enforces that.

```yaml
dev_dependencies:
  bkdash_testing:
    path: ../../packages/testing
```

## What is in it

### `FakeClock`

A `Clock` a test moves by hand. Starts at `2026-01-01T00:00Z` unless you say
otherwise.

```dart
final clock = FakeClock(DateTime.utc(2026, 12, 1, 12));
final recent = clock.before(const Duration(minutes: 5)); // an order timestamp
clock.advance(const Duration(hours: 1));                 // rate expired
clock.setTo(DateTime.utc(2027, 1, 1));                   // a new business year
```

`before`/`after` do not move the clock; they build the instants around "now" that
a screen keeps needing.

### Fixed ids

```dart
final ids = fixedIds(count: 3);        // 00000000-0000-4000-8000-000000000001 …
final lines = sequentialIds(3, prefix: 'line'); // line-1, line-2, line-3
```

A generator that runs out throws `StateError`, so a test that expected two ids
and built three fails instead of silently reusing one.

### `RecordingLogger`

Keeps every record, so a test can assert the level, the message, the fields and
the support code — and, wrapped in `RedactingLogger`, that no secret reached the
sink:

```dart
final sink = RecordingLogger();
final logger = RedactingLogger(inner: sink);

await repository.save(order);

expect(sink.has(LogLevel.error), isFalse);
expect(sink.single.correlationId, 'c-1');
```

### Paging

```dart
pagedOf([1, 2, 3]);                       // total defaults to the items
pagedJson(itemsKey: 'orders', items: []); // the API envelope
FakePagedSource(all, limit: 20)           // a fake list endpoint
  ..page(offset: 40)
  ..allPages();                           // and it counts requests
```

`FakePagedSource` slices a list the way the router does — a short last page, an
offset past the end clamped instead of throwing — so a "load more" controller is
exercised for real, and `requests` proves it did not refetch what it had.

### Failures

```dart
sampleFailures           // one of every AppFailure kind, for exhaustive UI states
sampleFailuresWithSupport // the same, with a correlationId to show
errorEnvelope(code: 'insufficient_stock') // the contract's {code, message, correlationId}
```

A screen test walks `sampleFailures` instead of picking two cases and hoping the
rest render.

### Mock Dio adapter

`MockDioAdapter` replaces the socket, not Dio: interceptors, status validation,
decoding and `DioException` mapping still run, so a client or repository test
exercises the same path production does.

```dart
final adapter = MockDioAdapter.json({'ok': true});
final dio = Dio(BaseOptions(baseUrl: 'https://api.example'))
  ..httpClientAdapter = adapter;

await client.load();

expect(adapter.requests.single.path, '/v1/config');
```

Use a handler when the answer depends on the request, and `jsonResponse` to
build the body:

```dart
final adapter = MockDioAdapter(
  (request) => jsonResponse(
    {'path': request.path},
    statusCode: request.path == '/missing' ? 404 : 200,
  ),
);
```

`requests` is a snapshot; `clearRequests()` starts a second phase without
throwing away a list a test is still holding.

### Money fixtures

The golden vectors the backend produced (see
`packages/money/test/fixtures/money-vectors.json`) as Dart constants, plus
helpers on the deployment's currency pair:

```dart
final money = MoneyFixtures();
money.usd('1250.5').toApiString();  // '1250.50'
money.vectors.lineTotal;            // the backend's own cases
```

`packages/testing/lib/src/fixtures/money_vectors.g.dart` is generated:

```bash
dart run tool/gen_money_fixtures.dart          # regenerate
dart run tool/gen_money_fixtures.dart --check  # CI does this
```

To change the numbers, regenerate the JSON from a compiled backend checkout
(`tool/gen_money_vectors.mjs`), then this file — never edit it by hand.

### OpenAPI example fixtures

`openapi_examples.g.dart` carries every request, response and schema example
from the pinned contract as a typed DTO and its raw payload:

```dart
for (final fixture in openApiExampleFixtures) {
  final dto = fixture.decode(fixture.payload);
  // fixture.operationId, fixture.direction, fixture.source
}
```

It is generated from `contracts/openapi.json`, never edited:

```bash
dart run tool/gen_api_fixtures.dart          # regenerate
dart run tool/gen_api_fixtures.dart --check  # CI does this
```

## Rules

1. **No real time, no real randomness.** `DateTime.now()` and `Random.secure()`
   create a test that fails on another machine or at midnight.
2. **No sleeps.** Wait for the condition the code produces, not for a duration.
3. **Fixtures are backend artefacts.** A vector is regenerated from the server;
   if it disagrees with the app, the app is wrong until proven otherwise.

## Not in the kit yet

The P1.7 items that needed a later dependency were re-scoped on 2026-12-02 to
the task that supplies it; that task carries the follow-up so the work is not
lost:

| Missing | Owner | Needs |
|---|---|---|
| `pumpApp` (providers, locale, direction, text scale) | P2.2, extended in P2.4 | the Dio/config provider graph, then session overrides |
| Golden helpers (ar/en × light/dark × 1.0/1.3) | P2.5 | design-system components and the bundled font; see the decision below |
| In-memory secure storage | P2.4 | the real `bkdash_auth` secure store to sit beside |
| `integration_test` harness with role-based login | P0.9 | staging deployment, seeded accounts and deterministic OTP retrieval |

### Golden library decision

Use Flutter's built-in `matchesGoldenFile` with `flutter test --update-goldens`.
`golden_toolkit` is discontinued, and `alchemist`'s value is its font loading and
CI-tagging, which the built-in runner now covers with `--tags`. Arabic text
needs a font that is bundled with the test, which is exactly the work P2.5 does
when the first component exists — a golden of the empty app proves nothing.

**The bytes belong to one platform.** The same tree rendered by Windows and by
Linux Skia produces different PNGs, so the committed images are the Linux ones
the CI runner produces. Regenerate them with the `ci.yml` workflow (Actions →
run workflow → `update_goldens`), then download the `goldens` artifact over
`packages/design_system/test/goldens`. Locally, `flutter test` still builds and
lays out every sheet on any host — a overflow or an exception fails — but only
the Linux run compares pixels; elsewhere the test name carries `(layout only)`.
Do not "fix" a golden by regenerating it on a laptop: the artifact is the only
sanctioned source.

Two things in the test provide determinism rather than depend on the host: the
IBM Plex faces and the Material icon font are files under the package (the
latter under `test/assets`, with its licence), not lookups in the SDK cache —
the Linux SDK has no `artifacts/material_fonts`, and a missing icon font makes
every icon a box.
