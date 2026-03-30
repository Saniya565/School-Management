import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  final String role;
  final List<Map<String, dynamic>> modules;

  DashboardPage({required this.role, required this.modules});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Drawer
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo, Colors.indigo.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Colors.indigo, size: 40),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "$role Dashboard",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    "Welcome Back!",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            ...modules.map((m) => ListTile(
                  leading: Icon(m["icon"], color: Colors.indigo),
                  title: Text(
                    m["title"],
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  trailing:
                      Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  onTap: () {
                    Navigator.pop(context);
                    _navigateWithTransition(context, m["page"]);
                  },
                )),
          ],
        ),
      ),

      // ✅ Navbar
      appBar: AppBar(
        title: Text(
          "$role Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        elevation: 8,
        shadowColor: Colors.indigoAccent,
        actions: [
          IconButton(
            icon: Icon(Icons.search, size: 26),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.notifications, size: 26),
            onPressed: () {},
          ),
        ],
      ),

      backgroundColor: Colors.grey.shade100,

      // Body with dashboard cards
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: GridView.builder(
          itemCount: modules.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.of(context).size.width > 800 ? 4 : 2,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            return DashboardCard(
              title: modules[index]["title"],
              icon: modules[index]["icon"],
              onTap: () {
                _navigateWithTransition(context, modules[index]["page"]);
              },
            );
          },
        ),
      ),
    );
  }

  // 🔥 Custom transition function
  void _navigateWithTransition(BuildContext context, Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: Duration(milliseconds: 500),
        pageBuilder: (_, animation, secondaryAnimation) => page,
        transitionsBuilder: (_, animation, __, child) {
          const begin = Offset(0.2, 0); // slide from right
          const end = Offset.zero;
          var tween = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: Curves.easeInOut));

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: animation.drive(tween), child: child),
          );
        },
      ),
    );
  }
}

// ✅ Dashboard Cards with shadow + press transition
class DashboardCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  DashboardCard({required this.title, required this.icon, required this.onTap});

  @override
  _DashboardCardState createState() => _DashboardCardState();
}

class _DashboardCardState extends State<DashboardCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        transform: Matrix4.identity()
          ..scale(_isPressed ? 0.95 : 1.0), // shrink on press
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [
              Colors.indigo.shade400,
              const Color.fromARGB(255, 133, 146, 229)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.indigo.withOpacity(0.3),
              blurRadius: _isPressed ? 4 : 12, // deeper shadow when idle
              spreadRadius: _isPressed ? 1 : 3,
              offset: Offset(4, 6),
            )
          ],
        ),
        child: Center(
          child: AnimatedOpacity(
            duration: Duration(milliseconds: 300),
            opacity: _isPressed ? 0.7 : 1.0, // slight fade on press
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: 55, color: Colors.white),
                SizedBox(height: 14),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
