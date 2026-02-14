import 'dart:html' as html;

bool get webNotificationsSupported => true;

Future<bool> requestWebNotificationPermission() async {
  try {
    final permission = await html.Notification.requestPermission();
    return permission == 'granted';
  } catch (_) {
    return false;
  }
}

Future<void> showWebNotification({required String title, required String body, String? icon}) async {
  try {
    if (html.Notification.permission != 'granted') {
      await requestWebNotificationPermission();
    }
    if (html.Notification.permission == 'granted') {
      html.Notification(title, body: body, icon: icon ?? '/icons/Icon-192.png');
    }
  } catch (_) {}
}
