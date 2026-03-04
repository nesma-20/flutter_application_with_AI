import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String> getChatResponse(String userPrompt) async {
  // 1. مفتاح API الخاص بك (تأكد من وضعه هنا)
  const String groqApiKey = "";

  // 2. تعريف التعليمات الصارمة للذكاء الاصطناعي لضمان إجابة دينية مختصرة
  const String systemInstruction =
      "أنت مساعد ديني إسلامي ذكي. قواعدك الصارمة: "
      "1. الإجابة قصيرة جداً ومباشرة. "
      "2. لا تزد عن سطرين. "
      "3. استشهد بآية أو حديث واحد فقط باختصار. "
      "4. ادخل في صلب الموضوع فوراً بدون مقدمات.";

  try {
    // 3. إرسال الطلب إلى Groq
    final response = await http.post(
      Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $groqApiKey",
      },
      body: jsonEncode({
        "model": "llama-3.1-8b-instant", // موديل سريع وممتاز
        "messages": [
          // إرسال التعليمات كـ System Message لضمان التزام النموذج بها
          {"role": "system", "content": systemInstruction},
          // إرسال سؤال المستخدم
          {"role": "user", "content": userPrompt},
        ],
        "temperature": 0.5, // درجة حرارة منخفضة لضمان إجابات واقعية وغير خيالية
      }),
    );

    // 4. معالجة النتيجة
    if (response.statusCode == 200) {
      // استخدام utf8.decode لحل مشكلة ظهور اللغة العربية كرموز غريبة
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['choices'][0]['message']['content'].toString().trim();
    } else {
      return "عذراً، حدث خطأ في الخادم (Status: ${response.statusCode})";
    }
  } catch (e) {
    // معالجة أخطاء الشبكة
    return "لا يوجد اتصال بالإنترنت.";
  }
}
