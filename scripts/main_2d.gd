extends Control

const GAME := preload("res://data/game_content.gd")

const C_PANEL := Color("#172327")
const C_PANEL_DARK := Color("#0e191d")
const C_PANEL_LIGHT := Color("#26383a")
const C_PAPER := Color("#d9cfb4")
const C_PAPER_DARK := Color("#bcb195")
const C_INK := Color("#202b2b")
const C_TEXT := Color("#eee5d2")
const C_MUTED := Color("#9da9a0")
const C_TEAL := Color("#78b5a5")
const C_AMBER := Color("#d6aa67")
const C_RED := Color("#c76d62")
const C_LINE := Color("#52615a")

const CUSTOMER_ITEM_ORDER := [
    "kestrel_m9", "watch_helios", "servo_hand", "fusion_cell", "medkit",
    "camera", "memory_shard", "corp_badge", "drone_core", "data_wafer"
]
const ATLAS_PATHS := [
    "atlas_00.b64", "atlas_01.b64",
    "atlas_02_00.b64", "atlas_02_01.b64", "atlas_02_02.b64",
    "atlas_02_03.b64", "atlas_02_04.b64", "atlas_02_05.b64",
    "atlas_02_06.b64", "atlas_02_07.b64",
    "atlas_03_00.b64", "atlas_03_01.b64", "atlas_03_02.b64",
    "atlas_03_03.b64", "atlas_03_04.b64", "atlas_03_05.b64",
    "atlas_03_06.b64", "atlas_03_07.b64", "atlas_03_08.b64",
    "atlas_03_09.b64"
]

var atlas: Texture2D
var clock_minutes := 0.0
var day_number := 1
var cash := 5000
var customer_index := 0
var current_customer: Dictionary = {}
var current_item: Dictionary = {}
var customer_queue: Array[Dictionary] = []
var next_customer := 0
var evidence: Dictionary = {}
var inventory: Array[Dictionary] = []
var counter_offer := 0
var pending_interest := 12
var pending_days := 7
var inspector_done := false
var day_closed := false
var hidden_count := 0

var root_background: TextureRect
var customer_portrait: TextureRect
var item_view: TextureRect
var speech_text: Label
var customer_name: Label
var customer_motive: Label
var appraisal_name: Label
var appraisal_range: Label
var appraisal_risks: Label
var time_text: Label
var day_text: Label
var cash_text: Label
var status_text: Label
var queue_text: Label
var inventory_status: Label
var tool_buttons: Dictionary = {}
var inventory_slots: Array[Button] = []
var day_button: Button

var modal_layer: Control
var modal_body: VBoxContainer
var modal_footer: HBoxContainer
var amount_spin: SpinBox
var interest_spin: SpinBox
var days_spin: SpinBox
var modal_kind := ""

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    if not _load_atlas():
        _show_boot_error("Не удалось загрузить пиксельный атлас. Проверь файлы res://art/*.b64")
        set_process(false)
        set_process_unhandled_input(false)
        return
    _build_main_screen()
    _refresh_all()
    _set_status("Ломбард открыт. Первый посетитель появится в 09:05.")

func _load_atlas() -> bool:
    var encoded := ""
    for filename in ATLAS_PATHS:
        var path: String = "res://art/" + str(filename)
        if not FileAccess.file_exists(path):
            push_error("Missing pixel-art atlas part: " + path)
            return false
        encoded += FileAccess.get_file_as_string(path)
    var raw := Marshalls.base64_to_raw(encoded)
    var image := Image.new()
    var error := image.load_webp_from_buffer(raw)
    if error != OK:
        push_error("Could not decode embedded WebP atlas: %s" % error)
        return false
    atlas = ImageTexture.create_from_image(image)
    return true

func _atlas_region(rect: Rect2) -> AtlasTexture:
    var texture := AtlasTexture.new()
    texture.atlas = atlas
    texture.region = rect
    return texture

func _background_texture() -> Texture2D:
    return _atlas_region(Rect2(0, 0, 640, 360))

func _customer_texture(index: int) -> Texture2D:
    var i := clampi(index, 0, 9)
    return _atlas_region(Rect2((i % 5) * 68, 364 + int(i / 5) * 98, 68, 98))

func _item_texture(item_id: String) -> Texture2D:
    var i := CUSTOMER_ITEM_ORDER.find(item_id)
    if i < 0:
        i = 0
    return _atlas_region(Rect2(346 + (i % 5) * 58, 364 + int(i / 5) * 56, 58, 56))

func _tool_texture(index: int) -> Texture2D:
    return _atlas_region(Rect2(index * 42, 562, 42, 42))

func _style(bg: Color = C_PANEL, border: Color = C_LINE, margin: int = 8) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = bg
    style.border_color = border
    style.set_border_width_all(2)
    style.set_corner_radius_all(2)
    style.content_margin_left = margin
    style.content_margin_right = margin
    style.content_margin_top = margin
    style.content_margin_bottom = margin
    return style

func _label(text_value: String, size: int = 13, color: Color = C_TEXT) -> Label:
    var label := Label.new()
    label.text = text_value
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    return label

func _panel(parent: Control, rect: Rect2, bg: Color = C_PANEL, border: Color = C_LINE) -> VBoxContainer:
    var panel := PanelContainer.new()
    panel.position = rect.position
    panel.size = rect.size
    panel.custom_minimum_size = rect.size
    panel.add_theme_stylebox_override("panel", _style(bg, border))
    parent.add_child(panel)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 6)
    panel.add_child(content)
    return content

func _button(parent: Control, title: String, action: Callable, width: float = 112, height: float = 30) -> Button:
    var button := Button.new()
    button.text = title
    button.custom_minimum_size = Vector2(width, height)
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", 11)
    button.add_theme_color_override("font_color", C_TEXT)
    button.add_theme_color_override("font_hover_color", Color.WHITE)
    button.add_theme_stylebox_override("normal", _style(C_PANEL_LIGHT, C_LINE, 5))
    button.add_theme_stylebox_override("hover", _style(Color("#304747"), C_TEAL, 5))
    button.add_theme_stylebox_override("pressed", _style(Color("#0c171a"), C_AMBER, 5))
    button.pressed.connect(action)
    parent.add_child(button)
    return button

