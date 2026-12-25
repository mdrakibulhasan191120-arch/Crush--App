import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

const appId = '84717b17cc2842ba95e353a667030406';
const token = '007eJxTYGjf4cjc4VLps9O95uDtWLPY7XX/rCNLzG4Gyty8tnuNobsCg4WJuaF5kqF5crKRhYlRUqKlaaqxqXGimZm5gbGBiYGZqphedkMgIwOjjAArEwMjGIL4PAwpqbn5uskZiXl5qTkMDExwGRYGQwMDQwCuriBx';
const channel = 'demo-channel';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Home()));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final nameCtrl = TextEditingController();
  late final RtcEngine engine;
  bool joined = false;
  bool ready = false;
  int? remoteUid;
  String status = 'নাম লিখে Start Live চাপুন';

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
      onJoinChannelSuccess: (c, e) => setState(() { joined = true; status = 'Live চলছে 🔴'; }),
      onUserJoined: (c, uid, e) => setState(() => remoteUid = uid),
      onUserOffline: (c, uid, r) => setState(() => remoteUid = null),
      onError: (err, msg) => setState(() => status = 'Error: $err'),
    ));
    await engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await engine.enableVideo();
    await engine.startPreview();
    setState(() => ready = true);
  }

  Future<void> startLive() async {
    if (nameCtrl.text.trim().isEmpty) {
      setState(() => status = 'আগে আপনার নাম লিখুন');
      return;
    }
    setState(() => status = 'Live-এ ঢুকছি...');
    await engine.joinChannel(
      token: token,
      channelId: channel,
      uid: 1001,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
      ),
    );
  }

  @override
  void dispose() {
    engine.leaveChannel();
    engine.release();
    super.dispose();
  }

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
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                const Text('Crush', style: TextStyle(color: Colors.pink, fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                Text(status, style: const TextStyle(color: Colors.white)),
              ]),
              const Spacer(),
              if (!joined) ...[
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'আপনার নাম লিখুন',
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