# Лабы AstraLinux 20.11.2026г

#конспект
Дисциплина: #операционные-системы

---

Ниже приведено полное руководство по выполнению всех девяти лабораторных работ из пособия по Astra Linux Special Edition 1.6 с исправленными опечатками распознавания текста, точками для снятия скриншотов и ответами на контрольные вопросы.

## Лабораторная работа № 1. Работа с учётными записями пользователей и группами

### Что выполнить на ВМ и где делать скриншоты

1. Войдите в графическую сессию под учётной записью `user` (уровень доступа — 0, неиерархические категории — нет, уровень целостности — «Высокий») и откройте терминал Fly из меню «Системные».

2. Выполните команды анализа текущей учётной записи, файла паролей и утилит создания пользователей (в методичке исправлены опечатки пробелов и ключей):

```bash
whoami
ls -l /etc/passwd
cat /etc/passwd
wc -l /etc/passwd
cut -d: -f7 /etc/passwd | sort -u | wc -l
cat /etc/passwd | grep "^$(whoami):"
cat /etc/passwd | grep "^$(whoami):" | cut -d: -f2
sudo which adduser
sudo which useradd
file /usr/sbin/adduser /usr/sbin/useradd
```

- **📸 Скриншот 1.1:** Вывод терминала с результатами `whoami`, подсчётом строк и интерпретаторов в `/etc/passwd`, а также выводом команды `file` (показывающей, что `adduser` — это Perl-скрипт, а `useradd` — бинарный ELF-файл).

1. Создайте пользователей `user1` и `user2` через `adduser` (задайте пароль, например `Qwer1234`, остальные поля можно пропустить клавишей Enter) и проверьте изменения в конфигурационных файлах:

```bash
sudo adduser user1
sudo adduser user2
grep -E "^(user1|user2):" /etc/passwd
sudo grep "^user1:" /etc/shadow | cut -d$ -f2
sudo diff -s /etc/skel /home/user1 | grep "идентичны"
grep -E "user1|user2" /etc/group

```

- **📸 Скриншот 1.2:** Процесс создания `user1` через `adduser`, вывод номера алгоритма хеширования (`6` — SHA-512) и список идентичных файлов из `/etc/skel`.

1. Попробуйте создать `user3` и `user4` через `useradd` без `sudo` и с `sudo`, затем задайте им пароли и настройте домашний каталог для `user3`:

```bash
useradd user3
sudo useradd user3
sudo useradd user4
grep -E "^(user3|user4):" /etc/passwd
ls -la /home
sudo grep -E "^(user3|user4):" /etc/shadow
tail -1 /etc/passwd | cut -d: -f7
passwd user3
sudo passwd user3
sudo passwd user4
sudo grep -E "^(user3|user4):" /etc/shadow | cut -d$ -f2

```

- **📸 Скриншот 1.3:** Ошибка выполнения `useradd` без `sudo`, отсутствие каталогов `/home/user3` и `/home/user4` в выводе `ls -la /home` и установка паролей через `sudo passwd`.

1. Выйдите из сессии (или откройте отдельную сессию) и попробуйте войти под `user3` — система выдаст предупреждение об отсутствии домашнего каталога.

- **📸 Скриншот 1.4:** Окно предупреждения ОССН при входе под `user3` без созданного домашнего каталога.

1. Вернитесь в сессию `user`, создайте домашний каталог для `user3` и модифицируйте каталоги `user1` и `user2` в привилегированном терминале:

```bash
sudo mkdir /home/user3
sudo chown user3:user3 /home/user3
sudo chmod 750 /home/user3
sudo fly-term

```

В открывшемся окне привилегированного терминала (`root`) выполните:

```bash
usermod -d /home/userone user1
usermod -m -d /home/usertwo user2
ls -la /home
grep -E "^(user1|user2):" /etc/passwd
usermod -d /home/user1 user1
usermod -m -d /home/userone user1
ls -la /home

```

- **📸 Скриншот 1.5:** Сравнение содержимого `/home` после `usermod -d` (каталог не переместился) и `usermod -m -d` (каталог физически перенесён).

1. Откройте «Панель управления» → «Безопасность» → «Политика безопасности» (`fly-admin-smc`), перейдите в раздел «Пользователи» и настройте для `user2` во вкладке «Учётная запись» минимальное время смены пароля 180 дней и предупреждение за 5 дней, а во вкладке «МРД» — максимальный уровень доступа «Уровень_3».

- **📸 Скриншот 1.6:** Окно утилиты «Политика безопасности» с настроенными параметрами пароля и МРД для `user2`.

1. Последовательно войдите под `user2` на «Уровень_1» (создайте в «Документы» файл `1.txt`), затем перезайдите под `user2` на «Уровень_2» (создайте файл `2.txt`) и в менеджере файлов Fly откройте `Компьютер → Домашний → mac → l1i0c0x0t0x0 → Документы`.

- **📸 Скриншот 1.7:** Менеджер файлов Fly (`fly-fm`) на «Уровне_2» при просмотре каталога `l1i0c0x0t0x0/Документы` (файл `1.txt` доступен только для чтения) и отказ в доступе к `l2i0c0x0t0x0/Документы` при входе на «Уровне_1».

1. Под пользователем `user` в «Политике безопасности» создайте `user10` (макс. уровень — «Уровень_3», мин. уровень — «Уровень_0», целостность — «Высокий», вторичные группы — `astra-admin` и `lpadmin`), проверьте вход под ним и заблокируйте пароль `user1`.

2. В терминале проверьте блокировку `user1`, затем разблокируйте его в GUI, удалите пользователей, протестируйте работу с группами `group3` и `group4` и проверьте файлы `/etc/parsec`:

```bash
sudo grep "^user1:" /etc/shadow
sudo deluser user2
sudo userdel user1
ls -la /home
sudo rm -r /home/userone /home/usertwo
sudo ls -la /home/.pdp
sudo addgroup group4

```

После создания `group3` через «Политику безопасности» и добавления `user3` в `group4` через GUI выполните в терминале:

```bash
sudo usermod -a -G group3 user3
grep -E "^(group3|group4):" /etc/group
sudo gpasswd -d user3 group4
sudo delgroup group3
cat /etc/parsec/mac_levels
cat /etc/parsec/mac_categories

```

Если `user1` уже удалён на шаге 28, посмотрите параметры МРД на примере `user3`:

```bash
cat /etc/parsec/macdb/$(grep "^user3:" /etc/passwd | cut -d: -f3)

```

- **📸 Скриншот 1.8:** Строка `/etc/shadow` с символом `!` перед хешем заблокированного пользователя, вывод `grep` для групп `group3`/`group4` и содержимое файлов `/etc/parsec/mac_levels`, `/etc/parsec/mac_categories` и `/etc/parsec/macdb/UID`.

### Ответы на контрольные вопросы (Лабораторная работа № 1)

- **Отличия `adduser`, `useradd` и `fly-admin-smc`:** `adduser` — высокоуровневый Perl-скрипт, который автоматически создаёт домашний каталог, копирует шаблоны из `/etc/skel`, запрашивает пароль и добавляет пользователя во вторичную группу `users`. Команда `useradd` — низкоуровневый бинарный файл, который без дополнительных ключей (`-m`) создаёт только запись в `/etc/passwd`, `/etc/shadow` и `/etc/group` без домашнего каталога и с заблокированным паролем. Утилита `fly-admin-smc` позволяет сразу задать как стандартные параметры и создание домашнего каталога, так и метки МРД/МКЦ.

- **Выполнение привилегированных команд:** Осуществляется с помощью утилиты `sudo` пользователем, входящим в группу `astra-admin`, при условии работы в сессии с уровнем целостности «Высокий».

- **Уровни МРД по умолчанию при `adduser` / `useradd`:** Минимальный и максимальный уровни доступа устанавливаются равными 0 («Уровень_0»), категории отсутствуют (0x0), уровень целостности — 0 («Низкий»), так как стандартные утилиты `useradd` и `adduser` не принимают аргументов МРД/МКЦ напрямую.

