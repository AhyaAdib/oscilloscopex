class_name WaveformCanvas
extends Control

const GRID_COLS := 10
const GRID_ROWS := 8

var _persistence_buffer: Array[PackedVector2Array] = []
var _ch2_persistence: Array[PackedVector2Array] = []
const MAX_PERSISTENCE_FRAMES := 8
var is_3d_crt := false

func _ready() -> void:
	if has_node("/root/SimState"):
		SimState.state_updated.connect(queue_redraw)

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 10.0 or h < 10.0:
		return

	var pad_left := 4.0 if is_3d_crt else 44.0
	var pad_right := 4.0 if is_3d_crt else 16.0
	var pad_top := 4.0 if is_3d_crt else 28.0
	var pad_bottom := 4.0 if is_3d_crt else 26.0

	var plot_rect := Rect2(
		pad_left,
		pad_top,
		maxf(w - pad_left - pad_right, 10.0),
		maxf(h - pad_top - pad_bottom, 10.0)
	)

	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.05, 0.05, 1.0), true)

	var power_on := true
	var scale_illum := 0.65
	var intensity := 0.85
	var focus := 0.88
	var persistence := 0.30
	var vert_mode := 1

	if has_node("/root/SimState"):
		power_on = bool(SimState.view_config.get("power_on", true))
		scale_illum = float(SimState.analog_config.get("scale_illum", 0.65))
		intensity = float(SimState.analog_config.get("intensity", 0.85))
		focus = float(SimState.analog_config.get("focus", 0.88))
		persistence = float(SimState.analog_config.get("persistence", 0.30))
		vert_mode = int(SimState.analog_config.get("vert_mode", 1))

	var screen_bg := (Color(0.24, 0.56, 0.62, 1.0) if is_3d_crt else Color(0.05, 0.22, 0.25, 1.0)) if power_on else Color(0.11, 0.22, 0.24, 1.0)
	draw_rect(plot_rect, screen_bg, true)

	_draw_graticule(plot_rect, scale_illum if power_on else 0.15)
	if not is_3d_crt:
		_draw_axis_labels(plot_rect)

	if not power_on:
		_persistence_buffer.clear()
		_ch2_persistence.clear()
		if not is_3d_crt:
			_draw_header_hud(plot_rect, false)
		return

	if not has_node("/root/SimState"):
		return

	var times: PackedFloat64Array = SimState.time_buffer
	if times.size() < 2:
		if not is_3d_crt:
			_draw_header_hud(plot_rect, true)
		return

	var t_start := times[0]
	var t_span := maxf(times[times.size() - 1] - t_start, 1e-9)
	var xy_on := bool(SimState.analog_config.get("xy_mode", false))
	var v1_div := float(SimState.view_config["volts_per_div"])
	var v2_div := float(SimState.view_config.get("ch2_volts_per_div", 1.0))
	var rot_rad := deg_to_rad(float(SimState.analog_config.get("trace_rotation", 0.0)))

	if xy_on:
		var xy_pts := PackedVector2Array()
		var n_xy := mini(SimState.voltage_buffer.size(), SimState.ch2_voltage_buffer.size())
		xy_pts.resize(n_xy)
		var ctr := plot_rect.get_center()
		for i in range(n_xy):
			var x_div := clampf(SimState.ch2_voltage_buffer[i] / maxf(v2_div, 1e-6), -5.0, 5.0)
			var y_div := clampf(SimState.voltage_buffer[i] / maxf(v1_div, 1e-6), -4.0, 4.0)
			var p := Vector2(ctr.x + (x_div / 10.0) * plot_rect.size.x, ctr.y - (y_div / 8.0) * plot_rect.size.y)
			xy_pts[i] = ctr + (p - ctr).rotated(rot_rad)
		_draw_phosphor_trace(xy_pts, _persistence_buffer, Color(0.16, 1.0, 0.68), intensity, focus, persistence)
		_ch2_persistence.clear()
	elif vert_mode == 3:
		# ADD mode: CH1 + CH2 (or CH1 - CH2 when CH2 INVERT is ON)
		var add_buf := PackedFloat64Array()
		var n_add := mini(SimState.voltage_buffer.size(), SimState.ch2_voltage_buffer.size())
		add_buf.resize(n_add)
		for i in range(n_add):
			add_buf[i] = SimState.voltage_buffer[i] + SimState.ch2_voltage_buffer[i]
		var pts_add := _build_screen_points(plot_rect, times, add_buf, t_start, t_span, v1_div)
		_draw_phosphor_trace(pts_add, _persistence_buffer, Color(0.22, 1.0, 0.72), intensity, focus, persistence)
		_ch2_persistence.clear()
	else:
		# 0=CH1, 1=ALT, 2=CHOP, 4=CH2
		if vert_mode == 0 or vert_mode == 1 or vert_mode == 2:
			var pts1 := _build_screen_points(plot_rect, times, SimState.voltage_buffer, t_start, t_span, v1_div)
			if vert_mode == 2 and pts1.size() > 8:
				var chop1 := PackedVector2Array()
				for i in range(pts1.size()):
					if (i / 6) % 2 == 0:
						chop1.append(pts1[i])
				pts1 = chop1
			_draw_phosphor_trace(pts1, _persistence_buffer, Color(0.16, 1.0, 0.68), intensity, focus, persistence)
		else:
			_persistence_buffer.clear()

		if vert_mode == 1 or vert_mode == 2 or vert_mode == 4:
			var pts2 := _build_screen_points(plot_rect, times, SimState.ch2_voltage_buffer, t_start, t_span, v2_div)
			if vert_mode == 2 and pts2.size() > 8:
				var chop2 := PackedVector2Array()
				for i in range(pts2.size()):
					if (i / 6) % 2 == 1:
						chop2.append(pts2[i])
				pts2 = chop2
			_draw_phosphor_trace(pts2, _ch2_persistence, Color(0.28, 0.96, 0.85), intensity, focus, persistence)
		else:
			_ch2_persistence.clear()

	_draw_trigger_marker(plot_rect)
	_draw_header_hud(plot_rect, true)

