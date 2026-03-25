import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

// ─── Data Models ─────────────────────────────────────────────

class PaymentRecord {
  final String name;
  final double amount;
  const PaymentRecord({required this.name, required this.amount});

  factory PaymentRecord.fromJson(Map<String, dynamic> j) =>
      PaymentRecord(name: j['name'] as String, amount: (j['amount'] as num).toDouble());
}

class Settlement {
  final String from;
  final String to;
  final double amount;
  const Settlement({required this.from, required this.to, required this.amount});

  factory Settlement.fromJson(Map<String, dynamic> j) => Settlement(
        from: j['from'] as String,
        to: j['to'] as String,
        amount: (j['amount'] as num).toDouble(),
      );
}

class SplitResult {
  final double totalBill;
  final int totalPeople;
  final List<PaymentRecord> paid;
  final double remaining;
  final double remainingPerPerson;
  final int remainingPeople;
  final double eachShare;
  final List<Settlement> settlements;
  final String summary;

  const SplitResult({
    required this.totalBill,
    required this.totalPeople,
    required this.paid,
    required this.remaining,
    required this.remainingPerPerson,
    required this.remainingPeople,
    required this.eachShare,
    required this.settlements,
    required this.summary,
  });

  factory SplitResult.fromJson(Map<String, dynamic> j) => SplitResult(
        totalBill: (j['totalBill'] as num).toDouble(),
        totalPeople: (j['totalPeople'] as num).toInt(),
        paid: (j['paid'] as List? ?? [])
            .map((e) => PaymentRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
        remaining: (j['remaining'] as num? ?? 0).toDouble(),
        remainingPerPerson: (j['remainingPerPerson'] as num? ?? 0).toDouble(),
        remainingPeople: (j['remainingPeople'] as num? ?? 0).toInt(),
        eachShare: (j['eachShare'] as num? ?? 0).toDouble(),
        settlements: (j['settlements'] as List? ?? [])
            .map((e) => Settlement.fromJson(e as Map<String, dynamic>))
            .toList(),
        summary: j['summary'] as String? ?? '',
      );
}

// ─── Language Config ──────────────────────────────────────────

class LangConfig {
  final String code;
  final String label;
  final String flag;
  final String currency;
  final String currencyCode;
  final String welcomeText;
  final String inputHint;
  final List<String> examples;
  final String upiLabel;

