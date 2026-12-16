# WOW UI — план полной трансформации «Знайки»

Обновлено: 2026-12-16. Отмечать `[x]` только после фактической проверки. Исходная база имела 32 PNG в `assets/images/3d/`, Nunito/Fredoka и отдельный UI-kit; эти ассеты пока используются кодом, поэтому не удалять их до появления замен.

## Этапы
- [x] Составить инвентаризацию всех файлов экранов `lib/screens/` и создать этот чек-лист.
- [ ] Найти исходные PNG-референсы `8372.png` и `8373.png`. Проверено: в рабочем дереве их нет; прикреплённые в чате изображения недоступны как локальные файлы для точной нарезки.
- [x] Добавить Python-инструмент на Pillow/rembg с явными crop boxes, валидацией входов и очисткой альфа-краёв: `scripts/extract_wow_assets.py`.
- [ ] Заполнить координаты объектов из исходников, вырезать/проверить все новые PNG и положить в `assets/wow_pixar/`.
- [x] Создать `assets/wow_pixar/` и зарегистрировать каталог в `pubspec.yaml`.
- [ ] Переключить все ссылки на новые ассеты и удалить старые изображения только после успешной замены. Сейчас старые PNG нужны приложению.
- [x] Создать и применить в Stitch тему «Znayka Pixar Toy UI» (проект `1299248213640277417`, тема `13348974850761211657`).
- [x] Добавить общий слой UI: `SkyBackground` с солнцем/облаками/силуэтом замка, `GlossyHeader`, `Glossy3DCard`, `Juicy3DButton`, `ShimmerSweep`, `Floating3D`, `CascadeEntrance`.
- [x] Shimmer повторяется в ограниченном 2-проходном режиме с периодом 3700 мс и отключается при Reduced Motion; бесконечной анимации нет и тесты проходят.
- [x] Включить новый небесный фон в главную, предмет, урок, проверку знаний, экзамены, родительский раздел, аркадные игры, дроби и практику олимпиад; вкладки/меню главного экрана используют тот же общий фон.
- [x] У названий предметов оставить нижний бейдж с переносом по словам/масштабированием; кнопки длинного текста ограничены по ширине.
- [ ] Проверить физический смартфон и планшет, включая Reduced Motion, читабельность всех длинных названий и отсутствие переполнений.

## Инвентаризация экранов (`lib/screens/`)
- [x] Главная, меню, навигация, профиль/достижения/помощь/бонусы (встроенные разделы) — `lib/screens/home/home_screen.dart`.
- [x] Мир открытий — `lib/screens/discovery/discovery_screen.dart`.
- [x] Экзамены — `lib/screens/exams/exams_screen.dart`.
- [x] Игры — `lib/screens/games/games_screen.dart`.
- [x] Аркадная игра — `lib/screens/games/arcade_game_screen.dart`.
- [x] Игра «Дроби» / пицца — `lib/screens/games/fraction_game_screen.dart`.
- [x] Урок — `lib/screens/lesson/lesson_screen.dart`.
- [x] Практика «Пищевая цепочка» — `lib/screens/lesson/food_chain_practice.dart` (встроена в урок).
- [x] Избранное / быстрый доступ — `lib/screens/mistakes/favorites_screen.dart`.
- [x] Работа над ошибками — `lib/screens/mistakes/mistakes_screen.dart`.
- [x] Олимпиады и тренировочная проверка — `lib/screens/olympiads/olympiads_screen.dart`.
- [x] Родительский раздел — `lib/screens/parent/parent_screen.dart`.
- [x] Дошкольникам — `lib/screens/preschool/preschool_screen.dart`.
- [x] Проверка знаний / задания — `lib/screens/quiz/quiz_screen.dart`.
- [x] Настройки — `lib/screens/settings/settings_screen.dart`.
- [x] Предмет / школа — `lib/screens/subject/subject_screen.dart`.

## Финальная проверка
- [x] `flutter analyze --no-pub` — No issues found.
- [x] `flutter test --no-pub` — все 41 тест прошёл.
- [x] Проверить текущие widget tests для портретной и альбомной компоновки; ошибок/overflow в прогоне нет.
- [ ] Собрать APK и скопировать в папку загрузок. Локально Android SDK отсутствует (`flutter build apk` не запускался); commit `1abf951` отправлен в feature-ветку, GitHub Actions должен запустить APK workflow автоматически. Результат CI не подтверждён через GitHub API из-за TLS handshake timeout.
- [ ] После доступности референсов и Android toolchain сверить итоговый список обновлённых ассетов/экранов, APK и SHA-256.
