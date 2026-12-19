extends Node3D
## 三軌道跑酷場景（暫代美術，之後換成 Blender 模型）
## set_lane(-1/0/1) 切換軌道；fx(true/false) 播放答對加速／答錯震動

const LANES := [-2.5, 0.0, 2.5]

var _items: Array = []   # [{n: Node3D, L: 循環長度}]
var _player: Node3D
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _cam: Camera3D
var _x := 0.0
var _tx := 0.0
var _boost := 0.0
var _shake := 0.0
var _t := 0.0
var _mats := {}


func _ready() -> void:
	_env()
	_cam = Camera3D.new()
	_cam.fov = 62
	_cam.position = Vector3(0, 3.6, 5.5)
	add_child(_cam)
	_cam.look_at(Vector3(0, 1.4, -8))
	_world()
	_make_player()


func set_lane(v: int) -> void:
	_tx = v * 2.5


func fx(ok: bool) -> void:
	if ok:
		_boost = 1.0
	else:
		_shake = 0.7


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	_boost = maxf(0.0, _boost - dt * 1.5)
	var v := 24.0 + 20.0 * _boost
	for o in _items:
		var n: Node3D = o["n"]
		n.position.z += v * dt
		if n.position.z > 8:
			n.position.z -= o["L"]
	_x += (_tx - _x) * minf(1.0, dt * 9.0)
	_player.position.x = _x
	_player.rotation.z = (_x - _tx) * 0.08
	var s := sin(_t * 14.0)
	_legs[0].rotation.x = s * 0.8
	_legs[1].rotation.x = -s * 0.8
	_arms[0].rotation.x = -s * 0.7
	_arms[1].rotation.x = s * 0.7
	_player.position.y = absf(s) * 0.08
	_shake = maxf(0.0, _shake - dt * 1.5)
	_cam.position.x = _x * 0.4 + (randf() - 0.5) * _shake
	_cam.look_at(Vector3(_x * 0.3, 1.4, -8))


func _env() -> void:
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("a8dcf5")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("fff6e8")
	e.ambient_light_energy = 0.75
	e.fog_enabled = true
	e.fog_light_color = Color("a8dcf5")
	e.fog_density = 0.012
	we.environment = e
	add_child(we)
	var dl := DirectionalLight3D.new()
	dl.light_color = Color("fff2d0")
	dl.light_energy = 0.9
	dl.rotation_degrees = Vector3(-55, 35, 0)
	add_child(dl)


func _mat(c: int) -> StandardMaterial3D:
	if not _mats.has(c):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color.hex(c << 8 | 0xff)
		m.roughness = 1.0
		_mats[c] = m
	return _mats[c]


func _box(w: float, h: float, d: float, c: int, p: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, d)
	mi.mesh = bm
	mi.material_override = _mat(c)
	mi.position = p
	(parent if parent else self).add_child(mi)
	return mi


func _world() -> void:
	_box(11, 0.1, 300, 0x8b6b4a, Vector3(0, -0.05, -120))
	for s in [-1, 1]:
		_box(0.6, 2.6, 300, 0xe9e1cc, Vector3(s * 6, 1.3, -120))
		_box(0.8, 0.25, 300, 0xcfc5aa, Vector3(s * 6, 2.7, -120))
		_box(40, 0.1, 300, 0x4f9d4a, Vector3(s * 26, -0.06, -120))
	# 軌道與枕木
	for x in LANES:
		for o in [-0.6, 0.6]:
			_box(0.16, 0.18, 300, 0x8d949c, Vector3(x + o, 0.12, -120))
		for i in 60:
			_items.append({"n": _box(1.8, 0.1, 0.35, 0x5b4430, Vector3(x, 0.06, -i * 2)), "L": 120.0})
	# 樹
	for s in [-1, 1]:
		for i in 14:
			var g := Node3D.new()
			_box(0.5, 2, 0.5, 0x6b4a2b, Vector3(0, 1, 0), g)
			var c := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 2.1
			sm.height = 4.2
			sm.radial_segments = 6
			sm.rings = 3
			c.mesh = sm
			c.material_override = _mat(0x3f9a45)
			c.position.y = 3.6
			g.add_child(c)
			g.position = Vector3(s * (9 + randf() * 5), 0, -i * 14)
			add_child(g)
			_items.append({"n": g, "L": 196.0})
	# 柱子
	for s in [-1, 1]:
		for i in 10:
			var g := Node3D.new()
			_box(0.9, 3.4, 0.9, 0xf6f1e3, Vector3(0, 1.7, 0), g)
			_box(1.3, 0.3, 1.3, 0xe3dbc4, Vector3(0, 3.5, 0), g)
			g.position = Vector3(s * 5.5, 0, -i * 20)
			add_child(g)
			_items.append({"n": g, "L": 200.0})
	# 遠處停著的電車
	for xz in [[-2.5, -75], [2.5, -105], [0, -135]]:
		_box(3, 3.4, 12, 0xe8e8e8, Vector3(xz[0], 1.9, xz[1]))
		_box(3.05, 1.2, 12.02, 0xc0302f, Vector3(xz[0], 1.1, xz[1]))
		_box(2.2, 1, 0.05, 0x23324a, Vector3(xz[0], 2.7, xz[1] + 6.03))


func _make_player() -> void:
	_player = Node3D.new()
	for x in [-0.2, 0.2]:
		var g := Node3D.new()
		g.position = Vector3(x, 0.9, 0)
		_box(0.3, 0.9, 0.3, 0x333a4a, Vector3(0, -0.45, 0), g)
		_player.add_child(g)
		_legs.append(g)
	for x in [-0.55, 0.55]:
		var g := Node3D.new()
		g.position = Vector3(x, 1.75, 0)
		_box(0.22, 0.8, 0.22, 0x2f5fc8, Vector3(0, -0.35, 0), g)
		_player.add_child(g)
		_arms.append(g)
	_box(0.8, 1, 0.45, 0x2f5fc8, Vector3(0, 1.35, 0), _player)
	_box(0.55, 0.7, 0.25, 0xf2c230, Vector3(0, 1.4, 0.33), _player)
	var hd := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.32
	hs.height = 0.64
	hd.mesh = hs
	hd.material_override = _mat(0xf3cfa8)
	hd.position.y = 2.1
	_player.add_child(hd)
	var cp := MeshInstance3D.new()
	var cs := SphereMesh.new()
	cs.radius = 0.37
	cs.height = 0.37
	cs.is_hemisphere = true
	cp.mesh = cs
	cp.material_override = _mat(0xffffff)
	cp.position.y = 2.14
	_player.add_child(cp)
	# 黃色方塊在 +Z（面向鏡頭這側），看起來像背包
	add_child(_player)