  const LangConfig({
    required this.code,
    required this.label,
    required this.flag,
    required this.currency,
    required this.currencyCode,
    required this.welcomeText,
    required this.inputHint,
    required this.examples,
    required this.upiLabel,
  });
}

const List<LangConfig> kLanguages = [
  LangConfig(
    code: 'en', label: 'English', flag: '🇮🇳', currency: '₹', currencyCode: 'INR',
    welcomeText: 'Tell me about your bill — who paid what and how many people are splitting.',
    inputHint: 'Type your bill details...', upiLabel: 'Pay via UPI',
    examples: ['We have 5000 bill. Rahul paid 2000, Amit paid 600. Split rest among 3.', 'Total bill 4000. Rahul paid 3000, Amit 500, Rohit 500. 4 friends total.'],
  ),
  LangConfig(
    code: 'en-us', label: 'English (US)', flag: '🇺🇸', currency: '\$', currencyCode: 'USD',
    welcomeText: 'Tell me about your bill — who paid what and how many people are splitting.',
    inputHint: 'Type your bill details...', upiLabel: 'Pay via Venmo/Zelle',
    examples: ['Bill is 120. Alice paid 80, Bob 40. Split among 4 friends.'],
  ),
  LangConfig(
    code: 'hi', label: 'हिंदी', flag: '🇮🇳', currency: '₹', currencyCode: 'INR',
    welcomeText: 'बिल की जानकारी दें — किसने कितना दिया, कितने लोग हैं।',
    inputHint: 'बिल की जानकारी लिखें...', upiLabel: 'UPI से भेजें',
    examples: ['5000 का बिल है। राहुल ने 2000, अमित ने 600 दिए। बाकी 3 दोस्तों में बांटें।'],
  ),
  LangConfig(
    code: 'es', label: 'Español', flag: '🇪🇸', currency: '€', currencyCode: 'EUR',
    welcomeText: '¡Cuéntame sobre la cuenta! ¿Quién pagó qué y cuántas personas?',
    inputHint: 'Escribe los detalles...', upiLabel: 'Pagar ahora',
    examples: ['Cuenta de 50. Rahul pagó 20, Amit 10. Dividir entre 3 amigos.'],
  ),
  LangConfig(
    code: 'es-mx', label: 'Español (MX)', flag: '🇲🇽', currency: '\$', currencyCode: 'MXN',
    welcomeText: '¡Cuéntame sobre la cuenta! ¿Quién pagó qué y cuántas personas?',
    inputHint: 'Escribe los detalles...', upiLabel: 'Pagar ahora',
    examples: ['La cuenta es de 800 pesos. Carlos pagó 500, Luis 100.'],
  ),
  LangConfig(
    code: 'pt', label: 'Português', flag: '🇧🇷', currency: 'R\$', currencyCode: 'BRL',
    welcomeText: 'Me conta sobre a conta — quem pagou o quê e quantas pessoas.',
    inputHint: 'Digite os detalhes...', upiLabel: 'Pagar com PIX',
    examples: ['Conta de 150. Joao pagou 100, Ana 50. Dividir entre 3 amigos.'],
  ),
  LangConfig(
    code: 'fr', label: 'Français', flag: '🇫🇷', currency: '€', currencyCode: 'EUR',
    welcomeText: 'Parlez-moi de l\'addition — qui a payé quoi et combien de personnes.',
    inputHint: 'Entrez les détails...', upiLabel: 'Payer',
    examples: ['Addition 50. Rahul a payé 20, Amit 6. Partager entre 3 amis.'],
  ),
  LangConfig(
    code: 'ar', label: 'العربية', flag: '🇸🇦', currency: 'ر.س', currencyCode: 'SAR',
    welcomeText: 'أخبرني عن الفاتورة — من دفع كم وكم شخصاً.',
    inputHint: 'اكتب تفاصيل الفاتورة...', upiLabel: 'الدفع الآن',
    examples: ['الفاتورة 500. راهول دفع 200، أميت 60. قسّم على 3 أصدقاء.'],
  ),
  LangConfig(
    code: 'ar-ae', label: 'العربية (UAE)', flag: '🇦🇪', currency: 'د.إ', currencyCode: 'AED',
    welcomeText: 'أخبرني عن الفاتورة — من دفع كم وكم شخصاً.',
    inputHint: 'اكتب تفاصيل الفاتورة...', upiLabel: 'الدفع الآن',
    examples: ['الفاتورة 300 درهم. أحمد دفع 200. قسّم على 4.'],
  ),
  LangConfig(
    code: 'zh', label: '中文', flag: '🇨🇳', currency: '¥', currencyCode: 'CNY',
    welcomeText: '告诉我账单详情 — 谁付了多少，一共几个人。',
    inputHint: '输入账单详情...', upiLabel: '立即支付 (WeChat/Alipay)',
    examples: ['账单500。Rahul付了200，Amit付了60。3人平摊剩余。'],
  ),
  LangConfig(
    code: 'ja', label: '日本語', flag: '🇯🇵', currency: '¥', currencyCode: 'JPY',
    welcomeText: '請求書について教えてください — 誰がいくら払いましたか？',
    inputHint: '請求書の詳細を入力...', upiLabel: 'PayPayで支払う',
    examples: ['合計5000円。タカシが2000円払いました。3人で割り勘。'],
  ),
  LangConfig(
    code: 'ko', label: '한국어', flag: '🇰🇷', currency: '₩', currencyCode: 'KRW',
    welcomeText: '계산서에 대해 알려주세요 — 누가 얼마를 냈고, 몇 명이 나누나요?',
    inputHint: '상세 내용을 입력하세요...', upiLabel: '카카오페이 결제',
    examples: ['총 50000원. 민수가 20000원 냈고, 지훈이가 10000원 냈어. 4명 분할.'],
  ),
  LangConfig(
    code: 'ru', label: 'Русский', flag: '🇷🇺', currency: '₽', currencyCode: 'RUB',
    welcomeText: 'Расскажите о счете — кто сколько заплатил и на скольких делить.',
    inputHint: 'Введите детали...', upiLabel: 'Оплатить',
    examples: ['Счет 5000. Ваня заплатил 2000, Аня 1000. Разделить на троих.'],
  ),
  LangConfig(
    code: 'de', label: 'Deutsch', flag: '🇩🇪', currency: '€', currencyCode: 'EUR',
    welcomeText: 'Erzähl mir von der Rechnung — wer hat was bezahlt?',
    inputHint: 'Details eingeben...', upiLabel: 'Jetzt bezahlen',
    examples: ['Rechnung 120€. Julia hat 80€ bezahlt, Tom 40€. Durch 4 teilen.'],
  ),
  LangConfig(
    code: 'it', label: 'Italiano', flag: '🇮🇹', currency: '€', currencyCode: 'EUR',
    welcomeText: 'Parlami del conto — chi ha pagato cosa e quante persone.',
    inputHint: 'Inserisci i dettagli...', upiLabel: 'Paga ora',
    examples: ['Conto di 100€. Marco ha pagato 60€, Luca 40€. Dividere per 4.'],
  ),
  LangConfig(
    code: 'tr', label: 'Türkçe', flag: '🇹🇷', currency: '₺', currencyCode: 'TRY',
    welcomeText: 'Hesap hakkında bilgi verin — kim ne kadar ödedi?',
    inputHint: 'Detayları yazın...', upiLabel: 'Şimdi Öde',
    examples: ['Hesap 500 TL. Ali 200 ödedi, Ayşe 100. 4 kişiye böl.'],
  ),
  LangConfig(
    code: 'th', label: 'ไทย', flag: '🇹🇭', currency: '฿', currencyCode: 'THB',
    welcomeText: 'บอกรายละเอียดบิล — ใครจ่ายอะไรบ้าง และมีกี่คน',
    inputHint: 'พิมพ์รายละเอียด...', upiLabel: 'จ่ายเงิน (PromptPay)',
    examples: ['บิลรวม 1000 บาท สมชายจ่าย 500 สมหญิง 200 หาร 4 คน'],
  ),
  LangConfig(
    code: 'vi', label: 'Tiếng Việt', flag: '🇻🇳', currency: '₫', currencyCode: 'VND',
    welcomeText: 'Kể về hóa đơn — ai đã trả bao nhiêu và có bao nhiêu người.',
    inputHint: 'Nhập chi tiết...', upiLabel: 'Thanh toán (Momo)',
    examples: ['Tổng hóa đơn 500k. Nam trả 200k, Lan 100k. Chia cho 4 người.'],
  ),
  LangConfig(
    code: 'id', label: 'Bahasa Indonesia', flag: '🇮🇩', currency: 'Rp', currencyCode: 'IDR',
    welcomeText: 'Ceritakan tentang tagihan Anda — siapa bayar berapa.',
    inputHint: 'Ketik detailnya...', upiLabel: 'Bayar via GoPay/OVO',
    examples: ['Total 500 ribu. Budi bayar 200 ribu, Ayu 100 ribu. Dibagi 4 orang.'],
  ),
  LangConfig(
    code: 'bn', label: 'বাংলা', flag: '🇧🇩', currency: '৳', currencyCode: 'BDT',
    welcomeText: 'বিলের বিবরণ দিন — কে কত দিয়েছে এবং কতজন ভাগ করছেন।',
    inputHint: 'বিলের বিস্তারিত লিখুন...', upiLabel: 'বিকাশ (bKash) পেমেন্ট',
    examples: ['মোট বিল ৫০০০। রহিম ২০০০ দিয়েছে, করিম ১০০০। ৪ জনের মধ্যে ভাগ করুন।'],
  ),
  LangConfig(
    code: 'sw', label: 'Kiswahili', flag: '🇰🇪', currency: 'KSh', currencyCode: 'KES',
    welcomeText: 'Niambie kuhusu bili — nani alilipa nini na watu wangapi.',
    inputHint: 'Andika maelezo...', upiLabel: 'Lipa kwa M-Pesa',
    examples: ['Bili ni shilingi 5000. Juma alilipa 2000, Anna 1000. Gawa kwa 4.'],
  ),
];


// ─── API Service ──────────────────────────────────────────────

class BillSplitterService {
  // TODO: Update this to point to your deployed Express backend
  static const String _backendUrl = 'http://127.0.0.1:3000/api/split-bill';

