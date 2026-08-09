# KeiBridge — Product Requirements Document

> **Product Requirements Document (PRD)**
> **Project:** KeiBridge
> **Version:** 1.0.0
> **Status:** Planned / Development
> **Platform:** Windows
> **Framework:** .NET 8
> **UI:** WPF
> **Language:** C#
> **Primary Backend:** Android Debug Bridge (ADB)

---

# 1. Overview

## 1.1 Product Name

**KeiBridge**

## 1.2 Product Type

KeiBridge adalah aplikasi desktop Windows untuk mengelola, mengeksplorasi, dan berinteraksi dengan perangkat Android melalui **Android Debug Bridge (ADB)** menggunakan antarmuka grafis.

KeiBridge bertujuan menjadi alternatif GUI terhadap penggunaan `adb.exe` secara langsung melalui Command Prompt atau PowerShell.

Alih-alih pengguna harus mengingat dan menjalankan banyak perintah ADB secara manual, KeiBridge menyediakan abstraksi dalam bentuk:

* Device Manager
* Device Information
* Android File Explorer
* File Transfer
* ADB Command Execution
* Connection Management
* Operation Logging
* Error Handling
* Device Services

---

# 2. Problem Statement

Pengelolaan perangkat Android melalui ADB sangat powerful, tetapi penggunaan ADB secara manual memiliki beberapa masalah.

### Masalah utama

1. Pengguna harus mengingat syntax ADB.
2. Informasi perangkat biasanya ditampilkan dalam format CLI.
3. Transfer file membutuhkan command manual.
4. Eksplorasi filesystem Android melalui ADB kurang nyaman.
5. Pengelolaan banyak perangkat lebih sulit dilakukan melalui CLI.
6. Error ADB sering kali tidak memiliki penjelasan yang ramah pengguna.
7. Pengguna harus berpindah antara beberapa command untuk melakukan satu workflow.
8. Tidak tersedia satu antarmuka terpadu untuk berbagai operasi Android development/modding.

KeiBridge menyelesaikan masalah tersebut dengan menyediakan GUI yang mengabstraksikan operasi ADB tanpa menghilangkan akses ke fungsi ADB tingkat lanjut.

---

# 3. Product Vision

> **"A simple, powerful and extensible Android bridge for Windows."**

KeiBridge dirancang sebagai sebuah **Android Device Management Toolkit** yang:

* mudah digunakan,
* ringan,
* modular,
* extensible,
* developer-friendly,
* modding-friendly,
* dan tetap memberikan akses ke kemampuan ADB tingkat lanjut.

---

# 4. Goals

## 4.1 Primary Goals

KeiBridge harus mampu:

* mendeteksi perangkat Android yang terhubung;
* menampilkan informasi perangkat;
* mengelola koneksi ADB;
* menjalankan operasi ADB;
* menjelajahi filesystem perangkat;
* melakukan upload file;
* melakukan download file;
* menghapus file;
* membuat folder;
* mengelola beberapa perangkat;
* menampilkan status operasi;
* memberikan error message yang jelas;
* menyediakan logging internal;
* memisahkan UI dari business logic.

---

# 5. Non-Goals

Versi awal KeiBridge **tidak bertujuan** menjadi:

* Android emulator;
* Android virtualization layer;
* custom recovery;
* ROM builder;
* firmware flashing suite penuh;
* bootloader exploit framework;
* root framework;
* replacement untuk Android Studio;
* replacement untuk Fastboot tools secara penuh.

Integrasi Fastboot dapat dipertimbangkan pada fase berikutnya, tetapi bukan dependency utama MVP.

---

# 6. Target Users

## 6.1 Android Developer

Membutuhkan akses cepat ke:

* device information;
* ADB shell;
* file transfer;
* application management;
* debugging.

## 6.2 Android Modder

Membutuhkan:

* file explorer;
* push/pull;
* shell;
* device information;
* log;
* akses filesystem.

## 6.3 Power User

Pengguna yang sering menghubungkan perangkat Android ke PC dan ingin mengurangi penggunaan command line.

## 6.4 Beginner

Pengguna yang belum familiar dengan ADB tetapi membutuhkan operasi dasar seperti:

* melihat device;
* mengambil file;
* mengirim file;
* menjalankan operasi sederhana.

---

# 7. Product Principles

## 7.1 GUI First

Operasi umum harus dapat dilakukan tanpa mengetik command.

## 7.2 CLI Capability Must Remain

GUI tidak boleh membatasi pengguna advanced.

KeiBridge tetap menyediakan ADB command execution untuk operasi yang belum memiliki GUI.

## 7.3 Core Must Be UI Independent

Business logic tidak boleh bergantung pada WPF.

## 7.4 Async by Default

Operasi ADB dan file transfer harus bersifat asynchronous agar UI tidak freeze.

## 7.5 Fail Gracefully

Kegagalan koneksi, timeout, device offline, permission denied, dan error ADB harus ditangani dengan jelas.

## 7.6 Modular

Setiap subsystem harus dapat dikembangkan secara independen.

---

# 8. Technical Stack

## 8.1 Language

```text
C#
```

## 8.2 Runtime

```text
.NET 8
```

## 8.3 UI Framework

```text
WPF
```

## 8.4 Architecture

```text
Layered Architecture
+
MVVM
+
Service-oriented Core
```

## 8.5 Android Communication

Primary:

```text
ADB
```

ADB dapat diakses melalui:

1. bundled `platform-tools`;
2. system ADB;
3. abstraction layer di dalam Core.

Implementasi komunikasi harus diisolasi sehingga backend ADB dapat diganti atau diperluas tanpa mengubah UI.

