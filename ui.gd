extends Control

const Shift = preload("res://shift.gd")

func _process(_delta: float) -> void:
	if Global.lives <= 0:
		get_tree().change_scene_to_file("res://GameOver.tscn")
		return
	var rank := 0
	for i in range(Shift.GOALS.size()):
		if Global.score >= Shift.GOALS[i]:
			rank = i
	$Label.text = "PUNTI: %d\n%s" % [Global.score, Shift.RANKS[rank]]
