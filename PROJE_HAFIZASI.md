# The Arther • Proje hafızası

**Devam noktası 26.** Android sürümü 0.2.1, sürüm kodu 4, Godot 4.7.2 ve GDScript. Önceki tam yedek [604c075](https://github.com/Umut-467/The-Arther/commit/604c07577649f194584df61e74f3ca0b38ae1c74). Kaynak dalı `main`. Oyun ilk iki aşamada. **Kullanıcının açık onayı gelmeden 3. aşamaya ve Kanalizasyon üretimine geçme.**

## Nereden devam edilir?

1. Önce [PROGRESS.md](PROGRESS.md) son kayıtlarını, [TESTLER.md](TESTLER.md) başındaki güncel sonuçları ve [ROADMAP.md](ROADMAP.md) aşamalarını oku. Yol haritasındaki 0.2.0 etiketi eski. Son oynanabilir sürüm 0.2.1.
2. [V16](Arsiv/01_Uretim/The_Arther_V16.pdf) ana üretim talimatı, [Ek A](Arsiv/01_Uretim/The_Arther_Asama_1_Ek_A.pdf) görsel incelemedir. Son kullanıcı kararları eski süre ve tasarım tercihlerini günceller. [209 hareket](Arsiv/01_Uretim/Hareketler.csv) ve [38 sahnenin 214 zaman satırı](Arsiv/01_Uretim/Sinematikler.csv) bütün hikâyeyi kapsar. İlk temada 01–07 kullanılır.
3. Projeyi kökteki `project.godot` ile aç. [Oynama kılavuzu](OYNA.md) kontrolleri açıklar. Çalışan dosyaları yeniden üretme. Normal, test ve hile profillerini ayrı tut. Otomatik test kayıtları yalnızca `user://qa` altında olmalı.
4. Her çalışma sonunda değişiklikleri, koşulan testleri ve bir sonraki adımı ilerleme günlüğüne ekle. Kullanıcı gereksiz ajan ve eklenti istemiyor.

## Hikâye

ARTHER atmosferi, iklimi ve enerji dağılımını düzenler. Açılışta yüzü görünmeyen bir adam Elena’nın fotoğrafına bakar. Sistem enerji talebinin gezegenin dengesini tehdit ettiğini bildirir. Jack festival sabahı köyde uyanır. Satıcıyla indirim pazarlığı yaptığı sırada başlayan kriz meydanı karartır. Değirmen durur, muhafızlar bölgeyi kapatır. Jack köylüleri korur. Avluda eski koruyucu Wooden Guardian’ı durdurur. Değirmenci, enerji hatlarının eski su kanallarının altından geçtiğini anlatır. Jack kapağı açıp aşağı iner. Oynanabilir ilk tema burada biter.

**İleri sahneler için senaryo bilgisi.** Bilinmeyen adam Varron’dur. Elena’yı kaybettikten sonra onu geri getirmek için gezegenin enerjisini tek bir deneye yöneltir. Track gerçeği açıklar. Mena kardeşinin ölümünden sorumlu birliklerin peşindedir. Pilot Rossa ekibin istasyona ulaşmasına yardım eder. Ailesini kaybeden Jack, Varron’a başka aileleri tehlikeye atmanın kendi kaybını geri çevirmeyeceğini anlatır. Varron deneyi durdurup dağıtımı düzeltir ve yaptıklarının hesabını verir. Dört arkadaş yarım kalan festivale döner. Bu bölüm gelecekteki senaryoyu özetler. Sonraki temalar uygulanmış sayılmaz.

## Karakter ve karşılaşma kararları

| Karakter | Korunacak özellikler |
|---|---|
| Jack | Sarı saç, kırmızı bandana, beyaz sargılar, kırmızı kuşak, lacivert pantolon ve mevcut baş-gövde oranı. Yakın dövüş, yakalama, fırlatma ve enerji yumruğu. Başlangıç canı 100. |
| Track | Gözlük, mavi ceket ve enerji hücresi. Kişisel tüfek, sınırsız yedek ve sınırlı şarjör. Başlangıç canı 85. Senaryoda Kanalizasyon, sahne 09. |
| Mena | Toplu kızıl saç, dağ zırhı ve balta. Basılı tutunca dönüş saldırısı. Başlangıç canı 110. Buz Dağları, sahne 16. |
| Rossa | Pilot gözlüğü, uçuş ceketi ve kısa jet uçuşu. Havada zıplamayı basılı tutar. Başlangıç canı 90. Gökyüzü Filosu, sahne 20. |
| Bob | Rahat, komik, uyuklayan satıcı. İç ve dış tasarım ile BOB tabelası korunur. Cephe genişliği dört Jack genişliği. Yaklaşınca kapı vurgulanır, dokununca açılır. |
| Arthur, Başü ve Bruss | Sopalı, sapancı ve kalkanlı ağır düşman. Yüzler ve saldırı ünlemi belirgin kalır. Bruss takla atmaz. |
| Elena ve Varron | Elena'nın gezegeni koruma amacı hikâyenin merkezinde. Varron'un yüksek yakası ve mekanik eli ilk ipuçlarıdır. İlk sahnede yüzü görünmez. |

Dört kahraman test profilinde denenebilir. Normal profilde yalnız Jack ile başlanır. Sonraki açılma koşulları senaryo hedefidir.

## Oynanış ve sunum kararları

- Yeşil Krallık köy temalı. Onaylı palet, temel arka plan, ahşap levhalar ve Bob korunur. Referanslar oran, duruş ve hareket için kullanılır. PDF görselleri örnektir. Jack’in kimliği korunur.
- Beş şeffaf tuş aynı yerleşimde kalır. Sol üst portre, kesintisiz yeşil can, kalp, iksir, silah alanı, para ve hile düğmesi korunur. Menüde harita kartı etap seçilince açılır.
- Jack’in kombo süreleri sırayla 220, 240, 300 ve 440 ms. Hazırlık 1.200 ms, güçlü yumruk 440 ms. Mavi dolum çubuğu kaldırıldı. Sargılar, parıltı, parçacıklar ve ses hazır olduğunu gösterir.
- Düşmanlar bölgeye girişte dalga halinde iner. Sınırlar dünya koordinatlarındadır. Uygun düşmanlar 380 ms içinde 78 birim yuvarlanır. Bekleme 3–5 saniye, etap olasılıkları %10, %20 ve %25. Yüksekliği, iniş zeminini ve oyuncunun görünür saldırı hareketini hesaba kat.
- 1-1 yakın dövüş ve çatı sandığında yıldız, 1-2’den itibaren bıçak. Erken tüfek ve bazuka kaldırıldı. Önceki mühimmat silinmeden kilitlenir. Track bağımsızdır. Silahların menzili [oda kodunda](levels/room.gd) tanımlıdır.
- Replikler 200, 400, 700 veya en fazla 1.000 ms içinde yazılır. Okuma süresizdir. Dokunma ve Atla korunur. Kelimesiz sesler ağız kapanınca kesilir. Sistem uyarıları konuşmacı etiketi almaz.

## Tamamlanan ve açık işler

| Durum | Kapsam |
|---|---|
| Uygulandı | Aşama 1 ortak sistemler, kontrol, kayıt, test odası, karakterler, kostümler, mağaza, yükseltme ve ses altyapısı. |
| Oynanabilir | Aşama 2 Yeşil Krallık. Köy yolu 12, Değirmen 18, Avlu 21 düşman ve Wooden Guardian. Çatılar, su geçişi, asansör, gizli yol, kamera, düşman takibi ve sinematikler. |
| Önceki doğrulama | Tuş girdileriyle üç etap kazanıldı. Çizim çağrıları 1.173’ten 289’a indi. Yazılımsal çizimde 3,88 → 6,15 FPS. 15 dakikalık görüntüsüz koşu ara sürümde yapıldı. [Ayrıntılar](TESTLER.md). |
| Öncelikli açık iş | Gerçek Android cihazda güncelleme, ısı, ses, çoklu dokunma, GPU, bellek ve kare süreleri. Son APK ile en az 15 dakika normal oyun ve kalabalık savaş. 60 FPS ve 16,67 ms doğrulanmadı. Görsel kaliteyi veya düşman sayısını azaltma, 30 FPS kilidi kullanma. |
| Kalite kontrolü | Anneye koşan çocuk hâlâ birleşik figür. V16 kamera, mimik ve aksesuar hareketlerini kare kare incele. Tüm katlarda erişim, alternatif yollar, kaçınma sıklığı ve farklı ekran oranlarını doğrula. Dağıtımdan önce üçüncü taraf materyallerin kullanım haklarını kontrol et. |
| Onay bekliyor | Kanalizasyon, Kristal Madeni, Volkanik Yanardağ, Buz Dağları, Gökyüzü Filosu, Yörünge İstasyonu. Sonrasında tam demo ve cihaz doğrulaması. |

[Arşiv rehberi](Arsiv/README.md) · [Dosya dizini](Arsiv/DIZIN.csv) · [Aktarım dışında kalanlar](AKTARILAMAYANLAR.md)
