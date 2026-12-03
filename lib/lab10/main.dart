import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bloc/appBloc.dart';
import 'bloc/appEvent.dart';
import 'bloc/appState.dart';
import 'bloc/searchBloc.dart';
import 'bloc/securityBloc.dart';
import 'data/hiveService.dart';
import 'screens/homeShell.dart';
import 'screens/userSelectScreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp(repository: HiveService.instance));
}

class MyApp extends StatelessWidget {
  final HiveService repository;

  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AppBloc>(
          create: (_) => AppBloc(repository)..add(const AppStarted()),
        ),
        BlocProvider<SearchBloc>(create: (_) => SearchBloc()),
        BlocProvider<SecurityBloc>(create: (_) => SecurityBloc(repository)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: Colors.white,
          useMaterial3: true,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          textTheme: GoogleFonts.ralewayTextTheme(),
          primaryTextTheme: GoogleFonts.ralewayTextTheme(),
        ),
        home: const RootGate(),
      ),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppBloc, AppState>(
      builder: (context, state) {
        if (state.status == AppStatus.failure) {
          return _StartupFailure(message: state.errorMessage);
        }
        if (state.status != AppStatus.success) {
          return const _StartupLoading();
        }
        return state.currentUser == null
            ? const UserSelectScreen()
            : const HomeShell();
      },
    );
  }
}

class _StartupLoading extends StatelessWidget {
  const _StartupLoading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFFFF6B35)),
            SizedBox(height: 16),
            Text(
              'Открываем зашифрованные боксы Hive…',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartupFailure extends StatelessWidget {
  final String? message;

  const _StartupFailure({this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 40,
                color: Color(0xFFD32F2F),
              ),
              const SizedBox(height: 12),
              const Text(
                'Не удалось загрузить данные',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                message ?? 'Неизвестная ошибка',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () =>
                    context.read<AppBloc>().add(const AppStarted()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
