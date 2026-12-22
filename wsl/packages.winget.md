# Windows packages

Каталог пакетов для `winget`. **✓** — входит в основной `packages.winget.json`; **—** — опциональная установка.

```powershell
winget install --id <ID> --exact --source winget
winget install --id <ID> --exact --source msstore
```

## Winget (`winget`)

| Пакет / ID | База | Назначение |
|---|:---:|---|
| `7zip.7zip` | ✓ | Архиватор |
| `Aegisub.Aegisub` | — | Создание и правка субтитров |
| `AIMP.AIMP` | ✓ | Аудиоплеер; проверить доступность каталога |
| `AmneziaVPN.AmneziaVPN` | ✓ | VPN-клиент |
| `Audacity.Audacity` | — | Запись и редактирование аудио |
| `BleachBit.BleachBit` | — | Очистка временных файлов |
| `BlenderFoundation.Blender` | — | 3D-моделирование, анимация и рендеринг |
| `CrystalDewWorld.CrystalDiskInfo` | — | SMART, температура и состояние дисков |
| `CrystalDewWorld.CrystalDiskMark` | — | Тест скорости накопителей |
| `Cryptomator.Cryptomator` | ✓ | Шифрование файлов и виртуальные диски |
| `DBeaver.DBeaver.Community` | — | GUI-клиент баз данных |
| `Discord.Discord` | — | Голосовые и текстовые чаты |
| `DiskInternals.LinuxReader` | — | Чтение Linux-файловых систем из Windows |
| `Docker.DockerDesktop` | ✓ | Контейнеры Docker и интеграция WSL |
| `EpicGames.EpicGamesLauncher` | — | Игровой лаунчер; вариант из winget |
| `FastStone.Viewer` | ✓ | Просмотр и обработка изображений |
| `Geeks3D.FurMark` | — | Стресс-тест GPU |
| `GIMP.GIMP.3` | — | Растровый графический редактор |
| `Git.Git` | ✓ | Git для Windows, Git Bash |
| `Google.Chrome.EXE` | ✓ | Веб-браузер |
| `Google.PlatformTools` | — | ADB и Fastboot для Android |
| `Klocman.BulkCrapUninstaller` | ✓ | Массовое удаление программ |
| `Microsoft.VisualStudioCode` | — | Редактор кода; вариант из winget |
| `Mozilla.Firefox` | — | Альтернативный веб-браузер |
| `mpv.net` | ✓ | Видеоплеер на базе mpv |
| `Obsidian.Obsidian` | — | Локальные Markdown-заметки |
| `OpenJS.NodeJS` | — | JavaScript runtime и npm |
| `OpenVPNTechnologies.OpenVPNConnect` | — | OpenVPN-клиент; вариант из winget |
| `PuTTY.PuTTY` | — | SSH, Telnet и последовательный порт |
| `qBittorrent.qBittorrent` | ✓ | BitTorrent-клиент |
| `REALiX.HWiNFO` | — | Диагностика железа и датчики |
| `ShareX.ShareX` | — | Скриншоты и запись экрана; вариант из winget |
| `Skillbrains.Lightshot` | — | Скриншоты; альтернатива ShareX |
| `Tailscale.Tailscale` | ✓ | Приватная mesh VPN |
| `Telegram.TelegramDesktop` | — | Мессенджер; вариант из winget |
| `Valve.Steam` | ✓ | Игровая платформа |
| `WinSCP.WinSCP` | — | GUI-клиент SFTP, SCP и FTP |

## Microsoft Store (`msstore`)

| Приложение | ID | База | Назначение |
|---|---|:---:|---|
| AIMP | `9PCLLLH15SMT` | — | Устаревшая Store-версия; не рекомендована |
| AV1 Video Extension | `9MVZQVXJBQ9V` | ✓ | Системная поддержка видео AV1 |
| EarTrumpet | `9NBLGGH516XP` | — | Микшер громкости приложений |
| Epic Games Store | `XP99VR1BPSBQJ2` | ✓ | Игровой лаунчер |
| HEIF Image Extension | `9PMMSR1CGPWG` | — | Системная поддержка HEIF/HEIC |
| Microsoft PowerToys | `XP89DCGQ3K6VLD` | — | PowerRename, FancyZones и утилиты Windows |
| Microsoft To Do | `9NBLGGH5R558` | — | Задачи и напоминания |
| NanaZip | `9N8G7TSCL18R` | — | Форк 7-Zip с интеграцией Windows 11 |
| OpenVPN Connect | `XPDLGW32HHRB5P` | ✓ | OpenVPN-клиент |
| QuickLook | `9NV4BS3L1H4S` | — | Предпросмотр файлов по пробелу |
| Raw Image Extension | `9NCTDW2W1BH8` | — | Системный просмотр RAW-фотографий |
| ShareX | `9NBLGGH4Z1SP` | ✓ | Скриншоты, запись экрана, автоматизация |
| Telegram Desktop | `9NZTWSQNTD0S` | ✓ | Мессенджер |
| Visual Studio Code | `XP9KHM4BK9FZ7Q` | ✓ | Редактор кода |
| Windows HDR Calibration | `9N7F2SM5D1LR` | — | Калибровка HDR-дисплея |
| Windows Terminal | `9N0DX20HK701` | — | Терминал PowerShell, WSL и других оболочек |

## Примечания

- Основной манифест остаётся источником истины для автоматической установки; этот каталог — справочник всех вариантов.
- Epic, OpenVPN Connect, ShareX, Telegram и VS Code входят в базу через Store. Альтернативные пакеты из `winget` сохранены в каталоге; устанавливать обе версии одновременно не требуется.
- Store автоматически обновляет пакетированные приложения, но классические EXE/MSI могут использовать собственный механизм обновления.
- AIMP оставлен в `winget`, несмотря на наблюдавшуюся проблему поиска: Store-версия больше не поддерживается автором. Проверить `winget search AIMP -s winget`.
- NanaZip — альтернатива 7-Zip, Lightshot — альтернатива ShareX. Не требуется устанавливать обе программы из пары.
- Доступность пакетов и версии могут зависеть от региона; проверять `winget show --id <ID> --source <source>`.
