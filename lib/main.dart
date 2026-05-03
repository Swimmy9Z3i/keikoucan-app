import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/record_detail_screen.dart';

/// Firebaseが正常に初期化されたかどうか
bool firebaseInitialized = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Firestoreのオフライン永続化を有効化
    // オフライン時もローカルキャッシュで動作し、オンライン復帰時に自動同期
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    firebaseInitialized = true;
  } catch (e) {
    debugPrint('Firebase初期化エラー: $e');
    debugPrint('Firebase未接続の状態でアプリを起動します。');
    debugPrint('flutterfire configure を実行してfirebase_options.dartを設定してください。');
    firebaseInitialized = false;
  }

  runApp(const KeikoCanApp());
}

class KeikoCanApp extends StatelessWidget {
  const KeikoCanApp({super.key});

  /// Web で /records/:id にアクセスされた場合はそのままその画面を表示する
  Widget _resolveHome() {
    if (kIsWeb) {
      final path = Uri.base.path;
      if (path.startsWith('/records/')) {
        final id = path
            .substring('/records/'.length)
            .split('/')
            .first
            .split('?')
            .first;
        if (id.isNotEmpty) {
          return RecordDetailScreen(recordId: id);
        }
      }
    }
    return const HomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '携行缶販売記録',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ja', 'JP'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ja', 'JP'),
      ],
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          elevation: 2,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
            textStyle:
                const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          contentPadding:
              EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      home: _resolveHome(),
    );
  }
}
