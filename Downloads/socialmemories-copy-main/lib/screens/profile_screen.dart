import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/post_card.dart';
import 'simple_login_screen.dart';

/// Profile screen showing user's memories and allowing profile management
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _bioController = TextEditingController();
  bool _isEditingBio = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        await userProvider.loadUserData();
        if (userProvider.currentUser?.bio != null) {
          _bioController.text = userProvider.currentUser!.bio!;
        }
        _loadUserMemories();
      }
    });
  }

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _loadUserMemories() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    await postProvider.loadUserPosts(userProvider.userId);
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    
    if (image != null && mounted) {
      await Provider.of<UserProvider>(context, listen: false)
          .uploadProfileImage(File(image.path));
    }
  }

  Future<void> _saveBio() async {
    await Provider.of<UserProvider>(context, listen: false)
        .updateBio(_bioController.text.trim());
    if (mounted) {
      setState(() => _isEditingBio = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final postProvider = Provider.of<PostProvider>(context);
    final user = userProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              await userProvider.logout();
              if (mounted) {
                // Navigate back to the login screen and clear all previous routes
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const SimpleLoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadUserMemories,
        color: const Color(0xFF66BB6A),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile Header
              Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: const Color(0xFFE8F5E9),
                    backgroundImage: (user?.profileImageUrl != null && user!.profileImageUrl!.isNotEmpty)
                        ? (user.profileImageUrl!.startsWith('http') 
                            ? NetworkImage(user.profileImageUrl!) 
                            : FileImage(File(user.profileImageUrl!)) as ImageProvider)
                        : null,
                    child: (user?.profileImageUrl == null || user!.profileImageUrl!.isEmpty)
                        ? const Icon(Icons.person, size: 60, color: Color(0xFF66BB6A))
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFF66BB6A),
                      radius: 18,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                        onPressed: _pickAndUploadImage,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                user?.username ?? 'Loading...',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
              ),
              const SizedBox(height: 8),
              
              // Bio Section
              if (_isEditingBio)
                Column(
                  children: [
                    TextField(
                      controller: _bioController,
                      decoration: const InputDecoration(hintText: 'Tell us about yourself...'),
                      maxLines: 2,
                    ),
                    TextButton(onPressed: _saveBio, child: const Text('Save Bio')),
                  ],
                )
              else
                GestureDetector(
                  onTap: () => setState(() => _isEditingBio = true),
                  child: Text(
                    (user?.bio != null && user!.bio!.isNotEmpty) ? user.bio! : 'Tap to add a bio',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic),
                  ),
                ),
              
              const SizedBox(height: 24),

              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStat('Memories', postProvider.posts.length),
                  _buildStat('Followers', user?.followersCount ?? 0),
                  _buildStat('Following', user?.followingCount ?? 0),
                ],
              ),
              
              const Divider(height: 48),

              // Memories List
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('My Memories', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              
              if (postProvider.isLoading)
                const CircularProgressIndicator()
              else if (postProvider.posts.isEmpty)
                const Text('No memories yet. Start pinning!')
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: postProvider.posts.length,
                  itemBuilder: (context, index) => PostCard(post: postProvider.posts[index]),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, int value) {
    return Column(
      children: [
        Text('$value', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
