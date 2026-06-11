# Nova Market POS

Flutter ile hazirlanan Android odakli market POS ve stok yonetimi uygulamasi.

## Ozellikler

- Turkce giris ekrani, kasa sifresi, oturum akisi
- Dark/light tema gecisi, Material 3, dokunmatik POS arayuzu
- Dashboard: gunluk/aylik satis, toplam urun, kritik stok, son satislar
- POS ekrani: barkod arama, urun arama, sepet, KDV, genel toplam
- Kiloluk urun satisi: gram/kg girisi ve anlik hesaplama
- Odeme ekrani: nakit, kredi karti, banka karti, karma odeme, para ustu
- Urun ekleme, kategori, adet/kilo tipi, min stok ve aktif/pasif alanlari
- Stok hareketleri: satis, manuel ekleme, manuel dusurme
- Satis gecmisi ve satis detaylari
- Rapor ekranlari ve export/print entegrasyon noktalari
- Android kamera izni ve barkod tarayici entegrasyon hazirligi
- SQLite tablo semasi: `lib/data/local/pos_database_schema.dart`

## Calistirma

```bash
flutter pub get
flutter run
```

## Dogrulama

```bash
flutter analyze
flutter test
```

## Sonraki Entegrasyonlar

- `sqflite` repository adaptoru ile kalici offline veritabani
- `mobile_scanner` ile kamera uzerinden barkod okutma
- `fl_chart` ile gercek satis grafiklerini baglama
- `pdf`, `printing` ve Excel paketi ile rapor/fiş ciktilari
