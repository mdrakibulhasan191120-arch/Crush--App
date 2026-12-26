 import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

const appId = '9b2acd24ee6742eabda08ad82d4251a1';
const hostToken = '007eJxTYHDl+bfbc0nzscOlWou61xRvebP89pIP6pkbjpXcZHtiPvGoAoNlklFicoqRSWqqmbmJUWpiUkqigUViioVRiomRqWGi4aJi/eyGQEaGzTuOMjIxMIIhiM/DkJKam6+bnJGYl5eaw8DABJdhYTA0MDAEAOu3J8k=';
const audienceToken = '007eJxTYGjpbKi8HfOSKVnc1Pf8o1bXc0FCG253/12n9Nl3KvNBz4kKDJZJRonJKUYmqalm5iZGqYlJKYkGFokpFkYpJkamhomG14r1sxsCGRmiLW4wMjEwgiGIz8OQkpqbr5uckZiXl5rDwMAEl2FhMDQwMAQA5JIk8Q==';
const token = hostToken;
const channel = 'demo-channel';
const dbUrl = 'https://crushlive-b02d7-default-rtdb.firebaseio.com';

Future<void> dbPutLive(String id, String name) async {
  try {
    final client = HttpClient();
    final req = await client.putUrl(Uri.parse('$dbUrl/lives/$id.json'));
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode({'name': name, 'id': id, 'time': DateTime.now().millisecondsSinceEpoch}));
    final res = await req.close();
    await res.drain();
    client.close();
  } catch (_) {}
}

Future<void> dbDeleteLive(String id) async {
  try {
    final client = HttpClient();
    final req = await client.deleteUrl(Uri.parse('$dbUrl/lives/$id.json'));
    final res = await req.close();
    await res.drain();
    client.close();
  } catch (_) {}
}

Future<List<Map<String, dynamic>>> dbGetLives() async {
  try {
    final client = HttpClient();
    final req = await client.getUrl(Uri.parse('$dbUrl/lives.json'));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    client.close();
    if (body == 'null' || body.isEmpty) return [];
    final data = jsonDecode(body) as Map<String, dynamic>;
    final list = data.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    list.sort((a, b) => ((b['time'] ?? 0) as num).compareTo((a['time'] ?? 0) as num));
    return list;
  } catch (_) {
    return [];
  }
}

void main() {
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: AuthGate()));
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? name;
  String? id;
  bool loading = true;
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      if (p.getBool('loggedIn') == true) {
        name = p.getString('name');
        id = p.getString('id');
      }
      loading = false;
    });
  }
  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(backgroundColor: Color(0xFF1A0033), body: Center(child: CircularProgressIndicator(color: Colors.pink)));
    if (name == null || id == null) return LoginPage(onDone: load);
    return MainPage(name: name!, id: id!, onLogout: () async {
      final p = await SharedPreferences.getInstance();
      await p.setBool('loggedIn', false);
      setState(() { name = null; id = null; });
    });
  }
}

class LoginPage extends StatefulWidget {
  final VoidCallback onDone;
  const LoginPage({super.key, required this.onDone});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool isLogin = false;
  String msg = '';
  Future<void> submit() async {
    final p = await SharedPreferences.getInstance();
    if (isLogin) {
      if (p.getString('email') == emailCtrl.text.trim() && p.getString('pass') == passCtrl.text.trim()) {
        await p.setBool('loggedIn', true);
        widget.onDone();
      } else {
        setState(() => msg = 'Email or password wrong. New user? Create account.');
      }
    } else {
      if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty || passCtrl.text.trim().length < 6) {
        setState(() => msg = 'Name, email and 6+ password likhen');
        return;
      }
      final newId = (100000 + DateTime.now().millisecondsSinceEpoch % 900000).toString();
      await p.setString('name', nameCtrl.text.trim());
      await p.setString('email', emailCtrl.text.trim());
      await p.setString('pass', passCtrl.text.trim());
      await p.setString('id', newId);
      await p.setBool('loggedIn', true);
      widget.onDone();
    }
  }
  Widget field(TextEditingController c, String hint, IconData icon, {bool pass = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(controller: c, obscureText: pass, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Colors.white70), prefixIcon: Icon(icon, color: Colors.pink), filled: true, fillColor: Colors.white10, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none))),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF6A00F4), Color(0xFF1A0033)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(child: Center(child: SingleChildScrollView(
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
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), onPressed: submit, child: Text(isLogin ? 'Login' : 'Create Account', style: const TextStyle(color: Colors.white, fontSize: 18)))),
            TextButton(onPressed: () => setState(() => isLogin = !isLogin), child: Text(isLogin ? 'New user? Create account' : 'Already have account? Login', style: const TextStyle(color: Colors.white))),
          ]),
        ))),
      ),
    );
  }
}

