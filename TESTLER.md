# The Arther 0.2.1 • Yeşil Krallık

Godot 4.7.2. Kapsam aşama 1 ve 2. Üçüncü aşama açılmadı. Android uygulama kimliği com.umut.thearther, sürüm kodu 4. Android 7 ve üzeri arm64-v8a veya x86_64. Android çıkış şablonu geliştirme sertifikasıyla imzalandı.

## Oynanış ve tekrar testleri

| Deneme | Sonuç | Günlük |
|---|---|---|
| Mekanikler, kayıt, kontrol, mağaza | 104/104 | v21b.log |
| Kayıtları yeni süreçte açma | 3/3 | r21b.log |
| Etaplar, sinematik akışı, boss, 6 silahın menzili | 81/81 | k21b.log |
| Tuş girdileriyle bölüm geçişi | 1-1, 1-2 ve 1-3 kazanıldı | t21b.log |
| Ekranlı bölüm ve kare kontrolleri | 113/113 | vis21.log |
| Arayüz ve oda | 35/35 | shots21.log |
| Yön, poz, çözünürlük | 40/40 | poses21.log |
| Kat takibi, takla, dünya sınırı, sandık ve kayıt | 18/18 görüntüsüz, iki ekran oranında 18/18 | rfinal21.log, routevis.log, wide.log |
| Ses kaynakları, yazım süresi, sessiz bekleme | 37/37 | voices21.log |
| Girdi kaydı | 720 adım, altı düşman, 180 kayıt karesi | replay21.log |

Kontroller örtüşür. tests/kingdom.gd konum ve hasarı denetimli ayarlar. tests/traverse.gd normal kayıtla sinematikleri atlar ve tuş girdileriyle oynar. İlk denemede bölüm sonu düşmanına yenildi. Otomatik oyuncu artık saldırıyı zamanında kesip zıplıyor. Boss gücü korunuyor. tests/routes.gd muhafızın üst basamağı izleyemediği bir durumu yakaladı. Erken saldırı hazırlığından takibe geçiş düzeltildi ve senaryo tekrar geçti. Takla testinde hareket doğrudan tetiklendi. Rastgele kaçınma oranları istatistiksel olarak ölçülmedi. Ses testi programatik. Oynanış videosu sessiz ve oyun zamanına göre 15 kare/sn.

## Performans

Aynı makinede 1703269 ve d62b7a5 sürümleri, aynı tests/bench.gd, 1280×720, dört düşman, 50 ısınma ve 180 örnek kare, sabit 60 Hz simülasyon adımı. Xorg, Mesa llvmpipe, iki sanal CPU. Görüntüsüz dayanıklılık testi iki koşuda da arka planda çalıştı. Kare süreleri duvar saatinden ölçüldü. Godot Performance sayaçları ve --profiling seçeneği kullanıldı. Editörde uzak Profiler oturumu kurulmadı.

| Ölçü | 0.2.0 | 0.2.1 |
|---|---:|---:|
| Çizilen kare/sn | 3,88 | 6,15 |
| Ortalama ms/kare | 257,82 | 162,72 |
| 95. yüzdelik ms/kare | 334,30 | 214,54 |
| Godot fizik sayacı ortalama ms | 37,14 | 10,78 |
| Çizim çağrısı/kare | 1.173 | 289 |
| Godot statik bellek MiB | 37,69 | 39,12 |
| Nesneler | 1.894 | 1.955 |
| Süreç CPU süresi, açılış dahil sn | 89,74 | 65,21 |
| CPU kullanımı, bir çekirdek %100 | %153,94 | %157,93 |
| Donanım GPU süresi | Ölçülemedi | Ölçülemedi |

before21.log ve after21.log tek eşleştirilmiş koşudur. İşlemciye yazılımsal çizim dahildir. Fizik sayacı tüm karenin işlemci süresi değildir. Bu makinede 16,67 ms hedefi tutmadı. Gerçek Android darboğazı cihaz profili olmadan kesinleşmedi. Ana menü, normal oynanış ve uzun süreli yoğun çatışma için ayrı telefon FPS ölçümü yok.

Ara sürümde tests/layers.gd aynı sahneyi dondurup katmanları sırayla gizledi. Karakterler gizlenince 467 çağrı 59’a, 244 ms 173 ms’ye düştü. Dünya gizlenince 82 ms, HUD da gizlenince 69 ms, boş ekranda bile 21 ms ölçüldü. Saldırı hazırlıklarının çok sayıda şekille çizilmesi ve yazılımsal arka plan çizimi ölçülebilir yük oluşturdu. Poz atlası bu yüzden genişletildi. Kayıt yazma, doğrulama ve ses yüklemeleri ayrıca düzenlendi. Onların gecikme payı ayrı ölçülmedi.

## Dayanıklılık

