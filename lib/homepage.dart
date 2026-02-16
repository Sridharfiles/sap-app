import 'package:flutter/material.dart';
import 'package:sap/box.dart'; // Import Box widget
import 'auth.dart'; // Import AuthService
import 'login.dart'; // Import LoginPage
import 'classcards.dart'; // Import ClassCards widget
import 'studentclasscard.dart'; // Import StudentClassCards widget

class HomePage extends StatelessWidget {
  final String? userName;
  final String? userEmail;
  final String? userPhotoUrl;

  const HomePage({
    super.key,
    this.userName,
    this.userEmail,
    this.userPhotoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Home'),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'teacher Classes'),
              Tab(text: 'Joined Classes'),
            ],
          ),
        ),
        drawer: _buildDrawer(context),
        body: TabBarView(
          children: [
            ClassCards(), // Updated to ensure correct reference
            StudentClassCards(), // Updated to ensure correct reference
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            // Show the message box with two options when the button is pressed
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return const Box(); // Displaying the Box widget
              },
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  /// Builds the drawer widget for user account and logout
  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: userName != null
                ? Text(
                    userName!,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  )
                : const Text('Guest'),
            accountEmail: userEmail != null
                ? Text(userEmail!)
                : const Text('No email available'),
            currentAccountPicture: userPhotoUrl != null
                ? CircleAvatar(
                    backgroundImage: NetworkImage(userPhotoUrl!),
                  )
                : const CircleAvatar(
                    child: Icon(Icons.account_circle),
                  ),
            decoration: const BoxDecoration(
              color: Colors.blue,
            ),
          ),
          ListTile(
            title: const Text('Log Out'),
            onTap: () async {
              final authService = AuthService();
              await authService.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
