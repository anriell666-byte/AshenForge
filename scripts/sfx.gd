extends Node
## Sound effects and ambience. Other scripts call SFX.play / SFX.at through the static helpers below.
## Ambient layers are mixed from time of day and weather; water layers are driven by water_level (0..1)
## and are ready for ponds and lakes once those exist.

const DIR := "res://assets/audio/"
const NAMES := ["boss_roar", "boss_step", "build_place", "craft", "craft_done", "drink", "eat", "equip", "gather_plant",
    "gather_stone", "gather_wood", "heal", "hit_flesh", "hit_metal", "hit_wood", "level_up", "pickup", "pickup_rare",
    "player_death", "player_hurt", "quest_done", "stalker_screech", "step_dirt", "step_grass", "step_sand", "step_stone",
    "step_water", "step_wood", "swing", "throw", "ui_click", "ui_close", "ui_error", "ui_open", "water_drip",
    "water_splash_big", "water_splash_small", "water_swim", "zombie_attack", "zombie_death", "zombie_groan"]
const LOOPS := ["amb_forest", "amb_night", "amb_wind", "amb_rain", "amb_campfire", "water_stream", "water_river", "water_lake_waves", "water_lake_ambient"]
const DAY_LENGTH := 720.0

static var inst: Node = null

var variants := {}
var pool2d: Array[AudioStreamPlayer] = []
var pool3d: Array[AudioStreamPlayer3D] = []
var next2d := 0
var next3d := 0
var layers := {}              # loop name -> AudioStreamPlayer
var fire_player: AudioStreamPlayer3D
var camp_position := Vector3.ZERO
var clock := 0.0
var weather := "clear"        # clear | windy | rain
var weather_timer := 120.0
var water_level := 0.0        # 0..1, how near the player is to water
var water_kind := "stream"    # stream | river | lake
var master_volume := 1.0
var sfx_volume := 1.0
var ambient_volume := 0.8
var player_ref: Node3D

static func p(sound: String, db: float = 0.0, pitch_var: float = 0.07) -> void:
    if inst != null:
        inst.call("_play2d", sound, db, pitch_var)

static func at(sound: String, pos: Vector3, db: float = 0.0, pitch_var: float = 0.07) -> void:
    if inst != null:
        inst.call("_play3d", sound, pos, db, pitch_var)

func setup(game) -> void:
    inst = self
    camp_position = game.camp_position
    player_ref = game.player
    for n in NAMES:
        var list: Array = []
        if ResourceLoader.exists(DIR + n + ".ogg"):
            list.append(load(DIR + n + ".ogg"))
        else:
            var i := 1
            while ResourceLoader.exists("%s%s_%d.ogg" % [DIR, n, i]):
                list.append(load("%s%s_%d.ogg" % [DIR, n, i]))
                i += 1
        variants[n] = list
    for i in range(8):
        var a := AudioStreamPlayer.new()
        add_child(a)
        pool2d.append(a)
    for i in range(10):
        var b := AudioStreamPlayer3D.new()
        b.unit_size = 9.0
        b.max_distance = 50.0
        b.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
        add_child(b)
        pool3d.append(b)
    for n in LOOPS:
        if not ResourceLoader.exists(DIR + n + ".ogg"):
            continue
        var stream := load(DIR + n + ".ogg")
        if stream is AudioStreamOggVorbis:
            (stream as AudioStreamOggVorbis).loop = true
        if n == "amb_campfire":
            fire_player = AudioStreamPlayer3D.new()
            fire_player.stream = stream
            fire_player.unit_size = 5.0
            fire_player.max_distance = 22.0
            fire_player.volume_db = -6.0
            fire_player.position = camp_position + Vector3(1.1, 0.4, 0.3)
            add_child(fire_player)
            fire_player.play()
            continue
        var pl := AudioStreamPlayer.new()
        pl.stream = stream
        pl.volume_db = -60.0
        add_child(pl)
        pl.play()
        layers[n] = pl
    clock = DAY_LENGTH * 0.1

func _pick(sound: String) -> AudioStream:
    var list: Array = variants.get(sound, [])
    if list.is_empty():
        return null
    return list[randi() % list.size()]

func _play2d(sound: String, db: float, pitch_var: float) -> void:
    var s := _pick(sound)
    if s == null:
        return
    var pl := pool2d[next2d]
    next2d = (next2d + 1) % pool2d.size()
    pl.stream = s
    pl.volume_db = db + linear_to_db(maxf(0.001, sfx_volume * master_volume))
    pl.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
    pl.play()

func _play3d(sound: String, pos: Vector3, db: float, pitch_var: float) -> void:
    var s := _pick(sound)
    if s == null:
        return
    var pl := pool3d[next3d]
    next3d = (next3d + 1) % pool3d.size()
    pl.stream = s
    pl.global_position = pos
    pl.volume_db = db + linear_to_db(maxf(0.001, sfx_volume * master_volume))
    pl.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
    pl.play()

## 0 = full day, 1 = full night, with soft dusk and dawn.
func night_amount() -> float:
    var t := fmod(clock, DAY_LENGTH) / DAY_LENGTH
    if t < 0.55:
        return 0.0
    if t < 0.65:
        return (t - 0.55) / 0.10
    if t < 0.90:
        return 1.0
    return 1.0 - (t - 0.90) / 0.10

func _process(delta: float) -> void:
    clock += delta
    weather_timer -= delta
    if weather_timer <= 0.0:
        weather_timer = randf_range(120.0, 260.0)
        var r := randf()
        weather = "clear" if r < 0.6 else ("windy" if r < 0.85 else "rain")
    var night := night_amount()
    var target := {
        "amb_forest": (1.0 - night) * (0.55 if weather == "rain" else 1.0) * (1.0 - water_level * 0.4),
        "amb_night": night * (0.6 if weather == "rain" else 1.0),
        "amb_wind": 0.7 if weather == "windy" else (0.35 if weather == "rain" else 0.0),
        "amb_rain": 1.0 if weather == "rain" else 0.0,
        "water_stream": water_level if water_kind == "stream" else 0.0,
        "water_river": water_level if water_kind == "river" else 0.0,
        "water_lake_waves": water_level * 0.7 if water_kind == "lake" else 0.0,
        "water_lake_ambient": water_level * 0.7 if water_kind == "lake" else 0.0,
    }
    var base := linear_to_db(maxf(0.001, ambient_volume * master_volume))
    for n in layers:
        var pl: AudioStreamPlayer = layers[n]
        var want: float = float(target.get(n, 0.0))
        var db := -60.0 if want <= 0.01 else linear_to_db(want) - 9.0 + base
        pl.volume_db = lerpf(pl.volume_db, db, clampf(delta * 0.8, 0.0, 1.0))
    if fire_player != null:
        fire_player.volume_db = -4.0 + base * 0.5 - (6.0 if weather == "rain" else 0.0)
