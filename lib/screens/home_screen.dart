import 'package:material_ui/material_ui.dart';

import '../core/aqi_style.dart';
import '../models/air_quality_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/aqi_card.dart';
import '../widgets/glass_card.dart';
import '../widgets/haze_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();
  final TextEditingController _controller = TextEditingController();

  // Future disimpan di state (bukan dibuat di dalam build())
  // agar request tidak terulang setiap kali layar di-rebuild.
  Future<AirQuality>? _futureAirQuality;
  String? _lastCity;
  List<String> _recentCities = [];

  /// AQI terakhir yang berhasil dimuat, untuk warna langit.
  /// -1 = belum ada data (langit abu-abu kebiruan).
  int _skyAqi = -1;

  static const String _defaultCity = 'jakarta';

  @override
  void initState() {
    super.initState();
    _loadLastCity();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Saat aplikasi dibuka: baca kota terakhir dari SharedPreferences,
  /// lalu langsung tampilkan kualitas udaranya.
  Future<void> _loadLastCity() async {
    final saved = await _storage.getLastCity();
    final recent = await _storage.getRecentCities();
    if (!mounted) return;

    final city = saved ?? _defaultCity;
    _controller.text = city;
    setState(() {
      _lastCity = saved;
      _recentCities = recent;
    });
    _search(city);
  }

  /// Ambil data dari API, lalu simpan kota jika pencarian berhasil.
  Future<AirQuality> _fetchAndSave(String city) async {
    final result = await _api.fetchAirQuality(city);
    await _storage.saveLastCity(city);
    final recent = await _storage.addRecentCity(city);
    if (mounted) {
      setState(() {
        _lastCity = city;
        _recentCities = recent;
        _skyAqi = result.aqi;
      });
    }
    return result;
  }

  void _search(String input) {
    final city = input.trim().toLowerCase();
    if (city.isEmpty) return;

    FocusScope.of(context).unfocus();
    _controller.text = city;
    setState(() {
      _futureAirQuality = _fetchAndSave(city);
    });
  }

  @override
  Widget build(BuildContext context) {
    final onSky = onSkyColor(_skyAqi);

    return Scaffold(
      body: HazeBackground(
        aqi: _skyAqi,
        child: SafeArea(
          // Batasi lebar agar tetap rapi di layar lebar (laptop/Chrome)
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                children: [
                  _Header(color: onSky),
                  const SizedBox(height: 18),
                  _SearchBar(controller: _controller, onSearch: _search),
                  const SizedBox(height: 10),
                  _LastCityInfo(
                    lastCity: _lastCity,
                    recentCities: _recentCities,
                    color: onSky,
                    onTap: _search,
                  ),
                  const SizedBox(height: 16),

                  // Hasil: ditangani oleh FutureBuilder
                  _futureAirQuality == null
                      ? const _LoadingView()
                      : FutureBuilder<AirQuality>(
                          future: _futureAirQuality,
                          builder: (context, snapshot) {
                            // 1. LOADING
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const _LoadingView();
                            }

                            // 3. ERROR
                            if (snapshot.hasError) {
                              final message = snapshot.error
                                  .toString()
                                  .replaceFirst('Exception: ', '');
                              return _ErrorView(
                                message: message,
                                onRetry: () => _search(_controller.text),
                              );
                            }

                            // 2. SUCCESS
                            return AqiCard(data: snapshot.data!);
                          },
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Color color;

  const _Header({required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.air_rounded, color: Color(0xFF3A9BDC), size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Air Quality App',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                'Seberapa bersih udara di kotamu hari ini?',
                style: TextStyle(
                  fontSize: 13.5,
                  color: color.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSearch;

  const _SearchBar({required this.controller, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.location_city_rounded, color: Color(0xFF6B7A90)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              onSubmitted: onSearch,
              decoration: const InputDecoration(
                hintText: 'Cari kota (contoh: jakarta, bandung)',
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton.filled(
            onPressed: () => onSearch(controller.text),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF14243B),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Cari',
          ),
        ],
      ),
    );
  }
}

/// "Kota terakhir dicari" (dari SharedPreferences) + tombol pintasan
/// kota-kota yang pernah dicari.
class _LastCityInfo extends StatelessWidget {
  final String? lastCity;
  final List<String> recentCities;
  final Color color;
  final ValueChanged<String> onTap;

  const _LastCityInfo({
    required this.lastCity,
    required this.recentCities,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Row(
            children: [
              Icon(Icons.history_rounded, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  lastCity == null
                      ? 'Belum ada kota yang tersimpan'
                      : 'Kota terakhir dicari: ${_title(lastCity!)}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: color),
                ),
              ),
            ],
          ),
        ),
        if (recentCities.length > 1) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recentCities.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final city = recentCities[index];
                return ActionChip(
                  onPressed: () => onTap(city),
                  label: Text(_title(city)),
                  avatar: const Icon(Icons.place_rounded, size: 16),
                  backgroundColor: Colors.white.withValues(alpha: 0.75),
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF14243B),
                  ),
                  visualDensity: VisualDensity.compact,
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  /// "jakarta" → "Jakarta"
  static String _title(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// State LOADING: ikon udara yang "bernapas" (membesar-mengecil).
class _LoadingView extends StatefulWidget {
  const _LoadingView();

  @override
  State<_LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<_LoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 20),
      child: Column(
        children: [
          ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.1).animate(
              CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
            ),
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: const Color(0xFF3A9BDC).withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.air_rounded,
                size: 48,
                color: Color(0xFF3A9BDC),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Mengambil data kualitas udara...',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF14243B),
            ),
          ),
          const SizedBox(height: 14),
          const SizedBox(
            width: 140,
            child: LinearProgressIndicator(
              minHeight: 5,
              borderRadius: BorderRadius.all(Radius.circular(99)),
            ),
          ),
        ],
      ),
    );
  }
}

/// State ERROR: pesan yang jelas + tombol coba lagi.
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: const Color(0xFFD9364E).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              size: 42,
              color: Color(0xFFD9364E),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Ups, data belum bisa dimuat',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF14243B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7A90)),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF14243B),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