---

# 9. High-Level Architecture

```text
┌────────────────────────────────────────────┐
│                KeiBridge.UI                │
│                    WPF                     │
│                                            │
│  Views                                      │
│  ViewModels                                 │
│  Navigation                                 │
│  Dialogs                                    │
│  UI Services                                │
└───────────────────┬────────────────────────┘
                    │
                    │ Interfaces / Services
                    ▼
┌────────────────────────────────────────────┐
│               KeiBridge.Core               │
│                                            │
│  ADB                                       │
│  Device                                    │
│  Explorer                                  │
│  Transfer                                  │
│  Models                                    │
│  Services                                  │
│  Helpers                                   │
│  Logger                                    │
│  Exceptions                                │
└───────────────────┬────────────────────────┘
                    │
                    ▼
┌────────────────────────────────────────────┐
│                 ADB Layer                  │
│                                            │
│               adb.exe                     │
│                                            │
│            Android Device                  │
└────────────────────────────────────────────┘
```

---

# 10. Solution Structure

Struktur project utama:

```text
KeiBridge/
│
├── KeiBridge.sln
│
├── KeiBridge.Core/
│   ├── ADB/
│   ├── Device/
│   ├── Explorer/
│   ├── Transfer/
│   ├── Models/
│   ├── Services/
│   ├── Helpers/
│   ├── Logger/
│   └── Exceptions/
│
├── KeiBridge.UI/
│   ├── Views/
│   ├── ViewModels/
│   ├── Services/
│   ├── Resources/
│   ├── Converters/
│   ├── Styles/
│   └── Themes/
│
├── platform-tools/
│   ├── adb.exe
│   ├── AdbWinApi.dll
│   └── AdbWinUsbApi.dll
│
├── Data/
│
├── Resources/
│
├── Docs/
│
├── .gitignore
├── LICENSE
└── README.md
```

---

# 11. Project Responsibilities

## 11.1 KeiBridge.Core

Core bertanggung jawab atas seluruh application/business logic.

Core **tidak boleh mengetahui WPF**.

Core menangani:

* ADB communication;
* device detection;
* device information;
* filesystem;
* transfer;
* operation management;
* logging;
* exceptions;
* service abstraction;
* data models.

---

## 11.2 KeiBridge.UI

UI bertanggung jawab terhadap:

* WPF;
* visual interface;
* navigation;
* user interaction;
* dialogs;
* notifications;
* themes;
* ViewModels;
* binding;
* presentation state.

UI menggunakan Core, bukan sebaliknya.

---

# 12. Core Modules

## 12.1 ADB Module

### Responsibility

Mengelola komunikasi antara KeiBridge dan ADB.

### Requirements

Harus menyediakan:

* ADB executable detection;
* ADB version detection;
* start ADB server;
* stop ADB server;
* restart ADB server;
* execute ADB command;
* execute shell command;
* command timeout;
* cancellation;
* stdout capture;
* stderr capture;
* exit code handling.

### Example abstraction

```csharp
public interface IAdbClient
{
    Task<AdbResult> ExecuteAsync(
        string arguments,
        CancellationToken cancellationToken = default);

    Task<AdbResult> ShellAsync(
        string deviceId,
        string command,
        CancellationToken cancellationToken = default);
}
```

---

# 13. Device Module

## 13.1 Purpose

Mengelola Android device yang terhubung.

## 13.2 Device Detection

KeiBridge harus dapat mendeteksi:

```text
USB Device
Wireless ADB Device
Emulator
Offline Device
Unauthorized Device
```

## 13.3 Device Status

Minimal status:

```text
Connected
Offline
Unauthorized
Connecting
Disconnected
Unknown
```

## 13.4 Device Information

KeiBridge harus dapat mengambil informasi seperti:

```text
Device ID
Manufacturer
Model
Android Version
SDK Version
Build ID
Build Fingerprint
CPU Architecture
Serial Number
Battery Level
Battery Status
Screen Resolution
Display Density
Storage Information
RAM Information
```

Tidak semua informasi harus tersedia pada semua perangkat.

Jika informasi gagal diperoleh, UI harus menampilkan:

```text
Unknown
```

bukan menyebabkan seluruh device profile gagal.

---

# 14. Device Manager

Device Manager merupakan bagian utama aplikasi.

## Requirements

User dapat:

* melihat semua device;
* memilih device;
* refresh device;
* reconnect device;
* disconnect device;
* melihat status;
* membuka device;
* melihat detail device.

## Device Card

Contoh:

```text
┌──────────────────────────────────────┐
│ Redmi Note 8                         │
│ Xiaomi                               │
│ Android 11                           │
│                                      │
│ ● Connected                          │
│                                      │
│ USB                                  │
└──────────────────────────────────────┘
```

---

# 15. Device Selection

Semua operasi device-specific harus memiliki active device.

Contoh:

```text
Active Device
    ↓
Redmi Note 8
    ↓
Explorer
    ↓
/sdcard/
```

Jika tidak ada device:

```text
No device selected
```

Operation tidak boleh dijalankan.

---

# 16. Android File Explorer

## 16.1 Purpose

Memberikan filesystem explorer untuk perangkat Android melalui ADB.

## 16.2 Supported Operations

Minimal:

* browse directory;
* open directory;
* go back;
* go forward;
* go to parent;
* refresh;
* create folder;
* delete;
* rename;
* pull;
* push;
* copy;
* move;
* file information.

---

# 17. File Explorer UI

Konsep:

```text
┌────────────────────────────────────────────┐
│ ←  ↑  ⟳    /sdcard/                       │
├────────────────────────────────────────────┤
│ Name              Type        Size         │
├────────────────────────────────────────────┤
│ 📁 Android                    Folder       │
│ 📁 DCIM                       Folder       │
│ 📁 Download                   Folder       │
│ 📁 Pictures                   Folder       │
│ 📄 example.txt                12 KB        │
└────────────────────────────────────────────┘
```

---

# 18. File Transfer

## 18.1 Push

PC → Android

```text
PC File
   ↓
ADB Push
   ↓
Android
```

## 18.2 Pull

Android → PC

```text
Android File
   ↓
ADB Pull
   ↓
PC
```

## 18.3 Requirements

Transfer system harus menyediakan:

* progress;
* current file;
* transferred bytes;
* total bytes;
* speed;
* estimated remaining time;
* cancellation;
* error reporting.

---

# 19. Transfer Queue

Transfer tidak harus langsung dieksekusi satu per satu.

Sistem harus dirancang agar nantinya dapat mendukung:

```text
Transfer Queue
```

Contoh:

```text
1. photo.jpg        100%
2. video.mp4         67%
3. backup.zip         0%
4. document.pdf       0%
```

Status:

```text
Pending
Running
Completed
Failed
Cancelled
```

---

# 20. Large File Handling

File berukuran besar tidak boleh menyebabkan UI freeze.

Requirements:

* asynchronous transfer;
* streaming/progress monitoring jika backend mendukung;
* cancellation;
* exception handling;
* temporary state handling.

---

# 21. ADB Shell

KeiBridge harus menyediakan terminal sederhana untuk menjalankan command.

Contoh:

```text
$ getprop ro.product.model

Redmi Note 8
```

UI:

```text
┌─────────────────────────────────────────────┐
│ ADB Shell                                   │
├─────────────────────────────────────────────┤
│ $ getprop ro.build.version.release          │
│                                             │
│ 11                                          │
│                                             │
├─────────────────────────────────────────────┤
│ > type command...                           │
└─────────────────────────────────────────────┘
```

---

# 22. Command Execution

Selain shell, sistem dapat menyediakan command ADB tingkat rendah.

Contoh:

```text
adb devices
adb reboot
adb install
adb uninstall
adb pull
adb push
adb shell
```

Namun command yang berpotensi destruktif harus diperlakukan dengan hati-hati.

---

# 23. Command Result Model

Semua command execution sebaiknya menghasilkan model terstruktur:

```csharp
public class AdbResult
{
    public int ExitCode { get; init; }

    public string StandardOutput { get; init; }

    public string StandardError { get; init; }

    public bool IsSuccess { get; init; }

    public TimeSpan Duration { get; init; }
}
```

---

# 24. Services

Service layer bertanggung jawab mengorkestrasi operasi Core.

Contoh:

```text
DeviceService
ExplorerService
TransferService
AdbService
ConnectionService
```

---

# 25. DeviceService

Responsibility:

* enumerate devices;
* refresh;
* select device;
* retrieve device info;
* monitor connection state.

Interface:

```csharp
public interface IDeviceService
{
    Task<IReadOnlyList<Device>> GetDevicesAsync();

    Task<DeviceInfo> GetDeviceInfoAsync(
        string deviceId,
        CancellationToken cancellationToken = default);
}
```

---

# 26. ExplorerService

Responsibility:

* list directory;
* create directory;
* delete;
* rename;
* stat;
* path navigation.

Contoh:

```csharp
public interface IExplorerService
{
    Task<IReadOnlyList<FileEntry>> ListAsync(
        string deviceId,
        string path,
        CancellationToken cancellationToken = default);
}
```

---

# 27. TransferService

Responsibility:

* push;
* pull;
* transfer queue;
* progress;
* cancellation;
* transfer state.

Contoh:

```csharp
public interface ITransferService
{
    Task<TransferResult> PushAsync(...);

    Task<TransferResult> PullAsync(...);

    Task CancelAsync(...);
}
```

---

# 28. Models

Model utama:

```text
Device
DeviceInfo
DeviceStatus
FileEntry
DirectoryEntry
TransferTask
TransferProgress
AdbResult
AdbCommand
OperationResult
```

---

# 29. FileEntry

Contoh:

```csharp
public class FileEntry
{
    public string Name { get; init; }

    public string FullPath { get; init; }

    public FileEntryType Type { get; init; }

    public long? Size { get; init; }

    public DateTimeOffset? ModifiedTime { get; init; }

    public bool IsDirectory { get; init; }
}
```

---

# 30. Logging

KeiBridge harus mempunyai centralized logger.

## Log Levels

```text
Trace
Debug
Info
Warning
Error
Critical
```

## Log Information

Log dapat mencatat:

* application startup;
* ADB detection;
* device connection;
* device disconnection;
* command execution;
* transfer start;
* transfer completion;
* exceptions.

Sensitive information tidak boleh dicatat secara sembarangan.

---

# 31. Logger Architecture

```text
Application
    │
    ▼
ILogger
    │
    ├── Console Logger
    ├── File Logger
    └── Debug Logger
```

UI tidak boleh membuat mekanisme logging sendiri.

---

# 32. Exceptions

Custom exception diperlukan agar error Core dapat dibedakan.

Contoh:

```text
KeiBridgeException
├── AdbException
├── AdbNotFoundException
├── DeviceException
├── DeviceOfflineException
├── DeviceUnauthorizedException
├── TransferException
├── ExplorerException
└── OperationCancelledException
```

---

# 33. Error Handling

Error harus dipisahkan menjadi:

### User Error

Contoh:

```text
No device selected.
```

### Connection Error

```text
Device is offline.
```

### ADB Error