- **Хранение разноуровневых файлов и параметров МРД/МКЦ:** Файлы сессий с разными мандатными метками изолируются в подкаталогах `/home/.pdp/имя_пользователя/lNum1iNum2cNum3t0x0`. Системные уровни и категории хранятся в `/etc/parsec/mac_levels` и `/etc/parsec/mac_categories`, а параметры пользователей — в файлах `/etc/parsec/macdb/UID` и `/etc/parsec/micdb/UID`.

- **Команда изменения набора категорий и смена сеанса:** Для изменения мандатных атрибутов пользователя применяется `pdpl-user` (а для справочника категорий системы — `usercat`). Переключение сеанса без выхода выполняется через меню «Завершение работы» → «Сессия» → «Отдельная».

## Лабораторная работа № 2. Настройка параметров МРД и МКЦ

### Что выполнить на ВМ и где делать скриншоты

1. Войдите под `user` (целостность «Высокий»), откройте «Политику безопасности» (`fly-admin-smc`) → «Мандатные атрибуты» → «Уровни конфиденциальности».

2. Переименуйте «Уровень_0» в «Уровень0» и обратно, создайте «Уровень_4» (значение 4), создайте пользователя `user1` с максимальным уровнем «Уровень_4», после чего удалите «Уровень_4» из списка уровней.

- **📸 Скриншот 2.1:** Созданный «Уровень_4» в утилите «Политика безопасности» и пустое поле «Максимальный уровень» в свойствах `user1` после удаления «Уровня_4».

1. Проверьте сохранённые числовые параметры `user1` в терминале:

```bash
cd /etc/parsec/macdb
sudo grep "^user1:" *
sudo grep "^user1:" * | cut -d: -f5
sudo grep "^user1:" * | cut -d: -f3

```

- **📸 Скриншот 2.2:** Вывод терминала, показывающий, что в базе `/etc/parsec/macdb` у `user1` осталось числовое значение максимального уровня `4`.

1. В «Политике безопасности» в разделе «Категории» удалите исходные категории, создайте `Otdel1` (разряд 0), `Otdel2` (разряд 1), `Upravlenie` (разряд 2) и переименуйте их в `Отдел_1`, `Отдел_2`, `Управление`.

2. Создайте группу `office1`, назначьте её первичной для `user1`, создайте пользователей `user2` и `rukoffice1` с первичной группой `office1` и настройте им МРД:

- `user1`: макс. уровень — «Уровень_3», мин. и макс. категория — `Отдел_1`;

- `user2`: макс. уровень — «Уровень_3», мин. и макс. категория — `Отдел_2`;

- `rukoffice1`: макс. уровень — «Уровень_3», макс. категории — `Отдел_1`, `Отдел_2`, `Управление` (минимальные категории оставить пустыми).

- **📸 Скриншот 2.3:** Список созданных категорий (`Отдел_1`, `Отдел_2`, `Управление`) и окно настройки пользователя `rukoffice1`.

1. Откройте привилегированный терминал (`sudo fly-term`) и создайте иерархию общих каталогов `/home/work` с контейнерами `ccnr`:

```bash
mkdir -p /home/work
chown user:office1 /home/work
chmod 750 /home/work
pdpl-file 3:0:Отдел_1,Отдел_2,Управление:ccnr /home/work

cd /home/work
mkdir otdel1 otdel2 upr

chown user1:office1 otdel1
chmod 770 otdel1
pdpl-file 3:0:Отдел_1:ccnr otdel1

chown user2:office1 otdel2
chmod 770 otdel2
pdpl-file 3:0:Отдел_2:ccnr otdel2

chown rukoffice1:office1 upr
chmod 770 upr
pdpl-file 3:0:Управление:ccnr upr

mkdir -p {otdel1,otdel2,upr}/{У1,У2,У3}

pdpl-file 1:0:Отдел_1:0 /home/work/otdel1/У1
pdpl-file 2:0:Отдел_1:0 /home/work/otdel1/У2
pdpl-file 3:0:Отдел_1:0 /home/work/otdel1/У3
chown user1:office1 otdel1/У{1,2,3}
chmod 770 otdel1/У{1,2,3}

pdpl-file 1:0:Отдел_2:0 /home/work/otdel2/У1
pdpl-file 2:0:Отдел_2:0 /home/work/otdel2/У2
pdpl-file 3:0:Отдел_2:0 /home/work/otdel2/У3
chown user2:office1 otdel2/У{1,2,3}
chmod 770 otdel2/У{1,2,3}

pdpl-file 1:0:Управление:0 /home/work/upr/У1
pdpl-file 2:0:Управление:0 /home/work/upr/У2
pdpl-file 3:0:Управление:0 /home/work/upr/У3
chown rukoffice1:office1 upr/У{1,2,3}
chmod 770 upr/У{1,2,3}

usermod -a -G astra-console user1
usermod -a -G astra-console user2
usermod -a -G astra-console rukoffice1
pdp-ls -M /home/work

```

- **📸 Скриншот 2.4:** Вывод команды `pdp-ls -M /home/work` с установленными мандатными метками и флагом `ccnr`.

1. Последовательно войдите под `user1` (на уровнях 1, 2, 3 с категорией `Отдел_1`) и создайте файлы `11.txt`, `12.txt`, `13.txt` в соответствующих подкаталогах `У1`, `У2`, `У3` (выдав группе `office1` права на чтение и запись в свойствах файла в `fly-fm`), затем аналогично под `user2` создайте `21.txt`, `22.txt`, `23.txt` в `/home/work/otdel2/У{1,2,3}`.

2. Войдите под `rukoffice1` (уровень 2, категории `Отдел_1`, `Управление`), откройте терминал (Win+R → `fly-term`) и выполните:

```bash
pdp-id -a
pdp-id -l
pdp-id -c
pdp-id -ln
pdp-id -cn

```

- **📸 Скриншот 2.5:** Вывод команд `pdp-id` с числовыми и символьными значениями уровня и категорий для сессии `rukoffice1`.

1. Вернитесь в сессию администратора `user` (целостность «Высокий»), откройте привилегированный терминал (`sudo fly-term`) и выполните управление метками, уровнями, категориями и привилегиями из командной строки:

```bash
pdpl-user -l 0:2 rukoffice1
pdpl-user -c 0:2 rukoffice1
pdpl-user -z rukoffice1
pdpl-user -l 1:3 -c 0:7 rukoffice1

cd /etc/parsec/macdb
grep "rukoffice1" * | cut -d: -f3
grep "rukoffice1" * | cut -d: -f5
grep "rukoffice1" * | cut -d: -f4
grep "rukoffice1" * | cut -d: -f6

userlev
userlev Уровень_4 --add 4
userlev
userlev Уровень_4 --rename Новый_Уровень
pdpl-user -l 1:4 rukoffice1
userlev Новый_Уровень --modify 3
userlev Новый_Уровень --modify 5
pdpl-user rukoffice1
pdpl-user -l 1:5 rukoffice1
userlev Новый_Уровень -d
pdpl-user rukoffice1
pdpl-user -l 1:3 -c 0:7 rukoffice1

```

- **📸 Скриншот 2.6:** Результаты работы с утилитами `pdpl-user` и `userlev` (ошибка при попытке присвоить уже занятый номер уровня `3` и вывод `pdpl-user rukoffice1`).

1. Продолжите в привилегированном терминале работу с `usercat` и `usercaps`:

```bash
usercat
usercat otdel3 --add 0x8
usercat otdel3 --rename Отдел_3
pdpl-user -c 0:15 rukoffice1
pdpl-user -c 3:F rukoffice1
usercat Отдел_3 --modify 2
usercat Отдел_3 --modify 10
usercat Отдел_3 --modify 0x20
usercat Отдел_3 --delete
usercat Управление --modify 10
pdpl-user rukoffice1
usercat Управление --modify 4

usercaps
usercaps -l 9 user1
usercaps -m 2 user1
usercaps -m 11 user1
usercaps user1
usercaps -f user1
usercaps user1
usercaps -z user1
usercaps -L
usercaps -M

```

