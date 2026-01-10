# Проблемы Bindgen, Clang и WDK Headers

## Проблема 1: Bindgen Panic (Pointer Size Mismatch)

**Симптом:**
При сборке через `cargo build` происходит паника внутри `bindgen`:
```
thread 'bindgen constants.rs generator' panicked at ...
assertion `left == right` failed: "x86_64-pc-windows-msvc" "x86_64-pc-windows-msvc"
  left: 4
 right: 8
```

**Причина:**
Конфликт интерпретации размера указателей. `bindgen` использует `libclang`, который при парсинге WDK хедеров (в частности `wdm.h`) без специфических флагов MSVC может неправильно определять архитектуру или размер типов, ожидая 32-бит (4 байта), тогда как таргет — 64-бит (8 байт). Это часто случается, когда Clang не видит правильных дефайнов архитектуры (`_AMD64_`).

## Проблема 2: Undeclared function 'WriteNoFence16'

**Симптом:**
```
error: call to undeclared function 'WriteNoFence16'; ISO C99 and later do not support implicit function declarations
```

**Причина:**
WDK Headers (`wdm.h`, `ntddk.h`) содержат интринсики (встроенные функции компилятора MSVC), такие как `WriteNoFence`, `ReadAcquire` и т.д. Стандартный Clang, используемый `bindgen`, не поддерживает эти специфичные для MSVC интринсики по умолчанию или не включает их эмуляцию.

## Решение

Мы создали скрипт-обертку `setup_wdk_env.cmd`, который устанавливает переменную окружения `BINDGEN_EXTRA_CLANG_ARGS`. Это заставляет `bindgen` передавать правильные флаги в Clang при генерации байдингов.

**Ключевые флаги:**

1.  `--target=x86_64-pc-windows-msvc`: Явно задает целевую триаду.
2.  `-fms-extensions`: Включает поддержку расширений Microsoft (необходимы для парсинга WDK хедеров).
3.  `-fms-compatibility`: Включает режим совместимости с MSVC.
4.  `-D_AMD64_` и `-D_M_AMD64`: Явно определяет макросы архитектуры, чтобы препроцессор хедеров выбирал правильные ветки кода (x64).

**Код решения (в setup_wdk_env.cmd):**
```cmd
set "BINDGEN_EXTRA_CLANG_ARGS=--target=x86_64-pc-windows-msvc -fms-extensions -fms-compatibility -D_AMD64_ -D_M_AMD64"
```