```text
ADB executable could not be started.
```

### Permission Error

```text
Permission denied.
```

### Operation Error

```text
Unable to copy file.
```

### Unknown Error

```text
An unexpected error occurred.
```

---

# 34. UI Architecture

KeiBridge.UI menggunakan pola:

```text
MVVM
```

Struktur:

```text
Views
    ↓
ViewModels
    ↓
Services / Core
```

View tidak boleh berisi business logic kompleks.

---

# 35. Main Window

Main Window menjadi shell aplikasi.

Konsep:

```text
┌───────────────────────────────────────────────────┐
│ KeiBridge                                  — □ × │
├───────────────────────────────────────────────────┤
│ Devices │ Explorer │ Transfer │ Shell │ Settings │
├─────────┴─────────────────────────────────────────┤
│                                                   │
│                Active View                        │
│                                                   │
│                                                   │
└───────────────────────────────────────────────────┘
```

---

# 36. Navigation

Minimal navigation:

```text
Dashboard
Devices
Explorer
Transfer
Shell
Logs
Settings
```

Navigation harus modular sehingga halaman baru dapat ditambahkan tanpa mengubah arsitektur utama.

---

# 37. Dashboard

Dashboard menampilkan:

* jumlah device;
* active device;
* connection status;
* Android version;
* recent operations;
* transfer status.

Contoh:

```text
Connected Devices
        2

Active Device
Redmi Note 8

Android
11

ADB
Connected
```

---

# 38. Devices Page

Fitur:

* device list;
* device cards;
* refresh;
* connection state;
* select device;
* device detail.

---

# 39. Explorer Page

Fitur:

* path bar;
* directory navigation;
* file list;
* context menu;
* upload;
* download;
* delete;
* rename;
* create folder.

---

# 40. Transfer Page

Menampilkan seluruh transfer.

```text
Transfers

photo.jpg
████████████████████ 100%

video.mp4
██████████░░░░░░░░░░  52%

backup.zip
Waiting...
```

---

# 41. Shell Page

Fitur:

* command input;
* output;
* command history;
* clear output;
* copy output;
* stop running command.

---

# 42. Logs Page

Menampilkan application logs.

Filter:

```text
All
Debug
Info
Warning
Error
Critical
```

Fitur:

* search;
* clear;
* copy;
* export log.

---

# 43. Settings

Minimal:

### General

* startup behavior;
* theme;
* language.

### ADB

* bundled ADB;
* custom ADB path;
* ADB server behavior;
* command timeout.

### Explorer

* default local download directory;
* confirmation behavior.

### Logging

* log level;
* log directory;
* retention.

---

# 44. Resource Management

KeiBridge memiliki resource internal:

```text
Resources/
├── Icons/
├── Images/
├── Fonts/
└── Themes/
```

UI resource tidak boleh ditanam langsung di code-behind jika dapat dikelola sebagai WPF Resource.

---

# 45. Theme

Minimal:

```text
Light
Dark
```

Theme harus dapat diubah tanpa restart jika memungkinkan.

UI harus menggunakan centralized resource dictionary untuk:

* colors;
* typography;
* spacing;
* control styles;
* icons.

---

# 46. Responsive Behavior

Walaupun WPF merupakan desktop application, layout harus tetap usable pada:

* laptop;
* desktop;
* small window;
* high DPI display.

Jangan menggunakan fixed absolute positioning untuk layout utama.

---

# 47. Multi-Device Architecture

KeiBridge harus dirancang agar Core mampu menangani lebih dari satu device.

Contoh:

```text
Device A
Device B
Device C
```

Setiap operation harus membawa `DeviceId`.

Contoh:

```csharp
TransferAsync(
    deviceId,
    localPath,
    remotePath);
```

Jangan menggunakan global static active-device state di Core.

Active device adalah concern UI/application state.

---

# 48. Concurrency

Beberapa operation dapat berjalan bersamaan.

Contoh:

```text
Device A
 ├── Pull file
 └── Shell command

Device B
 └── Push file
```

Namun setiap device harus memiliki lifecycle dan operation state yang terisolasi.

---

# 49. Cancellation

Operation yang membutuhkan waktu lama harus mendukung:

```csharp
CancellationToken
```

Minimal:

* transfer;
* shell command;
* device information;
* explorer listing.

---

# 50. Timeout

ADB operation tidak boleh berjalan tanpa batas waktu.

Default timeout dapat dikonfigurasi.

Contoh:

```text
ADB Command Timeout
30 seconds
```

Untuk operasi transfer, timeout dapat memiliki kebijakan berbeda.

---

# 51. ADB Executable Management

KeiBridge harus mendukung bundled platform-tools.

Struktur:

```text
KeiBridge/
└── platform-tools/
    ├── adb.exe
    ├── AdbWinApi.dll
    └── AdbWinUsbApi.dll
```

Application startup harus:

1. mencari bundled ADB;
2. memvalidasi executable;
3. mendapatkan version;
4. menjalankan ADB server jika diperlukan.

---

# 52. ADB Discovery

Prioritas:

```text
1. Configured ADB
2. Bundled ADB
3. System PATH
```

Jika tidak ditemukan:

```text
ADB executable not found.
```

UI harus memberikan informasi mengenai lokasi ADB yang dicari.

---

# 53. Security Requirements

KeiBridge harus memperlakukan ADB sebagai privileged development interface.

Requirements:

* jangan menyimpan credential;
* jangan menjalankan command shell melalui `cmd.exe /c` jika tidak diperlukan;
* hindari shell injection;
* gunakan argument separation;
* validasi path;
* jangan memasukkan password/token ke log;
* jangan menampilkan data sensitif secara otomatis.