  static const String _systemPrompt = '''
You are a multilingual AI bill splitting assistant for a payment app.
Parse the user's natural language message (any language) about shared expenses.
Extract: total bill, who paid what amounts, and total number of people splitting.
If total paid < total bill, calculate remaining amount split among remaining people.
If all paid, calculate settlements (who owes whom to settle debts optimally).

Return ONLY valid JSON, no markdown, no explanation:
{
  "totalBill": number,
  "totalPeople": number,
  "paid": [{"name": "string", "amount": number}],
  "remaining": number,
  "remainingPerPerson": number,
  "remainingPeople": number,
  "eachShare": number,
  "settlements": [{"from": "string", "to": "string", "amount": number}],
  "summary": "one sentence summary in the SAME language as input"
}
Rules:
- settlements = minimum transactions to settle all debts
- If someone overpaid, they receive money from others
- eachShare = totalBill / totalPeople
- remaining = totalBill - sum(paid amounts)
- remainingPeople = totalPeople - number of people who already paid
- Infer totalPeople from context if not stated explicitly
''';

  static Future<SplitResult> parseBill(String userMessage) async {
    try {
      final response = await http.post(
        Uri.parse(_backendUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'system': _systemPrompt,
          'message': userMessage,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final raw = body['text'] as String? ?? '';
      final cleaned = raw.replaceAll(RegExp(r'```json|```'), '').trim();
      final parsed = jsonDecode(cleaned) as Map<String, dynamic>;
      return SplitResult.fromJson(parsed);
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }
}

// ─── Chat Message Model ───────────────────────────────────────

enum MessageType { user, aiText, aiResult }

class ChatMessage {
  final MessageType type;
  final String? text;
  final SplitResult? result;
  final String currency;

  const ChatMessage.user(this.text)
      : type = MessageType.user, result = null, currency = '';
  const ChatMessage.aiText(this.text)
      : type = MessageType.aiText, result = null, currency = '';
  ChatMessage.aiResult(this.result, this.currency)
      : type = MessageType.aiResult, text = null;
}

// ─── Main Screen ──────────────────────────────────────────────

class AiBillSplitterScreen extends StatefulWidget {
  /// Callback when user taps "Pay" — integrate with your logic
  final void Function(String toName, double amount, String currency)? onUpiTap;

  const AiBillSplitterScreen({super.key, this.onUpiTap});

  @override
  State<AiBillSplitterScreen> createState() => _AiBillSplitterScreenState();
}

class _AiBillSplitterScreenState extends State<AiBillSplitterScreen> {
  LangConfig _lang = kLanguages.first;
  final List<ChatMessage> _messages = [];
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _addWelcome();
  }

  void _addWelcome() {
    setState(() {
      _messages.clear();
      _messages.add(ChatMessage.aiText(_lang.welcomeText));
    });
  }

  void _setLang(LangConfig lang) {
    if (lang.code == _lang.code) return;
    setState(() { _lang = lang; });
    _addWelcome();
  }

  Future<void> _send([String? override]) async {
    final text = override ?? _ctrl.text.trim();
    if (text.isEmpty || _loading) return;
    _ctrl.clear();

    setState(() {
      _messages.add(ChatMessage.user(text));
      _loading = true;
    });
    _scrollToBottom();

    try {
      final result = await BillSplitterService.parseBill(text);
      setState(() {
        _messages.add(ChatMessage.aiResult(result, _lang.currency));
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage.aiText('Terminal Error: Connection to neural net failed ($e)'));
        _loading = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('AI bill spliting', style: TextStyle(fontWeight: FontWeight.w800, fontFamily: 'Courier')),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          // Cyberpunk glowing line under appbar
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              color: colors.primary,
              boxShadow: [
                BoxShadow(color: colors.primary.withOpacity(0.8), blurRadius: 4, spreadRadius: 1)
              ]
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          _LanguageDropdown(selected: _lang, onSelect: _setLang),
          _ExamplesBar(lang: _lang, onTap: _send),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length + (_loading ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (i == _messages.length) return const _TypingIndicator();
                final msg = _messages[i];
                return switch (msg.type) {
                  MessageType.user => _UserBubble(text: msg.text!),
                  MessageType.aiText => _AiTextBubble(text: msg.text!),
                  MessageType.aiResult => _ResultCard(
                      result: msg.result!,
                      currency: msg.currency,
                      upiLabel: _lang.upiLabel,
                      onUpiTap: widget.onUpiTap,
                    ),
                };
              },
            ),
          ),
          _InputBar(ctrl: _ctrl, onSend: _send, loading: _loading),
        ],
      ),
    );
  }
}

