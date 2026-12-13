# TPM Bakım Modülü V8 — Bulut durum raporu

**Proje:** 2tpmveridepo  
**Supabase referansı:** zqqhnuxjwikkyslxvqvh  
**Supabase hesabı:** tpmveridepo@gmail.com  
**GitHub:** tpmveri/tpm-makine-bakim  
**Web arayüzü (V8 bağımsız yol):** https://tpmveri.github.io/tpm-makine-bakim/v8/

## Kurulanlar — 13 Aralık 2026

- Supabase projesine bağlanıldı; PostgreSQL ACTIVE_HEALTHY.
- public.tpm_profiles: kişisel profiller, aktiflik, rol ve bölüm.
- public.tpm_machines: makine kayıtları.
- public.tpm_faults: arıza kayıtları.
- public.tpm_time_entries: kişi bazlı START / STOP süreleri.
- public.tpm_requests: iş talebi, İSG, kalite, öneri.
- storage.buckets: tpm-v8-files özel dosya alanı (15 MB, JPEG/PNG/WebP/PDF).
- Tamamı açık RLS ve 15 erişim politikası.
- Kontrol sonucunda güvenlik/performans/sağlık uyarısı yok.
- GitHub main dalına yalnızca **v8/index.html** eklendi; canlı V7 kök index.html değişmedi.
- Hazırlık dalına iki veritabanı migrasyonu ve arayüz kodu kaydedildi.

## İlk kullanım

1. V8 sayfasını açın, **tpmveridepo@gmail.com** e-posta adresi ve TPM için belirleyeceğiniz kişisel şifreyle **İlk Kayıt / Hesap Oluştur** işlemini yapın.
2. Supabase Auth e-posta doğrulaması isterse gelen e-postayı doğrulayın.
3. Bu adrese ait doğrulanmış kullanıcı hesabı otomatik aktif **Yönetici** olur.
4. Diğer personel kendi e-postasıyla hesap açar; yönetici Personel Yönetimi ekranından ad, bölüm, rol, aktiflik tanımlar.

## Sınırlar

Bu, V8'in Supabase ile çalışan **ilk bulut çekirdek sürümüdür**. Önceki Windows V8.3 paketinin ve dev HTML'nin tüm özellikleri henüz bu portala taşınmadı (yıllık plan, vardiya, zengin raporlar, gelişmiş grafikler, offline kuyruk). Üretim ortamında kullanılmadan önce gerçek tarayıcıda ilk yönetici hesabı ve bütün rol bazlı kayıt akışları uçtan uca denenmelidir.

GitHub Pages yayınının canlı HTTP üzerinden erişimi bu oturumda henüz kesin doğrulanamadı; GitHub depodaki yayın dosyasının varlığı doğrulandı.

**Gizli anahtarlar GitHub'a konmaz.** Tarayıcıda yalnızca public Supabase publishable key bulunur. V7 veritabanına taşıma, silme ve yapılandırma değişikliği yapılmadı.
