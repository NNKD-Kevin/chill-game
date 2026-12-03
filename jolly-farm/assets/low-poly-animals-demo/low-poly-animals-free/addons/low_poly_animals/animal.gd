extends Node
## An animal's day, on the animal's scene it is a child of: it looks about, wanders round its
## `home`, eats, lies down to sleep and gets up again, and runs from `threat` when it comes within
## `shy` metres. The clips play on the scene's own AnimationPlayer; it walks and runs at
## `walk_speed` and `run_speed`, the paces its clips' feet keep (the meadow's "speeds").
## It keeps to open ground: what stands in its way at `PROBE` up (a fence, a trunk, another animal)
## it goes round, and where the ground drops away under a step (a pond) it doesn't go.

@export var home := Vector3.ZERO
@export var radius := 5.0
@export var walk_speed := 1.0
@export var run_speed := 4.0
@export var shy := 6.0
@export var threat: Node3D
@export var turn_speed := 3.0  # radians a second

var state := ""  # idle, walk, eat, lie_down, sleep, stand_up, rouse (getting up to run) or flee
var left := 0.0  # seconds this state has to go
var goal := Vector3.ZERO
var nap := 0.0  # seconds the sleep `rest` asked for
var animal: Node3D
var player: AnimationPlayer
var rng := RandomNumberGenerator.new()
var own: Array[RID] = []  # its colliders, which its rays pass through
var reach := 0.2  # metres from its origin to its nose

const PROBE := 0.25  # metres up its rays look ahead: under a rail, over the grass
const DIP := 0.15  # ground this far under its feet is water, not a step


func _ready() -> void:
	animal = get_parent()
	player = animal.find_child("AnimationPlayer", true, false)
	player.animation_finished.connect(_finished)
	rng.seed = hash(animal.position)
	for b in animal.find_children("*", "CollisionObject3D", true, false):
		own.append(b.get_rid())
	for m: MeshInstance3D in animal.find_children("*", "MeshInstance3D", true, false):
		reach = maxf(reach, (animal.global_transform.affine_inverse() * m.global_transform * m.get_aabb()).end.z)
	_idle()
	left = rng.randf_range(0.0, 4.0)


func _physics_process(delta: float) -> void:
	left -= delta
	var near := _from_threat()
	if near < shy and state not in ["flee", "rouse"]:
		if state in ["lie_down", "sleep", "stand_up"]:
			_play("rouse", "stand_up", 2.0)
		else:
			_flee()
	match state:
		"walk":
			var to := goal - animal.position
			to.y = 0.0
			if to.length() < 0.3 or left <= 0.0:
				_idle()
			else:
				_go(to, walk_speed, delta)
		"flee":
			var away := animal.position - threat.position if is_instance_valid(threat) else Vector3.ZERO
			var back := home - animal.position
			away.y = 0.0
			back.y = 0.0
			var pull := clampf(back.length() / (2.5 * radius) - 1.0, 0.0, 2.0)  # kept to its ground
			_go(away.normalized() + back.normalized() * pull, run_speed, delta)
			if near > 2.0 * shy and left <= 0.0:
				_idle()
		"idle", "eat":
			if left <= 0.0:
				_next()
		"sleep":
			if left <= 0.0:
				_play("stand_up", "stand_up", 1.0, 0.8)  # the head comes up off the floor as it rises


## Lies down now and sleeps `seconds`.
func rest(seconds := 0.0) -> void:
	_play("lie_down", "lie_down")
	nap = seconds


func _next() -> void:
	var r := rng.randf()
	if r < 0.45:
		for k in 8:  # somewhere it can get to in a straight line
			var a := rng.randf() * TAU
			goal = home + Vector3(cos(a), 0, sin(a)) * radius * sqrt(rng.randf())
			if _open(goal):
				break
		_play("walk", "walk")
		left = 4.0 * radius / walk_speed
	elif r < 0.82:
		_play("eat", "eat")
		left = rng.randf_range(6.0, 14.0)
	else:
		rest()


func _idle() -> void:
	_play("idle", "idle")
	left = rng.randf_range(2.0, 5.0)


func _flee() -> void:
	_play("flee", "run")
	left = 2.0


func _play(to: String, clip: String, speed := 1.0, blend := 0.25) -> void:
	state = to
	player.play(clip, blend, speed)


func _finished(clip: StringName) -> void:
	match state:
		"lie_down":
			_play("sleep", "sleep", 1.0, 1.2)  # the head laid down slowly
			left = nap if nap > 0.0 else rng.randf_range(10.0, 25.0)
			nap = 0.0
		"stand_up":
			_idle()
		"rouse":
			_flee()


## Turned toward `to` at its turn speed, or the nearest way round what blocks it, and moved forward
## (+Z) `speed` when the way it faces is clear; boxed in, it stands.
func _go(to: Vector3, speed: float, delta: float) -> void:
	var ahead := reach + 0.3 + speed * 0.25
	if to.length() > 0.01:
		var want := atan2(to.x, to.z)
		for k in 13:  # straight on, then 22.5 degrees either side and wider
			var a := want + int((k + 1) / 2.0) * PI / 8 * (1 if k % 2 else -1)
			if _clear(a, ahead):
				animal.rotation.y = rotate_toward(animal.rotation.y, a, turn_speed * delta)
				break
	if _clear(animal.rotation.y, ahead):
		animal.position += animal.basis.z * speed * delta


## Whether a step `ahead` metres the way `angle` (about Y, 0 = +Z) is clear: nothing in the way and
## the ground there under its feet.
func _clear(angle: float, ahead: float) -> bool:
	var from := animal.global_position + Vector3.UP * PROBE
	return _ray(from, from + Vector3(sin(angle), 0, cos(angle)) * ahead).is_empty() 			and _ground(animal.global_position + Vector3(sin(angle), 0, cos(angle)) * ahead)


## Whether `at` is reached in a straight line over open ground.
func _open(at: Vector3) -> bool:
	var up := Vector3.UP * PROBE
	return _ray(animal.global_position + up, at + up).is_empty() and _ground(at)


func _ground(at: Vector3) -> bool:
	var hit := _ray(at + Vector3.UP * 2.0, at + Vector3.DOWN * 3.0)
	return hit.is_empty() or hit.position.y > animal.global_position.y - DIP


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = own
	return animal.get_world_3d().direct_space_state.intersect_ray(q)


func _from_threat() -> float:
	if not is_instance_valid(threat):
		return INF
	var d := threat.global_position - animal.global_position
	d.y = 0.0
	return d.length()
