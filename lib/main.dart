import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

// Router
import 'core/router/app_router.dart';

// Services
import 'core/ws/ws_service.dart';
import 'core/services/permission_service.dart';

// Providers
import 'feature/auth/presentation/providers/auth_provider.dart';
import 'feature/workshop/presentation/provider/workshop_provider.dart';
import 'feature/comments/presentation/providers/mechanic_comment_provider.dart';

// CHAT
import 'feature/chat/presentation/providers/chat_provider.dart';
import 'feature/chat/data/datasources/chat_remote_datasource.dart';
import 'feature/chat/data/repositories/chat_repository_impl.dart';
import 'feature/chat/domain/usecases/get_messages_usecase.dart';

// ✅ EVALUATE (NUEVO)
import 'feature/evaluate/presentation/providers/evaluate_provider.dart';
import 'feature/evaluate/data/datasources/evaluate_remote_datasource.dart';
import 'feature/evaluate/data/repositories/evaluate_repository_impl.dart';
import 'feature/evaluate/domain/usecases/get_random_questions_usecase.dart';
import 'feature/evaluate/domain/usecases/send_exam_usecase.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ✅ AUTH
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        // ✅ WEBSOCKET
        ChangeNotifierProvider(create: (_) => WsService.instance),

        // ✅ WORKSHOP
        ChangeNotifierProvider(create: (_) => WorkshopProvider()),

        // ✅ COMMENTS
        ChangeNotifierProvider(create: (_) => MechanicCommentProvider()),

        // ✅ CHAT
        ChangeNotifierProvider(
          create: (context) {
            final ws = context.read<WsService>();

            final dataSource = ChatRemoteDataSource();
            final repo = ChatRepositoryImpl(dataSource);

            return ChatProvider(getUseCase: GetMessagesUseCase(repo), ws: ws);
          },
        ),

        // ✅✅✅ EVALUATE PROVIDER (AQUÍ VA)
        ChangeNotifierProvider(
          create: (_) {
            final datasource = EvaluateRemoteDatasource();
            final repository = EvaluateRepositoryImpl(datasource);

            return EvaluateProvider(
              GetRandomQuestionsUseCase(repository),
              SendExamUseCase(repository),
            );
          },
        ),
      ],

      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: appRouter,
        scaffoldMessengerKey: rootScaffoldMessengerKey,
      ),
    );
  }
}
