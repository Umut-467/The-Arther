# The Arther · Yeşil Krallık V2 · Android denemesi

Temel sürüm 7c10228, Godot 4.7.2. Ana dal korunuyor. Bu sürümde erişilebilen 0.2.1 projesi üzerine çalışıldı. Yerel 0.2.2, kurulum raporu ve eski imza anahtarı bu derlemeye alınamadı. Ayrı paket eski kuruluma ve kayıtlarına dokunmaz. Kayıtlar iki uygulama arasında kendiliğinden taşınmaz. Geçici imza dağıtım anahtarı olarak kullanılmamalıdır.

## Ölçüm

1-3, x=1472, 4 düşman, 50 ısınma ve 180 örnek kare, Xvfb ve yazılımsal OpenGL, sabit simülasyon hızında gerçek geçen süre. İlk bench çalışmasında 49,05 kare/sn, ortalama 20,39 ms, p95 22,36 ms, fizik 1,54 ms, 289 çizim, 39,13 MiB Godot statik bellek ölçüldü. Ayrı katman deneyinde medyan 24,59 ms, p95 28,25 ms, p99 42,12 ms ve 33,3 ms üzeri 6 kare görüldü. Fiziği durdurunca 23,64 ms, oyuncu ve düşmanları da saklayınca 22,54 ms, dünya katmanını da kapatınca 11,93 ms, arayüzü de kapatınca 10,30 ms ölçüldü. En büyük maliyetlerden biri dünya çizimi. Bu deneyde katmanlar kademeli kapatılıyor. Oyun sırasında katmanlar açık. Koşucular arasında CPU yükü değişebilir.

Sabit manzara, komşular, eğitim resmi ve sık kullanılan karakter pozları önceden çiziliyor. Yakın üç kesim bellekte tutuluyor. Kayıt değişiklikleri kare sonunda birleştiriliyor ve işçi iş parçacığına kopyalanıyor. Sesler başta yükleniyor. Savaş sırasında değişen arayüz değerleri izleniyor. Performans göstergesi ayarlardan açılır. Bazı Android sürümlerinde Godot statik bellek değeri kullanılamayabilir.

## Oynanış

- Jack'in mevcut görseli korundu. Suya girişte 12 hasar, aynı x konumunda 345 ms çırpınma ve düşüşe bağlı 104–215 birim sıçrama var. Havada kıyıya yön verilebilir. Zıplama toleransı 100 ms, giriş tamponu 133 ms. Kısa basışla kısa sıçrama, merdiven önünde zıplayarak çıkma ve iki yönle birlikte zıplayarak platformdan inme eklendi.
- Düşman oranları V2_HEIGHT satırlarında. A ve B için yaklaşık %100, C için yaklaşık %142, son iri muhafız için yaklaşık %165 hedeflendi. Gövde, temas alanı ve görüş kontrolleri düzenlendi. Yüksek katlara sıra ile çıkış, geri çekilme, devriye ve sınırlı yuvarlanma var.
- Hareketlerde adım, ani duruş, havada geçiş, kalkış, çırpınma, tırmanma, fırlatma, kombolar ve güçlü saldırı için eklem pozları kullanılıyor. Mavi dolum çubuğu eklenmedi. Darbe ve kamera tepkisi ile ses tetikleme düzenlendi. Tüm kaynak karelerinin birebir aktarımı doğrulanmadı.
- Üç etaba 47, 52, 55 kesim ve son alan eklendi. Alt yollar, çatı ve taş basamaklar, mağara, su, diken, ateş, hareketli ve kırılabilen platformlar, renkli seramik, fıçı, sandık ve geçitler kullanıldı. Kesimler ortak parkur şablonlarından türetiliyor. Ödüller kayda işleniyor. Uzunluk hedefi ilk oynanışta 25–30 dakika. Oyuncu testi gerekiyor.
- Ahşap muhafızın piston, dişli ve göğüs çekirdeği düzenlendi. Canı 765. Arena iki taraftan yükselen 7 basamak, gövde engeli ve yüksek alanlara uyarılı saldırı içeriyor. V2_CHECK sonuçlarında iki yön ayrı sınanıyor.
- Mevcut ses bankasından zıplama, yumruk, tekme, güç, hasar, sevinç ve nesne efektleri için dönüşümlü seçim yapılıyor. Sesler aynı olayda art arda aynı örneği seçmiyor. Her ses için yeni özgün kayıt üretilmedi.
- Menü, kayıtlı ayarlar, yükseltme ikonları, kamera, dokunma alanları ve gösterge düzenlendi. Bob, Jack, tabelalar ve temel HUD korunuyor. Sonraki temaya geçilmedi.

