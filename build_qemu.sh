#!/bin/bash
# Скачивание QEMU, добавление устройства и сборка

set -e  # остановка при ошибке

# 1. Клонируем исходники QEMU
git clone https://gitlab.com/qemu-project/qemu.git --depth 1 qemu-src # только последний коммит

# 2. Копируем наше устройство
cp src/device/my_i2c_device.c qemu-src/hw/i2c/

# 3. Добавляем в сборку
echo "system_ss.add(when: 'CONFIG_I2C', if_true: files('my_i2c_device.c'))" >> qemu-src/hw/i2c/meson.build

# 4. Собираем QEMU для ARM
mkdir -p qemu-build
cd qemu-build
../qemu-src/configure --target-list=arm-softmmu --enable-debug # конфигурация сборки для arm
make -j$(nproc)              # флаг для использования всех ядер при сборке
