; ==========================================================
;  G-code demo at LPBF scale - three layers of Ti6Al4V
;  The pattern of the G-code demo (examples/gcode-demo), scaled by 0.1
;  onto a 1 x 1 mm powder bed, with the process of the paper:
;    P = 116 W, v = 464 mm/s (F27840 mm/min), layer 50 um
;  Commands used:
;    G0  rapid move        G1  linear move
;    G2  CW arc            G3  CCW arc
;    G4  dwell             G90 absolute coords
;    G91 relative coords   G92 set position
;    M104 nozzle temp      M106/M107 source on/off
;    M140 bed temp         M149 temp units
;    plus representative acknowledged-but-skipped commands
;  Units: mm, s (F in mm/min, temperatures in K). M106 without S uses
;  processStrategy.power; an S value is the power in the unit system of
;  the input (mW for mm, s, tonne, N): S1.16e5 = 116 W.
; ==========================================================

; --- Machine startup (skipped by simulator) ---------------
M17                ; Enable all steppers          (skip)
M115               ; Report firmware info         (skip)
G28                ; Home all axes
M114               ; Report current position      (skip)

; --- Unit / temperature setup -------------------------------
G90                ; Use absolute coordinates
G21                ; Set units to millimeters
M149 K             ; Set temperature to Kelvin
M140 S383.0        ; Bed temperature 383 K (thermalBoundaryConditions.bedTemperature wins if set)
M190 S383.0        ; Wait for bed (set only, wait skipped)
M104 S1500.0       ; Nozzle/source temperature (read, no effect in the bed-based model)

; --- Motion-planning limits (skipped by simulator) ---------
M201 X1000 Y1000 Z200      ; Max acceleration     (skip)
M203 X5000 Y5000 Z20       ; Max feedrates        (skip)
M220 S100                  ; Feedrate 100 %       (skip)

; ==========================================================
;  Layer 1 - Rectangle using straight lines (perimeter 2.4 mm)
;  Exercises: G0 (rapid travel), G1 (linear move),
;             M106/M107 (source on/off)
; ==========================================================

G1 Z0.05 F300000   ; First layer: powder layer of 50 um is spread

; Rapid move to start corner (galvo jump, 5000 mm/s)
G0 X0.2 Y0.2 F300000

M106               ; Source ON (power from processStrategy)

; Trace rectangle (0.2,0.2) -> (0.8,0.2) -> (0.8,0.8) -> (0.2,0.8) -> (0.2,0.2)
G1 X0.8 Y0.2 F27840 ; Bottom edge  ->
G1 X0.8 Y0.8 F27840 ; Right edge   ^
G1 X0.2 Y0.8 F27840 ; Top edge     <-
G1 X0.2 Y0.2 F27840 ; Left edge    v

M107               ; Source OFF

; ==========================================================
;  Layer 2 - Full circle using arcs (radius 0.25 mm)
;  Exercises: G3 (CCW arc, I/J), G4 (dwell)
; ==========================================================

; --- Between-layer commands (skipped by simulator) ---------
M73 P33            ; Progress 33 %                (skip)
M117 Layer 2       ; Display message              (skip)

G1 Z0.10 F300000   ; Second layer
G4 P25             ; Dwell 25 ms (recoating, cooling between layers)

G0 X0.5 Y0.25 F300000

M106               ; Source ON (power from processStrategy)

; Full circle: center (0.5,0.5), radius 0.25, two CCW half-circles
G3 X0.5 Y0.75 I0 J0.25 F27840   ; First half:  (0.5,0.25) -> (0.5,0.75)
G3 X0.5 Y0.25 I0 J-0.25 F27840  ; Second half: (0.5,0.75) -> (0.5,0.25)

M107               ; Source OFF

; ==========================================================
;  Layer 3 - Mixed pattern: lines, arcs, dwell, G91, G92
;  Exercises: G92 (set position), G91/G90 (relative/absolute),
;             G2 (CW arc), G3 (CCW arc), G4 (dwell mid-pattern),
;             M106 with S (power from the G-code)
; ==========================================================

; --- Between-layer commands (skipped by simulator) ---------
M73 P66            ; Progress 66 %                (skip)
M117 Layer 3       ; Display message              (skip)

G1 Z0.15 F300000   ; Third layer
G4 P25             ; Dwell 25 ms

; --- G92 demo: set the source position to (0,0) --------------
; In Dawn, G92 moves the source to (0, 0) (source off, no heat input);
; unlike on a printer, the coordinate system is not shifted, so all
; coordinates below are positions on the build plate.
G92 X0.0 Y0.0      ; Source now at (0, 0)

G0 X0.1 Y0.5 F300000

M106 S1.16e5       ; Source ON, power from the G-code: 1.16e5 mW = 116 W

; Two straight segments forming an L-shape
G1 X0.5 Y0.5 F27840 ; Horizontal segment ->
G1 X0.5 Y0.9 F27840 ; Vertical segment   ^

; Dwell with source on (heat accumulation at the corner): 0.1 ms, about
; 0.6 times the time the spot needs to pass a point (0.08 mm / 464 mm/s)
G4 P0.1

; CW quarter-arc (G2 demo): (0.5,0.9) -> (0.6,0.8), center (0.5,0.8)
G2 X0.6 Y0.8 I0 J-0.1 F27840

G1 X0.9 Y0.8 F27840 ; Horizontal segment ->

; --- G91 demo: one relative move -----------------------
G91                ; Switch to relative positioning
G1 Y-0.3 F27840    ; Move down 0.3 mm relative (now at 0.9,0.5)
G90                ; Back to absolute positioning

; CCW quarter-arc (G3 demo): (0.9,0.5) -> (0.8,0.6), center (0.8,0.5)
G3 X0.8 Y0.6 I-0.1 J0 F27840

; Close the pattern with a straight line back to the start
G1 X0.1 Y0.5 F27840

M107               ; Source OFF

; ==========================================================
;  End of Process: cooling
; ==========================================================

G4 P50             ; Cooling 50 ms, ends at t = 114.04 ms (G-code file: solv.endTime;
                   ; NDJSON: the "terminate" action after the last command)

; --- End-of-print commands (skipped by simulator) ----------
M400               ; Wait for all moves           (skip)
M73 P100           ; Progress 100 %               (skip)
M117 Print complete ; Display message             (skip)

M140 S0            ; Turn off bed heater (S0 is ignored)
M84                ; Disable steppers             (skip)
