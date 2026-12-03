# CorelTeker

<img src="icon/icon_1024.png" width="128" alt="CorelTeker icon" align="right">

**CorelDRAW (macOS) için Windows tarzı fare davranışı.** / *Windows-style mouse behaviour for CorelDRAW on macOS.*

CorelDRAW'un Mac sürümünde tekerlek sayfayı kaydırır ve yakınlaştırmak için Command'a basmanız gerekir.
CorelTeker, sadece CorelDRAW öndeyken şunları yapar:

| Hareket | Sonuç |
| --- | --- |
| Tekerleği çevir | İmlecin olduğu yere **yakınlaştır / uzaklaştır** (tık başına tek adım) |
| Tekere basılı tut + sürükle | Sayfayı **el aracı gibi kaydır** (pan) |

Diğer uygulamalarda hiçbir şeye dokunmaz. CorelDRAW açıkken menü çubuğunda küçük bir fare simgesi görünür; oradan her iki özelliği ayrı ayrı kapatabilir veya programdan çıkabilirsiniz.

*While CorelDRAW is frontmost: the wheel zooms at the cursor (one step per notch) and holding the wheel button while dragging pans the canvas. Other apps are untouched.*

## Kurulum

1. [Releases](../../releases) sayfasından en son `CorelTeker-*-macos.zip` dosyasını indirin ve açın.
2. `CorelTeker.app` dosyasını `~/Applications` (veya `Uygulamalar`) klasörüne taşıyın.
3. İlk açılışta macOS uyarı verirse: uygulamaya **sağ tıklayıp Aç**'ı seçin. Olmazsa Terminal'de:
   ```bash
   xattr -cr ~/Applications/CorelTeker.app
   ```
4. **Sistem Ayarları → Gizlilik ve Güvenlik → Erişilebilirlik** bölümünde CorelTeker'i açın. Tekerlek olaylarını okuyup değiştirebilmesi için bu izin gerekli.

> Uygulama Apple tarafından notarize edilmemiş, ad-hoc imzalıdır. Her yeni sürümde Erişilebilirlik iznini bir kez yeniden vermeniz gerekebilir.

### Bilgisayar açılınca otomatik başlasın

Uygulamayı `~/Applications` içine koyduktan sonra repo klasöründe:

```bash
./install-autostart.sh
```

Program arka planda sessizce başlar, simgesi sadece CorelDRAW açıkken görünür.

### Kaldırma

```bash
./uninstall.sh
```

Uygulamayı, otomatik başlatmayı ve verilen izni siler.

## Kaynaktan derleme

Xcode komut satırı araçları (`xcode-select --install`) yeterli.

```bash
./build.sh                 # ~/Applications/CorelTeker.app olarak kurar
UNIVERSAL=1 ./build.sh     # Apple Silicon + Intel
```

Ortam değişkenleri: `BUNDLE_ID`, `VERSION`, `OUT_DIR`, `UNIVERSAL`, `SIGN_IDENTITY`.
Bilgisayarınızda "Apple Development" imza sertifikası varsa onunla imzalanır; böylece yeniden derlediğinizde Erişilebilirlik izni korunur. Yoksa ad-hoc imza kullanılır.

## Sürüm yayınlama

`v` ile başlayan bir etiket göndermek yeterli; GitHub Actions evrensel (arm64 + x86_64) derleme yapıp release oluşturur:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Notlar

- Logitech gibi fare yazılımları (Logi Options+) tekerleği "yumuşak kaydırma" ile piksel bazlı olay olarak gönderebilir. CorelTeker bu olayları tık başına tek yakınlaştırma adımına çevirir.
- Sadece `com.corel.coreldrawsuite*.coreldraw` paket kimlikli uygulama öndeyken çalışır.
- Tekere basarken ve bıraktıktan sonraki 0,5 sn tekerlek dönmesi yok sayılır; böylece pan sırasında kazara zoom olmaz.
- Uygulama hiçbir veri toplamaz, ağa bağlanmaz.

## Lisans

[MIT](LICENSE)