- **📸 Скриншот 2.7:** Вывод команд `usercat` и `usercaps` (назначение привилегий в шестнадцатеричном формате, полный набор `-f`, сброс `-z` и справочники `-L` / `-M`).

### Ответы на контрольные вопросы (Лабораторная работа № 2)

- **Уровни и категории по умолчанию:** При установке ОССН создаются 2 уровня целостности («Низкий» — 0, «Высокий» — 63), 4 уровня конфиденциальности («Уровень_0»..«Уровень_3» со значениями 0..3) и 2 неиерархические категории («Категория_1», «Категория_2»).

- **Особенности модификации и удаления уровней/категорий:** Нельзя присвоить уровню или категории числовое значение (разряд), которое уже занято другим уровнем или категорией. При удалении или изменении номера уровня/категории в справочнике (`/etc/parsec/mac_levels` или `/etc/parsec/mac_categories`) в профилях пользователей (`/etc/parsec/macdb/*`) остаются старые числовые значения, которые отображаются как безымянные числа до переназначения через `pdpl-user`.

- **Консольные команды управления МРД и привилегиями:** Для уровней системы — `userlev`, для категорий системы — `usercat`, для меток пользователей — `pdpl-user`, для меток файлов — `pdpl-file`, для привилегий пользователей — `usercaps` (сброс всех привилегий выполняется ключом `usercaps -z имя_пользователя`).

- **Работа `usercaps` в непривилегированном режиме:** Исполняемый файл `/usr/sbin/usercaps` не входит в стандартный `PATH` обычного пользователя и требует привилегий суперпользователя и высокой целостности для чтения/записи баз привилегий в `/etc/parsec/capdb`.

## Лабораторная работа № 3. Организация файловой системы ОССН для работы пользователей в рамках МРД и МКЦ

### Что выполнить на ВМ и где делать скриншоты

1. Войдите под `user` (уровень 0, целостность «Высокий»), откройте «Политику безопасности» → «Монитор безопасности» и проверьте, что «Режим МКЦ» и «Установленный на ФС высокий уровень МКЦ» включены.

- **📸 Скриншот 3.1:** Окно «Монитор безопасности» с активными индикаторами МКЦ.

1. В терминале Fly попробуйте создать группу `Office` и создайте группу `office`:

```bash
addgroup Office
sudo addgroup Office
sudo addgroup office

```

- **📸 Скриншот 3.2:** Ошибки при выполнении `addgroup Office` (отказ без `sudo` и запрет заглавных букв в имени группы) и успешное создание группы `office`.

1. В «Политике безопасности» разрешите `user` работать до уровня 3 со всеми категориями, затем создайте пользователей `manager1` (уровни 1–2, мин. и макс. категория 1) и `manager2` (уровни 1–2, мин. и макс. категория 2).

2. В привилегированном терминале (`sudo fly-term`) назначьте им первичную группу `office` и создайте структуру каталога `/home/share` с ACL и мандатными метками:

```bash
usermod -g office manager1
usermod -g office manager2

mkdir -p /home/share/otdel{1,2}/{ДСП,С}
pdpl-file 2:0:3:ccnra /home/share
pdpl-file 2:0:1:ccnra /home/share/otdel1
pdpl-file 2:0:2:ccnra /home/share/otdel2

pdpl-file 1:0:1:0 /home/share/otdel1/ДСП
pdpl-file 2:0:1:0 /home/share/otdel1/С
pdpl-file 1:0:2:0 /home/share/otdel2/ДСП
pdpl-file 2:0:2:0 /home/share/otdel2/С

setfacl -m g:office:rwx /home/share
setfacl -b /home/share/otdel{1,2}
setfacl -b /home/share/otdel{1,2}/{ДСП,С}
setfacl -m g:office:rwx /home/share/otdel{1,2}
setfacl -m g:office:rwx /home/share/otdel{1,2}/{ДСП,С}

pdp-ls -MnR /home/share/

```

- **📸 Скриншот 3.3:** Вывод команды `pdp-ls -MnR /home/share/` с отображением ACL (`+`) и числовых мандатных меток каталогов.

1. Переименуйте уровни 0, 1, 2 в `НС`, `ДСП`, `С`, а категории 1 и 2 — в `Отдел1` и `Отдел2` (через `fly-admin-smc` или утилитами `userlev` и `usercat`).

2. Войдите под `manager1` на уровне «ДСП» (категория `Отдел1`), создайте в `/home/share/otdel1/ДСП` текстовый файл `dsp-man1.txt` и документ LibreOffice `dsp-doc.odt`, затем перезайдите под `manager1` на уровень «С» и создайте в `/home/share/otdel1/С` файл `c-man1.txt`.

3. Вернитесь под `user` (целостность «Высокий»), создайте начальников отделов `ceo1` и `ceo2` (уровни `НС`–`С`, категории `Отдел1` и `Отдел2` соответственно) и выдайте им привилегии смены владельца и мандатной метки:

```bash
sudo adduser ceo1
sudo adduser ceo2
sudo pdpl-user -l 0:2 -c 1:1 ceo1
sudo pdpl-user -l 0:2 -c 2:2 ceo2
sudo usercaps -l 1 -m 8 ceo1
sudo usercaps -l 1 -m 8 ceo2
sudo usermod -g office -a -G astra-console ceo1
sudo usermod -g office -a -G astra-console ceo2
sudo usermod -a -G astra-console manager1
sudo usermod -a -G astra-console manager2

```

1. Войдите под `ceo1` на уровень «С» (`Отдел1`), создайте в `/home/share/otdel1/С` файл `test1.txt`, откройте его «Свойства» → «Мандатная метка» и попробуйте сменить уровень с «С» на «ДСП» (возникнет ошибка, так как родительский каталог «С» не имеет флага `ccnr`).

- **📸 Скриншот 3.4:** Ошибка «Не удалось изменить мандатную метку» при попытке понизить уровень файла `test1.txt` непосредственно внутри каталога `/home/share/otdel1/С`.

1. Скопируйте `test1.txt` в каталог `/home/share/otdel1` (где установлен `ccnra`), успешно смените ему в свойствах метку на «ДСП», затем перезайдите под `ceo1` на уровень «ДСП» и переместите файл в `/home/share/otdel1/ДСП`.

2. Войдите под `manager1` на уровень «С» (`Отдел1`), создайте в `/home/share/otdel1/С` документ `1.odt`, откройте его в LibreOffice и в терминале проверьте появление скрытого lock-файла:

```bash
ls -la /home/share/otdel1/С

```

- **📸 Скриншот 3.5:** Вывод `ls -la` с файлом `.~lock.1.odt#`, который мешает открывать документы с нижестоящего уровня «ДСП».

1. В LibreOffice откройте «Сервис» → «Параметры» → «LibreOffice» → «Расширенные возможности» → «Открыть экспертные настройки», найдите по фильтрам `uselocking` и `lock` параметры `UseLocking`, `UseDocumentOOoLockFile` и `UseDocumentSystemFileLocking` и переключите их в `false`.

- **📸 Скриншот 3.6:** Окно экспертных настроек LibreOffice с установленными значениями `false` для параметров блокировки файлов и успешное открытие `dsp-doc.odt` с уровня «С».

### Ответы на контрольные вопросы (Лабораторная работа № 3)

- **Утилита модификации и вход администратора:** Для настройки учётных записей используется `fly-admin-smc` (а также консольные `usermod`, `pdpl-user`, `usercaps`). Администратор должен входить с уровнем доступа 0 («НС»), без категорий и с уровнем целостности «Высокий».

