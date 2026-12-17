extends Node

const KIND_STRYKER: int = 19
const META_M1128: StringName = &"m1128_gun_system_variant"
const LABEL_MIN_SIZE: float = 14.0
const LABEL_MAX_SIZE: float = 26.0
const LABEL_WORLD_HEIGHT: float = 0.5

const STORAGE_CASE_PATH: String = "assets/models/StorageCase.glb"

const STORAGE_CASE_POSITION := Vector3(0, 0.8, 0)

const STORAGE_CASE_SCALE := Vector3.ONE

const STORAGE_CASE_ROTATION := Vector3(0, 90, 0)

# Wheel Rig
const WHEEL_MODEL_PATH := "assets/models/M1128Wheels.glb"

const WHEEL_MOUNT_OFFSET := Vector3(0, 0.0103, -0.11)

const WHEEL_RADIUS := 0.5995

const WHEEL_MODEL_ROTATION := Vector3(0, 180, 0)

var _api = null

var _wheel_test_rig: Node3D

func _mod_init(api) -> void:
    _api = api

    _api.log_info("M1128 mod initialized!")

    _api.notify("M1128 mod loaded successfuly!")

    # Subscribe to vehical event
    _api.on("vehicle_spawned", _on_vehicle_spawned)

    _api.register_quick_button(
        "mark_m1128",
        "Mark M1128",
        "",
        _mark_m1128
    )

    _api.register_quick_button(
        "spawn_m1128",
        "Spawn M1128",
        "",
        _spawn_m1128
    )

    _api.register_quick_button(
        "inspect_model",
        "Inspect Model",
        "",
        _inspect_m1128_model
    )

    _api.register_quick_button(
        "watch_motion",
        "Watch Motion",
        "",
        _watch_m1128_motion
    )

    _api.register_quick_button(
        "test_wheels",
        "Test Wheels",
        "",
        _test_wheels
    )

func _mod_unload() -> void:
    _remove_wheel_rig()
    _api.log_info("M1128 mod unloaded")

func _on_vehicle_spawned(vehicle) -> void:

    if vehicle.get("kind") != KIND_STRYKER:
        return

    _api.log_info("========== STRYKER DETECTED ==========")

    #_inspect_vehicle(vehicle)
    #_inspect_script(vehicle)

    #_inspect_vehicle_data(vehicle)
    #_inspect_kind_data(vehicle)

    _api.log_info("=====================================")

func _inspect_vehicle(vehicle) -> void:
    var properties = [
        "kind",
        "variant",
        "team",
        "force",
        "hp",
        "mobility",
        "kit",
        "bay",
        "crew",
        "_model_k",
        "_pose_model"
    ]

    for property_name in properties:
        var value = vehicle.get(property_name)

        _api.log_info("%s = %s (%s)" % [
            property_name,
            str(value),
            type_string(typeof(value))
        ])

func _inspect_script(obj: Object) -> void:
    var script = obj.get_script()

    if script == null:
        _api.log_info("No attached script.")
        return
    
    _api.log_info("Script: " + script.resource_path)

    var methods = script.get_script_method_list()

    _api.log_info("Method count: " + str(methods.size()))

    for method in methods:
        _api.log_info("Method: " + str(method["name"]))
    
    var constants = script.get_script_constant_map()

    _api.log_info("Constant count: " + str(constants.size()))

    for key in constants:
        var value = constants[key]

        _api.log_info("Constants: %s (%s)" % [
            key,
            type_string(typeof(value))
        ])

func _mod_ready(api) -> void:
    if not api.is_in_match():
        return

    for vehicle in api.get_vehicles():
        if not is_instance_valid(vehicle):
            continue

        if _is_m1128(vehicle):
            _attach_m1128_label(vehicle)
           # _attach_storage_case(vehicle)
    
    _print_vehicle_roster()
    
    '''
    _inspect_game()
    
    for vehicle in api.get_vehicles():
        if not is_instance_valid(vehicle):
            continue
        
        if vehicle.get("kind") == KIND_STRYKER:
            _api.log_info("Found existing Stryker.")

           # _inspect_vehicle_data(vehicle)
           # _inspect_kind_data(vehicle)
            _inspect_vehicle_methods(vehicle)
            break
    '''


