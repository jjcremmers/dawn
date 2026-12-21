; ==========================================================
;  L-shape 10-layer LPBF (Laser Powder Bed Fusion) Process
;  Units: mm, s, N (temperatures in K)
;  M106 without S: the source power is processStrategy.power of the input file.
;  @ Isabelle Noll
; ==========================================================

G28                ; home all axes
G90                ; use absolute coordinates
G21                ; set units to millimeters
M149 K             ; set temperature to K
M140 S353.15       ; Set bed temperature to 353.15 K (≈ 80 °C)

; ==========================================================
;  Layer 1
; ==========================================================
G1 F150             ; Set travel speed (mm/min)
G1 Z0.5             ; Move to first layer height (0.5 mm)

; Move to the starting position
G1 X2.5 Y2.5        ; Start at (X2.5, Y2.5)

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100  ; Scan horizontally (to X7.5, Y2.5)
G1 X7.5 Y7.5 F100  ; Scan vertically (to X7.5, Y7.5)

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  Layer 2
; ==========================================================
G1 F150             ; Set travel speed
G1 Z1.0             ; Move to second layer (height 1.0 mm)

G4 P2500            ; Dwell 2500 ms (2.5 s) to allow cooling

; Move to starting position for second layer
G1 X2.5 Y2.5

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape) (Layer 2)
G1 X7.5 Y2.5 F100  ; Scan horizontally
G1 X7.5 Y7.5 F100  ; Scan vertically

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  Layer 3
; ==========================================================
G1 F150             ; Set travel speed
G1 Z1.5             ; Move to third layer (height 1.5 mm)

G4 P2500            ; Dwell to allow cooling

; Move to starting position for third layer
G1 X2.5 Y2.5

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100  ; Scan horizontally
G1 X7.5 Y7.5 F100  ; Scan vertically

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  Layer 4
; ==========================================================
G1 F150             ; Set travel speed
G1 Z2.0             ; Move to fourth layer (height 2.0 mm)

G4 P2500            ; Dwell to allow cooling

; Move to starting position for fourth layer
G1 X2.5 Y2.5

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100  ; Scan horizontally
G1 X7.5 Y7.5 F100  ; Scan vertically

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  Layer 5
; ==========================================================
G1 F150             ; Set travel speed
G1 Z2.5             ; Move to fifth layer (height 2.5 mm)

G4 P2500            ; Dwell to allow cooling

; Move to starting position for fifth layer
G1 X2.5 Y2.5

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100  ; Scan horizontally
G1 X7.5 Y7.5 F100  ; Scan vertically

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  Layer 6
; ==========================================================
G1 F150             ; Set travel speed
G1 Z3.0             ; Move to sixth layer (height 3.0 mm)

G4 P2500            ; Dwell to allow cooling

; Move to starting position for sixth layer
G1 X2.5 Y2.5

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100  ; Scan horizontally
G1 X7.5 Y7.5 F100  ; Scan vertically

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  Layer 7
; ==========================================================
G1 F150             ; Set travel speed
G1 Z3.5             ; Move to seventh layer (height 3.5 mm)

G4 P2500            ; Dwell to allow cooling

; Move to starting position for seventh layer
G1 X2.5 Y2.5

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100  ; Scan horizontally
G1 X7.5 Y7.5 F100  ; Scan vertically

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  Layer 8
; ==========================================================
G1 F150             ; Set travel speed
G1 Z4.0             ; Move to eighth layer (height 4.0 mm)

G4 P2500            ; Dwell to allow cooling

; Move to starting position for eighth layer
G1 X2.5 Y2.5

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100  ; Scan horizontally
G1 X7.5 Y7.5 F100  ; Scan vertically

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  Layer 9
; ==========================================================
G1 F150             ; Set travel speed
G1 Z4.5             ; Move to ninth layer (height 4.5 mm)

G4 P2500            ; Dwell to allow cooling

; Move to starting position for ninth layer
G1 X2.5 Y2.5

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100  ; Scan horizontally
G1 X7.5 Y7.5 F100  ; Scan vertically

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  Layer 10
; ==========================================================
G1 F150             ; Set travel speed
G1 Z5.0             ; Move to tenth layer (height 5.0 mm)

G4 P2500            ; Dwell to allow cooling

; Move to starting position for tenth layer
G1 X2.5 Y2.5

; Activate laser
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)

; Scan path (L-shape)
G1 X7.5 Y2.5 F100  ; Scan horizontally
G1 X7.5 Y7.5 F100  ; Scan vertically

; Deactivate laser
M107                ; Turn laser OFF

; ==========================================================
;  End of Process
; ==========================================================
