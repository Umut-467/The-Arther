# The Arther · V16 · 0.2.1
Aşama 1 ve 2 • Son kayıt en altta. Aşama 3 kapalı.

- Arşivin 72 sayfası, 209 hareket ve 214 sinematik satırı incelendi. Oyun kaynakları arşivde yoktu. Özgün belgeler değiştirilmedi.
- Kullanıcı kararı gereği görsel örnekler bağlayıcı değil. Özgün piksel tasarımı, Türkçe yatay çevrimdışı arayüz ve Godot 4.7.2 kullanılacak.
- 1–81 ve 161–199 numaralı ortak hareketler alındı. Hikâye varlıkları ve iptal edilen 200–203 yok.
- Sound ile üretilen özgün müzik, efekt ve hece kayıtları yerelde dinlendi. Varyasyonlar oyunla dağıtılacak.
- Normal, test ve hile kayıtları ayrı dosyalarda. Doğrulanmış geçici yazım ve önceki sağlam kopya kullanılıyor.
- Karakter iskeleti, ortak mizah, savaş denetleyicisi, ses kanalları ve diyalog altyapısı eklendi. İlk ayrıştırma kontrolünde bağımsız betikler yüklendi.
- İlk görsel turda 14 PNG alındı. Godot’un yalıtılmış Xorg ekranında Mesa llvmpipe ile menü, hedef, kapı, Bob, diyalog ve kartlar incelendi. Sonuç kartına bu turda doğrudan gidildi. Oynanış testi ayrıca yapılacak.
- İlk oyun testinde 90 denetimden 27’si başarısız oldu. Fizik kökü ile çizim ölçeği ayrıldı, kuru zemin ve kombo testlerinin başlangıç koşulları düzeltildi. Sonraki turda Rossa’nın yükselişi ve panel teması düzeltildi. Son v0.1.0 turunda 90 denetim ve ayrı süreçte 2 kayıt kontrolü geçti.
- Yeni karar V16 Ek A. Yalnız görsel düzeltmeler ve bunların etkilediği davranışlar ele alınıyor. İlk 14 ekran önce/ klasöründe korundu. Jack için sohbet pozu ve son sayfadaki kabul ölçütü, V16 kapağından öncelikli. Diğer oyunların kareleri kompozisyon örneği. 2. aşama kapalı.
- Yeni yönlendirme üzerine 1. aşama sunumu köy olarak değiştirildi. Önceki şehir silüeti yerine dağlar, katmanlı orman ve çimenli taş zemin kullanılacak. Hikâye etapları kilitli kalır.
- Her iki referans ZIP’i açıldı. 1000137197.jpg aslında WebP, içeriği değiştirilmeden art/Jack_original.webp adıyla saklandı. Klasik gardda bu doku, hareketlerde ve başlıkta ayrı katmanlar kullanılıyor. Spor üstü çizimden farklıdır.

## Devam noktası 01
- Depo /workspace/The-Arther. sürüm 0.1.1 geliştirme. Her yeni adımda bu dosyaya sonuç ve sonraki işi ekle. Çalışan kaynakları, sesleri, çizimleri ve kullanıcı kayıtlarını baştan üretme.
- Ek A için Jack, kartlar, harita, kadro ve erişilebilir tuş adları üzerinde çalışıldı. Önceki ekranlar /workspace/kanit/once altında. Geliştirici seçenekleri başlık altına alındı.
- Sırada köy görünümü, güncel HUD, Bob, diyalog, tutuş, görsel kabul, yeniden test ve paketleme var. Ek A henüz kabul edilmedi.
- Araçlar /workspace/scratch/g ve /workspace/scratch/xrun. Eşleşen Godot şablonları /workspace/scratch/templates içine indirildi ve arşiv CRC’leri geçti. Test girişleri tests/suite.gd. Eski kayıt sonuçlarını yeni sürüme taşıma.

