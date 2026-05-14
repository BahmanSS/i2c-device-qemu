# Отчёт по заданию: I2C-устройство для QEMU

## 1. Исходный код устройства

Файл: `src/device/my_i2c_device.c`

## 2. Исходный код программы на Python

Файл: `qmp_monitor.py`

## 3. Команда запуска QEMU:

Файл: `run_qemu.sh`
```bash
./qemu-build/qemu-system-arm \
    -M versatilepb \
    -kernel ./buildroot-2024.02/output/images/zImage \
    -dtb ./buildroot-2024.02/output/images/versatile-pb.dtb \
    -append "console=ttyAMA0 root=/dev/sda" \
    -drive file=./buildroot-2024.02/output/images/rootfs.ext2,format=raw,if=scsi \
    -device my-i2c-device,address=0x50 \
    -nographic \
    -qmp unix:/tmp/qmp-sock,server,nowait
```
### Параметры запуска QEMU

#### `-M versatilepb`
Выбирает эмуляцию платы ARM Versatile Platform Board. На этой плате есть I2C контроллер.  
Без него: QEMU не знает, какую систему эмулировать → ошибка.

#### `-kernel ./buildroot-2024.02/output/images/zImage`
Загружает сжатый образ ядра Linux.  
Без него: нечего запускать.

#### `-dtb ./buildroot-2024.02/output/images/versatile-pb.dtb`
Загружает Device Tree Blob — файл с описанием аппаратуры (адреса I2C, UART, прерываний и тому подобное).  
Без него: ядро не найдёт I2C контроллер → `i2cdetect` не покажет шину.

#### `-append "console=ttyAMA0 root=/dev/sda"`
Передаёт параметры ядру:
- `console=ttyAMA0` — выводить логи в последовательный порт (чтобы видеть приглашение `#` в терминале)
- `root=/dev/sda` — корневая файловая система на первом SCSI диске  
Без `console`: нет вывода в терминал.  
Без `root`: Kernel Panic.

#### `-drive file=rootfs.ext2,format=raw,if=scsi`
Подключает виртуальный диск с корневой файловой системой. `if=scsi` означает стандартный интерфейс для подключения дисков. 
Без него: ядро не найдёт `/dev/sda` → Kernel Panic.

#### `-device my-i2c-device,address=0x50`
Создаёт экземпляр нашего I2C устройства и подключает его к шине с адресом 0x50.  
Без него: устройства нет на шине → `i2cdetect` не покажет 0x50.

#### `-nographic`
Отключает графическое окно, перенаправляет вывод последовательного порта в терминал.  
Без него: открывается пустое графическое окно(ненужное), в терминале ничего нет.

#### `-qmp unix:/tmp/qmp-sock,server,nowait`
Создаёт QMP сокет для внешнего управления с помощью скрипта на python:
- `unix:/tmp/qmp-sock` — тип(unix) и путь к сокету
- `server` — QEMU ждёт подключений(режим сервера)
- `nowait` — не ждать, запускать ОС сразу(запуск без подключений) 
Без него: Python скрипт не сможет подключиться к QEMU.

### Конфигурация компонентов

#### I2C шина

Плата `versatilepb` имеет встроенный I2C контроллер ARM PrimeCell. В ядро Linux включён драйвер `CONFIG_I2C_VERSATILE` через `make linux-menuconfig`. Наше устройство подключается к этой шине параметром `-device my-i2c-device,address=0x50`. В гостевой системе шина доступна как `/dev/i2c-0`.

#### QMP сокет

Создаётся UNIX сокет по пути `/tmp/qmp-sock` с параметрами `server` (QEMU выступает сервером) и `nowait` (запуск ОС не ждёт подключения). Протокол QMP использует JSON для обмена сообщениями. Python скрипт подключается к этому сокету и отправляет команду `qom-get` для чтения регистра.

#### Сетевая часть

Сеть не используется. Гостевая ОС работает без сетевого интерфейса.

#### Гостевая файловая система

Корневая файловая система — образ `rootfs.ext2` в формате ext2, собранный Buildroot. Подключается через `-drive file=rootfs.ext2,format=raw,if=scsi`. Ядро монтирует её как `/dev/sda` благодаря параметру `root=/dev/sda`.

#### Ядро Linux

Ядро (`zImage`) загружается параметром `-kernel`. Описание аппаратуры передаётся через `-dtb versatile-pb.dtb`. Параметры `console=ttyAMA0 root=/dev/sda` направляют вывод в последовательный порт и указывают корневую файловую систему.

## Вывод команд:

![alt text](imgs/image.png)

## Вывод работы Python-скрипта:

![alt text](imgs/image-1.png)


## Сборка и запуск:

### 1. Сборка QEMU с устройством:

```
./build_qemu.sh
```
### 2. Сборка гостевой ОС (Buildroot)

```
./build_guest.sh
```
### 3. Включение поддержки I2C в ядре Linux
#### Открыть конфигурацию ядра
```
cd buildroot-2024.02
make linux-menuconfig
```
#### В меню необходимо включить следующие опции:
```
Device Drivers → I2C support → <*> I2C support
Device Drivers → I2C support → <*> I2C device interface
Device Drivers → I2C support → I2C Hardware Bus support → <*> ARM Versatile I2C controller
```
#### Пересобрать ядро с новыми настройками
```
make linux-rebuild
make -j$(nproc)
```

### 4. Запуск QEMU
```
./run_qemu.sh
```
### 5. Мониторинг через QMP
```
python3 qmp_monitor.py
```


## Ответы на тест:
Файл: `test.txt`