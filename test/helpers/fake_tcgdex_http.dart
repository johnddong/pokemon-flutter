import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _onePixelPng = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49,
  0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06,
  0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44,
  0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01, 0x0D,
  0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42,
  0x60, 0x82,
];

class FakeTcgdexHttpOverrides extends HttpOverrides {
  FakeTcgdexHttpOverrides(this.routes);

  final Map<String, Object> routes;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _FakeHttpClient(routes);
  }
}

class _FakeHttpClient implements HttpClient {
  _FakeHttpClient(this.routes);

  final Map<String, Object> routes;

  @override
  bool autoUncompress = true;

  @override
  Duration idleTimeout = const Duration(seconds: 15);

  @override
  Future<HttpClientRequest> getUrl(Uri url) async =>
      _FakeHttpClientRequest(url, routes);

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    return _FakeHttpClientRequest(url, routes);
  }

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientRequest implements HttpClientRequest {
  _FakeHttpClientRequest(this.uri, this.routes);

  @override
  final Uri uri;
  final Map<String, Object> routes;
  final _FakeHttpHeaders _headers = _FakeHttpHeaders();
  final Completer<HttpClientResponse> _done = Completer<HttpClientResponse>();

  @override
  Encoding encoding = utf8;

  @override
  bool bufferOutput = true;

  @override
  int contentLength = -1;

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  bool persistentConnection = true;

  @override
  HttpHeaders get headers => _headers;

  @override
  Future<HttpClientResponse> get done => _done.future;

  @override
  Future<HttpClientResponse> close() async {
    final response = _responseFor(uri, routes);
    if (!_done.isCompleted) {
      _done.complete(response);
    }
    return response;
  }

  @override
  Future addStream(Stream<List<int>> stream) => stream.drain<void>();

  @override
  Future flush() async {}

  @override
  void add(List<int> data) {}

  @override
  void write(Object? object) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpHeaders implements HttpHeaders {
  final Map<String, List<String>> _values = {};

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    _values.putIfAbsent(name.toLowerCase(), () => []).add('$value');
  }

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _values[name.toLowerCase()] = ['$value'];
  }

  @override
  List<String>? operator [](String name) => _values[name.toLowerCase()];

  @override
  String? value(String name) => _values[name.toLowerCase()]?.join(',');

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _values.forEach(action);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _FakeHttpClientResponse(this._bytes, this.statusCode);

  final List<int> _bytes;

  @override
  final int statusCode;

  @override
  int get contentLength => _bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  String get reasonPhrase => statusCode == 200 ? 'OK' : 'Not Found';

  @override
  HttpHeaders get headers => _FakeHttpHeaders();

  @override
  bool get isRedirect => false;

  @override
  bool get persistentConnection => false;

  @override
  List<RedirectInfo> get redirects => const [];

  @override
  List<Cookie> get cookies => const [];

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_bytes]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

HttpClientResponse _responseFor(Uri uri, Map<String, Object> routes) {
  final key = '${uri.host}${uri.path}';
  final body = routes[key];
  if (body is Map<String, dynamic> || body is List) {
    return _FakeHttpClientResponse(utf8.encode(jsonEncode(body)), 200);
  }
  if (uri.host.contains('assets.tcgdex.net')) {
    return _FakeHttpClientResponse(_onePixelPng, 200);
  }
  return _FakeHttpClientResponse(utf8.encode('not found'), 404);
}

Map<String, Object> mixedImageSetRoutes() {
  return {
    'api.tcgdex.net/v2/en/series/sv': {
      'id': 'sv',
      'name': 'Scarlet & Violet',
      'sets': [
        {
          'id': 'svp',
          'name': 'SVP Black Star Promos',
          'cardCount': {'official': 2, 'total': 2},
        },
      ],
    },
    'api.tcgdex.net/v2/en/sets/svp': {
      'id': 'svp',
      'name': 'SVP Black Star Promos',
      'cardCount': {'official': 2, 'total': 2},
      'releaseDate': '2023-03-31',
      'cards': [
        {
          'id': 'svp-101',
          'localId': '101',
          'name': 'Pikachu',
          'image': 'https://assets.tcgdex.net/en/sv/svp/101',
        },
        {'id': 'svp-102', 'localId': '102', 'name': 'Oddish'},
      ],
    },
  };
}
