import 'package:bloc_imp/app_router.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FirstLoginScreen extends StatefulWidget {
  const FirstLoginScreen({super.key});
  @override
  State<FirstLoginScreen> createState() => _FirstLoginScreenState();

}

class _FirstLoginScreenState extends State<FirstLoginScreen> {
  @override
  Widget build(BuildContext context) {
   return Scaffold(
     body: Stack(
       fit: StackFit.expand,
       children: [
         Image(
           image: AssetImage('assets/images/app_background.png'),
           fit: BoxFit.cover,
         ),

         SafeArea(
             child: Padding(
                 padding: const EdgeInsets.all(8.0),
                 child: Column(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     Image(
                       image: AssetImage('assets/images/app_logo_txt.png'),
                       width: 120,
                       height: 120,
                       fit: BoxFit.contain,
                     ),
                     SizedBox(height: 20),
                     Text(
                       'Begin Your \nJourney With Us',
                       style: TextStyle(
                         fontSize: 24,
                         fontWeight: FontWeight.bold,
                         color: Colors.white,
                       ),
                       textAlign: TextAlign.center,
                     ),
                     SizedBox(height: 10),
                     Text(
                       'Explore the nature, meet new people, healthy and fun activities and many more...',
                       style: TextStyle(
                         fontSize: 16,
                         color: Colors.white70,
                       ),
                       textAlign: TextAlign.center,
                     ),
                     SizedBox(height: 56),
                     ElevatedButton(
                       style: ElevatedButton.styleFrom(
                           minimumSize: const Size(double.infinity, 48),
                         backgroundColor: Colors.transparent,
                         foregroundColor: Colors.white,
                         shape: RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(10),
                           side: BorderSide(
                             color: Colors.white,
                             width: 2,
                           ),)
                         ),
                       onPressed: () {
                         // Navigate to the login screen
                         context.push(AppRoutes.signup);
                       },
                       child: Text('Sign Up', style: TextStyle(fontSize: 18)),
                     ),

                     SizedBox(height: 16),

                     Row(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         Text(
                           'Already have an account?',
                           style: TextStyle(
                             fontSize: 16,
                             color: Colors.white70,
                           ),
                         ),
                         TextButton(
                           onPressed: () {
                             context.push(AppRoutes.login); // Navigate to the login screen
                             // Navigate to the login screen
                           },
                           child: Text(
                             'Login',
                             style: TextStyle(
                               fontSize: 16,
                               color: Colors.white,
                               fontWeight: FontWeight.bold,
                             ),
                           ),
                         ),
                       ],
                     ),



                   ],
                 )
             )



         )

       ],
     ),

   );
  }

}