## Devam noktası 02
Köy için katmanlı dağ ve orman, çit, meşe, çimenli taş zemin, ahşap platform ve dükkân cephesi eklendi. Eski gün batımının renkleri ve logo korunuyor. Testte dört adımlık tutuş tabelası var. Kalan işler arayüz, mağaza, görsel denetim, test ve paketleme.

## Devam noktası 03
HUD, küçültülmüş ateş simgesi, ürün rafları, Bob’un iki pozu ve portreli diyalog arayüzü tamamlandı. Sırada ekran denetimi ve regresyon var.

## Devam noktası 04
16 güncel ekran kaydı alındı. İlk incelemede kavrama eli hedefin arkasında kalıyordu. El artık hedef yakasının önünde ayrı çiziliyor. Yetenek önizlemesindeki parlama diğer ekranlara taşınmıyor. Etap kartından geliştirme aşaması bilgisi çıkarıldı. Başlıkta da Ek A son sayfasındaki klasik gard kaynağı kullanılıyor. Sırada gerçek çıkış ve hareket kanıtları var.

## Devam noktası 05
3. görsel paketindeki 4 kare incelendi. Kullanıcı düşmanlarda iri pikseller istemiyor. Sadece test hedeflerinin çizimi yenileniyor. Referanslarda görünen diğer temaların düşmanlarını ve bosslarını 1. aşamaya ekleme. Mevcut iskelet, temas ve hasar kurallarını koru. 04’teki test ve paketleme sırası geçerli.

## Devam noktası 06
- art/watch.svg ve actors/watch.gd hafif muhafız, miğferli muhafız ve ağır muhafızı çiziyor. Hedef tepkileri, skeçler ve yetenek gösterimi aynı iskeleti kullanıyor.
- Godot kaynak koşusu ../scratch/v4.log içinde 97/97. Yeni akış yürüyüp çukurun üzerinden atladı, tüfeği aldı, üç hedefi temizledi ve x=1641,5 konumunda kazandı. Önizleme ve kostüm değişimi, yükseltmede çift dokunma ve ana kayıt ayrımı test edildi. Sırada yeni muhafızların render denetimi ve iki yönlü hareket kanıtı var.

## Devam noktası 07
Toplu arşiv 30 görsel içeriyor, 11’i yeni. CRC kontrolü geçti. 23, 24 ve 27 numaralı örneklere öncelik verildi. Kullanıcı anime hatları istemiyor ve paylaştığı askerlerin doğrudan uyarlanmasını istedi. Ara vektör sürümü Git geçmişinde. Sırada bu kaynakların oyun iskeletine bağlanması var. 06’dan sonra ayrı süreçte 3/3, ekran koşusunda 18 PNG + 3 kontrol geçti. İlk APK SDK eksiklerinden sonra yerel araçlarla dışa aktarıldı, bu bir ara sürüm. Son görsel değişikliklerden sonra yeniden derlenip doğrulanacak.

## Devam noktası 08
23/24/26/27 kaynak WebP dosyaları değiştirilmeden art/ içine alındı. Önceki vektör muhafızları yerine doğrudan bu dokular kullanılıyor. İlk 4 kare incelemesinde siperlik beyaz zemine karıştı ve tutuş eli yüzü örttü. Doku örneklemesinde siperliği koruyan alan tanımlandı, tutuş yaka hizasına indirildi. Sırada tekrar görsel kontrol ve son paketleme var.

## Devam noktası 09
- İlk muhafız düzeltmesi sonrası 4/4 görüntü üretildi ve siperlik içinde yüz doğrulandı. Kullanılmayan önceki vektör atlası çalışma paketinden çıkarıldı. Git geçmişinde duruyor. Görsel testler user://qa/visual altına taşındı.
- Yeni denetimde Track yumruktan önce kontrol edilmeliydi. V16 yumruğun silahı anında saklamasını istiyor. Sonraki ölçüm 1033/1533 ms’ye sarktı. Testin örnekleme anını 3 fizik karesi geri aldım. Görsel koşuda aparkat girişinin iki yönde de tampon öncesine düştüğü görüldü. Yazılımın 120 ms girdi tamponunu değiştirmeden vuruşu doğru aralığa aldım. Yeniden çalıştırılacak.