func _inspect_vehicle_data(vehicle: Object) -> void:
    var script = vehicle.get_script()
    var constants = script.get_script_constant_map()

    var interesting_constants = [
        "Kind",
        "KIND_NAME_BASE",
        "ROLE",
        "STRYKER_SCENE",
        "MODEL_SCALE",
        "BASE_TOP_SPEED",
        "ACCEL",
        "BRAKE",
        "TURN_RATE",
    ]

    for key in interesting_constants:
        if constants.has(key):
            var value = constants[key]

            _api.log_info("%s = %s" % [
                key, 
                str(value)
            ])

func _inspect_kind_data(vehicle: Object) -> void:
    var script = vehicle.get_script()
    var constants = script.get_script_constant_map()

    var kind: int = vehicle.get("kind")

    _api.log_info("Inspecting vehicle kind: %d" % kind)

    for key in constants:
        var value = constants[key]

        if value is Array:
            if kind >= 0 and kind < value.size():
                _api.log_info("%s[%d] = %s" % [
                    key,
                    kind,
                    str(value[kind])
                ])

func _inspect_method(obj: Object, method_name: String) -> void:
    var script = obj.get_script()

    if script == null:
        return
    
    for method in script.get_script_method_list():
        if method["name"] != method_name:
            continue
    
        _api.log_info("========== METHOD ==========")
        _api.log_info("Name: " + method_name)

        for arg in method["args"]:
            _api.log_info("Argument: %s (%s)" % [
                arg["name"],
                type_string(arg["type"])
            ])

            if arg["class_name"] != &"":
                _api.log_info("Class: " + str(arg["class_name"]))

        _api.log_info("Return: " +
            type_string(method["return"]["type"]))

        _api.log_info("Defaults: " +
            str(method["default_args"]))

        _api.log_info("Flags: " + str(method["flags"]))

        return

    _api.log_info("Method not found: " + method_name)

func _inspect_game() -> void:
    var game = _api.get_game()

    if game == null:
        return

    var methods = [
        "spawn_rts_vehicle",
        "_spawn_rts_vehicle",
        "rts_hull_kind",
        "rts_class",
        "heavy_roster",
        "_on_deployed"
    ]

    for method_name in methods:
        _inspect_method(game, method_name)

func _inspect_vehicle_methods(vehicle: Object) -> void:
    var methods = [
        "setup",
        "visual_of",
        "_build_visual",
        "label",
        "_kind_names",
        "is_transport",
        "can_carry_riders",
        "team_kind"
    ]

    for method_name in methods:
        _inspect_method(vehicle, method_name)

func _mark_m1128() -> void:
    if not _api.is_in_match() or _api.is_online_mp():
        return
    
    var player_team = _api.get_player_team()

    for vehicle in _api.get_vehicles():
        if not is_instance_valid(vehicle):
            continue
        
        if vehicle.get("kind") != KIND_STRYKER:
            continue
        
        if vehicle.get("team") != player_team:
            continue
        
        if vehicle.get("dead"):
            continue
        
        if vehicle.get_meta(META_M1128, false):
            continue
        
        _initialize_m1128(vehicle)

        _api.log_info("Marked M1128: %s" % vehicle.get_instance_id())

        _api.notify("M1128 prototype registerd!")

        _print_vehicle_roster()

        return
    
    _api.notify("No available friendly Strykers.")

func _is_m1128(vehicle: Object) -> bool:
    return vehicle.get_meta(META_M1128, false)

func _print_vehicle_roster() -> void:
    _api.log_info("========== VEHICLE ROSTER ==========")

    for vehicle in _api.get_vehicles():
        if not is_instance_valid(vehicle):
            continue

        var vehicle_name = vehicle.call("label")

        if _is_m1128(vehicle):
            vehicle_name = "M1128 MGS"

        _api.log_info(
            "%s | ID: %s | Team: %d | Transport: %s | Riders: %s" % [
                vehicle_name,
                vehicle.get_instance_id(),
                vehicle.get("team"),
                vehicle.call("is_transport"),
                vehicle.call("can_carry_riders")
            ]
        )

    _api.log_info("====================================")