- **Атрибуты общих разноуровневых каталогов:** Каталоги-контейнеры должны иметь максимальный охватывающий уровень конфиденциальности и специальный атрибут `ccnr` (или `ccnra` = `ccnr` + `ccnri`), позволяющий процессам с меньшим уровнем конфиденциальности просматривать каталог без нарушения правил МРД.

- **Права на смену меток и владельца файлов:** Пользователю необходимо назначить Linux-привилегию `cap_chown` (бит 0, маска `-l 1`) и PARSEC-привилегию `parsec_cap_chmac` (бит 3, маска `-m 8`) командой `usercaps -l 1 -m 8 имя_пользователя`.

- **Настройка LibreOffice для МРД:** По умолчанию при открытии документа LibreOffice пытается создать временный lock-файл в том же каталоге, что блокируется правилом запрета записи сверху вниз при чтении документа с нижестоящего уровня. Отключение `UseLocking`, `UseDocumentOOoLockFile` и `UseDocumentSystemFileLocking` в экспертных настройках решает эту проблему.

## Лабораторная работа № 4. Администрирование ОССН в рамках реализации МКЦ

### Что выполнить на ВМ и где делать скриншоты

1. Войдите под `user` (уровень 0, целостность «Высокий»), откройте «Политику безопасности» → «Мандатный контроль целостности» и нажмите «Установить» (либо выполните `sudo set-fs-ilev` в терминале) для разметки системных файлов уровнем целостности 63.

- **📸 Скриншот 4.1:** Процесс установки меток МКЦ на файловую систему в `fly-admin-smc`.

1. Выйдите из системы и войдите под `user` с уровнем целостности «Низкий» (0).

2. Попробуйте переименовать уровень в `fly-admin-smc`, затем откройте терминал Fly и выполните команды проверки как без `sudo`, так и с `sudo` (`sudo fly-term` или клавиши Win+T):

```bash
pdp-id -a
pdp-id -l
pdp-id -c
pdp-id -ln
pdp-id -cn
userlev Уровень_4 -a 4
sudo userlev
sudo userlev Уровень_4 -a 4
sudo pdp-id
sudo id

```

- **📸 Скриншот 4.2:** Отказ в создании нового уровня через `sudo userlev Уровень_4 -a 4` и вывод `sudo pdp-id`, показывающий, что даже у `uid=0(root)` уровень целостности равен `0 (Низкий)`.

1. Оставаясь в сессии с низкой целостностью, проверьте метки целостности корневого каталога и `/etc` и попробуйте отредактировать `/etc/passwd`:

```bash
sudo pdp-ls -M /
sudo pdp-ls -Mn /
sudo pdp-ls -Mn / | cut -d: -f2 | sort -n | grep -v "итого" | tail -1
sudo pdp-ls -M / | grep ":Высокий:"
sudo pdp-ls -M /etc | grep ":Высокий:" | head -n 15
sudo pdp-ls -M /etc/passwd
sudo sh -c 'echo "test" >> /etc/passwd'

```

- **📸 Скриншот 4.3:** Вывод `pdp-ls -M /etc/passwd` (метка целостности «Высокий» / 63) и отказ в записи в `/etc/passwd` из-за защиты МКЦ.

1. Перезайдите под `user` с уровнем целостности «Высокий» (63), в «Политике безопасности» переименуйте «Уровень_3» в «Уровень_Макс», создайте «Уровень_4» (значение 4) и установите для `user` максимальный уровень 2.

2. В терминале проверьте уровень целостности процесса, сравните права без `sudo` и с `sudo` и найдите файлы хранения настроек МРД/МКЦ в `/etc/parsec`:

```bash
pdp-id | awk '{print $3, $4}'
sudo pdpl-ps $(ps aux | grep fly-term | grep -v "grep" | head -n 1 | awk '{print $2}') | cut -d: -f2
cat /etc/shadow
sudo head -n 3 /etc/shadow
pdp-ls -M /etc | head -n 10
sudo pdp-ls -M /etc | head -n 10
sudo grep -rn "Высокий" /etc/parsec/
sudo ls -la /etc/parsec/macdb /etc/parsec/micdb

```

- **📸 Скриншот 4.4:** Вывод уровня целостности `63` / `Высокий` командами `pdp-id` и `pdpl-ps`, а также результаты поиска файлов в `/etc/parsec/`.

- В конце верните название «Уровень_3», удалите «Уровень_4» и верните `user` исходные настройки.

### Ответы на контрольные вопросы (Лабораторная работа № 4)

- **Запуск «Политики безопасности» из терминала и создание уровня в GUI:** Запускается командой `sudo fly-admin-smc`. Уровень создаётся в разделе «Мандатные атрибуты» → «Уровни конфиденциальности» кнопкой «Добавить» (`+`) на панели инструментов.

- **Определение текущих уровней сессии:** Выполняется командой `pdp-id` (для конкретного процесса — `pdpl-ps PID`).

- **Отличие работы на разной целостности без `sudo` и с `sudo`:** На «Низком» уровне целостности (0) даже с `sudo` (`uid=0`) процесс не может изменять системные файлы с «Высоким» уровнем целостности (63), так как МКЦ запрещает запись снизу вверх по целостности. На «Высоком» уровне целостности (63) без `sudo` изменение системных файлов запрещено дискреционными правами ОС (владелец `root`), поэтому для администрирования необходимы одновременно и уровень целостности «Высокий», и повышение полномочий через `sudo`.

- **Файлы хранения МРД и МКЦ:** Справочники уровней и категорий системы — `/etc/parsec/mac_levels`, `/etc/parsec/mac_categories`, уровней целостности — `/etc/parsec/ilev`. Индивидуальные параметры пользователей хранятся в `/etc/parsec/macdb/UID` (МРД) и `/etc/parsec/micdb/UID` (максимальный уровень целостности МКЦ).

## Лабораторная работа № 5. Настройка механизмов организации ЗПС. Контроль целостности КСЗ

### Что выполнить на ВМ и где делать скриншоты

1. Войдите под `user` (целостность «Высокий»), запустите привилегированный терминал (`sudo fly-term`) и протестируйте статический контроль целостности (`md5sum`, `shasum`, `gostsum`):

```bash
cd /home/user
mkdir -p /home/user/checksum
cp -r /etc/* /home/user/checksum/ 2>/dev/null

md5sum /home/user/checksum/* > /home/user/md5check 2> /home/user/error.md5
head -n 10 /home/user/md5check
head -n 10 /home/user/error.md5

shasum -a 512256 /home/user/checksum/* > /home/user/sha512256check 2>/dev/null
head -n 10 /home/user/sha512256check

sed -i '/^root:/d' /home/user/checksum/passwd

md5sum -c /home/user/md5check > /home/user/fullcheck 2>/dev/null
shasum -a 512256 -c /home/user/sha512256check >> /home/user/fullcheck 2>/dev/null

grep 'ПОВРЕЖДЕН\|ПОВРЕЖДЁН\|FAILED' /home/user/fullcheck > /home/user/tmpcheck
wc -l /home/user/tmpcheck
cat /home/user/tmpcheck

gostsum /home/user/checksum/shadow -o /home/user/gostcheck
cat /home/user/gostcheck

```

- **📸 Скриншот 5.1:** Содержимое файлов `tmpcheck` (обнаружение модификации `passwd` алгоритмами MD5 и SHA-512/256) и `gostcheck` (хеш ГОСТ Р 34.11-2012).

1. Подключите ISO-образ установочного диска Astra Linux к ВМ, запустите утилиту `fly-admin-int-check` («Панель управления» → «Безопасность» → «Проверка целостности системы»), укажите точку монтирования `/media/cdrom` (отметьте «монтировать»), добавьте в «Принудительно» `/usr/lib/.*`, удалите из «Игнорировать» `/tmp/.*`, отметьте отчёт `txt` (`/home/user/report.txt`).