func _section(parent: Control, title: String, bg: Color = C_PANEL, border: Color = C_LINE) -> VBoxContainer:
    var box := _panel(parent, Rect2(Vector2.ZERO, Vector2.ZERO), bg, border)
    box.add_child(_label(title, 11, C_TEAL))
    return box

func _build_main_screen() -> void:
    root_background = TextureRect.new()
    root_background.texture = _background_texture()
    root_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    root_background.stretch_mode = TextureRect.STRETCH_SCALE
    root_background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    root_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root_background)

    _build_top_status()
    _build_customer_card()
    _build_customer_and_item()
    _build_tool_strip()
    _build_appraisal_card()
    _build_inventory_tray()
    _build_status_message()

func _build_top_status() -> void:
    var strip := _panel(self, Rect2(14, 10, 1252, 48), C_PANEL_DARK, C_LINE)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 16)
    strip.add_child(row)

    var brand := _label("TRYHARD", 21, C_AMBER)
    brand.custom_minimum_size.x = 124
    row.add_child(brand)
    row.add_child(_label("ЛОМБАРД  /  НЕЗАВИСИМАЯ ОЦЕНКА", 10, C_MUTED))

    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(spacer)

    day_text = _label("ДЕНЬ 01", 12, C_TEXT)
    time_text = _label("09:00", 18, C_TEXT)
    cash_text = _label("5 000 ₡", 17, C_AMBER)
    row.add_child(day_text)
    row.add_child(_label("ВРЕМЯ", 9, C_MUTED))
    row.add_child(time_text)
    row.add_child(_label("КАССА", 9, C_MUTED))
    row.add_child(cash_text)
    _button(row, "КЛИЕНТ", Callable(self, "_open_customer"), 80, 28)
    _button(row, "ОСМОТР", Callable(self, "_open_inspection"), 80, 28)
    _button(row, "ДОГОВОР", Callable(self, "_open_contract"), 84, 28)
    _button(row, "ХРАНИЛИЩЕ", Callable(self, "_open_storage"), 96, 28)

func _build_customer_card() -> void:
    var box := _panel(self, Rect2(16, 492, 252, 122), C_PANEL_DARK, C_AMBER)
    box.add_child(_label("КЛИЕНТ У СТОЙКИ", 10, C_TEAL))
    customer_name = _label("Ожидаем посетителя", 17, C_TEXT)
    customer_motive = _label("Мотив: —", 11, C_MUTED)
    queue_text = _label("Очередь: 0", 10, C_MUTED)
    box.add_child(customer_name)
    box.add_child(customer_motive)
    box.add_child(queue_text)
    _button(box, "ОТКРЫТЬ ДОСЬЕ", Callable(self, "_open_customer"), 224, 26)

func _build_customer_and_item() -> void:
    customer_portrait = TextureRect.new()
    customer_portrait.position = Vector2(558, 112)
    customer_portrait.size = Vector2(164, 236)
    customer_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    customer_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    customer_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    customer_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(customer_portrait)

    var bubble := _panel(self, Rect2(430, 354, 420, 72), Color("#e3d8bd"), Color("#514d40"))
    speech_text = _label("«Добро пожаловать. Что хотите оставить в залог?»", 13, C_INK)
    bubble.add_child(speech_text)

    var item_frame := PanelContainer.new()
    item_frame.position = Vector2(560, 414)
    item_frame.size = Vector2(160, 105)
    item_frame.add_theme_stylebox_override("panel", _style(Color("#203936"), C_AMBER, 3))
    add_child(item_frame)
    var item_stage := Control.new()
    item_stage.position = Vector2(560, 414)
    item_stage.size = Vector2(160, 105)
    item_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(item_stage)
    item_view = TextureRect.new()
    item_view.position = Vector2(40, 10)
    item_view.size = Vector2(80, 84)
    item_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    item_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    item_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    item_view.mouse_filter = Control.MOUSE_FILTER_STOP
    item_view.gui_input.connect(_on_item_input)
    item_stage.add_child(item_view)

func _build_tool_strip() -> void:
    var box := _panel(self, Rect2(284, 554, 708, 64), C_PANEL_DARK, C_LINE)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 5)
    box.add_child(row)

    for i in range(GAME.TOOLS.size()):
        var tool: Dictionary = GAME.TOOLS[i]
        var button := Button.new()
        button.custom_minimum_size = Vector2(94, 46)
        button.icon = _tool_texture(i)
        button.expand_icon = true
        button.text = str(tool["name"]).to_upper()
        button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
        button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
        button.add_theme_font_size_override("font_size", 9)
        button.add_theme_color_override("font_color", C_TEXT)
        button.add_theme_stylebox_override("normal", _style(C_PANEL_LIGHT, C_LINE, 3))
        button.add_theme_stylebox_override("hover", _style(Color("#304747"), C_TEAL, 3))
        button.tooltip_text = str(tool["hint"])
        button.pressed.connect(_apply_tool.bind(str(tool["id"])))
        row.add_child(button)
        tool_buttons[str(tool["id"])] = button

func _build_appraisal_card() -> void:
    var box := _panel(self, Rect2(1010, 492, 254, 124), C_PANEL_DARK, C_AMBER)
    box.add_child(_label("ПРЕДМЕТ / ОЦЕНКА", 10, C_TEAL))
    appraisal_name = _label("Предмет не получен", 14)
    appraisal_range = _label("— – — ₡", 22, C_AMBER)
    appraisal_risks = _label("Ожидаем предмет от клиента.", 10, C_MUTED)
    box.add_child(appraisal_name)
    box.add_child(appraisal_range)
    box.add_child(appraisal_risks)
    _button(box, "ПРОТОКОЛ ОСМОТРА", Callable(self, "_open_inspection"), 230, 26)

