extends Node2D

# Build 001: original, procedural prototype. No third-party game assets.
const W := 960.0
const H := 540.0
const TW := 64.0
const TH := 32.0
var mode := "village"
var player := Vector2(480, 300)
var target := Vector2(480, 300)
var moving := false
var units: Array[Dictionary] = []
var selected := 0
var actions := 2
var message := "Bienvenue à Valclair. Explore le village !"
var font: Font

func _ready() -> void:
    font = ThemeDB.fallback_font
    reset_battle()

func _process(delta: float) -> void:
    if mode == "village" and moving:
        var d := target - player
        if d.length() < 5:
            moving = false
        else:
            player += d.normalized() * 185.0 * delta
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(0, 0, W, H), Color("#17242a"))
    if mode == "village":
        draw_village()
    else:
        draw_battle()
    draw_rect(Rect2(0, 0, W, 66), Color("#101a22"))
    draw_string(font, Vector2(22, 29), "VISION OF ANCIENTS  •  BUILD 001", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#e9d39a"))
    draw_string(font, Vector2(22, 51), message, HORIZONTAL_ALIGNMENT_LEFT, 680, 11, Color("#d5dfd4"))
    button(Rect2(790, 12, 150, 40), "ALLER AU COMBAT" if mode == "village" else "RETOUR AU VILLAGE", Color("#9b7846"))
    if mode == "village":
        draw_circle(Vector2(90, 435), 48, Color(0.04, 0.08, 0.1, 0.48))
        draw_circle(Vector2(90, 435), 17, Color("#e8d39b"))
        draw_string(font, Vector2(150, 475), "Touche le sol pour marcher", HORIZONTAL_ALIGNMENT_LEFT, 300, 11, Color("#f0e5c7"))
    else:
        draw_rect(Rect2(0, 492, W, 48), Color("#101a22"))
        var u: Dictionary = units[selected]
        draw_string(font, Vector2(18, 521), "%s  PV %d/%d  •  Actions : %d" % [u.name, u.hp, u.max_hp, actions], HORIZONTAL_ALIGNMENT_LEFT, 400, 13, Color("#f3e7c7"))
        button(Rect2(510, 498, 120, 34), "ATTAQUER", Color("#a65a4e"))
        button(Rect2(642, 498, 120, 34), "FIN DU TOUR", Color("#577d91"))
        button(Rect2(774, 498, 165, 34), "RECOMMENCER", Color("#6c6d58"))

func iso(x: float, y: float) -> Vector2:
    return Vector2(480 + (x-y)*TW*0.5, 245 + (x+y)*TH*0.5)

func diamond(p: Vector2, color: Color) -> void:
    var pts := PackedVector2Array([p+Vector2(0,-16), p+Vector2(32,0), p+Vector2(0,16), p+Vector2(-32,0)])
    draw_colored_polygon(pts, color)
    draw_polyline(PackedVector2Array([pts[0],pts[1],pts[2],pts[3],pts[0]]), Color("#263c35"), 1.0, true)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
    var pts := PackedVector2Array()
    for i in range(24):
        var a := TAU * float(i) / 24.0
        pts.append(center + Vector2(cos(a)*radii.x, sin(a)*radii.y))
    draw_colored_polygon(pts, color)

func village_person(p: Vector2, color: Color, label: String) -> void:
    draw_ellipse(p+Vector2(0,12), Vector2(12,5), Color(0,0,0,0.28))
    draw_rect(Rect2(p+Vector2(-7,-3), Vector2(14,18)), color)
    draw_rect(Rect2(p+Vector2(-6,-17), Vector2(12,13)), Color("#e8b88b"))
    draw_rect(Rect2(p+Vector2(-7,-19), Vector2(14,5)), Color("#513b32"))
    draw_string(font, p+Vector2(-22,30), label, HORIZONTAL_ALIGNMENT_CENTER, 44, 10, Color("#fff3d4"))

func draw_village() -> void:
    for y in range(12):
        for x in range(16):
            var p := iso(x-2, y-1)
            var c := Color("#47794a") if (x+y)%3 else Color("#508451")
            if x >= 6 and x <= 9 or y >= 5 and y <= 7:
                c = Color("#9b895e")
            diamond(p, c)
    for p in [iso(1,2), iso(2,9), iso(11,2), iso(12,9), iso(4,1), iso(9,10)]:
        draw_rect(Rect2(p+Vector2(-5,-28), Vector2(10,30)), Color("#725039"))
        draw_circle(p+Vector2(0,-40), 19, Color("#214d39"))
        draw_circle(p+Vector2(-10,-34), 12, Color("#326846"))
        draw_circle(p+Vector2(10,-34), 12, Color("#3c7650"))
    house(iso(3,3), Color("#a85c42"))
    house(iso(11,3), Color("#557ca2"))
    house(iso(4,9), Color("#b28a4e"))
    draw_ellipse(iso(7,6)+Vector2(0,12), Vector2(31,13), Color("#665b48"))
    draw_ellipse(iso(7,6)+Vector2(0,7), Vector2(25,9), Color("#609eaa"))
    village_person(Vector2(390,235), Color("#e4c078"), "Mira")
    village_person(Vector2(610,300), Color("#8db8c8"), "Eldan")
    village_person(player, Color("#e7e4d6"), "Toi")
    draw_string(font, Vector2(350,98), "VALCLAIR  •  VILLAGE", HORIZONTAL_ALIGNMENT_CENTER, 260, 17, Color("#fff0c8"))

func house(p: Vector2, wall: Color) -> void:
    var b := p+Vector2(0,-8)
    draw_colored_polygon(PackedVector2Array([b+Vector2(-34,-20),b+Vector2(0,-36),b+Vector2(30,-20),b+Vector2(0,-3)]), wall.lightened(0.12))
    draw_colored_polygon(PackedVector2Array([b+Vector2(-34,-20),b+Vector2(0,-3),b+Vector2(0,30),b+Vector2(-34,10)]), wall.darkened(0.12))
    draw_colored_polygon(PackedVector2Array([b+Vector2(0,-3),b+Vector2(30,-20),b+Vector2(30,10),b+Vector2(0,30)]), wall.darkened(0.28))
    draw_colored_polygon(PackedVector2Array([b+Vector2(-39,-21),b+Vector2(-4,-54),b+Vector2(35,-21),b+Vector2(0,-5)]), Color("#704039"))

func reset_battle() -> void:
    units = [
        {"name":"Aren","team":0,"cell":Vector2i(2,6),"hp":32,"max_hp":32,"atk":10,"color":Color("#e4dfd1"),"alive":true},
        {"name":"Lyra","team":0,"cell":Vector2i(2,7),"hp":25,"max_hp":25,"atk":8,"color":Color("#8cc5d0"),"alive":true},
        {"name":"Borin","team":0,"cell":Vector2i(1,7),"hp":38,"max_hp":38,"atk":7,"color":Color("#d4ad70"),"alive":true},
        {"name":"Loup gris","team":1,"cell":Vector2i(8,3),"hp":22,"max_hp":22,"atk":7,"color":Color("#a5a9a0"),"alive":true},
        {"name":"Loup gris","team":1,"cell":Vector2i(9,4),"hp":22,"max_hp":22,"atk":7,"color":Color("#a5a9a0"),"alive":true},
        {"name":"Rôdeur","team":1,"cell":Vector2i(8,6),"hp":28,"max_hp":28,"atk":8,"color":Color("#a66b56"),"alive":true}
    ]
    selected = 0
    actions = 2

func cell_pos(c: Vector2i) -> Vector2:
    return Vector2(480 + (c.x-c.y)*27, 170 + (c.x+c.y)*14)

func draw_battle() -> void:
    draw_rect(Rect2(0,70,W,470), Color("#253c35"))
    for y in range(10):
        for x in range(12):
            diamond(cell_pos(Vector2i(x,y)), Color("#567b50") if (x+y)%2==0 else Color("#4d7049"))
    for i in range(units.size()):
        var u: Dictionary = units[i]
        if not u.alive:
            continue
        var p := cell_pos(u.cell)
        draw_ellipse(p+Vector2(0,9), Vector2(15,6), Color(0,0,0,0.35))
        if i == selected:
            draw_circle(p+Vector2(0,-8), 19, Color("#f3d66f"))
        draw_rect(Rect2(p+Vector2(-8,-21), Vector2(16,26)), u.color.darkened(0.12))
        draw_rect(Rect2(p+Vector2(-6,-33), Vector2(12,12)), Color("#e8b98d"))
        draw_rect(Rect2(p+Vector2(-17,15), Vector2(34,4)), Color("#392f2a"))
        draw_rect(Rect2(p+Vector2(-17,15), Vector2(34.0*float(u.hp)/float(u.max_hp),4)), Color("#79c66c") if u.team==0 else Color("#d66c61"))
        draw_string(font, p+Vector2(-34,31), u.name, HORIZONTAL_ALIGNMENT_CENTER, 68, 9, Color("#fff1d2"))
    draw_string(font, Vector2(335,95), "CLAIRIÈRE DES VEILLEURS", HORIZONTAL_ALIGNMENT_CENTER, 300, 16, Color("#fff0c8"))
    draw_string(font, Vector2(20,124), "Sélectionne un allié, puis une case ou un ennemi adjacent.", HORIZONTAL_ALIGNMENT_LEFT, 500, 12, Color("#e0e9d8"))

func button(r: Rect2, label: String, color: Color) -> void:
    draw_rect(r, color)
    draw_rect(r, Color("#e5d7b4"), false, 1.0)
    draw_string(font, r.position+Vector2(8,r.size.y*0.65), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x-16, 11, Color("#fff4d8"))

func unit_at(c: Vector2i) -> int:
    for i in range(units.size()):
        if units[i].alive and units[i].cell == c:
            return i
    return -1

func screen_cell(p: Vector2) -> Vector2i:
    var best := Vector2i(-1,-1)
    var dist := 99999.0
    for y in range(10):
        for x in range(12):
            var d := p.distance_to(cell_pos(Vector2i(x,y)))
            if d < dist:
                dist = d
                best = Vector2i(x,y)
    return best if dist < 34 else Vector2i(-1,-1)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch and event.pressed:
        handle_press(event.position)
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        handle_press(event.position)

func handle_press(p: Vector2) -> void:
    if p.x > 785 and p.y < 60:
        mode = "battle" if mode == "village" else "village"
        message = "La clairière est infestée de créatures !" if mode == "battle" else "Tu es de retour à Valclair."
        return
    if mode == "village":
        target = p
        moving = true
        if p.x > 750 and p.y > 450:
            message = "Mira : La forêt est devenue dangereuse. Prudence !"
        return
    if p.y > 490:
        if p.x > 770:
            reset_battle()
            message = "Combat réinitialisé."
        elif p.x > 640:
            enemy_turn()
        elif p.x > 500:
            attack()
        return
    var c := screen_cell(p)
    if c.x < 0:
        return
    var idx := unit_at(c)
    if idx >= 0:
        if units[idx].team == 0:
            selected = idx
            message = "%s sélectionné." % units[idx].name
        else:
            attack_target(idx)
    elif actions > 0:
        var u: Dictionary = units[selected]
        if abs(c.x-u.cell.x)+abs(c.y-u.cell.y) <= 3 and unit_at(c) < 0:
            units[selected].cell = c
            actions -= 1
            message = "Déplacement effectué."

func attack() -> void:
    var u: Dictionary = units[selected]
    for i in range(units.size()):
        if units[i].alive and units[i].team == 1 and abs(units[i].cell.x-u.cell.x)+abs(units[i].cell.y-u.cell.y) <= 1:
            attack_target(i)
            return
    message = "Aucun ennemi au contact. Approche-toi !"

func attack_target(i: int) -> void:
    if actions <= 0:
        return
    var u: Dictionary = units[selected]
    var e: Dictionary = units[i]
    if abs(e.cell.x-u.cell.x)+abs(e.cell.y-u.cell.y) > 1:
        message = "La cible est trop éloignée."
        return
    units[i].hp = max(0, e.hp-int(u.atk))
    if units[i].hp == 0:
        units[i].alive = false
    actions -= 1
    message = "%s inflige %d dégâts !" % [u.name,u.atk]
    if defeated(1):
        message = "VICTOIRE ! Les créatures sont repoussées."

func defeated(team: int) -> bool:
    for u in units:
        if u.alive and u.team == team:
            return false
    return true

func enemy_turn() -> void:
    for i in range(units.size()):
        if not units[i].alive or units[i].team != 1:
            continue
        var nearest := -1
        var best := 999
        for j in range(3):
            if units[j].alive:
                var d: int = abs(units[i].cell.x-units[j].cell.x)+abs(units[i].cell.y-units[j].cell.y)
                if d < best:
                    best = d
                    nearest = j
        if nearest >= 0 and best <= 1:
            units[nearest].hp = max(0, units[nearest].hp-int(units[i].atk))
            if units[nearest].hp == 0:
                units[nearest].alive = false
    if defeated(0):
        message = "Défaite... Recommence le combat."
    else:
        actions = 2
        selected = 0
        message = "À ton tour ! Deux actions disponibles."
