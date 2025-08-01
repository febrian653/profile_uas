import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../screens/detail_profile.dart';
import '../models/profile.dart';

const List<String> quotes = [
  "Hidup adalah perjalanan, bukan tujuan.",
  "Jangan takut gagal, takutlah untuk tidak mencoba.",
  "Kamu lebih kuat dari yang kamu kira.",
  "Bahagia itu sederhana.",
  "Percaya proses.",
  "Jadilah versi terbaik dirimu.",
  "Senyum adalah kekuatanmu.",
  "Lakukan dengan hati.",
  "Setiap hari adalah awal yang baru.",
  "Bersyukurlah atas hal-hal kecil.",
];

class ListProfile extends StatefulWidget {
  const ListProfile({super.key});

  @override
  State<ListProfile> createState() => _ListProfileState();
}

class _ListProfileState extends State<ListProfile> {
  @override
  void initState() {
    super.initState();
    Provider.of<ProfileProvider>(context, listen: false).fetchProfiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ APPBAR GRADIENT BIRU
      appBar: AppBar(
        title: const Text(
          "Daftar Profil",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1976D2), Color(0xFF42A5F5)], // biru -> toska
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),

      // ✅ BODY LIST PROFIL
      body: Consumer<ProfileProvider>(
        builder: (context, profileProvider, _) {
          final profiles = profileProvider.profiles;

          if (profiles.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada data profil.",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              final profile = profiles[index];

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  leading: Hero(
                    tag: "profile_${profile.id ?? profile.name}",
                    child: CircleAvatar(
                      radius: 28,
                      backgroundImage: NetworkImage(profile.profilePhoto),
                    ),
                  ),
                  title: Text(
                    profile.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  subtitle: Text(
                    profile.phone,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailProfile(profile: profile),
                      ),
                    );
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () async {
                      await profileProvider.deleteProfile(profile.id!);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Profil berhasil dihapus"),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),

      // ✅ FAB WARNA BIRU
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add),
        label: const Text("Tambah Profil"),
        onPressed: () async {
          final provider = Provider.of<ProfileProvider>(context, listen: false);

          final int random = DateTime.now().millisecondsSinceEpoch % 100;
          final newProfile = Profile(
            name: "User $random",
            phone: "+62812$random",
            profilePhoto: "https://i.pravatar.cc/150?img=$random",
            coverPhoto: "https://picsum.photos/600/200?random=$random",
            quote: quotes[random % quotes.length],
            id: null,
          );

          await provider.addProfile(newProfile);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Profil baru ditambahkan"),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),

      // ✅ BOTTOM NAVIGATION BAR BIRU
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 8,
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, -2),
            )
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          selectedItemColor: Colors.blueAccent,
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: "Friends",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: "My Profile",
            ),
          ],
          onTap: (index) async {
            if (index == 1) {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    final myProfile = context.read<ProfileProvider>().myProfile;
                    return DetailProfile(profile: myProfile);
                  },
                ),
              );
              if (result != null && result is Profile) {
                context.read<ProfileProvider>().updateMyProfile(result);
              }
            }
          },
        ),
      ),
    );
  }
}
