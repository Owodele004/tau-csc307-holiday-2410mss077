
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const StudentIDApp());
}

class StudentIDApp extends StatefulWidget {
  const StudentIDApp({super.key});

  @override
  State<StudentIDApp> createState() => _StudentIDAppState();
}

class _StudentIDAppState extends State<StudentIDApp> {
  bool isDarkMode = false;

  void toggleTheme(bool value) {
    setState(() {
      isDarkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Digital ID',

      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),

      home: StudentProfileScreen(
        isDarkMode: isDarkMode,
        onThemeChanged: toggleTheme,
      ),
    );
  }
}

class StudentProfileScreen extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const StudentProfileScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Student Digital ID',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            // Profile Avatar
            const CircleAvatar(
              radius: 55,
              backgroundColor: Colors.blue,
              child: Icon(
                Icons.person,
                size: 65,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 16),

            // Student Name
            Text(
              'Abisade Owodele',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Software Engineering Student',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            // Academic Information Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),

                child: Column(
                  children: const [
                    InfoTile(
                      icon: Icons.badge_outlined,
                      title: 'Matric Number',
                      value: '24/10MSS077',
                      copyable: true,
                    ),

                    Divider(),

                    InfoTile(
                      icon: Icons.school_outlined,
                      title: 'Department',
                      value: 'Software Engineering',
                    ),

                    Divider(),

                    InfoTile(
                      icon: Icons.layers_outlined,
                      title: 'Academic Level',
                      value: '300 Level',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // About Section
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'About Me',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Card(
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'I am a Software Engineering student passionate '
                      'about technology, software development and '
                      'building innovative digital solutions.',
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Contact Section
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Contact Information',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Card(
              child: Column(
                children: const [
                  ContactTile(
                    icon: Icons.email_outlined,
                    title: 'Email',
                    value: 'johnson@gmail.com',
                  ),

                  ContactTile(
                    icon: Icons.phone_outlined,
                    title: 'Phone',
                    value: '0916756467',
                  ),

                  ContactTile(
                    icon: Icons.code,
                    title: 'GitHub',
                    value: 'Owodele004',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Theme Switch
            Card(
              child: SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Change application appearance'),
                secondary: const Icon(Icons.dark_mode_outlined),
                value: isDarkMode,
                onChanged: onThemeChanged,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// Reusable widget for academic information

class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final bool copyable;

  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.blue),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.grey,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: copyable
          ? IconButton(
        icon: const Icon(Icons.copy, size: 18),
        tooltip: 'Copy $title',
        onPressed: () async {
          await Clipboard.setData(
            ClipboardData(text: value),
          );

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title copied!'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      )
          : null,
    );
  }
}


// Reusable widget for contact information
class ContactTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const ContactTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      subtitle: Text(value),
    );
  }
}
