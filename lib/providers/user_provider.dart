import 'package:flutter/material.dart';
import '../models/user_model.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;

  UserModel get user =>
      _user ??
      UserModel(
        uid: '',
        phoneNumber: '',
        displayName: 'Guest',
        createdAt: DateTime.now(),
      );

  bool get isLoggedIn => _user != null;

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }
}
