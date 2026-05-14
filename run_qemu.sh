#!/bin/bash

# Пути
QEMU="./qemu-build/qemu-system-arm"
IMAGES_DIR="./buildroot-2024.02/output/images"
KERNEL="$IMAGES_DIR/zImage"
DTB="$IMAGES_DIR/versatile-pb.dtb"
ROOTFS="$IMAGES_DIR/rootfs.ext2"

# Запускаем QEMU с параметрами:
#   -M versatilepb     тип эмулируемой машины (платы)
#   -kernel            загрузка ядра Linux из файла
#   -dtb               загрузка карты памяти (описание железа)
#   -append            параметры командной строки для ядра, подключаем порт для терминала и корневой файловой системы
#   -drive             создание виртуального жёсткого диска, raw-формата, с интерфейсом scsi(ядро видит диск как /dev/sda)
#   -device            подключение моего I2C устройства к шине, с адрессом 0x50
#   -nographic         работа в терминале, без графического окна
#   -qmp               включение qmp сервера в qemu с сокетом: unix:/tmp/qmp-sock и ждать подключения

$QEMU                                                            \
    -M versatilepb                                               \
    -kernel "$KERNEL"                                            \
    -dtb "$DTB"                                                  \
    -append "console=ttyAMA0 root=/dev/sda"                      \
    -drive file="$ROOTFS",format=raw,if=scsi                     \
    -device my-i2c-device,address=0x50                           \
    -nographic                                                   \
    -qmp unix:/tmp/qmp-sock,server,nowait

