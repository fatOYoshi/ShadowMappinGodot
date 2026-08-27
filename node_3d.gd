extends Node3D
## ============================================================
## Demonstração pedagógica de Shadow Mapping em Godot 4.x
## HUD exibindo normal do chão e direção da luz em tempo real
## + Gizmo visual 3D representando o vetor normal do chão
## ============================================================

var cylinder: CSGCylinder3D
var box: CSGBox3D
var sun: DirectionalLight3D
var ground: MeshInstance3D
var normal_gizmo: MeshInstance3D
var normal_mesh: ImmediateMesh

var hud_label: Label

const ROT_SPEED_CYLINDER := 0.6
const ROT_SPEED_BOX := -0.9
const NORMAL_VECTOR_LENGTH := 3.0


func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_shadow_casters()
	_build_light()
	_build_camera()
	_build_normal_gizmo()   # precisa vir depois de _build_ground(), pois usa 'ground'
	_build_hud()


# ------------------------------------------------------------
# AMBIENTE
# ------------------------------------------------------------
func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.6

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)


# ------------------------------------------------------------
# CHÃO — recebe as sombras (shadow receiver)
# ------------------------------------------------------------
func _build_ground() -> void:
	ground = MeshInstance3D.new()
	ground.name = "Ground"

	var plane := PlaneMesh.new()
	plane.size = Vector2(20, 20)
	ground.mesh = plane

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.75, 0.78)
	mat.roughness = 1.0
	mat.metallic = 0.0
	ground.material_override = mat

	ground.position = Vector3.ZERO
	add_child(ground)


# ------------------------------------------------------------
# OBJETOS FLUTUANTES — geradores de sombra (shadow casters)
# ------------------------------------------------------------
func _build_shadow_casters() -> void:
	cylinder = CSGCylinder3D.new()
	cylinder.name = "Cylinder"
	cylinder.radius = 0.8
	cylinder.height = 2.0
	cylinder.position = Vector3(-1.2, 2.0, 0.0)

	var cyl_mat := StandardMaterial3D.new()
	cyl_mat.albedo_color = Color(0.85, 0.25, 0.25)
	cylinder.material = cyl_mat
	cylinder.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(cylinder)

	box = CSGBox3D.new()
	box.name = "Box"
	box.size = Vector3(1.5, 1.5, 1.5)
	box.position = Vector3(1.2, 3.2, 0.5)

	var box_mat := StandardMaterial3D.new()
	box_mat.albedo_color = Color(0.25, 0.45, 0.85)
	box.material = box_mat
	box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(box)


# ------------------------------------------------------------
# LUZ DIRECIONAL — o "Sol", núcleo da demonstração
# ------------------------------------------------------------
func _build_light() -> void:
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-45, -35, 0)
	sun.light_energy = 1.2
	sun.light_color = Color(1.0, 0.95, 0.85)

	sun.shadow_enabled = true
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.0
	sun.shadow_blur = 1.0
	sun.directional_shadow_max_distance = 30.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS

	add_child(sun)


# ------------------------------------------------------------
# CÂMERA
# ------------------------------------------------------------
func _build_camera() -> void:
	var cam := Camera3D.new()
	cam.name = "MainCamera"
	cam.position = Vector3(0, 4.5, 8.0)
	cam.look_at(Vector3(0, 1.0, 0), Vector3.UP)
	cam.current = true
	add_child(cam)


# ------------------------------------------------------------
# GIZMO DA NORMAL — cria o MeshInstance3D + material + adiciona à cena
# (só a estrutura; os vértices são desenhados a cada frame em _draw_normal_gizmo)
# ------------------------------------------------------------
func _build_normal_gizmo() -> void:
	normal_gizmo = MeshInstance3D.new()
	normal_gizmo.name = "NormalGizmo"

	normal_mesh = ImmediateMesh.new()
	normal_gizmo.mesh = normal_mesh

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.9, 0.0)  # amarelo, alto contraste
	normal_gizmo.material_override = mat

	add_child(normal_gizmo)


func _draw_normal_gizmo() -> void:
	var origin: Vector3 = ground.global_transform.origin + Vector3(0, 0.02, 0)
	var ground_normal: Vector3 = ground.global_transform.basis.y.normalized()
	var tip: Vector3 = origin + ground_normal * NORMAL_VECTOR_LENGTH

	normal_mesh.clear_surfaces()

	# --- Haste da seta ---
	normal_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	normal_mesh.surface_add_vertex(origin)
	normal_mesh.surface_add_vertex(tip)
	normal_mesh.surface_end()

	# --- Cabeça da seta (asas em "V") ---
	var arbitrary := Vector3.RIGHT if abs(ground_normal.dot(Vector3.RIGHT)) < 0.9 else Vector3.FORWARD
	var side := ground_normal.cross(arbitrary).normalized()
	var head_size := 0.3

	var head_base := tip - ground_normal * head_size
	var wing_a := head_base + side * (head_size * 0.5)
	var wing_b := head_base - side * (head_size * 0.5)

	normal_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	normal_mesh.surface_add_vertex(tip)
	normal_mesh.surface_add_vertex(wing_a)
	normal_mesh.surface_add_vertex(tip)
	normal_mesh.surface_add_vertex(wing_b)
	normal_mesh.surface_end()


# ------------------------------------------------------------
# HUD — exibe normal do chão e direção da luz em tempo real
# ------------------------------------------------------------
func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "HUD"
	add_child(canvas)

	hud_label = Label.new()
	hud_label.name = "DebugLabel"
	hud_label.position = Vector2(16, 16)
	hud_label.add_theme_font_size_override("font_size", 16)
	hud_label.add_theme_color_override("font_color", Color(1, 1, 1))
	hud_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	hud_label.add_theme_constant_override("shadow_offset_x", 1)
	hud_label.add_theme_constant_override("shadow_offset_y", 1)
	canvas.add_child(hud_label)


func _update_hud() -> void:
	var ground_normal: Vector3 = ground.global_transform.basis.y.normalized()
	var light_direction: Vector3 = -sun.global_transform.basis.z.normalized()
	var angle_deg := rad_to_deg(ground_normal.angle_to(-light_direction))

	hud_label.text = "Shadow Mapping — DirectionalLight3D\n"
	hud_label.text += "Normal do chão: (%.2f, %.2f, %.2f)\n" % [ground_normal.x, ground_normal.y, ground_normal.z]
	hud_label.text += "Direção da luz: (%.2f, %.2f, %.2f)\n" % [light_direction.x, light_direction.y, light_direction.z]
	hud_label.text += "Ângulo luz-normal: %.1f°\n" % angle_deg
	hud_label.text += "\nShadow Bias: %.3f | Normal Bias: %.2f" % [sun.shadow_bias, sun.shadow_normal_bias]


# ------------------------------------------------------------
# LOOP DE ANIMAÇÃO
# ------------------------------------------------------------
func _process(delta: float) -> void:
	if cylinder:
		cylinder.rotate_y(ROT_SPEED_CYLINDER * delta)
	if box:
		box.rotate_y(ROT_SPEED_BOX * delta)
		box.position.y = 3.2 + sin(Time.get_ticks_msec() * 0.001) * 0.4

	_update_hud()
	_draw_normal_gizmo()