// ─── Dropdown Language Selector ────────────────────────────────────────

class _LanguageDropdown extends StatelessWidget {
  final LangConfig selected;
  final void Function(LangConfig) onSelect;
  const _LanguageDropdown({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: colors.surfaceContainerHighest.withOpacity(0.5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.secondary.withOpacity(0.5), width: 1.5),
          boxShadow: [
            BoxShadow(color: colors.secondary.withOpacity(0.2), blurRadius: 8, spreadRadius: 0)
          ],
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<LangConfig>(
            value: selected,
            dropdownColor: colors.surfaceContainerHighest,
            icon: Icon(Icons.arrow_drop_down, color: colors.primary),
            isExpanded: true,
            style: TextStyle(color: colors.onSurface, fontWeight: FontWeight.w600, fontSize: 14),
            onChanged: (LangConfig? newLang) {
              if (newLang != null) onSelect(newLang);
            },
            items: kLanguages.map<DropdownMenuItem<LangConfig>>((LangConfig lang) {
              return DropdownMenuItem<LangConfig>(
                value: lang,
                child: Text('${lang.flag}  ${lang.label} (${lang.currencyCode})'),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ─── Examples Bar ─────────────────────────────────────────────

class _ExamplesBar extends StatelessWidget {
  final LangConfig lang;
  final void Function(String) onTap;
  const _ExamplesBar({required this.lang, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 0, 4),
          child: Text('>> SAMPLE CONSTRAINTS',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: colors.primary)),
        ),
        ...lang.examples.map((ex) => InkWell(
              onTap: () => onTap(ex),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: colors.primary.withOpacity(0.3), width: 1)),
                  color: colors.surface.withOpacity(0.3)
                ),
                child: Text(
                  ex.length > 90 ? '${ex.substring(0, 90)}…' : ex,
                  style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant, fontFamily: 'Courier'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )),
      ],
    );
  }
}

// ─── Chat Bubbles ─────────────────────────────────────────────

class _UserBubble extends StatelessWidget {
  final String text;
  const _UserBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.primary, width: 1),
          boxShadow: [
             BoxShadow(color: colors.primary.withOpacity(0.4), blurRadius: 10, spreadRadius: -2)
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(0),
            bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16),
          ),
        ),
        child: Text(text, style: TextStyle(color: colors.primary, fontSize: 14, height: 1.5, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _AiTextBubble extends StatelessWidget {
  final String text;
  const _AiTextBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Avatar(label: 'AI', bg: colors.secondary, fg: Colors.white, glowColor: colors.secondary),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(0), topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: colors.secondary.withOpacity(0.8), width: 1),
              boxShadow: [
                 BoxShadow(color: colors.secondary.withOpacity(0.3), blurRadius: 8, spreadRadius: 0)
              ]
            ),
            child: Text(text, style: TextStyle(color: colors.onSurface, fontSize: 14, height: 1.5)),
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  final String label;
  final Color bg, fg, glowColor;
  const _Avatar({required this.label, required this.bg, required this.fg, required this.glowColor});

  @override
  Widget build(BuildContext context) => Container(
        width: 28, height: 28,
        margin: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          color: bg, 
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: glowColor.withOpacity(0.8), blurRadius: 8, spreadRadius: 2)],
          border: Border.all(color: Colors.white.withOpacity(0.8), width: 1)
        ),
        child: Center(
          child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: fg)),
        ),
      );
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) {
      final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
      Future.delayed(Duration(milliseconds: i * 200), () { if (mounted) c.repeat(reverse: true); });
      return c;
    });
  }

  @override
  void dispose() { for (final c in _controllers) c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(children: [
      _Avatar(label: 'AI', bg: colors.secondary, fg: Colors.white, glowColor: colors.secondary),
      const SizedBox(width: 8),
      Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.secondary.withOpacity(0.5), width: 1),
          boxShadow: [BoxShadow(color: colors.secondary.withOpacity(0.2), blurRadius: 8)]
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => AnimatedBuilder(
            animation: _controllers[i],
            builder: (_, __) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 6, height: 6,
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.3 + 0.7 * _controllers[i].value),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: colors.primary.withOpacity(_controllers[i].value), blurRadius: 6)]
              ),
            ),
          )),
        ),
      ),
    ]);
  }
}

