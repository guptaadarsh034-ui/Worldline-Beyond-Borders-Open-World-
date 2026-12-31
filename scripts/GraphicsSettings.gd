extends CanvasLayer

var panel: PanelContainer
var fps_label: Label
var fps_visible := true
var shadows_enabled := true

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    fps_label = Label.new()
    fps_label.position = Vector2(14, 12)
    root.add_child(fps_label)
    var open := Button.new()
    open.text = "GRAPHICS"
    open.position = Vector2(14, 42)
    open.pressed.connect(_toggle)
    root.add_child(open)
    panel = PanelContainer.new()
    panel.position = Vector2(14, 88)
    panel.visible = false
    root.add_child(panel)
    var list := VBoxContainer.new()
    panel.add_child(list)
    var heading := Label.new()
    heading.text = "Graphics settings"
    list.add_child(heading)
    for entry in ["Low", "Medium", "High"]:
        var b := Button.new()
        b.text = entry + " resolution"
        b.pressed.connect(_quality.bind(entry))
        list.add_child(b)
    var shadow := CheckButton.new()
    shadow.text = "Dynamic shadows"
    shadow.button_pressed = true
    shadow.toggled.connect(_shadows)
    list.add_child(shadow)
    var fps := CheckButton.new()
    fps.text = "FPS counter"
    fps.button_pressed = true
    fps.toggled.connect(func(v: bool): fps_visible = v)
    list.add_child(fps)

func _process(_delta: float) -> void:
    if fps_label:
        fps_label.visible = fps_visible
        fps_label.text = "%d FPS" % Engine.get_frames_per_second()

func _toggle() -> void:
    panel.visible = not panel.visible

func _quality(level: String) -> void:
    get_viewport().scaling_3d_scale = {"Low":0.7,"Medium":0.85,"High":1.0}[level]

func _shadows(value: bool) -> void:
    shadows_enabled = value
    _set_lights(get_tree().root, value)

func _set_lights(node: Node, value: bool) -> void:
    if node is Light3D:
        (node as Light3D).shadow_enabled = value
    for child in node.get_children():
        _set_lights(child, value)
