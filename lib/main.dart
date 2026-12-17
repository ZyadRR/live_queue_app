import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_starter/core/di/injection_container.dart' as di;
import 'package:flutter_clean_starter/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter_clean_starter/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter_clean_starter/features/queue/presentation/pages/entry_page.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await di.init();
  runApp(const OfficeHoursApp());
}

class OfficeHoursApp extends StatelessWidget {
  const OfficeHoursApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Office Hours Queue',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const AuthGate(),
    );
  }
}

/// Signs in anonymously, then shows the entry page.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di.sl<AuthCubit>()..signInAnonymously(),
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            return EntryPage(uid: state.user.uid);
          }
          if (state is Autherror) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.msg),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<AuthCubit>().signInAnonymously(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        },
      ),
    );
  }
}