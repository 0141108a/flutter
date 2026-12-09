
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => UsersModel(),
      child: const MyApp(),
    ),
  );
}

class User {
  final int id;
  final String name;
  final String email;

  User({
    required this.id,
    required this.name,
    required this.email,
  });
}

class FakeUsersRepository {
  bool shouldFail = false;

  Future<List<User>> getUsers() async {
    await Future.delayed(const Duration(seconds: 1));

    if (shouldFail) {
      throw Exception('Could not load users');
    }

    return [
      User(id: 1, name: 'Leanne Graham', email: 'leanne@example.com'),
      User(id: 2, name: 'Ervin Howell', email: 'ervin@example.com'),
      User(id: 3, name: 'Clementine Bauch', email: 'clementine@example.com'),
    ];
  }
}

enum UsersStatus { loading, error, empty, data }

class UsersModel extends ChangeNotifier {
  final FakeUsersRepository repository;

  UsersModel({FakeUsersRepository? repository})
      : repository = repository ?? FakeUsersRepository();

  bool isLoading = false;
  String? error;
  List<User> users = [];

  UsersStatus get status {
    if (isLoading) return UsersStatus.loading;
    if (error != null) return UsersStatus.error;
    if (users.isEmpty) return UsersStatus.empty;
    return UsersStatus.data;
  }

  Future<void> loadUsers() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      users = await repository.getUsers();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void toggleFailure() {
    repository.shouldFail = !repository.shouldFail;
    loadUsers();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Users',
      home: const UsersScreen(),
    );
  }
}

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<UsersModel>().loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            onPressed: model.toggleFailure,
            icon: const Icon(Icons.bug_report),
            tooltip: 'Toggle failure',
          ),
        ],
      ),
      body: switch (model.status) {
        UsersStatus.loading =>
        const Center(child: CircularProgressIndicator()),
        UsersStatus.error => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(model.error!),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: model.loadUsers,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        UsersStatus.empty =>
        const Center(child: Text('No users found')),
        UsersStatus.data => ListView.builder(
          itemCount: model.users.length,
          itemBuilder: (context, index) {
            final user = model.users[index];
            return ListTile(
              leading: CircleAvatar(
                child: Text(user.id.toString()),
              ),
              title: Text(user.name),
              subtitle: Text(user.email),
            );
          },
        ),
      },
    );
  }
}
