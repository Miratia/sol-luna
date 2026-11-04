# Musique du jeu : un morceau par carte, avec un fondu enchaîné quand on change de lieu.
# C'est un autoload : on l'appelle "Music" partout dans le code.
#   Music.play_for_map("courtyard")   la musique de cette carte (tableau MAP_MUSIC ci-dessous) ; appelé par map.gd
#   Music.play("the_end")             un morceau précis (fichier assets/audio/music/<nom>.mp3)
#   Music.stop(2.0)                   la musique s'éteint en fondu (ex. au début de la cinématique d'intro)
# Si le morceau demandé est déjà en train de jouer (deux cartes avec la même musique), il continue sans coupure.
extends Node

# Musique de chaque carte (nom du fichier dans scenes/maps/, sans .tscn) -> morceau (assets/audio/music/<nom>.mp3).
# Une carte absente du tableau garde la musique en cours.
const MAP_MUSIC := {
	"fresco_hall": "deervalor_castle",
	"courtyard": "deervalor_castle",
	"castle_wing": "deervalor_castle",
	"throne_room": "deervalor_castle",
	"village": "deervalor_castle",
	"windleaf_village": "windleaf",
	"windleaf_hamlet": "windleaf",
	"windleaf_archery": "windleaf",
	"windleaf_bear_path": "windleaf_forest",
}
const MUSIC_FOLDER := "res://assets/audio/music/"
# Volume des morceaux (en décibels : 0 = volume d'origine, -6 = environ deux fois moins fort).
const VOLUME_DB := -6.0
# Durée des fondus (secondes).
const FADE_SECONDS := 1.5
# Volume "presque muet" de départ et d'arrivée des fondus.
const SILENT_DB := -60.0

var player: AudioStreamPlayer = null
var current := ""


func play_for_map(map_name: String) -> void:
	if MAP_MUSIC.has(map_name):
		play(MAP_MUSIC[map_name])


func play(track: String) -> void:
	if track == current and player != null:
		return
	current = track
	_fade_out_and_free(player, FADE_SECONDS)
	var stream: AudioStream = load(MUSIC_FOLDER + track + ".mp3")
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true   # le morceau recommence quand il est fini
	player = AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = SILENT_DB
	# La musique continue pendant les pauses (panneau des quêtes, bandeaux...).
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(player)
	player.play()
	create_tween().tween_property(player, "volume_db", VOLUME_DB, FADE_SECONDS)


func stop(seconds: float = FADE_SECONDS) -> void:
	_fade_out_and_free(player, seconds)
	player = null
	current = ""


func _fade_out_and_free(old_player: AudioStreamPlayer, seconds: float) -> void:
	if old_player == null:
		return
	var tween := create_tween()
	tween.tween_property(old_player, "volume_db", SILENT_DB, seconds)
	tween.tween_callback(old_player.queue_free)
