# TestBase.gd
# Lightweight unit-test base. Provides assert helpers; subclasses add test_*()
# methods which are auto-discovered by run_all(). Designed to run inside the
# TestRunner scene (so autoloads + class_name classes are available).
class_name TestBase
extends RefCounted

var runner: Node
var _cur: String = ""


func run_all() -> void:
	var names: Array = []
	for m in get_method_list():
		var n: String = m["name"]
		if n.begins_with("test_"):
			names.append(n)
	names.sort()
	for n in names:
		_cur = n
		var label: String = _label() + "::" + n
		runner.begin_test(label)
		call(n)
		runner.end_test(label)


func _label() -> String:
	var p: String = get_script().resource_path
	return p.get_file().get_basename()


# --- assert helpers -------------------------------------------------------

func ok(cond: bool, msg: String = "") -> void:
	if cond:
		runner.passed()
	else:
		runner.failed(_label() + "::" + _cur, msg)


func eq(a, b, msg: String = "") -> void:
	if a == b:
		runner.passed()
	else:
		runner.failed(_label() + "::" + _cur, "%s | expected %s == %s" % [msg, str(a), str(b)])


func neq(a, b, msg: String = "") -> void:
	if a != b:
		runner.passed()
	else:
		runner.failed(_label() + "::" + _cur, "%s | expected %s != %s" % [msg, str(a), str(b)])


func approx(a: float, b: float, eps: float, msg: String = "") -> void:
	if abs(a - b) <= eps:
		runner.passed()
	else:
		runner.failed(_label() + "::" + _cur, "%s | expected %s ~= %s (eps %s)" % [msg, str(a), str(b), str(eps)])


func gte(a, b, msg: String = "") -> void:
	if a >= b:
		runner.passed()
	else:
		runner.failed(_label() + "::" + _cur, "%s | expected %s >= %s" % [msg, str(a), str(b)])


func lte(a, b, msg: String = "") -> void:
	if a <= b:
		runner.passed()
	else:
		runner.failed(_label() + "::" + _cur, "%s | expected %s <= %s" % [msg, str(a), str(b)])


func gt(a, b, msg: String = "") -> void:
	if a > b:
		runner.passed()
	else:
		runner.failed(_label() + "::" + _cur, "%s | expected %s > %s" % [msg, str(a), str(b)])