---

# 54. Command Injection Prevention

Jangan membuat:

```csharp
cmd /c adb shell "..." 
```

sebagai satu string yang tidak tervalidasi.

Lebih baik menggunakan argument yang terpisah dan process invocation yang terkontrol.

---

# 55. File Path Handling

Local path dan remote Android path harus diperlakukan berbeda.

Contoh:

```text
Local:
C:\Users\User\Downloads\file.zip

Remote:
/sdcard/Download/file.zip
```

Jangan menggunakan Windows path API untuk memproses remote Android path secara langsung.

---

# 56. Performance Requirements

## UI

UI harus tetap responsive selama:

* device scanning;
* file listing;
* transfer;
* shell command;
* log processing.

## Startup

Target:

```text
< 3 seconds
```

pada hardware normal, tidak termasuk kondisi ADB/environment yang sangat lambat.

## Memory

Application tidak boleh membaca seluruh file besar ke memory hanya untuk transfer.

---

# 57. Reliability

KeiBridge harus dapat menangani:

* device unplugged;
* device reconnect;
* ADB server restart;
* ADB process crash;
* device unauthorized;
* device offline;
* transfer cancellation;
* application shutdown saat operation berjalan.

---

# 58. Device Disconnect Handling

Jika device terputus:

```text
Active device
     ↓
Disconnected
     ↓
Cancel/stop invalid operations
     ↓
Notify UI
```

UI harus berubah menjadi:

```text
Device disconnected.
```

Tidak boleh crash.

---

# 59. Reconnection

Ketika device kembali:

```text
Disconnected
      ↓
Device detected
      ↓
Connected
      ↓
Refresh device information
```

Jika memungkinkan, active device dapat dipulihkan berdasarkan device identifier.

---

# 60. Operation State

Semua operation sebaiknya mempunyai state:

```text
Pending
Running
Completed
Failed
Cancelled
```

Model umum:

```csharp
public enum OperationStatus
{
    Pending,
    Running,
    Completed,
    Failed,
    Cancelled
}
```

---

# 61. Notifications

UI harus memberikan feedback ketika:

* device connected;
* device disconnected;
* transfer selesai;
* transfer gagal;
* command gagal;
* operation selesai.

Notifikasi tidak boleh mengganggu workflow pengguna secara berlebihan.

---

# 62. Confirmation Dialogs

Konfirmasi diperlukan untuk operation destruktif seperti:

```text
Delete
```

Contoh:

```text
Delete file?

/sdcard/Download/example.zip

[Cancel] [Delete]
```

Untuk operasi non-destruktif, hindari confirmation berlebihan.

---

# 63. Clipboard

Minimal support:

* copy shell output;
* copy file path;
* copy device information;
* copy logs.

---

# 64. Context Menu

Explorer context menu:

```text
Open
Open Folder
Copy
Move
Rename
Delete
Download
Refresh
Properties
```

Beberapa opsi hanya muncul sesuai tipe item.

---

# 65. Breadcrumb Navigation

Explorer sebaiknya menggunakan breadcrumb:

```text
/sdcard/ > Download > Files
```

User dapat mengklik segment tertentu untuk kembali.

---

# 66. Search

Explorer dapat memiliki search di fase berikutnya.

Target:

```text
Search current directory
```

Search tidak wajib untuk MVP.

---

# 67. Sorting

Explorer harus mendukung:

```text
Name
Size
Modified
Type
```

Default:

```text
Folders first
then files
```

---

# 68. Hidden Files

Explorer dapat menyediakan toggle:

```text
Show hidden files
```

Namun implementasi harus mengikuti kemampuan filesystem/ADB pada perangkat.

---

# 69. File Properties

Minimal:

```text
Name
Path
Type
Size
Permissions
Modified Time
```

Jika informasi tidak tersedia:

```text
Unknown
```

---

# 70. Testing Strategy

## 70.1 Unit Tests

Core harus memiliki unit test untuk:

* ADB result parsing;
* device parsing;
* file parsing;
* path handling;
* operation state;
* error mapping.

## 70.2 Integration Tests

Test:

* ADB connection;
* device detection;
* shell;
* file listing;
* push;
* pull.

## 70.3 UI Tests

Test:

* navigation;
* device selection;
* explorer interaction;
* transfer UI;
* error dialogs.

---

# 71. Mock ADB

Core harus dirancang agar ADB dapat dimock.

Contoh:

```text
IAdbClient
     │
     ├── RealAdbClient
     └── MockAdbClient
```

Tujuan:

* unit testing;
* development tanpa device;
* deterministic test;
* error simulation.

---

# 72. Development Order

Urutan implementasi yang direkomendasikan:

```text
1. Logger
2. Helpers
3. ADB
4. Device
5. Explorer
6. Transfer
7. Services
8. UI Models/ViewModels
9. UI Views
10. Integration
11. Testing
12. Packaging
```

---

# 73. Phase 0 — Project Foundation

### Deliverables

* solution;
* Core project;
* UI project;
* folder structure;
* dependency configuration;
* logger;
* exception hierarchy;
* basic models.

### Acceptance Criteria

```text
dotnet build
```

berhasil tanpa error.

---

# 74. Phase 1 — ADB Foundation

Implement:

* ADB discovery;
* process execution;
* ADB version;
* server start;
* server stop;
* command result;
* timeout;
* cancellation.

### Acceptance Criteria

KeiBridge dapat menjalankan:

```text
adb version
adb devices
```

melalui Core.

---

# 75. Phase 2 — Device Management

Implement:

* device parser;
* device model;
* device service;
* status;
* information.

### Acceptance Criteria

