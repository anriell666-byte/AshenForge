extends StaticBody3D
const ID = preload("res://scripts/items_data.gd")

var object_name: String = "Debris"
var material_id: String = "scrap"
var yield_amount: int = 2
var durability: float = 3.0
var max_durability: float = 3.0
var main_game
var required_tool_type: String = ""
var required_tool_level: int = 1

func setup(label: String, resource: String, amount: int, hits: float, game, tool_type: String = "", tool_level: int = 1) -> void:
    object_name = label
    material_id = resource
    yield_amount = amount
    durability = hits
    max_durability = hits
    main_game = game
    required_tool_type = tool_type if tool_type != "" else ("mining" if resource == "stone" else "chopping" if resource == "wood" else "prying")
    required_tool_level = maxi(1, tool_level)

const SFXS = preload("res://scripts/sfx.gd")

func damage_object() -> void:
    var damage := 1.0
    SFXS.at("gather_wood" if material_id == "wood" else ("gather_plant" if material_id in ["cloth", "food", "medicine", "plastic"] else "gather_stone"), global_position, 0.0)
    if is_instance_valid(main_game) and main_game.get("progress") != null:
        var progress = main_game.get("progress")
        damage = float(progress.call("harvest_power_for", required_tool_type, required_tool_level))
        if damage <= 0.0:
            var needed := String(progress.call("tool_name_for_type", required_tool_type))
            main_game.call("show_message", "Нужен инструмент: %s · уровень %d+" % [needed, required_tool_level])
            return
        progress.call("wear_for_harvest", required_tool_type, required_tool_level)
    durability -= damage
    if main_game:
        main_game.call("show_message", "%s: %d/%d" % [object_name, maxi(0, int(durability)), int(max_durability)])
    if durability <= 0.0:
        if main_game:
            main_game.call("spawn_loot", material_id, yield_amount, global_position)
            main_game.call("mark_salvaged", self)
            main_game.call("show_message", "+%d %s" % [yield_amount, String(ID.RES_LABELS.get(material_id, material_id))])
        queue_free()
