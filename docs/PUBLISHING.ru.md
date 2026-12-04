# Первая публикация MeCash на GitHub

Проект уже опубликован: [notragic/MeCash](https://github.com/notragic/MeCash). Скачать программу: [MeCash 2.0 beta](https://github.com/notragic/MeCash/releases/tag/v2.0.0-beta.1). Ниже — справочная инструкция для новых проектов и следующих обновлений.

Самый простой путь на Mac — приложение GitHub Desktop. Команды в Terminal не нужны.

1. Создайте аккаунт на https://github.com, если его ещё нет. Установите GitHub Desktop с https://desktop.github.com и войдите в свой аккаунт.
2. В Desktop выберите File → Add Local Repository → Choose. Укажите текущую папку проекта:

   папку с `Package.swift`, `README.md` и `Sources`.

   В окне выбора папки можно нажать ⌘⇧G и вставить этот путь. Это уже локальный Git-репозиторий; отдельный репозиторий на сайте заранее создавать не нужно.
3. Просмотрите список файлов. В нём должны быть исходники, README, LICENSE и скрипты. Не выбирайте папки с резервными копиями или личным журналом. Файлы `.build` и `dist` уже исключены из Git.
4. В поле Summary напишите `Initial release of MeCash`, затем нажмите Commit to main. Если Desktop запросит имя автора и email, укажите свои; для приватности можно использовать noreply-адрес, показанный в настройках GitHub → Emails.
5. Нажмите Publish repository. Имя — `MeCash`. Если исходники должны быть общедоступны, снимите Keep this code private. Нажмите Publish Repository. Теперь репозиторий появится в вашем аккаунте.

## Как дать людям готовую программу

Исходники и готовая программа — разные файлы. Обычным пользователям нужен ZIP с `.app`.

На странице репозитория откройте Releases → Draft a new release. Для первой публичной тестовой версии можно выбрать тег `v2.0.0-beta.1`, заголовок `MeCash 2.0 beta` и отметить This is a pre-release. Приложите готовый архив `MeCash-2.0.0-arm64.zip`, описание изменений и требования macOS 14+ / Apple Silicon.

Опубликованная бета-версия подписана ad-hoc и не прошла нотарификацию Apple. Перед выпуском для широкой аудитории нужен отдельный этап Developer ID и нотарификации; инструкция в RELEASING.md. Статус тестовой сборки указан в релизе.

## Что даёт публикация

В приложение и README уже добавлены ссылки автора:

- Telegram: https://t.me/notragic
- Instagram: https://www.instagram.com/notragic_/

Первые цели — пользователи, подписчики и портфолио. Добавьте на страницу проекта один хороший скриншот, короткое описание и понятную ссылку на скачивание. Донаты можно подключить отдельно, когда появится интерес. Публикация сама по себе не гарантирует подписчиков или доход.

## Следующие обновления

После правок откройте тот же репозиторий в Desktop, напишите краткое описание в Summary, нажмите Commit to main, затем Push origin. Новый установочный архив добавляйте отдельным Release. Не публикуйте личные данные и не заменяйте ими демонстрационные файлы.

Официальные инструкции:

- https://docs.github.com/en/desktop/adding-and-cloning-repositories/adding-a-repository-from-your-local-computer-to-github-desktop
- https://docs.github.com/en/desktop/adding-and-cloning-repositories/adding-an-existing-project-to-github-using-github-desktop
- https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository
