#!/bin/bash
# Сборка гостевой ОС

# Обновление PATH (без этой команды в PATH пробелы, которые buildroot не воспринимает)
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

# 1. Скачать buildroot
wget https://buildroot.org/downloads/buildroot-2024.02.tar.gz # скачивание
tar xzf buildroot-2024.02.tar.gz # распаковка zip-архива
cd buildroot-2024.02 

# 2. Настроить для versatilepb конфигурацию
make qemu_arm_versatile_defconfig

# 3. Добавить i2c-tools
echo 'BR2_PACKAGE_I2C_TOOLS=y' >> .config

make olddefconfig # пересборка конфигурации

# 4. Собрать
make -j$(nproc)

cd ..