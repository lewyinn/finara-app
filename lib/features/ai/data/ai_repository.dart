import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../../core/database/database_helper.dart';
import '../../../models/monthly_insight.dart';
import '../../../models/category.dart';
import '../../../models/account.dart';
import '../../simulation/providers/simulation_provider.dart';

class AiRepository {
  final dbHelper = DatabaseHelper.instance;

  // Strips markdown styling for plain text view formatting
  String _cleanResponse(String text) {
    return text
        .replaceAll('**', '')
        .replaceAll('### ', '')
        .replaceAll('## ', '')
        .replaceAll('# ', '')
        .replaceAll('* ', '- ')
        .trim();
  }

  Future<String?> getCachedInsight(int month, int year) async {
    final db = await dbHelper.database;
    final res = await db.query(
      DatabaseHelper.tableMonthlyInsights,
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );
    if (res.isNotEmpty) {
      return MonthlyInsight.fromMap(res.first).aiResponse;
    }
    return null;
  }

  Future<void> saveInsight(int month, int year, String response) async {
    final db = await dbHelper.database;
    final insight = MonthlyInsight(month: month, year: year, aiResponse: response);
    // Check if exists
    final existing = await db.query(
      DatabaseHelper.tableMonthlyInsights,
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );
    if (existing.isNotEmpty) {
      await db.update(
        DatabaseHelper.tableMonthlyInsights,
        insight.toMap(),
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      await db.insert(DatabaseHelper.tableMonthlyInsights, insight.toMap());
    }
  }

  Future<String> _callGroq(String prompt) async {
    final apiKey = dotenv.env['GROQ_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'YOUR_API_KEY_HERE') {
      throw Exception('Groq API Key (GROQ_API_KEY) tidak ditemukan di .env');
    }

    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'llama-3.3-70b-versatile',
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final raw = data['choices'][0]['message']['content'] ?? '';
      return _cleanResponse(raw);
    } else {
      throw Exception('Groq API Error: ${response.statusCode} - ${response.body}');
    }
  }

  Future<String> continueChat(List<Map<String, String>> history) async {
    final apiKey = dotenv.env['GROQ_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'YOUR_API_KEY_HERE') {
      throw Exception('Groq API Key (GROQ_API_KEY) tidak ditemukan di .env');
    }

    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'llama-3.3-70b-versatile',
        'messages': history,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final raw = data['choices'][0]['message']['content'] ?? '';
      return _cleanResponse(raw);
    } else {
      throw Exception('Groq API Error: ${response.statusCode} - ${response.body}');
    }
  }

  Future<Map<String, dynamic>> _callGroqJson(String prompt) async {
    final apiKey = dotenv.env['GROQ_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'YOUR_API_KEY_HERE') {
      throw Exception('Groq API Key (GROQ_API_KEY) tidak ditemukan di .env');
    }

    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'llama-3.3-70b-versatile',
        'response_format': {'type': 'json_object'},
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
        'temperature': 0.1,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data['choices'][0]['message']['content'] ?? '{}';
      return jsonDecode(content);
    } else {
      throw Exception('Groq API Error: ${response.statusCode} - ${response.body}');
    }
  }

  Future<String> generateMonthlyInsight(int month, int year, double totalIncome, double totalExpense, String topExpenseCategory) async {
    final prompt = '''
    Tolong berikan analisa keuangan bulanan (bulan $month tahun $year) secara singkat, ramah, dan solutif dalam bahasa Indonesia.
    JANGAN gunakan format markdown seperti bintang ganda (**), tanda pagar (#), dll. Tulis dalam bentuk teks biasa (plain text) dengan paragraf terpisah secara bersih dan rapi.
    
    Total Pemasukan: Rp $totalIncome
    Total Pengeluaran: Rp $totalExpense
    Kategori Pengeluaran Terbesar: $topExpenseCategory
    ''';

    final responseText = await _callGroq(prompt);
    await saveInsight(month, year, responseText);
    return responseText;
  }

  Future<Map<String, dynamic>> parseSmartInput(String input, List<AppCategory> categories, List<Account> accounts) async {
    final categoriesStr = categories.map((c) => "${c.name} (type: ${c.type})").join(', ');
    final accountsStr = accounts.map((a) => a.name).join(', ');

    final prompt = '''
    Analisis kalimat ini: "$input"
    Saya ingin mencatat transaksi berdasarkan kalimat di atas.
    Pilih kategori dari daftar ini: $categoriesStr
    Pilih akun dari daftar ini: $accountsStr
    Jika tidak ada kategori atau akun yang persis, pilih yang paling mendekati.
    
    Kembalikan HANYA JSON object dengan format:
    {
      "amount": number,
      "category_name": "string",
      "account_name": "string"
    }
    ''';

    return await _callGroqJson(prompt);
  }

  Future<String> analyzeSimulation({
    required double initialBalance,
    required List<SimulationPlan> plans,
    required double projectedBalance,
  }) async {
    final plansListStr = plans.map((p) {
      final sign = p.type == 'income' ? '+' : '-';
      return '- ${p.name}: $sign Rp ${p.amount}';
    }).join('\n');

    final prompt = '''
    Lakukan analisa simulasi keuangan "What-If" berikut dalam bahasa Indonesia yang ramah, profesional, ringkas, dan solutif.
    JANGAN gunakan format markdown seperti bintang ganda (**), tanda pagar (#), dll. Tulis dalam bentuk teks biasa (plain text) dengan paragraf terpisah secara bersih dan rapi.
    
    Data Simulasi:
    - Saldo Awal Proyeksi: Rp $initialBalance
    - Rencana Transaksi:
    $plansListStr
    - Proyeksi Saldo Akhir: Rp $projectedBalance
    
    Tolong berikan feedback/analisa tentang:
    1. Kelayakan saldo proyeksi akhir (apakah minus/sehat).
    2. Analisa rencana pemasukan & pengeluaran beserta judul/nama rencana transaksi tersebut (misal apakah logis, hemat, atau ada saran penyesuaian).
    3. Kesimpulan/saran konkret untuk ke depannya.
    ''';

    return await _callGroq(prompt);
  }
}
