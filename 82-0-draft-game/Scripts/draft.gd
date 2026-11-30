extends Control

var current_team = ""

var team_players = []


# Runs once when the screen opens.
func _ready():
	GameData.reset_lineup()
	%SeasonButton.visible = false
	%TeamNameLabel.text = "No team yet"
	%TeamFromLabel.text = "Spin to find out who you can draft from."
	%MessageLabel.text = "Pick 1 of 5"
	if GameData.best_wins == -1:
		%BestLabel.text = "Best: none yet"
	else:
		var best_losses = GameData.GAMES_IN_SEASON - GameData.best_wins
		%BestLabel.text = "Best: " + str(GameData.best_wins) + "-" + str(best_losses)
	show_lineup()


# ---------- Button functions ----------

# Picks a random team and shows its players.
func _on_spin_button_pressed():
	var number = randi_range(0, GameData.teams.size() - 1)
	var team = GameData.teams[number]
	current_team = team["name"]
	%TeamNameLabel.text = team["name"]
	%TeamFromLabel.text = team["from"]
	show_team_players()


func _on_pg_button_pressed():
	draft_to("PG")


func _on_sg_button_pressed():
	draft_to("SG")


func _on_sf_button_pressed():
	draft_to("SF")


func _on_pf_button_pressed():
	draft_to("PF")


func _on_c_button_pressed():
	draft_to("C")


# Goes to the season screen.
func _on_season_button_pressed():
	get_tree().change_scene_to_file("res://scenes/season.tscn")


# ---------- Helper functions ----------

# Main position plus alt positions, like "SF/PF".
func positions_text(player):
	var text = player["position"]
	for alt in player["altPositions"]:
		text = text + "/" + alt
	return text


# True if the player can fill at least one of your open spots.
func fits_an_open_spot(player):
	for spot in GameData.POSITIONS:
		if GameData.lineup[spot] == -1 and GameData.can_play(player, spot):
			return true
	return false


# Fills the list with every player on the current team.
func show_team_players():
	%PlayerList.clear()
	team_players.clear()
	var anyone_fits = false

	for i in range(GameData.players.size()):
		var player = GameData.players[i]
		if player["team"] == current_team:
			team_players.append(i)
			var line = player["name"] + "   " + positions_text(player) + "   " + str(int(player["overall"]))
			if GameData.is_on_my_team(i):
				line = line + "   (on your team)"
			elif fits_an_open_spot(player):
				anyone_fits = true
			%PlayerList.add_item(line)

	if anyone_fits:
		# You must pick from this team, so no more spins until you do.
		%SpinButton.disabled = true
		%MessageLabel.text = "Click a player, then a Draft button."
	else:
		# Free spin rule: nobody fits, so spin again.
		current_team = ""
		%MessageLabel.text = "Nobody on this team fits an open spot. Spin again for free!"


# Tries to put the selected player in a spot.
func draft_to(spot):
	if current_team == "":
		%MessageLabel.text = "Spin for a team first."
		return

	var selected = %PlayerList.get_selected_items()
	if selected.size() == 0:
		%MessageLabel.text = "Click a player in the list first."
		return

	var player_index = team_players[selected[0]]
	var player = GameData.players[player_index]

	if GameData.is_on_my_team(player_index):
		%MessageLabel.text = player["name"] + " is already on your team."
	elif GameData.lineup[spot] != -1:
		%MessageLabel.text = "Your " + spot + " spot is already filled."
	elif GameData.can_play(player, spot) == false:
		%MessageLabel.text = player["name"] + " can't play " + spot + "."
	else:
		GameData.lineup[spot] = player_index
		finish_pick()


# After a pick: update the lineup and get ready for the next spin.
func finish_pick():
	current_team = ""
	%PlayerList.clear()
	team_players.clear()
	show_lineup()

	var open_spots = GameData.count_open_spots()
	if open_spots > 0:
		%SpinButton.disabled = false
		%TeamNameLabel.text = "No team yet"
		%TeamFromLabel.text = "Spin for your next pick."
		%MessageLabel.text = "Pick " + str(6 - open_spots) + " of 5"
	else:
		%TeamNameLabel.text = "Lineup set"
		%TeamFromLabel.text = "Your starting five is ready."
		%MessageLabel.text = "Draft complete!"
		%SeasonButton.visible = true


# Writes the five lineup spots into LineupLabel, one per line.
func show_lineup():
	var text = ""
	for spot in GameData.POSITIONS:
		if GameData.lineup[spot] == -1:
			text = text + spot + "   Open\n"
		else:
			var player = GameData.players[GameData.lineup[spot]]
			var rating = int(GameData.get_rating(player, spot))
			var player_name = player["name"]
			if player["position"] != spot:
				player_name = player_name + "*"
			text = text + spot + "   " + player_name + "   " + str(rating) + "\n"
	%LineupLabel.text = text

	var team_rating = GameData.get_team_rating()
	if team_rating == 0:
		%TeamRatingLabel.text = "Team rating: -"
	else:
		%TeamRatingLabel.text = "Team rating: " + ("%.1f" % team_rating)