// ─── Result Card ──────────────────────────────────────────────

class _ResultCard extends StatelessWidget {
  final SplitResult result;
  final String currency;
  final String upiLabel;
  final void Function(String, double, String)? onUpiTap;

  const _ResultCard({
    required this.result, required this.currency,
    required this.upiLabel, this.onUpiTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Avatar(label: 'AI', bg: colors.secondary, fg: Colors.white, glowColor: colors.secondary),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(0), topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: colors.secondary, width: 1.5),
              boxShadow: [
                 BoxShadow(color: colors.secondary.withOpacity(0.25), blurRadius: 12, spreadRadius: 1)
              ]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (result.summary.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                    child: Text(result.summary,
                        style: TextStyle(fontSize: 13, color: colors.primary, fontStyle: FontStyle.italic)),
                  ),
                _InfoRow('Total bill', '$currency${result.totalBill.toStringAsFixed(0)}', colors),
                _InfoRow('People', '${result.totalPeople}', colors),
                _InfoRow('Each share', '$currency${result.eachShare.toStringAsFixed(2)}', colors),
                if (result.paid.isNotEmpty) ...[
                  _SectionHeader('Already paid', colors),
                  ...result.paid.map((p) => _InfoRow(
                    p.name,
                    '+$currency${p.amount.toStringAsFixed(2)}',
                    colors,
                    valueColor: const Color(0xFF00FF9D), // neon green
                  )),
                ],
                if (result.remaining > 0) _RemainingBanner(result, currency, colors),
                if (result.settlements.isNotEmpty) ...[
                  _SectionHeader('Smart settlements', colors),
                  ...result.settlements.map((s) => _SettlementRow(
                    settlement: s, currency: currency,
                    upiLabel: upiLabel, onTap: onUpiTap, colors: colors,
                  )),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  final ColorScheme colors;
  final Color? valueColor;
  const _InfoRow(this.label, this.value, this.colors, {this.valueColor});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.outlineVariant.withOpacity(0.5), width: 1))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 13, color: colors.onSurface.withOpacity(0.8))),
            Text(value,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800, fontFamily: 'Courier',
                    color: valueColor ?? colors.onSurface)),
          ],
        ),
      );
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final ColorScheme colors;
  const _SectionHeader(this.title, this.colors);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
        child: Text(title.toUpperCase(),
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, fontFamily: 'Courier',
                color: colors.primary, letterSpacing: 1.5)),
      );
}

