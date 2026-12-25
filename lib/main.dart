import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

const appId = '9b2acd24ee6742eabda08ad82d4251a1';
const token = '007eJxTYFCS05PakXL10/XZ847ssquIm37q+umK9y0q7d11+X78pxkVGCyTjBKTU4xMUlPNzE2MUhOTUhINLBJTLIxSTIxMDRMNb0TpZTcEMjJ8+vSLmYmBEQxBfE4G56LS4gyfzLJUBgYmuDAzg6mxMQCRFSUt';
const channel = 'CrushLive';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await Firebase.initializeApp(); } catch (e) {}
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: AuthGate()));
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(backgroundColor: Color(0xFF1A0033), body: Center(child: CircularProgressIndicator(color: Colors.pink)));
        }
        if (!snap.hasData) return const LoginPage();
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('users').doc(snap.data!.uid).get(),
          builder: (context, s2) {
            if (!s2.hasData) return const Scaffold(backgroundColor: Color(0xFF1A0033), body: Center(child: CircularProgressIndicator(color: Colors.pink)));
            final d = s2.data!.data() as Map<String, dynamic>?;
            final name = d?['name'] ?? 'User';
            final id = d?['id'] ?? '100000';
            return MainPage(name: name.toString(), id: id.toString());
          },
        );
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool isLogin = true;
  bool busy = false;
  String msg = '';

  Future<void> submit() async {
    setState(() { busy = true; msg = ''; });
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: emailCtrl.text.trim(), password: passCtrl.text.trim());
      } else {
        if (nameCtrl.text.trim().isEmpty) throw 'Write your name';
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: emailCtrl.text.trim(), password: passCtrl.text.trim());
        final newId = (100000 + DateTime.now().millisecondsSinceEpoch % 900000).toString();
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'name': nameCtrl.text.trim(),
          'id': newId,
          'email': emailCtrl.text.trim(),
        });
      }
    } catch (e) {
      setState(() => msg = e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  Widget field(TextEditingController c, String hint, IconData icon, {bool pass = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        obscureText: pass,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.pink),
          filled: true,
          fillColor: Colors.white10,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF6A00F4), Color(0xFF1A0033)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const CircleAvatar(radius: 36, backgroundColor: Colors.pink, child: Icon(Icons.favorite, color: Colors.white, size: 36)),
                const SizedBox(height: 14),
                const Text('CRUSH LIVE', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),
                if (!isLogin) field(nameCtrl, 'Your name', Icons.person),
                field(emailCtrl, 'Email', Icons.email),
                field(passCtrl, 'Password', Icons.lock, pass: true),
                if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(msg, style: const TextStyle(color: Colors.amber))),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                    onPressed: busy ? null : submit,
                    child: Text(busy ? 'Wait...' : (isLogin ? 'Login' : 'Create Account'), style: const TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => isLogin = !isLogin),
                  child: Text(isLogin ? 'New user? Create account' : 'Already have account? Login', style: const TextStyle(color: Colors.white)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class MainPage extends StatefulWidget {
  final String name;
  final String id;
  const MainPage({super.key, required this.name, required this.id});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tab = 0;
  int chip = 0;
  final lives = [
    ['Riya', '4', Colors.pink],
    ['Arif', '12', Colors.blue],
    ['Mim', '0', Colors.orange],
    ['Sakib', '5', Colors.green],
    ['Nusrat', '8', Colors.purple],
    ['Tanvir', '3', Colors.teal],
  ];

  Widget homePage() {
    final chips = ['All', 'Video', 'Audio', 'Following'];
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF6A00F4), Color(0xFF1A0033)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              const CircleAvatar(backgroundColor: Colors.pink, child: Icon(Icons.favorite, color: Colors.white)),
              const SizedBox(width: 10),
              const Text('CRUSH LIVE', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(onPressed: () {}, icon: const Icon(Icons.notifications, color: Colors.white)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.emoji_events, color: Colors.amber)),
            ]),
          ),
          Container(width: double.infinity, color: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 6), child: Text('Welcome ${widget.name}', style: const TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(chips.length, (i) => ChoiceChip(label: Text(chips[i]), selected: chip == i, onSelected: (_) => setState(() => chip = i), selectedColor: Colors.cyan))),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
              itemCount: lives.length,
              itemBuilder: (context, i) {
                final live = lives[i];
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LivePage(name: widget.name, id: widget.id))),
                  child: Container(
                    decoration: BoxDecoration(gradient: LinearGradient(colors: [live[2] as Color, Colors.black], begin: Alignment.topCenter, end: Alignment.bottomCenter), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.cyan, width: 1.5)),
                    child: Stack(children: [
                      Center(child: CircleAvatar(radius: 36, backgroundColor: Colors.white24, child: Text((live[0] as String)[0], style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)))),
                      Positioned(top: 8, left: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)))),
                      Positioned(bottom: 10, left: 10, child: Text(live[0] as String, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
                    ]),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget menuRow(IconData icon, String title, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: const Color(0xFF1B1426), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white24)),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.25), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 26)),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 19))),
          const Icon(Icons.chevron_right, color: Colors.white70),
        ]),
      ),
    );
  }

  Widget profilePage() {
    return Container(
      color: const Color(0xFF0E0A16),
      child: SafeArea(
        child: ListView(children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8B2BE2), Color(0xFF3B0066)]), borderRadius: BorderRadius.circular(24)),
            child: Row(children: [
              CircleAvatar(radius: 42, backgroundColor: Colors.pink, child: Text(widget.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold))),
              const SizedBox(width: 18),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.name, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('ID: ${widget.id}', style: const TextStyle(color: Colors.white70, fontSize: 17)),
              ])),
            ]),
          ),
          menuRow(Icons.account_balance_wallet, 'Wallet', Colors.cyan),
          menuRow(Icons.settings, 'Settings', Colors.green),
          menuRow(Icons.logout, 'Logout', Colors.red, onTap: () => FirebaseAuth.instance.signOut()),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      LivePage(name: widget.name, id: widget.id),
      const Scaffold(backgroundColor: Color(0xFF1A0033), body: Center(child: Text('Chats coming soon', style: TextStyle(color: Colors.white, fontSize: 20)))),
      profilePage(),
    ];
    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (i) => setState(() => tab = i),
        backgroundColor: const Color(0xFF14002B),
        selectedItemColor: Colors.pink,
        unselectedItemColor: Colors.white70,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.videocam), label: 'Go Live'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class LivePage extends StatefulWidget {
  final String name;
  final String id;
  const LivePage({super.key, required this.name, required this.id});
  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  final commentCtrl = TextEditingController();
  late final RtcEngine engine;
  bool joined = false;
  bool ready = false;
  bool muted = false;
  int? remoteUid;
  String status = 'Press Start Live';
  final List<String> comments = ['Welcome to Crush Live'];

  @override
  void initState() { super.initState(); init(); }

  Future<void> init() async {
    await [Permission.camera, Permission.microphone].request();
    engine = createAgoraRtcEngine();
    await engine.initialize(const RtcEngineContext(appId: appId));
    engine.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (c, e) => setState(() { joined = true; status = 'Live running'; }),
      onUserJoined: (c, uid, e) => setState(() => remoteUid = uid),
      onUserOffline: (c, uid, r) => setState(() => remoteUid = null),
      onError: (err, msg) => setState(() => status = 'Error: $err'),
    ));
    await engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await engine.enableVideo();
    await engine.startPreview();
    if (mounted) setState(() => ready = true);
  }

  Future<void> startLive() async {
    setState(() => status = 'Joining live...');
    await engine.joinChannel(
      token: token,
      channelId: channel,
      uid: int.parse(widget.id),
      options: const ChannelMediaOptions(clientRoleType: ClientRoleType.clientRoleBroadcaster, publishCameraTrack: true, publishMicrophoneTrack: true, autoSubscribeAudio: true, autoSubscribeVideo: true),
    );
  }

  Future<void> endLive() async {
    await engine.leaveChannel();
    setState(() { joined = false; remoteUid = null; status = 'Live ended'; });
  }

  void sendComment() {
    if (commentCtrl.text.trim().isEmpty) return;
    setState(() { comments.add('${widget.name}: ${commentCtrl.text.trim()}'); commentCtrl.clear(); });
  }

  @override
  void dispose() { engine.leaveChannel(); engine.release(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(
          child: remoteUid != null
              ? AgoraVideoView(controller: VideoViewController.remote(rtcEngine: engine, canvas: VideoCanvas(uid: remoteUid), connection: const RtcConnection(channelId: channel)))
              : ready
                  ? AgoraVideoView(controller: VideoViewController(rtcEngine: engine, canvas: const VideoCanvas(uid: 0)))
                  : const Center(child: CircularProgressIndicator(color: Colors.pink)),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              if (joined)
                Row(children: [
                  CircleAvatar(radius: 18, backgroundColor: Colors.pink, child: Text(widget.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 6),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    Text('ID: ${widget.id}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  ]),
                  const Spacer(),
                  IconButton(onPressed: endLive, icon: const Icon(Icons.close, color: Colors.white)),
                ])
              else
                Row(children: [
                  const Text('Crush', style: TextStyle(color: Colors.pink, fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(status, style: const TextStyle(color: Colors.white))),
                ]),
              const Spacer(),
              if (joined) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(height: 160, width: 280, child: ListView(reverse: true, children: comments.reversed.map((c) => Container(margin: const EdgeInsets.symmetric(vertical: 2), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(16)), child: Text(c, style: const TextStyle(color: Colors.white, fontSize: 14)))).toList())),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: TextField(controller: commentCtrl, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'Say something...', hintStyle: const TextStyle(color: Colors.white70), filled: true, fillColor: Colors.black45, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none)), onSubmitted: (_) => sendComment())),
                  IconButton(onPressed: () async { muted = !muted; await engine.muteLocalAudioStream(muted); setState(() {}); }, icon: Icon(muted ? Icons.mic_off : Icons.mic, color: Colors.white)),
                  IconButton(onPressed: () => engine.switchCamera(), icon: const Icon(Icons.flip_camera_ios, color: Colors.white)),
                ]),
              ] else
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                    onPressed: ready ? startLive : null,
                    child: const Text('Start Live', style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}