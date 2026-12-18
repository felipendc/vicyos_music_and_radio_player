import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

Widget iconAndText({required Widget icon, required String text}) {
  return Column(
    children: [
      SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 14.0),
              child: SizedBox(
                width: 45,
                // color: Colors.amber,
                child: Center(child: icon),
              ),
            ),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                    color: Colors.white70, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Widget purchaseDetailsIconAndText(
    {required Widget icon, required String text}) {
  return Column(
    children: [
      SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 9.0),
              child: SizedBox(
                width: 45,
                // color: Colors.amber,
                child: Center(child: icon),
              ),
            ),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                    color: Colors.white70, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Widget bulletText(String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "• ",
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w500),
        ),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
                color: Colors.white70, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
}

Future<void> openLink(String url) async {
  final Uri uri = Uri.parse(url);

  if (!await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  )) {
    throw ' $url';
  }
}

Widget buildLink(String text, String url) {
  return InkWell(
    onTap: () => openLink(url),
    child: Text(
      text,
      style: const TextStyle(
        color: Colors.blue,
        decoration: TextDecoration.underline,
      ),
    ),
  );
}
