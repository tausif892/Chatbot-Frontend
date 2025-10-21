import 'package:http/http.dart' as http;
import 'dart:convert';

final baseUrl = "https://chatbot-backend-5h8t.onrender.com/query";

Future<String> sendMessage(String message) async {
  if (message.trim().isEmpty) {
    return "";
  }
  String botMessage = "";

  try {
    final url = Uri.parse("$baseUrl?q=${Uri.encodeQueryComponent(message)}");

    try {
      final res = await http.get(url);

      if (res.statusCode == 200) {
        botMessage = jsonDecode(res.body)["answer"] ?? "No answer received";
      } else {
        botMessage = "THERE IS AN ERROR ${res.statusCode}";
      }
    } catch (err) {
      print("THE ERROR WHILE FETCHING URL IS $err");
    }
  } catch (e) {
    print("THE ERROR IS $e");
    return e.toString();
  }

  return botMessage;
}
