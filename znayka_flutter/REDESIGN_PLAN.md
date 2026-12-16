# REDESIGN_PLAN.md — Totally 3D Pixar Redesign of «Znayka»

> **Origin**: Master‑prompt v2 from Antonina (attached `.docx`).  
> **Goal**: Transform every screen, widget and asset into a premium Pixar‑style 3D experience while keeping all business logic, test anchors and navigation intact.

---
## 📋 General Rules (apply to **every** screen, widget and asset)

| # | Rule | Detail |
|---|------|--------|
| **R1** | **100 % live animated components** | Every button, tile, icon, tab, switch and banner must have a real 3D press: inset‑down 4dp, shadow compresses from 5dp→1dp, scale to 0.95 (110 ms), `HapticFeedback.lightImpact()` on press, springy return with `Curves.easeOutBack` (220 ms), gliding glossy highlight. **No empty `onPressed: () {}`** — each handler must perform its actual action. |
| **R2** | **Unified font system** | *Fredoka* 400/600/700 — for all **headers, labels, big buttons, captions** (Latin‑only, fallback to Nunito for Cyrillic). *Nunito* 400/600/700/800 — for body text, lesson theory, lists, questions. Both fonts must be packaged offline in `assets/fonts/` and declared in `pubspec.yaml`. |
| **R3** | **3D assets: pure‑white background, then cleaned** | All PNG assets generated on `#FFFFFF` via `pollinations.ai` (model=flux). **Mandatory** post‑generation cleanup: Python `rembg` or strict flood‑fill alpha‑channel removal so **not a single gray square or border remains**. Assets must be crisp 512×512 px (or as specified) with **no transparency needed** beyond the sticker‑border. |
| **R4** | **Class‑driven dynamic UI** | Selected class (Preschool → 11) stored in `SaveManager`. Switching class **must** instantly re‑render: subject list, theory difficulty, quiz numbers, game levels, olympiad/exam filters, progress bars, drawer items. |
| **R5** | **CI‑first protocol** (after **every** step) | `git add .` → `git commit -m "redesign: step X"` → `git push` → `gh run watch --exit-status` → if failure: `gh run view --log-failed`, fix, re‑push → green build → `gh run download -D /sdcard/Download` → verify APK SHA‑256 → mark step `[x]` and move to next step **without stopping**. |
| **R6** | **Test anchors preserved** | All keys, texts, `DropdownButton<int>`, `drawer-profile-card`, `NavigationBar` with `destinations.length == 4`, `find.text('Знайка')` exactly once, `parent-hide-games-switch` as `Switch`, `find.widgetWithText(ActionChip, 'Математика').first`, preschool `preschool-answer-$index`, discovery `discovery-choice-$i` — **must remain passing**. |
| **R7** | **Landscape wide‑composition `_figmaWideHome`** | Do **not** rewrite landscape keys `figma-home-*`; they are tied to landscape tests. Redesign is portrait‑first. |

---
## 🗂️ Asset List (all in `assets/images/3d/`)

| File | Description | Size |
|------|-------------|------|
| `bg_sky_castle.png` | Unified sky background: light castle on far plane, fluffy clouds, blue‑white gradient `#BCE6FF → #E8F6FF → #FFFFFF`. No characters. | 1024×1024 |
| `mascot_duo.png` | Boy Z (chest‑up, bright blue hoodie with white letter **Z**) + white robot (blue‑lit face, letter **Z** on chest). | 512×512 |
| `mascot_boy_grad.png` | Boy in grad cap, gold tassel, holding open book (for lesson screens, preschool, exams). | 512×512 |
| `mascot_robot_hint.png` | White glossy robot with blue letter **Z**, pointing up/side (quiz, settings, mistakes, help). | 512×512 |
| `mascot_avatar.png` | Large head portrait of the boy for circular avatar in profile/drawer. | 512×512 |
| **Section icons** (all 512×512) | `icon_trophy.png`, `icon_books.png`, `icon_gamepad.png`, `icon_gift.png`, `icon_exam.png`, `icon_timer.png`, `icon_star.png`, `icon_crown.png`, `icon_gem.png`, `icon_rocket.png`, `icon_heart.png`, `icon_fix.png`, `icon_kids.png` | |
| **Subject icons** (all 512×512, pure‑white bg, cleaned) | `subj_math.png` (π,+,−,×,rule), `subj_russian.png` (open book, golden quill), `subj_geometry.png` (globe with continents), `subj_music.png` (golden musical key), `subj_art.png` (palette), `subj_biology.png` (green sprout with dew drops), `subj_chemistry.png` (two glass jars with colored liquids), `subj_physics.png` (glowing atom with orbits), `subj_informatics.png` (open laptop <>/<), `subj_tech.png` (tech schematic), `subj_tatar_lang.png` (book with Tatar ornament‑tulip & quill), `subj_tatar_lit.png` (old‑style book with Tatar pattern & quill), `subj_foreign.png` (two speech balloons A‑Я), `subj_pe.png` (sport shield/ball). | |
| **Medals** (all 512×512) | `medal_gold.png`, `medal_silver.png`, `medal_bronze.png`. | |
| **Other** | `gift_box.png`, `trophy.png` (golden cup). | |

