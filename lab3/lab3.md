---
title: "Лабораторная работа №3"
date: "2026-11-21"
---

# Лаба №3

Создание групп `otdel1`, `otdel2`, пользователей `u11`, `u12`, `u21`, `u22`, установка паролей и назначение диапазонов мандатных уровней (`0:1` и `0:2`)

```bash
sudo groupadd otdel1 && sudo groupadd otdel2
sudo useradd -m -G otdel1 u11 && sudo useradd -m -G otdel1 u12
sudo useradd -m -G otdel2 u21 && sudo useradd -m -G otdel2 u22

echo "u11:12345678" | sudo chpasswd
echo "u12:12345678" | sudo chpasswd
echo "u21:12345678" | sudo chpasswd
echo "u22:12345678" | sudo chpasswd

sudo pdpl-user -l 0:1 u11 && sudo pdpl-user -l 0:2 u12
sudo pdpl-user -l 0:1 u21 && sudo pdpl-user -l 0:2 u22
```

Вывод `pdpl-user` подтверждает назначение максимальных меток `Уровень_1` (`u11`, `u21`) и `Уровень_2` (`u12`, `u22`).

---

Создание иерархии общих каталогов `/home/share/otdel1/{dsp,s}` и `/home/share/otdel2/{dsp,s}`, назначение групп, прав (`chmod 2770`) и проверка через `pdp-ls`

```bash
sudo mkdir -p /home/share/otdel1/dsp /home/share/otdel1/s
sudo mkdir -p /home/share/otdel2/dsp /home/share/otdel2/s
sudo chgrp -R otdel1 /home/share/otdel1
sudo chgrp -R otdel2 /home/share/otdel2
sudo chmod 755 /home/share
sudo chmod 2770 /home/share/otdel1 /home/share/otdel1/dsp /home/share/otdel1/s
sudo chmod 2770 /home/share/otdel2 /home/share/otdel2/dsp /home/share/otdel2/s
sudo bash -c "pdp-ls -ld /home/share/otdel1/* /home/share/otdel2/*"
```

```text
drwxrws------  2 root otdel1 4096 ноя 21 16:27 /home/share/otdel1/dsp
drwxrws------  2 root otdel1 4096 ноя 21 16:27 /home/share/otdel1/s
drwxrws------  2 root otdel2 4096 ноя 21 16:27 /home/share/otdel2/dsp
drwxrws------  2 root otdel2 4096 ноя 21 16:27 /home/share/otdel2/s
```

---

Настройка максимального уровня `0:2` для `user` и проверка разграничения доступа от имени `u11` (доступ к каталогу своего отдела и отказ к чужому)

```bash
sudo pdpl-user -l 0:2 user
sudo su - u11 -c "pdp-id; touch /home/share/otdel1/dsp/test.txt && echo 'DOSTUP_EST'"
sudo su - u11 -c "ls /home/share/otdel1/dsp && ls /home/share/otdel2/dsp"
```

```text
Уровень конф.=0(Уровень_0), Уровень целостности:63(Высокий), Категории=0x0(Нет)
DOSTUP_EST
test.txt
ls: невозможно получить доступ к '/home/share/otdel2/dsp': Отказано в доступе
```

---

Настройка шаблона профиля LibreOffice Writer для новых пользователей в `/etc/skel`

```bash
libreoffice --writer &
sudo mkdir -p /etc/skel/.config/libreoffice/4/user
sudo cp ~/.config/libreoffice/4/user/registrymodifications.xcu /etc/skel/.config/libreoffice/4/user/
```

![[assets/Снимок экрана 2026-11-21 170852.webp]]

---