class MainPage extends StatefulWidget {
  final String name;
  final String id;
  final VoidCallback onLogout;
  const MainPage({super.key, required this.name, required this.id, required this.onLogout});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tab = 0;
  List<Map<String, dynamic>> lives = [];
  Timer? timer;
  final colors = [Colors.pink, Colors.blue, Colors.orange, Colors.green, Colors.purple, Colors.teal];
  @override
  void initState() {
    super.initState();
    loadLives();
    timer = Timer.periodic(const Duration(seconds: 3), (_) => loadLives());
  }
  @override
  void dispose() { timer?.cancel(); super.dispose(); }
  Future<void> loadLives() async {
    final list = await dbGetLives();
    if (mounted) setState(() => lives = list);
  }
  Widget homePage() {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF6A00F4), Color(0xFF1A0033)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: Row(children: [
          const CircleAvatar(backgroundColor: Colors.pink, child: Icon(Icons.favorite, color: Colors.white)),
          const SizedBox(width: 10),
          const Text('CRUSH LIVE', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const Spacer(),
          IconButton(onPressed: loadLives, icon: const Icon(Icons.refresh, color: Colors.white)),
        ])),
        Container(width: double.infinity, color: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 6), child: Text('Welcome ${widget.name}  ID: ${widget.id}', style: const TextStyle(fontWeight: FontWeight.bold))),
        const SizedBox(height: 12),
        Expanded(child: lives.isEmpty
          ? const Center(child: Text('Ekhon keu live e nai\nGo Live theke live chalu koren', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 17)))
          : GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
              itemCount: lives.length,
              itemBuilder: (context, i) {
                final live = lives[i];
                final hostName = (live['name'] ?? 'User').toString();
                final hostId = (live['id'] ?? '').toString();
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LivePage(name: widget.name, id: widget.id, isHost: false, hostName: hostName))),
                  child: Container(
                    decoration: BoxDecoration(gradient: LinearGradient(colors: [colors[i % colors.length], Colors.black], begin: Alignment.topCenter, end: Alignment.bottomCenter), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.cyan, width: 1.5)),
                    child: Stack(children: [
                      Center(child: CircleAvatar(radius: 36, backgroundColor: Colors.white24, child: Text(hostName.isNotEmpty ? hostName[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)))),
                      Positioned(top: 8, left: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)), child: const Text('● LIVE', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)))),
                      Positioned(bottom: 10, left: 10, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(hostName, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                        Text('ID: $hostId', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ])),
                    ]),
                  ),
                );
              },
            )),
      ])),
    );
  }
  Widget profilePage() {
    return Container(color: const Color(0xFF0E0A16), child: SafeArea(child: ListView(children: [
      Container(
        margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(20),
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
      Padding(padding: const EdgeInsets.all(16), child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: widget.onLogout, child: const Text('Logout', style: TextStyle(color: Colors.white)))),
    ])));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: tab, children: [
        homePage(),
        LivePage(name: widget.name, id: widget.id, isHost: true),
        const Scaffold(backgroundColor: Color(0xFF1A0033), body: Center(child: Text('Chats coming soon', style: TextStyle(color: Colors.white, fontSize: 20)))),
        profilePage(),
      ]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (i) { setState(() => tab = i); if (i == 0) loadLives(); },
        backgroundColor: const Color(0xFF14002B), selectedItemColor: Colors.pink, unselectedItemColor: Colors.white70, type: BottomNavigationBarType.fixed,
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
  final bool isHost;
  final String? hostName;
  const LivePage({super.key, required this.name, required this.id, required this.isHost, this.hostName});
  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  final commentCtrl = TextEditingController();
  RtcEngine? engine;
  bool joined = false;
  bool ready = false;
  bool muted = false;
  int? remoteUid;
  int viewers = 0;
  String status = 'Loading...';
  Timer? heartbeat;
  final List<String> comments = ['Welcome to Crush Live'];
  @override
  void initState() { super.initState(); init(); }
  Future<void> init() async {
    if (widget.isHost) {
      await [Permission.camera, Permission.microphone].request();
    }
    engine = createAgoraRtcEngine();
    await engine!.initialize(RtcEngineContext(appId: appId));
    engine!.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (c, e) {
        if (mounted) setState(() { joined = true; status = widget.isHost ? 'Live running' : 'Live e dhukechen'; });
      },
      onUserJoined: (c, uid, e) {
        if (mounted) setState(() { remoteUid ??= uid; viewers++; status = 'Viewer joined'; });
      },
      onUserOffline: (c, uid, r) {
        if (mounted) setState(() { if (remoteUid == uid) remoteUid = null; if (viewers > 0) viewers--; });
      },
      onError: (err, msg) {
        if (mounted) setState(() => status = 'Error: $err $msg');
      },
    ));
    await engine!.enableVideo();
    await engine!.enableAudio();
    if (widget.isHost) {
      await engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
      await engine!.startPreview();
      if (mounted) setState(() { ready = true; status = 'Press Start Live'; });
    } else {
      await engine!.setClientRole(role: ClientRoleType.clientRoleAudience);
      if (mounted) setState(() { ready = true; status = 'Joining live...'; });
      await joinLive();
    }
  }
  Future<void> joinLive() async {
    if (engine == null || joined) return;
    if (widget.isHost) {
      await dbPutLive(widget.id, widget.name);
      heartbeat?.cancel();
      heartbeat = Timer.periodic(const Duration(seconds: 10), (_) => dbPutLive(widget.id, widget.name));
      if (mounted) setState(() { joined = true; status = 'Live running - Home e add hoiche'; });
    } else {
      setState(() => status = 'Joining live...');
    }
    await engine!.joinChannel(
      token: token,
      channelId: channel,
      uid: int.parse(widget.id),
      options: ChannelMediaOptions(
        clientRoleType: widget.isHost ? ClientRoleType.clientRoleBroadcaster : ClientRoleType.clientRoleAudience,
        publishCameraTrack: widget.isHost,
        publishMicrophoneTrack: widget.isHost,
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
      ),
    );
  }
  Future<void> endLive() async {
    heartbeat?.cancel();
    if (widget.isHost) await dbDeleteLive(widget.id);
    await engine?.leaveChannel();
    if (!widget.isHost && mounted) {
      Navigator.pop(context);
      return;
    }
    if (mounted) setState(() { joined = false; remoteUid = null; viewers = 0; status = 'Live ended'; });
  }
  void sendComment() {
    if (commentCtrl.text.trim().isEmpty) return;
    setState(() { comments.add('${widget.name}: ${commentCtrl.text.trim()}'); commentCtrl.clear(); });
  }
  @override
  void dispose() {
    heartbeat?.cancel();
    if (widget.isHost && joined) dbDeleteLive(widget.id);
    engine?.leaveChannel();
    engine?.release();
    commentCtrl.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final showRemote = !widget.isHost && remoteUid != null && engine != null;
    final showLocal = widget.isHost && ready && engine != null;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(child: showRemote
            ? AgoraVideoView(controller: VideoViewController.remote(rtcEngine: engine!, canvas: VideoCanvas(uid: remoteUid), connection: const RtcConnection(channelId: channel)))
            : showLocal
                ? AgoraVideoView(controller: VideoViewController(rtcEngine: engine!, canvas: const VideoCanvas(uid: 0)))
                : Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(widget.isHost ? status : 'Waiting for host...\n$status', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18))))),
        SafeArea(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
          Row(children: [
            CircleAvatar(radius: 18, backgroundColor: Colors.pink, child: Text((widget.hostName ?? widget.name)[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            const SizedBox(width: 6),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.isHost ? widget.name : (widget.hostName ?? 'Live'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
              Text(status, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ])),
            if (joined) Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: Text('👁 $viewers', style: const TextStyle(color: Colors.white))),
            if (joined) IconButton(onPressed: endLive, icon: const Icon(Icons.close, color: Colors.white)),
          ]),
          const Spacer(),
          if (joined) ...[
            Align(alignment: Alignment.centerLeft, child: SizedBox(height: 160, width: 280, child: ListView(reverse: true, children: comments.reversed.map((c) => Container(margin: const EdgeInsets.symmetric(vertical: 2), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(16)), child: Text(c, style: const TextStyle(color: Colors.white, fontSize: 14)))).toList()))),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: commentCtrl, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'Say something...', hintStyle: const TextStyle(color: Colors.white70), filled: true, fillColor: Colors.black45, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none)), onSubmitted: (_) => sendComment())),
              if (widget.isHost) IconButton(onPressed: () async { muted = !muted; await engine?.muteLocalAudioStream(muted); setState(() {}); }, icon: Icon(muted ? Icons.mic_off : Icons.mic, color: Colors.white)),
              if (widget.isHost) IconButton(onPressed: () => engine?.switchCamera(), icon: const Icon(Icons.flip_camera_ios, color: Colors.white)),
            ]),
          ] else if (widget.isHost)
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), onPressed: ready ? joinLive : null, child: const Text('Start Live', style: TextStyle(color: Colors.white, fontSize: 18)))),
        ]))),
      ]),
    );
  }
}