import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'data/database/app_database.dart';
import 'data/repositories/sqflite_task_repository.dart';
import 'data/repositories/task_repository.dart';
import 'ui/home/home_view_model.dart';
import 'ui/shell/app_shell.dart';
import 'ui/profile/profile_view_model.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'ui/auth/auth_view_model.dart';
import 'data/repositories/auth_repository.dart';
import 'ui/auth/auth_view_model.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/user_profile_repository.dart';
import 'ui/auth/auth_view_model.dart';

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<TaskRepository>(
          create: (_) => SqfliteTaskRepository(AppDatabase.instance),
          dispose: (_, repo) => repo.dispose(),
        ),

        Provider<AuthRepository>(create: (_) => AuthRepository()),

        Provider<UserProfileRepository>(create: (_) => UserProfileRepository()),

        ChangeNotifierProvider<AuthViewModel>(
          create: (context) => AuthViewModel(
            context.read<AuthRepository>(),
            context.read<UserProfileRepository>(),
          ),
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (_) => ProfileViewModel(),
        ),

        Provider<NotificationRepository>(
          create: (_) => NotificationRepository(AppDatabase.instance),
        ),

        ChangeNotifierProvider<HomeViewModel>(
          create: (context) => HomeViewModel(context.read<TaskRepository>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'My Tasks',
        theme: buildAppTheme(),
        home: const AppShell(),
      ),
    );
  }
}