func _build_inventory_tray() -> void:
    var box := _panel(self, Rect2(16, 624, 1248, 84), C_PANEL_DARK, C_LINE)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 8)
    box.add_child(row)

    var caption := VBoxContainer.new()
    caption.custom_minimum_size.x = 180
    row.add_child(caption)
    caption.add_child(_label("ПРИНЯТЫЕ ЗАЛОГИ", 10, C_TEAL))
    inventory_status = _label("0 предметов  ·  тайник 0/3", 10, C_MUTED)
    caption.add_child(inventory_status)
    _button(caption, "ХРАНИЛИЩЕ", Callable(self, "_open_storage"), 160, 25)

    for i in range(7):
        var slot := Button.new()
        slot.custom_minimum_size = Vector2(104, 60)
        slot.text = "ПУСТО"
        slot.focus_mode = Control.FOCUS_NONE
        slot.add_theme_font_size_override("font_size", 9)
        slot.add_theme_stylebox_override("normal", _style(Color("#1a292b"), C_LINE, 4))
        slot.add_theme_stylebox_override("hover", _style(Color("#304747"), C_TEAL, 4))
        slot.pressed.connect(_select_inventory.bind(i))
        row.add_child(slot)
        inventory_slots.append(slot)

    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(spacer)
    day_button = _button(row, "СЛЕДУЮЩИЙ ДЕНЬ", Callable(self, "_start_next_day"), 136, 34)
    day_button.visible = false

func _build_status_message() -> void:
    status_text = _label("Ломбард открыт.", 11, C_AMBER)
    status_text.position = Vector2(300, 526)
    status_text.size = Vector2(680, 22)
    status_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(status_text)

func _process(delta: float) -> void:
    if day_closed:
        return
    clock_minutes += delta * GAME.GAME_MINUTES_PER_REAL_SECOND
    while next_customer < GAME.CUSTOMERS.size():
        var arrival := int(GAME.CUSTOMERS[next_customer]["arrival_minute"])
        if arrival > int(clock_minutes):
            break
        _customer_arrives(GAME.CUSTOMERS[next_customer])
        next_customer += 1
    if not inspector_done and clock_minutes >= GAME.INSPECTOR_ARRIVAL_MINUTE:
        _run_inspection()
    if clock_minutes >= GAME.DAY_LENGTH_MINUTES:
        _close_day()
    _update_time()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
        _close_window()
        return
    if modal_layer != null:
        return
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_C:
                _open_customer()
            KEY_I:
                _open_inspection()
            KEY_N:
                _open_contract()
            KEY_H:
                _open_storage()
            KEY_Q:
                item_view.rotation_degrees -= 8.0
            KEY_E:
                item_view.rotation_degrees += 8.0
            KEY_F:
                item_view.flip_h = not item_view.flip_h

func _on_item_input(event: InputEvent) -> void:
    if current_item.is_empty():
        return
    if event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_WHEEL_UP:
            item_view.rotation_degrees -= 10.0
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            item_view.rotation_degrees += 10.0
        elif event.button_index == MOUSE_BUTTON_MIDDLE:
            item_view.flip_h = not item_view.flip_h
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        item_view.position += event.relative

func _open_window(title_text: String, kind: String) -> void:
    _close_window()
    modal_kind = kind
    modal_layer = Control.new()
    modal_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    modal_layer.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(modal_layer)

    var dim := ColorRect.new()
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dim.color = Color(0.015, 0.035, 0.04, 0.82)
    modal_layer.add_child(dim)

    var outer := PanelContainer.new()
    outer.position = Vector2(100, 54)
    outer.size = Vector2(1080, 612)
    outer.add_theme_stylebox_override("panel", _style(C_PANEL, C_AMBER, 12))
    modal_layer.add_child(outer)

    var main := VBoxContainer.new()
    main.add_theme_constant_override("separation", 8)
    outer.add_child(main)

    var header := HBoxContainer.new()
    main.add_child(header)
    header.add_child(_label(title_text, 19, C_AMBER))
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(spacer)
    _button(header, "ЗАКРЫТЬ  ×", Callable(self, "_close_window"), 108, 30)
    main.add_child(HSeparator.new())

    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    main.add_child(scroll)
    modal_body = VBoxContainer.new()
    modal_body.add_theme_constant_override("separation", 9)
    modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(modal_body)

    modal_footer = HBoxContainer.new()
    modal_footer.add_theme_constant_override("separation", 8)
    main.add_child(modal_footer)

func _close_window() -> void:
    if is_instance_valid(modal_layer):
        modal_layer.queue_free()
    modal_layer = null
    modal_body = null
    modal_footer = null
    modal_kind = ""