Ketika Android terhubung:

```text
Device appears in KeiBridge.
```

Ketika dicabut:

```text
Device becomes disconnected.
```

---

# 76. Phase 3 — Explorer

Implement:

* directory listing;
* navigation;
* file model;
* folder creation;
* delete;
* rename;
* properties.

### Acceptance Criteria

User dapat:

```text
Open /sdcard/
↓
Open Download/
↓
Select file
↓
View information
```

---

# 77. Phase 4 — Transfer

Implement:

* push;
* pull;
* progress;
* cancellation;
* error handling.

### Acceptance Criteria

User dapat:

```text
PC → Android
Android → PC
```

tanpa UI freeze.

---

# 78. Phase 5 — Shell

Implement:

* command input;
* command history;
* output;
* cancellation;
* clear.

### Acceptance Criteria

User dapat menjalankan:

```text
getprop
ls
pwd
```

dan melihat hasilnya.

---

# 79. Phase 6 — UI Integration

Implement:

* MainWindow;
* navigation;
* Dashboard;
* Devices;
* Explorer;
* Transfer;
* Shell;
* Logs;
* Settings.

---

# 80. Phase 7 — Polish

Implement:

* dark theme;
* icons;
* animations;
* notifications;
* better error messages;
* loading indicators;
* empty states;
* accessibility improvements.

---

# 81. MVP Scope

MVP **wajib** memiliki:

### ADB

* [x] ADB detection
* [x] ADB execution
* [x] ADB server management

### Device

* [x] Device detection
* [x] Device selection
* [x] Device information
* [x] Connection state

### Explorer

* [x] Browse
* [x] Folder navigation
* [x] File information
* [x] Create folder
* [x] Delete
* [x] Rename

### Transfer

* [x] Push
* [x] Pull
* [x] Progress
* [x] Cancellation

### Shell

* [x] Execute command
* [x] Output
* [x] History

### System

* [x] Logging
* [x] Error handling
* [x] Async operations

---

# 82. Post-MVP Features

Fitur berikut dapat ditambahkan setelah MVP stabil.

## Device Tools

* reboot;
* reboot recovery;
* reboot bootloader;
* screenshot;
* screen recording;
* install APK;
* uninstall APK;
* clear application data.

## Application Manager

```text
Installed Apps
├── Package
├── Version
├── APK path
├── Install
├── Uninstall
└── Launch
```

## Advanced Explorer

* permission editor;
* checksum;
* file search;
* multi-select;
* drag & drop;
* archive support.

## Device Tools

* logcat viewer;
* bugreport;
* battery monitor;
* CPU monitor;
* RAM monitor;
* storage analyzer.

---

# 83. Future Fastboot Integration

Fastboot dapat ditambahkan sebagai subsystem terpisah:

```text
KeiBridge.Core
├── ADB
├── Fastboot
├── Device
├── Explorer
└── Transfer
```

Fastboot **tidak boleh mengotori abstraction ADB**.

Tujuannya agar:

```text
ADB device
```

dan

```text
Fastboot device
```

memiliki lifecycle yang jelas.

---

# 84. Potential Application Manager

Versi lanjutan dapat menyediakan:

```text
Applications

Package Name
Version
Install State
System App
Enabled
```

Actions:

```text
Install APK
Uninstall
Disable
Enable
Launch
Clear Data
Extract APK
```

Fitur harus tetap bergantung pada permission yang tersedia pada device.

---

# 85. Logcat Viewer

Future module:

```text
Logcat
├── Start
├── Stop
├── Clear
├── Search
├── Filter
└── Export
```

Filter:

```text
Verbose
Debug
Info
Warning
Error
Fatal
```

---

# 86. Drag & Drop

Explorer dapat mendukung:

```text
Windows Explorer
      ↓
KeiBridge Explorer
      ↓
ADB Push
```

dan:

```text
KeiBridge Explorer
      ↓
Windows Explorer
      ↓
ADB Pull
```

Drag & drop bukan requirement MVP tetapi menjadi UX enhancement penting.

---

# 87. Keyboard Shortcuts

Target shortcuts:

```text
Ctrl + R       Refresh
Ctrl + L       Focus path
Ctrl + F       Search
Ctrl + C       Copy
Ctrl + V       Paste
Delete         Delete
F2             Rename
Backspace      Parent directory
```

---

# 88. Accessibility

UI harus memperhatikan:

* keyboard navigation;
* readable text;
* tooltip;
* accessible labels;
* high DPI;
* sufficient contrast.

---

# 89. Localization

Architecture harus memungkinkan localization.

Default:

```text
English
```

Target berikutnya:

```text
Indonesian
```

String UI tidak boleh hardcoded di View jika memungkinkan.

---

# 90. Data Directory

`Data/` digunakan untuk application data non-static.

Contoh:

```text
Data/
├── Logs/
├── Config/
├── Cache/
└── History/
```

Application harus menggunakan proper Windows application-data location untuk data runtime ketika packaging/deployment telah ditentukan.

Repository `Data/` dapat berisi placeholder atau development data, bukan data runtime pengguna.

---

# 91. Configuration

Configuration minimal:

```json
{
  "adb": {
    "path": "",
    "timeout": 30000
  },
  "logging": {
    "level": "Information"
  },
  "explorer": {
    "defaultDownloadDirectory": ""
  }
}
```

Configuration harus memiliki default yang aman.

---

# 92. Dependency Rules

## Core

Core boleh bergantung pada:

```text
.NET
ADB implementation
utility libraries
logging abstraction
```

Core **tidak boleh** bergantung pada:

```text
WPF
System.Windows
View
Window
Control
```