func _find_spawn_anchor() -> Node3D:
    var team = _api.get_player_team()

    for vehicle in _api.get_vehicles():
        if not is_instance_valid(vehicle):
            continue
        
        if vehicle.get("dead"):
            continue
        
        if vehicle.get("team") != team:
            continue
        
        if vehicle.get("kind") == KIND_STRYKER:
            return vehicle
    
    return null

func _spawn_m1128() -> void:
    if not _api.is_in_match() or _api.is_online_mp():
        return
    
    var game = _api.get_game()
    var team = _api.get_player_team()
    var anchor = _find_spawn_anchor()

    if anchor == null:
        _api.notify("No friendly Stryker found.")
        return
    
    var spawn_pos = anchor.global_position + Vector3(12, 0, 0)

    _api.log_info("Requesting vehicle at: " + str(spawn_pos))

    var existing = _api.get_vehicles().duplicate()

    var vehicle = game.call(
        "spawn_rts_vehicle",
        team,
        spawn_pos,
        KIND_STRYKER,
        null
    )

    if not is_instance_valid(vehicle):
        _api.log_warn("Spawn returned no valid vehicle.")
        return
    
    _api.log_info("Spawn returned: " + str(vehicle))
    _api.log_info("Returned kind: " + str(vehicle.get("kind")))

    if existing.has(vehicle):
        _api.log_warn("Received an existing vehicle")
        return
    
    if vehicle.get("kind") != KIND_STRYKER:
        _api.log_warn("unexpected vehicle kind.")
        return
    
    if vehicle.get("team") != team:
        _api.log_warn("Unexpected vehicle team.")
        return
    
    _initialize_m1128(vehicle)

    _api.notify("M1128 prototype spawned!")
    _print_vehicle_roster()

func _attach_m1128_label(vehicle: Node3D) -> void:
    var label = vehicle.get_node_or_null("M1128Label") as Label3D

    if label == null:
        label = Label3D.new()
        label.name = "M1128Label"
        vehicle.add_child(label)
    
    label.text = "M1128 MGS"

    label.font_size = 64
    label.outline_size = 8
    label.pixel_size = 0.004

    label.modulate = Color(0.3, 0.8, 1.0)
    label.outline_modulate = Color.BLACK

    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.fixed_size = false

    label.position = Vector3(0, 4.5, 0)

    if not label.is_in_group("m1128_labels"):
        label.add_to_group("m1128_labels")

    _api.log_info("Configured M1128 label.")

func _initialize_m1128(vehicle: Node3D) -> void:
    vehicle.set_meta(META_M1128, true)

    _attach_m1128_label(vehicle)
   # _attach_storage_case(vehicle)

    _api.log_info("Initialized M1128: %s" % vehicle.get_instance_id())

func _process(_delta: float) -> void:
    if _api == null:
        return
    
    if not _api.is_in_match():
        return
    
    var camera: Camera3D = _api.get_camera()

    if not is_instance_valid(camera):
        return
    
    for label in get_tree().get_nodes_in_group("m1128_labels"):
        if label is Label3D:
            _update_label_scale(label, camera)

func _update_label_scale(
    label: Label3D,
    camera: Camera3D
) -> void:

    var pos = label.global_position

    if camera.is_position_behind(pos):
        return

    var camera_up = camera.global_transform.basis.y.normalized()

    var screen_a = camera.unproject_position(pos)
    var screen_b = camera.unproject_position(pos + camera_up)

    var pixels_per_unit = screen_a.distance_to(screen_b)

    if pixels_per_unit < 0.001:
        return

    var desired_size = clampf(
        pixels_per_unit * LABEL_WORLD_HEIGHT,
        LABEL_MIN_SIZE,
        LABEL_MAX_SIZE
    )

    label.pixel_size = desired_size / (
        pixels_per_unit * label.font_size
    )

func _inspect_node_tree(node: Node, depth: int = 0) -> void:
    var indent = "    ".repeat(depth)

    var info = "%s%s [%s]" % [
        indent,
        node.name,
        node.get_class()
    ]

    _api.log_info(info)

    if node is Node3D:
        _api.log_info("%s  Position: %s" % [
            indent,
            str(node.position)
        ])

        _api.log_info("%s  Rotation: %s" % [
            indent,
            str(node.rotation_degrees)
        ])

        _api.log_info("%s  Scale: %s" % [
            indent,
            str(node.scale)
        ])

    if node is MeshInstance3D:
        _inspect_mesh(node, depth + 1)

    for child in node.get_children():
        _inspect_node_tree(child, depth + 1)

