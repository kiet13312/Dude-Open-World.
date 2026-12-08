extends CanvasLayer

func _ready() -> void:
    _ensure_action("game_jump", KEY_SPACE)
    _ensure_action("game_interact", KEY_E)
    _bind_key("ui_up", KEY_W)
    _bind_key("ui_down", KEY_S)
    _bind_key("ui_left", KEY_A)
    _bind_key("ui_right", KEY_D)
    _build_controls()

func _ensure_action(action: String, keycode: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = keycode
    if not InputMap.action_has_event(action, event):
        InputMap.action_add_event(action, event)

func _bind_key(action: String, keycode: Key) -> void:
    var event := InputEventKey.new()
    event.physical_keycode = keycode
    if InputMap.has_action(action) and not InputMap.action_has_event(action, event):
        InputMap.action_add_event(action, event)

func _make_button(label: String, pos: Vector2, action: String, size := Vector2(76, 76)) -> void:
    var b := Button.new()
    b.text = label
    b.position = pos
    b.custom_minimum_size = size
    b.size = size
    b.add_theme_font_size_override("font_size", 25)
    b.modulate = Color(1, 1, 1, 0.78)
    add_child(b)
    b.button_down.connect(func(): Input.action_press(action))
    b.button_up.connect(func(): Input.action_release(action))
    b.mouse_exited.connect(func():
        if Input.is_action_pressed(action):
            Input.action_release(action)
    )

func _build_controls() -> void:
    var viewport_size := get_viewport().get_visible_rect().size
    # Four direction buttons on the lower-left.
    var left := Vector2(24, viewport_size.y - 174)
    _make_button("▲", left + Vector2(76, 0), "ui_up")
    _make_button("◀", left + Vector2(0, 76), "ui_left")
    _make_button("▼", left + Vector2(76, 76), "ui_down")
    _make_button("▶", left + Vector2(152, 76), "ui_right")
    # Jump and vehicle interaction on the lower-right.
    _make_button("NHẢY", viewport_size - Vector2(190, 112), "game_jump", Vector2(82, 82))
    _make_button("LÊN/XUỐNG XE", viewport_size - Vector2(330, 96), "game_interact", Vector2(128, 66))