2. Перед нажатием «Начать проверку» удалите первые 2 строки из `/usr/share/doc/libcap2/copyright` (сохранив резервную копию), запустите проверку в утилите, дождитесь окончания и отфильтруйте отчёт:

```bash
cp /usr/share/doc/libcap2/copyright /home/user/copyright.bak
sed -i '1,2d' /usr/share/doc/libcap2/copyright

```

После завершения проверки в `fly-admin-int-check` выполните:

```bash
grep 'Файлы, целостность которых нарушена' /home/user/report.txt -A 4 > /home/user/report-2
grep 'Контр. сумма' /home/user/report.txt -A 4 >> /home/user/report-2
grep '/usr/share/doc/libcap2/copyright' /home/user/report.txt >> /home/user/report-2
cat /home/user/report-2
cp /home/user/copyright.bak /usr/share/doc/libcap2/copyright

```

- **📸 Скриншот 5.2:** Окно `fly-admin-int-check` и вывод файла `/home/user/report-2` с обнаруженным нарушением целостности `/usr/share/doc/libcap2/copyright`.

1. Отредактируйте `/etc/afick.conf`: установите `running_files := 0`, в секции `alias` задайте `ETC = p+d+i+n+u+g+m+md5` и `MyRule = p+d+i+u+g+s+b+gost+m+e+t`, а в секции файлов замените `/boot GOST` на `/boot PARSEC`, добавьте `/etc/fstab MyRule` и раскомментируйте `/lib MyRule`.

2. Обновите базу AFICK, временно измените `/etc/fstab`, запустите проверку в `afick-tk` (действие «сравнение с базой») и проверьте лог-файл:

```bash
afick -u
cp /etc/fstab /home/user/fstab.bak
sed -i '1,2d' /etc/fstab
afick-tk

```

После проверки в `afick-tk` верните `/etc/fstab` и выведите запись из архива логов:

```bash
cp /home/user/fstab.bak /etc/fstab
ls -lt /var/lib/afick/archive | head -n 5
grep -A 15 "changed file : /etc/fstab" /var/lib/afick/archive/afick.* | tail -n 16

```

- **📸 Скриншот 5.3:** Окно `afick-tk` с обнаруженным изменением `/etc/fstab` и детальная секция `changed file : /etc/fstab` из лога `/var/lib/afick/archive/`.

1. Изучите модуль `digsig_verif`, импортируйте ключи из `/etc/digsig`, проверьте подпись `/bin/dash`, создайте собственный ключ `rootserver` и подпишите копию `/root/1.elf`:

```bash
lsmod | grep "digsig_verif"
modinfo digsig_verif
gpg --list-sigs
gpg --import /etc/digsig/primary_key_2018.gpg
gpg --import /etc/digsig/partners_rbt_root_key_2018.gpg
gpg --import /etc/digsig/build_system_rbt_root_key_2018.gpg
gpg --list-keys
gpg --list-sigs
bsign -w $(which dash)
cp /etc/digsig/build_system_rbt_root_key_2018.gpg /etc/digsig/keys/
gpg --full-generate-key

```

В диалоге `gpg` выберите `15` (GOST R 34.10-2012), срок `0`, имя `rootserver`, email `root@server.test`. Далее подпишите `/root/1.elf`:

```bash
cp /bin/dash /root/1.elf
bsign --sign /root/1.elf
bsign -w /root/1.elf

```

- **📸 Скриншот 5.4:** Вывод `gpg --list-sigs` и `bsign -w /root/1.elf` с подписью ключа `rootserver`.

1. Протестируйте блокировку неподписанного мастер-ключом файла `/root/1.elf` при включении ЗПС (чтобы не перезагружать ВМ несколько раз, можно активировать режим через `sysfs` или через `initramfs` согласно п. 29–37):

```bash
cat /etc/digsig/build_system_rbt_root_key_2018.gpg > /sys/digsig/keys
echo "1" > /sys/digsig/elf_mode
cat /sys/digsig/elf_mode
/root/1.elf
echo "0" > /sys/digsig/elf_mode
/root/1.elf
exit

```

- **📸 Скриншот 5.5:** Отказ в запуске `/root/1.elf` (`Operation not permitted`) при `/sys/digsig/elf_mode` равном `1` и успешный запуск при значении `0`.

1. В обычном терминале пользователя `user` сгенерируйте ключи `xattr-key` и `xattr-key-sign` (алгоритм 15), подпишите ключ и файл `~/passwd` в расширенных атрибутах (`xattr`):

```bash
cp /etc/passwd ~/passwd
chown user:user ~/passwd
gpg --full-generate-key
gpg --full-generate-key
gpg --sign-key "xattr-key-sign"
gpg --export "xattr-key-sign" > ~/xattr-key-sign.gpg
gpg --export "xattr-key" > ~/xattr-key.gpg
gpg --list-sigs
bsign --hash -x ~/passwd
bsign --sign -x ~/passwd
bsign -w -x ~/passwd
sudo cp ~/xattr-key-sign.gpg ~/xattr-key.gpg /etc/digsig/xattr_keys/

```

Откройте менеджер файлов `fly-fm`, вызовите «Свойства» файла `~/passwd` → вкладка «Подпись», нажмите «Загрузить ключи» и «Информация».

- **📸 Скриншот 5.6:** Вкладка «Подпись» файла `~/passwd` в `fly-fm` с подтверждением корректности хеша и ЭП.

### Ответы на контрольные вопросы (Лабораторная работа № 5)

- **Отличия `md5sum`, `shasum`, `gostsum`:** `md5sum` считает хеш MD5, `shasum` позволяет выбирать алгоритм из семейства SHA (через ключ `-a`), а `gostsum` вычисляет хеши по ГОСТ Р 34.11-94 и ГОСТ Р 34.11-2012 (256/512 бит). При этом `gostsum` выполняет только вычисление контрольных сумм (проверка соответствия эталонному файлу `gostsums.txt` на DVD-дистрибутиве выполняется утилитой `fly-admin-int-check`).

- **Псевдонимы и правила AFICK:** Действие `e` (`parsec_mac`) проверяет мандатные метки, `t` (`parsec_aud`) — флаги аудита, `gost` — контрольную сумму по ГОСТ Р 34.11. Специфическими правилами PARSEC являются `PARSEConly`, `PARSEC` и `GOST`. Инициализация и обновление базы выполняются ключами `afick -i` и `afick -u`, а регламентный запуск обеспечивается скриптом в `/etc/cron.daily/afick`.

- **Модуль `digsig_verif`:** Является невыгружаемым модулем ядра, использует ключи формата OpenPGP (`.gpg`), управляется через виртуальную ФС `sysfs` (`/sys/digsig/`) и скрипт `/usr/share/initramfs-tools/hooks/digsig_initramfs` при сборке образа `initrd`.

## Лабораторная работа № 6. Настройка сетевого взаимодействия

### Что выполнить на ВМ и где делать скриншоты

Для работы используются 3 ВМ: `AstraClient1` (`eth0`), `AstraRouter` (`eth0` в сторону Client1, `eth1` в сторону Client2) и `AstraClient2` (`eth0`).

1. На **AstraClient1** в привилегированном терминале (`sudo fly-term`) настройте IP, маршрут в сеть `20.0.0.0/8` и запустите SSH-сервер:

```bash
ip link list
ip address add 10.0.0.2/8 dev eth0
ip link set up eth0
ip route add 20.0.0.0/8 via 10.0.0.1
ip route
route -n
apt-get install openssh-server
service ssh start
ss -lp | grep ssh

```

- **📸 Скриншот 6.1 (AstraClient1):** Таблица маршрутизации (`ip route`) и открытый порт 22 в выводе `ss -lp`.

1. На **AstraClient2** настройте интерфейс `eth0` и маршрут в сеть `10.0.0.0/8` через пакет `net-tools`:

```bash
ifconfig eth0 20.0.0.2 netmask 255.0.0.0 broadcast 20.0.0.255 up
route add -net 10.0.0.0/8 gw 20.0.0.1
route -n
ip route

```

