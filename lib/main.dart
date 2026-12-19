import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(HandxMusicApp());
}

class HandxMusicApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HANDX Music',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.orange,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  String msg = '';

  Future<void> login() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passCtrl.text.trim(),
      );
      Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => PlayerScreen()));
    } catch (e) {
      setState(() { msg = 'Login failed: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('HANDX MUSIC', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.orange)),
            SizedBox(height: 8),
            Text('Login to listen', style: TextStyle(color: Colors.grey)),
            SizedBox(height: 24),
            TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            SizedBox(height: 12),
            TextField(controller: passCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
            SizedBox(height: 20),
            ElevatedButton(onPressed: login, style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: Size(double.infinity, 50)), child: Text('LOGIN', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
            SizedBox(height: 12),
            Text(msg, style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}

class PlayerScreen extends StatefulWidget {
  @override
  _PlayerScreenState createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final player = AudioPlayer();
  int current = 0;
  bool playing = false;

  final songs = [
    {'title': 'HANDX Anthem', 'artist': 'HANDX', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'},
    {'title': 'Kampala Nights', 'artist': 'HANDX', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3'},
    {'title': 'Nsangi Vibes', 'artist': 'HANDX', 'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3'},
  ];

  Future<void> playSong(int i) async {
    setState(() { current = i; playing = true; });
    await player.setUrl(songs[i]['url']!);
    player.play();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('HANDX MUSIC'), backgroundColor: Colors.orange, foregroundColor: Colors.black),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(Icons.music_note, size: 100, color: Colors.orange),
                SizedBox(height: 12),
                Text(songs[current]['title']!, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(songs[current]['artist']!, style: TextStyle(color: Colors.grey)),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(icon: Icon(Icons.skip_previous, size: 40), onPressed: () { if (current > 0) playSong(current - 1); }),
                    IconButton(
                      icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, size: 70, color: Colors.orange),
                      onPressed: () async {
                        if (playing) { await player.pause(); } else { await playSong(current); }
                        setState(() { playing = !playing; });
                      },
                    ),
                    IconButton(icon: Icon(Icons.skip_next, size: 40), onPressed: () { if (current < songs.length - 1) playSong(current + 1); }),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: songs.length,
              itemBuilder: (context, i) => ListTile(
                leading: Icon(Icons.music_note, color: current == i ? Colors.orange : Colors.white),
                title: Text(songs[i]['title']!),
                subtitle: Text(songs[i]['artist']!),
                trailing: current == i ? Icon(Icons.equalizer, color: Colors.orange) : null,
                onTap: () => playSong(i),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
