# Korkmaz Fit Center

**100% Çevrimdışı (Offline-First) iOS & Cross-Platform Fitness, Anatomi ve Performans Uygulaması**

Korkmaz Fit Center, bodrum katı spor salonlarında bile internet bağlantısı olmadan çalışmak üzere Flutter + Riverpod + Hive ile geliştirilmiş, koyu atletik temalı (Obsidian + Electric Crimson `#FF3B30` + Amber `#FF9F0A`), Türkçe varsayılan (ve İngilizce dil destekli) kapsamlı bir fitness uygulamasıdır.

## Temel Özellikler

1. **88 Hareketlik Kapsamlı Ekipman & Hareket Ansiklopedisi**
   - Makine, Kablo, Barbell, Dambıl, Smith Machine, Vücut Ağırlığı, EZ Bar ve Kettlebell kategorileri.
   - **İnteraktif Ön & Arka İskelet/Kas Anatomi Haritası (`CustomPainter`):** Hareket detayında birincil kaslar kırmızı (`#FF3B30`), ikincil/stabilizatör kaslar kehribar (`#FF9F0A`) parlar; Keşfet ekranında herhangi bir kas grubuna dokunarak anında filtreleme yapılır.
   - **Benzer / Alternatif Hareketler:** Her hareketin altında aynı kas grubunu hedefleyen 3–5 alternatif hareket ve makine doluysa tek dokunuşla aktif antrenmanda değiştirme (Swap) özelliği.

2. **Özel Program Oluşturucu, Takvim ve Canlı Antrenman Modu**
   - 4 hazır başlangıç şablonu (4 Günlük Upper/Lower, Push/Pull/Legs, 3 Günlük Full Body, 4 Günlük Bölgesel Split) + sınırsız özel program oluşturma.
   - Aylık/Haftalık interaktif antrenman takvimi, tamamlanan gün tikleri ve seri (streak) sayacı.
   - Canlı Antrenman Modu: önceki antrenman ağırlık/tekrar karşılaştırması, canlı PR rozeti, otomatik dinlenme sayacı (titreşim & sesli uyarı), anlık alternatif değiştirme ve dahili **Olimpik Bar Plaka Hesaplayıcı**.

3. **Kişisel Profil, Makro Motoru & Akıllı Koç Önerileri**
   - BMI, Mifflin-St Jeor BMR, TDEE, Günlük Kalori ve Protein/Karbonhidrat/Yağ (gram) hedefleri.
   - Hedefe ve antrenman sıklığına göre dinamik program bölünmesi, haftalık set hacmi ve beslenme önerileri.

4. **"Pro" Ekstra Özellikler**
   - **Kas Toparlanma Haritası (24–72 Saat):** Tamamlanan antrenmanlara göre ön/arka vücutta Kırmızı (Yorgun) / Sarı (Toparlanıyor) / Yeşil (Hazır) ısı haritası.
   - **Progressive Overload & 1RM Takipçisi:** Epley 1RM ve hacim çizgi grafikleri + Kişisel Rekorlar (PR) duvarı.
   - **Vücut Ölçüleri & Kilo Grafiği:** Kilo, göğüs, bel, kol ve bacak trend takibi.
   - **Olimpik Bar Plaka Hesaplayıcı:** 20 kg / 15 kg / 10 kg bar için her iki tarafa takılacak plakaların görsel şeması.
   - **Günlük Su & Takviye Kontrol Listesi:** Ana ekrandan tek tıkla su (ml/L) ve Kreatin, Whey, Multivitamin takibi.
   - **Çevrimdışı JSON Yedekleme:** Tüm verileri tek dokunuşla JSON olarak dışa/içe aktarma.

## iPhone İçin `.ipa` Üretimi (GitHub Actions)

Proje içinde macOS bulut derleyici iş akışı hazırdır: `.github/workflows/build_ipa.yml`.
Adım adım Türkçe kurulum talimatları için `IPA_NASIL_ALINIR.txt` dosyasına bakın.
