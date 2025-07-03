import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sosunhas/app_remote_config_service.dart';

class PanicButtonScreen extends StatefulWidget {
  const PanicButtonScreen({super.key});

  @override
  State<PanicButtonScreen> createState() => _PanicButtonScreenState();
}

class _PanicButtonScreenState extends State<PanicButtonScreen>
    with SingleTickerProviderStateMixin {
  bool _isRecording = false;
  bool _isPaused = false;
  bool _isMicMuted = false;
  String? _audioPath;
  Position? _position;
  late FlutterSoundRecorder _recorder;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  Timer? _fadeTimer;

  @override
  void initState() {
    super.initState();
    _recorder = FlutterSoundRecorder();
    _animController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnim = Tween<double>(begin: 0.3, end: 1.0).animate(_animController);
    _initRecorder();
  }

  Future<void> _initRecorder() async {
    await _recorder.openRecorder();
    await Permission.microphone.request();
    await Permission.locationWhenInUse.request();
  }

  Future<void> _startRecording() async {
    setState(() {
      _isRecording = true;
      _isPaused = false;
      _isMicMuted = false;
    });

    // Animação
    _animController.repeat(reverse: true);

    // Localização
    _position = await Geolocator.getCurrentPosition();

    // Path
    final tempDir = await getTemporaryDirectory();
    _audioPath = '${tempDir.path}/panic_audio.aac';

    await _recorder.startRecorder(
      toFile: _audioPath,
      codec: Codec.aacADTS,
      bitRate: 128000,
      sampleRate: 44100,
    );
  }

  Future<void> _pauseRecording() async {
    await _recorder.pauseRecorder();
    setState(() => _isPaused = true);
  }

  Future<void> _resumeRecording() async {
    await _recorder.resumeRecorder();
    setState(() => _isPaused = false);
  }

  Future<void> _muteMic() async {
    setState(() => _isMicMuted = true);
    // Não há mute nativo, simula
    await _recorder.pauseRecorder();
  }

  Future<void> _unmuteMic() async {
    setState(() => _isMicMuted = false);
    await _recorder.resumeRecorder();
  }

  Future<void> _stopRecordingAndSave() async {
    _animController.stop();
    await _recorder.stopRecorder();

    final uid = FirebaseAuth.instance.currentUser?.uid;
    final lat = _position?.latitude;
    final lng = _position?.longitude;
    final timestamp = DateTime.now().toIso8601String();

    // Salva áudio, coordenadas e data/hora no Firestore
    final callRef = FirebaseFirestore.instance.collection('panic_calls').doc();
    await callRef.set({
      'uid': uid,
      'latitude': lat,
      'longitude': lng,
      'timestamp': timestamp,
      'audioPath': _audioPath,
    });

    final emergencyUrl = AppRemoteConfigService.emergencyTriggerUrl;
    // Chama webhook de disparo para contato emergência
    await http.post(
      Uri.parse(emergencyUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'uid': uid, 'latitude': lat, 'longitude': lng}),
    );

    setState(() {
      _isRecording = false;
      _isPaused = false;
      _isMicMuted = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Chamado de emergência enviado com sucesso!'),
    ));
  }

  @override
  void dispose() {
    _recorder.closeRecorder();
    _animController.dispose();
    _fadeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Agendar unha com manicure:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: _isRecording ? null : _startRecording,
            child: AnimatedOpacity(
              opacity: _isRecording ? 0.5 : 1.0,
              duration: const Duration(milliseconds: 350),
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: _isRecording ? Colors.grey[300] : const Color(0xFFD8006C),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.14),
                        blurRadius: 8,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Center(
                  child: Text(
                    "Clique Aqui",
                    style: TextStyle(
                      fontSize: 26,
                      color: _isRecording ? Colors.grey[600] : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Fade "Gravando..."
          if (_isRecording)
            FadeTransition(
              opacity: _fadeAnim,
              child: const Text(
                'Gravando...',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                  fontSize: 17,
                ),
              ),
            ),
          if (_isRecording)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(
                    _isPaused ? Icons.play_arrow : Icons.pause,
                    color: Colors.pink[400],
                  ),
                  onPressed:
                      _isPaused ? _resumeRecording : _pauseRecording,
                ),
                IconButton(
                  icon: Icon(
                    _isMicMuted ? Icons.mic_off : Icons.mic,
                    color: Colors.pink[400],
                  ),
                  onPressed: _isMicMuted ? _unmuteMic : _muteMic,
                ),
              ],
            ),
          if (_isRecording)
            ElevatedButton(
              onPressed: _stopRecordingAndSave,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink[400],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  )),
              child: const Text('Parar', style: TextStyle(fontSize: 16)),
            ),
        ],
      ),
    );
  }
}
