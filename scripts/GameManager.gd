extends Node
signal wanted_level_changed(level: int)
signal cash_changed(amount: int)
signal time_changed(hour: float)
var cash := 2500
var wanted_level := 0
var world_hour := 10.0
var owned_weapons: Array[String] = ["Pistol"]
var mission_flags: Dictionary = {}
var current_district := "Downtown"

func _process(delta: float) -> void:
    world_hour = fposmod(world_hour + delta / 60.0, 24.0)
    time_changed.emit(world_hour)

func add_cash(amount: int) -> void:
    cash = maxi(0, cash + amount)
    cash_changed.emit(cash)

func set_wanted_level(level: int) -> void:
    var next := clampi(level, 0, 5)
    if next != wanted_level:
        wanted_level = next
        wanted_level_changed.emit(next)

func add_wanted_heat(stars: int = 1) -> void:
    set_wanted_level(maxi(wanted_level, stars))

func clear_wanted() -> void:
    set_wanted_level(0)

func advance_time(hours: float) -> void:
    world_hour = fposmod(world_hour + hours, 24.0)
    time_changed.emit(world_hour)

func purchase_weapon(item: String, price: int) -> bool:
    if item in owned_weapons or price < 0 or cash < price: return false
    add_cash(-price)
    owned_weapons.append(item)
    return true

func get_save_payload() -> Dictionary:
    return {"cash":cash,"wanted_level":wanted_level,"world_hour":world_hour,
        "owned_weapons":owned_weapons,"mission_flags":mission_flags,"current_district":current_district}

func apply_save_payload(d: Dictionary) -> void:
    cash = maxi(0,int(d.get("cash",cash)))
    wanted_level = clampi(int(d.get("wanted_level",0)),0,5)
    world_hour = fposmod(float(d.get("world_hour",world_hour)),24.0)
    owned_weapons.assign(d.get("owned_weapons",["Pistol"]))
    mission_flags = d.get("mission_flags",{})
    current_district = str(d.get("current_district","Downtown"))
    cash_changed.emit(cash); wanted_level_changed.emit(wanted_level); time_changed.emit(world_hour)
