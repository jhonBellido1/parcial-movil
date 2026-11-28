import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_messenger.dart';
import '../auth/auth_service.dart';
import 'video_feed_page.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  bool _isSigningOut = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);
    try {
      final failedProviders = await AuthService.signOut();
      if (failedProviders.isNotEmpty) {
        showAppMessage(
          'La sesión de Firebase se cerró, pero no se pudo cerrar '
          'la sesión de ${failedProviders.join(' y ')}.',
        );
      }
    } on FirebaseAuthException {
      if (mounted) {
        showAppMessage('No se pudo cerrar la sesión de Firebase.');
      }
    } on PlatformException {
      if (mounted) {
        showAppMessage('No se pudo completar el cierre de sesión.');
      }
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName;
    final userLabel = displayName != null && displayName.isNotEmpty
        ? displayName
        : user?.email ?? 'Mi cuenta';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: demoVideoPosts.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) => VideoFeedPage(
              post: demoVideoPosts[index],
              isActive: index == _currentPage,
              key: ValueKey(demoVideoPosts[index].videoUrl),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black54,
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black38,
                    ],
                    stops: [0, 0.18, 0.58, 1],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 16,
            right: 12,
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  Text(
                    'app_parcial',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: const [
                        Shadow(blurRadius: 8, color: Colors.black),
                      ],
                    ),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: _isSigningOut ? null : _signOut,
                    icon: _isSigningOut
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.logout, size: 18),
                    label: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 132),
                      child: Text(
                        userLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
