import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/http_client.dart';
import '../login/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiClient api = ApiClient();
  int index = 0;
  String sport = 'All';
  List<dynamic> matches = [];
  List<dynamic> bets = [];
  bool loading = true;
  String? error;
  double balance = 5000;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  Future<void> _loadMatches() async {
    setState(() { loading = true; error = null; });
    try {
      final data = await api.get('/matches?sport=$sport');
      final profile = await api.get('/profile');
      matches = List<dynamic>.from(data['matches']);
      balance = (profile['user']['balance'] as num).toDouble();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _loadBets() async {
    try {
      final data = await api.get('/bets');
      bets = List<dynamic>.from(data['bets']);
      setState(() {});
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  Future<void> _openBet(Map<String, dynamic> match, String selection, double odds) async {
    final stake = TextEditingController(text: '100');
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bet slip', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('${match['home']} vs ${match['away']}'),
            Text('$selection  •  $odds', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(controller: stake, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Demo stake (ETB)', prefixText: 'ETB ', border: OutlineInputBorder())),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () async {
                  Navigator.pop(sheetContext);
                  await _placeBet('${match['home']} vs ${match['away']} - $selection', double.tryParse(stake.text) ?? 0, odds);
                },
                child: const Text('Place demo bet'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _placeBet(String selection, double stake, double odds) async {
    try {
      final data = await api.post('/bets', {'selection': selection, 'stake': stake, 'odds': odds});
      setState(() => balance = (data['balance'] as num).toDouble());
      await _loadBets();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo bet placed')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _resetWallet() async {
    final data = await api.post('/wallet/reset', {});
    setState(() => balance = (data['balance'] as num).toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_homePage(), _betPage(), _profilePage()];
    return Scaffold(
      appBar: AppBar(
        title: const Text('BETX  •  Ethiopia'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFFFFC928), borderRadius: BorderRadius.circular(20)),
            child: Text('${balance.toStringAsFixed(0)} ETB', style: const TextStyle(color: Color(0xFF083D2B), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) async {
          setState(() => index = value);
          if (value == 1) await _loadBets();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.sports_soccer_outlined), selectedIcon: Icon(Icons.sports_soccer), label: 'Sports'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'My bets'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _homePage() {
    return RefreshIndicator(
      onRefresh: _loadMatches,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF0B7A53), Color(0xFF083D2B)]), borderRadius: BorderRadius.circular(18)),
            child: const Row(
              children: [
                Icon(Icons.verified, color: Color(0xFFFFC928), size: 34),
                SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Featured matches', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('Demo odds • No real money', style: TextStyle(color: Colors.white70)),
                ])),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: ['All', 'Football', 'Basketball'].map((item) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(item),
                selected: sport == item,
                onSelected: (_) { setState(() => sport = item); _loadMatches(); },
              ),
            )).toList()),
          ),
          const SizedBox(height: 8),
          if (loading) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (error != null) Padding(padding: const EdgeInsets.all(24), child: Text(error!, textAlign: TextAlign.center))
          else ...matches.map((item) => _matchCard(Map<String, dynamic>.from(item))),
        ],
      ),
    );
  }

  Widget _matchCard(Map<String, dynamic> match) {
    final odds = Map<String, dynamic>.from(match['odds']);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(match['league'], style: const TextStyle(fontWeight: FontWeight.bold))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: match['live'] == true ? const Color(0xFFEA5B5B).withAlpha(30) : Colors.grey.withAlpha(30), borderRadius: BorderRadius.circular(10)),
                child: Text(match['live'] == true ? 'LIVE ${match['score']}' : match['time'], style: TextStyle(fontSize: 12, color: match['live'] == true ? Colors.red : Colors.black54)),
              ),
            ]),
            const SizedBox(height: 14),
            Text('${match['home']} vs ${match['away']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(children: [
              if (odds['home'] != null) Expanded(child: _oddButton(match, match['home'], (odds['home'] as num).toDouble())),
              if (odds['draw'] != null) const SizedBox(width: 8),
              if (odds['draw'] != null) Expanded(child: _oddButton(match, 'Draw', (odds['draw'] as num).toDouble())),
              const SizedBox(width: 8),
              if (odds['away'] != null) Expanded(child: _oddButton(match, match['away'], (odds['away'] as num).toDouble())),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _oddButton(Map<String, dynamic> match, String label, double odds) {
    return OutlinedButton(
      onPressed: () => _openBet(match, label, odds),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12)),
      child: Column(children: [Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)), Text(odds.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold))]),
    );
  }

  Widget _betPage() {
    if (bets.isEmpty) return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.receipt_long, size: 60, color: Colors.black38), SizedBox(height: 12), Text('No demo bets yet')]));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: bets.map((bet) => Card(
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.sports_soccer)),
          title: Text('${bet['selection']}'),
          subtitle: Text('${bet['stake']} ETB • Odds ${bet['odds']}'),
          trailing: Chip(label: Text('${bet['status']}')),
        ),
      )).toList(),
    );
  }

  Widget _profilePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(radius: 38, backgroundColor: Color(0xFF0B7A53), child: Icon(Icons.person, size: 42, color: Colors.white)),
        const SizedBox(height: 12),
        const Center(child: Text('BetX Demo Player', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        const SizedBox(height: 24),
        Card(child: ListTile(title: const Text('Demo balance'), trailing: Text('${balance.toStringAsFixed(0)} ETB', style: const TextStyle(fontWeight: FontWeight.bold)))),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: _resetWallet, icon: const Icon(Icons.refresh), label: const Text('Reset demo balance')),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: _logout, style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB33A3A)), icon: const Icon(Icons.logout), label: const Text('Sign out')),
        const SizedBox(height: 24),
        const Text('Responsible play', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
        const Text('This app is a demonstration. It does not accept real deposits or place real wagers.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
      ],
    );
  }
}
