extends Node3D

const GRID_W := 12
const GRID_H := 10
const CELL := 1.0
const VIEW_W := 960.0
const VIEW_H := 540.0

var camera: Camera3D
var ui_status: Label
var ui_title: Label
var battle_button: Button
var attack_button: Button
var end_button: Button
var reset_button: Button
var units: Array[Dictionary] = []
var selected := 0
var actions := 2
var camera_zoomed := false
var message := "Valclair — sélectionne un héros puis une case bleue."
var grid_root: Node3D
var unit_root: Node3D
var terrain_root: Node3D
var mats: Dictionary = {}

func _ready() -> void:
    _make_materials()
    if ResourceLoader.exists("res://assets/valclair.glb"):
        _build_imported_world()
    else:
        _build_world()
    _build_camera()
    _build_units()
    _build_ui()
    _refresh_grid()
    _refresh_ui()

func _make_materials() -> void:
    mats = {
        "grass": _mat(Color("#596b3c")),
        "grass_light": _mat(Color("#74834b")),
        "path": _mat(Color("#8c7654")),
        "stone": _mat(Color("#8a806b")),
        "stone_light": _mat(Color("#b2a58a")),
        "stone_dark": _mat(Color("#5d574d")),
        "wood": _mat(Color("#67442b")),
        "wood_light": _mat(Color("#987044")),
        "roof": _mat(Color("#74443a")),
        "roof_blue": _mat(Color("#405b70")),
        "foliage": _mat(Color("#3c613d")),
        "foliage_gold": _mat(Color("#9b7938")),
        "hero": _mat(Color("#c49b58")),
        "hero_blue": _mat(Color("#668fa8")),
        "enemy": _mat(Color("#7d4d43")),
        "skin": _mat(Color("#d9b18a")),
        "iron": _mat(Color("#353b3d"), 0.42, 0.55),
        "gold": _mat(Color("#d5b45e"), 0.4, 0.35),
        "move": _mat(Color(0.05, 0.42, 0.95, 0.56), 0.35, 0.1, true),
        "attack": _mat(Color(0.63, 0.12, 0.83, 0.58), 0.35, 0.1, true)
    }

