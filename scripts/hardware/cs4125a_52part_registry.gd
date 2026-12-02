class_name CS4125ARegistry
extends RefCounted

const PARTS: Array[Dictionary] = [
	{"id": 1,  "code": "CS41-FP-001", "name": "Molded Light-Grey Rectangular CRT Viewing Hood", "sub": "Front Panel & Controls", "mat": "Injection-Molded Light-Grey ABS", "spec": "150 x 125 mm Recessed Glare Shield", "base": [-0.092, 0.124, 0.188], "exp": [0.0, 0.0, 0.24], "desc": "Protruding rectangular CRT bezel hood shading the 6-inch cyan-blue screen from overhead lab glare.", "note": "Inspect four corner snap bosses before prying forward off front bezel."},
	{"id": 2,  "code": "CS41-CR-002", "name": "Cyan-Blue 8x10 Division Graticule & Phosphor Screen", "sub": "CRT & Shielding", "mat": "Cyan-Blue Contrast Filter + P31 Graticule", "spec": "8 x 10 Div (10mm/div) • 0.2-Div Axis Ticks", "base": [-0.092, 0.124, 0.184], "exp": [0.0, 0.0, 0.19], "desc": "Signature cyan-blue contrast filter and internal CRT graticule with live P31 green phosphor trace.", "note": "Clean outer acrylic filter gently with microfiber cloth."},
	{"id": 3,  "code": "CS41-FP-003", "name": "KENWOOD CS-4125A Silkscreened Front Fascia Plate", "sub": "Front Panel & Controls", "mat": "Warm-Grey ABS w/ Sky-Blue Dial Scales", "spec": "310 x 205 mm • 20MHz OSCILLOSCOPE CS-4125A", "base": [0.0, 0.105, 0.181], "exp": [0.0, 0.0, 0.12], "desc": "Full-width front control fascia with KENWOOD CS-4125A branding, Trigger/Mode panel, and sky-blue VOLTS/DIV & TIME/DIV radial scales.", "note": "Pull all rotary knobs and remove 3 front BNC hex nuts before unclipping fascia."},
	{"id": 12, "code": "CS41-KN-012", "name": "CH 1 VOLTS/DIV & Concentric VARIABLE/CAL Knob", "sub": "Front Panel & Controls", "mat": "Dual-Concentric Fluted ABS Knobs (5mV-5V/div)", "spec": "10-Step 1-2-5 Attenuator + 2.5:1 Vernier w/ CAL", "base": [0.044, 0.052, 0.184], "exp": [0.01, -0.01, 0.22], "desc": "Dual-concentric sensitivity dial over sky-blue radial scale: outer stepped VOLTS/DIV knob and inner fine VARIABLE vernier.", "note": "Keep inner vernier clicked in full CW CAL detent for calibrated amplitude."},
	{"id": 15, "code": "CS41-KN-015", "name": "CH 2 VOLTS/DIV & Concentric VARIABLE/CAL Knob", "sub": "Front Panel & Controls", "mat": "Dual-Concentric Fluted ABS Knobs (5mV-5V/div)", "spec": "10-Step 1-2-5 Attenuator + 2.5:1 Vernier w/ CAL", "base": [0.138, 0.052, 0.184], "exp": [0.02, -0.01, 0.22], "desc": "Channel 2 dual-concentric sensitivity dial mounted over the sky-blue VOLTS/DIV scale ring.", "note": "Verify CH1 and CH2 gain match within +/-2% in ADD and X-Y modes."},
	{"id": 18, "code": "CS41-KN-018", "name": "SWEEP TIME/DIV Main Calibrated Timebase Dial", "sub": "Front Panel & Controls", "mat": "Large Fluted Light-Grey Rotary Dial (ms/us/s)", "spec": "20-Step Timebase Selector (0.2us/div to 0.5s/div)", "base": [0.145, 0.155, 0.184], "exp": [0.03, 0.01, 0.22], "desc": "Primary timebase selector dial rotating over the sky-blue SWEEP TIME/DIV radial scale spanning ms, us, and s.", "note": "Align dial pointer precisely with 0.5 ms/div index mark during reassembly."},
	{"id": 22, "code": "CS41-CR-022", "name": "6-Inch Rectangular Electrostatic CRT (P31 Phosphor)", "sub": "CRT & Shielding", "mat": "Lead-Silicate Vacuum Glass + P31 Phosphor", "spec": "150mm Rectangular • 2kV Post-Deflection Accel", "base": [-0.092, 0.124, 0.02], "exp": [-0.14, 0.04, 0.06], "desc": "High-brightness 6-inch rectangular cathode-ray tube with internal P31 green phosphor, electrostatic Y & X plates, and 2kV PDA anode.", "note": "DANGER: Discharge 2kV side PDA anode button to chassis ground before removing CRT."},
	{"id": 23, "code": "CS41-CR-023", "name": "Permalloy Mu-Metal CRT Magnetic Shield Cone", "sub": "CRT & Shielding", "mat": "0.8mm Annealed Nickel-Iron Alloy", "spec": "78% Ni-Fe High-Permeability Magnetic Shield", "base": [-0.092, 0.124, 0.01], "exp": [-0.24, -0.03, 0.02], "desc": "Tapered rectangular-to-round magnetic shield enclosing CRT funnel and electron gun to eliminate 50/60Hz stray magnetic hum.", "note": "Handle carefully; mechanical impact degrades Mu-Metal permeability."},
	{"id": 25, "code": "CS41-CR-025", "name": "14-Pin B14G CRT Base Socket & Neck Clamp Ring", "sub": "CRT & Shielding", "mat": "Phenolic Socket PCB + Elastomer Neck Clamp", "spec": "14-Pin B14G High-Voltage CRT Base", "base": [-0.092, 0.124, -0.11], "exp": [-0.14, 0.02, -0.14], "desc": "Rear CRT neck clamp and 14-pin socket supplying 6.3V heater, -1.5kV cathode, G1 intensity, focus, and astigmatism potentials.", "note": "Verify 6.3V AC filament continuity across CRT pins 1 and 14."},
	{"id": 28, "code": "CS41-AT-028", "name": "CH1 & CH2 Precision Rotary Attenuator Modules", "sub": "Vertical & Timebase PCBs", "mat": "Ceramic Switch Wafers + Tin-Plated Shield Cans", "spec": "10-Step Frequency-Compensated 1M Ohm Dividers", "base": [0.090, 0.055, 0.115], "exp": [0.16, -0.02, 0.06], "desc": "Dual shielded rotary attenuators behind CH1/CH2 VOLTS/DIV dials with 1% metal-film dividers and trimmer capacitors.", "note": "Compensate step trimmers C104-C112 using a fast-rise 1kHz square wave."},
	{"id": 30, "code": "CS41-PC-030", "name": "Dual Vertical Preamp & ALT/CHOP PCB (X73-1850)", "sub": "Vertical & Timebase PCBs", "mat": "1.6mm FR-4 Green Solder-Mask PCB + Dual JFETs", "spec": "DC-20MHz (-3dB) • 17.5ns Rise Time • Dual JFET", "base": [0.115, 0.095, 0.01], "exp": [0.22, 0.02, 0.01], "desc": "Vertical preamplifier board housing matched low-noise JFET input buffers, cascode gain stages, 250kHz chopper, and Y-driver.", "note": "Check CH1/CH2 DC balance trimmers VR102 and VR202 after 15-min warm-up."},
	{"id": 31, "code": "CS41-DL-031", "name": "160ns Helical Coaxial Vertical Signal Delay Line", "sub": "Vertical & Timebase PCBs", "mat": "Coaxial Transmission Line Wound on ABS Bobbin", "spec": "160 ns Propagation Delay • 150 Ohm Impedance", "base": [0.065, 0.148, -0.03], "exp": [0.18, 0.09, -0.02], "desc": "Coaxial delay line delaying vertical deflection signal by 160ns relative to trigger pickoff so fast pulse rising edges display cleanly.", "note": "Inspect termination network R245/C245 if pulse leading edge shows overshoot."},
	{"id": 32, "code": "CS41-PC-032", "name": "Main Horizontal Sweep & Trigger PCB (X74-1420)", "sub": "Vertical & Timebase PCBs", "mat": "1.6mm FR-4 Green Solder-Mask PCB", "spec": "0.2us/div-0.5s/div • TV-F / TV-L Sync Separator", "base": [0.030, 0.165, 0.01], "exp": [0.04, 0.19, 0.01], "desc": "Main horizontal board housing Schmitt trigger comparator, TV-F/TV-L sync separator, linear sweep generator, and x10 magnifier.", "note": "Verify +/-12V rails before calibrating sweep timing trimmer VR301."},
	{"id": 36, "code": "CS41-PS-036", "name": "Shielded EI-Core Mains Power Transformer (MAX 30W)", "sub": "Power & HV Supply", "mat": "Silicon-Steel Laminations + Copper Flux Band", "spec": "100/120/220/230V 50/60Hz MAX 30W • Isolated Taps", "base": [-0.085, 0.055, -0.10], "exp": [-0.14, 0.02, -0.16], "desc": "Multi-tap laminated silicon-steel transformer rated at 30W max, supplying isolated 6.3V CRT heater, +/-12V, +140V, and HV windings.", "note": "Verify primary tap matches rear voltage selector drum (220V) before energizing."},
	{"id": 38, "code": "CS41-PC-038", "name": "Regulated LV Power & Z-Axis Blanking PCB (X68-1210)", "sub": "Power & HV Supply", "mat": "1.6mm FR-4 PCB + Linear Voltage Regulators", "spec": "+12V, -12V, +5V, +140V Regulated + Z-Axis Amp", "base": [0.035, 0.028, -0.02], "exp": [0.06, -0.01, -0.08], "desc": "Bottom-mounted PSU PCB housing bridge rectifiers, precision zener references, linear regulators, and Z.AXIS INPUT blanking amplifier.", "note": "Calibrate +12.00V reference trimmer VR601 first during full alignment."},
	{"id": 39, "code": "CS41-HV-039", "name": "High-Voltage -1.5kV / +2kV Converter PCB (X68-1215)", "sub": "Power & HV Supply", "mat": "High-Isolation Epoxy PCB + Ferrite Transformer", "spec": "35kHz Inverter • -1500V Cathode / +2000V PDA", "base": [-0.085, 0.032, 0.03], "exp": [-0.18, 0.01, 0.03], "desc": "High-frequency ferrite inverter generating -1.5kV CRT cathode potential and +2kV post-deflection anode acceleration voltage.", "note": "DANGER: Use only a calibrated 1000:1 high-voltage probe when testing HV outputs."},
	{"id": 43, "code": "CS41-EN-043", "name": "Perforated Steel Enclosure Shell & Top Warning Decal", "sub": "Chassis & Rear Enclosure", "mat": "1.0mm Light-Grey Steel w/ Dual Vent Grids", "spec": "Dual Rear Perforated Cooling Arrays • Top Decal", "base": [0.0, 0.105, 0.0], "exp": [0.0, 0.25, -0.02], "desc": "U-shaped light-grey painted steel wrap-around cover with twin rear perforated cooling hole arrays and top safety warning decal.", "note": "Remove rear and side Phillips screws to lift shell upward off chassis."},
	{"id": 44, "code": "CS41-EN-044", "name": "Top Molded Strap Carrying Handle & Chrome End-Caps", "sub": "Chassis & Rear Enclosure", "mat": "Reinforced Grey Vinyl Strap + Chrome End-Caps", "spec": "Top-Mounted Folding Strap Handle w/ Screws", "base": [0.0, 0.205, 0.01], "exp": [0.0, 0.32, 0.01], "desc": "Top-mounted grey flexible carrying strap handle secured by two rectangular chrome-plated end brackets and Phillips screws.", "note": "Inspect end-cap mounting screws before lifting oscilloscope by handle."},
	{"id": 47, "code": "CS41-RP-047", "name": "Black Anodized Rear Panel (KENWOOD TMI CORP.)", "sub": "Chassis & Rear Enclosure", "mat": "1.5mm Black Anodized Aluminum w/ Silkscreen", "spec": "SER. 6090036 • 50/60Hz MAX 30W • MADE IN CHINA", "base": [0.0, 0.105, -0.178], "exp": [0.0, 0.0, -0.18], "desc": "Matte black anodized rear panel with white silkscreened CH1 OUTPUT, Z.AXIS INPUT, WARNING block, Voltage/Fuse table, and Serial 6090036.", "note": "Verify protective grounding screw continuity (<0.1 Ohm) to chassis."},
	{"id": 51, "code": "CS41-RP-051", "name": "Four Ribbed Grey Corner Cord-Wrap Bumper Feet (4x)", "sub": "Chassis & Rear Enclosure", "mat": "Molded Grey Santoprene / Nylon Finned Bumpers", "spec": "4x Multi-Fin Corner Bumpers & AC Cord Cleats", "base": [0.0, 0.105, -0.184], "exp": [0.0, 0.0, -0.25], "desc": "Four multi-fin ribbed grey corner bumper feet mounted on the rear corners of the KENWOOD CS-4125A to protect rear BNCs and wrap AC cord.", "note": "Secured by recessed corner machine screws into rear chassis bosses."}
]

