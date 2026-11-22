---
title: "Лабораторная работа №9"
date: "2026-11-21"
---

# Лаба №9

Включение встроенных механизмов защиты ОС СН Astra Linux и проверка статуса служб

```bash
sudo astra-interpreters-lock enable
sudo astra-nochmodx-lock enable
sudo astra-macros-lock enable
sudo astra-ptrace-lock enable
systemctl is-enabled astra-interpreters-lock astra-ptrace-lock
```

```text
enabled
enabled
```

---

Настройка ограничений системных ресурсов (`/etc/security/limits.conf`), включение `astra-ulimits-control` и ограничение прав на модули `_ctypes*.so` Python (`640`, `root:root`)

```bash
sudo bash -c 'cat <<EOF>> /etc/security/limits.conf
* hard fsize 50000000
* soft fsize 25000000
* hard nofile 4096
* soft nofile 2048
* hard nproc 2000
* soft nproc 1000
* hard core 0
EOF'
sudo astra-ulimits-control enable && systemctl is-enabled astra-ulimits-control
sudo find /usr/lib/python* -type f -name "_ctype*" -exec dpkg-statoverride --update --add root root 640 {} \;
find /usr/lib/python* -type f -name "_ctype*" | xargs ls -l
```

```text
enabled
-rw-r----- 1 root root  23400 апр  8  2024 /usr/lib/python2.7/lib-dynload/_ctypes_test.x86_64-linux-gnu.so
-rw-r----- 1 root root 144824 апр  8  2024 /usr/lib/python2.7/lib-dynload/_ctypes.x86_64-linux-gnu.so
-rw-r----- 1 root root 131592 апр  8  2024 /usr/lib/python3.7/lib-dynload/_ctypes.cpython-37m-x86_64-linux-gnu.so
-rw-r----- 1 root root  19424 апр  8  2024 /usr/lib/python3.7/lib-dynload/_ctypes_test.cpython-37m-x86_64-linux-gnu.so
```

---

Настройка параметров ядра в `/etc/sysctl.conf` и применение конфигурации

```bash
sudo bash -c 'cat <<EOF>> /etc/sysctl.conf
fs.suid_dumpable = 0
kernel.randomize_va_space = 2
net.ipv4.ip_forward = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
EOF'
sudo sysctl -p
```

```text
kernel.randomize_va_space = 2
net.ipv4.ip_forward = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
```

---

Настройка и активация межсетевого экрана `ufw` (запрет входящих, разрешение исходящих)

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
sudo ufw status verbose
```

```text
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), disabled (routed)
New profiles: skip
```

---

Симметричное шифрование документа с помощью `gpg`

```bash
mkdir -p ~/Документы
echo "Секретный документ ОС СН" > ~/Документы/doc.txt
gpg --batch --yes --passphrase "MySecretPassword123!" -c ~/Документы/doc.txt
ls -l ~/Документы/
```

```text
-rw-r--r-- 1 user user  46 ноя 21 18:30 doc.txt
-rw-r--r-- 1 user user 123 ноя 21 18:30 doc.txt.gpg
```

---

Проверка и настройка политики безопасности в графической утилите `fly-admin-smc`

```bash
sudo fly-admin-smc &
```

![[assets/Снимок экрана 2026-11-21 183223.webp]]

---
