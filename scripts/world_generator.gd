extends Node3D
class_name WorldGenerator
const DISTRICTS = [
    {"name":"Downtown Financial Core","pos":Vector3(0,0,0),"kind":0},
    {"name":"Vice Ocean Beachfront","pos":Vector3(245,0,0),"kind":1},
    {"name":"Industrial Docks","pos":Vector3(-245,0,0),"kind":2},
    {"name":"Suburban Hills","pos":Vector3(0,0,245),"kind":3},
    {"name":"City Airport","pos":Vector3(0,0,-255),"kind":4}
]
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.seed = 240519
    generate_city()

func generate_city() -> void:
    _box("Island",Vector3(0,-3,0),Vector3(820,5,820),Color(.12,.25,.16))
    for d in DISTRICTS: _district(d)
    _road(Vector3(-350,.05,0),Vector3(350,.05,0),15)
    _road(Vector3(0,.05,-350),Vector3(0,.05,350),15)
    _road(Vector3(-245,.05,0),Vector3(0,.05,245),11)
    _road(Vector3(0,.05,245),Vector3(245,.05,0),11)

func _district(d: Dictionary) -> void:
    var c: Vector3 = d.pos
    for i in 24:
        var a := TAU*float(i)/24.0
        var r := rng.randf_range(25,95)
        var p := c+Vector3(cos(a)*r,0,sin(a)*r)
        match int(d.kind):
            0:
                var h := rng.randf_range(22,85)
                _box("Tower",p+Vector3(0,h/2,0),Vector3(rng.randf_range(10,18),h,rng.randf_range(10,18)),Color(.12,.2,.28))
            1:
                _box("Boardwalk",p+Vector3(0,.4,0),Vector3(8,.8,5),Color(.45,.31,.16))
                _palm(p)
            2:
                _box("CargoContainer",p+Vector3(0,2,0),Vector3(12,4,4),Color(.55,rng.randf_range(.16,.36),.08))
            3:
                var h := rng.randf_range(5,14)
                _box("HillVilla",p+Vector3(0,h/2,0),Vector3(12,h,10),Color(.65,.55,.4))
            4:
                _box("Hangar",p+Vector3(0,4,0),Vector3(24,8,18),Color(.35,.39,.42))
    if int(d.kind)==4: _box("Runway",c+Vector3(0,.1,0),Vector3(28,.2,180),Color(.07,.075,.08))
    if int(d.kind)==1: _box("Ocean",c+Vector3(0,-.25,92),Vector3(230,.2,65),Color(.02,.25,.42))

func _palm(p: Vector3) -> void:
    _box("PalmTrunk",p+Vector3(0,3,0),Vector3(.55,6,.55),Color(.3,.16,.07))
    for i in 6:
        var a := TAU*float(i)/6
        var leaf := _box("PalmFrond",p+Vector3(cos(a)*2,6.1,sin(a)*2),Vector3(4.2,.16,.55),Color(.08,.32,.12))
        leaf.rotation.y = -a

func _road(a: Vector3,b: Vector3,w: float) -> void:
    var n := _box("Road",(a+b)*.5,Vector3(w,.16,a.distance_to(b)),Color(.045,.05,.06))
    n.rotation.y = atan2(b.x-a.x,b.z-a.z)

func _box(label: String,p: Vector3,s: Vector3,c: Color) -> MeshInstance3D:
    var mesh := BoxMesh.new(); mesh.size=s
    var n := MeshInstance3D.new(); n.name=label; n.mesh=mesh; n.position=p
    var m := StandardMaterial3D.new(); m.albedo_color=c; m.roughness=.82; n.material_override=m
    add_child(n)
    var body := StaticBody3D.new(); var col := CollisionShape3D.new(); var shape := BoxShape3D.new()
    shape.size=s; col.shape=shape; body.add_child(col); n.add_child(body)
    return n
