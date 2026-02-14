import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

Stream<String> createSseStream(String url, String token) async* {
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(url));
    request.headers.set('Authorization', 'Bearer $token');
    request.headers.set('Accept', 'text/event-stream');

    final response = await request.close();
    if (response.statusCode != 200) {
      throw Exception('SSE connection failed: ${response.statusCode}');
    }

    debugPrint('[SSE-IO] Connected');

    await for (final line in response.transform(utf8.decoder).transform(const LineSplitter())) {
      if (line.startsWith('data:')) {
        final rawData = line.substring(5).trim();
        if (rawData.isNotEmpty) {
          yield rawData;
        }
      }
    }
  } catch (e) {
    debugPrint('[SSE-IO] Error: $e');
    rethrow;
  }
}
