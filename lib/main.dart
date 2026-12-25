import 'package:flutter/material.dart';

void main() => runApp(const CrushApp());

class CrushApp extends StatelessWidget {
  const CrushApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Crush',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F1A),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFFF2E88)),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final pass = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Cᵣᵤₛₕ☀', style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: Color(0xFFFF2E88))),
              const SizedBox(height: 8),
              const Text('Live • Chat • Gift', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 40),
              TextField(controller: email, decoration: const InputDecoration(labelText: 'Gmail', border: OutlineInputBorder())),
              const SizedBox(height: 16),
              TextField(controller: pass, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF2E88)),
                  onPressed: () {
                    if (email.text.isEmpty || pass.text.length < 6) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gmail দিন, Password কমপক্ষে ৬ অক্ষর')));
                      return;
                    }
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
                  },
                  child: const Text('Login / Sign Up', style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final lives = ['Riya Live', 'Arif Live', 'Mitu Live', 'Sakib Live', 'Nusrat Live', 'Tanvir Live'];
    return Scaffold(
      appBar: AppBar(title: const Text('Cᵣᵤₛₕ☀'), backgroundColor: const Color(0xFF0F0F1A)),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.75),
        itemCount: lives.length,
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LivePage(name: lives[i]))),
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(colors: [Colors.purple.shade800, const Color(0xFFFF2E88)])),
            child: Stack(children: [
              const Positioned(top: 10, left: 10, child: Chip(label: Text('LIVE'), backgroundColor: Colors.red)),
              Positioned(bottom: 12, left: 12, child: Text(lives[i], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            ]),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF2E88),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LivePage(name: 'My Live'))),
        icon: const Icon(Icons.videocam), label: const Text('Go Live'),
      ),
    );
  }
}

class LivePage extends StatefulWidget {
  final String name;
  const LivePage({super.key, required this.name});
  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  final comments = ['Hello ❤️', 'Nice live!', 'Gift sent 🎁'];
  final input = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: Column(children: [
        Expanded(child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF1A1A2E), Color(0xFFFF2E88)])),
          child: const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.videocam, size: 80),
            Text('Agora Live এখানে চালু হবে', style: TextStyle(fontSize: 18)),
          ])),
        )),
        SizedBox(height: 140, child: ListView.builder(itemCount: comments.length, itemBuilder: (_, i) => ListTile(title: Text(comments[i])))),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(children: [
            Expanded(child: TextField(controller: input, decoration: const InputDecoration(hintText: 'Comment লিখুন...'))),
            IconButton(icon: const Icon(Icons.card_giftcard, color: Colors.pink), onPressed: () => setState(() => comments.add('আপনি Gift পাঠালেন 🎁'))),
            IconButton(icon: const Icon(Icons.send), onPressed: () {
              if (input.text.isNotEmpty) setState(() { comments.add(input.text); input.clear(); });
            }),
          ]),
        ),
      ]),
    );
  }
}
