// Copyright (c) 2025 bjorge

import 'package:http/http.dart' as http;

http.Client createPocketbaseHttpClient({bool withCredentials = true}) =>
    http.Client();
