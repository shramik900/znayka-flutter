extends Control

const CurriculumRepository = preload("res://scripts/curriculum_repository.gd")

const SUBJECTS := [
	{"id":"math", "name":"Математика", "icon":"➗", "min":1, "max":11, "color":Color("#5799F5")},
	{"id":"russian", "name":"Русский язык", "icon":"📘", "min":1, "max":11, "color":Color("#FF827B")},
	{"id":"reading", "name":"Литературное чтение", "icon":"📖", "min":1, "max":4, "color":Color("#BA83D8")},
	{"id":"literature", "name":"Литература", "icon":"📚", "min":5, "max":11, "color":Color("#BA83D8")},
	{"id":"world", "name":"Окружающий мир", "icon":"🌿", "min":1, "max":4, "color":Color("#62B987")},
	{"id":"foreign", "name":"Иностранный язык", "icon":"🌐", "min":2, "max":11, "color":Color("#4AAFC4")},
	{"id":"tatar", "name":"Татарский язык", "icon":"🔤", "min":1, "max":11, "color":Color("#55B78B")},
	{"id":"tatar_lit", "name":"Татарская литература", "icon":"📗", "min":1, "max":11, "color":Color("#E69A55")},
	{"id":"history", "name":"История", "icon":"🏛️", "min":5, "max":11, "color":Color("#E9AC4C")},
	{"id":"social", "name":"Обществознание", "icon":"🌍", "min":6, "max":11, "color":Color("#777FD5")},
	{"id":"geography", "name":"География", "icon":"🌎", "min":5, "max":11, "color":Color("#54A8A0")},
	{"id":"biology", "name":"Биология", "icon":"🧬", "min":5, "max":11, "color":Color("#70AE65")},
	{"id":"physics", "name":"Физика", "icon":"⚡", "min":7, "max":11, "color":Color("#9B83E8")},
	{"id":"geometry", "name":"Геометрия", "icon":"📐", "min":7, "max":11, "color":Color("#57B8D9")},
	{"id":"informatics", "name":"Информатика", "icon":"💻", "min":7, "max":11, "color":Color("#42B7C8")},
	{"id":"chemistry", "name":"Химия", "icon":"⚗️", "min":8, "max":11, "color":Color("#43BFA0")},
	{"id":"technology", "name":"Труд (технология)", "icon":"🛠️", "min":1, "max":11, "color":Color("#B88B62")},
	{"id":"music", "name":"Музыка", "icon":"🎵", "min":1, "max":8, "color":Color("#DA8AB0")},
	{"id":"art", "name":"Изобразительное искусство", "icon":"🎨", "min":1, "max":7, "color":Color("#E5A45E")},
	{"id":"pe", "name":"Физическая культура", "icon":"⚽", "min":1, "max":11, "color":Color("#61A7C9")}
]

var selected_class: int = 1
var current_page: String = "home"
var root_column: VBoxContainer
var content: VBoxContainer
var page_title: Label

func _ready() -> void:
	_build_shell()
	_show_home()

func _build_shell() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("#EAF4FF")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	root_column = VBoxContainer.new()
	root_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_column.add_theme_constant_override("separation", 12)
	margin.add_child(root_column)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root_column.add_child(header)

	var brand := Label.new()
	brand.text = "Знайка"
	brand.add_theme_font_size_override("font_size", 28)
	brand.add_theme_color_override("font_color", Color("#173B68"))
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)

	var class_button := _make_button("Класс: %d" % selected_class, Color("#FFFFFF"), Color("#24558B"))
	class_button.pressed.connect(_show_class_picker)
	header.add_child(class_button)

	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	root_column.add_child(nav)
	for item in [
		{"label":"Школа", "page":"home"},
		{"label":"Олимпиады", "page":"olympiads"},
		{"label":"Игры", "page":"games"},
		{"label":"Ошибки", "page":"mistakes"},
		{"label":"Профиль", "page":"profile"}
	]:
		var button := _make_button(item.label, Color("#D7E9FF"), Color("#24558B"))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_open_section.bind(item.page))
		nav.add_child(button)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_column.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	scroll.add_child(content)

