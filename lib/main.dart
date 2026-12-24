import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bildirim.dart';
import 'giris_ekrani.dart';
import 'vecizeler.dart';
import 'yedek_ve_yukle.dart';

final GlobalKey<AnaSayfaState> _anaSayfaKey = GlobalKey<AnaSayfaState>();

class _TemaPaleti {
  final String ad;
  final Color arkaPlan, kartArkaPlan, vurgu, metin, altMetin, cerceve;
  final bool koyu;
  const _TemaPaleti(this.ad, this.arkaPlan, this.kartArkaPlan, this.vurgu,
      this.metin, this.altMetin, this.cerceve, this.koyu);
}

class _RenkSecenegi {
  final String ad;
  final Color? renk;
  const _RenkSecenegi(this.ad, this.renk);
}

class _FontSecenegi {
  final String kod, ad;
  const _FontSecenegi(this.kod, this.ad);
}

const List<_TemaPaleti> _temalar = [
  _TemaPaleti('Mushaf Parşömen', Color(0xFFF6F1E3), Color(0xFFFFFDF7),
      Color(0xFF14532D), Color(0xFF1F2937), Color(0xFF57534E), Color(0xFFD6C7A1), false),
  _TemaPaleti('Osmanlı Sepya', Color(0xFFEDE0C8), Color(0xFFF7EFE0),
      Color(0xFF6B3E1E), Color(0xFF2C1A0E), Color(0xFF6E4E37), Color(0xFFC7AD82), false),
  _TemaPaleti('Buz Beyazı', Color(0xFFF4F6F9), Color(0xFFFFFFFF),
      Color(0xFF1E3A5F), Color(0xFF0F172A), Color(0xFF64748B), Color(0xFFCBD5E1), false),
  _TemaPaleti('Gece Zümrütü', Color(0xFF0A1F16), Color(0xFF112E22),
      Color(0xFFD4AF37), Color(0xFFF5F1E6), Color(0xFFCBD5E1), Color(0xFF2B5944), true),
  _TemaPaleti('Gece Laciverti', Color(0xFF0B1324), Color(0xFF131F38),
      Color(0xFFE5C158), Color(0xFFF1F5F9), Color(0xFF94A3B8), Color(0xFF27395E), true),
  _TemaPaleti('Saf Siyah (AMOLED)', Color(0xFF000000), Color(0xFF111214),
      Color(0xFFE8B949), Color(0xFFECEFF4), Color(0xFF9CA3AF), Color(0xFF2B2F36), true),
];

const List<_RenkSecenegi> _vurguRenkleri = [
  _RenkSecenegi('Tema', null),
  _RenkSecenegi('Zümrüt', Color(0xFF15803D)),
  _RenkSecenegi('Altın', Color(0xFFD4AF37)),
  _RenkSecenegi('Kehribar', Color(0xFFD97706)),
  _RenkSecenegi('Lacivert', Color(0xFF2563EB)),
  _RenkSecenegi('Turkuaz', Color(0xFF0D9488)),
  _RenkSecenegi('Bordo', Color(0xFF9F1239)),
  _RenkSecenegi('Mürdüm', Color(0xFF7E22CE)),
  _RenkSecenegi('Bakır', Color(0xFFB45309)),
];

const List<_RenkSecenegi> _yaziRenkleri = [
  _RenkSecenegi('Tema', null),
  _RenkSecenegi('Kömür', Color(0xFF1A1A1A)),
  _RenkSecenegi('Sepya', Color(0xFF3E2723)),
  _RenkSecenegi('Mürekkep', Color(0xFF1E293B)),
  _RenkSecenegi('Koyu Yeşil', Color(0xFF064E3B)),
  _RenkSecenegi('Bordo', Color(0xFF581C2E)),
  _RenkSecenegi('Krem', Color(0xFFF5EEDB)),
  _RenkSecenegi('Beyaz', Color(0xFFFFFFFF)),
  _RenkSecenegi('Altın', Color(0xFFE5C158)),
  _RenkSecenegi('Gümüş', Color(0xFFCBD5E1)),
];

const List<_RenkSecenegi> _arapcaRenkleri = [
  _RenkSecenegi('Vurgu', null),
  _RenkSecenegi('Altın', Color(0xFFE5C158)),
  _RenkSecenegi('Zümrüt', Color(0xFF15803D)),
  _RenkSecenegi('Turkuaz', Color(0xFF0D9488)),
  _RenkSecenegi('Krem', Color(0xFFF5EEDB)),
  _RenkSecenegi('Koyu Kahve', Color(0xFF4E342E)),
];

const List<_FontSecenegi> _fontlar = [
  _FontSecenegi('KitapSerif', 'Lora (Kitap)'),
  _FontSecenegi('HatBaslik', 'Playfair (Hat)'),
  _FontSecenegi('MushafFont', 'Amiri (Mushaf)'),
  _FontSecenegi('serif', 'Klasik Roman'),
  _FontSecenegi('sans-serif', 'Modern Sade'),
  _FontSecenegi('sans-serif-medium', 'Orta Tok'),
  _FontSecenegi('sans-serif-light', 'Zarif İnce'),
  _FontSecenegi('sans-serif-condensed', 'Dergi Dar'),
  _FontSecenegi('monospace', 'Daktilo'),
  _FontSecenegi('cursive', 'Kaligrafik'),
];

const List<String> _sabitKitaplar = [
  'Kur’an-ı Kerim',
  'Hadis-i Şerif',
  'Sözler',
  'Mektubat',
  'Lem’alar',
  'Şualar',
  'İşârâtü’l-İ’câz',
  'Mesnevî-i Nuriye',
  'Barla Lâhikası',
  'Kastamonu Lâhikası',
  'Emirdağ Lâhikası',
  'Tarihçe-i Hayat',
  'Sikke-i Tasdik-i Gaybî',
  'Asâ-yı Mûsâ',
  'Muhâkemât',
  'İman ve Küfür Muvazeneleri',
];

class _AktifTemaBilgisi {
  final _TemaPaleti palet;
  final Color vurgu;
  const _AktifTemaBilgisi(this.palet, this.vurgu);
}

final ValueNotifier<_AktifTemaBilgisi> _uygulamaTemasi =
    ValueNotifier<_AktifTemaBilgisi>(_AktifTemaBilgisi(_temalar[0], _temalar[0].vurgu));

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NurdanVecizelerApp());
}

class NurdanVecizelerApp extends StatelessWidget {
  const NurdanVecizelerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<_AktifTemaBilgisi>(
      valueListenable: _uygulamaTemasi,
      builder: (context, bilgi, _) {
        final p = bilgi.palet;
        final v = bilgi.vurgu;
        final scheme = ColorScheme.fromSeed(
          seedColor: v,
          brightness: p.koyu ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: v,
          secondary: v,
          surface: p.kartArkaPlan,
          onSurface: p.metin,
        );

        return MaterialApp(
          title: 'Nurdan Vecizeler',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: p.koyu ? Brightness.dark : Brightness.light,
            colorScheme: scheme,
            scaffoldBackgroundColor: p.arkaPlan,
            canvasColor: p.kartArkaPlan,
            dividerColor: p.cerceve.withOpacity(0.75),
            chipTheme: ChipThemeData(
              backgroundColor: p.kartArkaPlan,
              selectedColor: v.withOpacity(p.koyu ? 0.28 : 0.16),
              checkmarkColor: v,
              side: BorderSide(color: p.cerceve),
              labelStyle: TextStyle(color: p.metin, fontSize: 12.5),
              secondaryLabelStyle:
                  TextStyle(color: v, fontWeight: FontWeight.bold, fontSize: 12.5),
              brightness: p.koyu ? Brightness.dark : Brightness.light,
            ),
            snackBarTheme: SnackBarThemeData(
              backgroundColor: p.koyu ? const Color(0xFF1F2937) : p.metin,
              contentTextStyle: TextStyle(color: p.koyu ? p.metin : Colors.white),
              behavior: SnackBarBehavior.floating,
            ),
          ),
          home: GirisEkrani(sonrakiSayfa: AnaSayfa(key: _anaSayfaKey)),
        );
      },
    );
  }
}

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});
  @override
  State<AnaSayfa> createState() => AnaSayfaState();
}

class AnaSayfaState extends State<AnaSayfa> {
  static const _ozelKey = 'sprz_ozel_vecizeler_v1';
  static const _gizliKey = 'sprz_duzenlenen_eskiler_v1';
  static const _silinenKey = 'sprz_silinen_varsayilan_v1';
  static const _ekstraKitapKey = 'sprz_ekstra_kitaplar_v1';
  static const _kitapSirasiKey = 'sprz_kitap_sirasi_v1';
  static const _gizliKitapKey = 'sprz_gizli_kitaplar_v1';
  static const _bildirimTumKey = 'sprz_bildirim_tum_kitaplar_v1';
  static const _bildirimKitaplarKey = 'sprz_bildirim_kitaplari_v1';

  List<Vecize> _tumVecizeler = List<Vecize>.from(varsayilanVecizeler);
  List<Vecize> _havuzVecizeler = List<Vecize>.from(varsayilanVecizeler);
  Set<String> _gizliMetinler = {};
  Set<String> _silinenVarsayilanlar = {};
  List<String> _ekstraKitaplar = [];
  List<String> _kitapSirasi = [];
  Set<String> _gizliKitaplar = {};

  int _sekmeIndex = 0;
  int _aktifIndex = 0;
  String _seciliEser = 'Tümü';
  String _seciliFavoriEser = 'Tümü';
  String _aramaMetni = '';
  int _siralamaModu = 0; // 0: Adil karma, 1: Yeni eklenenler önce, 2: Kitap sırası
  int _acilisModu = 0; // 0: Kaldığım yer, 1: Rastgele, 2: Son eklenen

  Set<String> _favoriler = {};
  List<String> _saatler = ['09:00', '14:00', '21:00'];
  bool _periyodikAktif = false;
  int _periyodikDk = 120;
  bool _bildirimTumKitaplar = true;
  Set<String> _bildirimSeciliEserler = {};

  int _temaIndex = 0;
  int _vurguRenkIndex = 0;
  int _yaziRenkIndex = 0;
  int _arapcaRenkIndex = 0;
  double _yaziBoyutu = 19.0;
  double _arapcaBoyutFarki = 3.0;
  double _satirAraligi = 1.65;
  double _harfAraligi = 0.0;
  String _yaziTipi = 'KitapSerif';
  bool _kalinYazi = false;
  bool _italikYazi = false;
  int _hizalamaModu = 0; // 0: Ortala, 1: Sola, 2: İki yana
  bool _arapcaGoster = true;
  bool _tirnakGoster = true;
  bool _vakitSeridiGoster = true;