class _RemainingBanner extends StatelessWidget {
  final SplitResult r;
  final String currency;
  final ColorScheme colors;
  const _RemainingBanner(this.r, this.currency, this.colors);

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          border: Border.all(color: colors.error, width: 1),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: colors.error.withOpacity(0.4), blurRadius: 10)]
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('REMAINING TO COLLECT',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: colors.error)),
          const SizedBox(height: 4),
          Text('$currency${r.remaining.toStringAsFixed(2)}',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: colors.error, fontFamily: 'Courier')),
          if (r.remainingPeople > 0)
            Text('${r.remainingPeople} people × $currency${r.remainingPerPerson.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 12, color: colors.error.withOpacity(0.8))),
        ]),
      );
}

class _SettlementRow extends StatelessWidget {
  final Settlement settlement;
  final String currency, upiLabel;
  final void Function(String, double, String)? onTap;
  final ColorScheme colors;
  const _SettlementRow({
    required this.settlement, required this.currency,
    required this.upiLabel, required this.onTap, required this.colors,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.outlineVariant.withOpacity(0.5), width: 1))),
        child: Row(
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${settlement.from} → ${settlement.to}',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.onSurface)),
                Text('$currency${settlement.amount.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 15, color: colors.primary, fontWeight: FontWeight.w900, fontFamily: 'Courier')),
              ]),
            ),
            Container(
              decoration: BoxDecoration(
                boxShadow: [BoxShadow(color: colors.primary.withOpacity(0.4), blurRadius: 8, spreadRadius: -2)]
              ),
              child: TextButton(
                onPressed: () => onTap?.call(settlement.to, settlement.amount, currency),
                style: TextButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), // Sharp cyberpunk edges
                ),
                child: Text(upiLabel.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      );
}

