import 'dart:async';
import 'dart:html' as html;
import 'package:flutter/foundation.dart';

Stream<String> createSseStream(String url, String token) {
  final controller = StreamController<String>();

  final sseUrl = url.contains('?')
      ? '$url&authorization=${Uri.encodeComponent(token)}'
      : '$url?authorization=${Uri.encodeComponent(token)}';

  final eventSource = html.EventSource(sseUrl, withCredentials: true);

  eventSource.onOpen.listen((_) {
    debugPrint('[SSE-Web] Connected via EventSource');
  });

  eventSource.onMessage.listen((event) {
    final data = event.data?.toString() ?? '';
    if (data.isNotEmpty) {
      controller.add(data);
    }
  });

  eventSource.onError.listen((_) {
    debugPrint('[SSE-Web] Error, closing stream');
    eventSource.close();
    if (!controller.isClosed) {
      controller.addError(Exception('SSE connection error'));
      controller.close();
    }
  });

  controller.onCancel = () {
    eventSource.close();
    debugPrint('[SSE-Web] Stream cancelled, EventSource closed');
  };

  return controller.stream;
}