func _open_customer() -> void:
    if current_customer.is_empty():
        _open_window("ДОСЬЕ ПОСЕТИТЕЛЯ", "customer")
        modal_body.add_child(_label("Сейчас у стойки никого нет. Посетители приходят по расписанию.", 14, C_TEXT))
        return

    _open_window("ДОСЬЕ ПОСЕТИТЕЛЯ", "customer")
    var columns := HBoxContainer.new()
    columns.add_theme_constant_override("separation", 10)
    modal_body.add_child(columns)

    var portrait_box := _panel(columns, Rect2(0, 0, 220, 420), C_PANEL_DARK, C_LINE)
    portrait_box.add_child(_label("ПОСЕТИТЕЛЬ", 10, C_TEAL))
    var portrait := TextureRect.new()
    portrait.texture = _customer_texture(customer_index)
    portrait.custom_minimum_size = Vector2(180, 236)
    portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    portrait_box.add_child(portrait)
    portrait_box.add_child(_label(str(current_customer["name"]), 16, C_TEXT))
    portrait_box.add_child(_label(str(current_customer["job"]), 11, C_MUTED))
    portrait_box.add_child(_label("ЗНАНИЯ: " + str(current_customer["knowledge"]), 10, C_AMBER))

    var dialogue := _panel(columns, Rect2(0, 0, 490, 420), C_PAPER, Color("#786c55"))
    dialogue.add_child(_label("РАЗГОВОР", 10, Color("#536259")))
    dialogue.add_child(_label("«" + str(current_customer["dialogue"]) + "»", 16, C_INK))
    dialogue.add_child(_label("МОТИВ", 10, Color("#536259")))
    dialogue.add_child(_label(str(current_customer["motive"]), 13, C_INK))
    dialogue.add_child(_label("ХАРАКТЕР", 10, Color("#536259")))
    dialogue.add_child(_label(str(current_customer["traits"]), 12, C_INK))
    dialogue.add_child(_label("Запрашиваемая сумма: %s ₡" % _money(int(current_customer["ask"])), 14, Color("#72572f")))

    var collateral := _panel(columns, Rect2(0, 0, 280, 420), C_PANEL_DARK, C_LINE)
    collateral.add_child(_label("ПРЕДМЕТ", 10, C_TEAL))
    var item_picture := TextureRect.new()
    item_picture.texture = _item_texture(str(current_item["id"]))
    item_picture.custom_minimum_size = Vector2(210, 156)
    item_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    item_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    item_picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    collateral.add_child(item_picture)
    collateral.add_child(_label(str(current_item["name"]), 14, C_TEXT))
    collateral.add_child(_label(str(current_item["category"]), 10, C_MUTED))
    collateral.add_child(_label("Предварительный статус: не проверен", 10, C_AMBER))

    _button(modal_footer, "ПЕРЕЙТИ К ОСМОТРУ", Callable(self, "_open_inspection"), 172, 34)
    _button(modal_footer, "К ДОГОВОРУ", Callable(self, "_open_contract"), 130, 34)
    _button(modal_footer, "ЗАКРЫТЬ", Callable(self, "_close_window"), 100, 34)

func _open_inspection() -> void:
    if current_item.is_empty():
        _open_window("ОСМОТР ПРЕДМЕТА", "inspection")
        modal_body.add_child(_label("Сначала дождись посетителя и получи предмет.", 14))
        return

    _open_window("ОКНО ОСМОТРА / ПРОТОКОЛ ДОКАЗАТЕЛЬСТВ", "inspection")
    var columns := HBoxContainer.new()
    columns.add_theme_constant_override("separation", 10)
    modal_body.add_child(columns)

    var viewer := _panel(columns, Rect2(0, 0, 250, 420), C_PANEL_DARK, C_LINE)
    viewer.add_child(_label("ОБЪЕКТ", 10, C_TEAL))
    var picture := TextureRect.new()
    picture.texture = _item_texture(str(current_item["id"]))
    picture.custom_minimum_size = Vector2(215, 190)
    picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    viewer.add_child(picture)
    viewer.add_child(_label(str(current_item["name"]), 15))
    viewer.add_child(_label(str(current_item["description"]), 11, C_MUTED))
    viewer.add_child(_label("ПЕРЕМЕЩЕНИЕ: ЛКМ · ПОВОРОТ: КОЛЕСО · F: ПЕРЕВОРОТ", 9, C_AMBER))

    var findings := _panel(columns, Rect2(0, 0, 500, 420), C_PANEL, C_LINE)
    findings.add_child(_label("РЕЗУЛЬТАТЫ ПРОВЕРОК", 10, C_TEAL))
    if evidence.is_empty():
        findings.add_child(_label("Доказательств пока нет. Выбери прибор ниже, чтобы начать проверку.", 13, C_MUTED))
    for tool in GAME.TOOLS:
        var id := str(tool["id"])
        if evidence.has(id):
            var record: Dictionary = evidence[id]
            var card := _panel(findings, Rect2(0, 0, 470, 72), C_PAPER, Color("#7d735f"))
            card.add_child(_label(str(tool["name"]).to_upper(), 10, Color("#596a5d")))
            card.add_child(_label(str(record["text"]), 12, C_INK))
            var risk := str(record.get("risk", ""))
            if not risk.is_empty():
                card.add_child(_label("РИСК: " + risk, 10, Color("#8d4e42")))

    var summary := _panel(columns, Rect2(0, 0, 260, 420), C_PAPER, Color("#8a7858"))
    var value := _value_range()
    summary.add_child(_label("ОЦЕНКА ПЕРЕПРОДАЖИ", 10, Color("#58665d")))
    summary.add_child(_label("%s – %s ₡" % [_money(value.x), _money(value.y)], 22, Color("#765a2f")))
    summary.add_child(_label("ТЕСТОВ: %d / %d" % [evidence.size(), GAME.TOOLS.size()], 13, C_INK))
    summary.add_child(_label("Риски и наблюдения", 10, Color("#58665d")))
    var risk_list := _risk_list()
    summary.add_child(_label(" · ".join(risk_list) if not risk_list.is_empty() else "Пока не обнаружены.", 11, C_INK))
    summary.add_child(_label("Оценка не является автоматической суммой займа.", 10, Color("#7a653f")))

    for tool in GAME.TOOLS:
        var id := str(tool["id"])
        var disabled := evidence.has(id)
        var button := _button(modal_footer, str(tool["name"]).to_upper(), _apply_tool.bind(id), 126, 34)
        button.disabled = disabled
    _button(modal_footer, "К ДОГОВОРУ", Callable(self, "_open_contract"), 130, 34)