## Devam noktası 10 • Güncel sanat kararı
- 8 yeni görüntü incelendi. Güncel kullanıcı talimatı önceki doğrudan görsel kullanımını değiştiriyor. Referans yalnız oran ve görünüm için. Askerlerin ve Jack’in kaynak fotoğraflarını oyunda kullanma. V16 kimliği ve ortak stil, daha büyük baş, kısa gövde, hareketli parçalar, sade bakış. Kaynak fotoğrafla piksel eşleme ölçütü artık geçerli değil.
- Ara test 102/102 ve 3/3 geçti. Bu sürümün derlemelerini teslim etme. Nihai yeni çizim ve testler bekleniyor.

## Devam noktası 11
Yeni ortak karakter atlası art/cast.svg ve rig.gd kullanılıyor. 6 karede kontrol edildi. Önceki fotoğraf, kopya muhafız, eski gövde çizimi ve bunları kullanan kodlar dağıtımdan çıkarıldı. Son iki 8’li arşiv aynı SHA-256 değerinde. Tüfek tutuşu için 1000137341.jpg detayı da incelendi. Sırada tutuş çizimi, ışık ve oran testi var.

## Devam noktası 12
- Son yönlendirmeler uygulandı. Tüfek dipçiği omuza dayalı, iki el silahla birlikte dönüyor. Silahlar yerde kutusuz ve hareketli. Yüzler açık, ağır hedefte ağız ve göz görünür. İşaretler ahşap direkli, öğretici levhada karakterli dört adım var.
- Bob’un vitrinli cephesi levels/storefront.gd içinde. 1280×720 incelemesinde gard genişliği 98 piksel, bina 392 piksel. Raflar genişletildi. Ön kontrol 18/18. Son test koşusu ve paketler sırada.

## Devam noktası 13
Önceki geçişte hem kaynak hem Linux paketi 102/102 ve 3/3, görsel koşular 32/32 ve 31/31 geçti. Yeni Paket 4 içinden 3 görsel incelendi. Hareket atlası referans olarak kullanıldı. Jack için 5 adımlı koşu, ayrı kalkış, tepe ve iniş, garddan hazırlığa ve darbeye geçen yumruklar, tekme izleri, fırlatma, irkilme, düşüş ve toparlanma eklendi. Geliştirici menüsünde 28 poz grubu var. Yeni koşular ayrıca doğrulanacak.

## Devam noktası 14
Paket 5 içindeki dükkân referansı incelendi. art/merchant.svg ve art/counter.svg özgün çizimleri eklendi. Bob eline yaslanıyor, nefes alıyor, göz kırpıyor ve uyukluyor. Tezgâhta buharlı fincan, kayıp ilanı ve paralar var. Yedi ürün, dolu yuva ve çıkış alanı güncellendi. Dokunma ile iksir, mükerrer ödeme engeli ve çıkış dahil ilk sahne koşusu 35/35. İlk anda göz kırpması karşılamadan 620 ms sonrasına alındı. Yeni sürümün kapsamlı test ve paketleri bekleniyor.

## Devam noktası 15
- Oyun kodu bf9281a. Godot kaynak ve Linux dağıtımında ayrı ayrı 104/104, yeniden başlatma 3/3. Sahne ve etkileşim koşusu 35/35, hareket ve ekran koşusu 40/40. Son gard görüntüsünde 99 piksel, cephe 392 piksel. Hedef genişliği 98×4, pozun dış sınırı hareketle değişiyor.
- Win64, Linux x64 ve Android test çıktıları üretildi. APK v2/v3 imzası doğrulandı. Windows ve Android cihazda çalıştırılmadı. Oyun motorundan 290 karelik sessiz örnek kaydı alındı. TESTLER.md ve OYNA.md eklendi. Ek A raporu ve teslim arşivleri sırada.