## UI

UI boleh bergantung pada:

```text
KeiBridge.Core
WPF
MVVM libraries
UI libraries
```

---

# 93. Dependency Direction

Wajib:

```text
KeiBridge.UI
      │
      ▼
KeiBridge.Core
```

Tidak boleh:

```text
KeiBridge.Core
      │
      ▼
KeiBridge.UI
```

---

# 94. Naming Convention

Namespace:

```csharp
KeiBridge.Core
KeiBridge.Core.ADB
KeiBridge.Core.Device
KeiBridge.Core.Explorer
KeiBridge.Core.Transfer
KeiBridge.Core.Models
KeiBridge.Core.Services
KeiBridge.Core.Helpers
KeiBridge.Core.Logger
KeiBridge.Core.Exceptions
```

UI:

```csharp
KeiBridge.UI
KeiBridge.UI.Views
KeiBridge.UI.ViewModels
KeiBridge.UI.Services
```

---

# 95. Coding Standards

Gunakan:

* nullable reference types;
* async/await;
* dependency injection jika diperlukan;
* interfaces untuk external dependencies;
* immutable models jika cocok;
* explicit error handling;
* cancellation token;
* XML documentation untuk public API.

Hindari:

* global mutable state;
* massive ViewModel;
* massive service;
* business logic di code-behind;
* blocking `.Result`;
* blocking `.Wait()`;
* `Thread.Sleep()` pada UI;
* hardcoded paths.

---

# 96. Build Requirements

Development environment:

```text
Windows
.NET 8 SDK
Visual Studio / compatible .NET IDE
Git
Android platform-tools
```

Build:

```bash
dotnet restore
dotnet build
```

Release:

```bash
dotnet publish
```

---

# 97. Packaging

Release package minimal:

```text
KeiBridge/
├── KeiBridge.exe
├── KeiBridge.Core.dll
├── dependencies...
│
├── platform-tools/
│   └── adb.exe
│
└── Resources/
```

Packaging strategy dapat berkembang menjadi installer atau portable distribution.

---

# 98. Portable Mode

Target distribution awal sebaiknya memungkinkan:

```text
Extract ZIP
↓
Run KeiBridge.exe
```

tanpa instalasi kompleks.

---

# 99. Git Strategy

Recommended branches:

```text
main
develop
feature/*
fix/*
```

Commit example:

```text
feat: add adb client
feat: add device discovery
feat: add android explorer
feat: add file transfer
fix: handle offline devices
```

---

# 100. Documentation

`Docs/` minimal:

```text
Docs/
├── architecture.md
├── adb.md
├── device.md
├── explorer.md
├── transfer.md
├── development.md
└── troubleshooting.md
```

---

# 101. README

README harus menjelaskan:

* project overview;
* screenshot;
* features;
* requirements;
* installation;
* usage;
* development;
* architecture;
* troubleshooting;
* license.

---

# 102. Acceptance Criteria

## Application

* [ ] Application launches without crash.
* [ ] Main window loads.
* [ ] Navigation works.
* [ ] Theme works.

## ADB

* [ ] ADB detected.
* [ ] ADB version displayed.
* [ ] ADB server can start.
* [ ] ADB commands execute.
* [ ] Errors are handled.

## Device

* [ ] USB device detected.
* [ ] Device status displayed.
* [ ] Device information displayed.
* [ ] Device disconnect handled.
* [ ] Device reconnect handled.

## Explorer

* [ ] Root path can be opened.
* [ ] Directory can be opened.
* [ ] Parent navigation works.
* [ ] Files displayed.
* [ ] Folder creation works.
* [ ] Rename works.
* [ ] Delete works.

## Transfer

* [ ] Push works.
* [ ] Pull works.
* [ ] Progress displayed.
* [ ] Cancellation works.
* [ ] Failure is handled.

## Shell

* [ ] Command can be executed.
* [ ] Output displayed.
* [ ] Error displayed.
* [ ] History works.
* [ ] Cancellation works.

## Logging

* [ ] Errors logged.
* [ ] Important operations logged.
* [ ] Logs can be viewed.
* [ ] Logs can be exported.

---

# 103. Definition of Done

Sebuah feature dianggap selesai apabila:

1. Implementasi berada pada module yang benar.
2. Tidak terdapat business logic di UI.
3. Operation bersifat asynchronous jika membutuhkan waktu.
4. Error ditangani.
5. Cancellation diterapkan jika relevan.
6. Logging tersedia untuk failure penting.
7. Unit test tersedia jika logic memungkinkan.
8. Tidak menyebabkan UI freeze.
9. Tidak menyebabkan memory leak yang diketahui.
10. Documentation diperbarui bila API/architecture berubah.

---

# 104. Recommended Initial Class Map

```text
KeiBridge.Core
│
├── ADB
│   ├── IAdbClient.cs
│   ├── AdbClient.cs
│   ├── AdbProcess.cs
│   ├── AdbResult.cs
│   └── AdbServer.cs
│
├── Device
│   ├── IDeviceManager.cs
│   ├── DeviceManager.cs
│   ├── DeviceParser.cs
│   └── DeviceInfoProvider.cs
│
├── Explorer
│   ├── IExplorerService.cs
│   ├── ExplorerService.cs
│   └── RemoteFileSystem.cs
│
├── Transfer
│   ├── ITransferService.cs
│   ├── TransferService.cs
│   ├── TransferQueue.cs
│   └── TransferProgress.cs
│
├── Models
│   ├── Device.cs
│   ├── DeviceInfo.cs
│   ├── FileEntry.cs
│   ├── TransferTask.cs
│   └── OperationResult.cs
│
├── Services
│   ├── DeviceService.cs
│   ├── ExplorerService.cs
│   └── ConnectionService.cs
│
├── Helpers
│   ├── PathHelper.cs
│   ├── ProcessHelper.cs
│   └── StringHelper.cs
│
├── Logger
│   ├── ILogger.cs
│   ├── Logger.cs
│   └── LogEntry.cs
│
└── Exceptions
    ├── KeiBridgeException.cs
    ├── AdbException.cs
    ├── DeviceException.cs
    └── TransferException.cs
```

