; ----------------------------------------------------------------
; FFF G-code demo writing "DAWN" with arc segments (2 layers)
; Units: mm
; ----------------------------------------------------------------

G21            ; units in millimeters
G90            ; absolute positioning
G28            ; home
Q2 S0.4        ; spot size (mm)
Q3 20000       ; source power

; ----------------------------------------------------------------
; Layer 1 (Z = 0.4)
; ----------------------------------------------------------------
G1 X0.8 Y2.2 Z0.4 F900

; D (rounded side with arc)
G0 X0.8 Y2.2 F900
M101
G1 X0.8 Y7.8 F300
G1 X1.6 Y7.8 F300
G2 X1.6 Y2.2 I0.0 J-2.8 F300
G1 X0.8 Y2.2 F300
M103

; A (rounded top with arc)
G0 X3.0 Y2.2 F900
M101
G1 X3.6 Y6.8 F300
G2 X4.2 Y6.8 I0.3 J-0.3 F300
G1 X4.8 Y2.2 F300
M103
G0 X3.4 Y4.8 F900
M101
G1 X4.4 Y4.8 F300
M103

; W (rounded valleys with arcs)
G0 X5.2 Y7.8 F900
M101
G1 X5.5 Y2.8 F300
G3 X5.9 Y2.8 I0.2 J-0.2 F300
G1 X6.2 Y5.2 F300
G1 X6.5 Y2.8 F300
G3 X6.9 Y2.8 I0.2 J-0.2 F300
G1 X7.2 Y7.8 F300
M103

; N (rounded transition at lower-right with arc)
G0 X7.8 Y2.2 F900
M101
G1 X7.8 Y7.8 F300
G1 X9.2 Y2.6 F300
G2 X9.2 Y2.2 I-0.2 J-0.2 F300
G1 X9.2 Y7.8 F300
M103

G4 P500
Q1

; ----------------------------------------------------------------
; Layer 2 (Z = 0.8)
; ----------------------------------------------------------------
G1 X0.8 Y2.2 Z0.8 F900

; D
G0 X0.8 Y2.2 F900
M101
G1 X0.8 Y7.8 F300
G1 X1.6 Y7.8 F300
G2 X1.6 Y2.2 I0.0 J-2.8 F300
G1 X0.8 Y2.2 F300
M103

; A
G0 X3.0 Y2.2 F900
M101
G1 X3.6 Y6.8 F300
G2 X4.2 Y6.8 I0.3 J-0.3 F300
G1 X4.8 Y2.2 F300
M103
G0 X3.4 Y4.8 F900
M101
G1 X4.4 Y4.8 F300
M103

; W
G0 X5.2 Y7.8 F900
M101
G1 X5.5 Y2.8 F300
G3 X5.9 Y2.8 I0.2 J-0.2 F300
G1 X6.2 Y5.2 F300
G1 X6.5 Y2.8 F300
G3 X6.9 Y2.8 I0.2 J-0.2 F300
G1 X7.2 Y7.8 F300
M103

; N
G0 X7.8 Y2.2 F900
M101
G1 X7.8 Y7.8 F300
G1 X9.2 Y2.6 F300
G2 X9.2 Y2.2 I-0.2 J-0.2 F300
G1 X9.2 Y7.8 F300
M103

G4 P500
M0
