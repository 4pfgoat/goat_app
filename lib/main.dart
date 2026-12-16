import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

const FirebaseOptions _firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyBrd5UjSlj_fke4kKolNnWjX9cl05MlAuc',
  authDomain: 'goat-app-30aaf.firebaseapp.com',
  projectId: 'goat-app-30aaf',
  storageBucket: 'goat-app-30aaf.firebasestorage.app',
  messagingSenderId: '649046684775',
  appId: '1:649046684775:web:c625230feb459c33e8d0c2',
  measurementId: 'G-CFK0MTP8TR',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: _firebaseOptions);
  } catch (_) {}
  runApp(const GoatApp());
}

class GoatApp extends StatelessWidget {
  const GoatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '4PF // GOAT HUB',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F5F1),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF059669),
          brightness: Brightness.light,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return GoatHomeScreen(user: snapshot.data!);
        }
        return const GoatLoginScreen();
      },
    );
  }
}

class GoatLoginScreen extends StatefulWidget {
  const GoatLoginScreen({super.key});

  @override
  State<GoatLoginScreen> createState() => _GoatLoginScreenState();
}

class _GoatLoginScreenState extends State<GoatLoginScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _signIn(AuthProvider provider) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        await FirebaseAuth.instance.signInWithProvider(provider);
      }
    } on FirebaseAuthException catch (e) {
      if (kIsWeb && (e.code == 'popup-blocked' || e.code == 'internal-error')) {
        await FirebaseAuth.instance.signInWithRedirect(provider);
        return;
      }
      setState(() => _error = '${e.code}: ${e.message ?? ""}');
    } catch (e) {
      if (kIsWeb) {
        try {
          await FirebaseAuth.instance.signInWithRedirect(provider);
          return;
        } catch (e2) {
          setState(() => _error = 'Ошибка входа: $e / $e2');
        }
      } else {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFE5E3DC)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFECFDF5),
                      child: Icon(Icons.bolt, size: 32, color: Color(0xFF059669)),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '4PF // GOAT HUB',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Вход в приложение через Google или GitHub',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF6B6A65)),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: _loading
                            ? null
                            : () => _signIn(GoogleAuthProvider()),
                        icon: const Icon(Icons.g_mobiledata, size: 28),
                        label: const Text('Войти через Google'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: _loading
                            ? null
                            : () => _signIn(GithubAuthProvider()),
                        icon: const Icon(Icons.code),
                        label: const Text('Войти через GitHub'),
                      ),
                    ),
                    if (_loading) ...[
                      const SizedBox(height: 18),
                      const CircularProgressIndicator(),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GoatHomeScreen extends StatefulWidget {
  final User user;
  const GoatHomeScreen({super.key, required this.user});

  @override
  State<GoatHomeScreen> createState() => _GoatHomeScreenState();
}

class _GoatHomeScreenState extends State<GoatHomeScreen> {
  final _goals = [
    {'title': 'Настроить сайт 4pfgoat.github.io', 'done': true},
    {'title': 'Подключить вход Google и GitHub', 'done': true},
    {'title': 'Проверить сборку APK и Web', 'done': false},
  ];

  final _controller = TextEditingController();

  void _addGoal() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _goals.insert(0, {'title': text, 'done': false});
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user.displayName ?? widget.user.email ?? 'Пользователь';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          '4PF // GOAT HUB',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF059669),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Привет, $name',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.user.email != null)
                  Text(
                    widget.user.email!,
                    style: const TextStyle(color: Colors.white70),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'Новая цель...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE5E3DC)),
                    ),
                  ),
                  onSubmitted: (_) => _addGoal(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _addGoal,
                child: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._goals.map(
            (g) => Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFE5E3DC)),
              ),
              child: CheckboxListTile(
                value: g['done'] as bool,
                title: Text(g['title'] as String),
                onChanged: (val) => setState(() => g['done'] = val ?? false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
