import bpy

front = bpy.data.collections["M1128_Steering_Wheels"]
rear = bpy.data.collections["M1128_Wheels"]

parts = list(front.objects) + list(rear.objects)

wheels = [
    obj for obj in parts
    if obj.name.startswith("vehicle#wheel_")
]

assert len(wheels) == 8
assert all(obj.parent is None for obj in parts)
assert "M1128Wheels" not in bpy.data.objects

def pivot(name, parent=None, position=(0, 0, 0)):
    node = bpy.data.objects.new(name, None)

    bpy.context.scene.collection.objects.link(node)

    node.empty_display_size = 0.22
    node.parent = parent
    node.location = position

    return node

root = pivot("M1128Wheels")

hardware = pivot("Hardware", root)

for obj in parts:
    world = obj.matrix_world.copy()

    parent = hardware

    if obj in wheels:
        key = obj.name.split("wheel_")[1][:4]

        if obj.name in front.objects:
            steer = pivot(
                "Steer_" + key,
                root,
                world.translation
            )

            parent = pivot(
                "Roll_" + key,
                steer
            )

        else:
            parent = pivot(
                "Roll_" + key,
                root,
                world.translation
            )

    bpy.context.view_layer.update()

    obj.parent = parent
    obj.matrix_world = world
    
bpy.context.view_layer.update()

bpy.ops.object.select_all(action='DESELECT')

for obj in [root, *root.children_recursive]:
    obj.select_set(True)

bpy.context.view_layer.objects.active = root

print("M1128 wheel rig created successfully.")