1. На **AstraRouter** пропишите статические адреса в `/etc/network/interfaces` и включите маршрутизацию пакетов (`ip_forward`):

```bash
cat << 'EOF' > /etc/network/interfaces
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
EOF

service networking restart
sysctl -w net.ipv4.ip_forward=1
sed -i 's/#net.ipv4.ip_forward=1/net.ipv4.ip_forward=1/' /etc/sysctl.conf
ping -c 3 10.0.0.2
ping -c 3 20.0.0.2
mii-tool eth0

```

1. На **AstraClient2** проверьте пинг до `10.0.0.2`, подключитесь по SSH к `AstraClient1`, проверьте активную сессию и ARP-таблицу:

```bash
ping -c 3 10.0.0.2
ssh -l user 10.0.0.2

```

Внутри SSH-сессии на `AstraClient1` выполните:

```bash
whoami
ls -al
ss -ta
exit

```

После выхода на `AstraClient2` выполните:

```bash
arp -a
cat /proc/net/arp

```

- **📸 Скриншот 6.2 (AstraClient2):** Успешное подключение по SSH с `20.0.0.2` на `10.0.0.2`, вывод `ss -ta` и таблица ARP.

1. Переходите к настройке DNS (`bind9`) и механизма `privsock`: на **AstraRouter** измените адрес `eth0` на `192.168.1.3/24`, установите `bind9` и создайте файлы зон:

```bash
ip addr flush dev eth0
ip addr add 192.168.1.3/24 dev eth0
apt-get install bind9

cat << 'EOF' > /etc/bind/db.aw.ru
$TTL 30
$ORIGIN aw.ru.
@ IN SOA aw.ru. admin.aw.ru. (
    2018110201 ;
    1d ;
    1h ;
    1w ;
    2h ;
)
@        IN NS aw.ru.
@        IN A  192.168.1.3
router   IN A  192.168.1.3
station1 IN A  192.168.1.10
EOF

cat << 'EOF' > /etc/bind/1.168.192.in-addr.arpa.zone
1.168.192.in-addr.arpa. 10800 IN SOA aw.ru. admin.aw.ru. (
    2018110201 ;
    1d ;
    1h ;
    1w ;
    2h ;
)
   NS  aw.ru.
3  PTR aw.ru.
3  PTR router.aw.ru.
10 PTR station1.aw.ru.
EOF

cat << 'EOF' >> /etc/bind/named.conf.local
zone "aw.ru" {
    type master;
    file "/etc/bind/db.aw.ru";
};
zone "1.168.192.in-addr.arpa" {
    type master;
    file "/etc/bind/1.168.192.in-addr.arpa.zone";
};
EOF

service bind9 restart

```

1. На **AstraClient1** через апплет «Сетевые соединения» (`nm-applet`) задайте IP `192.168.1.10`, маску `255.255.255.0`, шлюз и DNS-сервер `192.168.1.3`, домен поиска `aw.ru`. Проверьте профили в `/etc/NetworkManager/system-connections/`, протестируйте `ping router.aw.ru` от `user` (уровень 0), затем создайте пользователя `test` с уровнем 2:

```bash
sudo ls -la /etc/NetworkManager/system-connections/
ping -c 2 station1.aw.ru
ping -c 2 router.aw.ru
sudo adduser test
sudo usermod -a -G astra-console test
sudo pdpl-user -l 0:2 test

```

1. Войдите на **AstraClient1** под `test` на уровне доступа `2` и попробуйте выполнить `ping router.aw.ru` (возникнет ошибка разрешения имени, так как служба `named` на сервере работает на уровне 0 без `privsock`).

2. На **AstraRouter** включите механизм `privsock` для `bind9` (исправлена опечатка методички в пути `/usr/lib/parsec/bin`):

```bash
echo "" >> /etc/parsec/privsock.conf
echo "/usr/sbin/named" >> /etc/parsec/privsock.conf
cat /etc/parsec/privsock.conf
echo 'PATH=/usr/lib/parsec/bin:$PATH' >> /etc/default/bind9
service bind9 restart

```

1. Повторите `ping station1.aw.ru` и `ping router.aw.ru` на **AstraClient1** в сессии пользователя `test` (уровень 2) — теперь запросы к DNS проходят успешно.

- **📸 Скриншот 6.3:** Настроенный `/etc/parsec/privsock.conf` на `AstraRouter` и успешный `ping router.aw.ru` из сессии с мандатным уровнем 2 на `AstraClient1`.

### Ответы на контрольные вопросы (Лабораторная работа № 6)

- **Пакеты `iproute2` и `net-tools`:** Пакет `iproute2` (утилиты `ip`, `ss`, `tc`, `arp`) — современный набор инструментов управления сетью через интерфейс ядра Netlink, поддерживающий бесклассовую адресацию CIDR и множественные таблицы маршрутизации. Пакет `net-tools` (`ifconfig`, `route`, `mii-tool`) — устаревший набор утилит.

- **Команды настройки IP и маршрутов:** В `iproute2` — `ip address add IP/MASK dev IFACE` и `ip route add NET/MASK via GW`; в `net-tools` — `ifconfig IFACE IP netmask MASK` и `route add -net NET/MASK gw GW`.

- **Файлы NetworkManager и IP forwarding:** Настройки соединений `nm-applet` сохраняются в `/etc/NetworkManager/system-connections/`. Пересылка пакетов между интерфейсами включается параметром ядра `net.ipv4.ip_forward=1` в `/etc/sysctl.conf`.

- **Механизм `privsock`:** Позволяет сетевым службам (например, `bind9`), не поддерживающим мандатный контекст ГОСТ Р 58256-2018 напрямую, принимать запросы от клиентских сессий с любыми мандатными уровнями. Для этого путь к бинарному файлу службы добавляется в `/etc/parsec/privsock.conf`, а в переменные окружения старта службы добавляется `PATH=/usr/lib/parsec/bin:$PATH`.

## Лабораторная работа № 7. Конфигурирование службы Astra Linux Directory (ALD)

### Что выполнить на ВМ и где делать скриншоты

Используются 3 ВМ в одной подсети `10.0.0.0/8`: `AstraServer` (`10.0.0.10`), `AstraClient1` (`10.0.0.1`), `AstraClient2` (`10.0.0.2`).

1. Настройте статические IP-адреса на всех трёх ВМ, затем на каждой ВМ настройте `/etc/hostname` и `/etc/hosts`:

- На `AstraServer` запишите в `/etc/hostname` строку `astra-server`;

- На `AstraClient1` — `astra-client1`;

- На `AstraClient2` — `astra-client2`.
  На всех трёх ВМ приведите `/etc/hosts` к виду (закомментировав `127.0.1.1`):

```bash
cat << 'EOF' > /etc/hosts
127.0.0.1       localhost
#127.0.1.1      astra
10.0.0.10       astra-server.example.ru astra-server
10.0.0.1        astra-client1.example.ru astra-client1
10.0.0.2        astra-client2.example.ru astra-client2
EOF

```

Перезагрузите все ВМ и проверьте `hostname` и `ping astra-server.example.ru`.

- **📸 Скриншот 7.1:** Содержимое `/etc/hosts`, вывод `hostname` и успешный пинг по короткому и полному доменному имени.

1. На **AstraServer** в привилегированном терминале установите пакеты контроллера домена и инициализируйте ALD:

```bash
apt-get install ald-server-common smolensk-security-ald

```

В файле `/etc/ald/ald.conf` проверьте/установите `DOMAIN=.example.ru` и `SERVER=astra-server.example.ru`, затем выполните:

```bash
ald-init commit-config
ald-init init

```

При запросе `ald-init init` введите `yes`, пароль базы Kerberos — `kerberosroot`, пароль администратора ALD — `ald-root`.