*All assets must be generated, cleaned (no gray/background), placed in `assets/images/3d/`, and **validated** by the existing `scripts/validate_figma_assets.py` (or an updated version checking SHA‑256, size, and absence of gray edges).*

---
## ✅ Step‑by‑Step Checklist

### Шаг 1: Чистая 3D‑графика Pixar без серых рамок и офлайн‑шрифты
- [x] **1.1** Verify fonts: `assets/fonts/Nunito-{400,600,700,800}.ttf` and `assets/fonts/Fredoka-{400,600,700}.ttf` exist and are listed in `pubspec.yaml` under `fonts:`.
- [x] **1.2** Run the generation script (or manually generate via `pollinations.ai` flux model) for **every** asset in the list above, **always on pure white `#FFFFFF`**.
- [x] **1.3** Clean each PNG with `rembg` or flood‑fill alpha‑removal script; confirm **zero gray pixels** on the edges (script can check with ImageMagick `identify -format '%r' info:`).
- [x] **1.4** After cleaning, place the final PNGs in `assets/images/3d/` and **commit** the folder.
- [x] **1.5** `git add .` → `git commit -m "redesign: step 1 – fonts & 3D assets"` → `git push`.
- [x] **1.6** `gh run watch --exit-status`. On failure: debug, fix, re‑push until **success**.
- [x] **1.7** `gh run download -D /sdcard/Download` → verify APK size/SHA‑256.
- [x] **1.8** Mark **[x] Шаг 1** in this file and **immediately proceed to Шаг 2** without committing unrelated changes.

