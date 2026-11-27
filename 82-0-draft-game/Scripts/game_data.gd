# game_data.gd
# Shared by every screen. Holds the rules, the players, your lineup,
# and helper functions. Registered as an autoload named GameData.
extends Node

# ----- Rules (change these to make the game easier or harder) -----
const POSITIONS = ["PG", "SG", "SF", "PF", "C"]
const OUT_OF_POSITION_PENALTY = 4
const OPPONENT_AVERAGE = 83.5
const STEEPNESS = 0.5
const GAMES_IN_SEASON = 82
const SAVE_PATH = "user://best_record.cfg"

# ----- Data -----
var teams = []
var players = []

# Your lineup. Each spot holds a player's number in the players list,
# or -1 if the spot is empty.
var lineup = {"PG": -1, "SG": -1, "SF": -1, "PF": -1, "C": -1}


# _ready runs once, automatically, when the game starts.
func _ready():
	load_data()


# Reads players.json and fills the teams and players lists.
func load_data():
	var file = FileAccess.open("res://data/players.json", FileAccess.READ)
	var text = file.get_as_text()
	var data = JSON.parse_string(text)
	teams = data["teams"]
	players = data["players"]
	print("Loaded " + str(players.size()) + " players")


# Empties every spot so a new draft can start.
func reset_lineup():
	for spot in POSITIONS:
		lineup[spot] = -1


# Counts the empty spots.
func count_open_spots():
	var count = 0
	for spot in POSITIONS:
		if lineup[spot] == -1:
			count = count + 1
	return count


# True if this player is already in the lineup.
func is_on_my_team(player_index):
	for spot in POSITIONS:
		if lineup[spot] == player_index:
			return true
	return false


# True if the player can play this position (main or alt).
func can_play(player, position):
	if player["position"] == position:
		return true
	for alt in player["altPositions"]:
		if alt == position:
			return true
	return false


# Full rating at the main position, lower anywhere else.
func get_rating(player, position):
	if player["position"] == position:
		return player["overall"]
	else:
		return player["overall"] - OUT_OF_POSITION_PENALTY


# Average rating of everyone in the lineup (0 if empty).
func get_team_rating():
	var total = 0.0
	var count = 0
	for spot in POSITIONS:
		if lineup[spot] != -1:
			var player = players[lineup[spot]]
			total = total + get_rating(player, spot)
			count = count + 1
	if count == 0:
		return 0.0
	return total / count


# Best record: saved in a small file on the player's computer.
func load_best_wins():
	var config = ConfigFile.new()
	var error = config.load(SAVE_PATH)
	if error != OK:
		return -1
	return config.get_value("records", "best_wins", -1)
	

func save_best_wins(wins):
	if wins > load_best_wins():
		var config = ConfigFile.new()
		config.set_value("records", "best_wins", wins)
		config.save(SAVE_PATH)
