import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  final List<User> _users = [
    const User.draft(
      name: 'Aiganym Bakyt',
      username: 'aiganym',
      email: 'aiganym@example.com',
    ),
    const User.draft(
      name: 'Test User',
      username: 'testuser',
      email: 'test@example.com',
    ),
  ];

  @override
  Future<UsersResult> getAll() async {
    return (items: List.of(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    return _users.firstWhere((user) => user.id == id);
  }

  @override
  Future<User> create(User draft) async {
    final user = User(
      id: _users.length + 1,
      name: draft.name,
      username: draft.username,
      email: draft.email,
      phone: draft.phone,
      website: draft.website,
      address: draft.address,
      company: draft.company,
    );

    _users.add(user);
    return user;
  }
}