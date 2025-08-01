import 'package:flutter/material.dart';
import '../helpers/db_helper.dart';
import '../models/profile.dart';

class ProfileProvider with ChangeNotifier {
  List<Profile> _profiles = [];
  List<Profile> get profiles => _profiles;

  Profile _myProfile = Profile(
    name: 'Febrian',
    phone: '+6282340090531',
    profilePhoto:
        'https://harianrakyatbengkulu.bacakoran.co/upload/0be54e28cc77aca02faea7e7c29cf0eb.jpg',
    coverPhoto:
        'https://www.rentalmobilbali.net/wp-content/uploads/2021/01/PemandangaKabut-Desa-Pinggan-di-Pagi-Hari.webp',
    quote: '“Astungkara Rahayu”',
  );

  Profile get myProfile => _myProfile;

  void updateMyProfile(Profile profile) {
    _myProfile = profile;
    notifyListeners();
  }

  Future<void> fetchProfiles() async {
    final db = await DBHelper.database;
    final data = await db.query('profiles');
    _profiles = data.map((item) => Profile.fromMap(item)).toList();
    notifyListeners();
  }

  Future<void> addProfile(Profile profile) async {
    final db = await DBHelper.database;
    final id = await db.insert('profiles', profile.toMap());

    // ✅ Tambahkan ke list supaya langsung muncul di UI
    _profiles.add(Profile(
      id: id,
      name: profile.name,
      phone: profile.phone,
      profilePhoto: profile.profilePhoto,
      coverPhoto: profile.coverPhoto,
      quote: profile.quote,
    ));

    notifyListeners();
  }

  Future<void> updateProfile(int id, Profile profile) async {
    final db = await DBHelper.database;
    await db.update('profiles', profile.toMap(),
        where: 'id = ?', whereArgs: [id]);
    await fetchProfiles();
  }

  Future<void> deleteProfile(int id) async {
    final db = await DBHelper.database;
    await db.delete('profiles', where: 'id = ?', whereArgs: [id]);
    _profiles.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
