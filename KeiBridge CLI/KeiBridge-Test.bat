@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem ============================================================
rem KeiBridge (Test)
rem ADB File Explorer berbasis Windows Batch murni.
rem ============================================================

set "APP_NAME=KeiBridge (Test)"
set "CURRENT_PATH=/sdcard/"
set "LAST_GOOD_PATH=/sdcard/"
set "ADB_SERIAL="
set "ANDROID_VERSION="
set "SDK_VERSION="
set "ROOT_STATUS=Not rooted"
set "DEVICE_STATE="
set "DEVICE_NAME=Unknown Android Device"
set "FATAL_MSG="
set "PROBLEM_MSG="
set "PAGE_INDEX=0"
set "PAGE_SIZE=36"
set "PAGE_ROWS=18"
set "TMP_LIST=%TEMP%\keibridge_list_%RANDOM%%RANDOM%.tmp"
set "TMP_ERR=%TEMP%\keibridge_err_%RANDOM%%RANDOM%.tmp"
set "TMP_DEV=%TEMP%\keibridge_devices_%RANDOM%%RANDOM%.tmp"
set "LOG_FILE=%~dp0KeiBridge-Test.log"

goto :Init

rem ------------------------------------------------------------
rem Init menyiapkan CMD, log, working directory, dan ADB server.
rem ------------------------------------------------------------
:Init
cd /d "%~dp0" >nul 2>&1
cls
chcp 65001 >nul
title KeiBridge (Test)
color 0A
mode con: cols=82 lines=32 >nul 2>&1

> "%LOG_FILE%" echo KeiBridge (Test) log - %DATE% %TIME%
>> "%LOG_FILE%" echo Script: "%~f0"
>> "%LOG_FILE%" echo Workdir: "%CD%"

where adb.exe >nul 2>&1
if errorlevel 1 (
    set "FATAL_MSG=adb.exe tidak ditemukan di PATH."
    >> "%LOG_FILE%" echo ERROR: !FATAL_MSG!
    goto :FatalStartup
)

cls
call :BoxTop
call :BoxText "Starting ADB server..."
call :BoxBottom
>> "%LOG_FILE%" echo Running: adb start-server
adb start-server >> "%LOG_FILE%" 2>&1
if errorlevel 1 (
    set "FATAL_MSG=Gagal menjalankan adb start-server."
    >> "%LOG_FILE%" echo ERROR: !FATAL_MSG!
    goto :FatalStartup
)

goto :DetectDevice

rem ------------------------------------------------------------
rem DetectDevice membaca adb devices dan menangani state device.
rem ------------------------------------------------------------
:DetectDevice
set "ADB_SERIAL="
set "DEVICE_STATE="
set "DEVICE_NAME=Unknown Android Device"
set "PROBLEM_MSG="

>> "%LOG_FILE%" echo.
>> "%LOG_FILE%" echo Checking connected devices...
adb devices > "%TMP_DEV%" 2> "%TMP_ERR%"
if errorlevel 1 (
    set "PROBLEM_MSG=Gagal membaca daftar device dari ADB."
    >> "%LOG_FILE%" echo ERROR: !PROBLEM_MSG!
    if exist "%TMP_ERR%" type "%TMP_ERR%" >> "%LOG_FILE%"
    goto :DeviceProblem
)

if exist "%TMP_DEV%" type "%TMP_DEV%" >> "%LOG_FILE%"

for /f "usebackq skip=1 tokens=1,2" %%A in ("%TMP_DEV%") do (
    if not defined ADB_SERIAL (
        set "ADB_SERIAL=%%A"
        set "DEVICE_STATE=%%B"
    )
)

if not defined ADB_SERIAL (
    set "PROBLEM_MSG=Tidak ada device terhubung."
    goto :DeviceProblem
)

if /i not "!DEVICE_STATE!"=="device" (
    if /i "!DEVICE_STATE!"=="unauthorized" (
        set "PROBLEM_MSG=Unauthorized. Izinkan USB debugging di Android."
    ) else if /i "!DEVICE_STATE!"=="offline" (
        set "PROBLEM_MSG=Offline. Cabut-pasang kabel atau restart ADB."
    ) else (
        set "PROBLEM_MSG=Device state: !DEVICE_STATE!"
    )
    goto :DeviceProblem
)

call :ReadDeviceName
goto :MainMenu