func _clear_content() -> void:
	for child in content.get_children():
		child.queue_free()

func _heading(text: String, subtitle: String = "") -> void:
	var title := Label.new()
	title.text = text
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color("#173B68"))
	content.add_child(title)
	if not subtitle.is_empty():
		var hint := Label.new()
		hint.text = subtitle
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.add_theme_color_override("font_color", Color("#54708F"))
		content.add_child(hint)

func _show_home() -> void:
	current_page = "home"
	_clear_content()
	_heading("Учёба начинается здесь", "Выбери предмет для %d класса" % selected_class)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	content.add_child(grid)
	for subject in SUBJECTS:
		if selected_class < subject.min or selected_class > subject.max:
			continue
		var tile := _make_subject_tile(subject)
		grid.add_child(tile)

func _make_subject_tile(subject: Dictionary) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 112)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.text = "%s\n%s" % [subject.icon, subject.name]
		button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color("#183B63"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#FFFFFF")
	style.corner_radius_top_left = 20
	style.corner_radius_top_right = 20
	style.corner_radius_bottom_left = 20
	style.corner_radius_bottom_right = 20
	style.shadow_color = Color(0.18, 0.35, 0.55, 0.13)
	style.shadow_size = 7
	style.shadow_offset = Vector2(0, 4)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
	button.pressed.connect(_open_subject.bind(subject))
	return button

func _open_subject(subject: Dictionary) -> void:
	current_page = "subject"
	_clear_content()
	_heading(str(subject.name), "%d класс · учебный раздел" % selected_class)
	for section in ["Темы и уроки", "Задания", "Вопросы", "Тесты", "Билеты", "Олимпиадная подготовка"]:
		var button := _make_button(section, Color("#FFFFFF"), Color("#24558B"))
		button.custom_minimum_size.y = 58
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_open_subject_section.bind(subject, section))
		content.add_child(button)
	var note := Label.new()
	note.text = "Раздел переносится поэтапно. Учебные материалы будут подключаться из проверенных исходных данных."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color("#54708F"))
	content.add_child(note)


func _open_subject_section(subject: Dictionary, section: String) -> void:
	if section == "Темы и уроки":
		_show_lessons(subject)
	else:
		_show_placeholder(section, str(subject.name))

func _show_lessons(subject: Dictionary) -> void:
	_clear_content()
	_heading("Темы и уроки", "%s · %d класс" % [subject.name, selected_class])
	var lessons: Array = CurriculumRepository.load_lessons(selected_class, str(subject.name))
	if lessons.is_empty():
		var empty := Label.new()
		empty.text = "Материалы этого предмета и класса ещё не перенесены. Они будут добавляться из исходного каталога с сохранением проверки и источников."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_color_override("font_color", Color("#54708F"))
		content.add_child(empty)
	else:
		for lesson in lessons:
			var button := _make_button(str(lesson.get("title", "Урок")), Color("#FFFFFF"), Color("#24558B"))
			button.custom_minimum_size.y = 64
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.pressed.connect(_show_lesson.bind(lesson))
			content.add_child(button)
	var back := _make_button("← К предметам", Color("#D7E9FF"), Color("#24558B"))
	back.pressed.connect(_show_home)
	content.add_child(back)

