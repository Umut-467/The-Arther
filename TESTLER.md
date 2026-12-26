# Çalıştırma ve test günlüğü

Godot 4.7.2 stable Linux x86_64. Proje kökünde çalıştır.

```sh
godot --headless --import
godot --headless --fixed-fps 60 -- --verify
godot --headless --fixed-fps 60 -- --verify --reopen
godot --audio-driver Dummy --fixed-fps 60 -- --capture
```

İlk sürümün son denetimi 90/90 ve yeni süreçte 2/2. Ek A değişiklikleri henüz bu sonuçlara dahil değil. Görsel koşu gerçek bir görüntü sunucusu kullanır. Kayıt denemeleri user://qa altındadır.
