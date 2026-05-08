# mgoldapi

Flutter istemcisi API adresini iki kaynaktan alir:

1. `--dart-define=MGOLD_API_BASE_URL=...`
2. Login ekranindaki `API adresi` alani

`--dart-define` verilmezse:

- Web debug calistirmada varsayilan `http://127.0.0.1:5139` kullanilir.
- Web release ve ayni origin deployment senaryosunda uygulamanin acildigi origin kullanilir.
- Desktop/mobile tarafinda varsayilan `http://127.0.0.1:5139` olur.

## Ornek Calistirma

```bash
flutter run -d chrome --dart-define=MGOLD_API_BASE_URL=https://api.ornek.com
```

veya uygulama acildiktan sonra login ekranindaki `API adresi` alanina backend
adresini girip `API adresini kaydet` butonuna basin.