func _mat(color: Color, roughness := 0.86, metallic := 0.0, transparent := false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    if transparent:
        material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    return material

func _box(parent: Node3D, name: String, size: Vector3, pos: Vector3, material: Material, bevel := 0.0) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var item := MeshInstance3D.new()
    item.name = name
    item.mesh = mesh
    item.material_override = material
    item.position = pos
    parent.add_child(item)
    if bevel > 0.0:
        var bevel_mesh := mesh
        item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    return item

func _cylinder(parent: Node3D, name: String, radius: float, height: float, pos: Vector3, material: Material) -> MeshInstance3D:
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = 12
    var item := MeshInstance3D.new()
    item.name = name
    item.mesh = mesh
    item.material_override = material
    item.position = pos
    parent.add_child(item)
    return item

func _sphere(parent: Node3D, name: String, radius: float, pos: Vector3, material: Material) -> MeshInstance3D:
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 16
    mesh.rings = 8
    var item := MeshInstance3D.new()
    item.name = name
    item.mesh = mesh
    item.material_override = material
    item.position = pos
    parent.add_child(item)
    return item


func _build_imported_world() -> void:
    terrain_root = Node3D.new()
    terrain_root.name = "Valclair_Higgsfield_Environment"
    add_child(terrain_root)
    unit_root = Node3D.new()
    unit_root.name = "Tactical_Units"
    add_child(unit_root)
    grid_root = Node3D.new()
    grid_root.name = "Tactical_Grid_Overlay"
    add_child(grid_root)
    var imported_scene: PackedScene = load("res://assets/valclair.glb") as PackedScene
    if imported_scene != null:
        var environment_instance := imported_scene.instantiate()
        environment_instance.name = "Higgsfield_Valclair_3D"
        environment_instance.rotation_degrees.x = 90.0
        terrain_root.add_child(environment_instance)

func _build_world() -> void:
    terrain_root = Node3D.new()
    terrain_root.name = "Valclair_3D_Terrain"
    add_child(terrain_root)
    unit_root = Node3D.new()
    unit_root.name = "Tactical_Units"
    add_child(unit_root)
    grid_root = Node3D.new()
    grid_root.name = "Tactical_Grid_Overlay"
    add_child(grid_root)

    var ground := _box(terrain_root, "Autumn_ground", Vector3(15.0, 0.35, 13.0), Vector3(0, -0.24, 0), mats.grass, 0.0)
    for z in range(GRID_H):
        for x in range(GRID_W):
            var h := _height_for(Vector2i(x, z))
            var wx := float(x) - 5.5
            var wz := float(z) - 4.5
            var path_tile := (x >= 4 and x <= 7 and z >= 3 and z <= 6) or (z == 7 and x >= 2 and x <= 9)
            var tile_mat: Material = mats.path if path_tile else (mats.grass_light if (x + z) % 4 == 0 else mats.grass)
            if h > 0.0:
                _box(terrain_root, "Raised_stone_%d_%d" % [x,z], Vector3(0.98, h, 0.98), Vector3(wx, h * 0.5 - 0.04, wz), mats.stone_dark, 0.0)
            _box(terrain_root, "Tile_%d_%d" % [x,z], Vector3(0.96, 0.12, 0.96), Vector3(wx, h + 0.02, wz), tile_mat, 0.0)

    _build_keep()
    _build_houses()
    _build_trees()
    _build_stairs()
    _build_lighting()

func _height_for(cell: Vector2i) -> float:
    if cell.x >= 7 and cell.x <= 9 and cell.y >= 2 and cell.y <= 4:
        return 2.35
    if cell.x >= 3 and cell.x <= 8 and cell.y >= 2 and cell.y <= 6:
        return 1.25
    return 0.0

func _build_keep() -> void:
    # Stone keep, crenellated parapets and a raised timber walk, echoing the reference image.
    for x in range(3, 9):
        for z in range(2, 7):
            var h := _height_for(Vector2i(x,z))
            if h > 0.0:
                var wx := float(x) - 5.5
                var wz := float(z) - 4.5
                _box(terrain_root, "Keep_top_%d_%d" % [x,z], Vector3(0.96, 0.10, 0.96), Vector3(wx, h + 0.10, wz), mats.stone_light, 0.0)
    # Front parapet
    for x in range(3, 9):
        var wx := float(x) - 5.5
        _box(terrain_root, "Front_battlement_%d" % x, Vector3(0.72, 0.72, 0.30), Vector3(wx, 2.02, 2.35), mats.stone, 0.0)
    for z in range(2, 6):
        var wz := float(z) - 4.5
        _box(terrain_root, "Right_battlement_%d" % z, Vector3(0.30, 0.72, 0.72), Vector3(2.95, 2.02, wz), mats.stone, 0.0)
    # Four corner turrets
    for p in [Vector2(-2.8,-2.8), Vector2(2.8,-2.8), Vector2(-2.8,2.8), Vector2(2.8,2.8)]:
        _box(terrain_root, "Turret_body", Vector3(0.95, 2.45, 0.95), Vector3(p.x, 1.15, p.y), mats.stone_light, 0.0)
        _box(terrain_root, "Turret_cap", Vector3(1.08, 0.25, 1.08), Vector3(p.x, 2.50, p.y), mats.wood, 0.0)
        var roof_mesh := CylinderMesh.new()
        roof_mesh.top_radius = 0.0
        roof_mesh.bottom_radius = 0.70
        roof_mesh.height = 0.90
        roof_mesh.radial_segments = 4
        var roof := MeshInstance3D.new()
        roof.name = "Turret_roof"
        roof.mesh = roof_mesh
        roof.material_override = mats.roof
        roof.position = Vector3(p.x, 3.08, p.y)
        roof.rotation.y = PI / 4.0
        terrain_root.add_child(roof)
    # Timber upper deck
    _box(terrain_root, "Upper_wood_deck", Vector3(2.9, 0.16, 2.1), Vector3(1.7, 2.48, -1.65), mats.wood_light, 0.0)
    for i in range(7):
        _box(terrain_root, "Deck_plank_%d" % i, Vector3(2.8, 0.025, 0.035), Vector3(1.7, 2.58, -2.55 + float(i) * 0.30), mats.wood, 0.0)
    # Small masonry buttresses
    for x in [-1.8, -0.8, 0.2, 1.2]:
        _box(terrain_root, "Wall_buttress", Vector3(0.22, 1.35, 0.25), Vector3(x, 0.70, 1.72), mats.stone_light, 0.0)

func _build_houses() -> void:
    _house(Vector3(-5.0, 0.0, -1.8), mats.roof)
    _house(Vector3(5.1, 0.0, 3.1), mats.roof_blue)
    _house(Vector3(-4.9, 0.0, 3.2), mats.wood_light)

func _house(pos: Vector3, roof_material: Material) -> void:
    _box(terrain_root, "House_walls", Vector3(1.9, 1.45, 1.65), pos + Vector3(0, 0.72, 0), mats.stone_light, 0.0)
    _box(terrain_root, "House_roof", Vector3(2.25, 0.22, 1.95), pos + Vector3(0, 1.58, 0), roof_material, 0.0)
    _box(terrain_root, "House_door", Vector3(0.42, 0.78, 0.06), pos + Vector3(0, 0.40, 0.84), mats.wood, 0.0)
    _box(terrain_root, "House_window_left", Vector3(0.22, 0.30, 0.05), pos + Vector3(-0.55, 0.88, 0.84), mats.iron, 0.0)
    _box(terrain_root, "House_window_right", Vector3(0.22, 0.30, 0.05), pos + Vector3(0.55, 0.88, 0.84), mats.iron, 0.0)

func _build_trees() -> void:
    for p in [Vector2(-6.0,-3.8), Vector2(-6.2,2.4), Vector2(5.9,-3.8), Vector2(6.2,4.2), Vector2(-3.8,4.5)]:
        _cylinder(terrain_root, "Tree_trunk", 0.16, 1.25, Vector3(p.x, 0.62, p.y), mats.wood)
        _sphere(terrain_root, "Autumn_canopy", 0.82, Vector3(p.x, 1.55, p.y), mats.foliage_gold)
        _sphere(terrain_root, "Canopy_shadow", 0.58, Vector3(p.x + 0.38, 1.42, p.y - 0.20), mats.foliage)

func _build_stairs() -> void:
    for i in range(5):
        var x := -1.0 + float(i) * 0.30
        var y := 0.18 + float(i) * 0.24
        _box(terrain_root, "Stone_stair_%d" % i, Vector3(1.25, 0.34, 0.58), Vector3(x, y, 2.05 - float(i) * 0.16), mats.stone_light, 0.0)
    # Timber bridge between the high deck and the keep.
    _box(terrain_root, "Wooden_bridge", Vector3(1.05, 0.14, 1.75), Vector3(1.65, 2.40, -0.10), mats.wood_light, 0.0)

func _build_lighting() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("#817e70")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("#b7c0b0")
    env.ambient_light_energy = 0.55
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = env
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.name = "Warm_afternoon_sun"
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    add_child(sun)

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.name = "Isometric_camera"
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 19.0
    camera.near = 0.1
    camera.far = 250.0
    add_child(camera)
    camera.position = Vector3(15.0, 18.0, 17.0)
    camera.look_at(Vector3(0.0, 0.8, 0.0), Vector3.UP)
    camera.make_current()

func _build_units() -> void:
    _add_unit("Aren", 0, Vector2i(4,5), 34, 34, mats.hero)
    _add_unit("Lyra", 0, Vector2i(5,4), 26, 26, mats.hero_blue)
    _add_unit("Borin", 0, Vector2i(3,5), 40, 40, mats.wood_light)
    _add_unit("Pillard", 1, Vector2i(8,3), 24, 24, mats.enemy)
    _add_unit("Rôdeur", 1, Vector2i(9,5), 28, 28, mats.enemy)
    _add_unit("Brute", 1, Vector2i(7,6), 36, 36, mats.enemy)

func _add_unit(unit_name: String, team: int, cell: Vector2i, hp: int, max_hp: int, body_material: Material) -> void:
    var actor := Node3D.new()
    actor.name = unit_name
    unit_root.add_child(actor)
    var h := _height_for(cell)
    var pos := _cell_world(cell)
    actor.position = Vector3(pos.x, h + 0.16, pos.z)
    _cylinder(actor, "Base", 0.30, 0.12, Vector3(0, 0.06, 0), mats.gold if team == 0 else mats.iron)
    _cylinder(actor, "Body", 0.22, 0.62, Vector3(0, 0.42, 0), body_material)
    _sphere(actor, "Head", 0.19, Vector3(0, 0.86, 0), mats.skin)
    _cylinder(actor, "Helmet", 0.22, 0.13, Vector3(0, 1.02, 0), mats.gold if team == 0 else mats.iron)
    _box(actor, "Sword", Vector3(0.07, 0.66, 0.08), Vector3(0.34, 0.43, 0), mats.iron, 0.0)
    units.append({"name":unit_name, "team":team, "cell":cell, "hp":hp, "max_hp":max_hp, "atk":9 if team == 0 else 7, "node":actor, "alive":true})

func _cell_world(cell: Vector2i) -> Vector3:
    return Vector3(float(cell.x) - 5.5, 0.0, float(cell.y) - 4.5)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    layer.name = "HUD"
    add_child(layer)
    var panel := ColorRect.new()
    panel.color = Color(0.035, 0.055, 0.07, 0.88)
    panel.position = Vector2(0, 0)
    panel.size = Vector2(VIEW_W, 66)
    layer.add_child(panel)
    ui_title = Label.new()
    ui_title.position = Vector2(20, 7)
    ui_title.size = Vector2(700, 27)
    ui_title.text = "VISION OF ANCIENTS  •  VALCLAIR"
    ui_title.add_theme_font_size_override("font_size", 19)
    ui_title.add_theme_color_override("font_color", Color("#f0d7a1"))
    layer.add_child(ui_title)
    ui_status = Label.new()
    ui_status.position = Vector2(20, 34)
    ui_status.size = Vector2(700, 24)
    ui_status.text = message
    ui_status.add_theme_font_size_override("font_size", 12)
    ui_status.add_theme_color_override("font_color", Color("#e4e6d9"))
    layer.add_child(ui_status)
    battle_button = Button.new()
    battle_button.position = Vector2(785, 12)
    battle_button.size = Vector2(155, 42)
    battle_button.text = "DÉZOOMER" if camera_zoomed else "ZOOMER"
    battle_button.pressed.connect(_toggle_camera_zoom)
    layer.add_child(battle_button)
    var bottom := ColorRect.new()
    bottom.color = Color(0.035, 0.055, 0.07, 0.92)
    bottom.position = Vector2(0, 486)
    bottom.size = Vector2(VIEW_W, 54)
    layer.add_child(bottom)
    var unit_label := Label.new()
    unit_label.name = "UnitLabel"
    unit_label.position = Vector2(18, 497)
    unit_label.size = Vector2(470, 32)
    unit_label.add_theme_font_size_override("font_size", 15)
    unit_label.add_theme_color_override("font_color", Color("#f1e4c4"))
    layer.add_child(unit_label)
    attack_button = Button.new()
    attack_button.position = Vector2(520, 494)
    attack_button.size = Vector2(118, 38)
    attack_button.text = "ATTAQUER"
    attack_button.pressed.connect(_attack)
    layer.add_child(attack_button)
    end_button = Button.new()
    end_button.position = Vector2(646, 494)
    end_button.size = Vector2(128, 38)
    end_button.text = "FIN DU TOUR"
    end_button.pressed.connect(_enemy_turn)
    layer.add_child(end_button)
    reset_button = Button.new()
    reset_button.position = Vector2(782, 494)
    reset_button.size = Vector2(158, 38)
    reset_button.text = "RECOMMENCER"
    reset_button.pressed.connect(_reset_battle)
    layer.add_child(reset_button)

func _refresh_ui() -> void:
    if ui_status:
        ui_status.text = message
    if battle_button:
        battle_button.text = "DÉZOOMER" if camera_zoomed else "ZOOMER"
    var label := get_node_or_null("HUD/UnitLabel") as Label
    if label and units.size() > 0:
        var u: Dictionary = units[selected]
        label.text = "%s   PV %d/%d   •   Actions : %d" % [u.name, u.hp, u.max_hp, actions]
    if attack_button:
        attack_button.disabled = actions <= 0

func _toggle_camera_zoom() -> void:
    camera_zoomed = not camera_zoomed
    camera.size = 17.5 if camera_zoomed else 14.5
    battle_button.text = "DÉZOOMER" if camera_zoomed else "ZOOMER"

func _refresh_grid() -> void:
    for child in grid_root.get_children():
        child.queue_free()
    if units.is_empty():
        return
    var origin: Vector2i = units[selected].cell
    for z in range(GRID_H):
        for x in range(GRID_W):
            var cell := Vector2i(x,z)
            var distance: int = abs(x-origin.x) + abs(z-origin.y)
            var idx := _unit_at(cell)
            var is_enemy: bool = idx >= 0 and units[idx].team == 1
            if distance <= 3 and idx < 0:
                _box(grid_root, "Move_%d_%d" % [x,z], Vector3(0.90, 0.035, 0.90), Vector3(float(x)-5.5, _height_for(cell)+0.13, float(z)-4.5), mats.move, 0.0)
            elif is_enemy and distance <= 1:
                _box(grid_root, "Attack_%d_%d" % [x,z], Vector3(0.90, 0.04, 0.90), Vector3(float(x)-5.5, _height_for(cell)+0.15, float(z)-4.5), mats.attack, 0.0)

func _unit_at(cell: Vector2i) -> int:
    for i in range(units.size()):
        if units[i].alive and units[i].cell == cell:
            return i
    return -1

func _screen_to_cell(screen_pos: Vector2) -> Vector2i:
    var ray_origin := camera.project_ray_origin(screen_pos)
    var ray_dir := camera.project_ray_normal(screen_pos)
    var best_cell := Vector2i(-1,-1)
    var best_distance := INF
    for z in range(GRID_H):
        for x in range(GRID_W):
            var cell := Vector2i(x,z)
            var plane := Plane(Vector3.UP, _height_for(cell) + 0.10)
            var hit = plane.intersects_ray(ray_origin, ray_dir)
            if hit is Vector3:
                var wp: Vector3 = hit
                var center := _cell_world(cell)
                if abs(wp.x-center.x) <= 0.48 and abs(wp.z-center.z) <= 0.48:
                    var distance := ray_origin.distance_to(wp)
                    if distance < best_distance:
                        best_distance = distance
                        best_cell = cell
    return best_cell

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch and event.pressed:
        _handle_tap(event.position)
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _handle_tap(event.position)

func _handle_tap(pos: Vector2) -> void:
    if pos.y < 66.0 or pos.y > 485.0:
        return
    var cell := _screen_to_cell(pos)
    if cell.x < 0:
        return
    var idx := _unit_at(cell)
    if idx >= 0:
        if units[idx].team == 0:
            selected = idx
            message = "%s est sélectionné." % units[idx].name
        else:
            _attack_target(idx)
    elif actions > 0:
        var current: Vector2i = units[selected].cell
        var distance: int = abs(cell.x-current.x) + abs(cell.y-current.y)
        if distance <= 3 and _height_for(cell) <= _height_for(current) + 1.25:
            units[selected].cell = cell
            var p := _cell_world(cell)
            units[selected].node.position = Vector3(p.x, _height_for(cell) + 0.16, p.z)
            actions -= 1
            message = "Déplacement tactique effectué."
        else:
            message = "Cette case est trop éloignée ou inaccessible."
    _refresh_grid()
    _refresh_ui()

func _attack() -> void:
    if units.is_empty():
        return
    var source: Vector2i = units[selected].cell
    for i in range(units.size()):
        if units[i].alive and units[i].team == 1:
            var target: Vector2i = units[i].cell
            if abs(target.x-source.x) + abs(target.y-source.y) <= 1:
                _attack_target(i)
                return
    message = "Aucun ennemi à portée."
    _refresh_ui()

func _attack_target(index: int) -> void:
    if actions <= 0:
        message = "Plus d'action disponible."
        _refresh_ui()
        return
    var source: Vector2i = units[selected].cell
    var target: Vector2i = units[index].cell
    if abs(target.x-source.x) + abs(target.y-source.y) > 1:
        message = "La cible est trop éloignée."
        _refresh_ui()
        return
    units[index].hp = max(0, int(units[index].hp) - int(units[selected].atk))
    if units[index].hp == 0:
        units[index].alive = false
        units[index].node.visible = false
    actions -= 1
    message = "%s frappe %s !" % [units[selected].name, units[index].name]
    if _defeated(1):
        message = "VICTOIRE — Valclair est libérée !"
    _refresh_grid()
    _refresh_ui()

func _enemy_turn() -> void:
    for i in range(units.size()):
        if not units[i].alive or units[i].team != 1:
            continue
        var nearest := -1
        var best := 999
        for j in range(3):
            if units[j].alive:
                var d: int = abs(units[i].cell.x-units[j].cell.x) + abs(units[i].cell.y-units[j].cell.y)
                if d < best:
                    best = d
                    nearest = j
        if nearest >= 0 and best <= 1:
            units[nearest].hp = max(0, int(units[nearest].hp) - int(units[i].atk))
            if units[nearest].hp == 0:
                units[nearest].alive = false
                units[nearest].node.visible = false
    if _defeated(0):
        message = "DÉFAITE — recommence le combat."
    else:
        actions = 2
        selected = 0
        message = "À ton tour ! Deux actions disponibles."
    _refresh_grid()
    _refresh_ui()

func _defeated(team: int) -> bool:
    for unit in units:
        if unit.alive and unit.team == team:
            return false
    return true

func _reset_battle() -> void:
    for child in unit_root.get_children():
        child.queue_free()
    units.clear()
    _build_units()
    selected = 0
    actions = 2
    message = "Combat réinitialisé."
    _refresh_grid()
    _refresh_ui()