## Devam noktası 16 • 0.1.1 prototip teslimi
- Oynanabilir ilk sürüm, kaynak ve test kanıtları /workspace/output altında. Başlangıç yolu Yeni Oyun → Test odası → Oyna. Çalıştırma OYNA.md, son sonuçlar TESTLER.md, madde incelemesi EK_A.md içinde. Linux, Windows ve APK arşiv bütünlüğü geçti. Yazılım sürümü bf9281a, test belgesi 4ec5624.
- Kaldığın yerden devam etmek için /workspace/The-Arther içinde git status ve git log -3 komutlarını kontrol et. Mevcut çizimleri, sesleri ve kayıtları koru. Önceki ara sürümlere dönme. Windows çalışma testi, gerçek Android ekranı, ses ve dokunma deneyimi henüz doğrulanmadı. Kullanıcı geri bildirimini bekle. Açık izin olmadan 2. aşamayı başlatma.

## Devam noktası 17 • Android indirme
Kullanıcı telefonda bağlantıya dokununca indirmenin başlamadığını bildirdi. Uygulama henüz kurulmadı. /workspace/android/TheArther.zip içindeki APK, teslim edilen imzalı dosya ile bayt bayt aynı. Kişisel bulut sayfasının ilk başlatma denemesi otomatik onay denetiminde durdu. Kullanıcının açık izni gelmeden hizmeti başlatma.

## Devam noktası 18 • Kişisel indirme
Kullanıcı indirmeyi sağlayacak şekilde devam edilmesini istedi. Kişisel Cloud bağlantısı onaylandı. /workspace/android/download.py, 3000 numaralı bağlantı noktasında ortam uyanınca tekrar başlar. Yerel ağ adresinden ana sayfa, 59.453.546 bayt APK ve ZIP indirildi. Her iki dosya kaynakla birebir aynı. Telefonda indirme ve açılış henüz doğrulanmadı.

## Devam noktası 19 • Optimizasyon ve 2. aşama izni
0.1.2 için sabit dekor, HUD ve ekran dışı çizim değişiklikleri yapıldı. Kaynak 104/104, yeniden açma 3/3, görüntülü 35/35. 240 karelik görüntüsüz oda ölçümlerinin ortancası 1675940 µs → 859239 µs. Ölçüm betiği çıkış sırasında nesne uyarısı verdi. Telefon FPS testi yok. Ara APK v2/v3 imzası öncekiyle aynı. Kullanıcı oynadığı 0.1.1'de kasma bildirdi. Yeni talimatla 2. aşamaya izin verildi. Sınırlı menzil, roket, bölgesel dalgalar, 26 ses arşivi ve Yeşil Krallık sırada. Aşama 3 kapalı.

## Devam noktası 20
32 efekt kullanıcı arşivlerinden birebir alındı. Kaynak listesi audio/field/ORIGIN.md. Harita dalgaları, 3 birim, iki saldırılı Wooden Guardian, sahne 01–07 zaman verileri, ayrı mermi sınırları ve Jack pozları eklendi. Harita bağlantısı, testler ve hata ayıklama devam ediyor. Ara sürümü teslim etme.

## Devam noktası 21
- Kontroller sırasında havadaki düşmanların erken temizlenmesi ve son dalga indeks taşması düzeltildi. Boss hasar testi giriş canını kaydederek 12 ve 15 hasarı ölçüyor. Oyuncu kontrol denemesinde bot platformdan inmeyip boşluğa vurdu. Bot hareketi düzeltildi. Ardından taze ana profilde yalnız tuşlarla üç etap sırayla geçildi. Ara sonuçlar kaynakta 104/104 ve 3/3, tema senaryosu 81/81, görüntülü tema koşusu 108/108.
- Kayıt dosyası yazımı ve yedekleme hafifletildi. Duraklat ekranı Harita ve doğru etaba Tekrar oyna ile güncellendi. Vuruş, menzil, harita ve mizah düzenlemeleri eklendi. Son sürümün testleri sürüyor.

