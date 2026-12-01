# ARABUL — Derin Öğrenme Tabanlı Araç Marka/Model Tanıma Uygulaması

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Material 3](https://img.shields.io/badge/Material%20Design-3-757575?style=for-the-badge&logo=material-design&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-sqflite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![REST API](https://img.shields.io/badge/Backend-FastAPI%20%2B%20PyTorch-009688?style=for-the-badge&logo=fastapi&logoColor=white)

**ARABUL**, kullanıcıların telefon kamerasıyla fotoğraf çekerek veya galeriden görsel seçerek araçların marka ve modellerini saniyeler içinde tespit etmesini sağlayan, **Flutter** ile geliştirilmiş yapay zekâ destekli bir mobil uygulamadır.

Uygulama, arka planda uzak bir sunucuda çalışan **FastAPI + PyTorch (`ConvNeXt-Base`)** görüntü sınıflandırma servisi ile haberleşir; tahmin sonuçlarını cihaz üzerindeki **SQLite** veri tabanında kalıcı olarak saklar ve tanınan araç için **Sahibinden**, **Arabam.com** ve **YouTube** inceleme sayfalarına tek dokunuşla erişim sunar.

---

## İçindekiler

- [Öne Çıkan Özellikler](#öne-çıkan-özellikler)
- [Ekran Görüntüleri](#ekran-görüntüleri)
- [Sistem Mimarisi](#sistem-mimarisi)
- [Proje Klasör Yapısı](#proje-klasör-yapısı)
- [Kullanılan Teknolojiler ve Paketler](#kullanılan-teknolojiler-ve-paketler)
- [Kurulum ve Çalıştırma](#kurulum-ve-çalıştırma)
- [API Sözleşmesi (Backend Entegrasyonu)](#api-sözleşmesi-backend-entegrasyonu)
- [Gelecek Yol Haritası](#gelecek-yol-haritası)

---

## Öne Çıkan Özellikler

- **Hızlı Araç Tanıma (Keşfet):** Çentikli alt menünün tam ortasındaki kamera butonu (`FAB`) veya ana ekrandaki *Kamerayla Tara / Galeriden Seç* butonlarıyla tek dokunuşta araç analizi.
- **Odaklanmış Sonuç Ekranı (`ResultScreen`):**
  - Araç görseli üzerinde cam efektli yüzen geri ve beğen butonları.
  - En yüksek olasılıklı tahmin için **dairesel güven halkası** (`CircularProgressIndicator`).
  - İkinci ve üçüncü sıradaki alternatif tahminleri gösteren **Diğer Olasılıklar** kutusu.
- **Hızlı İlan ve İnceleme Kısayolları:** `url_launcher` entegrasyonu ile tanınan aracın **Sahibinden**, **Arabam.com** ve **YouTube Test Sürüşü** aramalarına doğrudan yönlendirme.
- **Kişisel Garajım (`LikedScreen`):** Beğenilen araçların 2 sütunlu fotoğraf galerisi (`GridView`) görünümünde sergilenmesi, karta dokununca hızlı link alt penceresi (`ModalBottomSheet`) ve onaylı kalıcı silme.
- **Çevrimdışı Kalıcı Depolama:** `sqflite` ile yerel SQLite veri tabanı yönetimi ve `path_provider` ile seçilen fotoğrafların geçici önbellekten uygulamanın kalıcı dizinine (`car_images/`) kopyalanması.
- **Modern Arayüz:** Material Design 3, **Plus Jakarta Sans** (`google_fonts`) tipografisi ve özel mavi-nane gradyan tasarım sistemi (`AppTheme`).

---

## Ekran Görüntüleri


| Keşfet (Ana Ekran) | Tahmin Sonuç Ekranı | Garajım (Galeri) |
| :---: | :---: | :---: |
| <img src="screenshots/kesfet.png" width="240" alt="Keşfet Ekranı" /> | <img src="screenshots/sonuc.png" width="240" alt="Sonuç Ekranı" /> | <img src="screenshots/garajim.png" width="240" alt="Garajım Ekranı" /> |

---

## Sistem Mimarisi

ARABUL, ağır yapay zekâ çıkarım yükünü uzak sunucuda tutarken kullanıcı verilerini cihaz içinde saklayan **hibrit bir mimari** kullanır:

```text
┌───────────────────────────┐       HTTP POST (Multipart)       ┌───────────────────────────────┐
│   Flutter Mobil İstemci   │ ────────────────────────────────► │  Uzak Sunucu (FastAPI + ASGI) │
│  • Kamera / Galeri        │                                   │  • PyTorch & timm             │
│  • Keşfet & Garajım       │ ◄──────────────────────────────── │  • ConvNeXt-Base (384x384)    │
│  • ResultScreen & UI      │          JSON (Top-3 Tahmin)      │  • Softmax Olasılık Hesabı    │
└─────────────┬─────────────┘                                   └───────────────────────────────┘
              │
              ├──────────────────────────────┐
              ▼                              ▼
┌───────────────────────────┐  ┌───────────────────────────────┐
│  Yerel Kalıcı Depolama    │  │  Harici Platformlar           │
│  • SQLite (car_records)   │  │  • Sahibinden.com             │
│  • car_images/ (Disk)     │  │  • Arabam.com                 │
└───────────────────────────┘  │  • YouTube Test Sürüşleri     │
                               └───────────────────────────────┘
```

---

## Proje Klasör Yapısı

Kod tabanı, sorumlulukların ayrılması (*Separation of Concerns*) ilkesine göre modüler katmanlara ayrılmıştır:

```text
lib/
├── main.dart                           # Uygulama giriş noktası ve AppTheme bağlantısı
├── theme/
│   └── app_theme.dart                  # AppColors renk paleti ve Material 3 tema ayarları
├── models/
│   └── car_record.dart                 # CarPrediction ve CarRecord veri modelleri (JSON / SQLite)
├── services/
│   ├── api_config.example.dart         # Örnek API yapılandırma şablonu
│   ├── car_api_service.dart            # FastAPI Multipart HTTP istemcisi
│   ├── database_service.dart           # Singleton SQLite CRUD ve kalıcı görsel servisi
│   └── url_launcher_service.dart       # Harici ilan ve video link üreticisi
├── widgets/
│   └── quick_links_widget.dart         # 3 sütunlu gradyan hızlı kısayol kartları
└── screens/
    ├── main_shell.dart                 # Çentikli BottomAppBar, ortalanmış Kamera FAB ve IndexedStack
    ├── home_screen.dart                # Keşfet ekranı (tarama kartı ve API yönlendirmesi)
    ├── result_screen.dart              # Dairesel güven halkalı tahmin sonuç ekranı
    └── liked_screen.dart               # Garajım 2 sütunlu galeri ve kalıcı silme ekranı
```

---

## Kullanılan Teknolojiler ve Paketler

| Paket / Teknoloji | Kullanım Amacı |
| :--- | :--- |
| **Flutter & Dart** | Çapraz platform mobil uygulama geliştirme |
| **`http`** | Uzak FastAPI sunucusuna `multipart/form-data` fotoğraf gönderimi |
| **`image_picker`** | Kamera ve galeri erişimi |
| **`sqflite` & `path`** | Cihaz içi ilişkisel SQLite veri tabanı (`car_records.db`) |
| **`path_provider`** | Seçilen araç görsellerinin kalıcı dizine kopyalanması |
| **`url_launcher`** | Sahibinden, Arabam.com ve YouTube harici bağlantıları |
| **`google_fonts`** | Uygulama genelinde `Plus Jakarta Sans` tipografisi |

---

## Kurulum ve Çalıştırma

### Ön Gereksinimler

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x veya üzeri)
- Android Studio / VS Code ve bir Android Emülatör veya fiziksel cihaz
- Çalışır durumda bir araç sınıflandırma REST API sunucusu

### Adım Adım Kurulum

1. **Depoyu klonlayın:**

   ```bash
   git clone https://github.com/BasarIron/Arabul-Flutter-Car-Recognition.git
   cd Arabul-Flutter-Car-Recognition
   ```

2. **Bağımlılıkları yükleyin:**

   ```bash
   flutter pub get
   ```

3. **API adresini yapılandırın:**
   `lib/services/api_config.example.dart` dosyasını kopyalayarak aynı klasörde `api_config.dart` dosyasını oluşturun ve kendi sunucu adresinizi yazın:

   ```dart
   // lib/services/api_config.dart
   class ApiConfig {
     static const String baseUrl = 'http://SUNUCU_IP_ADRESINIZ';
   }
   ```

   > **Not:** `lib/services/api_config.dart` dosyası güvenlik gereği `.gitignore` içindedir ve GitHub'a gönderilmez.

4. **Uygulamayı çalıştırın:**

   ```bash
   flutter run
   ```

5. **Release APK almak için:**

   ```bash
   flutter build apk --release
   ```

---

## API Sözleşmesi (Backend Entegrasyonu)

Uygulama, yapılandırılan `baseUrl` üzerinden aşağıdaki uç nokta ile haberleşir:

- **Endpoint:** `POST /predict?top_k=3`
- **İstek Formatı:** `multipart/form-data` (`file` alanı içinde araç görseli)
- **Beklenen JSON Yanıtı (`200 OK`):**

```json
{
  "basarili": true,
  "en_iyi_tahmin": {
    "sinif": "chery_tiggo_8_pro",
    "gorunen_ad": "Chery Tiggo 8 Pro",
    "guven": 0.9455
  },
  "tahminler": [
    { "sinif": "chery_tiggo_8_pro", "gorunen_ad": "Chery Tiggo 8 Pro", "guven": 0.9455 },
    { "sinif": "togg_t10x", "gorunen_ad": "Togg T10X", "guven": 0.0056 },
    { "sinif": "dacia_duster", "gorunen_ad": "Dacia Duster", "guven": 0.0040 }
  ]
}
```

---

## Gelecek Yol Haritası

- [ ] Karmaşık sahnelerde otomatik araç kırpma için iki aşamalı tespit hattı (YOLO + ConvNeXt)
- [ ] İnternet bağlantısı olmadan çalışabilen cihaz içi (ONNX / LiteRT) çevrimdışı mod
- [ ] Garajım kartları içinde kişisel araştırma notlarının arayüzden düzenlenmesi
- [ ] GPS tabanlı *"Nerede Gördüm?"* araç keşif haritası ve rozet sistemi

---

