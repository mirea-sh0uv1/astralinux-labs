---
title: "Лабораторная работа №6"
date: "2026-11-21"
---

# Лаба №6

Настройка `AstraClient1`: назначение IP-адреса `10.0.0.2/8`, добавление маршрута в сеть `20.0.0.0/8`, установка и запуск `openssh-server` с установочного DVD

```bash
sudo ip address add 10.0.0.2/8 dev eth0
sudo ip route add 20.0.0.0/8 via 10.0.0.1
sudo mount /dev/sr0 /media/cdrom
sudo apt-get update && sudo apt-get install -y openssh-server
sudo service ssh start && ip route
```

```text
10.0.0.0/8 dev eth0 proto kernel scope link src 10.0.0.2
20.0.0.0/8 via 10.0.0.1 dev eth0
```

---

Настройка `AstraClient2`: назначение IP `20.0.0.2/8`, добавление маршрута в `10.0.0.0/8` и проверка таблицы маршрутизации

```bash
sudo ifconfig eth0 20.0.0.2 netmask 255.0.0.0 broadcast 20.0.0.255
sudo route add -net 10.0.0.0/8 gw 20.0.0.1
sudo route -n
```

```text
Destination     Gateway         Genmask         Flags Metric Ref    Use Iface
10.0.0.0        20.0.0.1        255.0.0.0       UG    0      0        0 eth0
20.0.0.0        0.0.0.0         255.0.0.0       U     0      0        0 eth0
```

---

Настройка `AstraRouter`: статическая конфигурация `eth0` (`10.0.0.1/8`) и `eth1` (`20.0.0.1/8`), включение маршрутизации (`ip_forward`) и проверка доступности обоих клиентов

```bash
sudo bash -c 'cat <<EOF> /etc/network/interfaces
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 10.0.0.1
    netmask 255.0.0.0

auto eth1
iface eth1 inet static
    address 20.0.0.1
    netmask 255.0.0.0
EOF'
sudo systemctl restart networking
sudo sysctl -w net.ipv4.ip_forward=1
sudo sed -i 's/#net.ipv4.ip_forward=1/net.ipv4.ip_forward=1/' /etc/sysctl.conf
ping -c 2 10.0.0.2 && ping -c 2 20.0.0.2
```

```text
net.ipv4.ip_forward = 1
2 packets transmitted, 2 received, 0% packet loss (10.0.0.2)
2 packets transmitted, 2 received, 0% packet loss (20.0.0.2)
```

---

Проверка сквозного соединения, подключение по SSH с `AstraClient2` к `AstraClient1` (`10.0.0.2`) и просмотр ARP-таблицы

```bash
ping -c 2 10.0.0.2 && ssh -l user 10.0.0.2
# внутри сессии: whoami && ls -al && exit
sudo arp && cat /proc/net/arp
```

```text
Address                  HWtype  HWaddress           Flags Mask            Iface
20.0.0.1                 ether   08:00:27:d0:4d:e7   C                     eth0
```

---

Проверка параметров интерфейса `eth0` на `AstraRouter` через `mii-tool`

```bash
sudo mii-tool eth0 && sudo mii-tool eth0 -F 100baseTx-FD && sudo mii-tool eth0
```

```text
eth0: no autonegotiation, 1000baseT-FD flow-control, link ok
eth0: 1000 Mbit, full duplex, no link
```

---

Настройка проводного соединения через `nm-connection-editor` на `AstraClient1` и проверка сохранённого профиля

```bash
nm-connection-editor &
sudo ls -l /etc/NetworkManager/system-connections/
```

```text
-rw------- 1 root root 322 ноя 21 18:02 'Проводное соединение 1'
```

---

Установка и настройка DNS-сервера `bind9` на `AstraRouter` (`192.168.1.3/24`) для зоны `aw.ru` и обратной зоны `1.168.192.in-addr.arpa` с учётом политики PARSEC

```bash
sudo apt-get install -y bind9
sudo ip addr flush dev eth0 && sudo ip addr add 192.168.1.3/24 dev eth0

# /etc/bind/db.aw.ru (router -> 192.168.1.3, station1 -> 192.168.1.10)
# /etc/bind/1.168.192.in-addr.arpa.zone (3 -> aw.ru / router.aw.ru, 10 -> station1.aw.ru)
# /etc/bind/named.conf.local

sudo bash -c 'echo "/usr/sbin/named" >> /etc/parsec/privsock.conf'
sudo bash -c 'echo "PATH=/usr/lib/parsec/bin:\$PATH" >> /etc/default/bind9'
sudo service bind9 restart
```

---

Проверка разрешения DNS-имён на `AstraClient1` и создание пользователя `test` (группа `astra-console`, уровень `0:2`)

```bash
sudo bash -c 'echo -e "search aw.ru\nnameserver 192.168.1.3" > /etc/resolv.conf'
ping -c 2 station1.aw.ru && ping -c 2 router.aw.ru
sudo useradd -m -G astra-console test && echo "test:12345678" | sudo chpasswd
sudo pdpl-user -l 0:2 test
```

```text
PING station1.aw.ru (192.168.1.10) — 2 received, 0% packet loss
PING router.aw.ru (192.168.1.3) — 2 received, 0% packet loss
максимальная метка: Уровень_2:Низкий:Нет:0x0 (2:0:0x0:0x0)
```

![[assets/Снимок экрана 2026-11-21 181400.webp]]

---
