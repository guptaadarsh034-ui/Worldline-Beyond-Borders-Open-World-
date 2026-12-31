"""Generate low-poly, rigged-ready GLB assets using Blender primitives only."""
import bpy, math, os
from mathutils import Vector
ROOT=os.path.abspath(os.path.join(os.path.dirname(__file__),".."))
OUT=os.path.join(ROOT,"assets","models")
os.makedirs(OUT,exist_ok=True)

def clear():
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)

def mat(n,c,metal=0.0,rough=.6,emission=0.0):
    m=bpy.data.materials.new(n); m.diffuse_color=(*c,1); m.use_nodes=True
    p=m.node_tree.nodes.get("Principled BSDF"); p.inputs["Base Color"].default_value=(*c,1)
    p.inputs["Metallic"].default_value=metal; p.inputs["Roughness"].default_value=rough
    if emission: (p.inputs.get("Emission Color") or p.inputs.get("Emission")).default_value=(*c,1); p.inputs["Emission Strength"].default_value=emission
    return m

def box(n,loc,size,ma,bevel=.03):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc); o=bpy.context.object; o.name=n; o.dimensions=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(ma)
    if bevel:
        b=o.modifiers.new("Soft manufactured edges","BEVEL"); b.width=bevel; b.segments=2
        o.modifiers.new("Weighted normals","WEIGHTED_NORMAL")
    return o

def cyl(n,loc,r,depth,ma,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=16,radius=r,depth=depth,location=loc,rotation=rot)
    o=bpy.context.object; o.name=n; o.data.materials.append(ma); return o

def export(n):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,n+".glb"),export_format="GLB",use_selection=True,export_apply=True,export_yup=True)

def character(name,color):
    clear(); skin=mat("Skin",(0.48,.29,.19)); cloth=mat("Uniform",color); dark=mat("Boots",(.025,.035,.05))
    box("Torso",(0,0,1.35),(.62,.34,.78),cloth,.08)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=.23,location=(0,0,2.02))
    bpy.context.object.name="Head"; bpy.context.object.data.materials.append(skin)
    bones=[]
    for side in (-1,1):
        for nm,z,h,w,ma in [("UpperArm",1.42,.55,.22,cloth),("Forearm",1.05,.42,.18,cloth),("Thigh",.72,.55,.24,cloth),("Shin",.3,.4,.2,dark)]:
            bones.append(box(nm+"_"+str(side),(side*.4,0,z),(w,.24,h),ma,.04))
        box("Hand",(side*.4,0,.79),(.16,.16,.18),skin)
        box("Boot",(side*.17,-.1,.08),(.23,.38,.16),dark)
    clear_select=False
    bpy.ops.object.armature_add(enter_editmode=True,location=(0,0,0)); rig=bpy.context.object; rig.name=name+"_Rig"
    eb=rig.data.edit_bones; root=eb[0]; root.name="Root"; root.head=(0,0,0); root.tail=(0,0,.4)
    spine=eb.new("Spine"); spine.head=(0,0,.4); spine.tail=(0,0,1.7); spine.parent=root
    head=eb.new("Head"); head.head=(0,0,1.7); head.tail=(0,0,2.15); head.parent=spine
    for s,tag in [(-1,"L"),(1,"R")]:
        for nm,a,b,parent in [("UpperArm",(0,0,1.5),(s*.5,0,1.1),"Spine"),("Forearm",(s*.5,0,1.1),(s*.5,0,.8),"UpperArm_"+tag),("Thigh",(s*.17,0,.95),(s*.17,0,.45),"Root"),("Shin",(s*.17,0,.45),(s*.17,0,.08),"Thigh_"+tag)]:
            bone=eb.new(nm+"_"+tag); bone.head=a; bone.tail=b; bone.parent=eb.get(parent)
    bpy.ops.object.mode_set(mode="OBJECT")
    for o in list(bpy.context.scene.objects):
        if o!=rig: o.parent=rig
    if name=="Police":
        box("DutyVest",(0,-.2,1.35),(.5,.1,.5),mat("Vest",(.04,.07,.12)))
    export(name.lower())

