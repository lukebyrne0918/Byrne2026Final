extends Control

func _ready():
	play_season()


# A random opponent rating
func get_opponent_rating():
	return randfn(GameData.OPPONENT_AVERAGE, GameData.OPPONENT_SPREAD)


# Chance (0 to 1) of beating an opponent
func get_win_chance(my_rating, opponent_rating):
	var difference = my_rating - opponent_rating
	return 1.0 / (1.0 + exp(-GameData.STEEPNESS * difference))


func play_season():
	var my_rating = GameData.get_team_rating()
	var wins = 0
	var losses = 0
	var streak = 0
	var longest_streak = 0
	var results = ""

	for game in range(1, GameData.GAMES_IN_SEASON + 1):
		var opponent = get_opponent_rating()
		if randf() < get_win_chance(my_rating, opponent):
			wins = wins + 1
			streak = streak + 1
			if streak > longest_streak:
				longest_streak = streak
			results = results + "W "
		else:
			losses = losses + 1
			streak = 0
			results = results + "[color=#c8102e]L[/color] "
		# Start a new line after every 10 games
		if game % 10 == 0:
			results = results + "\n"

	%ResultsText.text = results
	%RecordLabel.text = str(wins) + "-" + str(losses)
	%VerdictLabel.text = get_verdict(wins)
	%StatsLabel.text = "Team rating " + ("%.1f" % my_rating) + "     Longest win streak " + str(longest_streak)

	if wins > GameData.best_wins:
		GameData.best_wins = wins


# Picks a message based on how many games you won
func get_verdict(wins):
	if wins == 82:
		return "82-0. A perfect season."
	elif wins >= 78:
		return "So close. An all-time great team."
	elif wins >= 70:
		return "A dynasty-level season."
	elif wins >= 60:
		return "A strong contender."
	elif wins >= 48:
		return "A solid playoff team."
	else:
		return "Back to the draft board."


# Goes back to the draft screen
func _on_new_draft_button_pressed():
	get_tree().change_scene_to_file("res://scenes/draft.tscn")
