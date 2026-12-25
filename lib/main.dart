import 'package:flutter/material.dart';import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

const appId = '9b2acd24ee6742eabda08ad82d4251a1';
const token = '007eJxTYGjf4cjc4VLps9O95uDtWLPY7XX/rCNLzG4Gyty8tnuNobsCg4WJuaF5kqF5crKRhYlRUqKlaaqxqXGimZm5gbGBiYGZqphedkMgIwOjjAArEwMjGIL4PAwpqbn5uskZiXl5qTkMDExwGRYGQwMDQwCuriBx';
const channel = 'CrushLive';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try{await Firebase.initializeApp();}catch(e){}
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: MainPage()));
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});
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
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF6A00F4), Color(0xFF1A0033)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
      ),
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
          Container(width: double.infinity, color: Colors.orange, padding: const EdgeInsets.symmetric(vertical: 6), child: const Text('Welcome to Crush Live', style: TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(chips.length, (i) => ChoiceChip(label: Text(chips[i]), selected: chip == i, onSelected: (_) => setState(() => chip = i), selectedColor: Colors.cyan)),
          ),
          const SizedBox(height: 12),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.pink, Colors.purple]), borderRadius: BorderRadius.circular(16)),
            child: const Row(children: [
              Icon(Icons.card_giftcard, color: Colors.white, size: 40),
              SizedBox(width: 12),
              Expanded(child: Text('Lottery Draw\nOnly 5000 Diamonds', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
            ]),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
              itemCount: lives.length,
              itemBuilder: (context, i) {
                final live = lives[i];
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LivePage())),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [live[2] as Color, Colors.black], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.cyan, width: 1.5),
                    ),
                    child: Stack(children: [
                      Center(child: CircleAvatar(radius: 36, backgroundColor: Colors.white24, child: Text((live[0] as String)[0], style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)))),
                      Positioned(top: 8, left: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)))),
                      Positioned(top: 8, right: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: Text('${live[1]}', style: const TextStyle(color: Colors.white, fontSize: 12)))),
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

  Widget menuRow(IconData icon, String title, Color color) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: const Color(0xFF1B1426), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white24)),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.25), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: color, size: 26),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 19))),
        const Icon(Icons.chevron_right, color: Colors.white70),
      ]),
    );
  }

  Widget statBox(IconData icon, String number, String label, Color color) {
    return Expanded(
      child: Column(children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 6),
        Text(number, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 15)),
      ]),
    );
  }

  Widget profilePage() {
    return Container(
      color: const Color(0xFF0E0A16),
      child: SafeArea(
        child: ListView(children: [
          Container(
            color: const Color(0xFF6A00F4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              const CircleAvatar(backgroundColor: Colors.pink, child: Icon(Icons.favorite, color: Colors.white)),
              const SizedBox(width: 12),
              const Text('CRUSH LIVE', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(onPressed: () {}, icon: const Icon(Icons.notifications, color: Colors.white)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.emoji_events, color: Colors.amber)),
            ]),
          ),
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF8B2BE2), Color(0xFF3B0066)]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(children: [
              Column(children: [
                const Text('KING', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.amber, width: 3)),
                  child: const CircleAvatar(radius: 42, backgroundColor: Colors.pink, child: Text('N', style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold))),
                ),
              ]),
              const SizedBox(width: 18),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Nobab', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('ID: 533', style: TextStyle(color: Colors.white70, fontSize: 17)),
                ]),
              ),
            ]),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1B1426), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white24)),
            child: Column(children: [
              Row(children: [
                Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(24)), child: const Text('Coins 240', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 18)))),
                const SizedBox(width: 12),
                Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(24)), child: const Text('L.V. 10', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 18)))),
              ]),
              const SizedBox(height: 18),
              Row(children: [
                statBox(Icons.people, '0', 'Friends', Colors.purpleAccent),
                statBox(Icons.favorite_border, '9', 'Followers', Colors.pink),
                statBox(Icons.person_add, '0', 'Following', Colors.amber),
              ]),
            ]),
          ),
          menuRow(Icons.manage_accounts, 'Edit profile', Colors.purpleAccent),
          menuRow(Icons.article, 'My Posts', Colors.pink),
          menuRow(Icons.account_balance_wallet, 'Wallet', Colors.cyan),
          menuRow(Icons.send, 'Send coins', Colors.amber),
          menuRow(Icons.settings, 'Settings', Colors.green),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      const LivePage(),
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
  const LivePage({super.key});
  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  final nameCtrl = TextEditingController(text: 'Nobab');
  final commentCtrl = TextEditingController();
  late final RtcEngine engine;
  bool joined = false;
  bool ready = false;
  bool muted = false;
  bool following = false;
  int? remoteUid;
  int hearts = 0;
  String status = 'Write name and press Start Live';
  final List<String> comments = ['Welcome to Crush Live'];

  @override
  void initState() {
    super.initState();
    init();
  }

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
    if (nameCtrl.text.trim().isEmpty) {
      setState(() => status = 'Write your name first');
      return;
    }
    setState(() => status = 'Joining live...');
    await engine.joinChannel(
      token: token,
      channelId: channel,
      uid: 533,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
      ),
    );
  }

  Future<void> endLive() async {
    await engine.leaveChannel();
    setState(() { joined = false; remoteUid = null; status = 'Live ended'; });
  }

  void sendComment() {
    if (commentCtrl.text.trim().isEmpty) return;
    setState(() {
      comments.add('${nameCtrl.text.trim()}: ${commentCtrl.text.trim()}');
      commentCtrl.clear();
    });
  }

  void sendGift() {
    setState(() => comments.add('${nameCtrl.text.trim()} sent a Gift!'));
  }

  @override
  void dispose() {
    engine.leaveChannel();
    engine.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = nameCtrl.text.trim().isEmpty ? 'Nobab' : nameCtrl.text.trim();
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
                  Container(
                    padding: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(30)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      CircleAvatar(radius: 18, backgroundColor: Colors.pink, child: Text(name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 6),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        const Text('ID: 533', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      ]),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => setState(() => following = !following),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: following ? Colors.grey : Colors.pink, borderRadius: BorderRadius.circular(20)),
                          child: Text(following ? 'Following' : 'Follow', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      ),
                    ]),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20)),
                    child: Text('${remoteUid != null ? 2 : 1}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ),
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
                  child: SizedBox(
                    height: 160,
                    width: 280,
                    child: ListView(
                      reverse: true,
                      children: comments.reversed.map((c) => Container(
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(16)),
                        child: Text(c, style: const TextStyle(color: Colors.white, fontSize: 14)),
                      )).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: commentCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Say something...',
                        hintStyle: const TextStyle(color: Colors.white70),
                        filled: true,
                        fillColor: Colors.black45,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      ),
                      onSubmitted: (_) => sendComment(),
                    ),
                  ),
                  IconButton(onPressed: sendGift, icon: const Icon(Icons.card_giftcard, color: Colors.pink, size: 28)),
                  IconButton(onPressed: () => setState(() => hearts++), icon: const Icon(Icons.favorite, color: Colors.red, size: 28)),
                  if (hearts > 0) Text('$hearts', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: () async {
                      muted = !muted;
                      await engine.muteLocalAudioStream(muted);
                      setState(() {});
                    },
                    icon: Icon(muted ? Icons.mic_off : Icons.mic, color: Colors.white),
                  ),
                  IconButton(onPressed: () => engine.switchCamera(), icon: const Icon(Icons.flip_camera_ios, color: Colors.white)),
                ]),
              ] else ...[
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Write your name',
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.black54,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                    onPressed: ready ? startLive : null,
                    child: const Text('Start Live', style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}