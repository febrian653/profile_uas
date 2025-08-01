import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/profile.dart';
import '../providers/profile_provider.dart';
import 'edit_profile.dart';

class DetailProfile extends StatelessWidget {
  final Profile profile;
  const DetailProfile({super.key, required this.profile});

  final List<String> gallery = const [
    "https://picsum.photos/400?1",
    "https://picsum.photos/400?2",
    "https://picsum.photos/400?3",
    "https://picsum.photos/400?4",
    "https://picsum.photos/400?5",
    "https://picsum.photos/400?6",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Detail Profil"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.pink[400],
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          final currentProfile = profile.id == null
              ? provider.myProfile
              : provider.profiles.firstWhere(
                  (p) => p.id == profile.id,
                  orElse: () => profile,
                );

          return SingleChildScrollView(
            child: Column(
              children: [
                // ✅ HEADER COVER + AVATAR
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 220,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: NetworkImage(currentProfile.coverPhoto),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.4),
                              Colors.transparent
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -60,
                      child: CircleAvatar(
                        radius: 65,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 60,
                          backgroundImage:
                              NetworkImage(currentProfile.profilePhoto),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 80),
                // ✅ NAMA
                Text(
                  currentProfile.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  currentProfile.phone,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 16),
                // ✅ ACTION BUTTONS
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildActionButton(
                      icon: Icons.call,
                      label: "Telepon",
                      color: Colors.green,
                      onTap: () {
                        final Uri telUri = Uri(
                          scheme: 'tel',
                          path: currentProfile.phone,
                        );
                        launchUrl(telUri);
                      },
                    ),
                    const SizedBox(width: 12),
                    _buildActionButton(
                      icon: Icons.email,
                      label: "Email",
                      color: Colors.orange,
                      onTap: () {},
                    ),
                    const SizedBox(width: 12),
                    _buildActionButton(
                      icon: Icons.share,
                      label: "Bagikan",
                      color: Colors.blue,
                      onTap: () {},
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                // ✅ QUOTE
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Card(
                    elevation: 3,
                    shadowColor: Colors.pink[100],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.format_quote,
                              size: 40, color: Colors.pink[300]),
                          const SizedBox(height: 8),
                          Text(
                            currentProfile.quote ?? "Tidak ada kata-kata",
                            style: const TextStyle(
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Icon(Icons.format_quote,
                                size: 40, color: Colors.pink[300]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                // ✅ GALLERY FOTO
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Galeri",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink[400],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: gallery.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          gallery[index],
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),
                // ✅ BUTTON EDIT
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink[400],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    icon: const Icon(Icons.edit),
                    label: const Text(
                      "Edit Profil",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () async {
                      final updatedProfile = await Navigator.push<Profile>(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EditProfile(profile: currentProfile),
                        ),
                      );
                      if (updatedProfile != null) {
                        if (currentProfile.id == null) {
                          provider.updateMyProfile(updatedProfile);
                        } else {
                          await provider.updateProfile(
                              currentProfile.id!, updatedProfile);
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Profil berhasil diperbarui")),
                        );
                      }
                    },
                  ),
                ),

                const SizedBox(height: 12),
                // ✅ BUTTON BACK
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text("Kembali ke daftar"),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ✅ Helper Action Button
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, size: 28, color: color),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
      ],
    );
  }
}
