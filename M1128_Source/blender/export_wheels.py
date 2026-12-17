import bpy
from pathlib import Path

root = bpy.data.objects["M1128Wheels"]

nodes = [root, *root.children_recursive]

assert len(nodes) == 31

bpy.ops.object.select_all(action="DESELECT")

for obj in nodes:
    if obj.name.startswith(("Steer_", "Roll_")):
        obj.rotation_euler = (0, 0, 0)

    obj.select_set(True)

bpy.context.view_layer.objects.active = root
bpy.context.view_layer.update()

assert set(bpy.context.selected_objects) == set(nodes)

base = Path(bpy.data.filepath).parents[2]

out = base / "M1128_Gun_System/assets/models/M1128Wheels.glb"

bpy.ops.export_scene.gltf(
    filepath=str(out),
    export_format="GLB",
    use_selection=True,
    export_yup=True,
    export_animations=False
)

print(out)