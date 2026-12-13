# TPM Bakım Modülü V8 — Supabase kurulum notları

**Durum: hazırlık; canlı kurulum henüz yapılmadı.**

## Proje sahipliği

- **Supabase hesabı:** tpmveridepo@gmail.com
- **GitHub deposu:** tpmveri/tpm-makine-bakim
- **Uygulama:** TPM Bakım Modülü V8
- **Tasarım:** Hakan Ayan

Supabase hesabı ile GitHub hesabının iletişim e-posta adresi aynı olmak zorunda değildir. GitHub bağlantısı, Supabase hesabının e-postasını veya parolasını belirlemez.

## Güvenli geçiş

- Canlı V7 uygulaması GitHub `main` dalında korunur. Bu hazırlık belgesi yalnızca `v8-supabase-hazirlik` dalına yazılmıştır.
- V8 için **ayrı Supabase projesi**, ayrı tablo ve Storage alanları kullanılacak.
- Kullanıcı doğrulaması Supabase Auth, yetki denetimi veritabanında RLS ile yapılacak.
- Operatör bildirimleri, arıza ve bakım işleri, kalite, İSG, öneri, vardiya, planlar ve raporlar iki cihazdan aynı verilere erişebilecek.
- Fotoğraflar için özel Storage alanı, yedekleme ve temizleme protokolü uygulanacak.
- Önce V8 boş proje ve örnek kayıtlarla test edilecek; doğrulanmış yedek ve açık onay olmadan V7 veri tabanı taşınmayacak veya silinmeyecek.

## Mevcut teknik sınır

Windows V8.3 paketi yerel sunucu ve yerel dosya/veritabanı işlemleri içerir. GitHub Pages yalnızca statik dosya yayımlar; Windows çalıştırma dosyası veya yerel API uç noktaları burada çalışmaz. Bu nedenle V8.3 ZIP dosyasının yalnızca HTML parçasını Pages'e koymak, çalışan Supabase bulut sürümü oluşturmaz.

## Eksik işlem

Supabase hesabı `tpmveridepo@gmail.com` ile bağlantı kurulup yetkilendirilmediği için henüz yeni Supabase projesi, tablo, RLS, Auth ve Storage oluşturulmadı. Üretim ortamına geçiş yapılmadı.

**Güvenlik:** Bu dosyaya şifre, API service_role anahtarı veya başka gizli bilgi yazmayın.
