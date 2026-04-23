
extends Node2D

var player
var speed = 320.0
var jump_force = -620.0
var gravity = 1500.0
var score = 0
var level = 1
var diff = 1.0
var playing = false

var tex_red
var tex_green
var tex_fouru
var tex_apple
var tex_pop

var snd_jump
var snd_collect
var snd_win

var puzzles = ["2+2 = ?","5*3 = ?","ما عاصمة العراق؟","10-7 = ?","3*4+2 = ?","كم يوم في الاسبوع؟","7*8 = ?","ما لون التفاحة الخضراء؟","12/3 = ?"]
var answers = ["4","15","بغداد","3","14","7","56","اخضر","4"]

var ui_start
var lbl_score
var lbl_level
var puzzle_panel

func _ready():
    tex_red = load("res://assets/abu_red.png")
    tex_green = load("res://assets/abu_green.png")
    tex_fouru = load("res://assets/fouru.png")
    tex_apple = load("res://assets/apple_can.png")
    tex_pop = load("res://assets/popcorn.png")
    snd_jump = load("res://sounds/jump.wav")
    snd_collect = load("res://sounds/collect.wav")
    snd_win = load("res://sounds/win.wav")
    
    # player
    player = CharacterBody2D.new()
    player.position = Vector2(120,400)
    var sprite = Sprite2D.new()
    sprite.texture = tex_red
    sprite.scale = Vector2(0.22,0.22)
    sprite.name = "Sprite"
    player.add_child(sprite)
    var col = CollisionShape2D.new()
    var shape = RectangleShape2D.new()
    shape.size = Vector2(38,62)
    col.shape = shape
    player.add_child(col)
    add_child(player)
    
    var ground = StaticBody2D.new()
    ground.position = Vector2(0,560)
    var gcol = CollisionShape2D.new()
    var gshape = RectangleShape2D.new()
    gshape.size = Vector2(5000,40)
    gcol.shape = gshape
    ground.add_child(gcol)
    add_child(ground)
    
    var cam = Camera2D.new()
    cam.current = true
    player.add_child(cam)
    
    var asp1 = AudioStreamPlayer.new()
    asp1.stream = snd_jump
    asp1.name = "Jump"
    add_child(asp1)
    var asp2 = AudioStreamPlayer.new()
    asp2.stream = snd_collect
    asp2.name = "Collect"
    add_child(asp2)
    var asp3 = AudioStreamPlayer.new()
    asp3.stream = snd_win
    asp3.name = "Win"
    add_child(asp3)
    
    build_ui()
    load_game()

func build_ui():
    var canvas = CanvasLayer.new()
    add_child(canvas)
    
    var panel = PanelContainer.new()
    panel.position = Vector2(10,10)
    var vbox = VBoxContainer.new()
    panel.add_child(vbox)
    lbl_score = Label.new()
    lbl_score.text = "النقاط: 0"
    vbox.add_child(lbl_score)
    lbl_level = Label.new()
    lbl_level.text = "المرحلة: 1"
    vbox.add_child(lbl_level)
    canvas.add_child(panel)
    
    ui_start = ColorRect.new()
    ui_start.color = Color(0.05,0.3,0.7)
    ui_start.size = Vector2(1280,720)
    canvas.add_child(ui_start)
    
    var title = Label.new()
    title.text = "مغامرات ابو جنة"
    title.horizontal_alignment = 1
    title.add_theme_font_size_override("font_size",64)
    title.position = Vector2(240,120)
    title.size = Vector2(800,80)
    ui_start.add_child(title)
    
    var credit = Label.new()
    credit.text = "صنع بواسطة احمد غسان"
    credit.horizontal_alignment = 1
    credit.position = Vector2(440,200)
    credit.size = Vector2(400,30)
    ui_start.add_child(credit)
    
    var btn_start = Button.new()
    btn_start.text = "ابدأ اللعبة"
    btn_start.position = Vector2(540,280)
    btn_start.size = Vector2(200,70)
    btn_start.pressed.connect(_on_start)
    ui_start.add_child(btn_start)
    
    var hbox = HBoxContainer.new()
    hbox.position = Vector2(380,380)
    hbox.name = "DiffBox"
    hbox.visible = false
    ui_start.add_child(hbox)
    
    var b1 = Button.new()
    b1.text = "سهل"
    b1.custom_minimum_size = Vector2(140,60)
    b1.pressed.connect(_start_easy)
    hbox.add_child(b1)
    var b2 = Button.new()
    b2.text = "متوسط"
    b2.custom_minimum_size = Vector2(140,60)
    b2.pressed.connect(_start_medium)
    hbox.add_child(b2)
    var b3 = Button.new()
    b3.text = "صعب"
    b3.custom_minimum_size = Vector2(140,60)
    b3.pressed.connect(_start_hard)
    hbox.add_child(b3)
    
    puzzle_panel = Panel.new()
    puzzle_panel.size = Vector2(680,300)
    puzzle_panel.position = Vector2(300,150)
    puzzle_panel.visible = false
    canvas.add_child(puzzle_panel)
    
    var q = Label.new()
    q.name = "Q"
    q.position = Vector2(20,20)
    q.size = Vector2(640,100)
    q.autowrap_mode = 3
    q.add_theme_font_size_override("font_size",26)
    puzzle_panel.add_child(q)
    
    var ans = LineEdit.new()
    ans.name = "A"
    ans.position = Vector2(20,140)
    ans.size = Vector2(440,60)
    puzzle_panel.add_child(ans)
    
    var sub = Button.new()
    sub.text = "حل"
    sub.position = Vector2(480,140)
    sub.size = Vector2(160,60)
    sub.pressed.connect(_check_puzzle)
    puzzle_panel.add_child(sub)

