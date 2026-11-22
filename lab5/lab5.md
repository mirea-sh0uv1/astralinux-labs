---
title: "Лабораторная работа №5"
date: "2026-11-21"
---

Чексуммы:
![[assets/Pasted Image 2026-11-22 195103.webp]]
---

Содержимое файлов tmpcheck (обнаружение модификации passwd алгоритмами MD5 и SHA-512/256) и gostcheck (хеш ГОСТ Р 34.11-2012).
![[assets/Pasted Image 2026-11-22 195509.webp]]

---

Окно fly-admin-int-check и вывод файла /home/user/report-2 с обнаруженным нарушением целостности /usr/share/doc/libcap2/copyright
![[assets/Pasted Image 2026-11-22 200333.webp]]

---

Afick
![[assets/Pasted Image 2026-11-22 201050.webp]]
Окно afick-tk с обнаруженным изменением /etc/fstab
и детальная секция changed file : /etc/fstab из лога
/var/lib/afick/archive/
![[assets/Pasted Image 2026-11-22 201416.webp]]

---

Вывод gpg --list-sigs и bsign -w /root/1.elf с
подписью ключа rootserver
![[assets/Pasted Image 2026-11-22 202506.webp]]

---

Отказ в запуске /root/1.elf ( Operation not permitted ) при /sys/digsig/elf_mode равном 1 и успешный запуск при значении 0
![[assets/Pasted Image 2026-11-22 204201.webp]]
![[assets/Pasted Image 2026-11-22 204355.webp]]
![[assets/Pasted Image 2026-11-22 204642.webp]]

---

Вкладка «Подпись» файла ~/passwd в fly-fm с
подтверждением корректности хеша и ЭП.
![[assets/Pasted Image 2026-11-22 210153.webp]]

---
