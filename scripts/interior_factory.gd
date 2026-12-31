extends Node3D
class_name InteriorFactory
signal action_requested(action: String, actor: Node)
enum Kind { SAFEHOUSE, CONVENIENCE, GUN_SHOP, MOD_GARAGE }
var kind := Kind.SAFEHOUSE
var door_open := false
var door_amount := 0.0
var actions: Dictionary = {}

func build(interior_kind: Kind) -> void:
    kind=interior_kind
    _prop("Floor",Vector3(0,-.15,0),Vector3(14,.3,12),Color(.16,.17,.19))
    _prop("BackWall",Vector3(0,1.8,-6),Vector3(14,3.6,.25),Color(.28,.3,.32))
    _prop("LeftWall",Vector3(-7,1.8,0),Vector3(.25,3.6,12),Color(.25,.27,.29))
    _prop("RightWall",Vector3(7,1.8,0),Vector3(.25,3.6,12),Color(.25,.27,.29))
    _prop("SlidingDoor",Vector3(-3.2,1.8,5.9),Vector3(6.2,3.6,.16),Color(.08,.18,.2))
    match kind:
        Kind.SAFEHOUSE:
            _prop("Bed",Vector3(-3,0,-2),Vector3(2.4,.7,1.6),Color(.3,.38,.52))
            _prop("Wardrobe",Vector3(3,1.2,-2),Vector3(1.2,2.4,.8),Color(.25,.12,.06))
            _register("Bed","sleep_six_hours"); _register("Wardrobe","change_outfit")
        Kind.CONVENIENCE:
            for i in 4: _prop("Shelf_%d"%i,Vector3(-3+i*2,.9,0),Vector3(.8,1.8,3.5),Color(.42,.28,.12))
            _prop("Register",Vector3(3,1,-3),Vector3(.8,.5,.5),Color(.08,.08,.09))
            _register("Register","rob_register")
        Kind.GUN_SHOP:
            _prop("WeaponWall",Vector3(0,1.5,-4.2),Vector3(7,2.8,.2),Color(.14,.16,.18))
            _register("WeaponWall","purchase_weapon")
        Kind.MOD_GARAGE:
            _prop("ServiceLift",Vector3(0,.15,0),Vector3(4.5,.3,7),Color(.12,.13,.15))
            _prop("SprayBooth",Vector3(0,2.5,-4),Vector3(7,5,.2),Color(.12,.35,.42))
            _register("ServiceLift","repair_respray_clear_wanted")

func _process(delta: float) -> void:
    door_amount=move_toward(door_amount,1.0 if door_open else 0.0,delta*1.8)
    var door=get_node_or_null("SlidingDoor") as Node3D
    if door: door.position.x=lerpf(-3.2,-7.0,door_amount)

func set_door_open(value: bool) -> void: door_open=value
func interact(label: String,actor: Node) -> void:
    if actions.has(label): action_requested.emit(str(actions[label]),actor)
func _register(label: String,action: String) -> void: actions[label]=action

func _prop(label: String,p: Vector3,s: Vector3,c: Color) -> MeshInstance3D:
    var mesh:=BoxMesh.new(); mesh.size=s
    var n:=MeshInstance3D.new(); n.name=label; n.mesh=mesh; n.position=p
    var m:=StandardMaterial3D.new(); m.albedo_color=c; m.roughness=.72; n.material_override=m
    add_child(n); return n
