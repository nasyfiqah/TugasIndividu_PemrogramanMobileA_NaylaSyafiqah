import 'package:material_ui/material_ui.dart';

import '../models/air_quality_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/aqi_card.dart';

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
    if (!mounted) return;

    final city = saved ?? _defaultCity;
    _controller.text = city;
    setState(() => _lastCity = saved);
    _search(city);
  }

  /// Ambil data dari API, lalu simpan kota jika pencarian berhasil.
  Future<AirQuality> _fetchAndSave(String city) async {
    final result = await _api.fetchAirQuality(city);
    await _storage.saveLastCity(city);
    if (mounted) setState(() => _lastCity = city);
    return result;
  }

  void _search(String input) {
    final city = input.trim().toLowerCase();
    if (city.isEmpty) return;

    setState(() {
      _futureAirQuality = _fetchAndSave(city);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Air Quality App'), centerTitle: true),
      body: SafeArea(
        // Batasi lebar agar tetap rapi di layar lebar (laptop/Chrome)
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Kolom pencarian
                  TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _search,
                    decoration: InputDecoration(
                      hintText: 'Cari kota (contoh: jakarta, bandung)',
                      prefixIcon: const Icon(Icons.location_city),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          _search(_controller.text);
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _lastCity == null
                        ? 'Belum ada kota yang tersimpan'
                        : 'Kota terakhir dicari: $_lastCity',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // Hasil: ditangani oleh FutureBuilder
                  Expanded(
                    child: _futureAirQuality == null
                        ? const Center(child: CircularProgressIndicator())
                        : FutureBuilder<AirQuality>(
                            future: _futureAirQuality,
                            builder: (context, snapshot) {
                              // 1. LOADING
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircularProgressIndicator(),
                                      SizedBox(height: 12),
                                      Text('Mengambil data kualitas udara...'),
                                    ],
                                  ),
                                );
                              }

                              // 3. ERROR
                              if (snapshot.hasError) {
                                final message = snapshot.error
                                    .toString()
                                    .replaceFirst('Exception: ', '');
                                return Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.cloud_off,
                                        size: 64,
                                        color: Colors.redAccent,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        message,
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 12),
                                      FilledButton.icon(
                                        onPressed: () =>
                                            _search(_controller.text),
                                        icon: const Icon(Icons.refresh),
                                        label: const Text('Coba lagi'),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              // 2. SUCCESS
                              final data = snapshot.data!;
                              return AqiCard(data: data);
                            },
                          ),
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
