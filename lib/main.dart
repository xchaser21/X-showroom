import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

import 'data/algeria_cars.dart';
import 'models/account.dart';
import 'screens/account_screen.dart';
import 'screens/auth_screen.dart';
import 'widgets/car_3d_viewer.dart';
import 'widgets/x_logo.dart';

void main() => runApp(const XShowroomApp());

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

class XShowroomApp extends StatefulWidget {
  const XShowroomApp({super.key});

  @override
  State<XShowroomApp> createState() => _XShowroomAppState();
}

class _XShowroomAppState extends State<XShowroomApp> {
  final AccountStore _accountStore = AccountStore();

  @override
  void dispose() {
    _accountStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'X showroom',
      scrollBehavior: const _AppScrollBehavior(),
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
        ),
      ),
      home: EntryScreen(accountStore: _accountStore),
    );
  }
}

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key, required this.accountStore});

  final AccountStore accountStore;

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoDraw;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _revealWidth;
  late final Animation<double> _textFade;
  late final Animation<double> _byFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _glowFade;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    _logoDraw = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.30, curve: Curves.easeOutCubic),
    );

    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.18, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.32, curve: Curves.easeOutBack),
      ),
    );

    _glowFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 0.85, curve: Curves.easeInOut),
    );

    _revealWidth = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.38, 0.74, curve: Curves.easeInOutCubic),
    );

    _textFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.42, 0.78, curve: Curves.easeOut),
    );

    _byFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.68, 0.96, curve: Curves.easeOut),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(-0.18, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.42, 0.82, curve: Curves.easeOutCubic),
      ),
    );

    _startIntro();
  }

  Future<void> _startIntro() async {
    await _controller.forward();
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      _fadeRoute(_buildAuthScreen()),
    );
  }

  Widget _buildAuthScreen() {
    return Builder(
      builder: (ctx) => AuthScreen(
        accountStore: widget.accountStore,
        onAuthenticated: () {
          Navigator.of(ctx).pushReplacement(
            _fadeRoute(CarMenuScreen(accountStore: widget.accountStore)),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _glowFade,
            builder: (context, child) {
              return Opacity(
                opacity: _glowFade.value * 0.35,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Color(0xFF38BDF8),
                        Color(0x000A0A0F),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: CustomPaint(
                            painter: XLogoPainter(progress: _logoDraw.value),
                          ),
                        ),
                      ),
                    ),
                    ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: _revealWidth.value,
                        child: SlideTransition(
                          position: _textSlide,
                          child: FadeTransition(
                            opacity: _textFade,
                            child: const Padding(
                              padding: EdgeInsets.only(left: 10, bottom: 2),
                              child: Text(
                                'showroom',
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  height: 1.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Positioned(
            bottom: 42,
            child: FadeTransition(
              opacity: _byFade,
              child: const Text(
                'BY Xchaser',
                style: TextStyle(
                  color: Color(0xB3FFFFFF),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 3.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

PageRouteBuilder<void> _fadeRoute(Widget page) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 520),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ),
        child: child,
      );
    },
  );
}

enum _SortOption {
  priceLow('Price ↑'),
  priceHigh('Price ↓'),
  powerHigh('HP ↓'),
  brandAZ('Brand A–Z');

  const _SortOption(this.label);
  final String label;
}

class CarMenuScreen extends StatefulWidget {
  const CarMenuScreen({super.key, required this.accountStore});

  final AccountStore accountStore;

  @override
  State<CarMenuScreen> createState() => _CarMenuScreenState();
}

class _CarMenuScreenState extends State<CarMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<AlgeriaCar> _customCars = [];
  String _selectedCategory = 'All';
  String _query = '';
  _SortOption _sortOption = _SortOption.priceLow;
  final Set<String> _favorites = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AlgeriaCar> get _allCars => [..._customCars, ...kAlgeriaCars];

  List<AlgeriaCar> get _filteredCars {
    final normalized = _query.trim().toLowerCase();
    final list = _allCars.where((car) {
      final matchesCategory = _selectedCategory == 'All' ||
          car.category == _selectedCategory ||
          car.condition == _selectedCategory;
      final matchesQuery = normalized.isEmpty ||
          car.brand.toLowerCase().contains(normalized) ||
          car.model.toLowerCase().contains(normalized) ||
          car.trim.toLowerCase().contains(normalized) ||
          car.category.toLowerCase().contains(normalized) ||
          car.source.toLowerCase().contains(normalized);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (_sortOption) {
      case _SortOption.priceLow:
        list.sort((a, b) => a.priceDzd.compareTo(b.priceDzd));
      case _SortOption.priceHigh:
        list.sort((a, b) => b.priceDzd.compareTo(a.priceDzd));
      case _SortOption.powerHigh:
        list.sort((a, b) => b.horsepower.compareTo(a.horsepower));
      case _SortOption.brandAZ:
        list.sort((a, b) => '${a.brand} ${a.model}'
            .compareTo('${b.brand} ${b.model}'));
    }
    return list;
  }

  void _openAccountScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => AccountScreen(
          accountStore: widget.accountStore,
          favoritesCount: _favorites.length,
          customListingsCount: _customCars.length,
          onLogout: _logout,
          onAddListing: _openAddCarSheet,
        ),
      ),
    );
  }

  void _logout() {
    widget.accountStore.logout();
    Navigator.of(context).pushReplacement(
      _fadeRoute(
        Builder(
          builder: (ctx) => AuthScreen(
            accountStore: widget.accountStore,
            onAuthenticated: () {
              Navigator.of(ctx).pushReplacement(
                _fadeRoute(CarMenuScreen(accountStore: widget.accountStore)),
              );
            },
          ),
        ),
      ),
    );
  }

  void _toggleFavorite(String carId) {
    final user = widget.accountStore.currentUser;
    final pass = user?.pass ?? AccountPass.free;

    if (!_favorites.contains(carId) &&
        !pass.hasUnlimitedFavorites &&
        _favorites.length >= pass.maxFavorites) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1E1E2E),
          content: const Text(
            'Free Pass is limited to 5 favorites. Upgrade for unlimited saves.',
          ),
          action: SnackBarAction(
            label: 'Upgrade',
            textColor: AccountPass.premium.color,
            onPressed: _openAccountScreen,
          ),
        ),
      );
      return;
    }

    setState(() {
      if (!_favorites.add(carId)) {
        _favorites.remove(carId);
      }
    });
  }

  void _openAddCarSheet() {
    final user = widget.accountStore.currentUser;
    if (user == null || !user.pass.canManageListings) return;

    final brandCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final trimCtrl = TextEditingController(text: 'Showroom Listing');
    final priceCtrl = TextEditingController();
    final engineCtrl = TextEditingController(text: '1.5L Turbo');
    final hpCtrl = TextEditingController(text: '150');
    final photoCtrl = TextEditingController();
    String category = 'SUV';
    String fuel = 'Petrol';
    String gearbox = 'Auto';
    String condition = 'Official New';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF101018),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.storefront_rounded,
                          color: AccountPass.showroom.color,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Publish Car • ${user.showroomName ?? user.name}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _SheetInput(
                            controller: brandCtrl,
                            label: 'Brand',
                            hint: 'e.g. Chery',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SheetInput(
                            controller: modelCtrl,
                            label: 'Model',
                            hint: 'e.g. Tiggo 9',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _SheetInput(
                            controller: priceCtrl,
                            label: 'Price (DA)',
                            hint: 'e.g. 4200000',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SheetInput(
                            controller: hpCtrl,
                            label: 'Horsepower',
                            hint: '150',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: category,
                            dropdownColor: const Color(0xFF181824),
                            decoration: _dropdownDecoration('Category'),
                            items: const [
                              'SUV',
                              'City',
                              'Sedan',
                              'Pickup',
                              'Utility',
                              '4x4',
                            ]
                                .map((c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setSheetState(() => category = v);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: condition,
                            dropdownColor: const Color(0xFF181824),
                            decoration: _dropdownDecoration('Condition'),
                            items: const ['Official New', 'Market / Used']
                                .map((c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setSheetState(() => condition = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _SheetInput(
                      controller: engineCtrl,
                      label: 'Engine',
                      hint: 'e.g. 1.5L Turbo',
                    ),
                    const SizedBox(height: 10),
                    _SheetInput(
                      controller: trimCtrl,
                      label: 'Trim',
                      hint: 'Luxury / Full Option',
                    ),
                    const SizedBox(height: 10),
                    _SheetInput(
                      controller: photoCtrl,
                      label: 'Photo URL (optional)',
                      hint: 'https://...',
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AccountPass.showroom.color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        final brand = brandCtrl.text.trim();
                        final model = modelCtrl.text.trim();
                        final price = int.tryParse(
                              priceCtrl.text.replaceAll(' ', ''),
                            ) ??
                            0;
                        final hp = int.tryParse(hpCtrl.text.trim()) ?? 120;
                        if (brand.isEmpty || model.isEmpty || price <= 0) {
                          return;
                        }
                        final newCar = AlgeriaCar(
                          id: 'dealer-${DateTime.now().microsecondsSinceEpoch}',
                          brand: brand,
                          model: model,
                          trim: trimCtrl.text.trim().isEmpty
                              ? 'Showroom Listing'
                              : trimCtrl.text.trim(),
                          category: category,
                          condition: condition,
                          year: 2026,
                          priceDzd: price,
                          engine: engineCtrl.text.trim().isEmpty
                              ? '1.5L'
                              : engineCtrl.text.trim(),
                          transmission: gearbox,
                          horsepower: hp,
                          fuel: fuel,
                          source:
                              'Dealer: ${user.showroomName ?? user.name}',
                          imageUrl: photoCtrl.text.trim().isNotEmpty
                              ? photoCtrl.text.trim()
                              : kAlgeriaCars.first.imageUrl,
                          accentColor: AccountPass.showroom.color,
                        );
                        setState(() {
                          _customCars.insert(0, newCar);
                        });
                        Navigator.of(sheetCtx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFF1E1E2E),
                            content: Text(
                              'Published $brand $model to the showroom!',
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Publish Listing',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      brandCtrl.dispose();
      modelCtrl.dispose();
      trimCtrl.dispose();
      priceCtrl.dispose();
      engineCtrl.dispose();
      hpCtrl.dispose();
      photoCtrl.dispose();
    });
  }

  void _open3DShowroom(AlgeriaCar car) {
    final user = widget.accountStore.currentUser;
    final has3D = user?.pass.has3DAccess ?? false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF101018),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${car.brand.toUpperCase()} • ${car.condition.toUpperCase()}',
                            style: TextStyle(
                              color: car.accentColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            car.model,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${car.trim} • ${car.year}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          car.compactPrice,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          car.displayCentimes,
                          style: TextStyle(
                            color: car.accentColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (has3D)
                  Car3DShowroomViewer(car: car)
                else
                  _Locked3DPreview(
                    car: car,
                    onUpgrade: () {
                      Navigator.of(sheetCtx).pop();
                      _openAccountScreen();
                    },
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _DetailTile(
                        label: 'Engine',
                        value: car.engine,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DetailTile(
                        label: 'Power',
                        value: '${car.horsepower} HP',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DetailTile(
                        label: 'Gearbox',
                        value: car.transmission,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _DetailTile(
                        label: 'Fuel',
                        value: car.fuel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DetailTile(
                        label: 'Price Range (DA)',
                        value: car.displayPrice,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        color: car.accentColor,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Source: ${car.source}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: car.accentColor,
                      foregroundColor: const Color(0xFF0A0A0F),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    child: const Text(
                      'Close Showroom',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.accountStore,
      builder: (context, _) {
        final user = widget.accountStore.currentUser;
        final pass = user?.pass ?? AccountPass.free;
        final cars = _filteredCars;

        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0F),
          floatingActionButton: pass.canManageListings
              ? FloatingActionButton.extended(
                  onPressed: _openAddCarSheet,
                  backgroundColor: AccountPass.showroom.color,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Add Car',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              : null,
          appBar: AppBar(
            backgroundColor: const Color(0xFF0A0A0F),
            surfaceTintColor: Colors.transparent,
            titleSpacing: 16,
            title: const XShowroomWordmark(
              logoSize: 22,
              fontSize: 22,
            ),
            actions: [
              PopupMenuButton<_SortOption>(
                tooltip: 'Sort cars',
                color: const Color(0xFF181824),
                initialValue: _sortOption,
                onSelected: (value) => setState(() => _sortOption = value),
                itemBuilder: (context) => _SortOption.values
                    .map(
                      (opt) => PopupMenuItem(
                        value: opt,
                        child: Text(opt.label),
                      ),
                    )
                    .toList(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort_rounded, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        _sortOption.label,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12, left: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: _openAccountScreen,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: pass.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: pass.color.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(pass.icon, size: 14, color: pass.color),
                        const SizedBox(width: 5),
                        Text(
                          pass.shortLabel,
                          style: TextStyle(
                            color: pass.color,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search Fiat, Chery, Geely, Golf, Clio, Hilux...',
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: Icon(
                              Icons.close_rounded,
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                    filled: true,
                    fillColor: const Color(0xFF14141E),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: kCarCategories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = kCarCategories[index];
                    final isSelected = category == _selectedCategory;
                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                      backgroundColor: const Color(0xFF14141E),
                      selectedColor: const Color(0xFF38BDF8),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF38BDF8)
                            : Colors.white.withValues(alpha: 0.08),
                      ),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? const Color(0xFF0A0A0F)
                            : Colors.white.withValues(alpha: 0.8),
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      '${cars.length} cars',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    if (user != null)
                      Text(
                        user.pass == AccountPass.showroom &&
                                user.showroomName != null
                            ? '${user.showroomName} • Dealer Mode'
                            : 'Signed in as ${user.name}',
                        style: TextStyle(
                          color: pass.color.withValues(alpha: 0.85),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: cars.isEmpty
                    ? Center(
                        child: Text(
                          'No cars match your search',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.55),
                            fontSize: 15,
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 380,
                          mainAxisExtent: 286,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemCount: cars.length,
                        itemBuilder: (context, index) {
                          final car = cars[index];
                          return _CarCard(
                            car: car,
                            has3DAccess: pass.has3DAccess,
                            isFavorite: _favorites.contains(car.id),
                            onFavoriteToggle: () => _toggleFavorite(car.id),
                            onTap: () => _open3DShowroom(car),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Locked3DPreview extends StatelessWidget {
  const _Locked3DPreview({
    required this.car,
    required this.onUpgrade,
  });

  final AlgeriaCar car;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 210,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CarPhotoImage(car: car, fit: BoxFit.cover),
            Container(
              color: const Color(0xBB0A0A0F),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    color: AccountPass.premium.color,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Interactive 3D Showroom',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Upgrade to Premium Pass or Showroom Pass to orbit and zoom cars in 3D.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: onUpgrade,
                    style: FilledButton.styleFrom(
                      backgroundColor: AccountPass.premium.color,
                      foregroundColor: const Color(0xFF0A0A0F),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(
                      Icons.workspace_premium_rounded,
                      size: 16,
                    ),
                    label: const Text(
                      'Upgrade Pass',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetInput extends StatelessWidget {
  const _SheetInput({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: _dropdownDecoration(label).copyWith(hintText: hint),
    );
  }
}

InputDecoration _dropdownDecoration(String label) {
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(
      color: Colors.white.withValues(alpha: 0.6),
      fontSize: 12,
    ),
    hintStyle: TextStyle(
      color: Colors.white.withValues(alpha: 0.3),
      fontSize: 12,
    ),
    filled: true,
    fillColor: const Color(0xFF181824),
    isDense: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );
}

class _CarCard extends StatelessWidget {
  const _CarCard({
    required this.car,
    required this.has3DAccess,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onTap,
  });

  final AlgeriaCar car;
  final bool has3DAccess;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isOfficial = car.condition == 'Official New';

    return Car3DTiltCard(
      accentColor: car.accentColor,
      child: Material(
        color: const Color(0xFF14141E),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 140,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CarPhotoImage(car: car, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              Colors.transparent,
                              const Color(0xFF14141E),
                            ],
                            stops: const [0.0, 0.48, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: car.id.startsWith('dealer-')
                                ? AccountPass.showroom.color
                                    .withValues(alpha: 0.85)
                                : isOfficial
                                    ? const Color(0xCC065F46)
                                    : const Color(0xCC78350F),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            car.id.startsWith('dealer-')
                                ? 'DEALER'
                                : isOfficial
                                    ? 'NEW DZ'
                                    : 'MARKET',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xBB0A0A0F),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    has3DAccess
                                        ? Icons.view_in_ar_rounded
                                        : Icons.lock_outline_rounded,
                                    color: has3DAccess
                                        ? car.accentColor
                                        : AccountPass.premium.color,
                                    size: 12,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    has3DAccess ? '3D' : 'PRO',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            Material(
                              color: const Color(0xBB0A0A0F),
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: onFavoriteToggle,
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    color: isFavorite
                                        ? const Color(0xFFF43F5E)
                                        : Colors.white70,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${car.brand} • ${car.category} • ${car.year}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.58),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          car.model,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _SpecBadge(label: '${car.horsepower} HP'),
                            _SpecBadge(label: car.fuel),
                            _SpecBadge(label: car.transmission),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    car.compactPrice,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    car.displayCentimes,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: car.accentColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: Colors.white.withValues(alpha: 0.45),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecBadge extends StatelessWidget {
  const _SpecBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.8),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
