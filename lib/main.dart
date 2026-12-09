import 'package:bloc_imp/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'common/app_bloc_observer.dart';
import 'drawerScreens/bloc/profile_setting_block.dart';
import 'login/bloc/login_bloc.dart';
import 'login/bloc/signup_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LoginBloc>(
          create: (context) => LoginBloc(),
        ),
        BlocProvider<SignupBloc>(
          create: (context) => SignupBloc(),
        ),
        BlocProvider<ProfileSettingBloc>(
          create: (context) => ProfileSettingBloc(),
        ),
      ],
      child: MaterialApp.router(
        title: 'My App',
        debugShowCheckedModeBanner: false,
        routerConfig: appRouter,
      ),
    );
  }
}