func _inspect_mesh(
    mesh_instance: MeshInstance3D,
    depth: int
) -> void:

    var indent = "    ".repeat(depth)
    var mesh = mesh_instance.mesh

    if mesh == null:
        return

    _api.log_info("%sMesh type: %s" % [
        indent,
        mesh.get_class()
    ])

    _api.log_info("%sResource: %s" % [
        indent,
        mesh.resource_path
    ])

    _api.log_info("%sBounds: %s" % [
        indent,
        str(mesh_instance.get_aabb())
    ])

    _api.log_info("%sSurfaces: %d" % [
        indent,
        mesh.get_surface_count()
    ])

    for i in range(mesh.get_surface_count()):
        var material = mesh_instance.get_active_material(i)

        if material != null:
            _api.log_info("%sMaterial %d: %s (%s)" % [
                indent,
                i,
                material.resource_name,
                material.get_class()
            ])

func _inspect_m1128_model() -> void:
    if not _api.is_in_match():
        return

    for vehicle in _api.get_vehicles():
        if not is_instance_valid(vehicle):
            continue

        if not _is_m1128(vehicle):
            continue

        var model = vehicle.get("_pose_model")

        if not is_instance_valid(model):
            _api.log_warn("No model found.")
            return

        _api.log_info("========== MODEL TREE ==========")

        _inspect_node_tree(model)

        _api.log_info("========== END MODEL TREE ======")

        _api.notify("Model hierarchy logged.")

        return

    _api.notify("No M1128 found.")


## Object additions plus programatic animation practice
func _attach_storage_case(vehicle: Node3D) -> void:
    var visual_root = vehicle.get("_pose_model")

    if not is_instance_valid(visual_root):
        _api.log_warn("No visual root found.")
        return

    var attachment = visual_root.get_node_or_null("Sprung/Ramp")

    if attachment == null:
        _api.log_warn("No attachment node found.")
        return

    var model: Node3D = _api.load_gltf(STORAGE_CASE_PATH)

    if model == null:
        _api.log_error("Failed to load storage case.")
        return

    var existing = vehicle.find_child(
        "M1128StorageCase",
        true,
        false
    )

    if existing != null:
        existing.get_parent().remove_child(existing)
        existing.queue_free()

    model.name = "M1128StorageCase"

    attachment.add_child(model)

    model.position = STORAGE_CASE_POSITION
    model.rotation_degrees = STORAGE_CASE_ROTATION
    model.scale = STORAGE_CASE_SCALE

    _api.log_info("Attached case to: " + str(attachment.get_path()))

func _animate_storage_case(model: Node3D) -> void:
    var tween = model.create_tween()

    tween.set_trans(Tween.TRANS_SINE)
    tween.set_ease(Tween.EASE_IN_OUT)

    var initial_rotation = model.rotation_degrees.y

    tween.tween_property(
        model,
        "rotation_degrees:y",
        initial_rotation + 90.0,
        2.0
    )

    tween.tween_interval(1.0)

    tween.tween_property(
        model,
        "rotation_degrees:y",
        initial_rotation,
        2.0
    )

func _log_transform(node: Node3D) -> void:
    if not is_instance_valid(node):
        return
    
    _api.log_info(
        "%s | Pos: %s | Rot: %s" % [
            node.name,
            str(node.position),
            str(node.rotation_degrees)
        ]
    )

func _watch_model_motion(model: Node3D) -> void:
    var gear = model.get_node_or_null("Gear")
    var sprung = model.get_node_or_null("Sprung")
    var ramp = model.get_node_or_null("Sprung/Ramp")

    _api.notify("Recording model motion for 10 seconds.")

    _api.log_info("========== MOTION START ==========")

    for i in range(40):
        if not is_instance_valid(model):
            return

        _api.log_info("Sample: %d" % i)

        _log_transform(model)
        _log_transform(gear)
        _log_transform(sprung)
        _log_transform(ramp)

        await get_tree().create_timer(0.25).timeout

    _api.log_info("========== MOTION END ==========")

    _api.notify("Motion recording complete.")

