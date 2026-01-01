import 'dart:convert';
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GeminiService {
  late final GenerativeModel _model;
  late final GenerativeModel _visionModel;
  
  // Updated API key provided by user
  static const _apiKey = 'YOUR-API-KEY';

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-2.0-flash', 
      apiKey: _apiKey,
    );
    _visionModel = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
    );
  }

  /// Extract receipt data from an image using Gemini Vision
  Future<Map<String, dynamic>> extractReceiptData(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final mimeType = _getMimeType(imageFile.path);
      
      final prompt = '''
Analyze this receipt image and extract the following information in JSON format:
{
  "amount": <total amount as number>,
  "currency": "<currency code like EGP, USD, EUR>",
  "merchant": "<store/merchant name>",
  "date": "<date in YYYY-MM-DD format if visible>",
  "category": "<best category: Food, Shopping, Transportation, Entertainment, Bills, Health, Other>",
  "items": [<list of item names if visible>],
  "confidence": <0-100 confidence score>
}

If any field is not visible or unclear, use null for that field.
Return ONLY the JSON object, no additional text.
''';

      final content = Content.multi([
        TextPart(prompt),
        DataPart(mimeType, bytes),
      ]);

      final response = await _visionModel.generateContent([content]);
      final text = response.text ?? '';
      
      return _parseJsonResponse(text);
    } catch (e) {
      print('Error extracting receipt data: $e');
      return {
        'error': e.toString(),
        'amount': null,
        'currency': 'EGP',
        'merchant': null,
        'date': null,
        'category': 'Other',
      };
    }
  }

  /// Categorize a transaction description using AI
  Future<String> categorizeTransaction(String description, double amount) async {
    try {
      final prompt = '''
Categorize this transaction into one of these categories:
Food, Shopping, Transportation, Entertainment, Bills, Health, Salary, Freelance, Investment, Transfer, Other

Transaction: "$description" for amount $amount

Return ONLY the category name, nothing else.
''';

      final response = await _model.generateContent([Content.text(prompt)]);
      final category = response.text?.trim() ?? 'Other';
      
      const validCategories = [
        'Food', 'Shopping', 'Transportation', 'Entertainment', 
        'Bills', 'Health', 'Salary', 'Freelance', 'Investment', 'Transfer', 'Other'
      ];
      
      return validCategories.contains(category) ? category : 'Other';
    } catch (e) {
      return 'Other';
    }
  }

  /// Generate spending insights from transaction data
  Future<List<String>> generateSpendingInsights(List<Map<String, dynamic>> transactions) async {
    try {
      final prompt = '''
Analyze these financial transactions and provide 3-5 short, actionable insights:

${jsonEncode(transactions.take(50).toList())}

Format each insight as a single sentence starting with an emoji.
Return only the insights, one per line.
''';

      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      
      return text.split('\n').where((line) => line.trim().isNotEmpty).toList();
    } catch (e) {
      print('Error generating insights: $e');
      return ['Unable to generate insights at this time.'];
    }
  }

  // Generic Method for simple strings
  Future<String> getFinancialAdvice(String context, String question) async {
    final prompt = '''
    You are an expert financial advisor. 
    Context: $context
    
    User Question: $question
    
    Provide a concise, actionable, and encouraging answer. 
    Use bullet points for clarity. 
    Focus on practical steps the user can take immediately.
    ''';

    return _generate(prompt);
  }

  // Specialized Method: Debt Strategy
  Future<String> getDebtStrategyAdvice(List<dynamic> debts, String currency) async {
    final totalDebt = debts.fold(0.0, (sum, d) => sum + d.remainingAmount);
    final debtList = debts.map((d) => 
      "- Creditor: ${d.creditor}, Amount: ${d.remainingAmount} $currency, Interest: ${d.interestRate}%, Due: ${d.dueDate}"
    ).join('\n');

    final prompt = '''
    Act as a debt relief expert. Analyze the following debts:
    Currency: $currency
    Total Debt: $totalDebt
    
    Debt Details:
    $debtList
    
    Task:
    1. Recommend the best payoff strategy (Avalanche vs Snowball) for this specific situation. Explain why.
    2. Provide a 3-step action plan to become debt-free.
    3. Identify any "red flags" (e.g., high interest rates).
    
    Be encouraging but firm.
    ''';
    
    return _generate(prompt);
  }
  
  // Specialized Method: Investment Analysis
  Future<String> getInvestmentAnalysis(List<dynamic> assets, String currency) async {
    final totalValue = assets.fold(0.0, (sum, a) => sum + a.currentValue);
    final assetList = assets.map((a) => 
      "- ${a.name} (${a.type}): ${a.currentValue} $currency (Purchased: ${a.purchasedValue})"
    ).join('\n');

    final prompt = '''
    Act as a senior investment analyst. Review this portfolio:
    Currency: $currency
    Total Value: $totalValue
    
    Assets:
    $assetList
    
    Task:
    1. Assess the diversity of this portfolio.
    2. Calculate (approx) the overall return/loss based on purchased vs current value.
    3. Suggest one generic way to improve diversity (e.g., "Consider adding bonds if risk averse"). 
       do NOT recommend specific stocks.
       
    Keep it professional and concise.
    ''';
    
     return _generate(prompt);
  }

  Future<String> _generate(String prompt) async {
    try {
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      return response.text ?? 'No response generated.';
    } catch (e) {
      return 'AI Connection Error: $e';
    }
  }

  String _getMimeType(String path) {
    final ext = path.toLowerCase().split('.').last;
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }

  Map<String, dynamic> _parseJsonResponse(String text) {
    try {
      final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
      if (jsonMatch != null) {
        return jsonDecode(jsonMatch.group(0)!);
      }
      return {'error': 'Could not parse response'};
    } catch (e) {
      return {'error': 'JSON parse error: $e'};
    }
  }
}

final geminiServiceProvider = Provider<GeminiService>((ref) => GeminiService());
