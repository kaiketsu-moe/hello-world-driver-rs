# Hello Driver

**ВНИМАНИЕ:** Этот проект настроен для сборки с обычным **WDK + Visual Studio 2022**. Официальный репозиторий `windows-drivers-rs` рекомендует использовать **eWDK (Enterprise WDK)**. Если у вас нет eWDK, используйте скрипт `setup_wdk_env.cmd` для сборки, иначе получите ошибки путей и bindgen.


## референсы

- [Windows-rust-driver-samples](https://github.com/microsoft/Windows-rust-driver-samples)
- [windows-drivers-rs](https://github.com/microsoft/windows-drivers-rs)
- [установка вдк и сдк](https://learn.microsoft.com/en-us/windows-hardware/drivers/download-the-wdk) (лучше что бы было только одно ну и версии совпадали иначе дроч будет пиздец)

- [старые вдк сдк](https://learn.microsoft.com/en-us/windows-hardware/drivers/other-wdk-downloads)


## утилиты 

использовал только KDU и иногда signature-kid

- [KDU](https://github.com/hfiref0x/KDU)
- [kdmapper](https://github.com/TheCruZ/kdmapper)
- [signaturekid](https://github.com/dslee2022/SignatureKid)
- [signature-kid-rs](https://github.com/kaiketsu-moe/signature-kid)
- [efiguard](https://github.com/Mattiwatti/EfiGuard)

## Troubleshooting & Solutions

Подробное описание проблем, с которыми мы столкнулись при компиляции, и их решений:

1.  **[Проблемы сборки (Bindgen, Clang, panic)](docs/bindgen_clang_issues.md)** - Решение ошибки `assertion failed: left: 4 right: 8`.
2.  **[Настройка окружения без eWDK](docs/build_environment.md)** - Как заставить работать `cargo make` и подпись, если нет Developer Prompt.
3.  **[WDM vs KMDF (BSOD fix)](docs/wdm_vs_kmdf.md)** - Почему драйвер падал при загрузке через KDU и как мы перешли на Pure WDM.