# Архитектура: WDM против KMDF & Runtime Issues

## Проблема 1: BSOD при использовании KDU/Manual Mapping

**Симптом:**
При попытке загрузить драйвер через KDU (KDmapper) происходил **BSOD (Blue Screen of Death)**.

**Причина:**
Изначально драйвер был сконфигурирован как **KMDF (Kernel Mode Driver Framework)** и использовал функцию `WdfDriverCreate` в `DriverEntry`.
KMDF драйверы требуют инициализации со стороны ОС (WDF Loader), чтобы связать драйвер с библиотекой фреймворка. При ручном маппинге (manual map) ОС не участвует в загрузке, WDF Loader не отрабатывает, и вызов `WdfDriverCreate` обращается к неинициализированным структурам или вызывает исключение.

## Проблема 2: Ошибка 87 (Invalid Parameter) при `sc start`

**Симптом:**
При загрузке через Service Control Manager (`sc start`) драйвер не стартовал с ошибкой 87.

**Причина:**
Даже при легальной загрузке KMDF драйвер требует наличия записей в реестре (`HKLM\SYSTEM\CurrentControlSet\Control\Wdf\Kmdf\Driver\<Name>`), указывающих версию библиотеки KMDF (`KmdfLibraryVersion`). Без установки через INF файл эти ключи отсутствуют.

## Проблема 3: Ошибка верификации INF ($KMDFVERSION$)

**Симптом:**
`infverif` выдавал ошибку: `KmdfLibraryVersion directive has invalid value "$KMDFVERSION$"`.

**Причина:**
В `Cargo.toml` мы переключили тип драйвера на `WDM`, чтобы решить проблемы 1 и 2. Однако в `.inx` файле остались секции `[...NT.Wdf]`, использующие переменную `$KMDFVERSION$`. Так как драйвер больше не KMDF, система сборки перестала подставлять значение этой переменной.

## Решение: Переход на Pure WDM

Мы полностью перевели драйвер на **WDM (Windows Driver Model)**:

1.  **Cargo.toml**: Изменили `driver-type = "WDM"`.
2.  **lib.rs**: Переписали код, убрав все зависимости от `wdk` (WDF). Теперь используется только `DriverEntry` и `DbgPrint` из `wdk-sys` (чистый API ядра).
3.  **hello_driver.inx**: Удалили секции `[NT.Wdf]`, сделав INF файл совместимым с простым WDM драйвером.

**Результат:**
*   Драйвер можно грузить через KDU (нет зависимости от WDF Loader).
*   Драйвер можно грузить через `sc start` без сложной настройки реестра WDF.
