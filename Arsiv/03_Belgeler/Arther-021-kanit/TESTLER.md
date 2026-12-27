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
