# Blocofy bilinen hatalar: tarihli geçmiş

**Bu tablo bir geçmiş kaydıdır, güncel platform durumu değildir.** Her satır "Son
doğrulama" sütunundaki tarihte gözlenen davranışı anlatır; platform o tarihten sonra
değişmiş olabilir. Tabloyu kural olarak okuma: her sitede yeniden test et.

**Kural:** Faz 8'in ilk adımı bu tablonun her satırını kendi sütunundaki tarifle yeniden
test etmektir. Sonucu projenin kendi kopyasına tarih ve `düzeldi / sürüyor / değişti`
olarak yaz. Geçici çözüm yalnız test hâlâ başarısızsa uygulanır; "düzeldi" yazan satırın
geçici çözümü yeniden test başarısız olmadıkça uygulanmaz. "Tasarım gereği" yazan
satırların kuralı `README.md`'dedir.

REST uçlarını (`PATCH /site`, `POST /pages` gibi) yazan tarifleri aynı işi yapan MCP aracıyla dene
(`update_site` ve `get_site`, `create_page` ve `update_page`, `add_chrome_section`,
`update_theme_settings`); anahtar isteme. MCP karşılığı olmayan satırı atla ve atladığını yaz.
PS-09'u da atla: tarayıcı girişinde `--name` ayrı taslak açmaz, dosyaları klasörde kayıtlı çalışmaya yazar.

Yeniden test tarifleri yazım içeriyorsa taslakta ya da tema çalışmasında dene. Site
ayarı, yayınlanmış kayıt ve silme gibi önizlemesi olmayan bir yazım gerekiyorsa
`blocofy-platform` `references/live-writes.md`'deki durak geçerlidir.

