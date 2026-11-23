---
title: "Лабораторная работа №1"
date: "2026-11-09"
---

Анализ файла `/etc/passwd`: проверка структуры полей, подсчёт используемых командных оболочек и просмотр записи текущего пользователя.

```bash
whoami
ls -l /etc/passwd
awk -F: '{print NF}' /etc/passwd | sort -u
awk -F: '{print $7}' /etc/passwd | sort | uniq -c | sort -rn
grep "^$(whoami):" /etc/passwd | cut -d: -f1,2,7
```

---

Сравнение утилит `adduser` и `useradd`, создание пользователей `user1` и `user2` с помощью `adduser`, проверка их записей в `/etc/passwd`, `/etc/shadow`, `/etc/group` и сверка домашних каталогов с `/etc/skel`.

```bash
sudo which adduser | xargs file
sudo which useradd | xargs file
sudo adduser user1 && sudo adduser user2

grep -E "^user[12]:" /etc/passwd
sudo grep "^user1:" /etc/shadow | cut -d: -f2 | cut -d$ -f2
sudo grep "^user2:" /etc/shadow | cut -d: -f2 | cut -d$ -f2

sudo diff -rs /etc/skel /home/user1 | grep "идентичны"
sudo diff -rs /etc/skel /home/user2 | grep "идентичны"
getent group user1
```

---

Создание пользователей `user3` и `user4` через `useradd`, ручное создание их домашних каталогов, назначение владельцев, установка паролей и добавление `user3` в группу `sudo`.

```bash
sudo useradd user3 && sudo useradd user4
sudo mkdir /home/user3 /home/user4
sudo chown user3:user3 /home/user3
sudo chown user4:user4 /home/user4

sudo passwd user3 && sudo passwd user4
sudo usermod -aG sudo user3

grep -E "^user[34]:" /etc/passwd | awk -F: '{print $1, $3, $4, $6, $7}'
sudo grep -E "^user[34]:" /etc/shadow | awk -F: '{print $1, $2}'
```

---

Изменение домашнего каталога пользователя `user1` с помощью `usermod` и проверка входа в учётную запись.

```bash
usermod -d /home/user1 user1
grep -E "^user1:" /etc/passwd | awk -F: '{print $6}'
usermod -m -d /home/user1 user1
su - user1
```

![[assets/Screenshot_20261109_190307.webp]]

---

Настройка МРД-атрибутов пользователя `user2` в «Управлении политикой безопасности» (`fly-admin-smc`): уровни конфиденциальности (`0:Уровень_0` — `2:Уровень_2`), высокий уровень целостности (`63:Высокий`) и категории `Категория_1`, `Категория_2`.

![[assets/МРД.webp]]

---

Настройка политики устаревания пароля пользователя `user2`: минимальный срок между сменами — 180 дней, предупреждение до смены — 5 дней.

![[assets/Смена_пароля.webp]]

---

Изменение максимального уровня конфиденциальности пользователя `user2` по условию задания на `3:Уровень_3`.

![[assets/МРД_user2_по_условию.webp]]

---

Просмотр состава группы `users` (GID `100`): пользователи `user2`, `user1`, `bob`.

![[assets/ползователи_группы_users.jpg]]

---

Удаление учётной записи `user10` (UID `1006`) вместе с домашним каталогом через `fly-admin-smc` и проверка `/home/.pdp/user10`.

```bash
sudo ls -laR /home/.pdp/user10
```

![[assets/delete_user10.webp]]

---

Удаление пользователей `user1`, `user2` и их каталогов, работа с группами (`group3`, `group4`), удаление `user3` и просмотр файлов мандатных атрибутов `/etc/parsec`.

```bash
sudo loginctl terminate-user user1
sudo userdel user1 && sudo userdel user2
sudo rm -r /home/usertwo

sudo addgroup group4
sudo usermod -aG group3 user3
sudo delgroup group3
grep "^group4" /etc/group

cat /etc/parsec/mac_levels
cat /etc/parsec/mac_categories
```

![[assets/del_user3_from_group3.webp]]

---
