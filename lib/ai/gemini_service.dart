import 'dart:convert';

import 'package:http/http.dart' as http;

class GeminiService {
  static const _apiKey = "AIzaSyAwLL24Vzqlv7kJACa8Xf6GCbEuvUJdfdA";

  Future<String> predictPrice(String crop, String location) async {
    final response = await http.post(
      Uri.parse("https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$_apiKey"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "text":
                "Predict the market price trend for $crop in $location Nigeria in the next 3 months considering weather and demand."
              }
            ]
          }
        ]
      }),
    );

    final data = jsonDecode(response.body);
    print(data["candidates"][0]["content"]["parts"][0]["text"]);
    return data["candidates"][0]["content"]["parts"][0]["text"];

  }




  Future<bool> detectScam(String message) async {
    final response = await http.post(
      Uri.parse("https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=$_apiKey"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "text":
                "Analyze this transaction message and say TRUE if scam, FALSE if safe:\n$message"
              }
            ]
          }
        ]
      }),
    );

    final text = jsonDecode(response.body)["candidates"][0]["content"]["parts"][0]["text"];
    return text.contains("TRUE");
  }

}