def vehicle(name,color,police=False,suv=False):
    clear(); paint=mat("Paint",color,.82,.23); glass=mat("Glass",(.02,.07,.1),.25,.12); rubber=mat("Rubber",(.01,.012,.015),0,.95); chrome=mat("Chrome",(.5,.55,.6),.9,.2)
    L=4.8 if suv else 4.4; W=2.0
    box("Chassis",(0,0,.7),(L,W,.48),paint,.16); box("Cabin",(-.25,0,1.3),(2.3,W*.86,.9),glass,.16)
    box("Hood_Breakable",(1.4,0,1.02),(1.4,W,.16),paint)
    box("Front_Bumper_Breakable",(2.25,0,.48),(.18,W+.1,.22),chrome)
    box("Rear_Bumper_Breakable",(-2.25,0,.48),(.18,W+.1,.22),chrome)
    for x in (-1.45,1.45):
        for y in (-.98,.98):
            cyl("Wheel",(x,y,.52),.39,.2,rubber,(math.pi/2,0,0)); cyl("WheelHub",(x,y*1.02,.52),.18,.22,chrome,(math.pi/2,0,0))
    for x in (-.8,.55):
        for y in (-.48,.48): box("Seat",(x,y,1.02),(.46,.4,.5),rubber)
    cyl("SteeringWheel",(.6,-.48,1.32),.22,.04,chrome,(math.pi/2,0,0))
    if police:
        box("Lightbar",(-.2,0,1.82),(.9,.25,.12),chrome)
        box("RedSiren",(-.2,-.26,1.87),(.36,.16,.12),mat("Red", (1,.01,.02),emission=3))
        box("BlueSiren",(-.2,.26,1.87),(.36,.16,.12),mat("Blue",(.01,.1,1),emission=3))
    export(name.lower())

def weapon(name,length,color,launcher=False):
    clear(); metal=mat("WeaponMetal",color,.85,.28); grip=mat("Grip",(.02,.025,.03))
    box("Receiver",(0,0,0),(length*.65,.15,.17),metal); box("Barrel",(length*.43,0,.01),(length*.42,.065,.065),metal)
    box("Grip",(-length*.12,0,-.16),(.14,.13,.3),grip)
    if launcher: cyl("LauncherTube",(length*.15,0,0),.13,length*.8,metal,(0,math.pi/2,0))
    else: box("Magazine",(0,0,-.16),(.18,.12,.28),grip)
    export(name.lower())

def prop(name,kind):
    clear(); wood=mat("Wood",(.28,.12,.05)); fabric=mat("Fabric",(.15,.21,.28)); steel=mat("Steel",(.18,.2,.22),.7)
    if kind=="bed":
        box("BedFrame",(0,0,.25),(2.2,1.6,.35),wood); box("Mattress",(.1,0,.52),(2,1.5,.25),fabric); box("Headboard",(-1,0,.8),(.12,1.6,.7),wood)
    elif kind=="couch":
        box("CouchSeat",(0,0,.4),(2,.8,.4),fabric); box("CouchBack",(-.85,0,.8),(.3,.8,.8),fabric)
        for y in (-.4,.4): box("CouchArm",(0,y,.65),(1.5,.16,.45),fabric)
    elif kind=="counter":
        box("CounterBody",(0,0,.55),(2,.75,1.1),wood); box("CounterTop",(0,0,1.12),(2.1,.82,.1),steel)
    elif kind=="arcade":
        box("ArcadeCabinet",(0,0,.9),(.72,.65,1.8),steel); box("Screen",(.37,0,1.25),(.035,.45,.42),mat("ScreenGlow",(.02,.8,.9),emission=2))
    else:
        box("RackBack",(0,0,1),(1.5,.12,2),steel)
        for z in (.45,1,1.55): box("RackShelf",(0,-.15,z),(1.6,.45,.08),wood)
    export(name)

def main():
    for n,c in [("Player",(.08,.2,.65)),("Pedestrian",(.18,.48,.25)),("Police",(.025,.07,.18))]: character(n,c)
    for n,c,p,s in [("Sports_Coupe",(.65,.02,.035),False,False),("Muscle_Car",(.06,.08,.12),False,False),("Police_Cruiser",(.85,.86,.88),True,False),("Heavy_SUV",(.12,.16,.19),False,True)]: vehicle(n,c,p,s)
    for n,l,c,h in [("Pistol",.55,(.16,.19,.22),False),("SMG",.9,(.11,.14,.18),False),("Assault_Rifle",1.25,(.12,.16,.12),False),("RPG",1.5,(.2,.24,.16),True)]: weapon(n,l,c,h)
    for n,k in [("prop_bed","bed"),("prop_couch","couch"),("prop_counter","counter"),("prop_arcade","arcade"),("prop_weapon_rack","rack")]: prop(n,k)
    print("Generated",len(os.listdir(OUT)),"procedural GLB assets in",OUT)
if __name__=="__main__": main()
