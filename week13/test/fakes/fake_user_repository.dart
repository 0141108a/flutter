import 'dart:async';

import 'package:week13/core/api/api_exception.dart';
import 'package:week13/features/users/user.dart';
import 'package:week13/features/users/user_repository.dart';

import 'user_json.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  Future<void> _wait() async {
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (fail) {
      throw const NoConnectionException();
    }
  }

  final List<User> _users = [
    User.fromJson(userJson()),
    User.fromJson(userJson(id: 2, name: 'Ervin Howell', city: 'Wisokyburgh')),
  ];

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    return (items: List<User>.unmodifiable(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    return _users.firstWhere(
      (user) => user.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    final created = User.fromJson({...draft.toJson(), 'id': _users.length + 1});
    _users.add(created);
    return created;
  }
}
