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