Başlangıç kaydı 4e18ad8 üzerinde görüntüsüz test 900,001 saniyede 53.955 fizik adımıyla tamamlandı. Dört etkin düşman, hareket eden ve zıplayan hasar almayan kahraman. 60. saniyede 83.786.751 bayt, 600. saniyede 83.928.421 bayt, 900. saniyede 83.926.701 bayt statik bellek. Son beş dakikada sürekli büyüme gözlenmedi. Bu test son atlas, kayıt ve dekor güncellemelerinden önce başladı. Nihai APK üzerinde 15 dakikalık cihaz testi yapılmadı.

## Sınırlar
- Fiziksel Android kurulum, güncelleme, çoklu dokunma, hoparlör, ısınma ve GPU ölçümü yapılamadı. ADB ve editör dinleme soketleri ortamda kapalıydı. APK arşiv testi ve Android v2/v3 imza doğrulaması geçti. 0.2.0 sertifikasıyla eşleşti. Yerel sunucu dosyası ve ZIP aynı içerikle doğrulandı. Uzak telefon tarayıcısı denenmedi.
- V16 sahneleri canlandırıldı. Bazı hareketler basitleştirildi. Çocuğun annesine koşup sarılması tek birleşik figürle gösteriliyor. Her kareye birebir uyum, tüm cihaz oranları, tüm katlar ve tüm ekipman kombinasyonları doğrulanmadı. Varron ve Elena için ses örneği var, ilk yedi sahnede bu kişilere konuşma eklenmedi. Kullanıcının sağladığı seslerin ticari dağıtım hakları kontrol edilmedi.
- Önceki sürüm raporu aşağıdadır. Güncel test sonuçları için bu üst bölümü kullan.
# The Arther 0.2.0 • Android test sürümü

Godot 4.7.2. Android release şablonu, önceki geliştirme paketiyle aynı test sertifikası. com.umut.thearther, sürüm kodu 3. API 24+, arm64-v8a ve x86_64. APK arşivi ve v2/v3 imzaları doğrulandı. İndirme sayfasındaki iki dosya yerel ağ üzerinden okunarak karşılaştırıldı. APK SHA-256 değeri e62ded5613c8b9e702e3b08b8a56f743d29c04a57097500c9c2995cd5a67ab40.

| Son koşu | Sonuç | Günlük |
|---|---|---|
| Temel mekanik ve kayıt | 104/104 | v20b.log |
| Yeni süreçte kayıt | 3/3 | r20b.log |
| Yeşil Krallık kontrollü senaryo | 81/81 | k20b.log |
| Temanın ekranlı tekrarı | 108/108, 27 görüntü dahil | vis20.log |
| Ortak arayüz ve test odası | 35/35 | shots20.log |
| Yön, poz ve ekran boyutu | 40/40 | poses20.log |
| Girdiyle otomatik geçiş | 3/3 etap | t20b.log |

Sayılarda örtüşme vardır. Kaynak proje Linux üzerinde çalıştırıldı. Görüntülü koşular Xorg ve llvmpipe ile yapıldı. tests/kingdom.gd sahne, savaş ve kayıt sınamalarında konum ve hasarı doğrudan ayarlar. tests/traverse.gd temiz ana profil kullanır, diyalogları atlayıp klavye eylemleriyle oynar. Can, mühimmat, koordinat veya hasarı değiştirmez. Bu koşuda 12, 18 ve 21 normal düşman yenildi, son boss geçildi. Önceki bot denemesinde üst platformdan iniş kararı yanlıştı, düzeltildi.

Kaynakta önce alttaki 0.1.1 bölümünde verilen headless komutları kullan. Ardından ek koşuları çalıştır.

```sh
godot --headless --fixed-fps 60 --script tests/kingdom.gd
godot --headless --fixed-fps 60 --script tests/traverse.gd
mkdir -p /tmp/arther/green
KINGDOM_SHOTS=/tmp/arther/green godot --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 --script tests/kingdom.gd
```

Atışın kendi yol sınırları mantıksal piksel olarak yıldız 246, bıçak 212, tabanca 286, tüfek 410, roket 344, Track 384. Ekrandan çıkan atış silinir. Aşama 1 deneme alanındaki üç sabit hedef test için kaldı. Dalgalar hikâyede çalışır.

V16 sinematik 01–07 için 12 kare/sn çizelge ve replikler alındı. Sahne çizimleri ve oyunculuk sadeleştirilmiş, tüm kamera ve aksesuar ayrıntıları birebir uygulanmadı. Gönderilen durağan Dan görüntülerindeki pozlar Jack’in eklemlerine uyarlandı. Her karenin veya sürenin aynı olduğu doğrulanmadı. Kaynak ses arşivlerinden 32 efekt paketlendi. Hak ve dağıtım izni denetlenmedi.

