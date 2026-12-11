extends Node
class_name ZnaykaRewardManager

signal rewards_changed(snapshot: Dictionary)
signal daily_task_completed(task_id: String)
signal level_up(new_level: int)

const SAVE_PATH := "user://znayka_rewards.cfg"
const DAILY_TASKS := [
	{"id":"lesson", "title":"Пройди один урок", "kind":"lesson", "target":1},
	{"id":"game", "title":"Заверши одну мини-игру", "kind":"game", "target":1},
	{"id":"accuracy", "title":"Дай 5 правильных ответов", "kind":"correct_answer", "target":5}
]

var stars: int = 0
var coins: int = 0
var xp: int = 0
var streak_days: int = 0
var level: int = 1
var last_active_day: int = -1
var daily_day: String = ""
var daily_progress: Dictionary = {}
var daily_claimed: Dictionary = {}
var game_skill: Dictionary = {}

func _ready() -> void:
	_load_state()
	_refresh_daily_tasks()
	_emit_snapshot()

func complete_game(game_id: String, score_percent: int, duration_seconds: int) -> Dictionary:
	var score := clampi(score_percent, 0, 100)
	var earned_stars := 3 if score >= 90 else (2 if score >= 70 else (1 if score >= 50 else 0))
	var earned_coins := earned_stars * 5
	var earned_xp := maxi(5, score)
	var old_level := level

	stars += earned_stars
	coins += earned_coins
	xp += earned_xp
	_update_level(old_level)
	_record_day_activity()
	_record_activity("game")
	_update_game_skill(game_id, score >= 70)
	_save_state()

	var result := {
		"game_id": game_id,
		"score_percent": score,
		"duration_seconds": maxi(0, duration_seconds),
		"stars": earned_stars,
		"coins": earned_coins,
		"xp": earned_xp,
		"level": level
	}
	_emit_snapshot()
	return result

func record_activity(kind: String) -> void:
	_record_day_activity()
	_record_activity(kind)
	_save_state()
	_emit_snapshot()

func record_answer(is_correct: bool, game_id: String = "") -> int:
	_record_day_activity()
	if is_correct:
		_record_activity("correct_answer")
	if not game_id.is_empty():
		_update_game_skill(game_id, is_correct)
	_save_state()
	_emit_snapshot()
	return get_difficulty(game_id) if not game_id.is_empty() else 1

func get_difficulty(game_id: String) -> int:
	var skill: Dictionary = game_skill.get(game_id, {})
	return clampi(int(skill.get("difficulty", 1)), 1, 3)

func get_daily_tasks() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for task in DAILY_TASKS:
		var task_id: String = str(task.id)
		var progress := int(daily_progress.get(task_id, 0))
		var target := int(task.target)
		result.append({
			"id": task_id,
			"title": str(task.title),
			"progress": mini(progress, target),
			"target": target,
			"completed": progress >= target,
			"claimed": bool(daily_claimed.get(task_id, false))
		})
	return result

func get_snapshot() -> Dictionary:
	return {
		"stars": stars,
		"coins": coins,
		"xp": xp,
		"level": level,
		"streak_days": streak_days,
		"daily_tasks": get_daily_tasks()
	}

func _record_activity(kind: String) -> void:
	for task in DAILY_TASKS:
		if str(task.kind) != kind:
			continue
		var task_id: String = str(task.id)
		var before := int(daily_progress.get(task_id, 0))
		var target := int(task.target)
		if before >= target or bool(daily_claimed.get(task_id, false)):
			continue
		var after: int = mini(before + 1, target)
		daily_progress[task_id] = after
		if after >= target:
			daily_claimed[task_id] = true
			coins += 10
			xp += 20
			var old_level := level
			_update_level(old_level)
			daily_task_completed.emit(task_id)

func _record_day_activity() -> void:
	var today := int(floor(Time.get_unix_time_from_system() / 86400.0))
	if today == last_active_day:
		return
	if today == last_active_day + 1:
		streak_days += 1
	else:
		streak_days = 1
	last_active_day = today

func _refresh_daily_tasks() -> void:
	var today := Time.get_date_string_from_system()
	if daily_day == today:
		return
	daily_day = today
	daily_progress.clear()
	daily_claimed.clear()
	for task in DAILY_TASKS:
		daily_progress[str(task.id)] = 0
		daily_claimed[str(task.id)] = false
	_save_state()

func _update_game_skill(game_id: String, success: bool) -> void:
	if game_id.is_empty():
		return
	var skill: Dictionary = game_skill.get(game_id, {
		"difficulty": 1,
		"success_streak": 0,
		"error_streak": 0
	})
	if success:
		skill.success_streak = int(skill.get("success_streak", 0)) + 1
		skill.error_streak = 0
		if int(skill.success_streak) >= 3:
			skill.difficulty = mini(3, int(skill.difficulty) + 1)
			skill.success_streak = 0
	else:
		skill.error_streak = int(skill.get("error_streak", 0)) + 1
		skill.success_streak = 0
		if int(skill.error_streak) >= 2:
			skill.difficulty = maxi(1, int(skill.difficulty) - 1)
			skill.error_streak = 0
	game_skill[game_id] = skill

func _update_level(previous_level: int) -> void:
	level = maxi(1, int(floor(float(xp) / 250.0)) + 1)
	if level > previous_level:
		level_up.emit(level)

func _load_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	stars = maxi(0, int(config.get_value("rewards", "stars", 0)))
	coins = maxi(0, int(config.get_value("rewards", "coins", 0)))
	xp = maxi(0, int(config.get_value("rewards", "xp", 0)))
	streak_days = maxi(0, int(config.get_value("rewards", "streak_days", 0)))
	level = maxi(1, int(config.get_value("rewards", "level", 1)))
	last_active_day = int(config.get_value("rewards", "last_active_day", -1))
	daily_day = str(config.get_value("daily", "day", ""))
	daily_progress = config.get_value("daily", "progress", {}) as Dictionary
	daily_claimed = config.get_value("daily", "claimed", {}) as Dictionary
	game_skill = config.get_value("learning", "game_skill", {}) as Dictionary

func _save_state() -> void:
	var config := ConfigFile.new()
	config.set_value("rewards", "stars", stars)
	config.set_value("rewards", "coins", coins)
	config.set_value("rewards", "xp", xp)
	config.set_value("rewards", "streak_days", streak_days)
	config.set_value("rewards", "level", level)
	config.set_value("rewards", "last_active_day", last_active_day)
	config.set_value("daily", "day", daily_day)
	config.set_value("daily", "progress", daily_progress)
	config.set_value("daily", "claimed", daily_claimed)
	config.set_value("learning", "game_skill", game_skill)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Не удалось сохранить награды Знайки: %s" % error_string(error))

func _emit_snapshot() -> void:
	rewards_changed.emit(get_snapshot())
