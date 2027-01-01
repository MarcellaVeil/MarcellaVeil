# Panduan Keystore Resmi MarcellaVeil 1.0.0

Keystore adalah stempel resmi aplikasimu. Sekali dibuat, dipakai selamanya:
semua update sesudah 1.0.0 bisa langsung ditimpa tanpa hapus-install, dan
data akun tetap aman. Kalau file keystore atau kata sandinya hilang, jalur
update itu putus — jadi simpan baik-baik dan jangan dibagikan ke siapa pun,
termasuk ke Inces. Kata sandi kamu buat dan masukkan sendiri.

## Langkah 1 — Buat kata sandi di GitHub Secrets

1. Buka https://github.com/MarcellaVeil/MarcellaVeil
2. Ketuk **Settings** → **Secrets and variables** → **Actions**.
3. Ketuk **New repository secret**.
4. Name: `ANDROID_KEYSTORE_PASSWORD`
5. Secret: kata sandi buatanmu sendiri, minimal 12 karakter, campuran huruf
   dan angka. Catat di tempat aman (misalnya aplikasi catatan terkunci).
   Kata sandi ini tidak bisa dilihat lagi sesudah disimpan.
6. Ketuk **Add secret**.

## Langkah 2 — Jalankan workflow pembuat keystore (sekali saja)

1. Buka tab **Actions** di repo yang sama.
2. Pilih workflow **Generate Keystore Resmi (sekali jalan)** di sebelah kiri.
3. Ketuk **Run workflow**, ketik `BUAT` pada kolom konfirmasi, lalu
   **Run workflow** lagi.
4. Tunggu sampai tanda centang hijau (sekitar 1 menit).

## Langkah 3 — Unduh dan simpan backup

1. Buka run yang baru selesai, gulir ke bawah ke bagian **Artifacts**.
2. Unduh **marcellaveil-keystore-backup** (hanya tersedia 1 hari).
3. Buka zip-nya dengan kata sandi dari Langkah 1. Isinya dua file:
   `marcellaveil.keystore` dan `keystore-base64.txt`.
4. Simpan `marcellaveil.keystore` di tempat aman, misalnya Google Drive
   pribadi. Ini backup stempel resmimu. Jangan kirim ke siapa pun.

## Langkah 4 — Pasang tiga secret sisanya

Di **Settings → Secrets and variables → Actions**, tambahkan:

| Name | Isi |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Salin seluruh isi `keystore-base64.txt` (satu baris panjang), tempel apa adanya |
| `ANDROID_KEY_ALIAS` | `marcellaveil` |
| `ANDROID_KEY_PASSWORD` | Kata sandi yang sama dengan Langkah 1 |

Sesudah ini ada empat secret: `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.

## Langkah 5 — Build rilis 1.0.0 resmi

1. Tab **Actions** → workflow **Build APK MarcellaVeil** → **Run workflow**.
2. Tunggu selesai. Ringkasan run harus bertuliskan
   "APK bertanda tangan RESMI". Kalau masih "BELUM bertanda tangan resmi",
   berarti ada secret yang belum lengkap — periksa lagi Langkah 4.
3. APK resmi terbit di halaman **Releases** sebagai **MarcellaVeil 1.0.0**.

## Langkah 6 — Install 1.0.0 (satu kali hapus-install terakhir)

Versi debug lama tanda tangannya beda, jadi khusus pindah ke 1.0.0 ini:

1. Hapus aplikasi MarcellaVeil lama dari HP.
2. Install APK 1.0.0 dari halaman Releases.
3. Masukkan lagi akun-akunmu. Ini terakhir kalinya login ulang karena
   ganti tanda tangan — update sesudah ini tinggal timpa, data aman.

## Aturan keamanan

- Jangan pernah mengirim kata sandi atau file keystore lewat chat.
- Jangan menjalankan workflow Generate Keystore lagi sesudah berhasil;
  workflow-nya memang menolak bila keystore resmi sudah terpasang.
- Build APK sekarang manual (tombol Run workflow), tidak otomatis tiap
  perubahan kode, supaya rilis resmi tidak jalan sebelum secret siap.
