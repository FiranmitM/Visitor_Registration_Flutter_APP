import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../config/constants.dart';
import '../widgets/widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;
  late VideoPlayerController _videoController;
  final _counts = {'Projects': 0, 'ROI': 0, 'Downloads': 0, 'Support': 0};
  final _targetCounts = {'Projects': 150, 'ROI': 98, 'Downloads': 12000, 'Support': 247};
  final _countKeys = ['Projects', 'ROI', 'Downloads', 'Support'];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));
    _fadeController.forward();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _pulseAnim = Tween<double>(begin: 0.92, end: 1.0).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
    _pulseController.repeat(reverse: true);
    _startCounting();
    _initVideo();
  }

  void _initVideo() {
    _videoController = VideoPlayerController.asset('assets/innovii-hero.mov')
      ..setLooping(true)
      ..setVolume(0)
      ..initialize().then((_) {
        if (mounted) {
          _videoController.play();
          setState(() {});
        }
      });
  }

  void _startCounting() {
    for (final key in _countKeys) {
      final step = (_targetCounts[key]! / 30).ceil();
      Timer.periodic(const Duration(milliseconds: 30), (timer) {
        setState(() {
          _counts[key] = (_counts[key]! + step).clamp(0, _targetCounts[key]!);
        });
        if (_counts[key]! >= _targetCounts[key]!) timer.cancel();
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          if (_videoController.value.isInitialized)
            Positioned.fill(
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _videoController.value.size.width,
                    height: _videoController.value.size.height,
                    child: VideoPlayer(_videoController),
                  ),
                ),
              ),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF07131D), AppColors.deepNavy, AppColors.darkSurface],
                ),
              ),
            ),
          Container(color: Colors.black.withAlpha(140)),
          SafeArea(
            child: SingleChildScrollView(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    _buildHeader(),
                    _buildHeroSection(),
                    _buildCountSection(),
                    _buildAboutSection(),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const BrandWidget(),
          Row(
            children: [
              _headerButton('Login', () => Navigator.pushNamed(context, '/login')),
              const SizedBox(width: 8),
              _headerButton('Sign Up', () => Navigator.pushNamed(context, '/signup'), gold: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerButton(String text, VoidCallback onTap, {bool gold = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: gold
              ? const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)])
              : LinearGradient(colors: [Colors.white.withAlpha(30), Colors.white.withAlpha(10)]),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: gold ? AppColors.deepNavy : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.teal.withAlpha(30), AppColors.gold.withAlpha(15)],
        ),
        border: Border.all(color: AppColors.teal.withAlpha(40)),
        boxShadow: [BoxShadow(color: AppColors.teal.withAlpha(30), blurRadius: 40, spreadRadius: 2)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 80, height: 80,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [AppColors.gold, Color(0xFFFFA500)]),
            ),
            child: const CircleAvatar(
              backgroundColor: AppColors.deepNavy,
              child: Icon(Icons.verified_user, color: AppColors.gold, size: 40),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'NIVRS Program',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.gold, letterSpacing: 2),
          ),
          const SizedBox(height: 8),
          const Text(
            'Visitor Management System',
            style: TextStyle(fontSize: 16, color: AppColors.teal, letterSpacing: 4),
          ),
          const SizedBox(height: 8),
          Text(
            'developed by Innovii Digital Services PLC',
            style: TextStyle(fontSize: 12, color: Colors.white.withAlpha(150), letterSpacing: 1),
          ),
          const SizedBox(height: 6),
          Text(
            'This project is done by INNOVII Digital Service Ethiopian team LEAD by Firanmit megersa',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.gold.withAlpha(200), letterSpacing: 0.5),
          ),
          const SizedBox(height: 24),
          ScaleTransition(
            scale: _pulseAnim,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  colors: [Color(0xFF00C853), Color(0xFFFFD700), Color(0xFFFFA000)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF00C853).withAlpha(120), blurRadius: 24, spreadRadius: 2),
                  BoxShadow(color: const Color(0xFFFFD700).withAlpha(80), blurRadius: 12, spreadRadius: 1),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/signup'),
                icon: const Icon(Icons.person_add, color: Colors.black87, size: 18),
                label: const Text(
                  '✦  Register Now  ✦',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 1.2,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const Text('About NIVRS', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            'National ID Visitor Registration System',
            style: TextStyle(fontSize: 13, color: Colors.white.withAlpha(150)),
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: _countKeys.map((key) {
              final val = _counts[key]!;
              return GlassCard(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      key == 'ROI' ? '$val%' : key == 'Downloads' ? '${val >= 1000 ? '${(val / 1000).toStringAsFixed(0)}k' : val}' : '$val',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.gold),
                    ),
                    const SizedBox(height: 4),
                    Text(key, style: TextStyle(fontSize: 13, color: Colors.white.withAlpha(150))),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'NIVRS streamlines visitor registration, admin management, and inter-admin communication for hospitality and governmental operations.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.white.withAlpha(180), height: 1.6),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Key Features', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _featureItem(Icons.admin_panel_settings, 'Role-Based Access', 'Super Admin, Manager, Security, Network, Waiter roles'),
          _featureItem(Icons.chat, 'Admin Messaging', 'Direct & broadcast messages with read receipts'),
          _featureItem(Icons.warning_amber, 'Warning System', 'Issue and acknowledge warnings'),
          _featureItem(Icons.people, 'Customer Management', 'Register hotel, government & international visitors'),
          _featureItem(Icons.assignment, 'Activity Logging', 'Comprehensive audit trail & PDF reports'),
        ],
      ),
    );
  }

  Widget _featureItem(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.teal.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.teal, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.white.withAlpha(150))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        children: [
          const BrandWidget(),
          const SizedBox(height: 16),
          Text('Innovii Digital Services PLC', style: TextStyle(color: Colors.white.withAlpha(150), fontSize: 12)),
          const SizedBox(height: 4),
          Text('megersafiranmit@gmail.com | +251-XXX-XXXXXX', style: TextStyle(color: Colors.white.withAlpha(100), fontSize: 11)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _socialIcon(Icons.facebook),
              const SizedBox(width: 16),
              _socialIcon(Icons.email),
              const SizedBox(width: 16),
              _socialIcon(Icons.phone),
            ],
          ),
          const SizedBox(height: 16),
          Text('© 2026 NIVRS. All rights reserved.', style: TextStyle(color: Colors.white.withAlpha(60), fontSize: 11)),
          const SizedBox(height: 4),
          Text('Developed & Owned by Firanmit Megersa', style: TextStyle(color: AppColors.gold.withAlpha(150), fontSize: 11, fontWeight: FontWeight.w500)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _socialIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withAlpha(15),
      ),
      child: Icon(icon, color: Colors.white54, size: 18),
    );
  }
}