func _open_contract() -> void:
    if current_customer.is_empty() or current_item.is_empty():
        _open_window("ДОГОВОР ЗАЙМА", "contract")
        modal_body.add_child(_label("Нет активного клиента или предмета для оформления.", 14))
        return

    _open_window("ПЕРЕГОВОРЫ / ОФОРМЛЕНИЕ ЗАЙМА", "contract")
    var columns := HBoxContainer.new()
    columns.add_theme_constant_override("separation", 10)
    modal_body.add_child(columns)

    var customer := _panel(columns, Rect2(0, 0, 280, 410), C_PANEL_DARK, C_LINE)
    customer.add_child(_label("ПОСЕТИТЕЛЬ", 10, C_TEAL))
    var portrait := TextureRect.new()
    portrait.texture = _customer_texture(customer_index)
    portrait.custom_minimum_size = Vector2(220, 170)
    portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    customer.add_child(portrait)
    customer.add_child(_label(str(current_customer["name"]) + " / " + str(current_customer["job"]), 14))
    customer.add_child(_label("«" + str(current_customer["dialogue"]) + "»", 11, C_MUTED))
    customer.add_child(_label("Запрос: %s ₡" % _money(int(current_customer["ask"])), 13, C_AMBER))

    var collateral := _panel(columns, Rect2(0, 0, 330, 410), C_PANEL, C_LINE)
    collateral.add_child(_label("ЗАЛОГ / СОСТОЯНИЕ", 10, C_TEAL))
    var image := TextureRect.new()
    image.texture = _item_texture(str(current_item["id"]))
    image.custom_minimum_size = Vector2(250, 130)
    image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    collateral.add_child(image)
    collateral.add_child(_label(str(current_item["name"]), 14))
    var estimate := _value_range()
    collateral.add_child(_label("Оценка перепродажи: %s – %s ₡" % [_money(estimate.x), _money(estimate.y)], 14, C_AMBER))
    collateral.add_child(_label("Проведено тестов: %d / %d" % [evidence.size(), GAME.TOOLS.size()], 10, C_MUTED))
    var risks := _risk_list()
    collateral.add_child(_label("Риски: " + ("; ".join(risks) if not risks.is_empty() else "не выявлены"), 10, C_RED))

    var terms := _panel(columns, Rect2(0, 0, 300, 410), C_PAPER, Color("#8a7858"))
    terms.add_child(_label("МОЁ ПРЕДЛОЖЕНИЕ", 10, Color("#58665d")))
    terms.add_child(_label("СУММА ЗАЙМА", 10, Color("#58665d")))
    amount_spin = SpinBox.new()
    amount_spin.min_value = 50
    amount_spin.max_value = max(50, cash)
    amount_spin.step = 25
    amount_spin.value = minf(float(current_customer["ask"]) * 0.6, float(cash))
    amount_spin.suffix = " ₡"
    terms.add_child(amount_spin)
    terms.add_child(_label("ПРОЦЕНТ ЗА СРОК", 10, Color("#58665d")))
    interest_spin = SpinBox.new()
    interest_spin.min_value = 1
    interest_spin.max_value = 50
    interest_spin.value = pending_interest
    interest_spin.suffix = " %"
    terms.add_child(interest_spin)
    terms.add_child(_label("СРОК ЗАЙМА", 10, Color("#58665d")))
    days_spin = SpinBox.new()
    days_spin.min_value = 1
    days_spin.max_value = 30
    days_spin.value = pending_days
    days_spin.suffix = " дней"
    terms.add_child(days_spin)
    terms.add_child(_label("К погашению: %s ₡" % _money(int(amount_spin.value * (1.0 + interest_spin.value / 100.0))), 12, C_INK))

    _button(modal_footer, "ПРЕДЛОЖИТЬ", Callable(self, "_make_offer"), 130, 34)
    _button(modal_footer, "ОТКАЗАТЬ", Callable(self, "_decline_customer"), 112, 34)
    _button(modal_footer, "ОСМОТР", Callable(self, "_open_inspection"), 100, 34)

func _open_storage() -> void:
    _open_window("ХРАНИЛИЩЕ / ДОГОВОРЫ И ЗАЛОГИ", "storage")
    modal_body.add_child(_label("Тайник вмещает до %d предметов и защищает спрятанные вещи от плановой проверки." % GAME.STASH_CAPACITY, 12, C_MUTED))
    if inventory.is_empty():
        modal_body.add_child(_label("Хранилище пусто. Новые залоги появятся после заключения договора.", 14))
    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 10)
    grid.add_theme_constant_override("v_separation", 10)
    modal_body.add_child(grid)
    for i in range(inventory.size()):
        var record: Dictionary = inventory[i]
        var status := str(record.get("status", "active"))
        var card_border := C_AMBER if status == "forfeited" else C_LINE
        var card := _panel(grid, Rect2(0, 0, 500, 238), C_PANEL_DARK, card_border)
        var img := TextureRect.new()
        img.texture = _item_texture(str(record["item_id"]))
        img.custom_minimum_size = Vector2(150, 88)
        img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
        card.add_child(img)
        card.add_child(_label(str(record["name"]), 14))
        card.add_child(_label("Заёмщик: %s · выдано %s ₡" % [
            str(record.get("customer_name", "Неизвестный клиент")),
            _money(int(record["loan_amount"]))
        ], 10, C_MUTED))
        card.add_child(_label("Ставка %d%% · срок %d дней · продлений %d" % [
            int(record["interest"]), int(record["duration_days"]),
            int(record.get("extension_count", 0))
        ], 10, C_MUTED))
        card.add_child(_label(_loan_status_label(record), 11, C_AMBER if status != "active" else C_TEAL))

        var index := i
        if status == "active" or status == "overdue":
            var due_amount := _loan_amount_due(record)
            card.add_child(_label("Полный выкуп: %s ₡" % _money(due_amount), 14, C_AMBER))
            if status == "active":
                card.add_child(_label("До срока возврата: %d дн. (день %d)" % [
                    maxi(0, int(record.get("due_day", day_number)) - day_number),
                    int(record.get("due_day", day_number))
                ], 10, C_MUTED))
            else:
                card.add_child(_label("Льготный день. Пеня включена в сумму выкупа.", 10, C_RED))
            _button(card, "ВЫКУПИТЬ · %s ₡" % _money(due_amount), func(): _redeem_collateral(index), 210, 30)
            _button(card, "ПРОДЛИТЬ · %s ₡" % _money(_extension_fee(record)), func(): _extend_loan(index), 210, 30)
        elif status == "forfeited":
            card.add_child(_label("Залог перешёл в собственность ломбарда. Установи цену продажи.", 10, C_AMBER))
            var sale_price_spin := SpinBox.new()
            sale_price_spin.min_value = 50
            sale_price_spin.max_value = 999999
            sale_price_spin.step = 25
            sale_price_spin.suffix = " ₡"
            sale_price_spin.value = int(record.get("sale_price", 50))
            card.add_child(sale_price_spin)
            _button(card, "ПРОДАТЬ ЗА УКАЗАННУЮ СУММУ", func(): _sell_collateral(index, int(sale_price_spin.value)), 250, 30)

        var is_hidden := bool(record.get("stashed", false))
        _button(card, "ДОСТАТЬ ИЗ ТАЙНИКА" if is_hidden else "СПРЯТАТЬ В ТАЙНИК",
            func(): _set_stashed(index, not is_hidden), 190, 27)

    _button(modal_footer, "ЗАКРЫТЬ", Callable(self, "_close_window"), 100, 34)

