extends RefCounted
class_name CurriculumRepository

static func load_lessons(grade: int, subject_name: String) -> Array:
	var results: Array = []
	var directory := DirAccess.open("res://data/curriculum")
	if directory == null:
		return results
	for filename in directory.get_files():
		if not filename.ends_with(".json"):
			continue
		var raw := FileAccess.get_file_as_string("res://data/curriculum/" + filename)
		var parsed: Variant = JSON.parse_string(raw)
		if not parsed is Dictionary:
			continue
		if int(parsed.get("grade", -1)) != grade:
			continue
		if str(parsed.get("subject", "")) != subject_name:
			continue
		var lessons: Array = parsed.get("lessons", [])
		for lesson in lessons:
			if lesson is Dictionary:
				results.append(lesson)
	return results