  bool _alarmIzniVar = true;
  String? _sonrakiBildirimSaati;
  final TextEditingController _aramaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _baslangicKurulumu();
  }

  @override
  void dispose() {
    _aramaCtrl.dispose();
    super.dispose();
  }

  _TemaPaleti get _tema => _temalar[_temaIndex.clamp(0, _temalar.length - 1)];
  Color get _vurgu =>
      _vurguRenkleri[_vurguRenkIndex.clamp(0, _vurguRenkleri.length - 1)].renk ??
      _tema.vurgu;
  Color get _vecizeRengi =>
      _yaziRenkleri[_yaziRenkIndex.clamp(0, _yaziRenkleri.length - 1)].renk ??
      _tema.metin;
  Color get _arapcaRengi =>
      _arapcaRenkleri[_arapcaRenkIndex.clamp(0, _arapcaRenkleri.length - 1)].renk ??
      _vurgu;

  TextAlign get _vecizeHizalama => _hizalamaModu == 1
      ? TextAlign.left
      : (_hizalamaModu == 2 ? TextAlign.justify : TextAlign.center);

  void _temayiYay() {
    _uygulamaTemasi.value = _AktifTemaBilgisi(_tema, _vurgu);
  }

  bool get _kontrastDusukMu {
    final metinParlak = ThemeData.estimateBrightnessForColor(_vecizeRengi);
    final zeminParlak = ThemeData.estimateBrightnessForColor(_tema.kartArkaPlan);
    return metinParlak == zeminParlak;
  }

  Future<void> _baslangicKurulumu() async {
    await bildirimBaslat(
      onBildirimPaylas: (Vecize v) {
        if (mounted) paylasSecenekleriGoster(v);
      },
      onBildirimFavori: (String metin) async {
        if (!mounted) return;
        setState(() => _favoriler.add(metin));
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('favoriler', _favoriler.toList());
      },
    );
    await _ayarlariYukle(acilis: true);
    await _izinVePlanla();
  }

  String _trNormalize(String s) {
    return s
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase()
        .replaceAll('\u0307', '')
        .replaceAll('î', 'i')
        .replaceAll('â', 'a')
        .replaceAll('û', 'u')
        .replaceAll('’', '')
        .replaceAll("'", '')
        .replaceAll('`', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _tirnakTemizle(String metin) {
    var m = metin.trim();
    const basSon = ['"', '“', '”', '„', '‟', '«', '»'];
    bool degisti = true;
    while (degisti && m.isNotEmpty) {
      degisti = false;
      for (final ch in basSon) {
        if (m.startsWith(ch)) {
          m = m.substring(ch.length).trim();
          degisti = true;
        }
        if (m.endsWith(ch)) {
          m = m.substring(0, m.length - ch.length).trim();
          degisti = true;
        }
      }
    }
    return m;
  }

  String _gorunenMetin(String ham) {
    final t = _tirnakTemizle(ham);
    return _tirnakGoster ? '“$t”' : t;
  }

  String _tamKaynakMetni(Vecize v) {
    final e = v.eser.trim();
    final k = v.kaynak.trim();
    if (k.isEmpty || _trNormalize(k) == _trNormalize(e)) return e;
    if (_trNormalize(k).startsWith(_trNormalize(e))) return k;
    return '$e, $k';
  }

  String _kaynakBirlestir(String eser, String hamKaynak) {
    final e = eser.trim();
    final k = hamKaynak.trim();
    if (k.isEmpty || _trNormalize(k) == _trNormalize(e)) return e;
    if (_trNormalize(k).startsWith(_trNormalize(e))) return k;
    return '$e, $k';
  }

  String _bolumAyikla(String eser, String kaynak) {
    final e = eser.trim();
    final k = kaynak.trim();
    if (k.isEmpty || _trNormalize(k) == _trNormalize(e)) return '';
    final kLow = k.toLowerCase();
    final eLow = e.toLowerCase();
    if (kLow.startsWith('$eLow,')) return k.substring(e.length + 1).trim();
    if (kLow.startsWith('$eLow -')) return k.substring(e.length + 2).trim();
    if (_trNormalize(k).startsWith('${_trNormalize(e)} ') && k.contains(',')) {
      return k.substring(k.indexOf(',') + 1).trim();
    }
    return k;
  }

  List<String> _siraliTumKitaplar({
    required List<Vecize> birlesik,
    required List<String> ekstra,
    required List<String> sira,
    bool gizlileriDahilEt = false,
  }) {
    final varOlan = <String>{
      ..._sabitKitaplar,
      ...ekstra,
      ...birlesik.map((v) => v.eser.trim()).where((e) => e.isNotEmpty),
    };
    final sonuc = <String>[];
    for (final k in sira) {
      if (varOlan.contains(k) && !sonuc.contains(k)) sonuc.add(k);
    }
    for (final k in _sabitKitaplar) {
      if (varOlan.contains(k) && !sonuc.contains(k)) sonuc.add(k);
    }
    final kalan = varOlan.where((k) => !sonuc.contains(k)).toList()..sort();
    sonuc.addAll(kalan);
    if (gizlileriDahilEt) return sonuc;
    return sonuc
        .where((k) => !_gizliKitaplar.contains(k) || birlesik.any((v) => v.eser == k))
        .toList();
  }

  List<Vecize> _havuzOlustur(List<Vecize> birlesik, List<String> siraliKitaplar) {
    if (birlesik.isEmpty) return [];
    if (_siralamaModu == 1) return List<Vecize>.from(birlesik);
    if (_siralamaModu == 2) {
      final kopya = List<Vecize>.from(birlesik);
      kopya.sort((a, b) {
        final ia = siraliKitaplar.indexOf(a.eser);
        final ib = siraliKitaplar.indexOf(b.eser);
        return (ia == -1 ? 9999 : ia).compareTo(ib == -1 ? 9999 : ib);
      });
      return kopya;
    }
    final adil = adilKitapTuruHavuzu(birlesik, karistir: false);
    return adil.isNotEmpty ? adil : birlesik;
  }

  Future<void> _ayarlariYukle({bool acilis = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final ozeller = await ozelVecizeleriGetir();
    final gizliler = (prefs.getStringList(_gizliKey) ?? []).toSet();
    final silinenler = (prefs.getStringList(_silinenKey) ?? []).toSet();
    final ekstraKitaplar = prefs.getStringList(_ekstraKitapKey) ?? [];
    final kitapSirasi = (prefs.getStringList(_kitapSirasiKey) ?? []).toSet().toList();
    final gizliKitaplar = (prefs.getStringList(_gizliKitapKey) ?? []).toSet();

    final birlesik = <Vecize>[
      ...ozeller,
      ...varsayilanVecizeler
          .where((v) => !gizliler.contains(v.metin) && !silinenler.contains(v.metin)),
    ];

    final kayitliFav = prefs.getStringList('favoriler') ?? [];
    final kayitliSaatler = prefs.getStringList('saatler');
    final periyodik = prefs.getBool('periyodikAktif') ?? false;
    final periyodikDk = prefs.getInt('periyodikDk') ?? 120;
    final bildirimTum = prefs.getBool(_bildirimTumKey) ?? true;
    final bildirimKitaplari = (prefs.getStringList(_bildirimKitaplarKey) ?? []).toSet();

    final tema = prefs.getInt('temaIndex') ?? 0;
    final vurguIdx = prefs.getInt('sprz_vurgu_renk_idx') ?? 0;
    final yaziRenkIdx = prefs.getInt('sprz_yazi_renk_idx') ?? 0;
    final arapcaRenkIdx = prefs.getInt('sprz_arapca_renk_idx') ?? 0;
    final boyut = prefs.getDouble('yaziBoyutu') ?? 19.0;
    final arapcaFark = prefs.getDouble('sprz_arapca_fark') ?? 3.0;
    final satirAr = prefs.getDouble('sprz_satir_araligi') ?? 1.65;
    final harfAr = prefs.getDouble('sprz_harf_araligi') ?? 0.0;
    final font = prefs.getString('yaziTipi') ?? 'KitapSerif';
    final kalin = prefs.getBool('sprz_kalin_yazi') ?? false;
    final italik = prefs.getBool('sprz_italik_yazi') ?? false;
    final hiza = prefs.getInt('sprz_hizalama') ?? 0;
    final arapca = prefs.getBool('sprz_arapca_goster') ?? true;
    final tirnak = prefs.getBool('sprz_tirnak_goster') ?? true;
    final vakitSerit = prefs.getBool('sprz_vakit_seridi') ?? true;
    final siraModu = prefs.getInt('sprz_siralama_modu') ?? 0;
    final acilisModu = prefs.getInt('sprz_acilis_modu') ?? 0;
    final sonIdx = prefs.getInt('aktifIndex') ?? 0;

    if (!mounted) return;
    setState(() {
      _gizliMetinler = gizliler;
      _silinenVarsayilanlar = silinenler;
      _ekstraKitaplar = ekstraKitaplar;
      _kitapSirasi = kitapSirasi;
      _gizliKitaplar = gizliKitaplar;
      _tumVecizeler = birlesik;
      _siralamaModu = siraModu.clamp(0, 2);
      _acilisModu = acilisModu.clamp(0, 2);

      final sirali = _siraliTumKitaplar(
          birlesik: birlesik, ekstra: ekstraKitaplar, sira: kitapSirasi, gizlileriDahilEt: true);
      _havuzVecizeler = _havuzOlustur(birlesik, sirali);
      _favoriler = kayitliFav.toSet();
      if (kayitliSaatler != null && kayitliSaatler.isNotEmpty) _saatler = kayitliSaatler;
      _periyodikAktif = periyodik;
      _periyodikDk = periyodikDk;
      _bildirimTumKitaplar = bildirimTum;
      _bildirimSeciliEserler = bildirimKitaplari;

      _temaIndex = tema.clamp(0, _temalar.length - 1);
      _vurguRenkIndex = vurguIdx.clamp(0, _vurguRenkleri.length - 1);
      _yaziRenkIndex = yaziRenkIdx.clamp(0, _yaziRenkleri.length - 1);
      _arapcaRenkIndex = arapcaRenkIdx.clamp(0, _arapcaRenkleri.length - 1);
      _yaziBoyutu = boyut.clamp(14.0, 32.0);
      _arapcaBoyutFarki = arapcaFark.clamp(-2.0, 10.0);
      _satirAraligi = satirAr.clamp(1.2, 2.2);
      _harfAraligi = harfAr.clamp(0.0, 1.5);
      _yaziTipi = _fontlar.any((f) => f.kod == font) ? font : 'KitapSerif';
      _kalinYazi = kalin;
      _italikYazi = italik;
      _hizalamaModu = hiza.clamp(0, 2);
      _arapcaGoster = arapca;
      _tirnakGoster = tirnak;
      _vakitSeridiGoster = vakitSerit;

      if (_seciliEser != 'Tümü' &&
          !birlesik.any((v) => v.eser == _seciliEser) &&
          !_ekstraKitaplar.contains(_seciliEser)) {
        _seciliEser = 'Tümü';
        _aktifIndex = 0;
      }
      if (_seciliFavoriEser != 'Tümü' && !birlesik.any((v) => v.eser == _seciliFavoriEser)) {
        _seciliFavoriEser = 'Tümü';
      }

      if (_havuzVecizeler.isEmpty) {
        _aktifIndex = 0;
      } else if (acilis && _acilisModu == 1) {
        _aktifIndex = Random().nextInt(_havuzVecizeler.length);
      } else if (acilis && _acilisModu == 2 && ozeller.isNotEmpty) {
        final idx = _havuzVecizeler.indexWhere((v) => v.metin == ozeller.first.metin);
        _aktifIndex = idx != -1 ? idx : 0;
      } else {
        _aktifIndex = sonIdx % _havuzVecizeler.length;
      }
    });
    _temayiYay();
  }

  List<Vecize> _bildirimKaynakListesi() {
    if (_bildirimTumKitaplar || _bildirimSeciliEserler.isEmpty) return _tumVecizeler;
    final secili = _tumVecizeler.where((v) => _bildirimSeciliEserler.contains(v.eser)).toList();
    return secili.isNotEmpty ? secili : _tumVecizeler;
  }

  Future<void> _izinVePlanla() async {
    final ok = await alarmIzniKontrol();
    final kaynak = _bildirimKaynakListesi();
    final planliHavuz = adilKitapTuruHavuzu(kaynak, karistir: true);
    final kullanilacak = planliHavuz.isNotEmpty ? planliHavuz : kaynak;
    final sonraki = await bildirimleriPlanla(
      havuz: kullanilacak,
      saatler: _saatler,
      periyodikAktif: _periyodikAktif,
      periyodikDk: _periyodikDk,
      baslangicIndex: kullanilacak.isEmpty ? 0 : _aktifIndex % kullanilacak.length,
    );
    if (!mounted) return;
    setState(() {
      _alarmIzniVar = ok;
      _sonrakiBildirimSaati = sonraki;
    });
  }

  Future<void> _ayarlariKaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favoriler', _favoriler.toList());
    await prefs.setStringList('saatler', _saatler);
    await prefs.setBool('periyodikAktif', _periyodikAktif);
    await prefs.setInt('periyodikDk', _periyodikDk);
    await prefs.setBool(_bildirimTumKey, _bildirimTumKitaplar);
    await prefs.setStringList(_bildirimKitaplarKey, _bildirimSeciliEserler.toList());
    await prefs.setInt('temaIndex', _temaIndex);
    await prefs.setInt('sprz_vurgu_renk_idx', _vurguRenkIndex);
    await prefs.setInt('sprz_yazi_renk_idx', _yaziRenkIndex);
    await prefs.setInt('sprz_arapca_renk_idx', _arapcaRenkIndex);
    await prefs.setDouble('yaziBoyutu', _yaziBoyutu);
    await prefs.setDouble('sprz_arapca_fark', _arapcaBoyutFarki);
    await prefs.setDouble('sprz_satir_araligi', _satirAraligi);
    await prefs.setDouble('sprz_harf_araligi', _harfAraligi);
    await prefs.setString('yaziTipi', _yaziTipi);
    await prefs.setBool('sprz_kalin_yazi', _kalinYazi);
    await prefs.setBool('sprz_italik_yazi', _italikYazi);
    await prefs.setInt('sprz_hizalama', _hizalamaModu);
    await prefs.setBool('sprz_arapca_goster', _arapcaGoster);
    await prefs.setBool('sprz_tirnak_goster', _tirnakGoster);
    await prefs.setBool('sprz_vakit_seridi', _vakitSeridiGoster);
    await prefs.setInt('sprz_siralama_modu', _siralamaModu);
    await prefs.setInt('sprz_acilis_modu', _acilisModu);
    await prefs.setInt('aktifIndex', _aktifIndex);
  }

  Future<void> _kitapMetaKaydet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_ekstraKitapKey, _ekstraKitaplar);
    await prefs.setStringList(_kitapSirasiKey, _kitapSirasi.toSet().toList());
    await prefs.setStringList(_gizliKitapKey, _gizliKitaplar.toList());
    await prefs.setStringList(_gizliKey, _gizliMetinler.toList());
    await prefs.setStringList(_silinenKey, _silinenVarsayilanlar.toList());
  }

  Future<void> _ozelListeyiKaydet(List<Vecize> liste) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_ozelKey, liste.map((v) => jsonEncode(v.toMap())).toList());
  }

  List<String> get _eserListesi => [
        'Tümü',
        ..._siraliTumKitaplar(
            birlesik: _tumVecizeler, ekstra: _ekstraKitaplar, sira: _kitapSirasi)
      ];

  List<String> get _secilebilirKitaplar {
    final l = _siraliTumKitaplar(
        birlesik: _tumVecizeler,
        ekstra: _ekstraKitaplar,
        sira: _kitapSirasi,
        gizlileriDahilEt: true);
    return l.isEmpty ? List<String>.from(_sabitKitaplar) : l;
  }

  Map<String, int> get _kitapSayilari {
    final m = <String, int>{};
    for (final v in _tumVecizeler) {
      final ad = v.eser.trim().isEmpty ? 'Diğer' : v.eser.trim();
      m[ad] = (m[ad] ?? 0) + 1;
    }
    return m;
  }

  List<Vecize> get _filtreliVecizeler {
    final q = _trNormalize(_aramaMetni);
    return _havuzVecizeler.where((v) {
      if (_seciliEser != 'Tümü' && v.eser != _seciliEser) return false;
      if (q.isEmpty) return true;
      return _trNormalize(v.metin).contains(q) ||
          _trNormalize(v.eser).contains(q) ||
          _trNormalize(v.kaynak).contains(q) ||
          v.arapca.contains(_aramaMetni.trim());
    }).toList();
  }

  List<Vecize> get _favoriVecizeler =>
      _tumVecizeler.where((v) => _favoriler.contains(v.metin)).toList();

  void _favoriDegistir(Vecize v) async {
    HapticFeedback.selectionClick();
    setState(() {
      if (_favoriler.contains(v.metin)) {
        _favoriler.remove(v.metin);
      } else {
        _favoriler.add(v.metin);
      }
    });
    await _ayarlariKaydet();
  }

  String _paylasimMetni(Vecize v) {
    final k = _tamKaynakMetni(v);
    final t = _tirnakTemizle(v.metin);
    return v.arapca.isNotEmpty ? '${v.arapca}\n\n“$t”\n\n— $k' : '“$t”\n\n— $k';
  }

  Future<void> _panoyaKopyala(Vecize v) async {
    await Clipboard.setData(ClipboardData(text: _paylasimMetni(v)));
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Vecize panoya kopyalandı.')));
    }
  }

  void paylasSecenekleriGoster(Vecize v) => Share.share(_paylasimMetni(v));

  Future<void> _vecizeyeOdaklan(String metin, {String? eser}) async {
    _aramaCtrl.clear();
    setState(() {
      _seciliEser = eser ?? 'Tümü';
      _aramaMetni = '';
      var idx = _filtreliVecizeler.indexWhere((v) => v.metin == metin);
      if (idx == -1) {
        _seciliEser = 'Tümü';
        idx = _filtreliVecizeler.indexWhere((v) => v.metin == metin);
      }
      _aktifIndex = idx != -1 ? idx : 0;
    });
    await _ayarlariKaydet();
  }

  Future<void> _numarayaGitPenceresi(int toplam) async {
    if (toplam <= 1) return;
    final ctrl = TextEditingController(text: '${(_aktifIndex % toplam) + 1}');
    final secim = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Vecizeye Git'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'Numara (1 - $toplam)',
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => Navigator.pop(ctx, int.tryParse(ctrl.text)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text)),
              child: const Text('Git')),
        ],
      ),
    );
    ctrl.dispose();
    if (secim != null && secim >= 1 && secim <= toplam && mounted) {
      setState(() => _aktifIndex = secim - 1);
      await _ayarlariKaydet();
    }
  }

  // ---- VECİZE EKLE / DÜZENLE / TAŞI / SİL ----

  Future<void> _vecizeFormPenceresi({Vecize? mevcut, String? varsayilanKitap}) async {
    final duzenleme = mevcut != null;
    final kitaplar = <String>{
      if (mevcut != null) mevcut.eser,
      ..._secilebilirKitaplar,
    }.toList();
    String seciliKitap = mevcut != null
        ? mevcut.eser
        : (varsayilanKitap != null && kitaplar.contains(varsayilanKitap)
            ? varsayilanKitap
            : (kitaplar.contains(_seciliEser) ? _seciliEser : kitaplar.first));
    final metinCtrl =
        TextEditingController(text: mevcut != null ? _tirnakTemizle(mevcut.metin) : '');
    final kaynakCtrl = TextEditingController(
        text: mevcut != null ? _bolumAyikla(mevcut.eser, mevcut.kaynak) : '');
    final arapcaCtrl = TextEditingController(text: mevcut?.arapca ?? '');
    bool favoriOlsun = mevcut != null && _favoriler.contains(mevcut.metin);
    bool kaydediliyor = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(duzenleme ? 'Vecizeyi Düzenle' : 'Yeni Vecize Ekle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: kitaplar.contains(seciliKitap) ? seciliKitap : kitaplar.first,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kitap',
                    border: OutlineInputBorder(),
                  ),
                  items: kitaplar
                      .map((k) => DropdownMenuItem(
                          value: k, child: Text(k, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setD(() => seciliKitap = val);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: metinCtrl,
                  maxLines: 4,
                  autofocus: !duzenleme,
                  decoration: const InputDecoration(
                    labelText: 'Vecize Metni *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: kaynakCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Bölüm / Sayfa (Örn: 1. Söz, s. 12)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: arapcaCtrl,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(
                    labelText: 'Arapça Metin (İsteğe bağlı)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (!duzenleme) ...[
                  const SizedBox(height: 4),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Favorilere de ekle'),
                    value: favoriOlsun,
                    onChanged: (v) => setD(() => favoriOlsun = v ?? false),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: kaydediliyor ? null : () => Navigator.pop(ctx),
                child: const Text('İptal')),
            FilledButton(
              onPressed: kaydediliyor
                  ? null
                  : () async {
                      final m = _tirnakTemizle(metinCtrl.text);
                      if (m.isEmpty) return;

                      if (!duzenleme) {
                        final ayniVar = _tumVecizeler.any(
                          (v) => _trNormalize(_tirnakTemizle(v.metin)) == _trNormalize(m),
                        );
                        if (ayniVar && ctx.mounted) {
                          final devam = await showDialog<bool>(
                            context: ctx,
                            builder: (dCtx) => AlertDialog(
                              title: const Text('Benzer Vecize Var'),
                              content: const Text(
                                  'Bu metin zaten kayıtlı görünüyor. Yine de kaydedilsin mi?'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(dCtx, false),
                                    child: const Text('Vazgeç')),
                                FilledButton(
                                    onPressed: () => Navigator.pop(dCtx, true),
                                    child: const Text('Kaydet')),
                              ],
                            ),
                          );
                          if (devam != true) return;
                        }
                      }

                      if (ctx.mounted) setD(() => kaydediliyor = true);
                      final yeni = Vecize(
                        metin: m,
                        eser: seciliKitap,
                        kaynak: _kaynakBirlestir(seciliKitap, kaynakCtrl.text),
                        arapca: arapcaCtrl.text.trim(),
                      );
                      final ozeller = await ozelVecizeleriGetir();
                      if (duzenleme) {
                        final idx = ozeller.indexWhere(
                            (v) => v.metin == mevcut.metin && v.eser == mevcut.eser);
                        if (idx != -1) {
                          ozeller[idx] = yeni;
                        } else {
                          ozeller.insert(0, yeni);
                          _gizliMetinler.add(mevcut.metin);
                        }
                        if (_favoriler.remove(mevcut.metin)) _favoriler.add(yeni.metin);
                      } else {
                        ozeller.removeWhere(
                            (v) => _trNormalize(_tirnakTemizle(v.metin)) == _trNormalize(m));
                        ozeller.insert(0, yeni);
                        _silinenVarsayilanlar.remove(m);
                        if (favoriOlsun) _favoriler.add(m);
                      }

                      await _ozelListeyiKaydet(ozeller);
                      _gizliKitaplar.remove(seciliKitap);
                      await _kitapMetaKaydet();
                      await _ayarlariKaydet();
                      await _ayarlariYukle();
                      await _vecizeyeOdaklan(yeni.metin,
                          eser: _seciliEser == 'Tümü' ? 'Tümü' : seciliKitap);
                      if (ctx.mounted) Navigator.pop(ctx);
                      await _izinVePlanla();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(duzenleme
                              ? 'Vecize güncellendi.'
                              : 'Vecize "$seciliKitap" içine eklendi.'),
                        ));
                      }
                    },
              child: Text(duzenleme ? 'Güncelle' : 'Kaydet'),
            ),
          ],
        ),
      ),
    );
    metinCtrl.dispose();
    kaynakCtrl.dispose();
    arapcaCtrl.dispose();
  }

  Future<void> _vecizeTasiPenceresi(Vecize v) async {
    final hedefler = _secilebilirKitaplar.where((k) => k != v.eser).toList();
    if (hedefler.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Taşımak için önce başka bir kitap ekleyin.')));
      return;
    }
    String hedef = hedefler.first;
    bool bolumKoru = true;

    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Vecizeyi Başka Kitaba Taşı'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Şu anki kitap: ${v.eser}',
                  style: TextStyle(fontSize: 13, color: _tema.altMetin)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: hedef,
                isExpanded: true,
                decoration: const InputDecoration(
                    labelText: 'Hedef Kitap', border: OutlineInputBorder()),
                items: hedefler
                    .map((k) => DropdownMenuItem(
                        value: k, child: Text(k, overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setD(() => hedef = val);
                },
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Bölüm/sayfa bilgisini koru'),
                value: bolumKoru,
                onChanged: (val) => setD(() => bolumKoru = val ?? true),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
            FilledButton.icon(
              icon: const Icon(Icons.drive_file_move_outlined, size: 18),
              onPressed: () => Navigator.pop(ctx, true),
              label: const Text('Taşı'),
            ),
          ],
        ),
      ),
    );
    if (onay != true) return;

    final ozeller = await ozelVecizeleriGetir();
    final idx = ozeller.indexWhere((x) => x.metin == v.metin && x.eser == v.eser);
    final eskiGizliMi = _gizliMetinler.contains(v.metin);
    final bolum = bolumKoru ? _bolumAyikla(v.eser, v.kaynak) : '';
    final tasinan = Vecize(
      metin: v.metin,
      eser: hedef,
      kaynak: _kaynakBirlestir(hedef, bolum),
      arapca: v.arapca,
    );
    if (idx != -1) {
      ozeller[idx] = tasinan;
    } else {
      ozeller.insert(0, tasinan);
      _gizliMetinler.add(v.metin);
    }
    await _ozelListeyiKaydet(ozeller);
    _gizliKitaplar.remove(hedef);
    await _kitapMetaKaydet();
    await _ayarlariYukle();
    await _izinVePlanla();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Vecize "$hedef" içine taşındı.'),
      action: SnackBarAction(
        label: 'Geri Al',
        onPressed: () async {
          final geri = await ozelVecizeleriGetir();
          if (idx != -1) {
            final i = geri.indexWhere((x) => x.metin == tasinan.metin && x.eser == tasinan.eser);
            if (i != -1) geri[i] = v;
          } else {
            geri.removeWhere((x) => x.metin == tasinan.metin && x.eser == tasinan.eser);
            if (!eskiGizliMi) _gizliMetinler.remove(v.metin);
          }
          await _ozelListeyiKaydet(geri);
          await _kitapMetaKaydet();
          await _ayarlariYukle();
          await _izinVePlanla();
        },
      ),
    ));
  }

  Future<void> _vecizeSilPenceresi(Vecize silinecek) async {
    final kisa = _tirnakTemizle(silinecek.metin);
    final ozet = kisa.length > 90 ? '${kisa.substring(0, 90)}...' : kisa;
    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Vecizeyi Sil'),
        content: Text('“$ozet”\n\nBu vecize arşivden ve bildirimlerden kaldırılacak.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (onay != true) return;

    final ozeller = await ozelVecizeleriGetir();
    final idx = ozeller.indexWhere((v) => v.metin == silinecek.metin && v.eser == silinecek.eser);
    final favorideMiydi = _favoriler.contains(silinecek.metin);
    if (idx != -1) {
      ozeller.removeAt(idx);
      await _ozelListeyiKaydet(ozeller);
    } else {
      _silinenVarsayilanlar.add(silinecek.metin);
      _gizliMetinler.add(silinecek.metin);
    }
    _favoriler.remove(silinecek.metin);
    await _kitapMetaKaydet();
    await _ayarlariKaydet();
    await _ayarlariYukle();
    await _izinVePlanla();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Vecize silindi.'),
      action: SnackBarAction(
        label: 'Geri Al',
        onPressed: () async {
          if (idx != -1) {
            final g = await ozelVecizeleriGetir();
            g.insert(idx.clamp(0, g.length), silinecek);
            await _ozelListeyiKaydet(g);
          } else {
            _silinenVarsayilanlar.remove(silinecek.metin);
            _gizliMetinler.remove(silinecek.metin);
          }
          if (favorideMiydi) _favoriler.add(silinecek.metin);
          await _kitapMetaKaydet();
          await _ayarlariKaydet();
          await _ayarlariYukle();
          await _izinVePlanla();
        },
      ),
    ));
  }

  // ---- KİTAP YÖNETİMİ ----

  Future<void> _kitapYonetimiPenceresi() async {
    String kitapAra = '';
    bool bildirimDegisti = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) {
          final sayilar = _kitapSayilari;
          final tumKitaplar = _siraliTumKitaplar(
            birlesik: _tumVecizeler,
            ekstra: _ekstraKitaplar,
            sira: _kitapSirasi,
            gizlileriDahilEt: true,
          );
          final gosterilen = kitapAra.trim().isEmpty
              ? tumKitaplar
              : tumKitaplar
                  .where((k) => _trNormalize(k).contains(_trNormalize(kitapAra)))
                  .toList();

          Future<void> yenile({bool bildirim = true}) async {
            if (bildirim) bildirimDegisti = true;
            await _kitapMetaKaydet();
            await _ayarlariKaydet();
            await _ayarlariYukle();
            if (ctx.mounted) setM(() {});
          }

          Future<String?> isimSor(String baslik, String ilk) async {
            final c = TextEditingController(text: ilk);
            final r = await showDialog<String>(
              context: ctx,
              builder: (dCtx) => AlertDialog(
                title: Text(baslik),
                content: TextField(
                  controller: c,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Kitap Adı',
                    hintText: 'Örn: Mesnevî Notlarım',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => Navigator.pop(dCtx, c.text.trim()),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('İptal')),
                  FilledButton(
                      onPressed: () => Navigator.pop(dCtx, c.text.trim()),
                      child: const Text('Kaydet')),
                ],
              ),
            );
            c.dispose();
            return r;
          }

          Future<void> kitapEkle() async {
            final ad = await isimSor('Yeni Kitap Ekle', '');
            if (ad == null || ad.isEmpty) return;
            if (tumKitaplar.any((k) => _trNormalize(k) == _trNormalize(ad))) {
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Bu isimde bir kitap zaten var.')));
              }
              return;
            }
            _ekstraKitaplar.add(ad);
            _gizliKitaplar.remove(ad);
            _kitapSirasi = [...tumKitaplar, ad];
            await yenile(bildirim: false);
          }

          Future<void> kitapAdDegistir(String eski) async {
            final yeni = await isimSor('Kitap Adını Değiştir', eski);
            if (yeni == null || yeni.isEmpty || yeni == eski) return;
            await _tumKitabiTasiVeIsle(eski, yeni, kaynagiKaldir: true);
            await yenile();
          }

          Future<void> kitapTasi(String kaynak) async {
            final adet = sayilar[kaynak] ?? 0;
            final hedefler = tumKitaplar.where((k) => k != kaynak).toList();
            if (adet == 0 || hedefler.isEmpty) return;
            String hedef = hedefler.first;
            bool kaynagiKaldir = false;
            final onay = await showDialog<bool>(
              context: ctx,
              builder: (dCtx) => StatefulBuilder(
                builder: (dCtx, setD) => AlertDialog(
                  title: Text('"$kaynak" İçini Taşı'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$adet vecize hedef kitaba taşınacak.'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: hedef,
                        isExpanded: true,
                        decoration: const InputDecoration(
                            labelText: 'Hedef Kitap', border: OutlineInputBorder()),
                        items: hedefler
                            .map((k) => DropdownMenuItem(
                                value: k, child: Text(k, overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setD(() => hedef = v);
                        },
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Boşalan eski kitabı çubuktan kaldır'),
                        value: kaynagiKaldir,
                        onChanged: (v) => setD(() => kaynagiKaldir = v ?? false),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dCtx, false), child: const Text('Vazgeç')),
                    FilledButton(
                        onPressed: () => Navigator.pop(dCtx, true), child: const Text('Taşı')),
                  ],
                ),
              ),
            );
            if (onay != true) return;
            await _tumKitabiTasiVeIsle(kaynak, hedef, kaynagiKaldir: kaynagiKaldir);
            await yenile();
          }

          Future<void> kitapSil(String ad) async {
            final adet = sayilar[ad] ?? 0;
            final digerler = tumKitaplar.where((k) => k != ad).toList();
            if (adet == 0) {
              _ekstraKitaplar.remove(ad);
              _gizliKitaplar.add(ad);
              _bildirimSeciliEserler.remove(ad);
              if (_bildirimSeciliEserler.isEmpty) _bildirimTumKitaplar = true;
              if (_seciliEser == ad) {
                _seciliEser = 'Tümü';
                _aktifIndex = 0;
              }
              await yenile();
              return;
            }
            String hedef = digerler.isNotEmpty ? digerler.first : 'Diğer';
            final karar = await showDialog<String>(
              context: ctx,
              builder: (dCtx) => StatefulBuilder(
                builder: (dCtx, setD) => AlertDialog(
                  title: Text('"$ad" Kitabını Sil'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bu kitapta $adet vecize var. Ne yapılsın?'),
                      if (digerler.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: hedef,
                          isExpanded: true,
                          decoration: const InputDecoration(
                              labelText: 'Vecizeleri buraya taşı:',
                              border: OutlineInputBorder()),
                          items: digerler
                              .map((k) => DropdownMenuItem(
                                  value: k, child: Text(k, overflow: TextOverflow.ellipsis)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setD(() => hedef = v);
                          },
                        ),
                      ],
                    ],
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dCtx), child: const Text('Vazgeç')),
                    if (digerler.isNotEmpty)
                      FilledButton(
                          onPressed: () => Navigator.pop(dCtx, 'tasi'),
                          child: const Text('Taşı ve Kaldır')),
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
                      onPressed: () => Navigator.pop(dCtx, 'sil'),
                      child: const Text('Hepsini Sil'),
                    ),
                  ],
                ),
              ),
            );
            if (karar == 'tasi') {
              await _tumKitabiTasiVeIsle(ad, hedef, kaynagiKaldir: true);
              await yenile();
            } else if (karar == 'sil') {
              final ozeller = await ozelVecizeleriGetir();
              final metinler = _tumVecizeler.where((v) => v.eser == ad).map((v) => v.metin).toSet();
              ozeller.removeWhere((v) => v.eser == ad);
              for (final v in varsayilanVecizeler) {
                if (v.eser == ad) {
                  _silinenVarsayilanlar.add(v.metin);
                  _gizliMetinler.add(v.metin);
                }
              }
              _favoriler.removeWhere((m) => metinler.contains(m));
              _ekstraKitaplar.remove(ad);
              _gizliKitaplar.add(ad);
              _bildirimSeciliEserler.remove(ad);
              if (_bildirimSeciliEserler.isEmpty) _bildirimTumKitaplar = true;
              if (_seciliEser == ad) {
                _seciliEser = 'Tümü';
                _aktifIndex = 0;
              }
              await _ozelListeyiKaydet(ozeller);
              await yenile();
            }
          }

          Future<void> sirayiDegistir(String ad, int delta) async {
            final idx = tumKitaplar.indexOf(ad);
            final yeniIdx = idx + delta;
            if (idx == -1 || yeniIdx < 0 || yeniIdx >= tumKitaplar.length) return;
            final l = List<String>.from(tumKitaplar);
            final g = l[idx];
            l[idx] = l[yeniIdx];
            l[yeniIdx] = g;
            _kitapSirasi = l;
            await yenile(bildirim: false);
          }

          Future<void> ciftTemizle() async {
            final ozeller = await ozelVecizeleriGetir();
            final gorulen = <String>{
              for (final v in varsayilanVecizeler)
                if (!_gizliMetinler.contains(v.metin) && !_silinenVarsayilanlar.contains(v.metin))
                  _trNormalize(_tirnakTemizle(v.metin)),
            };
            final yeni = <Vecize>[];
            int silinen = 0;
            for (final v in ozeller) {
              final k = _trNormalize(_tirnakTemizle(v.metin));
              if (gorulen.contains(k)) {
                silinen++;
              } else {
                gorulen.add(k);
                yeni.add(v);
              }
            }
            if (silinen > 0) {
              await _ozelListeyiKaydet(yeni);
              await yenile();
            }
            if (ctx.mounted) {
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                content: Text(silinen > 0
                    ? '$silinen tekrarlanan vecize temizlendi.'
                    : 'Tekrarlanan vecize bulunamadı.'),
              ));
            }
          }

          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.90),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 14, 4),
                    child: Row(
                      children: [
                        Icon(Icons.library_books_outlined, color: _vurgu),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Kitap Yönetimi',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text(
                                '${tumKitaplar.length} kitap • ${_tumVecizeler.length} vecize • ${_favoriler.length} favori',
                                style: TextStyle(fontSize: 11.5, color: _tema.altMetin),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: kitapEkle,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Ekle'),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Kitap ara...',
                        prefixIcon: const Icon(Icons.search, size: 18),
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (v) => setM(() => kitapAra = v),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.cleaning_services_outlined, size: 15),
                          label: const Text('Çift Kayıt Temizle'),
                          onPressed: ciftTemizle,
                        ),
                        if (_silinenVarsayilanlar.isNotEmpty)
                          ActionChip(
                            avatar: const Icon(Icons.restore_from_trash_outlined, size: 15),
                            label: Text('Silinenleri Geri Al (${_silinenVarsayilanlar.length})'),
                            onPressed: () async {
                              for (final m in _silinenVarsayilanlar) {
                                _gizliMetinler.remove(m);
                              }
                              _silinenVarsayilanlar.clear();
                              _gizliKitaplar.clear();
                              await yenile();
                            },
                          ),
                        if (_gizliKitaplar.isNotEmpty)
                          ActionChip(
                            avatar: const Icon(Icons.visibility_outlined, size: 15),
                            label: Text('Gizlileri Göster (${_gizliKitaplar.length})'),
                            onPressed: () async {
                              _gizliKitaplar.clear();
                              await yenile(bildirim: false);
                            },
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 10),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      itemCount: gosterilen.length,
                      itemBuilder: (ctx, i) {
                        final kitap = gosterilen[i];
                        final adet = sayilar[kitap] ?? 0;
                        final gizli = _gizliKitaplar.contains(kitap);
                        final bildirimde =
                            !_bildirimTumKitaplar && _bildirimSeciliEserler.contains(kitap);
                        final gercekIdx = tumKitaplar.indexOf(kitap);
                        return Card(
                          color: _tema.kartArkaPlan,
                          margin: const EdgeInsets.only(bottom: 7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                            side: BorderSide(color: _tema.cerceve),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.only(left: 14, right: 4),
                            title: Text(kitap,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: gizli ? _tema.altMetin : _tema.metin)),
                            subtitle: Text(
                              '$adet vecize${gizli ? ' • Gizli' : ''}${bildirimde ? ' • Bildirimde' : ''}',
                              style: TextStyle(fontSize: 12, color: _tema.altMetin),
                            ),
                            onTap: () {
                              setState(() {
                                _seciliEser = kitap;
                                _aktifIndex = 0;
                                _sekmeIndex = 0;
                              });
                              Navigator.pop(ctx);
                            },
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (kitapAra.isEmpty) ...[
                                  IconButton(
                                    tooltip: 'Yukarı',
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.arrow_upward, size: 17),
                                    onPressed:
                                        gercekIdx <= 0 ? null : () => sirayiDegistir(kitap, -1),
                                  ),
                                  IconButton(
                                    tooltip: 'Aşağı',
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.arrow_downward, size: 17),
                                    onPressed: gercekIdx >= tumKitaplar.length - 1
                                        ? null
                                        : () => sirayiDegistir(kitap, 1),
                                  ),
                                ],
                                PopupMenuButton<String>(
                                  onSelected: (secim) async {
                                    if (secim == 'ekle') {
                                      Navigator.pop(ctx);
                                      await _vecizeFormPenceresi(varsayilanKitap: kitap);
                                    } else if (secim == 'ad') {
                                      await kitapAdDegistir(kitap);
                                    } else if (secim == 'tasi') {
                                      await kitapTasi(kitap);
                                    } else if (secim == 'bildirim') {
                                      _bildirimTumKitaplar = false;
                                      _bildirimSeciliEserler = {kitap};
                                      await yenile();
                                      if (ctx.mounted) {
                                        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                                            content: Text('Bildirimler "$kitap" olarak ayarlandı.')));
                                      }
                                    } else if (secim == 'gizle') {
                                      if (gizli) {
                                        _gizliKitaplar.remove(kitap);
                                      } else {
                                        _gizliKitaplar.add(kitap);
                                      }
                                      await yenile(bildirim: false);
                                    } else if (secim == 'sil') {
                                      await kitapSil(kitap);
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                        value: 'ekle', child: Text('Bu Kitaba Vecize Ekle')),
                                    const PopupMenuItem(
                                        value: 'bildirim', child: Text('Sadece Bundan Bildirim Al')),
                                    const PopupMenuItem(
                                        value: 'ad', child: Text('Adını Değiştir')),
                                    if (adet > 0)
                                      const PopupMenuItem(
                                          value: 'tasi',
                                          child: Text('İçindekileri Başka Kitaba Taşı')),
                                    if (adet == 0)
                                      PopupMenuItem(
                                          value: 'gizle',
                                          child: Text(gizli ? 'Çubukta Göster' : 'Çubukta Gizle')),
                                    const PopupMenuItem(
                                        value: 'sil',
                                        child: Text('Kitabı Sil',
                                            style: TextStyle(color: Colors.red))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (bildirimDegisti) await _izinVePlanla();
  }

  Future<void> _tumKitabiTasiVeIsle(String kaynak, String hedef,
      {required bool kaynagiKaldir}) async {
    final ozeller = await ozelVecizeleriGetir();
    final hedeftekiler = <String>{
      for (final v in ozeller)
        if (v.eser == hedef) _trNormalize(_tirnakTemizle(v.metin)),
      for (final v in varsayilanVecizeler)
        if (v.eser == hedef &&
            !_gizliMetinler.contains(v.metin) &&
            !_silinenVarsayilanlar.contains(v.metin))
          _trNormalize(_tirnakTemizle(v.metin)),
    };
    final yeniOzeller = <Vecize>[];
    for (final v in ozeller) {
      if (v.eser == kaynak) {
        final norm = _trNormalize(_tirnakTemizle(v.metin));
        if (!hedeftekiler.contains(norm)) {
          hedeftekiler.add(norm);
          yeniOzeller.add(Vecize(
            metin: v.metin,
            eser: hedef,
            kaynak: _kaynakBirlestir(hedef, _bolumAyikla(kaynak, v.kaynak)),
            arapca: v.arapca,
          ));
        }
      } else {
        yeniOzeller.add(v);
      }
    }
    ozeller
      ..clear()
      ..addAll(yeniOzeller);
    for (final v in varsayilanVecizeler) {
      if (v.eser == kaynak &&
          !_gizliMetinler.contains(v.metin) &&
          !_silinenVarsayilanlar.contains(v.metin)) {
        final norm = _trNormalize(_tirnakTemizle(v.metin));
        if (!hedeftekiler.contains(norm)) {
          hedeftekiler.add(norm);
          ozeller.insert(
            0,
            Vecize(
              metin: v.metin,
              eser: hedef,
              kaynak: _kaynakBirlestir(hedef, _bolumAyikla(kaynak, v.kaynak)),
              arapca: v.arapca,
            ),
          );
        }
        _gizliMetinler.add(v.metin);
      }
    }
    await _ozelListeyiKaydet(ozeller);
    _gizliKitaplar.remove(hedef);
    if (kaynagiKaldir) {
      _ekstraKitaplar.remove(kaynak);
      if (!_sabitKitaplar.contains(hedef) && !_ekstraKitaplar.contains(hedef)) {
        _ekstraKitaplar.add(hedef);
      }
      _gizliKitaplar.add(kaynak);
      final idx = _kitapSirasi.indexOf(kaynak);
      if (idx != -1) _kitapSirasi[idx] = hedef;
      _kitapSirasi = _kitapSirasi.toSet().toList();
      if (_bildirimSeciliEserler.remove(kaynak)) _bildirimSeciliEserler.add(hedef);
      if (_seciliEser == kaynak) {
        _seciliEser = hedef;
        _aktifIndex = 0;
      }
    }
  }

  // ---- BİLDİRİM SAATLERİ PENCERESİ (bildirim.dart'a dokunmadan) ----

  Future<void> _bildirimAyarlariPenceresi() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) {
          final havuzSayisi = _bildirimKaynakListesi().length;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Bildirim & Alarm Saatleri',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                      _bildirimTumKitaplar || _bildirimSeciliEserler.isEmpty
                          ? 'Kaynak: Tüm Kitaplar ($havuzSayisi vecize)'
                          : 'Kaynak: ${_bildirimSeciliEserler.length} Seçili Kitap ($havuzSayisi vecize)',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: _tema.altMetin),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.notifications_active_outlined, size: 18),
                            label: const Text('Anlık Test'),
                            onPressed: () {
                              final h = _bildirimKaynakListesi();
                              anlikTestBildirim(h, h.isEmpty ? 0 : _aktifIndex % h.length);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.timer_outlined, size: 18),
                            label: const Text('10 Sn Test'),
                            onPressed: () {
                              final h = _bildirimKaynakListesi();
                              zamanliTestBildirim(
                                  context, h, h.isEmpty ? 0 : _aktifIndex % h.length);
                            },
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ..._saatler.map((s) => Chip(
                              label: Text(s, style: const TextStyle(fontWeight: FontWeight.w600)),
                              onDeleted: () => setM(() => _saatler.remove(s)),
                            )),
                        ActionChip(
                          avatar: const Icon(Icons.add_alarm, size: 18),
                          label: const Text('Saat Ekle'),
                          onPressed: () async {
                            final secilen = await showTimePicker(
                                context: ctx,
                                initialTime: const TimeOfDay(hour: 9, minute: 0));
                            if (secilen != null) {
                              final yeni =
                                  '${secilen.hour.toString().padLeft(2, '0')}:${secilen.minute.toString().padLeft(2, '0')}';
                              if (!_saatler.contains(yeni)) {
                                setM(() {
                                  _saatler.add(yeni);
                                  _saatler.sort();
                                });
                              }
                            }
                          },
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Periyodik Hatırlatma'),
                      subtitle: Text('Her $_periyodikDk dakikada bir vecize'),
                      value: _periyodikAktif,
                      onChanged: (v) => setM(() => _periyodikAktif = v),
                    ),
                    if (_periyodikAktif)
                      DropdownButtonFormField<int>(
                        value: [30, 60, 90, 120, 180, 240].contains(_periyodikDk)
                            ? _periyodikDk
                            : 120,
                        decoration: const InputDecoration(
                            labelText: 'Periyot Süresi', border: OutlineInputBorder()),
                        items: const [
                          DropdownMenuItem(value: 30, child: Text('30 Dakikada Bir')),
                          DropdownMenuItem(value: 60, child: Text('1 Saatte Bir')),
                          DropdownMenuItem(value: 90, child: Text('1.5 Saatte Bir')),
                          DropdownMenuItem(value: 120, child: Text('2 Saatte Bir')),
                          DropdownMenuItem(value: 180, child: Text('3 Saatte Bir')),
                          DropdownMenuItem(value: 240, child: Text('4 Saatte Bir')),
                        ],
                        onChanged: (v) {
                          if (v != null) setM(() => _periyodikDk = v);
                        },
                      ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Saatleri Kaydet ve Bildirimleri Kur'),
                      onPressed: () async {
                        await _ayarlariKaydet();
                        await _izinVePlanla();
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(_sonrakiBildirimSaati != null
                                ? 'Kuruldu! İlk bildirim $_sonrakiBildirimSaati saatinde gelecek.'
                                : 'Bildirim ayarları güncellendi.'),
                          ));
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---- GENİŞ AYARLAR PANELİ ----

  Future<void> _ayarlarPenceresi() async {
    bool bildirimDegisti = false;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) {
          final sayilar = _kitapSayilari;
          final secilebilir = _secilebilirKitaplar;
          final bildirimAdet = _bildirimKaynakListesi().length;
          final seciliOzelBos = !_bildirimTumKitaplar &&
              _bildirimSeciliEserler.isNotEmpty &&
              !_tumVecizeler.any((v) => _bildirimSeciliEserler.contains(v.eser));

          void degistir(VoidCallback fn, {bool bildirim = false}) {
            if (bildirim) bildirimDegisti = true;
            fn();
            if (ctx.mounted) setM(() {});
            if (mounted) setState(() {});
            _temayiYay();
            _ayarlariKaydet();
          }

          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.90),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
                    child: Row(
                      children: [
                        Icon(Icons.tune_rounded, color: _vurgu),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text('Ayarlar & Görünüm',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                        TextButton(
                          onPressed: () => degistir(() {
                            _temaIndex = 0;
                            _vurguRenkIndex = 0;
                            _yaziRenkIndex = 0;
                            _arapcaRenkIndex = 0;
                            _yaziBoyutu = 19.0;
                            _arapcaBoyutFarki = 3.0;
                            _satirAraligi = 1.65;
                            _harfAraligi = 0.0;
                            _yaziTipi = 'KitapSerif';
                            _kalinYazi = false;
                            _italikYazi = false;
                            _hizalamaModu = 0;
                            _arapcaGoster = true;
                            _tirnakGoster = true;
                            _vakitSeridiGoster = true;
                          }),
                          child: const Text('Görünümü Sıfırla'),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: _tema.kartArkaPlan,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _tema.cerceve, width: 1.2),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _gorunenMetin('Güzel gören güzel düşünür; güzel düşünen hayatından lezzet alır.'),
                          textAlign: _vecizeHizalama,
                          style: TextStyle(
                            fontFamily: _yaziTipi,
                            fontSize: _yaziBoyutu.clamp(14.0, 24.0),
                            height: _satirAraligi,
                            letterSpacing: _harfAraligi,
                            fontWeight: _kalinYazi ? FontWeight.bold : FontWeight.normal,
                            fontStyle: _italikYazi ? FontStyle.italic : FontStyle.normal,
                            color: _vecizeRengi,
                          ),
                        ),
                        if (_kontrastDusukMu)
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text(
                              'Uyarı: Seçili yazı rengi arka plana çok yakın.',
                              style: TextStyle(fontSize: 11.5, color: Colors.orange),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Bildirim Gelecek Kitaplar',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            children: [
                              ChoiceChip(
                                showCheckmark: false,
                                label: const Text('Tüm Kitaplar'),
                                selected: _bildirimTumKitaplar,
                                onSelected: (_) =>
                                    degistir(() => _bildirimTumKitaplar = true, bildirim: true),
                              ),
                              ChoiceChip(
                                showCheckmark: false,
                                label: const Text('Sadece Seçtiklerim'),
                                selected: !_bildirimTumKitaplar,
                                onSelected: (_) => degistir(() {
                                  _bildirimTumKitaplar = false;
                                  if (_bildirimSeciliEserler.isEmpty && _seciliEser != 'Tümü') {
                                    _bildirimSeciliEserler.add(_seciliEser);
                                  }
                                }, bildirim: true),
                              ),
                            ],
                          ),
                          if (!_bildirimTumKitaplar) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: [
                                if (_seciliEser != 'Tümü')
                                  ActionChip(
                                    label: Text('Sadece "$_seciliEser"'),
                                    onPressed: () => degistir(
                                        () => _bildirimSeciliEserler = {_seciliEser},
                                        bildirim: true),
                                  ),
                                ActionChip(
                                  label: const Text('Hepsini Seç'),
                                  onPressed: () => degistir(
                                      () => _bildirimSeciliEserler = secilebilir.toSet(),
                                      bildirim: true),
                                ),
                                ActionChip(
                                  label: const Text('Temizle'),
                                  onPressed: () => degistir(
                                      () => _bildirimSeciliEserler.clear(), bildirim: true),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: secilebilir.map((k) {
                                final secili = _bildirimSeciliEserler.contains(k);
                                return FilterChip(
                                  label: Text('$k (${sayilar[k] ?? 0})'),
                                  selected: secili,
                                  onSelected: (val) => degistir(() {
                                    if (val) {
                                      _bildirimSeciliEserler.add(k);
                                    } else {
                                      _bildirimSeciliEserler.remove(k);
                                    }
                                  }, bildirim: true),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              seciliOzelBos
                                  ? 'Seçili kitapta vecize yok; geçici olarak tüm kitaplardan bildirim geliyor.'
                                  : (_bildirimSeciliEserler.isEmpty
                                      ? 'Kitap seçilmedi; şu an tüm kitaplardan geliyor ($bildirimAdet vecize).'
                                      : 'Bildirim havuzunda $bildirimAdet vecize aktif (kapatınca güncellenir).'),
                              style: TextStyle(fontSize: 12, color: _tema.altMetin),
                            ),
                          ] else
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('Tüm kitaplardan bildirim geliyor ($bildirimAdet vecize).',
                                  style: TextStyle(fontSize: 12, color: _tema.altMetin)),
                            ),
                          const Divider(height: 26),
                          const Text('Uygulama Teması (Gece / Sepya / Gündüz)',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: List.generate(_temalar.length, (i) {
                              final t = _temalar[i];
                              return ChoiceChip(
                                showCheckmark: false,
                                avatar: CircleAvatar(
                                  radius: 8,
                                  backgroundColor: t.arkaPlan,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(color: t.vurgu, shape: BoxShape.circle),
                                  ),
                                ),
                                label: Text(t.ad),
                                selected: _temaIndex == i,
                                onSelected: (_) => degistir(() => _temaIndex = i),
                              );
                            }),
                          ),
                          const SizedBox(height: 14),
                          const Text('Uygulama Vurgu Rengi',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: List.generate(_vurguRenkleri.length, (i) {
                              final r = _vurguRenkleri[i];
                              return ChoiceChip(
                                showCheckmark: false,
                                avatar: CircleAvatar(radius: 7, backgroundColor: r.renk ?? _tema.vurgu),
                                label: Text(r.ad),
                                selected: _vurguRenkIndex == i,
                                onSelected: (_) => degistir(() => _vurguRenkIndex = i),
                              );
                            }),
                          ),
                          const SizedBox(height: 14),
                          const Text('Vecize Yazı Rengi',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: List.generate(_yaziRenkleri.length, (i) {
                              final r = _yaziRenkleri[i];
                              return ChoiceChip(
                                showCheckmark: false,
                                avatar: CircleAvatar(
                                  radius: 7,
                                  backgroundColor: r.renk ?? _tema.metin,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: _tema.cerceve, width: 0.7),
                                    ),
                                  ),
                                ),
                                label: Text(r.ad),
                                selected: _yaziRenkIndex == i,
                                onSelected: (_) => degistir(() => _yaziRenkIndex = i),
                              );
                            }),
                          ),
                          const SizedBox(height: 14),
                          const Text('Arapça Metin Rengi',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: List.generate(_arapcaRenkleri.length, (i) {
                              final r = _arapcaRenkleri[i];
                              return ChoiceChip(
                                showCheckmark: false,
                                avatar: CircleAvatar(radius: 7, backgroundColor: r.renk ?? _vurgu),
                                label: Text(r.ad),
                                selected: _arapcaRenkIndex == i,
                                onSelected: (_) => degistir(() => _arapcaRenkIndex = i),
                              );
                            }),
                          ),
                          const Divider(height: 26),
                          const Text('Yazı Tipi (Font)',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _fontlar
                                .map((f) => ChoiceChip(
                                      showCheckmark: false,
                                      label: Text(f.ad, style: TextStyle(fontFamily: f.kod)),
                                      selected: _yaziTipi == f.kod,
                                      onSelected: (_) => degistir(() => _yaziTipi = f.kod),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              FilterChip(
                                  label: const Text('Kalın'),
                                  selected: _kalinYazi,
                                  onSelected: (v) => degistir(() => _kalinYazi = v)),
                              FilterChip(
                                  label: const Text('İtalik'),
                                  selected: _italikYazi,
                                  onSelected: (v) => degistir(() => _italikYazi = v)),
                              ChoiceChip(
                                  showCheckmark: false,
                                  label: const Text('Ortala'),
                                  selected: _hizalamaModu == 0,
                                  onSelected: (_) => degistir(() => _hizalamaModu = 0)),
                              ChoiceChip(
                                  showCheckmark: false,
                                  label: const Text('Sola'),
                                  selected: _hizalamaModu == 1,
                                  onSelected: (_) => degistir(() => _hizalamaModu = 1)),
                              ChoiceChip(
                                  showCheckmark: false,
                                  label: const Text('İki Yana'),
                                  selected: _hizalamaModu == 2,
                                  onSelected: (_) => degistir(() => _hizalamaModu = 2)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text('Yazı Boyutu: ${_yaziBoyutu.round()} pt',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          Slider(
                              min: 14,
                              max: 32,
                              divisions: 18,
                              value: _yaziBoyutu,
                              onChanged: (v) => degistir(() => _yaziBoyutu = v)),
                          Text('Arapça Boyut Farkı: ${_arapcaBoyutFarki >= 0 ? '+' : ''}${_arapcaBoyutFarki.round()} pt',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          Slider(
                              min: -2,
                              max: 10,
                              divisions: 12,
                              value: _arapcaBoyutFarki,
                              onChanged: (v) => degistir(() => _arapcaBoyutFarki = v)),
                          Text('Satır Aralığı: ${_satirAraligi.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          Slider(
                              min: 1.2,
                              max: 2.2,
                              divisions: 20,
                              value: _satirAraligi,
                              onChanged: (v) => degistir(() => _satirAraligi = v)),
                          Text('Harf Aralığı: ${_harfAraligi.toStringAsFixed(1)}',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          Slider(
                              min: 0.0,
                              max: 1.5,
                              divisions: 15,
                              value: _harfAraligi,
                              onChanged: (v) => degistir(() => _harfAraligi = v)),
                          const Divider(height: 22),
                          const Text('Okuma & Ekran',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Saat, Tarih ve Selamlama Şeridi'),
                              value: _vakitSeridiGoster,
                              onChanged: (v) => degistir(() => _vakitSeridiGoster = v)),
                          SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Arapça Metinleri Göster'),
                              value: _arapcaGoster,
                              onChanged: (v) => degistir(() => _arapcaGoster = v)),
                          SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Vecize Başına/Sonuna Tırnak (“...”)'),
                              value: _tirnakGoster,
                              onChanged: (v) => degistir(() => _tirnakGoster = v)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            value: _siralamaModu,
                            decoration: const InputDecoration(
                                labelText: 'Vecize Sıralama Düzeni',
                                border: OutlineInputBorder()),
                            items: const [
                              DropdownMenuItem(value: 0, child: Text('Adil Kitap Karma')),
                              DropdownMenuItem(value: 1, child: Text('En Yeni Eklenenler Önce')),
                              DropdownMenuItem(value: 2, child: Text('Kitap Sırasına Göre')),
                            ],
                            onChanged: (val) async {
                              if (val == null) return;
                              _siralamaModu = val;
                              if (ctx.mounted) setM(() {});
                              if (mounted) setState(() {});
                              await _ayarlariKaydet();
                              await _ayarlariYukle();
                              if (ctx.mounted) setM(() {});
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            value: _acilisModu,
                            decoration: const InputDecoration(
                                labelText: 'Uygulama Açılışında',
                                border: OutlineInputBorder()),
                            items: const [
                              DropdownMenuItem(
                                  value: 0, child: Text('Kaldığım Vecizeden Devam Et')),
                              DropdownMenuItem(value: 1, child: Text('Rastgele Vecize Göster')),
                              DropdownMenuItem(value: 2, child: Text('Son Eklediğim Vecizeyi Aç')),
                            ],
                            onChanged: (val) {
                              if (val != null) degistir(() => _acilisModu = val);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (bildirimDegisti) await _izinVePlanla();
  }

  // ---- ANA EKRAN ----

  @override
  Widget build(BuildContext context) {
    final tema = _tema;
    final vurgu = _vurgu;

    return Scaffold(
      backgroundColor: tema.arkaPlan,
      appBar: AppBar(
        backgroundColor: tema.arkaPlan,
        foregroundColor: tema.metin,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 14,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'Nurdan Vecizeler',
            style: TextStyle(
              fontFamily: 'HatBaslik',
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: tema.metin,
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Kitap Yönetimi',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.library_books_outlined, color: vurgu),
            onPressed: _kitapYonetimiPenceresi,
          ),
          IconButton(
            tooltip: 'Bildirim Saatleri ve Test',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.alarm, color: vurgu),
            onPressed: _bildirimAyarlariPenceresi,
          ),
          IconButton(
            tooltip: 'Word Yükle & Tam Yedekleme',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.folder_special_outlined, color: vurgu),
            onPressed: () => yedekVeTopluYuklePenceresi(
              context: context,
              onVerilerGuncellendi: () async {
                await _ayarlariYukle();
                await _izinVePlanla();
              },
            ),
          ),
          IconButton(
            tooltip: 'Ayarlar & Görünüm',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.tune_rounded, color: vurgu),
            onPressed: _ayarlarPenceresi,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _sekmeIndex == 0 ? _vecizelerGovdesi() : _favorilerGovdesi(),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: tema.kartArkaPlan,
          indicatorColor: vurgu.withOpacity(tema.koyu ? 0.25 : 0.16),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final s = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: s ? FontWeight.bold : FontWeight.w500,
              color: s ? vurgu : tema.altMetin,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final s = states.contains(WidgetState.selected);
            return IconThemeData(color: s ? vurgu : tema.altMetin);
          }),
        ),
        child: NavigationBar(
          selectedIndex: _sekmeIndex,
          onDestinationSelected: (idx) => setState(() => _sekmeIndex = idx),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Külliyat',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: _favoriler.isNotEmpty,
                label: Text('${_favoriler.length}'),
                child: const Icon(Icons.bookmark_border),
              ),
              selectedIcon: Badge(
                isLabelVisible: _favoriler.isNotEmpty,
                label: Text('${_favoriler.length}'),
                child: const Icon(Icons.bookmark),
              ),
              label: 'Favorilerim',
            ),
          ],
        ),
      ),
    );
  }

  Widget _chipYap(String label, bool secili, VoidCallback onTap) {
    final tema = _tema;
    final vurgu = _vurgu;
    return ChoiceChip(
      label: Text(label),
      selected: secili,
      showCheckmark: false,
      backgroundColor: tema.kartArkaPlan,
      selectedColor: vurgu.withOpacity(tema.koyu ? 0.26 : 0.16),
      side: BorderSide(color: secili ? vurgu : tema.cerceve),
      labelStyle: TextStyle(
        color: secili ? vurgu : tema.metin,
        fontWeight: secili ? FontWeight.bold : FontWeight.normal,
        fontSize: 12.5,
      ),
      onSelected: (_) => onTap(),
    );
  }

  Widget _vecizelerGovdesi() {
    final tema = _tema;
    final vurgu = _vurgu;
    final liste = _filtreliVecizeler;
    final guvenliIndex = liste.isEmpty ? 0 : _aktifIndex % liste.length;
    final aktifVecize = liste.isNotEmpty ? liste[guvenliIndex] : null;
    final favoriMi = aktifVecize != null && _favoriler.contains(aktifVecize.metin);

    return Column(
      children: [
        alarmIzinUyarisi(_alarmIzniVar),
        if (_vakitSeridiGoster)
          VakitKarsilamaSeridi(
            siradakiBildirimSaati: _sonrakiBildirimSaati,
            vurguRengi: vurgu,
            koyuTema: tema.koyu,
          ),
        SizedBox(
          height: 44,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 4),
                child: ActionChip(
                  backgroundColor: tema.kartArkaPlan,
                  side: BorderSide(color: tema.cerceve),
                  avatar: Icon(Icons.list_alt_rounded, size: 17, color: vurgu),
                  label: Text('Kitaplar', style: TextStyle(fontSize: 12, color: tema.metin)),
                  onPressed: _kitapYonetimiPenceresi,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.only(left: 4, right: 14),
                  scrollDirection: Axis.horizontal,
                  itemCount: _eserListesi.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final eser = _eserListesi[i];
                    return _chipYap(eser, _seciliEser == eser, () {
                      setState(() {
                        _seciliEser = eser;
                        _aktifIndex = 0;
                      });
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _aramaCtrl,
                  cursorColor: vurgu,
                  style: TextStyle(color: tema.metin, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Külliyatta ara (${_tumVecizeler.length} vecize)...',
                    hintStyle: TextStyle(color: tema.altMetin, fontSize: 13),
                    prefixIcon: Icon(Icons.search, color: tema.altMetin, size: 20),
                    suffixIcon: _aramaMetni.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: tema.altMetin, size: 18),
                            onPressed: () {
                              _aramaCtrl.clear();
                              setState(() {
                                _aramaMetni = '';
                                _aktifIndex = 0;
                              });
                            },
                          )
                        : null,
                    isDense: true,
                    filled: true,
                    fillColor: tema.kartArkaPlan,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: tema.cerceve)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: tema.cerceve)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: vurgu, width: 1.5)),
                  ),
                  onChanged: (val) => setState(() {
                    _aramaMetni = val;
                    _aktifIndex = 0;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: vurgu,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _vecizeFormPenceresi(),
                  child: Tooltip(
                    message: 'Yeni Vecize Ekle',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Icon(Icons.add_rounded,
                          color: ThemeData.estimateBrightnessForColor(vurgu) == Brightness.dark
                              ? Colors.white
                              : Colors.black,
                          size: 22),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: aktifVecize == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.menu_book_outlined, size: 42, color: tema.altMetin),
                        const SizedBox(height: 10),
                        Text(
                          _aramaMetni.isNotEmpty
                              ? 'Aramaya uygun vecize bulunamadı.'
                              : '“$_seciliEser” kitabında henüz vecize yok.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: tema.altMetin, fontSize: 15),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => _vecizeFormPenceresi(
                              varsayilanKitap: _seciliEser == 'Tümü' ? null : _seciliEser),
                          icon: const Icon(Icons.add),
                          label: const Text('Vecize Ekle'),
                        ),
                      ],
                    ),
                  ),
                )
              : GestureDetector(
                  onHorizontalDragEnd: (d) {
                    final h = d.primaryVelocity ?? 0;
                    if (h < -200) {
                      setState(() => _aktifIndex = (guvenliIndex + 1) % liste.length);
                      _ayarlariKaydet();
                    } else if (h > 200) {
                      setState(() => _aktifIndex = (guvenliIndex - 1 + liste.length) % liste.length);
                      _ayarlariKaydet();
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(14, 4, 14, 10),
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                    decoration: BoxDecoration(
                      color: tema.kartArkaPlan,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: tema.cerceve, width: 1.4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(tema.koyu ? 0.25 : 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => setState(() {
                                  _seciliEser = aktifVecize.eser;
                                  _aktifIndex = 0;
                                }),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: vurgu.withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    aktifVecize.eser,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: vurgu, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => _numarayaGitPenceresi(liste.length),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                child: Text('${guvenliIndex + 1} / ${liste.length}',
                                    style: TextStyle(
                                        color: tema.altMetin,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_arapcaGoster && aktifVecize.arapca.isNotEmpty) ...[
                                    Text(
                                      aktifVecize.arapca,
                                      textAlign: TextAlign.center,
                                      textDirection: TextDirection.rtl,
                                      style: TextStyle(
                                        fontFamily: 'MushafFont',
                                        fontSize: (_yaziBoyutu + _arapcaBoyutFarki).clamp(14.0, 42.0),
                                        height: 1.85,
                                        color: _arapcaRengi,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                  ],
                                  Text(
                                    _gorunenMetin(aktifVecize.metin),
                                    textAlign: _vecizeHizalama,
                                    style: TextStyle(
                                      fontFamily: _yaziTipi,
                                      fontSize: _yaziBoyutu,
                                      height: _satirAraligi,
                                      letterSpacing: _harfAraligi,
                                      fontWeight: _kalinYazi ? FontWeight.bold : FontWeight.normal,
                                      fontStyle: _italikYazi ? FontStyle.italic : FontStyle.normal,
                                      color: _vecizeRengi,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '— ${_tamKaynakMetni(aktifVecize)} —',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'KitapSerif',
                            fontStyle: FontStyle.italic,
                            fontSize: 13.5,
                            color: tema.altMetin,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          runSpacing: 2,
                          children: [
                            _miniEylem(Icons.edit_outlined, 'Düzenle', tema.altMetin,
                                () => _vecizeFormPenceresi(mevcut: aktifVecize)),
                            _miniEylem(Icons.drive_file_move_outlined, 'Taşı', tema.altMetin,
                                () => _vecizeTasiPenceresi(aktifVecize)),
                            _miniEylem(Icons.copy_rounded, 'Kopyala', tema.altMetin,
                                () => _panoyaKopyala(aktifVecize)),
                            _miniEylem(Icons.delete_outline, 'Sil', Colors.red.shade400,
                                () => _vecizeSilPenceresi(aktifVecize)),
                          ],
                        ),
                        const Divider(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              tooltip: 'Önceki',
                              icon: Icon(Icons.arrow_back_ios_new_rounded, color: tema.metin),
                              onPressed: () {
                                setState(() =>
                                    _aktifIndex = (guvenliIndex - 1 + liste.length) % liste.length);
                                _ayarlariKaydet();
                              },
                            ),
                            IconButton(
                              tooltip: 'Rastgele',
                              icon: Icon(Icons.shuffle_rounded, color: vurgu),
                              onPressed: () {
                                if (liste.length > 1) {
                                  var y = Random().nextInt(liste.length);
                                  if (y == guvenliIndex) y = (y + 1) % liste.length;
                                  setState(() => _aktifIndex = y);
                                  _ayarlariKaydet();
                                }
                              },
                            ),
                            IconButton(
                              tooltip: favoriMi ? 'Favoriden Çıkar' : 'Favoriye Ekle',
                              icon: Icon(favoriMi ? Icons.bookmark : Icons.bookmark_border,
                                  color: favoriMi ? vurgu : tema.metin),
                              onPressed: () => _favoriDegistir(aktifVecize),
                            ),
                            IconButton(
                              tooltip: 'Paylaş',
                              icon: Icon(Icons.share_outlined, color: tema.metin),
                              onPressed: () => paylasSecenekleriGoster(aktifVecize),
                            ),
                            IconButton(
                              tooltip: 'Sonraki',
                              icon: Icon(Icons.arrow_forward_ios_rounded, color: tema.metin),
                              onPressed: () {
                                setState(() => _aktifIndex = (guvenliIndex + 1) % liste.length);
                                _ayarlariKaydet();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _miniEylem(IconData ikon, String yazi, Color renk, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 15, color: renk),
            const SizedBox(width: 4),
            Text(yazi, style: TextStyle(fontSize: 11.5, color: renk, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _favorilerGovdesi() {
    final tema = _tema;
    final vurgu = _vurgu;
    final tumFav = _favoriVecizeler;
    final favEserler = <String>{'Tümü', ...tumFav.map((e) => e.eser)}.toList();
    if (!favEserler.contains(_seciliFavoriEser)) _seciliFavoriEser = 'Tümü';
    final filtreli = tumFav
        .where((v) => _seciliFavoriEser == 'Tümü' || v.eser == _seciliFavoriEser)
        .toList();

    if (tumFav.isEmpty) {
      return Center(
        child: Text('Henüz favorilere eklenmiş bir vecize yok.',
            style: TextStyle(color: tema.altMetin, fontSize: 15)),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 46,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            scrollDirection: Axis.horizontal,
            itemCount: favEserler.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final e = favEserler[i];
              return _chipYap(e, _seciliFavoriEser == e, () => setState(() => _seciliFavoriEser = e));
            },
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: filtreli.length,
            itemBuilder: (_, i) {
              final v = filtreli[i];
              return Card(
                color: tema.kartArkaPlan,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: tema.cerceve),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_arapcaGoster && v.arapca.isNotEmpty) ...[
                        Text(v.arapca,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                                fontFamily: 'MushafFont',
                                fontSize: (_yaziBoyutu + _arapcaBoyutFarki - 2).clamp(14.0, 38.0),
                                color: _arapcaRengi)),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        _gorunenMetin(v.metin),
                        textAlign: _vecizeHizalama,
                        style: TextStyle(
                          fontFamily: _yaziTipi,
                          fontSize: (_yaziBoyutu - 1).clamp(13.0, 28.0),
                          height: _satirAraligi,
                          letterSpacing: _harfAraligi,
                          fontWeight: _kalinYazi ? FontWeight.bold : FontWeight.normal,
                          fontStyle: _italikYazi ? FontStyle.italic : FontStyle.normal,
                          color: _vecizeRengi,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(_tamKaynakMetni(v),
                          style: TextStyle(
                              fontSize: 12, color: tema.altMetin, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 2,
                        children: [
                          IconButton(
                              tooltip: 'Düzenle',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.edit_outlined, size: 19, color: vurgu),
                              onPressed: () => _vecizeFormPenceresi(mevcut: v)),
                          IconButton(
                              tooltip: 'Taşı',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.drive_file_move_outlined, size: 19, color: vurgu),
                              onPressed: () => _vecizeTasiPenceresi(v)),
                          IconButton(
                              tooltip: 'Kopyala',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.copy_rounded, size: 18, color: vurgu),
                              onPressed: () => _panoyaKopyala(v)),
                          IconButton(
                              tooltip: 'Paylaş',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.share_outlined, size: 19, color: vurgu),
                              onPressed: () => paylasSecenekleriGoster(v)),
                          IconButton(
                              tooltip: 'Favorilerden Çıkar',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.bookmark_remove_outlined,
                                  size: 19, color: tema.altMetin),
                              onPressed: () => _favoriDegistir(v)),
                          IconButton(
                              tooltip: 'Sil',
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.delete_outline,
                                  size: 19, color: Colors.red.shade400),
                              onPressed: () => _vecizeSilPenceresi(v)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