func _watch_m1128_motion() -> void:
    if not _api.is_in_match():
        return

    for vehicle in _api.get_vehicles():
        if not is_instance_valid(vehicle):
            continue

        if not _is_m1128(vehicle):
            continue

        var model = vehicle.get("_pose_model")

        if not is_instance_valid(model):
            _api.log_warn("No visual model found.")
            return

        _watch_model_motion(model)
        return

    _api.notify("No M1128 found.")

# Wheel rig testing
func _test_wheels() -> void:
    if not _api.is_in_match() or _api.is_online_mp():
        return

    if is_instance_valid(_wheel_test_rig):
        _remove_wheel_rig()
        _api.notify("Native wheels restored")
        return
    
    for vehicle in _api.get_vehicles():
        if not is_instance_valid(vehicle):
            continue
        
        if not _is_m1128(vehicle):
            continue
        
        _create_wheel_preview(vehicle)
        return
    
    _api.notify("No M1128 Found.")

func _create_wheel_preview(vehicle: Node3D) -> void:
    var model = vehicle.get("_pose_model") as Node3D

    if not is_instance_valid(model):
        _api.log_error("Vehicle model missing")
        return
    
    var gear = model.get_node_or_null("Gear") as MeshInstance3D

    if not is_instance_valid(gear):
        _api.log_error("Native gear missing")
        return

    var rig: Node3D = _api.load_gltf(WHEEL_MODEL_PATH)

    if rig == null:
        _api.log_error("Unable to load wheel rig.")
        return

    var steering = rig.find_children(
        "Steer_*", "Node3D", true, false
    )

    var rolling = rig.find_children(
        "Roll_*", "Node3D", true, false
    )

    _api.log_info("Steering pivots: %d" % steering.size())
    _api.log_info("Rolling pivots: %d" % rolling.size())

    if steering.size() != 4 or rolling.size() != 8:
        _api.log_error("Invalid wheel hierarchy.")
        rig.free()
        return

    var controller_script = _api.load_script(
        "scripts/wheel_controller.gd"
    )

    if controller_script == null:
        _api.log_error("Failed to load wheel controller.")
        rig.free()
        return

    var existing = vehicle.get_node_or_null("WheelPreview")

    if existing != null:
        vehicle.remove_child(existing)
        existing.queue_free()

    rig.name = "M1128WheelRig"

    rig.position = WHEEL_MOUNT_OFFSET
    rig.rotation_degrees = WHEEL_MODEL_ROTATION

    model.add_child(rig)

    var controller = controller_script.new()
    controller.name = "WheelController"

    rig.add_child(controller)

    controller.setup(vehicle, rig, rolling, WHEEL_RADIUS)

    rig.set_meta("stock_visible", gear.visible)

    gear.hide()

    _wheel_test_rig = rig

    _api.notify("M1128 wheels installed.")

func _animate_wheel_preview(
    rig: Node3D,
    steering: Array,
    rolling: Array
) -> void:

    var tween = rig.create_tween()

    tween.tween_method(
        _update_wheel_preview.bind(steering, rolling),
        0.0,
        1.0,
        8.0
    )

    _api.notify("Wheel animation started.")

func _update_wheel_preview(
    progress: float,
    steering: Array,
    rolling: Array
) -> void:

    var steering_angle = sin(progress * TAU) * deg_to_rad(25.0)

    var rolling_angle = progress * TAU * 4.0

    for pivot in steering:
        pivot.rotation.y = steering_angle

    for pivot in rolling:
        pivot.rotation.x = rolling_angle

func _remove_wheel_rig() -> void:
    if not is_instance_valid(_wheel_test_rig):
        return
    
    var model = _wheel_test_rig.get_parent()
    var gear = model.get_node_or_null("Gear") as MeshInstance3D

    if is_instance_valid(gear):
        gear.visible = _wheel_test_rig.get_meta("stock_visible", true)

    model.remove_child(_wheel_test_rig)
    _wheel_test_rig.queue_free()

    _wheel_test_rig = null