func _loan_interest_amount(record: Dictionary) -> int:
    return maxi(0, int(round(float(record.get("loan_amount", 0)) * float(record.get("interest", 0)) / 100.0)))

func _loan_amount_due(record: Dictionary) -> int:
    var principal_and_interest := int(record.get("loan_total", int(record.get("loan_amount", 0)) + _loan_interest_amount(record)))
    return principal_and_interest + int(record.get("late_fee", 0))

func _extension_fee(record: Dictionary) -> int:
    return _loan_interest_amount(record) + int(record.get("late_fee", 0))

func _loan_status_label(record: Dictionary) -> String:
    var status := str(record.get("status", "active"))
    if status == "active":
        return "ДОГОВОР АКТИВЕН · ДО ДНЯ %d" % int(record.get("due_day", day_number))
    if status == "overdue":
        return "ПРОСРОЧЕНО · ОДИН ЛЬГОТНЫЙ ДЕНЬ"
    if status == "forfeited":
        return "НЕ ВЫКУПЛЕНО · СОБСТВЕННОСТЬ ЛОМБАРДА"
    return "СТАТУС НЕ ОПРЕДЕЛЁН"

func _risk_list() -> PackedStringArray:
    var result := PackedStringArray()
    for id in evidence:
        var risk := str(evidence[id].get("risk", ""))
        if not risk.is_empty():
            result.append(risk)
    return result

func _value_range() -> Vector2i:
    if current_item.is_empty():
        return Vector2i.ZERO
    var factor := 1.0
    for id in evidence:
        factor *= float(evidence[id].get("factor", 1.0))
    var uncertainty := maxf(0.12, 0.58 - evidence.size() * 0.065)
    var low := maxi(50, int(round(float(current_item["market_low"]) * factor * (1.0 - uncertainty))))
    var high := maxi(low + 50, int(round(float(current_item["market_high"]) * factor * (1.0 + uncertainty))))
    return Vector2i(low, high)

func _apply_tool(tool_id: String) -> void:
    if current_item.is_empty() or evidence.has(tool_id):
        return
    var checks: Dictionary = current_item.get("checks", {})
    var result: Dictionary = checks.get(tool_id, {"text":"Особенностей не обнаружено.", "factor":1.0, "risk":""})
    evidence[tool_id] = result.duplicate(true)
    _refresh_all()
    _set_status("%s: результат добавлен в протокол." % _tool_name(tool_id))
    _open_inspection()

func _make_offer() -> void:
    if current_customer.is_empty() or amount_spin == null:
        return
    pending_interest = int(interest_spin.value) if interest_spin != null else pending_interest
    pending_days = int(days_spin.value) if days_spin != null else pending_days
    var amount := int(amount_spin.value)
    var minimum := int(current_customer["minimum_offer"])
    if amount > cash:
        _set_status("В кассе недостаточно денег.")
        return
    if amount >= minimum:
        _complete_deal(amount)
    elif amount >= int(float(minimum) * float(current_customer["flexibility"])):
        counter_offer = minimum
        _show_counter_offer(amount)
    else:
        _decline_customer()

func _show_counter_offer(your_offer: int) -> void:
    _open_window("ВСТРЕЧНОЕ ПРЕДЛОЖЕНИЕ", "counter")
    modal_body.add_child(_label("%s не принимает сумму %s ₡ и просит %s ₡." % [
        str(current_customer["name"]), _money(your_offer), _money(counter_offer)
    ], 16, C_TEXT))
    modal_body.add_child(_label("Согласиться с запросом или отказаться от сделки?", 12, C_MUTED))
    _button(modal_footer, "ПРИНЯТЬ %s ₡" % _money(counter_offer), Callable(self, "_accept_counter"), 165, 34)
    _button(modal_footer, "ВЕРНУТЬСЯ К СУММЕ", Callable(self, "_open_contract"), 176, 34)
    _button(modal_footer, "ОТКАЗАТЬСЯ", Callable(self, "_decline_customer"), 125, 34)

func _accept_counter() -> void:
    if counter_offer > cash:
        _set_status("Недостаточно денег для встречного предложения.")
        return
    _complete_deal(counter_offer)

func _complete_deal(amount: int) -> void:
    if current_item.is_empty():
        return
    var flagged := false
    for id in evidence:
        var risk := str(evidence[id].get("risk", "")).to_lower()
        if risk.contains("запрещ") or risk.contains("украден") or risk.contains("корпоративн") or risk.contains("военн") or risk.contains("регулируемый"):
            flagged = true
    var estimate := _value_range()
    var interest_amount := int(round(float(amount) * float(pending_interest) / 100.0))
    inventory.append({
        "item_id": str(current_item["id"]),
        "name": str(current_item["name"]),
        "customer_name": str(current_customer.get("name", "Неизвестный клиент")),
        "contraband": bool(current_item["contraband"]),
        "flagged": flagged,
        "stashed": false,
        "loan_amount": amount,
        "interest": pending_interest,
        "duration_days": pending_days,
        "day": day_number,
        "due_day": day_number + pending_days,
        "loan_total": amount + interest_amount,
        "late_fee": 0,
        "status": "active",
        "owner": "borrower",
        "extension_count": 0,
        "estimated_low": estimate.x,
        "estimated_high": estimate.y,
        "sale_price": maxi(50, int(round(float(estimate.x + estimate.y) * 0.425)))
    })
    cash -= amount
    _finish_customer("Залог принят: %s. Выдано %s ₡." % [str(current_item["name"]), _money(amount)])
    _close_window()
    _refresh_all()

