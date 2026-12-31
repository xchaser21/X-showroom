import 'package:material_ui/material_ui.dart';

import '../models/account.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.accountStore,
    required this.favoritesCount,
    required this.customListingsCount,
    required this.onLogout,
    this.onAddListing,
  });

  final AccountStore accountStore;
  final int favoritesCount;
  final int customListingsCount;
  final VoidCallback onLogout;
  final VoidCallback? onAddListing;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: accountStore,
      builder: (context, _) {
        final user = accountStore.currentUser;
        if (user == null) return const SizedBox.shrink();

        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0F),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0A0A0F),
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'Account & Pass',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onLogout();
                },
                icon: const Icon(
                  Icons.logout_rounded,
                  size: 18,
                  color: Color(0xFFF87171),
                ),
                label: const Text(
                  'Log Out',
                  style: TextStyle(color: Color(0xFFF87171)),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // Profile header card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      user.pass.color.withValues(alpha: 0.2),
                      const Color(0xFF14141E),
                    ],
                  ),
                  border: Border.all(
                    color: user.pass.color.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: user.pass.color.withValues(alpha: 0.22),
                      child: Text(
                        user.initials,
                        style: TextStyle(
                          color: user.pass.color,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.email,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.62),
                              fontSize: 13,
                            ),
                          ),
                          if (user.pass == AccountPass.showroom &&
                              user.showroomName != null) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.verified_rounded,
                                  size: 14,
                                  color: user.pass.color,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  user.showroomName!,
                                  style: TextStyle(
                                    color: user.pass.color,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: user.pass.color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: user.pass.color.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        user.pass.shortLabel,
                        style: TextStyle(
                          color: user.pass.color,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Quick usage stats
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Saved Favorites',
                      value: user.pass.hasUnlimitedFavorites
                          ? '$favoritesCount / ∞'
                          : '$favoritesCount / ${user.pass.maxFavorites}',
                      color: user.pass.color,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: '3D Showroom',
                      value: user.pass.has3DAccess ? 'Unlocked' : 'Locked',
                      color: user.pass.has3DAccess
                          ? const Color(0xFF34D399)
                          : const Color(0xFFF87171),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'My Listings',
                      value: user.pass.canManageListings
                          ? '$customListingsCount cars'
                          : 'Showroom',
                      color: user.pass.canManageListings
                          ? AccountPass.showroom.color
                          : Colors.white54,
                    ),
                  ),
                ],
              ),
              if (user.pass.canManageListings && onAddListing != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onAddListing!();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AccountPass.showroom.color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: const Text(
                    'Publish New Car to Showroom',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'COMPARE & SWITCH PASS',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              ...AccountPass.values.map(
                (pass) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _PlanCard(
                    pass: pass,
                    isActive: user.pass == pass,
                    onSelect: () {
                      accountStore.switchPass(pass);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Switched to ${pass.title}'),
                          backgroundColor: const Color(0xFF1E1E2E),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Switching passes updates access immediately in this local demo.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.38),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF14141E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.pass,
    required this.isActive,
    required this.onSelect,
  });

  final AccountPass pass;
  final bool isActive;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isActive
            ? pass.color.withValues(alpha: 0.1)
            : const Color(0xFF14141E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive
              ? pass.color
              : Colors.white.withValues(alpha: 0.07),
          width: isActive ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(pass.icon, color: pass.color, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pass.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      pass.priceLabel,
                      style: TextStyle(
                        color: pass.color,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pass.color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Active',
                    style: TextStyle(
                      color: Color(0xFF0A0A0F),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              else
                OutlinedButton(
                  onPressed: onSelect,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: pass.color,
                    side: BorderSide(color: pass.color.withValues(alpha: 0.6)),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Select'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ...pass.perks.map(
            (perk) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  Icon(
                    Icons.check_rounded,
                    size: 15,
                    color: pass.color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      perk,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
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
