import 'dart:math';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:device_apps/device_apps.dart'; // only works on Android for app launching

void main() {
  runApp(const SoulmateAI());
}

class SoulmateAI extends StatelessWidget {
  const SoulmateAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Soulmate.AI',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF2B1B3D),
      ),
      home: const VoiceHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class VoiceHomePage extends StatefulWidget {
  const VoiceHomePage({super.key});

  @override
  State<VoiceHomePage> createState() => _VoiceHomePageState();
}

class _VoiceHomePageState extends State<VoiceHomePage> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _text = "Press mic and speak";
  final AudioPlayer _player = AudioPlayer();
  final FlutterTts _tts = FlutterTts();

  final List<String> _relaxingTracks = [
    'assets/audio/calm&ambient.mp3',
    'assets/audio/calmind.mp3',
    'assets/audio/just-relax.mp3',
    'assets/audio/relax1.mp3',
    'assets/audio/relax2.mp3',
    'assets/audio/relax3.mp3',
    'assets/audio/soothing.mp3',
    'assets/audio/soothing2.mp3',
  ];

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await Permission.microphone.request();
    await Permission.speech.request();
  }

  Future<void> _speak(String text) async {
    await _tts.setLanguage("en-IN");
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  void _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(onResult: (result) {
        final userSpeech = result.recognizedWords.toLowerCase();
        setState(() {
          _text = userSpeech;
        });
        _handleCommand(userSpeech);
      });
    } else {
      setState(() {
        _text = "Speech not available";
      });
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
  }

  void _handleCommand(String command) {
    if (command.contains("play") ||
        command.contains("relax") ||
        command.contains("music") ||
        command.contains("shant") ||
        command.contains("soothe")) {
      _playRandomRelaxingMusic();
      _speak("Playing a soothing track for you");
    } 
    else if (command.contains("time")) {
      String time = DateFormat('hh:mm a').format(DateTime.now());
      _speak("The time is $time");
    } 
    else if (command.contains("date")) {
      String date = DateFormat('MMMM d, y').format(DateTime.now());
      _speak("Today's date is $date");
    }
    else if (command.contains("motivate") || command.contains("encourage")) {
      _speak("You are stronger than you think. Believe in yourself.");
    }
    else if (command.contains("open youtube")) {
      _launchApp("com.google.android.youtube");
    }
    else if (command.contains("open whatsapp")) {
      _launchApp("com.whatsapp");
    }
    else if (command.contains("open chrome")) {
      _launchApp("com.android.chrome");
    }
  }

  void _launchApp(String packageName) async {
    bool isInstalled = await DeviceApps.isAppInstalled(packageName);
    if (isInstalled) {
      DeviceApps.openApp(packageName);
      _speak("Opening app");
    } else {
      _speak("App not installed");
    }
  }

  void _playRandomRelaxingMusic() {
    final random = Random();
    final track = _relaxingTracks[random.nextInt(_relaxingTracks.length)];
    _player.stop();
    _player.play(AssetSource(track.replaceFirst('assets/', '')));
    setState(() {
      _text = "Playing relaxing music...";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Text(
                _text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
            Positioned(
              top: 20,
              left: 20,
              child: const Text(
                "Soulmate.AI",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            Positioned(
              bottom: 40,
              right: 40,
              child: FloatingActionButton(
                backgroundColor: Colors.purpleAccent,
                onPressed: _isListening ? _stopListening : _startListening,
                child: Icon(_isListening ? Icons.mic_off : Icons.mic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
