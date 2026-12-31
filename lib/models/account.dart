import 'package:material_ui/material_ui.dart';

enum AccountPass {
  free,
  premium,
  showroom;

  String get title => switch (this) {
        AccountPass.free => 'Free Pass',
        AccountPass.premium => 'Premium Pass',
        AccountPass.showroom => 'Showroom Pass',
      };

  String get shortLabel => switch (this) {
        AccountPass.free => 'FREE',
        AccountPass.premium => 'PREMIUM',
        AccountPass.showroom => 'SHOWROOM',
      };

  String get priceLabel => switch (this) {
        AccountPass.free => '0 DA / mo',
        AccountPass.premium => '990 DA / mo',
        AccountPass.showroom => '4 900 DA / mo',
      };

  String get subtitle => switch (this) {
        AccountPass.free => 'Browse prices & cars',
        AccountPass.premium => '3D view & unlimited saves',
        AccountPass.showroom => 'List & manage your cars',
      };

  Color get color => switch (this) {
        AccountPass.free => const Color(0xFF38BDF8),
        AccountPass.premium => const Color(0xFFF59E0B),
        AccountPass.showroom => const Color(0xFFA855F7),
      };

  IconData get icon => switch (this) {
        AccountPass.free => Icons.person_outline_rounded,
        AccountPass.premium => Icons.workspace_premium_rounded,
        AccountPass.showroom => Icons.storefront_rounded,
      };

  List<String> get perks => switch (this) {
        AccountPass.free => const [
            'Browse all 54 DZ car prices',
            'Search & category filters',
            'Up to 5 saved favorites',
            'Standard car photo viewer',
          ],
        AccountPass.premium => const [
            'Everything in Free Pass',
            'Full interactive 3D Showroom Viewer',
            'Unlimited saved favorites',
            'Full price & centimes comparison',
          ],
        AccountPass.showroom => const [
            'Everything in Premium Pass',
            'Publish & manage your own car listings',
            'Verified Dealer showroom badge',
            'Custom showroom business profile',
          ],
      };

  bool get has3DAccess => this != AccountPass.free;
  bool get hasUnlimitedFavorites => this != AccountPass.free;
  bool get canManageListings => this == AccountPass.showroom;
  int get maxFavorites => hasUnlimitedFavorites ? 9999 : 5;
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.pass,
    this.showroomName,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final AccountPass pass;
  final String? showroomName;

  UserAccount copyWith({
    String? name,
    AccountPass? pass,
    String? showroomName,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      email: email,
      password: password,
      pass: pass ?? this.pass,
      showroomName: showroomName ?? this.showroomName,
    );
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'X';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Local in-memory account store pre-seeded with demo accounts for each pass.
class AccountStore extends ChangeNotifier {
  AccountStore() {
    _accounts.addAll(demoAccounts);
  }

  static const List<UserAccount> demoAccounts = [
    UserAccount(
      id: 'demo-free',
      name: 'Amine DZ',
      email: 'free@xshowroom.dz',
      password: 'password123',
      pass: AccountPass.free,
    ),
    UserAccount(
      id: 'demo-premium',
      name: 'Sara K.',
      email: 'premium@xshowroom.dz',
      password: 'password123',
      pass: AccountPass.premium,
    ),
    UserAccount(
      id: 'demo-showroom',
      name: 'Karim Auto',
      email: 'showroom@xshowroom.dz',
      password: 'password123',
      pass: AccountPass.showroom,
      showroomName: 'AutoDZ Alger',
    ),
  ];

  final List<UserAccount> _accounts = [];
  UserAccount? _currentUser;

  UserAccount? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  UserAccount? _findByEmail(String email) {
    final normalized = email.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.email.toLowerCase() == normalized) return account;
    }
    return null;
  }

  String? login(String email, String password) {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Please enter a valid email address.';
    }
    if (password.isEmpty) {
      return 'Please enter your password.';
    }
    final user = _findByEmail(cleanEmail);
    if (user == null || user.password != password) {
      return 'Invalid email or password. Try a demo account below.';
    }
    _currentUser = user;
    notifyListeners();
    return null;
  }

  void loginWithDemo(UserAccount demo) {
    final existing = _findByEmail(demo.email) ?? demo;
    _currentUser = existing;
    notifyListeners();
  }

  String? signup({
    required String name,
    required String email,
    required String password,
    required AccountPass pass,
    String? showroomName,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanShowroom = showroomName?.trim();

    if (cleanName.length < 2) {
      return 'Please enter your full name.';
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (pass == AccountPass.showroom &&
        (cleanShowroom == null || cleanShowroom.isEmpty)) {
      return 'Please enter your showroom or dealer name.';
    }
    if (_findByEmail(cleanEmail) != null) {
      return 'An account with this email already exists.';
    }

    final newAccount = UserAccount(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
      email: cleanEmail,
      password: password,
      pass: pass,
      showroomName: pass == AccountPass.showroom ? cleanShowroom : null,
    );
    _accounts.add(newAccount);
    _currentUser = newAccount;
    notifyListeners();
    return null;
  }

  void switchPass(AccountPass newPass, {String? showroomName}) {
    final current = _currentUser;
    if (current == null) return;

    final updated = current.copyWith(
      pass: newPass,
      showroomName: newPass == AccountPass.showroom
          ? (showroomName?.trim().isNotEmpty == true
              ? showroomName!.trim()
              : (current.showroomName ?? '${current.name} Motors'))
          : current.showroomName,
    );

    final index = _accounts.indexWhere((a) => a.id == current.id);
    if (index != -1) {
      _accounts[index] = updated;
    }
    _currentUser = updated;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