func _show_lesson(lesson: Dictionary) -> void:
	_clear_content()
	_heading(str(lesson.get("title", "Урок")), "Обучающий материал · %d класс" % selected_class)
	if bool(lesson.get("requiresTeacherReview", false)):
		var review := Label.new()
		review.text = "Требуется проверка преподавателем: материал импортирован из архива."
		review.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		review.add_theme_color_override("font_color", Color("#A66A22"))
		content.add_child(review)
	_add_lesson_section("Цель урока", str(lesson.get("learningObjective", "")))
	_add_lesson_section("Объяснение", str(lesson.get("explanation", "")))
	_add_lesson_section("Правило", str(lesson.get("rule", "")))
	for example in lesson.get("examples", []):
		_add_lesson_section("Пример: " + str(example.get("task", "")), str(example.get("solution", "")))
	var practice: Array = lesson.get("practice", [])
	var answers: Array = lesson.get("answerKey", [])
	if not practice.is_empty():
		_add_lesson_section("Практика", "Реши задания и введи ответы в поля.")
		var fields: Array = []
		for task in practice:
			var row := VBoxContainer.new()
			row.add_theme_constant_override("separation", 4)
			var prompt := Label.new()
			prompt.text = str(task)
			prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			row.add_child(prompt)
			var answer := LineEdit.new()
			answer.placeholder_text = "Твой ответ"
			answer.custom_minimum_size.y = 46
			row.add_child(answer)
			content.add_child(row)
			fields.append(answer)
		var result := Label.new()
		result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_child(result)
		var check := _make_button("Проверить ответы", Color("#CDEEDC"), Color("#17633D"))
		check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		check.pressed.connect(_check_practice.bind(fields, answers, result))
		content.add_child(check)
	for hint in lesson.get("hints", []):
		_add_lesson_section("Подсказка", str(hint))
	var back := _make_button("← К списку уроков", Color("#D7E9FF"), Color("#24558B"))
	back.pressed.connect(_show_home)
	content.add_child(back)

func _add_lesson_section(title_text: String, body_text: String) -> void:
	var title := Label.new()
	title.text = title_text
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#24558B"))
	content.add_child(title)
	var body := Label.new()
	body.text = body_text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_color_override("font_color", Color("#29445F"))
	content.add_child(body)

func _check_practice(fields: Array, answers: Array, result: Label) -> void:
	var checked := mini(fields.size(), answers.size())
	var correct := 0
	for index in range(checked):
		var entered := str(fields[index].text).strip_edges().to_lower()
		var expected := str(answers[index]).strip_edges().to_lower()
		if entered == expected:
			correct += 1
	result.text = "Правильно: %d из %d" % [correct, checked]
	result.add_theme_color_override("font_color", Color("#17633D") if correct == checked else Color("#A66A22"))

func _show_class_picker() -> void:
	current_page = "classes"
	_clear_content()
	_heading("Выбор класса", "Все разделы будут показывать материалы выбранного класса")
	for grade in range(1, 12):
		var button := _make_button("%d класс" % grade, Color("#FFFFFF"), Color("#24558B"))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 48
		button.pressed.connect(_select_class.bind(grade))
		content.add_child(button)

func _select_class(grade: int) -> void:
	selected_class = grade
	_show_home()

func _open_section(page: String) -> void:
	current_page = page
	_clear_content()
	var names := {"olympiads":"Олимпиады", "games":"Игры", "mistakes":"Работа над ошибками", "profile":"Профиль ученика"}
	_heading(names.get(page, "Знайка"), "Раздел будет перенесён вместе с его данными и сценариями.")
	var back := _make_button("← На главную", Color("#FFFFFF"), Color("#24558B"))
	back.pressed.connect(_show_home)
	content.add_child(back)

func _show_placeholder(section: String, subject: String) -> void:
	_clear_content()
	_heading(section, subject)
	var note := Label.new()
	note.text = "Этот экран пока не перенесён. Он останется в плане миграции и не будет отмечен как готовый до реализации и проверки."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color("#54708F"))
	content.add_child(note)
	var back := _make_button("← К предметам", Color("#FFFFFF"), Color("#24558B"))
	back.pressed.connect(_show_home)
	content.add_child(back)

func _make_button(caption: String, background: Color, foreground: Color) -> Button:
	var button := Button.new()
	button.text = caption
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", foreground)
	var normal := StyleBoxFlat.new()
	normal.bg_color = background
	normal.corner_radius_top_left = 14
	normal.corner_radius_top_right = 14
	normal.corner_radius_bottom_left = 14
	normal.corner_radius_bottom_right = 14
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 9
	normal.content_margin_bottom = 9
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = background.darkened(0.08)
	button.add_theme_stylebox_override("pressed", pressed)
	return button