Android cihazda kurulum, yükseltme, FPS, ısınma ve hoparlör denemesi yapılmadı. Dışa aktarmada ortam soket kısıtlaması ile ADB uyarısı görüldü. Paket imzalandı. Önceki optimizasyon ölçümü görüntüsüz ara sürüm içindir, bu APK’nın telefon performansını göstermez.

---

# The Arther 0.1.1 • Aşama 1

Son test edilen oyun kodu bf9281a. Yerel ortam Godot 4.7.2 stable, Linux x86_64, 60 Hz fizik. Görüntülü koşular yalıtılmış Xorg, Mesa llvmpipe, OpenGL uyumluluk modu ve Dummy ses sürücüsü kullandı.

| Koşu | Sonuç | Kanitlar.zip içinde günlük |
| --- | --- | --- |
| Kaynak proje | 104/104 | log/v10.log |
| Kaynağı yeni süreçte açma | 3/3 | log/r10.log |
| Dışa aktarılan Linux oyunu | 104/104 | log/lv10.log |
| Linux oyununu yeni süreçte açma | 3/3 | log/lr10.log |
| Sahneler ve etkileşimler | 35/35 | log/screens10.log |
| Hareketler, temas ve ekran | 40/40 | log/poses10.log |
| Android geliştirme APK’sı | v2 ve v3 imzası doğrulandı | log/apkcheck.log |

Sayılar koşu başınadır. Aynı testler iki pakette tekrarlanır. Görüntülü sayılara PNG yazma ve poz yakalama kontrolleri dahildir. Çizim beğenisi yazılımla ölçülmedi. Ekran dosyaları once, sonra ve hareket dizinlerindedir. İki yönlü karşılaştırma hareket/Jack.png dosyasındadır.

## Tekrar çalıştırma

Proje kökünde aşağıdaki sırayı kullan. İlk komut temiz ortamda kaynakların içe aktarılması içindir. Görüntülü koşular ekran sunucusu gerektirir.

```sh
godot --headless --import
godot --headless --fixed-fps 60 -- --verify
godot --headless --fixed-fps 60 -- --verify --reopen
mkdir -p /tmp/arther/sonra /tmp/arther/hareket
ARTHER_EVIDENCE=/tmp/arther/sonra godot --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 -- --capture
ARTHER_EVIDENCE=/tmp/arther/hareket godot --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 -- --capture --poses
```

Linux çıktısında ilk iki doğrulama komutunda godot yerine ./TheArther.x86_64 kullan. Test dosyaları user://qa/ ve user://qa/visual/ altında. Yeniden açma koşusunu aynı kullanıcıyla ve hemen ilgili doğrulama sonrasında çalıştır.

## İncelenen davranış

- Dört karakter, 80 yükseltme, 24 fırlatma, ağır hedef direnci, hasar ve zırh, özel hareketler, eşzamanlı üç dokunma girdisi, hareketli platform ve çukurdan dönüş.
- Kombo süresi toplam 1.200 ms. Jack tam şarj sınırı 1.199 ve 1.200 ms’de sınandı. Her iki yönde dört aktif temas penceresi görüntülendi.
- Gerçek oyun girdileriyle kutu, kapıya yaklaşma, iki vuruşlu kapı animasyonu, dükkâna geçiş, satın alma ve dönüş. Görüntülü koşuda iksire iki dokunma bakiyeyi 12.000’den 11.600’e indirdi. Yuva doldu ve çıkış dokunması oyuna döndü.
- Ayrı rotada çukur aşıldı, tüfek alındı, üç hedef temizlendi ve çıkışta kazanma ekranına geçildi. Bazı görsel sahnelerde başlangıç konumu ve zaman test koduyla ayarlanır. Sessiz tanıtım klibi de seçilmiş test durumlarını birleştirir.
- Kalıcı kayıt, yedek ve geçici dosya kurtarma, bayrak, kostüm, ana profil ayrımı ve çift ödeme kontrol edildi. Yeni süreçte 300 altın, 700 harcama ve 11/0/20/35/0 mühimmat okundu.

## Sınırlar

Android paketi arm64-v8a ve x86_64, minimum API 24, hedef API 36. Windows x64 dosyası dışa aktarıldı. Bu iki sistemde oyun başlatılmadı. Fiziksel çoklu dokunma, ekran çentiği, hoparlör, titreşim, gerçek cihaz performansı ve uzun süreli kullanım doğrulanmadı. Masaüstü boyut kontrolleri 1280×720, 1600×720 ve 1024×768 için yapıldı. Grafik sürücüsü V-Sync ayarını desteklemedi. Dışa aktarımda ortamın yerel soket kısıtlaması için ERR_CANT_CREATE görüldü. Üç dışa aktarım tamamlandı. Günlükler test sonuçlarından ayrı tutuldu.