func _redeem_collateral(index: int) -> void:
    if index < 0 or index >= inventory.size():
        return
    var record: Dictionary = inventory[index]
    var status := str(record.get("status", "active"))
    if status != "active" and status != "overdue":
        return
    var total := _loan_amount_due(record)
    var borrower := str(record.get("customer_name", "Клиент"))
    var item_name := str(record.get("name", "предмет"))
    cash += total
    inventory.remove_at(index)
    _refresh_all()
    _open_storage()
    _set_status("%s вернулся и погасил %s ₡. «%s» возвращён владельцу." % [
        borrower, _money(total), item_name
    ])

func _extend_loan(index: int) -> void:
    if index < 0 or index >= inventory.size():
        return
    var record: Dictionary = inventory[index]
    var status := str(record.get("status", "active"))
    if status != "active" and status != "overdue":
        return
    var fee := _extension_fee(record)
    cash += fee
    record["due_day"] = day_number + int(record.get("duration_days", pending_days))
    record["status"] = "active"
    record["late_fee"] = 0
    record["extension_count"] = int(record.get("extension_count", 0)) + 1
    _refresh_all()
    _open_storage()
    _set_status("%s продлил договор на %d дней и выплатил %s ₡ процентов и пени." % [
        str(record.get("customer_name", "Клиент")),
        int(record.get("duration_days", pending_days)),
        _money(fee)
    ])

func _sell_collateral(index: int, sale_price: int) -> void:
    if index < 0 or index >= inventory.size():
        return
    var record: Dictionary = inventory[index]
    if str(record.get("status", "")) != "forfeited":
        return
    var item_name := str(record.get("name", "Предмет"))
    var final_price := maxi(50, sale_price)
    cash += final_price
    inventory.remove_at(index)
    _refresh_all()
    _open_storage()
    _set_status("%s продан за %s ₡. Деньги зачислены в кассу." % [
        item_name, _money(final_price)
    ])

func _decline_customer() -> void:
    var name := str(current_customer.get("name", "Клиент"))
    _finish_customer("%s ушёл без сделки." % name)
    _close_window()

func _set_stashed(index: int, make_hidden: bool) -> void:
    if index < 0 or index >= inventory.size():
        return
    if make_hidden and _stash_count() >= GAME.STASH_CAPACITY:
        _set_status("Тайник заполнен: максимум %d предметов." % GAME.STASH_CAPACITY)
        return
    inventory[index]["stashed"] = make_hidden
    _refresh_all()
    _open_storage()
    _set_status("Предмет спрятан." if make_hidden else "Предмет возвращён на витрину.")

func _select_inventory(index: int) -> void:
    if index >= 0 and index < inventory.size():
        _open_storage()

func _customer_arrives(customer: Dictionary) -> void:
    if current_customer.is_empty():
        _activate_customer(customer)
    else:
        customer_queue.append(customer.duplicate(true))
        _update_customer_status()
        _set_status("%s ожидает у стойки." % str(customer["name"]))

func _activate_customer(customer: Dictionary) -> void:
    current_customer = customer.duplicate(true)
    customer_index = GAME.CUSTOMERS.find(current_customer)
    if customer_index < 0:
        for i in range(GAME.CUSTOMERS.size()):
            if str(GAME.CUSTOMERS[i]["id"]) == str(customer["id"]):
                customer_index = i
                break
    current_item = GAME.ITEMS[str(current_customer["item_id"])].duplicate(true)
    evidence.clear()
    counter_offer = 0
    item_view.texture = _item_texture(str(current_item["id"]))
    customer_portrait.texture = _customer_texture(customer_index)
    speech_text.text = "«%s»" % str(current_customer["dialogue"])
    _refresh_all()
    _set_status("%s подошёл к стойке." % str(current_customer["name"]))

func _finish_customer(message: String) -> void:
    current_customer.clear()
    current_item.clear()
    evidence.clear()
    counter_offer = 0
    item_view.texture = null
    customer_portrait.texture = null
    speech_text.text = "«Следующий клиент, пожалуйста.»"
    if not customer_queue.is_empty():
        _activate_customer(customer_queue.pop_front())
    else:
        _refresh_all()
    _set_status(message)

func _run_inspection() -> void:
    inspector_done = true
    var confiscated := PackedStringArray()
    for i in range(inventory.size() - 1, -1, -1):
        var record: Dictionary = inventory[i]
        if bool(record["contraband"]) and not bool(record["stashed"]):
            confiscated.append(str(record["name"]))
            inventory.remove_at(i)
    var fine := confiscated.size() * 150
    cash = maxi(0, cash - fine)
    if confiscated.is_empty():
        _set_status("%s: нарушений не обнаружено." % str(GAME.INSPECTOR["name"]))
    else:
        _set_status("%s изъял: %s. Штраф: %s ₡." % [
            str(GAME.INSPECTOR["name"]), ", ".join(confiscated), _money(fine)
        ])
    _refresh_all()

