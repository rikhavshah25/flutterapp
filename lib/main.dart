import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tailored Trends',
      debugShowCheckedModeBanner:false,
      theme: ThemeData(
      scaffoldBackgroundColor: Colors.white,
      useMaterial3:true,
      
      ),
        
      home: const HomePage(),
    
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});    

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              // Profile Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [

                  // Profile section
                  Row(
                    children: [

                      const CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.grey,
                        child: Icon(Icons.person),
                      ),

                      const SizedBox(width: 12),

                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [

                          Text(
                            'Hello!',
                            style: TextStyle(fontSize: 16),
                          ),

                          Text(
                            'Rikhav',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                        ],
                      ),

                    ],
                  ),

                  // Notification section
                  Container(
                    width: 48,
                    height: 48,

                    decoration: const BoxDecoration(
                      color: Color(0xFFE0E0E0),
                      shape: BoxShape.circle,
                    ),

                    child: const Icon(
                      Icons.notifications,
                      color: Colors.black,
                    ),
                  ),

                ],
              ),

            ],
          ),
        ),
      ),
    );
  }
}
