# KeiBridge (Test)

`KeiBridge` adalah sebuah file explorer untuk perangkat Android yang berjalan sepenuhnya di dalam Command Prompt (CMD) Windows. Proyek ini dibuat menggunakan skrip batch murni dan memanfaatkan ADB (Android Debug Bridge) untuk berinteraksi dengan perangkat. Tujuannya adalah menyediakan alat yang ringan dan portabel untuk menelusuri dan mengelola file di perangkat Android tanpa perlu menginstal software pihak ketiga yang berat.

## Fitur Utama

-   **Deteksi Perangkat Otomatis**: Secara otomatis mendeteksi perangkat Android yang terhubung melalui ADB.
-   **Penanganan Status Koneksi**: Memberikan notifikasi jika perangkat dalam keadaan `unauthorized`, `offline`, atau tidak terdeteksi.
-   **Informasi Perangkat**: Menampilkan nama perangkat, versi Android, dan status `root`.
-   **File Explorer**:
    -   Navigasi sistem file Android (masuk ke folder, kembali ke folder induk).
    -   Tampilan dua kolom yang efisien dengan dukungan paginasi untuk direktori yang berisi banyak file.
    -   Pilihan untuk langsung menuju path tertentu (`Go to Path`).
-   **Manajemen File**:
    -   **Pull (Tarik)**: Menyalin file atau folder dari Android ke PC. Aksi ini tersedia dari menu utama.
    -   **Push (Kirim)**: Mengirim file dari PC ke direktori yang sedang aktif di Android. Aksi ini juga tersedia dari menu utama.
    -   **Copy Path (Salin Path)**: Setelah memilih file di dalam explorer, Anda dapat menyalin path lengkap file tersebut ke clipboard.
-   **Logging**: Semua perintah dan error ADB dicatat dalam file `KeiBridge-Test.log` untuk memudahkan debugging.
-   **Antarmuka Teks**: Seluruh antarmuka pengguna (UI) dibuat dengan gaya visual berbasis teks di dalam CMD.
-   **Portabel**: Tidak memerlukan instalasi, cukup jalankan file `.bat` selama ADB sudah tersedia di sistem Anda.

## Kebutuhan Sistem

1.  **Sistem Operasi Windows**: Skrip ini dirancang untuk berjalan di lingkungan Windows Command Prompt.
2.  **ADB (Android Debug Bridge)**: Pastikan `adb.exe` sudah terinstal dan path-nya sudah ditambahkan ke dalam variabel lingkungan (System Environment Variables) `PATH`. Anda bisa mendapatkannya dengan menginstal Android SDK Platform Tools.
3.  **Perangkat Android**: Sebuah perangkat Android dengan **USB Debugging** yang sudah diaktifkan di Opsi Pengembang (Developer Options).

## Cara Penggunaan

1.  **Hubungkan Perangkat**: Sambungkan perangkat Android Anda ke PC menggunakan kabel USB. Pastikan USB Debugging sudah aktif dan Anda telah memberikan izin (authorize) pada perangkat jika diminta.
2.  **Jalankan Skrip**: Cukup klik dua kali file `KeiBridge-Test.bat` untuk menjalankannya.
3.  **Menu Utama**: Setelah perangkat terdeteksi, Anda akan disambut dengan menu utama.
    ```
    +==============================================================================+
    |  KeiBridge (Test)                                                            |
    +==============================================================================+
    |  Device : Google Pixel 4a (Android 13) [Rooted]                              |
    |  Serial : 123456789ABCDEF                                                    |
    |  Path   : /sdcard/                                                           |
    +==============================================================================+
    |  [1] Open Folder                                                             |
    |  [2] Pull File                                                               |
    |  [3] Push File                                                               |
    |  [4] Refresh                                                                 |
    |  [5] Exit                                                                    |
    +==============================================================================+

    Pilih menu:
    ```
4.  **Navigasi**:
    -   Pilih `[1] Open Folder` untuk mulai menjelajahi file.
    -   Di dalam explorer, ketik nomor item untuk masuk ke sebuah folder.
    -   Jika Anda memilih sebuah file, menu aksi file akan muncul (misalnya, untuk menyalin path).
    -   Gunakan perintah satu huruf untuk navigasi cepat di dalam explorer:
        -   `N`: Halaman berikutnya (Next).
        -   `P`: Halaman sebelumnya (Previous).
        -   `G`: Lompat ke path tertentu (Go to Path).
        -   `B`: Kembali ke folder induk (Back).
        -   `R`: Muat ulang isi folder (Refresh).
        -   `M`: Kembali ke Menu Utama.
5.  **Manajemen File**:
    -   Untuk **Pull** (mengambil file dari Android), pilih opsi `[2]` dari Menu Utama, lalu masukkan nama file/folder yang ada di path saat ini, atau masukkan path lengkapnya. File akan disimpan di direktori yang sama dengan skrip `KeiBridge-Test.bat`.
    -   Untuk **Push** (mengirim file ke Android), pilih opsi `[3]` dari Menu Utama, lalu masukkan path lengkap file di PC Anda. File akan dikirim ke path yang sedang aktif di Android.

## Lisensi

Proyek ini dilisensikan di bawah Lisensi MIT. Lihat file [LICENSE](LICENSE) untuk detail lengkapnya.