rem ------------------------------------------------------------
rem DeviceProblem menampilkan masalah koneksi device dan opsi retry.
rem ------------------------------------------------------------
:DeviceProblem
cls
call :BoxTop
call :BoxText "DEVICE DETECTION"
call :BoxMid
call :BoxText "!PROBLEM_MSG!"
call :BoxText "Hubungkan device lalu pilih Retry."
call :BoxMid
call :BoxText "[R] Retry"
call :BoxText "[X] Exit"
call :BoxBottom
echo.
if exist "%TMP_ERR%" (
    for %%S in ("%TMP_ERR%") do (
        if %%~zS gtr 0 (
            echo Detail ADB:
            type "%TMP_ERR%"
            echo.
        )
    )
)
choice /c RX /n /m "Pilih: "
if errorlevel 2 goto :ExitApp
goto :DetectDevice

rem ------------------------------------------------------------
rem ReadDeviceName mengambil manufacturer dan model Android.
rem ------------------------------------------------------------
:ReadDeviceName
set "MANUFACTURER="
set "MODEL="
set "ANDROID_VERSION="
set "SDK_VERSION="

for /f "delims=" %%A in ('adb -s "!ADB_SERIAL!" shell "getprop ro.product.manufacturer && getprop ro.product.model && getprop ro.build.version.release && getprop ro.build.version.sdk"') do (
    if not defined MANUFACTURER (
        set "MANUFACTURER=%%A"
    ) else if not defined MODEL (
        set "MODEL=%%A"
    ) else if not defined ANDROID_VERSION (
        set "ANDROID_VERSION=%%A"
    ) else if not defined SDK_VERSION (
        set "SDK_VERSION=%%A"
    )
)

adb -s "!ADB_SERIAL!" shell "su -c 'echo Rooted'" 2>nul | findstr /i "Rooted" >nul && set "ROOT_STATUS=Rooted"

if not defined MANUFACTURER set "MANUFACTURER=Unknown"
if not defined MODEL set "MODEL=Device"
if not defined ANDROID_VERSION set "ANDROID_VERSION=?"

set "DEVICE_NAME=!MANUFACTURER! !MODEL! (Android !ANDROID_VERSION!)"
>> "%LOG_FILE%" echo Active device: !ADB_SERIAL! [!DEVICE_NAME!] [SDK: !SDK_VERSION!] [Root: !ROOT_STATUS!]"
exit /b 0

rem ------------------------------------------------------------
rem MainMenu menampilkan menu utama aplikasi.
rem ------------------------------------------------------------
:MainMenu
cls
call :BoxTop
call :BoxText "KeiBridge (Test)"
call :BoxMid
call :BoxText "Device : !DEVICE_NAME! [!ROOT_STATUS!]"
call :BoxText "Serial : !ADB_SERIAL!"
call :BoxText "Path   : !CURRENT_PATH!"
call :BoxMid
call :BoxText "[1] Open Folder"
call :BoxText "[2] Pull File"
call :BoxText "[3] Push File"
call :BoxText "[4] Refresh"
call :BoxText "[5] Exit"
call :BoxBottom
echo.
choice /c 12345 /n /m "Pilih menu: "
if errorlevel 5 goto :ExitApp
if errorlevel 4 goto :DetectDevice
if errorlevel 3 goto :Push
if errorlevel 2 goto :Pull
if errorlevel 1 goto :Explorer
goto :MainMenu

rem ------------------------------------------------------------
rem Explorer menampilkan isi folder Android dan menerima navigasi.
rem ------------------------------------------------------------
:Explorer
call :ListCurrentPath
if errorlevel 1 goto :MainMenu
rem if errorlevel 1 ( echo DEBUG: ListCurrentPath failed. Back to MainMenu. & pause & goto :MainMenu )

echo.
echo Ketik nomor folder atau file. N = Next, P = Prev, G = Go Path
echo B = Back, R = Refresh, M = Menu
set "USER_INPUT="
set /p "USER_INPUT=KeiBridge:!CURRENT_PATH!> "

if not defined USER_INPUT goto :Explorer
if /i "!USER_INPUT!"=="M" goto :MainMenu
if /i "!USER_INPUT!"=="R" goto :Explorer
if /i "!USER_INPUT!"=="N" (
    set /a PAGE_INDEX+=1
    goto :Explorer
)
if /i "!USER_INPUT!"=="P" (
    if !PAGE_INDEX! gtr 0 set /a PAGE_INDEX-=1
    goto :Explorer
)
if /i "!USER_INPUT!"=="G" (
    call :GoPath
    set "PAGE_INDEX=0"
    goto :Explorer
)
if /i "!USER_INPUT!"=="B" (
    call :GoParent
    set "PAGE_INDEX=0"
    goto :Explorer
)