- **📸 Скриншот 7.2 (AstraServer):** Успешное завершение `ald-init init` со статусом «Astra Linux Directory сервер успешно инициализирован».

1. На **AstraClient1** установите клиент ALD, укажите в `/etc/ald/ald.conf` параметры `DOMAIN=.example.ru` и `SERVER=astra-server.example.ru` и подключитесь к домену:

```bash
apt-get install ald-client-common
ald-client commit-config
ald-client start

```

1. На **AstraClient2** установите клиент и введите машину в домен командой `join`:

```bash
apt-get install ald-client-common
ald-client join astra-server.example.ru
head -25 /etc/ald/ald.conf

```

1. На **AstraServer** откройте «Политику безопасности» → вкладка «Домен ALD», подключитесь под `admin/admin` (пароль `ald-root`), создайте пользователя `userald` и во вкладке «Привилегии домена» → «Компьютеры» добавьте `astra-server.example.ru`, `astra-client1.example.ru` и `astra-client2.example.ru`.

- **📸 Скриншот 7.3 (AstraServer):** Вкладка «Домен ALD» в `fly-admin-smc` со списком компьютеров домена и настроенным пользователем `userald`.

1. Войдите под `userald` на `AstraClient2`, создайте в «Документы» файл `file-from-al3.txt` со строкой `Создан на ЦК 3`, проверьте его появление на `AstraClient1`, а на `AstraServer` проверьте сетевой каталог:

```bash
cd /ald-export-home
ls -la
pdp-ls -M
sudo cat /ald-export-home/userald/l0i0c0x0t0x0/Документы/file-from-al3.txt

```

- **📸 Скриншот 7.4 (AstraServer):** Вывод `pdp-ls -M /ald-export-home` и содержимое файла `file-from-al3.txt` в сетевом домашнем каталоге доменного пользователя.

1. На **AstraServer** выполните администрирование домена через консольную утилиту `ald-admin`:

```bash
sudo ald-admin user-add userald2
sudo ald-admin user-list
sudo ald-admin host-list
sudo ald-admin hgroup-add ald_host_group1 --host=astra-client1.example.ru --host=astra-client2.example.ru
sudo ald-admin hgroup-mod ald_host_group1 --add-hosts --hosts=astra-server.example.ru
sudo ald-admin user-ald-cap userald2 --host-group=ald_host_group1 --add-hosts
sudo ald-admin test-integrity

```

В «Политике безопасности» («Домен ALD») задайте для `userald2` уровни доступа 0–3, для `userald` — 0–2 и повторно проверьте `sudo ald-admin test-integrity`.

- **📸 Скриншот 7.5 (AstraServer):** Вывод команд `ald-admin user-list`, `ald-admin host-list` и `ald-admin test-integrity` без предупреждений.

### Ответы на контрольные вопросы (Лабораторная работа № 7)

- **Назначение и службы контроллера ALD:** Обеспечивает единое пространство пользователей, централизованную аутентификацию, хранение мандатных атрибутов и сетевых домашних каталогов. Базируется на службах LDAP (`slapd` — база данных домена), Kerberos (`krb5` — доверенная аутентификация), NTP (синхронизация времени), Samba/CIFS (`smbd`, `nmbd` — сетевые домашние каталоги), `nscd`/`nslcd` и `aldd`.

- **Особенности имён хостов в ALD:** Команда `hostname` должна возвращать короткое имя (например, `astra-server`), а разрешение имён в `/etc/hosts` (или DNS) должно первым возвращать полное доменное имя FQDN (`astra-server.example.ru`), при этом строка `127.0.1.1` в `/etc/hosts` должна быть закомментирована.

- **Отличия контроллера и клиента ALD:** На контроллере устанавливается пакет `ald-server-common`, а инициализация баз LDAP и Kerberos выполняется командой `ald-init init`. На клиенте устанавливается `ald-client-common`, а подключение к уже существующему контроллеру выполняется командами `ald-client commit-config` / `ald-client join`.

## Лабораторная работа № 8. Управление программными пакетами. Настройка системных служб

### Что выполнить на ВМ и где делать скриншоты

1. Войдите под `user` (целостность «Высокий»), проверьте права на `/etc/apt/sources.list`, затем в привилегированном терминале (`sudo fly-term`) протестируйте `apt-cdrom` и `apt-get`:

```bash
ls -l /etc/apt/sources.list
sudo fly-term

```

В привилегированном терминале (при подключённом DVD-образе дистрибутива) выполните:

```bash
sed -i 's/^deb cdrom/#deb cdrom/' /etc/apt/sources.list
apt-get update
apt-cdrom add
apt-get update
apt-get install vim-gtk

```

1. Откройте второй привилегированный терминал, запустите в нём `aptitude` (не закрывая его), а в первом терминале попробуйте удалить `vim-gtk`:

```bash
apt-get remove vim-gtk

```

- **📸 Скриншот 8.1:** Ошибка блокировки `/var/lib/dpkg/lock` в первом терминале при открытом `aptitude` во втором терминале.

1. Закройте `aptitude` (`q`), выполните в первом терминале операции с `apt-cache` и `apt-get`:

```bash
apt-get remove vim-gtk vim-gui-common
apt-cache search "libapache2-mod-*"
apt-get install texstudio
apt-get clean
apt-get autoclean
apt-get purge libquazip5-1
apt-get install texstudio
apt-cache show texstudio
apt-cache showpkg texstudio
apt-get remove texstudio
apt-get -f install
apt-get autoremove
apt-get remove nano

```

1. Протестируйте низкоуровневую установку через `dpkg` напрямую из каталога пакетов на DVD-диске:

```bash
cd /media/cdrom/pool/main/n/nano
dpkg -i nano_*.deb
cd /media/cdrom/pool/main/v/vim
dpkg --install vim-gtk_*.deb

```

Пакет `vim-gtk` выдаст ошибку неудовлетворённых зависимостей (`vim-gui-common`). Доустановите зависимость и сконфигурируйте пакет:

```bash
dpkg --install vim-gui-common_*.deb
dpkg --configure vim-gtk
dpkg -L vim-gtk
aptitude show vim-gtk
aptitude search "^vim"
aptitude search "gtk" | head -n 15
dpkg -S /usr/share/lintian/overrides/vim-gtk
dpkg -S "*/vim"

```

- **📸 Скриншот 8.2:** Ошибка зависимостей при установке `vim-gtk` через `dpkg`, последующая доустановка `vim-gui-common`, `dpkg --configure vim-gtk` и вывод `aptitude search "^vim"`.

1. Запустите графический менеджер пакетов `synaptic` («Панель управления» → «Система» → «Менеджер пакетов Synaptic»), откройте «Настройки» → «Репозитории» и проверьте список источников.

- **📸 Скриншот 8.3:** Окно «Репозитории» в утилите `Synaptic`.

1. Проверьте управление системными службами через консоль и утилиту `systemdgenie`:

```bash
service --status-all
service avahi-daemon status
cat /etc/init.d/avahi-daemon
service --status-all | grep ssh
ls /etc/rc2.d | grep ssh
update-rc.d ssh enable
service ssh stop
service ssh start
service ssh restart
head -n 20 /etc/init.d/ssh
update-rc.d ntp enable
systemdgenie &

```

В окне `SystemdGenie` найдите `ssh.service` (контекстное меню → «Редактировать файл юнита», посмотрите секцию `[Unit]` и параметр `After`), затем найдите службу `ntp.service` и выберите «Маскировать юнит». Проверьте маскировку в терминале:

```bash
systemctl list-units --all | grep ntp

```

- **📸 Скриншот 8.4:** Окно `SystemdGenie` с замаскированным юнитом `ntp` и вывод `systemctl` в терминале.

### Ответы на контрольные вопросы (Лабораторная работа № 8)