## Devam noktası 22 • Android 0.2.0
- Oyunun kodu 448e9af. Final koşuları ve sınırlamalar TESTLER.md içinde. Kaynak 104/104, tekrar açma 3/3, tema 81/81 ve görüntülü tekrar 108/108, ortak görsel 35/35, pozlar 40/40, tuşlarla 3/3 etap geçti. Android fiziksel cihaz testi bekliyor.
- /workspace/output/TheArther-020.apk, kod 3. Önceki 0.1.1 /workspace/output/TheArther-011.apk olarak saklandı. Kişisel 3000 bağlantısı TheArther-debug.apk adındaki sembolik bağla güncel sürümü veriyor. Yeni ZIP ve APK sunucu üzerinde bayt bayt doğrulandı. İndirme sayfası /workspace/android/index.html.
- Devam ederken mevcut testleri koru. Kalan görsel ayrıntılar ve telefon doğrulaması TESTLER.md içinde. Açık onay olmadan Kanalizasyon üretimine geçme.

## Devam noktası 23 • 0.2.1
0.2.0 ölçümü tests/bench.gd ile 4 düşman, llvmpipe üzerinde 1173 çizim/kare. Sabit köy ve 36 yürüyüş/bekleme pozu Godot ile önceden çizildi. Kullanılmayan kemik düğümleri kaldırıldı. Ara ölçüm 627 çizim/kare. Godot sayaçları kullanıldı, gerçek GPU yok. 900 saniyelik görüntüsüz ara sürüm testi başlatıldı. Kamera ve savaş kapıları dünya sınırlarına bağlandı. Yeni tema yok.

## Devam noktası 24 • Kullanıcı isteğiyle DURDU • 0.2.1 ara kaynak
- Buradan devam et. 363793f üstüne yapılan değişiklikler uygulandı. Önceki yamaları yeniden çalıştırma. Sadece Yeşil Krallık ve aşama 1–2. 3. aşamaya ve sonraki temaya geçme. Tek ajan. Son dağıtılan APK hâlâ 0.2.0. Bu ara kayıt APK olarak derlenmedi.
- Kaydedilenler arasında Jack hareketleri ve yürüyüş atlası, temas ve bandana hareketi, muhafız sıçrama ve takla mantığı, ayrıştırma, köy evleri ve çatılar, su geçişi, taş basamaklar, hareketli platform, gizli yol, sandıklar, silah sınırları ve mağaza kilitleri, harita kartı ve yükseltme simgeleri, büyüyen tuşlar, yeni sinematik atlasları, konuşma klipleri ve 200–1000 ms yazım bulunuyor. Son istekteki 15 maddenin kabulü tamamlanmadı.
- /workspace/scratch içinde v21b.log 104/104, r21b.log 3/3, k21b.log 81/81 ara testleri. t21b.log ilk bot denemesi son düşmanda yenildi. tests/traverse.gd botunun saldırı ve zıplama zamanlaması düzeltildi. traverse2.log klavye simülasyonunda üç etap da kazanıldı. vis21.log 113/113, shots21.log 35/35, poses21.log 40/40 görüntülü kontroller. Görüntüler greenpics, v21shots, v21poses. Gerçek Android test edilmedi.
- Kullanıcı durdurduğu için ara sürümün görüntüsüz dayanıklılık testi 600,01 sn son örnekle kapatıldı. 36.008 kare, 65.571.685 bayt statik bellek, 95 düğüm, 4 düşman. 15 dakika geçmedi. pre21.log ve cache21.log 5,72 ile 5,83 FPS yazılımsal OpenGL ara karşılaştırması. Takılma çözüldü deneme.
- Devamda önce son sürümde /workspace/scratch/xrun scratch/bench ile görüntülü ölçümü tekrarla (çalışma dizini /workspace). Darboğazı incele, son sürümde scratch/g --headless --script tests/soak.gd ile tam 900 saniye ölç. Yeşil Krallık HUD, platform erişimi, muhafız zıplama/takla ve kenar kilitleri için hareketli kanıt ve test ekle. Özellikle level1_0.png Bob tabelasını kesen platform, lab109.png sağ kenar boşluğu, bed94.png uyuyan Jack açık gözleri, harita alt boşluğu, doğal kol ve ağız hareketleri, ortam animasyonları, geniş ekran, ses eşleme ve kalan V16 maddelerini incele. Kullanılmayan sesleri paket dışında tut. Sonra bash scratch/all21 ve scratch/xrun scratch/show21 ile tekrar test et. TESTLER.md ve OYNA.md güncellenecek.
- Son dağıtımda scratch/package12 içindeki 020 ve package20.log adlarını 021 ve package21.log olarak yeni betiğe al. İmzayı, paket kimliğini, sürüm kodu 4 ve ZIP bütünlüğünü doğrula. /workspace/output/TheArther-debug.apk bağı, /workspace/android/TheArther.zip ve index.html ancak doğrulamadan sonra değişmeli. Kişisel port 3000 indirmesini kontrol et. Mevcut anahtarları ve önceki APK'yı koru.