func _process_loan_maturities() -> String:
    var overdue_names := PackedStringArray()
    var forfeited_names := PackedStringArray()
    for i in range(inventory.size()):
        var record: Dictionary = inventory[i]
        var status := str(record.get("status", "active"))
        var due_day := int(record.get("due_day", day_number))
        if status == "active" and day_number >= due_day:
            record["status"] = "overdue"
            record["late_fee"] = int(round(float(record.get("loan_amount", 0)) * 0.05))
            overdue_names.append(str(record.get("name", "Предмет")))
        elif status == "overdue" and day_number > due_day:
            record["status"] = "forfeited"
            record["owner"] = "pawn_shop"
            record["forfeiture_day"] = day_number
            var low := int(record.get("estimated_low", 50))
            var high := int(record.get("estimated_high", low + 100))
            record["sale_price"] = maxi(50, int(round(float(low + high) * 0.425)))
            forfeited_names.append(str(record.get("name", "Предмет")))

    var messages := PackedStringArray()
    if not overdue_names.is_empty():
        messages.append("Просрочка: %s. Начислена пеня 5%%; на выкуп или продление остался один день." % ", ".join(overdue_names))
    if not forfeited_names.is_empty():
        messages.append("Право собственности перешло ломбарду: %s. Предметы выставлены на продажу." % ", ".join(forfeited_names))
    return " ".join(messages)

func _close_day() -> void:
    if day_closed:
        return
    day_closed = true
    var loan_report := _process_loan_maturities()
    _refresh_all()
    customer_queue.clear()
    if not current_customer.is_empty():
        _finish_customer("Ломбард закрылся. Клиенту предложено вернуться завтра.")
    var closing_message := "День %d завершён. Касса: %s ₡." % [day_number, _money(cash)]
    if not loan_report.is_empty():
        closing_message += " " + loan_report
    _set_status(closing_message)
    if is_instance_valid(day_button):
        day_button.visible = true

func _start_next_day() -> void:
    day_number += 1
    clock_minutes = 0
    next_customer = 0
    inspector_done = false
    day_closed = false
    customer_queue.clear()
    if is_instance_valid(day_button):
        day_button.visible = false
    _refresh_all()
    _set_status("Новый день. Первый посетитель появится в 09:05.")

func _update_time() -> void:
    if not is_instance_valid(day_text):
        return
    var total := 9 * 60 + int(clock_minutes)
    day_text.text = "ДЕНЬ %02d" % day_number
    time_text.text = "%02d:%02d" % [int(total / 60), total % 60]
    cash_text.text = "%s ₡" % _money(cash)

func _update_customer_status() -> void:
    if current_customer.is_empty():
        customer_name.text = "Ожидаем посетителя"
        customer_motive.text = "Мотив: —"
        speech_text.text = "«Следующий клиент, пожалуйста.»"
        customer_portrait.texture = null
    else:
        customer_name.text = str(current_customer["name"])
        customer_motive.text = "Мотив: " + str(current_customer["motive"])
        speech_text.text = "«%s»" % str(current_customer["dialogue"])
        customer_portrait.texture = _customer_texture(customer_index)
    queue_text.text = "Очередь: %d" % customer_queue.size()

func _update_item_status() -> void:
    if current_item.is_empty():
        appraisal_name.text = "Предмет не получен"
        appraisal_range.text = "— – — ₡"
        appraisal_risks.text = "Ожидаем предмет от клиента."
        item_view.texture = null
        return
    appraisal_name.text = str(current_item["name"])
    var value := _value_range()
    appraisal_range.text = "%s – %s ₡" % [_money(value.x), _money(value.y)]
    var risks := _risk_list()
    appraisal_risks.text = "Тестов: %d/7 · %s" % [
        evidence.size(), "Риски: " + "; ".join(risks) if not risks.is_empty() else "Риски не выявлены"
    ]
    item_view.texture = _item_texture(str(current_item["id"]))

func _update_inventory() -> void:
    var active_loans := 0
    var resale_items := 0
    for record in inventory:
        if str(record.get("status", "active")) == "forfeited":
            resale_items += 1
        else:
            active_loans += 1
    inventory_status.text = "%d вещей · %d договоров · %d к продаже · тайник %d/%d" % [
        inventory.size(), active_loans, resale_items, _stash_count(), GAME.STASH_CAPACITY
    ]
    for i in range(inventory_slots.size()):
        var slot := inventory_slots[i]
        if i < inventory.size():
            var record: Dictionary = inventory[i]
            var status := str(record.get("status", "active"))
            var marker := "К ПРОДАЖЕ" if status == "forfeited" else ("ПРОСРОЧЕНО" if status == "overdue" else ("ТАЙНИК" if bool(record.get("stashed", false)) else "ЗАЛОГ"))
            slot.text = str(record["name"]) + "\n" + marker
            slot.disabled = false
        else:
            slot.text = "ПУСТО"
            slot.disabled = true

func _update_tool_buttons() -> void:
    for tool in GAME.TOOLS:
        var id := str(tool["id"])
        if tool_buttons.has(id):
            tool_buttons[id].disabled = current_item.is_empty() or evidence.has(id)

func _refresh_all() -> void:
    _update_time()
    _update_customer_status()
    _update_item_status()
    _update_inventory()
    _update_tool_buttons()

func _stash_count() -> int:
    var count := 0
    for record in inventory:
        if bool(record["stashed"]):
            count += 1
    return count

func _tool_name(id: String) -> String:
    for tool in GAME.TOOLS:
        if str(tool["id"]) == id:
            return str(tool["name"])
    return id

func _money(amount: int) -> String:
    var raw := str(amount)
    var result := ""
    for i in range(raw.length()):
        if i > 0 and (raw.length() - i) % 3 == 0:
            result += " "
        result += raw[i]
    return result

func _set_status(message: String) -> void:
    if is_instance_valid(status_text):
        status_text.text = message

func _show_boot_error(message: String) -> void:
    var panel := _panel(self, Rect2(240, 240, 800, 200), C_PANEL_DARK, C_RED)
    panel.add_child(_label("TRYHARD — НЕ УДАЛОСЬ ЗАГРУЗИТЬ ГРАФИКУ", 19, C_RED))
    panel.add_child(_label(message, 13, C_TEXT))