func _on_start():
    get_node("CanvasLayer/ColorRect/HBoxContainer").visible = true

func _start_easy():
    start_game(0.8)
func _start_medium():
    start_game(1.0)
func _start_hard():
    start_game(1.3)

func start_game(d):
    diff = d
    playing = true
    ui_start.visible = false
    spawn_level()

func spawn_level():
    for c in get_children():
        if c.is_in_group("item"):
            c.queue_free()
    var items = [tex_pop, tex_apple, tex_fouru]
    var pts = [1,3,5]
    for i in range(12 + level):
        var s = Sprite2D.new()
        var idx = randi() % 3
        s.texture = items[idx]
        s.scale = Vector2(0.12,0.12)
        s.position = Vector2(400 + i*180, 380 - randi()%150)
        s.set_meta("p", pts[idx])
        s.add_to_group("item")
        add_child(s)
    if level < 10:
        puzzle_panel.visible = true
        puzzle_panel.get_node("Q").text = "المرحلة %d - حل اللغز:
%s" % [level, puzzles[level-1]]
        get_tree().paused = true

func _check_puzzle():
    var ans = puzzle_panel.get_node("A").text.strip_edges().to_lower()
    if ans == answers[level-1].to_lower():
        puzzle_panel.visible = false
        get_tree().paused = false
        puzzle_panel.get_node("A").text = ""
    else:
        puzzle_panel.get_node("Q").text = "خطأ! حاول:
" + puzzles[level-1]

func _physics_process(delta):
    if not playing:
        return
    if not player.is_on_floor():
        player.velocity.y += gravity * delta
    var dir = Input.get_axis("ui_left","ui_right")
    player.velocity.x = dir * speed * diff
    if dir != 0:
        var spr = player.get_node("Sprite")
        if int(Time.get_ticks_msec()/150) % 2 == 0:
            spr.texture = tex_green
        else:
            spr.texture = tex_red
        spr.flip_h = dir < 0
    if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_accept"):
        if player.is_on_floor():
            player.velocity.y = jump_force
            get_node("Jump").play()
    player.move_and_slide()
    
    for it in get_tree().get_nodes_in_group("item"):
        if player.global_position.distance_to(it.global_position) < 45:
            score += it.get_meta("p")
            get_node("Collect").play()
            it.queue_free()
            save_game()
    lbl_score.text = "النقاط: %d" % score
    lbl_level.text = "المرحلة: %d / 10" % level
    if get_tree().get_nodes_in_group("item").size() == 0 and not puzzle_panel.visible:
        level += 1
        if level == 10:
            spawn_boss()
        elif level > 10:
            win_game()
        else:
            save_game()
            spawn_level()

func spawn_boss():
    var boss = ColorRect.new()
    boss.color = Color(0.8,0.1,0.1)
    boss.size = Vector2(120,120)
    boss.position = Vector2(2000,330)
    boss.add_to_group("item")
    boss.set_meta("p",50)
    add_child(boss)
    var cage = ColorRect.new()
    cage.color = Color(0.5,0.5,0.5,0.5)
    cage.size = Vector2(80,100)
    cage.position = Vector2(2200,350)
    add_child(cage)
    var lab = Label.new()
    lab.text = "رائد الحلاق"
    lab.position = Vector2(2200,310)
    add_child(lab)

func win_game():
    get_node("Win").play()
    playing = false
    ui_start.visible = true
    level = 1
    score = 0
    save_game()

func save_game():
    var f = FileAccess.open("user://save.dat", FileAccess.WRITE)
    f.store_var({"s":score,"l":level})

func load_game():
    if FileAccess.file_exists("user://save.dat"):
        var f = FileAccess.open("user://save.dat", FileAccess.READ)
        var d = f.get_var()
        score = d.get("s",0)
        level = d.get("l",1)
