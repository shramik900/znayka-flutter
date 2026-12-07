# «Знайка» — продуктовая и техническая спецификация

Версия: 1.0  
Целевая платформа: Android-first, Flutter  
Визуальный источник: только актуальный документ пользователя «меню полное.docx». Старые визуальные спецификации и референсы не использовать.

## 1. Цель продукта

«Знайка» — персональная образовательная платформа для дошкольников и учеников 1–11 классов. Главный экран визуально оформлен как яркий небесный игровой мир, но все карточки и показатели должны быть связаны с реальными учебными сценариями и данными.

Основной учебный цикл: объяснение → правило → пример → практика → контроль освоения → обратная связь → работа над ошибками.

Продуктовые принципы:
- обучение должно быть доступно офлайн после загрузки контента;
- результаты попыток не теряются при закрытии приложения;
- ошибки используются для обучения, без стыда и сравнений детей;
- визуальные награды начисляются за подтверждённые действия;
- интерфейс адаптируется к возрасту и размеру экрана;
- программа и олимпиадные материалы маркируются источником и датой проверки;
- детская безопасность и минимизация персональных данных обязательны.

## 2–3. Интерфейс и визуальный дизайн

Разметка, расположение блоков, стиль, персонажи, карточки и поведение элементов главного меню определяются исключительно актуальным документом пользователя «меню полное.docx». Этот документ больше не задаёт визуальную композицию или дизайн главного экрана. Ниже сохранены функциональные и образовательные требования продукта.

## 4. Возрастные режимы

- Дошкольники: крупные изображения, аудиоинструкции, речь, формы, цвета, счёт, память, внимание и моторика; действия должны быть доступны без чтения.
- 1–4 классы: игровой мир, короткие объяснения, визуальные задачи, поддержка персонажей.
- 5–7 классы: игровой стиль с большей самостоятельностью и предметными симуляциями.
- 8–9 классы: более строгий учебный интерфейс, структурированные темы и подготовка к экзаменам.
- 10–11 классы: взрослый интерфейс, профильные дисциплины, интенсивная подготовка и статистика.

## 5. Структура экранов

- HomeScreen: главная композиция.
- SchoolScreen: каталог обучения.
- ClassSelectorScreen: выбор 1–11 и дошкольного режима.
- SubjectScreen: предмет и локальный прогресс.
- TopicScreen: список тем.
- LessonScreen: объяснение, правила, примеры, практика и контроль.
- TaskScreen: отдельный тип интерактивного задания.
- QuestionScreen: один вопрос, ответ и объяснение.
- TestScreen: тестовая сессия.
- TicketScreen: билет/вариант с собственной логикой прохождения.
- OlympiadsScreen: каталог соревнований.
- ExamsScreen: экзаменационная подготовка.
- InteractiveTasksScreen: предметные интерактивы.
- DevelopmentGamesScreen: развивающие игры.
- AchievementsScreen: медали и условия получения.
- RewardsScreen: баланс и история начислений.
- MistakesScreen: ошибки, сгруппированные по предмету/теме.
- ProfileScreen: профиль и учебная статистика.
- SettingsScreen: звук, язык, анимации, доступность и приватность.
- HelpScreen: инструкции и помощь.

Урок, вопрос, тест и билет — разные типы сценариев. Нельзя сводить все их экраны к шаблону «вопрос + четыре ответа».

## 6. Предметная модель

Каждый предмет имеет:
- subjectId, title, iconAsset, themeColor;
- доступные классы;
- темы и learningObjectives;
- lessonIds, taskIds, questionIds, testIds, ticketIds;
- olympiadCollections;
- прогресс по каждой теме и предмету.

Пример идентификаторов: mathematics, russian_language, physics, chemistry, biology, history, geography, informatics, tatar_language, tatar_literature.

Для татарского языка и литературы должны поддерживаться отдельные варианты программы. Материалы требуют проверки преподавателем/носителем языка. Не маркировать контент официально соответствующим программе без проверки источника.

## 7. Модель данных

### Student
- id: string
- displayName: string
- avatarId: string
- schoolClass: int | preschool
- educationStage: enum
- language: string
- createdAt, updatedAt: timestamp

### StudentSettings
- soundEnabled, musicEnabled, animationsEnabled: bool
- reducedMotion: bool
- textScale: number
- contentLanguage: string
- privacySettings: object

### Wallet
- totalPoints, availableCoins, stars: int
- level: int
- ledger: RewardEvent[]

### SubjectProgress
- studentId, subjectId, schoolClass
- masteryPercent: number
- completedLessons, totalLessons
- completedTasks
- lastLessonId
- weakTopicIds
- updatedAt

### TopicProgress
- studentId, topicId
- explanationViewed
- practiceCompleted
- masteryCheckPassed
- masteryPercent
- lastAttemptAt

### Lesson
- id, subjectId, schoolClass, topicId
- title, estimatedMinutes
- sections: explanation | rule | example | interactive | mastery_check
- completionRule

### Task / Question
- id, subjectId, schoolClass, topicId
- type: single_choice | multiple_choice | text_input | matching | ordering | drag_and_drop | drawing | simulation
- prompt, payload, answerKey, explanation
- difficulty, points, contentVersion