## Referanslar ve sınırlar

Sohbetteki avlu, mağara, alevli geçiş, kapalı kale ve dikenli geçit görselleri ile sağlanan poz ve el çizimleri kullanıldı. Avludaki kahraman ile coplu muhafız yaklaşık aynı yükseklikte. Önceki dan_the_man_gorseller.pdf ve The_Arther_Codex.pdf arşivlerinin tamamı bu çalışma ortamında yeniden okunamadı. Ana projenin mevcut resim, hareket ve ses kaynakları kullanıldı.

Android cihaz kurulumu, fiziksel dokunmatik gecikme, GPU süresi, termal davranış, 15 dakika gerçek zamanlı telefon testi, seslerin kulakla denetlenmesi ve insan oynayışı süresi doğrulanmadı. Otomatik güzergâh denemesi gerçek fizik ve giriş kullanır, hızlandırılmış simülasyondur. Yalnızca won ile biten etaplar tamamlanmış sayılır. Çıktıdaki V2_JOURNEY örnekleri işlem belleğinin tamamını göstermez. Son ölçüm ve paket doğrulamasını derleme çıktısındaki raporun sonunda inceleyin.

## Oyun denemesi

İlk tam otomatik koşuda üç etap 473,98 / 529,37 / 607,58 saniye sürdü. Toplam 26 dakika 51 saniyede 78 muhafız ve boss yenildi. Simülasyonda 6 tehlikeye düşüş ve bir yenilgi kaydedildi. Boş kayıtla harita geçişinde bulunan erişim hatası için koruma ve başlangıç testi eklendi. Aşama kartlarındaki muhafız sayıları düzeltildi. Kısa şarj eşiği 250 ms, tam güç 1200 ms. İlk tam koşunun ayrı katman deneyinde 152,9 çizim, medyan 13,50 ms, p95 18,26 ms görüldü. Godot'un kısa testteki fizik zaman sayacı ilk yüklemeyi de içerebildiği için doğrudan kare süresiyle karşılaştırılmamalı.

Rapor arşivindeki jack, dodge ve pursuit görüntüleri oyun motorundan alınır. Takla pozu için kaçış komutu testten verilir. Takipte hedef çatıya yerleştirilir ve muhafız kendi yolunu bulur. Köşe kontrolünde normal hasar ve fizik açık, poz çekiminde ayrı korumalı test profili kullanılır. Hareketli PNG desteklenmediğinde arşivde kareler ayrı olabilir.

## Dosyalar

- ci/preview.mjs

- tests/profile_v2.gd
- .github/workflows/green-v2.yml
- ci/green-v2.sh
- ui/performance.gd
- data/profile.gd
- combat/controls.gd
- main.gd
- cinematics/green.gd
- levels/room.gd
- levels/village.gd
- levels/rotor.gd
- levels/scenery.gd
- levels/green.gd
- levels/life.gd
- actors/rig.gd
- tools/bake_v2.gd
- actors/target.gd
- data/rules.gd
- combat/hero.gd
- actors/jack_motion.gd
- audio/mixer.gd
- levels/course.gd
- levels/district.gd
- levels/market.gd
- actors/guardian.gd
- actors/village_guard.gd
- ui/interface.gd
- ui/paint.gd
- project.godot
- export_presets.cfg
- tests/suite.gd
- actors/oak.gd
- tests/v2.gd
- tests/journey.gd
- ci/export-v2.sh
- GELISTIRME_SONUCLARI.md
