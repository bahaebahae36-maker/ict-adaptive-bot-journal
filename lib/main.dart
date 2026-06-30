
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const ICTJournalApp());
}

class ICTJournalApp extends StatelessWidget {
  const ICTJournalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ICT Adaptive Bot Journal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF070707),
        primaryColor: const Color(0xFFD4AF37),
        cardColor: const Color(0xFF111111),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Color(0xFFD4AF37),
          centerTitle: true,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFD4AF37),
          foregroundColor: Colors.black,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class Trade {
  String date, pair, direction, session, setup, result, notes;
  double quality, rr, pl;

  Trade({
    required this.date,
    required this.pair,
    required this.direction,
    required this.session,
    required this.setup,
    required this.quality,
    required this.rr,
    required this.result,
    required this.pl,
    required this.notes,
  });

  String get grade {
    if (result == 'Win' && quality >= 90 && rr >= 3) return 'A+';
    if (quality >= 85 && rr >= 2) return 'A';
    if (quality >= 75) return 'B';
    return 'C';
  }

  Map<String, dynamic> toJson() => {
    'date': date, 'pair': pair, 'direction': direction, 'session': session,
    'setup': setup, 'quality': quality, 'rr': rr, 'result': result,
    'pl': pl, 'notes': notes
  };

  static Trade fromJson(Map<String, dynamic> j) => Trade(
    date: j['date'] ?? '',
    pair: j['pair'] ?? '',
    direction: j['direction'] ?? 'Long',
    session: j['session'] ?? 'Asian',
    setup: j['setup'] ?? 'BOS + FVG',
    quality: (j['quality'] ?? 0).toDouble(),
    rr: (j['rr'] ?? 0).toDouble(),
    result: j['result'] ?? 'Win',
    pl: (j['pl'] ?? 0).toDouble(),
    notes: j['notes'] ?? '',
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  List<Trade> trades = [];

  final checklist = [
    'H4 trend aligned',
    'H1 BOS / CHOCH confirmed',
    'Liquidity sweep occurred',
    'FVG present',
    'RSI confirms direction',
    'Volume confirmation',
    'Trade Quality Score ≥ 85',
    'Risk-to-Reward ≥ 1:3',
    'Candle closed confirmation',
    'SL set immediately',
    'Trading time allowed',
    'Only 1 trade open',
  ];

  @override
  void initState() {
    super.initState();
    loadTrades();
  }

  Future<void> loadTrades() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('trades') ?? '[]';
    final list = jsonDecode(raw) as List;
    setState(() => trades = list.map((e) => Trade.fromJson(e)).toList());
  }

  Future<void> saveTrades() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('trades', jsonEncode(trades.map((e) => e.toJson()).toList()));
  }

  int get wins => trades.where((t) => t.result == 'Win').length;
  int get losses => trades.where((t) => t.result == 'Loss').length;
  double get netPL => trades.fold(0, (a, t) => a + t.pl);
  double get winRate => trades.isEmpty ? 0 : wins / trades.length * 100;

  @override
  Widget build(BuildContext context) {
    final screens = [dashboard(), journal(), checklistScreen()];
    return Scaffold(
      appBar: AppBar(title: const Text('ICT Adaptive Bot Journal')),
      body: screens[tab],
      floatingActionButton: FloatingActionButton(
        onPressed: () => openAddTrade(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: const Color(0xFFD4AF37),
        unselectedItemColor: Colors.white54,
        currentIndex: tab,
        onTap: (i) => setState(() => tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Journal'),
          BottomNavigationBarItem(icon: Icon(Icons.check_box), label: 'Checklist'),
        ],
      ),
    );
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: 2,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            statCard('Total Trades', trades.length.toString()),
            statCard('Win Rate', '${winRate.toStringAsFixed(1)}%'),
            statCard('Net P/L', '\$${netPL.toStringAsFixed(2)}'),
            statCard('A+ Trades', trades.where((t) => t.grade == 'A+').length.toString()),
          ],
        ),
        const SizedBox(height: 16),
        card('Core Rules',
          'Never trade against H4 trend.\nSet SL immediately.\nAt +$15 close 50% and move SL to breakeven.\nNo trades after 18:00 Friday.\nWait for candle close.'),
        card('Best Confluence',
          'HTF alignment + Liquidity Sweep + BOS/CHOCH + FVG + Volume + Quality Score 85+ + RR 1:3.'),
      ],
    );
  }

  Widget statCard(String title, String value) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 26, fontWeight: FontWeight.bold)),
        ],
      )),
    );
  }

  Widget card(String title, String body) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(body),
      ]),
    ),
  );

  Widget journal() {
    if (trades.isEmpty) {
      return const Center(child: Text('No trades yet. Tap + to add your first trade.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: trades.length,
      itemBuilder: (context, i) {
        final t = trades.reversed.toList()[i];
        return Card(
          child: ListTile(
            title: Text('${t.pair} • ${t.direction} • ${t.result}',
              style: TextStyle(color: t.result == 'Win' ? Colors.greenAccent : t.result == 'Loss' ? Colors.redAccent : Colors.white)),
            subtitle: Text('${t.date} | ${t.session} | ${t.setup}\nQ:${t.quality} RR:${t.rr} P/L:\$${t.pl} Grade:${t.grade}\n${t.notes}'),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget checklistScreen() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: checklist.map((e) => CheckboxListTile(
        activeColor: const Color(0xFFD4AF37),
        title: Text(e),
        value: false,
        onChanged: (_) {},
      )).toList(),
    );
  }

  void openAddTrade() {
    final pair = TextEditingController();
    final quality = TextEditingController(text: '85');
    final rr = TextEditingController(text: '3');
    final pl = TextEditingController();
    final notes = TextEditingController();
    String direction = 'Long';
    String session = 'Asian';
    String setup = 'BOS + FVG';
    String result = 'Win';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF111111),
      builder: (_) => StatefulBuilder(
        builder: (context, setModal) => Padding(
          padding: EdgeInsets.only(
            left: 16, right: 16, top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Add Trade', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 22, fontWeight: FontWeight.bold)),
              input('Pair', pair),
              dropdown('Direction', direction, ['Long','Short'], (v) => setModal(() => direction = v!)),
              dropdown('Session', session, ['Asian','London','New York'], (v) => setModal(() => session = v!)),
              dropdown('Setup', setup, ['BOS + FVG','MSS + FVG + Breaker','Liquidity Sweep Reversal','Continuation'], (v) => setModal(() => setup = v!)),
              input('Quality Score', quality, number: true),
              input('Risk-to-Reward', rr, number: true),
              dropdown('Result', result, ['Win','Loss','Breakeven'], (v) => setModal(() => result = v!)),
              input('P/L', pl, number: true),
              input('Notes / Screenshot link', notes, maxLines: 3),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
                onPressed: () async {
                  final t = Trade(
                    date: DateTime.now().toString().split(' ').first,
                    pair: pair.text,
                    direction: direction,
                    session: session,
                    setup: setup,
                    quality: double.tryParse(quality.text) ?? 0,
                    rr: double.tryParse(rr.text) ?? 0,
                    result: result,
                    pl: double.tryParse(pl.text) ?? 0,
                    notes: notes.text,
                  );
                  setState(() => trades.add(t));
                  await saveTrades();
                  if (mounted) Navigator.pop(context);
                },
                child: const Text('Save Trade'),
              )),
            ]),
          ),
        ),
      ),
    );
  }

  Widget input(String label, TextEditingController c, {bool number=false, int maxLines=1}) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }

  Widget dropdown(String label, String value, List<String> values, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items: values.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}