const CONNECTIONS: Dictionary = {
	12: {"prev": [], "next": [28, 30]},
	15: {"prev": [], "next": [28, 30]},
	18: {"prev": [], "next": [32]},
	28: {"prev": [12, 15], "next": [30]},
	30: {"prev": [28, 38], "next": [31, 32, 22]},
	31: {"prev": [30], "next": [22]},
	32: {"prev": [30, 18, 38], "next": [22]},
	22: {"prev": [30, 31, 32, 25, 39], "next": [2]},
	2:  {"prev": [22], "next": [1]},
	1:  {"prev": [2, 3], "next": []},
	3:  {"prev": [], "next": [1]},
	23: {"prev": [], "next": [22]},
	25: {"prev": [36, 39], "next": [22]},
	36: {"prev": [47], "next": [38, 39, 25]},
	38: {"prev": [36], "next": [30, 32, 39]},
	39: {"prev": [36, 38], "next": [25, 22]},
	43: {"prev": [], "next": [44]},
	44: {"prev": [43], "next": []},
	47: {"prev": [], "next": [36, 51]},
	51: {"prev": [47], "next": []}
}

static func get_part(pid: int) -> Dictionary:
	for p in PARTS:
		if int(p["id"]) == pid:
			return p
	return {}

static func get_flow(pid: int) -> Dictionary:
	return CONNECTIONS.get(pid, {"prev": [], "next": []})
