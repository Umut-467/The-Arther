# Ek A • 0.1.1 • Görsel inceleme

Dosya numaraları Kanitlar.zip içindeki sonra/ dizinine aittir. İlk 14 sahnenin eski sürümü once/ altındadır. H ile başlayan numaralar hareket/ altındadır. Sayısal sonuçlar log/ dizininde. “Düzeltildi” ifadesi uygulamayı ve belirtilen kontrolü bildirir. Son görsel onay kullanıcıya aittir.

| No | Durum | Kaynak | Kanıt ve gözlem |
|---|---|---|---|
|01|düzeltildi|art/cast.svg|01, H21. Sarı saç uçları ve iki kırmızı bağ ayrılıyor.|
|02|düzeltildi|actors/rig.gd|01, hareket/Jack.png. Gardda açık, darbede sıkılmış gözler ve ayrı çene çizgisi var.|
|03|düzeltildi|art/cast.svg|H21. Omuz, safran rengi spor üstü ve bel ayrıldı. Göğüste turkuaz alan yok.|
|04|düzeltildi|actors/jack_motion.gd|H sag ve sol 08, 09. Beyaz sargılar şarj ve vuruşta iki yönde görünüyor.|
|05|düzeltildi|art/cast.svg|01, 32. Kırmızı düğüm, lacivert paça ve ayaklar ayrıldı.|
|06|düzeltildi|actors/rig.gd|04, H21, H24–27. Dört farklı gard var. Gri tonlu tanıma kullanıcı testi yapılmadı.|
|07|düzeltildi|combat/hero.gd|H24, v10.log. Track silahı 983 ms’de görünür, yenileme sırasında gizli. 1.483 ms’de dolum sürüyor, ardından tamamlandı.|
|08|düzeltildi|ui/interface.gd|04, H25. Mena’nın saçı çerçevenin içinde, seçim işareti ve balta görünüyor.|
|09|düzeltildi|actors/rig.gd|04, H26–27. Jet çıkışları ve uçuş alevleri ayrıldı. Yükseliş ve uçuş sınırı geçti.|
|10|düzeltildi|actors/target.gd|17. Açık yüzler, miğfer ve büyük kalkan ayırt edilebilir. Ağır muhafız tutulamıyor.|
|11|düzeltildi|ui/interface.gd|17, H22–23. İki kenar uyarısı geçti. Ateş simgesi zeminin altında.|
|12|düzeltildi|combat/controls.gd|05, v10.log. Beş saydam simge, koşu, atlama ve ateş aynı anda yazılım girdisiyle geçti.|
|13|doğrulanamadı|ui/interface.gd|05, 28. Sürekli can çubuğu ve altına envanter yerleştirildi. Üç ekran oranı geçti. Fiziksel çentik güvenliği bekliyor.|
|14|düzeltildi|actors/rig.gd|08, 18. Öndeki el yaka üzerinde, yüz iki yönde açık.|
|15|düzeltildi|levels/room.gd|17. Dört adımlı ahşap levha. Dört karakter, üç atış ve iki yön için 24 deneme geçti.|
|16|düzeltildi|ui/interface.gd|02. Yedi tema bağlantılı haritada. Hikâye kilitli. Bağımsız yön bulma testi yapılmadı.|
|17|düzeltildi|ui/interface.gd|03. Seçili 7-1 ile karta çizgi gidiyor, ön koşul 6-5 görünüyor.|
|18|düzeltildi|ui/interface.gd|01 ve 05. Başlıkta büyük Jack portresi, özel duruş ve oyun logosu var.|
|19|düzeltildi|art/merchant.svg|07 ve 16. Bob eline yaslanıyor, gözleri açık karşılıyor, ardından uyukluyor. Saat ve takvim rafın üzerinde.|
|20|düzeltildi|art/counter.svg, levels/storefront.gd|06, 07, 33. Yedi ürün. İki dokunuş tek 400 altın tahsilatı yaptı. Cephe 392 px, gard 99 px ölçüldü.|
|21|düzeltildi|data/rules.gd|04. Mena için Normal hasar ve Zırh % görünür. Can 110’dan 125’e, ilk bedel 150 altın.|
|22|düzeltildi|ui/interface.gd|15, v10.log. Balta dönüşü önizlemesinden sonra seçim ve bakiye korundu.|
|23|düzeltildi|data/profile.gd|04, r10.log. Kostüm değişiminde can sabit kaldı. Yeniden açılışta seçim okundu.|
|24|düzeltildi|cinematics/cards.gd|10, v10.log. Portre ve metin görünür. 120 ms giriş ve 3.000 ms yazı, atlama ve sesin durması test edildi.|
|25|düzeltildi|main.gd|01, 05, v10.log. Geliştirici menüsü ayrı, oyun içinde TEST etiketi var. Ana kayıt korundu.|

## Karar ve kalan kontroller

Son yönlendirmeyle Jack’in beğenilen büyük başlı ve kısa gövdeli görünümü korundu. Fotoğrafla birebir çakıştırma uygulanmadı. Animasyon referansları Jack’in kendi hareketlerine uyarlandı. Kaynak oyunun her karesinin eşleştiği iddia edilmiyor. Bazı hareketler ortak iskelet ve poz geçişlerini paylaşır.

**Öneri** — Fiziksel geniş ekranlı cihazda gerçek boyut, parmak erişimi ve ses dengesi incelenmeli. Bu teslim yalnızca 1. aşama için. İkinci aşama kullanıcı onayını bekliyor.