- **Одновременная работа утилит и хранение репозиториев:** Одновременная модификация пакетов несколькими утилитами (`apt-get`, `aptitude`, `dpkg`, `synaptic`) невозможна из-за монопольной блокировки файла `/var/lib/dpkg/lock`. Список репозиториев хранится в `/etc/apt/sources.list`, добавление оптических дисков выполняется через `apt-cdrom add`, а перечитывание списков пакетов — через `apt-get update`.

- **Работа с зависимостями и удаление:** Автоматическое разрешение зависимостей поддерживают `apt-get`, `aptitude` и `synaptic`, тогда как `dpkg` устанавливает только указанный `.deb`-файл без скачивания зависимостей. Команда `apt-get remove` удаляет пакет с сохранением конфигурационных файлов, `apt-get purge` — полностью удаляет пакет вместе с его конфигурацией, а `apt-get autoremove` удаляет неиспользуемые автоматические зависимости.

- **Управление службами:** Статус проверяется командами `systemctl status имя_службы`, `service имя_службы status` или `service --status-all`. Запуск, остановка и перезапуск выполняются через `systemctl start/stop/restart имя_службы` (или `service имя_службы start/stop/restart`), а просмотр всех юнитов и уровней запуска — через `systemctl list-units`, содержимое `/etc/rc*.d/` или графическую утилиту `systemdgenie`.

## Лабораторная работа № 9. Настройка защищённого режима работы ОССН в соответствии с Astra Linux Red-Book

### Что выполнить на ВМ и где делать скриншоты

1. **Разметка диска и установка (если выполняется на новой ВМ):** При установке выберите разметку «Вручную» и создайте разделы: `/boot` (300 МБ, первичный, Ext4), зашифрованный раздел `/home` (`sda2_crypt`, 2 ГБ, ключевая фраза), зашифрованный раздел подкачки (`sda3_crypt`, 2.5 ГБ, произвольный ключ), `/tmp` (1 ГБ, логический, Ext4), `/var/tmp` (1 ГБ, логический, Ext4) и `/` (оставшееся место, Ext4), а также задайте пароль загрузчика GRUB.

- **📸 Скриншот 9.1:** Таблица разметки диска с защитно преобразованными томами `sda2_crypt` и `sda3_crypt` (либо вывод `lsblk -f` и `/etc/fstab` на уже установленной ВМ).

1. Войдите под администратором `user` с уровнем целостности «Высокий». В «Панели управления» → «Система» → «Загрузчик GRUB2» выберите загрузку ядра `Hardened` («Время ожидания» — «Немедленно»), снимите флаги поиска других ОС и генерации `recovery mode`.

2. Откройте привилегированный терминал (`sudo fly-term`) и настройте параметры монтирования в `/etc/fstab` (для `/boot` — `ro`, для `/home`, `/tmp`, `/var/tmp` — `rw,noexec,nodev,nosuid`, плюс `secdelrnd` или `secdel=1` для гарантированного удаления на `/home`):

```bash
cp /boot/grub/grub.cfg /boot/grub/grub.cfg.bak
cp /etc/fstab /etc/fstab.bak
cat /etc/fstab

```

- **📸 Скриншот 9.2:** Отредактированный файл `/etc/fstab` с опциями `ro`, `noexec,nodev,nosuid` и `secdel=1`.

1. Активируйте системные блокировки КСЗ и проверьте их статус в терминале:

```bash
astra-interpreters-lock enable
systemctl is-enabled astra-interpreters-lock

astra-nochmodx-lock enable
cat /etc/parsec/nochmodx

astra-macros-lock enable

astra-ptrace-lock enable
systemctl is-enabled astra-ptrace-lock

cat << 'EOF' >> /etc/security/limits.conf
* hard core 0
* hard fsize 50000000
* hard nproc 1000
EOF

astra-ulimits-control enable
systemctl is-enabled astra-ulimits-control

```

- **📸 Скриншот 9.3:** Вывод терминала со статусом `enabled` для служб `astra-interpreters-lock`, `astra-ptrace-lock`, `astra-ulimits-control` и включённой блокировкой `nochmodx`.

1. Включите межсетевой экран (`gufw` через «Панель управления» → «Прочее» → «Настройка межсетевого экрана» или командой `ufw enable`).

- **📸 Скриншот 9.4:** Включённый межсетевой экран в окне `gufw` (или вывод `ufw status verbose`).

1. В «Политике безопасности» (`fly-admin-smc`) откройте «Политики учётной записи» → «Блокировка» и настройте `pam_tally`: количество неуспешных попыток — `2`, время блокировки — `60` секунд.

- **📸 Скриншот 9.5:** Окно «Политика безопасности» с настроенными параметрами блокировки учётных записей и включёнными пунктами в «Мониторе безопасности».

1. Протестируйте защитное GPG-преобразование документа в менеджере файлов `fly-fm`: в каталоге «Документы» создайте файл `Документ LibreOffice.odt`, нажмите на него правой кнопкой мыши → «Действия» → «Защитное кодирующее преобразование», дважды введите пароль и убедитесь в появлении файла `Документ LibreOffice.odt.gpg`.

- **📸 Скриншот 9.6:** Зашифрованный файл `Документ LibreOffice.odt.gpg` в менеджере файлов `fly-fm`.

1. Настройте защитные параметры ядра в `/etc/sysctl.conf`, ограничьте доступ к модулю `_ctypes` в Python и установите метки МКЦ на файловую систему:

```bash
cat << 'EOF' >> /etc/sysctl.conf
fs.suid_dumpable = 0
kernel.randomize_va_space = 2
net.ipv4.ip_forward = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
EOF
sysctl -p

find /usr/lib/python* -type f -name "_ctypes*" -exec sudo dpkg-statoverride --update --add root root 640 {} \;
find /usr/lib/python* -type f -name "_ctypes*" | xargs ls -l

set-fs-ilev
```

- **📸 Скриншот 9.7:** Вывод `sysctl -p` и установленные права `640` (`-rw-r----- root root`) на библиотеку `_ctypes`.

### Ответы на контрольные вопросы (Лабораторная работа № 9)

- **Особенности установки ОССН по Red-Book:** Установка пароля BIOS и загрузчика GRUB, включение аппаратного NX/XD-бита, выделение отдельных разделов `/boot`, `/home`, `/tmp`, `/var/tmp` и `swap` с криптографическим преобразованием (`dm-crypt`) разделов `/home` и `swap`, а также загрузка исключительно усиленного ядра `Hardened`.

- **Блокировки для непривилегированных пользователей:** Включаются блокировки командных интерпретаторов (`astra-interpreters-lock`), консоли, установки бита исполнения (`astra-nochmodx-lock`), макросов (`astra-macros-lock`), трассировки процессов (`astra-ptrace-lock`), системных лимитов (`astra-ulimits-control`) и модуля Python `_ctypes`. Они предотвращают запуск вредоносных скриптов, обход ЗПС и эксплуатацию уязвимостей повышения привилегий.

- **Опции монтирования в `/etc/fstab`:** Для `/boot` используется `ro` (только чтение), для пользовательских и временных разделов (`/home`, `/tmp`, `/var/tmp`) — `noexec` (запрет прямого исполнения бинарных файлов), `nodev` (запрет интерпретации файлов блочных/символьных устройств), `nosuid` (игнорирование битов SUID/SGID), а также `secdel=x` или `secdelrnd` для гарантированного затирания удаляемых файлов и `usrquota,grpquota` для дисковых квот.

- **Защитное преобразование, `pam_tally` и межсетевой экран:** Под «защитным преобразованием» подразумевается криптографическое шифрование данных: блочных разделов диска (`dm-crypt`/`LUKS`), локальных файлов (`gpg` / `fly-fm`), почтовых сообщений (`Enigmail` в Thunderbird) и сетевого трафика (`OpenVPN`). Параметры блокировки при переборе паролей настраиваются модулем `pam_tally` через `fly-admin-smc`. Для межсетевого экранирования доступны пакетный фильтр ядра Netfilter (`iptables`) и надстройки `ufw` / `gufw`.
