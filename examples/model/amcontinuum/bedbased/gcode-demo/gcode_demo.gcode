; ==========================================================
;  G-Code Demo - General example exercising common commands:
;    G0  rapid move        G1  linear move
;    G2  CW arc            G3  CCW arc
;    G4  dwell             G90 absolute coords
;    G91 relative coords   G92 set position
;    M104 nozzle temp      M106/M107 source on/off
;    M140 bed temp         M149 temp units
;    Plus representative acknowledged-but-skipped commands
;  Units: mm, s, N (temperatures in K); M106 without S uses the
;  power of processStrategy (an S value is taken as the power in the
;  unit system of the input, mW for mm, s, N)
; ==========================================================

; --- Machine startup (skipped by simulator) ---------------
M17                ; Enable all steppers          (skip)
M115               ; Report firmware info         (skip)
G28                ; Home all axes
G29                ; Auto bed leveling            (skip)
M420 S1            ; Enable bed leveling          (skip)
M114               ; Report current position      (skip)

; --- Unit / temperature setup -------------------------------
G90                ; Use absolute coordinates
G21                ; Set units to millimeters
M149 K             ; Set temperature to Kelvin
M140 S353.15       ; Set bed temperature to 353.15 K
M190 S353.15       ; Wait for bed (set only, wait skipped)
M104 S1500.0       ; Set nozzle/source temperature (K)

; --- Motion-planning limits (skipped by simulator) ---------
M201 X1000 Y1000 Z200 E5000  ; Max acceleration   (skip)
M203 X200  Y200  Z20  E30    ; Max feedrates      (skip)
M204 P500  R1000 T1000       ; Default accelerations (skip)
M205 X20 Y20 Z0              ; Jerk limits         (skip)
M220 S100                    ; Feedrate 100 %      (skip)
M221 S100                    ; Flow 100 %          (skip)

; ==========================================================
;  Layer 1 - Rectangle using straight lines
;  Exercises: G0 (rapid travel), G1 (linear move),
;             M106/M107 (source on/off)
; ==========================================================

G1 F150            ; Set travel speed (mm/min)
G1 Z0.5            ; Move to first layer height

; Rapid move to start corner (G0 demo)
G0 X2.0 Y2.0 F200

; Activate source
M106               ; Source ON (power from processStrategy)

; Trace rectangle (2,2) -> (8,2) -> (8,8) -> (2,8) -> (2,2)
G1 X8.0 Y2.0 F100 ; Bottom edge  ->
G1 X8.0 Y8.0 F100 ; Right edge   ^
G1 X2.0 Y8.0 F100 ; Top edge     <-
G1 X2.0 Y2.0 F100 ; Left edge    v

; Deactivate source
M107               ; Source OFF

; ==========================================================
;  Layer 2 - Full circle using arcs
;  Exercises: G3 (CCW arc, I/J), G4 (dwell)
; ==========================================================

; --- Between-layer commands (skipped by simulator) ---------
G10                ; Retract filament             (skip)
M73 P33            ; Progress 33 %                (skip)
M105               ; Report temperatures          (skip)
M117 Layer 2       ; Display message              (skip)

G1 F150            ; Set travel speed
G1 Z1.0            ; Move to second layer

G11                ; Unretract filament           (skip)
G4 P1000           ; Dwell 1000 ms (cooling between layers)

; Travel to circle start position
G0 X5.0 Y2.5 F200

; Activate source
M106               ; Source ON (power from processStrategy)

; Full circle: center (5,5), radius 2.5
; Two CCW half-circles (G3 demo)
G3 X5.0 Y7.5 I0 J2.5 F100   ; First half:  (5,2.5) -> (5,7.5)
G3 X5.0 Y2.5 I0 J-2.5 F100  ; Second half: (5,7.5) -> (5,2.5)

; Deactivate source
M107               ; Source OFF

; ==========================================================
;  Layer 3 - Mixed pattern: lines, arcs, dwell, G91, G92
;  Exercises: G92 (set position), G91/G90 (relative/absolute),
;             G2 (CW arc), G3 (CCW arc), G4 (dwell mid-pattern)
; ==========================================================

; --- Between-layer commands (skipped by simulator) ---------
G10                ; Retract                      (skip)
M73 P66            ; Progress 66 %                (skip)
M117 Layer 3       ; Display message              (skip)

G1 F150
G1 Z1.5

G11                ; Unretract                    (skip)
G4 P500            ; Short dwell

; --- G92 demo: set the source position to (0,0) --------------
; After the circle layer the source is at (5, 2.5). In Dawn, G92 moves
; the source to (0, 0) (source off, no heat input); unlike on a printer,
; the coordinate system is not shifted, so all coordinates below are
; positions on the build plate.
G92 X0.0 Y0.0     ; Source now at (0, 0)

; Travel to pattern start
G0 X1.0 Y5.0 F200

; Activate source
M106               ; Source ON (power from processStrategy)

; Two straight segments forming an L-shape
G1 X5.0 Y5.0 F100 ; Horizontal segment ->
G1 X5.0 Y9.0 F100 ; Vertical segment   ^

; Dwell with source on (models local heat accumulation)
G4 P500            ; 500 ms dwell at corner

; CW quarter-arc (G2 demo)
; From (5,9) to (6,8).  Center = (5,8): I=0, J=-1, radius=1
; Sweeps from angle +90 deg to 0 deg (quarter circle CW)
G2 X6.0 Y8.0 I0 J-1.0 F100

; Short straight segment
G1 X9.0 Y8.0 F100 ; Horizontal segment ->

; --- G91 demo: one relative move -----------------------
G91                ; Switch to relative positioning
G1 Y-3.0 F100     ; Move down 3 mm relative (now at 9,5)
G90                ; Back to absolute positioning

; CCW quarter-arc (G3 demo)
; From (9,5) to (8,6).  Center = (8,5): I=-1, J=0, radius=1
; Sweeps from angle 0 deg to +90 deg (quarter circle CCW)
G3 X8.0 Y6.0 I-1 J0 F100

; Close the pattern with a straight line back to start
G1 X1.0 Y5.0 F100

; Deactivate source
M107               ; Source OFF

; ==========================================================
;  End of Process
; ==========================================================

; --- End-of-print commands (skipped by simulator) ----------
M400               ; Wait for all moves           (skip)
M73 P100           ; Progress 100 %               (skip)
M117 Print complete ; Display message             (skip)

G0 X0 Y0 F200      ; Return to home position
M140 S0            ; Turn off bed heater
M84                ; Disable steppers             (skip)
M18                ; Disable steppers (alt)       (skip)