## Devam noktası 25 • Yeşil Krallık, 0.2.1
- 4e18ad8 üzerinden devam edildi. İlk ölçümdeki animasyon yükü tests/layers.gd ile ayrıldı. 467 çağrının 408’i karakterlerdendi. Muhafızların hazırlık, darbe ve dinlenme pozları art/strikes.png atlasına alındı. Standart sesler açılışta yükleniyor. Aynı fizik adımındaki oyun içi kayıt olayları birleştiriliyor. Ayrı anlık kopya sıralı olarak yazılıyor. Ekran değişiminde bekleyen kayıt tamamlanıyor.
- Çatı takibinde ilk test başarısızdı. Muhafız hedef kat değiştirse bile saldırı ve dinlenmeyi sürdürüyordu. Artık hazırlığın erken bölümünde rotasını yenileyebiliyor. Atlamada ulaşılabilir yükseklik, mesafe ve alan sınırları denetleniyor. Takla merkezi düzeltildi. Bob'un tabelasından geçen tahta kaldırıldı. Katlar arasına ek basamak geldi. Çevre ayrıntıları tek zamanlayıcı kullanıyor.
- Geniş ekranda oyun alanı iki yana açılıyor. HUD ve dokunma alanı aynı merkezden taşınıyor. Dik ekran oranlarında ve menülerde 16:9 korunuyor. Laboratuvardaki boş kenar kapatıldı, eldivene eklemler eklendi, yatak pozu ve satıcının yüz hareketi düzeltildi. Harita altına seçim düğmeleri eklendi. Eski tüfek ve bazuka mühimmatı silinmeden normal profilde kilitlendi.
- Sonuçlar ve kalan işler TESTLER.md başında. Testler tests/routes.gd, tests/voices.gd, tests/replay.gd ve tests/layers.gd içinde. Girdi videosu ve örnekler /workspace/output/kanit021 altında. Aşama 3 için kullanıcı onayı bekleniyor.

## Devam noktası 26 • Teslim
- d62b7a5 kaynaklarından 0.2.1 sürüm kodu 4 APK üretildi. /workspace/output/TheArther-021.apk, SHA-256 da1a576e0aaca7607f913f83fd39196cb06ebb399d31a33f05f085a4b3b66c4b. 0.2.0 imzasıyla eşleşti. Kişisel 3000 numaralı indirme sunucusunun APK ve ZIP dosyaları karşılaştırıldı. Önceki APK korunuyor.
- 4e18ad8 görüntüsüz 900 saniye tamamlandı. Son sürümde üç etap tuşlarla kazanıldı. Karşılaştırma 3,88 → 6,15 FPS, 1.173 → 289 çağrı. Yazılımsal çizim, gerçek Android ve GPU ölçümü yok. Hedef 60 FPS doğrulanmadı. TESTLER.md içindeki sınırlar ve son APK üzerinde cihaz testi açık. Oyunu %100 tamamlandı olarak değerlendirme. Aşama 3 başlamadı.