| Kod | Başlık | Son doğrulama | Yeniden test | Geçici çözüm | Etki | Kaldırma koşulu |
|---|---|---|---|---|---|---|
| PS-01 | İkinci dil etkinleştirme "adres ayırma sürüyor" durumunda takılı | 2026-09-15 düzeldi | `PATCH /site` `supported_locales` + `GET /site` | Yok. Tema ve içerik modeli dil-bağımsız ilerler; engel `open-questions.md`'ye yazılır | İkinci dil içeriği bekler | Dil eklemesi 200 ve `GET /site` iki dil |
| PS-02 | Dinamik rota başka instance'taki şablon sayfasını seçiyor | 2026-09-15 düzeldi (validate: has_content, not_shadowed) | Taslak instance'ta eski `[slug]` sayfası bırak, canlı kaydı aç | Diğer instance'lardaki eski `[slug]` sayfalarını envantere al, yedekle, insana bildir; silme durak ister | Kayıt sayfaları boş `main` render eder, validate "ok" der | Taslakta şablon varken canlı doğru render ediyor |
| PS-03 | `POST /themes/{id}/chrome` her istekte 500 | 2026-09-15 düzeldi (güncelleme/silme ucu yok) | Chrome POST | Sitedeki mevcut Header/Footer chrome tiplerinin dosyalarını temada yeniden yaz | Chrome adı serbest seçilemez | POST 201 |
| PS-04 | Tema ayarında `$t` değeri `[object Object]` render ediliyor | 2026-09-15 düzeldi | Ayar değerini `$t` ile PATCH, push, render | Ayarları tek dil düz metin yaz; section ayarında `$t` çözülüyor | İkinci dil açılınca ayar metinleri çevrilemez | Çok dilli sitede `$t` çözülüyor |
| PS-05 | `POST /pages` `theme_instance` ve `translation_key`'i sessizce yok sayıyor | 2026-09-15 düzeldi (translation_key salt okunur, warnings) | Gövdede iki alanla sayfa oluştur, GET ile oku | Çeviri bağı için translation-link ucu; taslak izolasyonu yoksa dur ve insana bildir, ajan canlıya kurmaz | Taslakta çalışmak mümkün değil | Alanlar kabul ediliyor ya da 422 dönüyor |
| PS-06 | Tema ayarı "anında yansıdı" diyor, render ancak sonraki push'ta değişiyor | 2026-09-15 sürüyor, yanıt dürüst (live_applied) | PATCH, render kontrolü, push, render kontrolü | PATCH'ten sonra push (taslak hattında) | Ayar değişikliği görünmez | PATCH sonrası render değişiyor |
| PS-07 | Sayfa yayını canlıya dakikalar sonra yansıyor | 2026-09-15 düzeldi (~2 sn) | Publish, yoklamalı render kontrolü | Doğrulama yoklamayla, içerik işareti gelene kadar | Erken doğrulama yanlış negatif verir | Birkaç saniyede görünür |
| PS-08 | Section sarmalayıcısı belge id'sini alıyor, yinelenen id | 2026-09-15 düzeldi | Belge id'si = section içi id | Belge id'lerine `b-` öneki | `getElementById` yanlış öğe; çapa bağlantıları | Sarmalayıcı önekli ya da data-özniteliği (önek kalabilir) |
| PS-09 | `theme push --name` 500 dönüyor ama taslağı oluşturuyor | 2026-09-15 düzeldi (sunucu + CLI 0.7.0) | Yeni adla push, instance listesi | Önce tema listesini kontrol et; taslak oluşmuşsa onunla devam et, aynı adla ikinci kez gönderme | Mükerrer instance | İlk push 201 |
| PS-10 | i18n sözleşmesi dallanma olmayan `locale` kullanımını reddediyor | 2026-09-15 düzeldi | Section'a `assign x = locale` ekle, push | Dili `<html lang>` ya da ayardan JS'de oku; section'da locale kullanma | Dil bazlı biçimleme JS'e kayar | Dallanmasız kullanım kabul ediliyor (katılık tasarım gereği olabilir) |
| PS-11 | Platform tema CSS'inin ardından font ve `--font-body` enjekte ediyor | 2026-09-15 düzeldi (görünüm fontu `theme`) | Render'da katmansız `:root` ve font bağlantısı ara | Token'ı `:root:root` özgüllüğüyle sabitle; görünüm fontunu panelden markanınkine ayarla | Yanlış font, fazladan istek | Enjeksiyon katmanlı ya da kapatılabilir |
| PS-12 | SVG ve woff2 yüklenemiyor; tema dosyaları için `asset_url` yok | 2026-12-25 woff2 ve `asset_url` düzeldi; SVG kapalı (tasarım) | SVG/woff2 medya yükle; tema asset URL'i ara | Logo inline SVG sembol; fontlar `font_face` filtresiyle, platformda yoksa woff2 olarak medyadan (`blocofy-theme-kit` `css-tokens.md`); CSS/JS `asset_stylesheet_tag` / `asset_script_tag` ile | Performans tavanı düşer | Yükleme kabul + asset URL; perf yeniden ölç |
| PS-13 | Canlı temadan dosya silinemiyor, push da silmiyor | 2026-09-15 düzeldi (CLI 0.7.0 `push --prune`) | Dosyayı sil, push, listele | Kullanılmayan section'ı boş stub olarak üzerine yaz | Artık dosyalar kalır | Silme ya da push senkronu çalışıyor |
| PS-14 | `is_404_page` REST ile ayarlanamıyor | 2026-09-15 düzeldi | PATCH ile ayarla, GET | Editörden elle işaretle (prelaunch listesine ekle) | 404 sayfası atanmaz | PATCH kalıcı |
| PS-15 | Liquid'de ilişki tek seviye açılıyor; `entry.seo_description` yok | 2026-09-15 SEO alanları düzeldi; ilişki tek seviye (tasarım) | İlişkinin ilişkisini render et | Gerekli alanları kayda düzleştir ya da ikinci sorguyla bul | Şablonda ekstra döngü | İki seviye açılım / SEO alanı erişilebilir (sınır tasarım gereği olabilir) |
| PS-16 | `<html lang>` platform tarafından bölgesel koda (ör. `tr-TR`) çevriliyor | 2026-09-15 tasarım gereği | Tema `lang="tr"` yazar, render'da oku | JS'te dil testini önek eşleşmesiyle yap (`/^tr/i`) | Dil algılayan kod yanılır | Tema değeri korunuyor |
| PS-17 | Çerez bandı satır içi stille geliyor, temalanamıyor | 2026-09-15 düzeldi (`--bf-consent-*`) | Render'da bant stilini incele | Tema CSS'inde `!important` ile markaya uyarla | Marka uyumu ve kontrast | Bant tema değişkenleriyle stillenebiliyor |
| PS-18 | `blocofy pages pull` canlı olmayan instance sayfalarını da indiriyor | 2026-09-15 kısmen; bkz. PS-19 | pull, instance'a göre say | Çıktıyı instance id'sine göre filtrele | Yanlış sayfa düzenleme riski | Yalnız hedef instance iniyor |
| PS-19 | `blocofy pages pull` iki dilde aynı slug'ı tek dosyaya yazıyor | 2026-09-15 sürüyor | İki dil açıkken `pages pull`, dosya sayısı ve `locale` alanları | Pull çıktısına güvenme; gerekirse `slug` + `locale` içeren elle hazırlanmış dosyayla `pages push` | Bir dilin yerel kopyası sessizce kaybolur | Dil başına ayrı dosya |
| PS-20 | İkinci dilde görselli/bloklu sayfa yayınlanamıyor (`media_review_required`) | 2026-09-15 blok kimliği hatası düzeldi; **görsel kararı tasarım gereği** (panelden) | Görselli sayfanın ikinci dil sürümüne publish; `error.details.blockers` | Kalıcı kural (`README.md`): ikinci dilde her görsel/video için panelde karar + alt metin ya da Dekoratif. Sayfayı önce varsayılan dildeki karşılığına bağla | Kararlar verilmeden ikinci dil sayfası yayınlanmaz | Karar API ile verilebiliyorsa otomasyona alınır |
| PS-21 | Tema çalışması yayınlanınca çalışma içindeki taslak sayfalar canlıya boş çıkıyor | 2026-11-30 tasarım gereği (sayfa kendi yayınlı revizyonunu gösterir) | Çalışmada bir sayfayı taslak bırak, onaya gönder, yayın sonrası render | Onaydan önce sayfa denetimi (`blocofy-platform`, baştaki akış, adım 7) | Canlıda boş sayfalar | Yayın, taslak sayfa varken uyarıyor ya da reddediyor |
| PS-22 | MCP ile başlatılan çalışmaya CLI `theme push --work` reddediliyor | 2026-12-24 değişti: aynı kişinin CLI girişi kabul edilir, anahtarla ya da panelden başlatılan çalışma edilmez | MCP `start_theme_work`, sonra CLI push | CLI'ye ve MCP'ye aynı kişiyle giriş yap; olmuyorsa MCP ile yeni çalışma başlat | Push kanalı yarıda değişemez | Aynı kişinin girişiyle push kabul ediliyor |
| PS-23 | İlişki alanına metin değer yazınca sessizce düşüyor | 2026-11-30 sürüyor | `relation` alanına slug yaz, `get_entry` ile oku | Kayıt id'sini yaz; id haritasını depoya kaydet (`binding.md`) | Bağlantılar kaybolur, hata yok | 422 dönüyor ya da slug kabul ediliyor |
| PS-24 | Sayfa listesi temaya göre süzülemiyor | 2026-12-24 sürüyor | `list_pages` parametrelerine bak | Sonuna kadar gez, `theme_instance`'a göre ayır (`blocofy-platform`, sayfa denetimi) | Yanlış tema sayfalarını işleme riski | Filtre uygulanıyor |
| PS-25 | Form şemasında tekrarlanan alan grubu ve koşullu alan (`visibleIf`) yok; `title_label` kabul edilmiyor | 2026-11-30 sürüyor | Panelde form oluştur, alanlarını panelde kontrol et | Tekrarı sabit sayıda alanla, koşulu tema JS'iyle çöz | Teklif formları uzuyor | Şema bu tipleri kabul ediyor |
| PS-26 | `theme dev` ilk istekte 504 | 2026-11-30 aralıklı | `theme dev` başlat, ilk sayfayı aç | Bir kez yeniden dene | Yanlış negatif | İlk istek 200 |
