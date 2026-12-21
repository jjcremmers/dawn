; ==========================================================
;  L-shape 2-layer LPBF (Laser Powder Bed Fusion) Process
;  Units: mm, s, N (temperatures in K)
;  M106 without S: the source power is processStrategy.power of the input file.
;  @ Isabelle Noll 
; ==========================================================

G28                ; home all axes
G90                ; use absolute coordinates
G21                ; set units to millimeters
M149 K	    	   ; set temperature to K
M140 S353.15       ; Set bed temperature to 353.15 K (≈ 80 °C)

; ==========================================================
;  Layer 1
; ==========================================================
; Start of first single-line scan in LPBF process

G1 F150              ; Set travel speed (mm/min)
G1 Z0.5              ; Move to first layer height (0.5 mm) = Addition of layer

; Move to the starting position
G1 X2.5 Y2.5         ; Start at (X2.5, Y2.5)

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100     ; Scan horizontally (to X7.5, Y2.5)
G1 X7.5 Y7.5 F100     ; Scan vertically (to X7.5, Y7.5)

; Deactivate laser
M107               ; Turn laser OFF

; ==========================================================
;  Layer 2
; ==========================================================
G1 F150             ; Set travel speed
G1 Z1.0             ; Move to second layer (height 1.0 mm)

G4 P2500            ; Dwell 2500 ms (2.5 s) to allow cooling (use 'S' for seconds)

; Move to starting position for second layer
G1 X2.5 Y2.5       

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Sacn path (L-shape) (Layer 2)
G1 X7.5 Y2.5 F100   ; Scan horizontally
G1 X7.5 Y7.5 F100   ; Scan vertically

;Deactivate laser 
M107                ; Turn laser OFF       

G4 S25            ; Dwell 25S to allow cooling (use 'S' for seconds, 'P' for miliseconds)



; ==========================================================
;  End of Process
; ==========================================================
