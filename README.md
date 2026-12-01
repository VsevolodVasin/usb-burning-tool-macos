# USB Burning Tool for macOS

Прошивка Amlogic eMMC через Khadas `aml-flash-tool` (VIM3 / VIM3L, `--soc=g12a`). UI как у Amlogic USB Burning Tool V2.

Распаковка и сборка образов: [multi-image-kitchen-macos](https://github.com/VsevolodVasin/multi-image-kitchen-macos).

## Установка на macOS

Скачайте DMG в разделе [Releases](https://github.com/VsevolodVasin/usb-burning-tool-macos/releases)
и перетащите **Burning Tool** в **Applications**. Выберите `macos-arm64` для
Apple Silicon или `macos-x86_64` для Intel. Самодостаточные сборки содержат
Khadas `flash-tool`, упаковщик образов, USB-утилиту и обе библиотеки USB.
На пользовательском Mac Homebrew, Python и `sudo` для запуска не нужны.

Выбирайте файл прошивки через **File → Import image**. Если доступ к образу
в «Загрузках», «Документах» или на внешнем диске был отклонён, выберите его
повторно через диалог. При необходимости разрешите приложению доступ к нужной
папке в **Системные настройки → Конфиденциальность и безопасность → Файлы и папки**
или переместите образ в свою домашнюю папку. На MacBook с Apple Silicon
разрешите подключение USB-устройства, если macOS покажет запрос.

Если Gatekeeper блокирует запуск скачанной сборки, проверьте происхождение DMG
и разрешите открытие через **Системные настройки → Конфиденциальность и безопасность**.
В DMG также есть ранее добавленный `Fix Gatekeeper.command`.

## Сборка из исходников

На Mac для сборки нужны Python, Xcode Command Line Tools и Homebrew.
Сборка забирает фиксированную ревизию инструментов Khadas, включает USB-библиотеки
из Homebrew и создаёт DMG для архитектуры текущего Mac.

```bash
brew install libusb-compat
VERSION=1.1.0 ./scripts/build_dmg.sh
```

Для запуска исходников без DMG соберите backend отдельно:

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
mkdir -p build
./scripts/bundle_backend.sh build/aml-flash-tool
./"Burning Tool.command"
```

## License

GPL-3.0. Подробности: [THIRD_PARTY.md](THIRD_PARTY.md).