### Шаг 2: Единая 3D UI‑библиотека с физикой нажатия
- [x] Create `lib/core/widgets/znayka_3d_ui.dart` (or split into separate files) exporting:
  - `Pressable3DWrapper` – the press‑physics engine (inset‑down 4dp, shadow compress, scale 0.95, haptic).
  - `ZnaykaSkyScaffold` – full‑screen scaffold with `bg_sky_castle.png` background + gradient + top app bar (back ≡ button, centered Fredoka capsule, right star badge).
  - `GlossySubjectTile` – 3D tile for subjects (borderRadius 24dp, glossy frame, top icon, bottom label, inside `Pressable3DWrapper`).
  - `VolumeActionButton` – big convex action button (orange/#FF9F1C → #F97316, green/#34D399 → #10B981, blue/#38BDF8 → #2563EB, purple/#A855F7 → #7E22CE) with lower 3D step, glossy highlight, `Pressable3DWrapper`.
  - `GlassPanel` – semi‑transparent panel (white 0.80 opacity, border 1.5dp, soft shadow) used for cards, screens, drawer.
- [x] **Replace** every flat `ElevatedButton`, `TextButton`, `InkWell`, `RaisedButton`, standard `Card`, `Chip`, `Switch` in the **entire codebase** with the corresponding `Znayka` 3D component. Each replacement must have a **real working handler** (navigation, filtering, lesson opening, etc.).
- [x] **Update** all `onPressed` / `onTap` / `onTapDown` to use `Pressable3DWrapper` semantics; add `HapticFeedback` where missing.
- [x] **Commit**, push, watch CI, download APK, mark step **[x]**, move on.

### Шаг 3: Главный экран (home_screen.dart) и Полное Боковое Меню (Drawer) по выбранному классу
- [x] **3.1** Home portrait layout (per 3rd mock‑up):
  - Top: left `Знайка` logo (3D book+star, Fredoka), right interactive speech cloud `"Привет, Знайка! Сегодня отличный день для новых открытий!"` with notification badge; tapping mascots makes them bounce + haptic.
  - Below characters: wide orange `VolumeActionButton "Начать обучение >"` → opens first subject of selected class.
  - Grid: **3‑column** of `GlossySubjectTile` for the **current class** (includes Tatar language/literature).
  - Class pill at bottom‑center: round 3D pill showing selected class (e.g., «5 класс»).
  - Bottom banner inside `Pressable3DWrapper`: icon_trophy «Олимпиады и соревнования — Покажи свои знания! →».
  - **Floating Glass NavBar** (4 destinations: School, Olympiads, Games, Discoveries) wrapped around `NavigationBar` (preserve test anchors).
- [x] **3.2** Drawer (full list from prompt, every item wrapped in `Pressable3DWrapper` with its 3D icon):
  - Ice‑glassy background, top‑right ✕ close button.
  - Profile card (`key: Key('drawer-profile-card')`): avatar `mascot_avatar.png`, name, interactive class dropdown (preschool‑11), crown+stars progress bar.
  - Items: **Главная**, **Школа**, **Классы** (opens 3D class‑selector modal with big animated class tiles), **Дошкольникам**, **Олимпиады**, **Экзамены**, **Игры**, **Мир открытий**, **Работа над ошибками**, **Избранное**, **Быстрый доступ**, **Достижения**, **Настройки**, **Помощь**.
  - **Bottom of drawer**: purple `VolumeActionButton "Бонусы и награды >"` with `icon_gift.png`.
- [x] **3.3** Wide/landscape variant (width > 700dp): left permanent menu, 3‑column subject grid, profile panel right with circular progress indicator 78% and medals shelf.
- [x] **Commit**, push, watch CI, download APK, mark **[x]**, proceed.

### Шаг 4: Экран «Школа» и Полноценные Уроки (Теория + Примеры по классам)
- [x] **4.1** `school_screen.dart` in `ZnaykaSkyScaffold`:
  - Top banner: left `icon_books.png` + header «Школьные предметы — Изучай, решай, узнавай!».
  - Filter chips (1‑4 классы, 5‑9 классы, 10‑11 классы) with 3D press.
  - Class number selector beneath chips, applying instantly.
  - Grid of `GlossySubjectTile` filtered by selected class.
  - Bottom bar: blue glass panel «Выбери предмет и начни урок!» + right‑aligned `mascot_robot_hint.png` (pressable → shows hint).
- [x] **4.2** `lesson_theory_screen.dart` (or integrated):
  - Header with subject + topic name (Fredoka capsule).
  - Central `GlassPanel` with large explanatory text, highlighted rules/formulas, step‑by‑step examples, illustrations adapted to class age.
  - Right side: `mascot_boy_grad.png`.
  - Bottom: dot‑pagination for theory slides, left/right glossy blue 3D arrows (Pressable3DWrapper), and big `VolumeActionButton "Перейти к заданию"`.
  - Ensure **at least 2‑3 theory slides per subject per class** (no empty placeholders).
- [x] **Commit**, push, watch CI, download APK, mark **[x]**, proceed.

### Шаг 5: Прокачка Заданий (Викторин), «Работа над ошибками» и «Избранное»
- [x] **5.1** `quiz_screen.dart`:
  - Header: blue glass plaque «Задание X из Y» + 3D heart/star button to add lesson to favourites.
  - Center: white glass card with large question text/example.
  - 2×2 grid of four big glowing blue 3D answer buttons (Pressable3DWrapper, #93C5FD → #60A5FA with lower step #2563EB). On press: physical inset, highlight correct green with star animation, incorrect coral‑red with haptic + brief explanation.
  - Bottom row: left `icon_timer.png` + live 00:45 timer + green progress bar; right: blue `VolumeActionButton "Проверить"` (turns green «Дальше >» after answer).
  - Final screen after test: animated 3D cup, stars earned, % correct, green `VolumeActionButton "Повторить"` / «К списку тем».
- [x] **5.2** `mistakes_screen.dart` (from drawer):
  - List of missed tasks per subject/class, `mascot_robot_hint.png` badge.
  - If no mistakes: celebratory 3D cup card.
  - Bottom: green `VolumeActionButton "Исправить ошибки"` → launches targeted training.
- [x] **5.3** `favorites_screen.dart` / `quick_access_screen.dart`:
  - 3D style with `GlassPanel` + `GlossySubjectTile` for quick jump to favourite lessons or unfinished ones.
- [x] **Commit**, push, watch CI, download APK, mark **[x]**, proceed.

### Шаг 6: Полноценные Интерактивные 3D‑Игры (games_screen.dart) и «Мир открытий»
- [x] **6.1** `games_screen.dart`:
  - Header «Игры» + blue glass plaque.
  - Grid of 9 mini‑game tiles (Algebra scales, Word constructor, Labyrinth, Globe search, History by order, Robot route, Chemistry particles, Knowledge puzzles, Time marathon) – all `GlossySubjectTile` style.
  - Bottom bar: blue glass «Учись играя!» + right‑aligned `icon_gamepad.png` + record badge.
- [x] **6.2** Each mini‑game opens a **real interactive screen** (not a stub) in 3D Pixar style:
  - Animated 3D control buttons, class‑adapted difficulty (1‑4 simple numbers/words, 5‑11 complex), timer, score, star awarding, winning 3D screen.
- [x] **6.3** `discoveries_screen.dart`:
  - 3D style: fact cards with 3D illustrations, “Узнать ещё” button, bonus‑star check.
- [x] **Commit**, push, watch CI, download APK, mark **[x]**, proceed.

### Шаг 7: Олимпиады, Экзамены и «Дошкольники» в 3D‑стиле Pixar
- [x] **7.1** `olympiads_screen.dart`:
  - Top `icon_trophy.png` + «Проверь свои знания и получи награды!» plaque.
  - Horizontal scrollable filtered tabs (Все, РТО, Всерос., Мiędznar.) – glassy 3D chips.
  - Interactive glassy 3D cards for each olympiad (Эверест, РОЦ РТ, ВсОШ, КФУ, Иннополис, Международный татарский язык) with class badge, medal stickers, "Начать олимпиаду" green button → opens olympiad‑mode quiz for that class.
- [x] **7.2** `exams_screen.dart` (from drawer):
  - Top `icon_exam.png` + scrollable glassy cards: ОГЭ, ЕГЭ, ВПР, Итоговые. Auto‑highlight current class (OGÉ‑9, ЕГЭ‑11, ВПР‑4‑8).
  - "Подготовиться" green button → subject picker + training mode with timer.
- [x] **7.3** `preschool_screen.dart` (complete rewrite):
  - Bright Pixar style: large glossy tiles for Азбука, Счёт до 10, Цвета и фигуры, Времена года, Животные, Логика.
  - Large 3D buttons, `mascot_boy_grad.png` prominence.
  - Text «Я пока не читаю» tappable → picture‑mode with symbols 🦢 🐙 ☂️ (whole‑card `ClayCard.onTap`).
  - Dynamic keys `preschool-$title` and `preschool-answer-$index` as before (preserve test anchors).
- [x] **Commit**, push, watch CI, download APK, mark **[x]**, proceed.

### Шаг 8: Достижения, Профиль, Настройки, Помощь и Бонусы и награды
- [ ] **8.1** `achievements_screen.dart`:
  - Top `icon_trophy.png` on cloud ribbon «Твой прогресс».
  - Two glass cards: total points + star, opened achievements + medal count.
  - Shelf below: large clickable 3D medals (gold/silver/bronze) → opens card with condition of earning.
- [ ] **8.2** `profile_screen.dart`:
  - Top: circular `mascot_avatar.png`, name, current class with live 3D class‑change button.
  - Glass block with large circular progress indicator (e.g., 78% Success), rows: Points, Achievements, Lessons completed, Training time.
  - Bottom: blue `VolumeActionButton "Редактировать"` → opens 3D dialog for name/avatar/class change.
- [ ] **8.3** `settings_screen.dart`:
  - `GlassPanel` rows: Select class (instant change), Language (RU/TT), Parental control, Notifications (animated 3D Switch), Sound & music, Vibration, About app.
  - Right‑bottom `mascot_robot_hint.png`.
- [ ] **8.4** `help_screen.dart`:
  - Glass panel with accordion‑style question cards, answers expand smoothly, `mascot_robot_hint.png`, bottom blue `VolumeActionButton "Написать нам"` → opens feedback form.
- [ ] **8.5** `bonuses_screen.dart`:
  - Top large gift box `icon_gift.png` ribbon «Ты молодец! Зарабатывай звёзды и получай награды!».
  - Three animated glossy daily‑reward cards (+50 stars, +100 crown, +200 crystal).
  - Bottom big green `VolumeActionButton "Забрать награду"` → realy credits stars in `SaveManager`, shows celebratory animation, blocks repeat collect for today.
- [ ] **Commit**, push, watch CI, download APK, mark **[x]**, **ALL 8 STEPS DONE** → project is fully redesigned.

---
## 🚀 How to Start Right Now (Step 1)

1. **Verify fonts** are in `assets/fonts/` and listed in `pubspec.yaml`.
2. **Generate** each PNG asset on pure white `#FFFFFF` using `pollinations.ai` (model=flux) or the existing `scripts/gen_assets.py` / `scripts/gen_retry*.py` chain.
3. **Clean** every PNG with `rembg` or the flood‑fill script; run the validator `scripts/validate_figma_assets.py` to ensure no gray edges.
4. **Commit** the `assets/images/3d/` folder and the font updates.
5. **Push** and follow the CI protocol (`gh run watch --exit-status`).
6. **Download** APK, verify SHA‑256.
7. **Mark** `[x]` next to Шаг 1 and **immediately continue to Шаг 2**.

> **Remember**: after **every** step you must run the full CI cycle. There are no “later” phases – each step is independently verifiable and must turn the build green before moving on.