func _build_screen_points(plot_rect: Rect2, times: PackedFloat64Array, volts: PackedFloat64Array, t_start: float, t_span: float, v_per_div: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := mini(times.size(), volts.size())
	if n < 2:
		return pts
	pts.resize(n)
	var v_half_span := maxf(v_per_div * (float(GRID_ROWS) * 0.5), 1e-6)
	var center_y := plot_rect.position.y + plot_rect.size.y * 0.5
	var half_h := plot_rect.size.y * 0.5

	for i in range(n):
		var nx := clampf((times[i] - t_start) / t_span, 0.0, 1.0)
		var px := plot_rect.position.x + nx * plot_rect.size.x
		var norm_v := float(volts[i]) / v_half_span
		var py := clampf(center_y - norm_v * half_h, plot_rect.position.y, plot_rect.position.y + plot_rect.size.y)
		pts[i] = Vector2(px, py)
	return pts

func _draw_phosphor_trace(pts: PackedVector2Array, persist_hist: Array[PackedVector2Array], base_col: Color, intensity: float, focus: float, persistence: float) -> void:
	if pts.size() < 2:
		return
	var max_hist := int(round(persistence * float(MAX_PERSISTENCE_FRAMES)))
	if max_hist > 0:
		for h_idx in range(persist_hist.size()):
			var age_alpha := (float(h_idx + 1) / float(persist_hist.size() + 1)) * 0.24 * persistence * intensity
			var old_pts := persist_hist[h_idx]
			if old_pts.size() >= 2:
				draw_polyline(old_pts, Color(base_col.r * 0.4, base_col.g * 0.85, base_col.b * 0.75, age_alpha), 2.2, true)
		persist_hist.append(pts)
		while persist_hist.size() > max_hist:
			persist_hist.pop_front()
	else:
		persist_hist.clear()

	var defocus := clampf(1.0 - focus, 0.0, 1.0)
	var inten_curve := pow(clampf(intensity, 0.0, 1.0), 1.15)
	var bloom_w := 14.0 + defocus * 18.0 + inten_curve * 8.0
	var outer_w := 6.5 + defocus * 12.0 + inten_curve * 4.0
	var mid_w := 3.2 + defocus * 6.0 + inten_curve * 1.4
	var core_w := 1.8 + defocus * 3.0 + inten_curve * 0.6
	var bloom_alpha := clampf(inten_curve * (0.28 - defocus * 0.08), 0.0, 0.36)
	var outer_alpha := clampf(inten_curve * (0.52 - defocus * 0.14), 0.0, 0.64)
	var mid_alpha := clampf(inten_curve * (0.82 - defocus * 0.18), 0.0, 0.92)
	var core_alpha := clampf(inten_curve * (1.00 - defocus * 0.25), 0.02, 1.0)

	# Continuous anti-aliased base polyline passes for smooth joined corners (zero pixel stair-stepping)
	draw_polyline(pts, Color(0.05, 0.98, 0.62, bloom_alpha * 0.42), bloom_w * 0.85, true)
	draw_polyline(pts, Color(0.14, 1.00, 0.68, outer_alpha * 0.35), outer_w * 0.85, true)
	draw_polyline(pts, Color(0.48, 1.00, 0.80, mid_alpha * 0.32), mid_w * 0.85, true)
	draw_polyline(pts, Color(0.88, 1.00, 0.94, core_alpha * 0.30), core_w * 0.85, true)
	# Smooth horizontal dwell reinforcement (bright plateaus, faint fast risers)
	var run_pts := PackedVector2Array()
	for i in range(pts.size() - 1):
		var p0 := pts[i]
		var p1 := pts[i + 1]
		var seg := p1 - p0
		var seg_len := seg.length()
		var is_plateau := seg_len >= 0.01 and (absf(seg.x) / seg_len) > 0.72
		if is_plateau:
			if run_pts.is_empty():
				run_pts.append(p0)
			run_pts.append(p1)
		else:
			if run_pts.size() >= 2:
				draw_polyline(run_pts, Color(0.05, 0.98, 0.62, bloom_alpha * 0.85), bloom_w, true)
				draw_polyline(run_pts, Color(0.14, 1.00, 0.68, outer_alpha * 0.85), outer_w, true)
				draw_polyline(run_pts, Color(0.48, 1.00, 0.80, mid_alpha * 0.90), mid_w, true)
				draw_polyline(run_pts, Color(0.94, 1.00, 0.96, core_alpha * 0.92), core_w, true)
				draw_circle(run_pts[0], core_w * 0.48, Color(0.94, 1.00, 0.96, core_alpha * 0.85))
				draw_circle(run_pts[run_pts.size() - 1], core_w * 0.48, Color(0.94, 1.00, 0.96, core_alpha * 0.85))
			run_pts.clear()
	if run_pts.size() >= 2:
		draw_polyline(run_pts, Color(0.05, 0.98, 0.62, bloom_alpha * 0.85), bloom_w, true)
		draw_polyline(run_pts, Color(0.14, 1.00, 0.68, outer_alpha * 0.85), outer_w, true)
		draw_polyline(run_pts, Color(0.48, 1.00, 0.80, mid_alpha * 0.90), mid_w, true)
		draw_polyline(run_pts, Color(0.94, 1.00, 0.96, core_alpha * 0.92), core_w, true)

func _draw_graticule(rect: Rect2, illum: float) -> void:
	var alpha := clampf(0.75 + illum * 0.25, 0.72, 1.0)
	var minor_col := Color(0.01, 0.04, 0.05, alpha * 0.85)
	var major_col := Color(0.01, 0.04, 0.05, alpha)
	var center_col := Color(0.00, 0.02, 0.03, 1.0)

	var dx := rect.size.x / float(GRID_COLS)
	var dy := rect.size.y / float(GRID_ROWS)

	for c in range(GRID_COLS + 1):
		var x := rect.position.x + float(c) * dx
		var is_center := (c == GRID_COLS / 2)
		draw_line(Vector2(x, rect.position.y), Vector2(x, rect.position.y + rect.size.y), center_col if is_center else major_col, 2.2 if is_center else 1.5)

	for r in range(GRID_ROWS + 1):
		var y := rect.position.y + float(r) * dy
		var is_center := (r == GRID_ROWS / 2)
		draw_line(Vector2(rect.position.x, y), Vector2(rect.position.x + rect.size.x, y), center_col if is_center else major_col, 2.2 if is_center else 1.5)

	var mid_y := rect.position.y + rect.size.y * 0.5
	var mid_x := rect.position.x + rect.size.x * 0.5
	for c in range(GRID_COLS * 5 + 1):
		var tx := rect.position.x + float(c) * (dx / 5.0)
		draw_line(Vector2(tx, mid_y - 4.5), Vector2(tx, mid_y + 4.5), minor_col, 1.4)
	for r in range(GRID_ROWS * 5 + 1):
		var ty := rect.position.y + float(r) * (dy / 5.0)
		draw_line(Vector2(mid_x - 4.5, ty), Vector2(mid_x + 4.5, ty), minor_col, 1.4)

	draw_rect(rect, Color(0.02, 0.08, 0.09, 0.95), false, 2.5)

func _draw_trigger_marker(rect: Rect2) -> void:
	var trig_v := float(SimState.analog_config.get("trigger_level", 0.0))
	var v_per_div := float(SimState.view_config.get("volts_per_div", 1.0))
	var v_half := maxf(v_per_div * (float(GRID_ROWS) * 0.5), 1e-6)
	var center_y := rect.position.y + rect.size.y * 0.5
	var ty := clampf(center_y - (trig_v / v_half) * (rect.size.y * 0.5), rect.position.y, rect.position.y + rect.size.y)

	var col := Color(1.0, 0.78, 0.25, 0.92) if SimState.is_triggered else Color(0.95, 0.35, 0.30, 0.85)
	var rx := rect.position.x + rect.size.x
	draw_colored_polygon(PackedVector2Array([
		Vector2(rx + 2.0, ty),
		Vector2(rx + 10.0, ty - 5.0),
		Vector2(rx + 10.0, ty + 5.0)
	]), col)

func _draw_axis_labels(rect: Rect2) -> void:
	var font := ThemeDB.fallback_font
	var v_per_div := 1.0
	var t_per_div := 0.0005
	if has_node("/root/SimState"):
		v_per_div = float(SimState.view_config["volts_per_div"])
		t_per_div = float(SimState.view_config["time_per_div"])

	var dy := rect.size.y / float(GRID_ROWS)
	for r in range(0, GRID_ROWS + 1, 2):
		var div_offset := (GRID_ROWS / 2) - r
		var v_val := float(div_offset) * v_per_div
		var y := rect.position.y + float(r) * dy + 4.0
		draw_string(font, Vector2(4.0, y), "%.1fV" % v_val, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.55, 0.78, 0.78, 0.85))

	var dx := rect.size.x / float(GRID_COLS)
	for c in range(0, GRID_COLS + 1, 2):
		var t_ms := float(c) * t_per_div * 1000.0
		var x := rect.position.x + float(c) * dx - 12.0
		draw_string(font, Vector2(maxf(x, 2.0), rect.position.y + rect.size.y + 15.0), "%.2fms" % t_ms, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.55, 0.78, 0.78, 0.85))

func _draw_header_hud(rect: Rect2, power_on: bool) -> void:
	if is_3d_crt:
		return
	var font := ThemeDB.fallback_font
	if not power_on:
		draw_string(font, Vector2(rect.position.x + 8.0, 18.0), "VP-5231A CRT  |  POWER: OFF", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.75, 0.35, 0.30, 0.95))
		return

	var mode_names := ["CH1 ONLY", "ALT (CH1 + CH2)", "CH2 ONLY"]
	var v_mode := int(SimState.analog_config.get("vert_mode", 1))
	var v_div := float(SimState.view_config["volts_per_div"])
	var v2_div := float(SimState.view_config.get("ch2_volts_per_div", 1.0))
	var t_ms := float(SimState.view_config["time_per_div"]) * 1000.0
	var trig_txt := "TRIG'D" if SimState.is_triggered else "AUTO"
	var hud := "%s  |  CH1: %.2fV/d  CH2: %.2fV/d  |  %.2fms/d  |  [%s]" % [
		mode_names[clampi(v_mode, 0, 2)], v_div, v2_div, t_ms, trig_txt
	]
	draw_string(font, Vector2(rect.position.x + 6.0, 18.0), hud, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.45, 0.96, 0.78, 0.95))
