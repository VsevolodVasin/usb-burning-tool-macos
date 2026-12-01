# Third-party

## This repository

GPL-3.0 (see LICENSE). Required by PyQt6.

## Amlogic USB Burning Tool

Windows V2.2.4 by Amlogic, Inc. (no public source). This port follows the dialog layout from resources / LangEn.dll.

Burn backend: [Khadas aml-flash-tool](https://github.com/khadas/utils/tree/master/aml-flash-tool).

## Runtime

| Component | License |
|-----------|---------|
| PyQt6 | GPL-3.0-only |
| Khadas flash-tool and Amlogic command-line binaries | See the [upstream files](https://github.com/khadas/utils/tree/a3604ed6d6863d1946d26d0ac8e765aef6f17430/aml-flash-tool) |
| libusb-compat | LGPL-2.1-or-later |
| libusb | LGPL-2.1-or-later |

The app records the exact USB-library versions and includes their license texts in
`Contents/Resources/aml-flash-tool/licenses`. Source for those versions is available
from [libusb-compat](https://github.com/libusb/libusb-compat-0.1/releases) and
[libusb](https://github.com/libusb/libusb/releases). The libraries are loaded dynamically
from `Contents/Resources/aml-flash-tool/tools/macos`. Rebuilding with replacement
libraries uses the same `scripts/bundle_backend.sh` script and signs the modified bundle.