// ─── Input Bar ────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  final TextEditingController ctrl;
  final void Function([String?]) onSend;
  final bool loading;
  const _InputBar({required this.ctrl, required this.onSend, required this.loading});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          border: Border(top: BorderSide(color: colors.primary.withOpacity(0.5), width: 2)),
          boxShadow: [BoxShadow(color: colors.primary.withOpacity(0.1), offset: const Offset(0, -4), blurRadius: 10)]
        ),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              onSubmitted: (_) => onSend(),
              enabled: !loading,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(color: colors.primary, fontWeight: FontWeight.w600, fontFamily: 'Courier'),
              cursorColor: colors.primary,
              decoration: InputDecoration(
                hintText: 'INPUT_CONSTRAINTS...',
                hintStyle: TextStyle(color: colors.primary.withOpacity(0.4), fontFamily: 'Courier'),
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(0), // sharp
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: colors.primary,
              boxShadow: [BoxShadow(color: colors.primary.withOpacity(0.6), blurRadius: 12, spreadRadius: 0)]
            ),
            child: IconButton(
              onPressed: loading ? null : () => onSend(),
              icon: loading
                  ? SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 3, color: colors.onPrimary))
                  : Icon(Icons.bolt, color: colors.onPrimary, size: 28),
            ),
          ),
        ]),
      ),
    );
  }
}