echo(!USER_INPUT!| findstr /r "^[0-9][0-9]*$" >nul 2>&1
if errorlevel 1 (
    call :Message "Input tidak valid."
    goto :Explorer
)

set "SELECTED=!ITEM_%USER_INPUT%!"
if not defined SELECTED (
    call :Message "Nomor tidak ada di daftar."
    goto :Explorer
)

if not "!SELECTED:~-1!"=="/" (
    call :JoinRemotePath "!CURRENT_PATH!" "!SELECTED!" SELECTED_REMOTE_PATH
    call :FileActions
    goto :Explorer
)

set "FOLDER_NAME=!SELECTED:~0,-1!"
call :JoinRemotePath "!CURRENT_PATH!" "!FOLDER_NAME!" CURRENT_PATH
set "PAGE_INDEX=0"
goto :Explorer

rem ------------------------------------------------------------
rem ListCurrentPath menjalankan adb shell ls -p dan render daftar.
rem ------------------------------------------------------------
:ListCurrentPath
for /l %%N in (1,1,999) do set "ITEM_%%N="
set "ITEM_COUNT=0"
if not "!CURRENT_PATH:~0,1!"=="/" set "CURRENT_PATH=/sdcard/"

>> "%LOG_FILE%" echo.
>> "%LOG_FILE%" echo Listing: !CURRENT_PATH!
adb -s "!ADB_SERIAL!" shell ls -p "!CURRENT_PATH!" > "%TMP_LIST%" 2> "%TMP_ERR%"
if errorlevel 1 (
    call :ShowADBError "Tidak dapat membuka folder."
    goto :ListCurrentPath_Error
)

findstr /i /c:"Permission denied" "%TMP_LIST%" "%TMP_ERR%" >nul 2>&1
if not errorlevel 1 (
    call :ShowADBError "Permission denied."
    goto :ListCurrentPath_Error
)

findstr /i /c:"No such file" "%TMP_LIST%" "%TMP_ERR%" >nul 2>&1
if not errorlevel 1 (
    set "CURRENT_PATH=/sdcard/"
    set "PAGE_INDEX=0"
    call :ShowADBError "Folder tidak ada. Path dikembalikan ke /sdcard/."
    goto :ListCurrentPath_Error
)

for /f "usebackq delims=" %%I in ("%TMP_LIST%") do (
    set /a ITEM_COUNT+=1
    set "ITEM_!ITEM_COUNT!=%%I"
)

if "!ITEM_COUNT!"=="0" (
    set "PAGE_INDEX=0"
    set "MAX_PAGE=0"
) else (
    set /a "MAX_PAGE=(ITEM_COUNT-1)/PAGE_SIZE"
)
if !PAGE_INDEX! lss 0 set "PAGE_INDEX=0"
if !PAGE_INDEX! gtr !MAX_PAGE! set "PAGE_INDEX=!MAX_PAGE!"
set /a PAGE_DISPLAY=PAGE_INDEX+1
set /a TOTAL_PAGES=MAX_PAGE+1
set /a PAGE_START=PAGE_INDEX*PAGE_SIZE+1
set /a PAGE_END=PAGE_START+PAGE_SIZE-1
if !PAGE_END! gtr !ITEM_COUNT! set "PAGE_END=!ITEM_COUNT!"

cls
call :BoxTop
call :BoxText "KeiBridge Explorer"
call :BoxMid
call :BoxText "Device : !DEVICE_NAME! [!ROOT_STATUS!]"
call :BoxText "Serial : !ADB_SERIAL!"
call :BoxText "Path   : !CURRENT_PATH!"
call :BoxText "Page   : !PAGE_DISPLAY!/!TOTAL_PAGES!   Items: !ITEM_COUNT!"
call :BoxMid

if "!ITEM_COUNT!"=="0" (
    call :BoxText "(Folder kosong)"
) else (
    for /l %%R in (0,1,17) do (
        set /a LEFT_INDEX=PAGE_START+%%R
        set /a RIGHT_INDEX=PAGE_START+PAGE_ROWS+%%R
        set "LEFT_COL=                                   "
        set "RIGHT_COL=                                   "
        if !LEFT_INDEX! leq !PAGE_END! call :MakeListColumn !LEFT_INDEX! LEFT_COL
        if !RIGHT_INDEX! leq !PAGE_END! call :MakeListColumn !RIGHT_INDEX! RIGHT_COL
        set "DISPLAY_LINE=!LEFT_COL!!RIGHT_COL!"
        call :BoxVar DISPLAY_LINE
    )
)

call :BoxMid
call :BoxText "Pilih nomor folder/file"
call :BoxText "[N] Next [P] Prev [G] Go Path [B] Back [R] Refresh [M] Menu"
call :BoxBottom
set "LAST_GOOD_PATH=!CURRENT_PATH!"
exit /b 0

:ListCurrentPath_Error
set "CURRENT_PATH=!LAST_GOOD_PATH!"
>> "%LOG_FILE%" echo ERROR: ListCurrentPath failed. Returning errorlevel 1.
rem Mengembalikan errorlevel 1 ke pemanggil (:Explorer)
exit /b 1

rem ------------------------------------------------------------
rem FileActions menampilkan aksi untuk file yang dipilih di Explorer.
rem ------------------------------------------------------------
:FileActions
cls
call :BoxTop
call :BoxText "FILE SELECTED"
call :BoxMid
call :BoxText "File : !SELECTED!"
call :BoxText "Path : !SELECTED_REMOTE_PATH!"
call :BoxMid
call :BoxText "[1] Copy Path"
call :BoxText "[2] Cancel"
call :BoxBottom
echo.
choice /c 12 /n /m "Pilih aksi: "
if errorlevel 2 exit /b 0

where clip.exe >nul 2>&1
if errorlevel 1 (
    call :Message "clip.exe tidak ditemukan. Path tidak dapat disalin."
    exit /b 0
)

echo(!SELECTED_REMOTE_PATH!| clip.exe
if errorlevel 1 (
    call :Message "Gagal menyalin path ke clipboard."
) else (
    call :Message "Path berhasil disalin ke clipboard."
)
exit /b 0

rem ------------------------------------------------------------
rem Pull menyalin file/folder dari Android ke lokasi yang ditentukan.
rem ------------------------------------------------------------
:Pull
cls
call :BoxTop
call :BoxText "Pull File"
call :BoxMid
call :BoxText "Path Android: !CURRENT_PATH!"
call :BoxText "Masukkan nama file/folder atau remote path penuh."
call :BoxBottom
echo.
set "REMOTE_INPUT="
set /p "REMOTE_INPUT=Remote path: "
if not defined REMOTE_INPUT goto :MainMenu
for /f "delims=" %%A in ("!REMOTE_INPUT!") do set "REMOTE_INPUT=%%~A"

call :ResolveRemoteInput "!REMOTE_INPUT!" REMOTE_PATH

:Pull_AskDestination
cls
call :BoxTop
call :BoxText "Pull File - Pilih Lokasi Tujuan"
call :BoxMid
call :BoxText "File/Folder: !REMOTE_PATH!"
call :BoxText "Masukkan path tujuan di PC (contoh: C:\Users\YourName\Desktop)"
call :BoxBottom
echo.
set "DEST_INPUT="
set /p "DEST_INPUT=Lokasi tujuan: "
if not defined DEST_INPUT goto :Pull_AskDestination

rem Expand environment variables dan hapus trailing backslash
for /f "delims=" %%A in ("!DEST_INPUT!") do set "DEST_INPUT=%%~A"
if "!DEST_INPUT:~-1!"=="\" set "DEST_INPUT=!DEST_INPUT:~0,-1!"

rem Cek apakah path tujuan ada
if not exist "!DEST_INPUT!" (
    cls
    call :BoxTop
    call :BoxText "Pull File - Path Tidak Ada"
    call :BoxMid
    call :BoxText "Path: !DEST_INPUT!"
    call :BoxText "Path tujuan tidak ditemukan."
    call :BoxMid
    call :BoxText "[1] Coba path lain"
    call :BoxText "[2] Kembali ke Menu"
    call :BoxBottom
    echo.
    choice /c 12 /n /m "Pilih: "
    if errorlevel 2 goto :MainMenu
    goto :Pull_AskDestination
)

echo.
echo Menyalin dari Android:
echo Source: "!REMOTE_PATH!"
echo Dest  : "!DEST_INPUT!"
echo.
>> "%LOG_FILE%" echo Pull: !REMOTE_PATH! to !DEST_INPUT!
adb -s "!ADB_SERIAL!" pull "!REMOTE_PATH!" "!DEST_INPUT!" > "%TMP_LIST%" 2> "%TMP_ERR%"
if errorlevel 1 (
    call :ShowADBError "Pull gagal. Pastikan file/folder ada dan dapat diakses."
    goto :MainMenu
)

type "%TMP_LIST%"
echo.
pause
goto :MainMenu

rem ------------------------------------------------------------
rem Push menyalin file lokal ke folder Android aktif.
rem ------------------------------------------------------------
:Push
cls
call :BoxTop
call :BoxText "Push File"
call :BoxMid
call :BoxText "Tujuan Android: !CURRENT_PATH!"
call :BoxText "Masukkan path file lokal."
call :BoxBottom
echo.
set "LOCAL_FILE="
set /p "LOCAL_FILE=Local file: "
if not defined LOCAL_FILE goto :MainMenu
for /f "delims=" %%A in ("!LOCAL_FILE!") do set "LOCAL_FILE=%%~A"

if not exist "!LOCAL_FILE!" (
    call :Message "File lokal tidak ada."
    goto :MainMenu
)

echo.
echo Mengirim ke Android:
echo "!LOCAL_FILE!" -^> "!CURRENT_PATH!"
echo.
>> "%LOG_FILE%" echo Push: !LOCAL_FILE! to !CURRENT_PATH!
adb -s "!ADB_SERIAL!" push "!LOCAL_FILE!" "!CURRENT_PATH!" > "%TMP_LIST%" 2> "%TMP_ERR%"
if errorlevel 1 (
    call :ShowADBError "Push gagal. Periksa permission folder tujuan."
    goto :MainMenu
)

type "%TMP_LIST%"
echo.
pause
goto :MainMenu

rem ------------------------------------------------------------
rem GoPath mengubah folder aktif ke path Android yang diketik user.
rem ------------------------------------------------------------
:GoPath
cls
call :BoxTop
call :BoxText "Go To Android Path"
call :BoxMid
call :BoxText "Current: !CURRENT_PATH!"
call :BoxText "Contoh : /sdcard/Download atau Download"
call :BoxBottom
echo.
set "PATH_INPUT="
set /p "PATH_INPUT=Android path: "
if not defined PATH_INPUT exit /b 0
call :ResolveRemoteInput "!PATH_INPUT!" TARGET_PATH
set "CURRENT_PATH=!TARGET_PATH!"
>> "%LOG_FILE%" echo Go path: !CURRENT_PATH!
exit /b 0

rem ------------------------------------------------------------
rem ResolveRemoteInput mengubah input relatif menjadi remote path penuh.
rem ------------------------------------------------------------
:ResolveRemoteInput
set "IN_PATH=%~1"
set "FIRST_CHAR=!IN_PATH:~0,1!"
if "!FIRST_CHAR!"=="/" (
    set "%~2=!IN_PATH!"
) else (
    call :JoinRemotePath "!CURRENT_PATH!" "!IN_PATH!" %~2
)
exit /b 0

rem ------------------------------------------------------------
rem JoinRemotePath menggabungkan folder remote dan nama child.
rem ------------------------------------------------------------
:JoinRemotePath
set "BASE=%~1"
set "CHILD=%~2"
if "!BASE:~-1!"=="/" (
    set "%~3=!BASE!!CHILD!"
) else (
    set "%~3=!BASE!/!CHILD!"
)
exit /b 0

rem ------------------------------------------------------------
rem GoParent mengubah CURRENT_PATH ke parent folder.
rem ------------------------------------------------------------
:GoParent
if "!CURRENT_PATH!"=="/" exit /b 0
set "PARENT_PATH=!CURRENT_PATH!"
if "!PARENT_PATH:~-1!"=="/" set "PARENT_PATH=!PARENT_PATH:~0,-1!"
:GoParentLoop
if "!PARENT_PATH:~-1!"=="/" goto :GoParentDone
set "PARENT_PATH=!PARENT_PATH:~0,-1!"
if not defined PARENT_PATH set "PARENT_PATH=/"
goto :GoParentLoop
:GoParentDone
set "CURRENT_PATH=!PARENT_PATH!"
exit /b 0

rem ------------------------------------------------------------
rem ShowADBError menampilkan error ADB dan menyimpannya ke log.
rem ------------------------------------------------------------
:ShowADBError
cls
call :BoxTop
call :BoxText "ERROR"
call :BoxMid
call :BoxText "%~1"
call :BoxBottom
echo.
>> "%LOG_FILE%" echo ERROR: %~1
if exist "%TMP_ERR%" (
    for %%S in ("%TMP_ERR%") do (
        if %%~zS gtr 0 (
            type "%TMP_ERR%"
            type "%TMP_ERR%" >> "%LOG_FILE%"
        )
    )
)
if exist "%TMP_LIST%" (
    for %%S in ("%TMP_LIST%") do (
        if %%~zS gtr 0 (
            type "%TMP_LIST%"
            type "%TMP_LIST%" >> "%LOG_FILE%"
        )
    )
)
echo.
pause
exit /b 0

rem ------------------------------------------------------------
rem Message menampilkan pesan singkat dan kembali ke flow pemanggil.
rem ------------------------------------------------------------
:Message
echo.
call :BoxTop
call :BoxText "%~1"
call :BoxBottom
echo.
pause
exit /b 0

rem ============================================================
rem UI Functions - JANGAN JALANKAN LANGSUNG, GUNAKAN 'call'
goto :eof

rem ------------------------------------------------------------
rem BoxTop mencetak garis atas frame.
rem ------------------------------------------------------------
:BoxTop
echo +==============================================================================+
exit /b 0

rem ------------------------------------------------------------
rem BoxMid mencetak garis pemisah frame.
rem ------------------------------------------------------------
:BoxMid
echo +==============================================================================+
exit /b 0

rem ------------------------------------------------------------
rem BoxBottom mencetak garis bawah frame.
rem ------------------------------------------------------------
:BoxBottom
echo +==============================================================================+
exit /b 0

rem ------------------------------------------------------------
rem BoxText mencetak teks statis di dalam frame.
rem ------------------------------------------------------------
:BoxText
set "BOX_TEXT=%~1"
set "BOX_TEXT=!BOX_TEXT!                                                                          "
set "BOX_TEXT=!BOX_TEXT:~0,74!"
echo ^|  !BOX_TEXT!  ^|
exit /b 0

rem ------------------------------------------------------------
rem BoxVar mencetak isi variabel di dalam frame.
rem ------------------------------------------------------------
:BoxVar
set "BOX_TEXT=!%~1!"
set "BOX_TEXT=!BOX_TEXT!                                                                          "
set "BOX_TEXT=!BOX_TEXT:~0,74!"
echo ^|  !BOX_TEXT!  ^|
exit /b 0

rem ------------------------------------------------------------
rem MakeListColumn membuat satu kolom daftar selebar 35 karakter.
rem ------------------------------------------------------------
:MakeListColumn
set "ITEM_TEXT=!ITEM_%~1!"
set "COL_TEXT=[%~1] !ITEM_TEXT!"
set "COL_TEXT=!COL_TEXT:~0,34!"
set "COL_TEXT=!COL_TEXT!                                   "
set "COL_TEXT=!COL_TEXT:~0,35!"
set "%~2=!COL_TEXT!"
exit /b 0

rem ------------------------------------------------------------
rem Cleanup menghapus file sementara.
rem ------------------------------------------------------------
:Cleanup
if exist "%TMP_LIST%" del "%TMP_LIST%" >nul 2>&1
if exist "%TMP_ERR%" del "%TMP_ERR%" >nul 2>&1
if exist "%TMP_DEV%" del "%TMP_DEV%" >nul 2>&1
exit /b 0

rem ------------------------------------------------------------
rem ExitApp menutup aplikasi dengan bersih.
rem ------------------------------------------------------------
:ExitApp
call :Cleanup
cls
call :BoxTop
call :BoxText "Terima kasih telah menggunakan KeiBridge (Test)."
call :BoxBottom
echo.
endlocal
exit /b 0

rem ------------------------------------------------------------
rem FatalStartup menahan layar saat startup gagal.
rem ------------------------------------------------------------
:FatalStartup
cls
call :BoxTop
call :BoxText "ADB ERROR"
call :BoxMid
call :BoxText "!FATAL_MSG!"
call :BoxText "Install Android Platform Tools atau cek koneksi ADB."
call :BoxBottom
echo.
if exist "%LOG_FILE%" (
    echo Log:
    type "%LOG_FILE%"
    echo.
)
call :Cleanup
pause
endlocal
exit /b 1
