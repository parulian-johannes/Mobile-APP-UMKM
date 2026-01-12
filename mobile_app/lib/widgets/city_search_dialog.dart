import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/theme.dart';
import '../utils/maps_service.dart';
import '../utils/local_cities_service.dart';
import '../utils/city_api_service.dart';

class CitySearchDialog extends StatefulWidget {
  const CitySearchDialog({super.key});

  @override
  State<CitySearchDialog> createState() => _CitySearchDialogState();
}

class _CitySearchDialogState extends State<CitySearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, String>> _results = [];
  bool _loading = false;
  String? _lastError;

  @override
  void initState() {
    super.initState();
    // Load initial offline suggestions so the list is never empty
    _search('');
  }

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _lastError = null;
    });
    try {
      final List<Map<String, String>> items = [];

      // 1) Panggil API backend (online) untuk data kota/kabupaten Indonesia dengan koordinat
      try {
        final api = await CityApiService.search(query);
        for (final m in api) {
          final name = (m['name'] ?? '') as String;
          final prov = (m['province'] ?? '') as String;
          final type = (m['type'] ?? '') as String;
          final lat = (m['lat'] as num?)?.toDouble();
          final lng = (m['lng'] as num?)?.toDouble();
          if (name.isEmpty || lat == null || lng == null) continue;
          items.add({
            'source': 'api',
            'name': name,
            'subtitle': '$type • $prov',
            'lat': lat.toString(),
            'lng': lng.toString(),
          });
        }
      } catch (e) {
        _lastError = 'API kota gagal: $e';
      }

      // 2) Lengkapi dengan hasil Google (opsional)
      try {
        final remote = await MapsService.autocompleteCities(query);
        items.addAll(remote);
      } catch (e) {
        // Diamkan agar hasil lokal tetap tampil; error ditunjukkan di UI bawah
        _lastError = e.toString();
      }

      // 3) Jika list masih kosong, pakai saran offline agar tidak kosong
      if (items.isEmpty) {
        List<String> local = await LocalCitiesService.search(query);
        if (local.isEmpty) {
          local = await LocalCitiesService.search('');
        }
        items.addAll(local.map((name) => {
              'source': 'local',
              'name': name,
            }));
      }

      setState(() => _results = items);
    } catch (e) {
      setState(() => _lastError = e.toString());
      Get.snackbar(
        'Error',
        'Gagal mencari kota: $e',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 16.w, bottom: bottomInset + 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cari Kota/Kabupaten',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Semarang, Kota Bandung, Kabupaten Kudus',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) {
                  // For <2 chars, still show offline suggestions
                  if (v.trim().length < 2) {
                    _search('');
                  } else {
                    _search(v.trim());
                  }
                },
                onSubmitted: (v) {
                  if (v.trim().isNotEmpty) _search(v.trim());
                },
              ),
              SizedBox(height: 12.h),
              if (_loading)
                const LinearProgressIndicator(),
              SizedBox(height: 8.h),
              Expanded(
                child: _results.isEmpty
                    ? Builder(
                        builder: (_) {
                          final q = _searchController.text.trim();
                          String message;
                          if (_lastError != null) {
                            message = 'Tidak bisa memuat hasil online: $_lastError\nMenampilkan daftar kota offline.';
                          } else if (q.length < 2) {
                            message = 'Masukkan minimal 2 huruf untuk pencarian.\nMenampilkan daftar kota offline.';
                          } else {
                            message = 'Tidak ada hasil untuk "$q".\nCoba kata kunci lain (contoh: "Kota Jakarta", "Kabupaten Kudus").';
                          }
                          return Text(
                            message,
                            style: TextStyle(fontSize: 14.sp),
                          );
                        },
                      )
                    : ListView.separated(
                        itemCount: _results.length,
                        separatorBuilder: (_, __) => Divider(height: 1.h),
                        itemBuilder: (context, index) {
                          final item = _results[index];
                          final isLocal = item['source'] == 'local';
                          final isApi = item['source'] == 'api';
                          final title = isLocal
                              ? (item['name'] ?? '')
                              : isApi
                                  ? (item['name'] ?? '')
                                  : (item['description'] ?? '');
                          return ListTile(
                            title: Text(title),
                            subtitle: isLocal
                                ? const Text('Sumber: Lokal (offline)')
                                : isApi
                                    ? Text(item['subtitle'] ?? 'Indonesia')
                                    : null,
                            onTap: () => Navigator.of(context).pop(item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
