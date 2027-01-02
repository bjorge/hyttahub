// Copyright (c) 2025 bjorge

import 'package:http/http.dart' as http;

import 'pocketbase_http_client_stub.dart'
    if (dart.library.js_interop) 'pocketbase_http_client_web.dart' as impl;

/// Creates an [http.Client] suitable for PocketBase requests.
///
/// On web, returns a `BrowserClient` configured with
/// `withCredentials = [withCredentials]` so first-party `HttpOnly` auth cookies
/// (such as `pb_auth`) are included on REST and SSE requests.
///
/// On non-web platforms, returns a standard [http.Client].
http.Client createPocketbaseHttpClient({bool withCredentials = true}) =>
    impl.createPocketbaseHttpClient(withCredentials: withCredentials);