### Ticket
- id, subjectId, schoolClass, title
- questionIds, timeLimitSeconds, passingPercent
- shuffleQuestions, source, verifiedAt

### Attempt
- id, studentId, taskId/questionId
- startedAt, completedAt
- answerPayload, isCorrect, earnedPoints
- mistakeCodes, syncStatus

### Achievement
- id, title, description, iconAsset
- conditionType, conditionValue
- rewardPoints, rewardCoins

### Game
- id, title, category, minClass, maxClass
- mechanic, difficultyLevels, rewardPoints
- instructions, successCondition

### RewardEvent
- id, studentId, sourceEventId
- type, amount, createdAt
- serverConfirmed, idempotencyKey

## 8. Архитектура Flutter

Рекомендуемая структура:
- app/: app.dart, router.dart, theme/
- core/: database/, network/, sync/, errors/, accessibility/, widgets/
- features/: home/, navigation/, profile/, school/, subjects/, lessons/, tasks/, tickets/, olympiads/, exams/, games/, achievements/, rewards/, mistakes/, settings/
- data/: models/, repositories/, seed/
- assets/: branding/, mascots/, backgrounds/, subjects/, achievements/, games/, audio/
- test/: unit/, widget/, integration/

Слои:
- presentation: экраны и виджеты;
- state: контроллеры/провайдеры и состояния;
- domain: правила обучения, проверки и начисления;
- data: репозитории, локальная БД и API;
- core: общие сервисы, навигация, темы и ошибки.

UI не должен самостоятельно начислять очки или проверять ответы. Эти правила принадлежат domain-слою.

## 9. Хранение и синхронизация

Local-first:
- SQLite (например, Drift) для каталога, профиля, попыток, прогресса, наград и очереди синхронизации;
- SharedPreferences только для простых настроек;
- защищённое хранилище для токенов;
- локальные assets и кэш изображений.

Таблицы: students, student_settings, subjects, topics, lessons, tasks, questions, tickets, ticket_questions, attempts, subject_progress, topic_progress, achievements, student_achievements, reward_events, sync_queue.

Поток:
1. Проверить ответ локально.
2. Сохранить попытку транзакцией.
3. Пересчитать локальный прогресс.
4. Создать sync event с уникальным idempotencyKey.
5. При сети отправить очередь.
6. После подтверждения отметить событие синхронизированным.

События попыток не перезаписываются. Повторная отправка одного события не должна повторно начислять награду. Ошибка сети не блокирует урок.

## 10. Безопасность и приватность

- минимум персональных данных;
- отсутствие публичных чатов детей;
- отсутствие публичных таблиц лидеров с личными данными;
- внешние ссылки ограничены;
- родительские настройки защищены;
- секреты не хранятся в открытом виде;
- предусмотрено удаление профиля и связанных данных;
- ошибки логируются без лишнего персонального контента;
- никаких манипулятивных напоминаний, стыда и сравнений учеников.

## 11. Тестирование и критерии приёмки

Unit:
- расчёт mastery;
- начисление и защита от дубликатов наград;
- проверка каждого типа ответа;
- выбор следующей рекомендации;
- разрешение конфликтов синхронизации.

Widget:
- все 10 предметных карточек;
- выбор класса;
- навигация;
- адаптивность на узком экране;
- состояния loading/offline/error;
- масштабирование текста.

Integration:
- полный урок;
- билет с несколькими вопросами;
- работа над ошибками;
- офлайн-попытка и последующая синхронизация;
- восстановление после закрытия приложения.

Ручная Android QA:
- запуск на реальном телефоне;
- портретная и альбомная ориентация;
- переключение классов;
- переходы всех разделов;
- прохождение урока;
- сворачивание и повторный запуск;
- проверка сохранности результатов.

## 12. План реализации

P0 — Главный экран и дизайн-система: референсная композиция, меню, 10 предметов, профайл, адаптивность.  
P1 — Навигация и выбор класса: все разделы открываются, класс сохраняется.  
P2 — Учебный цикл: темы, объяснения, правила, примеры, практика и mastery check.  
P3 — Задания, вопросы, тесты и билеты как разные сценарии.  
P4 — Олимпиады, экзамены и развивающие игры.  
P5 — Прогресс, награды, достижения и ошибки.  
P6 — SQLite/offline и облачная синхронизация.  
P7 — Безопасность, QA, производительность и релиз.

## 13. Definition of Done

Функция считается готовой, когда:
- UI соответствует возрастному режиму и дизайн-системе;
- есть реальная логика, а не декоративный макет;
- данные сохраняются и восстанавливаются;
- обработаны loading, empty, offline и error;
- добавлены unit/widget/integration тесты по уровню риска;
- анализатор Dart не выдаёт новых ошибок;
- Android debug APK успешно собран;
- размер и ссылка на артефакт проверены;
- ручная проверка на устройстве проведена отдельно и отмечена явно.

## 14. Границы текущей спецификации

Этот документ описывает целевое поведение. Он сам по себе не подтверждает, что перечисленные функции уже реализованы. Реализация и тестирование фиксируются отдельно в статусе проекта и CI.