---

# 105. Recommended UI Class Map

```text
KeiBridge.UI
│
├── Views
│   ├── MainWindow.xaml
│   ├── DashboardView.xaml
│   ├── DevicesView.xaml
│   ├── ExplorerView.xaml
│   ├── TransferView.xaml
│   ├── ShellView.xaml
│   ├── LogsView.xaml
│   └── SettingsView.xaml
│
├── ViewModels
│   ├── MainViewModel.cs
│   ├── DashboardViewModel.cs
│   ├── DevicesViewModel.cs
│   ├── ExplorerViewModel.cs
│   ├── TransferViewModel.cs
│   ├── ShellViewModel.cs
│   ├── LogsViewModel.cs
│   └── SettingsViewModel.cs
│
├── Services
│   ├── NavigationService.cs
│   ├── DialogService.cs
│   └── NotificationService.cs
│
└── Resources
    ├── Styles/
    ├── Themes/
    ├── Icons/
    └── Localization/
```

---

# 106. Architecture Rule Summary

KeiBridge harus mempertahankan aturan utama berikut:

```text
                    UI
                     │
                     ▼
                  ViewModel
                     │
                     ▼
                  Services
                     │
                     ▼
                    Core
                     │
          ┌──────────┼──────────┐
          ▼          ▼          ▼
         ADB      Explorer    Transfer
          │          │          │
          └──────────┼──────────┘
                     ▼
                  Android
```

UI hanya bertanggung jawab terhadap presentation.

Core bertanggung jawab terhadap logic.

ADB bertanggung jawab terhadap komunikasi Android.

---

# 107. MVP User Flow

## First Launch

```text
Launch KeiBridge
       ↓
Initialize Core
       ↓
Locate ADB
       ↓
Start/Connect ADB
       ↓
Scan Devices
       ↓
Dashboard
```

## Connect Device

```text
Android connected
       ↓
ADB detects device
       ↓
DeviceService parses device
       ↓
UI updates device list
       ↓
User selects device
```

## Browse Files

```text
Select Device
       ↓
Explorer
       ↓
/sdcard/
       ↓
Download/
       ↓
Select file
```

## Pull File

```text
Select file
       ↓
Download
       ↓
Choose local directory
       ↓
TransferService
       ↓
ADB Pull
       ↓
Progress
       ↓
Completed
```

## Push File

```text
Select local file
       ↓
Choose Android directory
       ↓
TransferService
       ↓
ADB Push
       ↓
Progress
       ↓
Completed
```

---

# 108. Future Architecture

Long-term architecture dapat berkembang menjadi:

```text
KeiBridge
│
├── Core
│   ├── ADB
│   ├── Fastboot
│   ├── Device
│   ├── Explorer
│   ├── Transfer
│   ├── Apps
│   ├── Logcat
│   └── Diagnostics
│
├── UI
│
├── Plugins
│
└── Tools
    ├── platform-tools
    └── additional tools
```

Plugin architecture dapat dipertimbangkan setelah Core stabil.

---

# 109. Success Metrics

KeiBridge dianggap berhasil apabila:

### Technical

* ADB communication stabil.
* UI tidak freeze selama operation.
* Device reconnect dapat ditangani.
* Transfer file stabil.
* Core dapat dites tanpa WPF.

### UX

* User dapat menemukan device tanpa CLI.
* User dapat membuka `/sdcard/` tanpa command.
* User dapat melakukan push/pull tanpa mengetik `adb push/pull`.
* Error dapat dipahami pengguna.

### Maintainability

* Module memiliki tanggung jawab jelas.
* UI dan Core terpisah.
* Feature baru tidak membutuhkan perubahan besar pada architecture.
* Test dapat dijalankan tanpa Android device untuk sebagian besar Core logic.

---

# 110. Final Product Definition

**KeiBridge** adalah aplikasi Windows berbasis **C#/.NET 8 + WPF** yang menyediakan GUI terpadu untuk mengelola perangkat Android melalui ADB.

Versi pertama berfokus pada empat kemampuan inti:

```text
ADB
│
├── Device Management
├── Android File Explorer
├── File Transfer
└── ADB Shell
```

Semua kemampuan tersebut berada di dalam `KeiBridge.Core`, sedangkan `KeiBridge.UI` bertanggung jawab terhadap presentation dan interaction.

Arsitektur ini memastikan KeiBridge tidak menjadi sekadar GUI wrapper untuk `adb.exe`, tetapi menjadi sebuah platform Android management yang dapat dikembangkan secara bertahap.

Prioritas pengembangan:

```text
Foundation
    ↓
ADB
    ↓
Device
    ↓
Explorer
    ↓
Transfer
    ↓
Shell
    ↓
UI Polish
    ↓
Advanced Tools
    ↓
Fastboot / Apps / Diagnostics
```

**MVP objective:**

> User dapat menghubungkan Android ke Windows, memilih perangkat, melihat informasi perangkat, menjelajah filesystem Android, melakukan push/pull file, dan menjalankan ADB shell — semuanya melalui satu aplikasi GUI tanpa UI freeze dan dengan error handling yang baik.
