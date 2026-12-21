; -------------------------------------------------------------
; FFF G-code demo writing "DAWN" (2 layers)
; Commands: G0/G1/G4/G28/G90/G91/G21, M101/M103
; Units: mm
; -------------------------------------------------------------

G21            ; units in millimeters
G90            ; absolute positioning
G28            ; home
M149 C         ; temperature units in Celsius
M104 S230      ; nozzle target temperature [C]
M140 S60       ; bed target temperature [C]
; Feedrate controls effective bead width in this example:
; lower F = thicker, higher F = thinner

; -------------------------------------------------------------
; Layer 1 (Z = 0.2 mm)
; -------------------------------------------------------------
G1 X1.6 Y4.4 Z0.2 F1200

; D
M101
G1 X1.6 Y15.6 F1200
G1 X3.8 Y15.6 F3000
G1 X4.4 Y15.0 F1800
G1 X4.4 Y5.0 F1200
G1 X3.8 Y4.4 F3000
G1 X1.6 Y4.4 F1800
M103

; A
G0 X6.0 Y4.4 F6000
M101
G1 X7.6 Y15.6 F1200
G1 X9.2 Y4.4 F3000
M103
G0 X6.6 Y9.8 F6000
M101
G1 X8.6 Y9.8 F1800
M103

; W
G0 X10.0 Y15.6 F6000
M101
G1 X10.8 Y4.4 F1200
G1 X11.8 Y10.2 F3000
G1 X12.6 Y4.4 F1800
G1 X13.6 Y15.6 F3000
M103

; N
G0 X14.4 Y4.4 F6000
M101
G1 X14.4 Y15.6 F1200
G1 X18.0 Y4.4 F3000
G1 X18.0 Y15.6 F1800
M103

G4 P250

; -------------------------------------------------------------
; Layer 2 (Z = 0.4 mm)
; -------------------------------------------------------------
G1 X1.6 Y4.4 Z0.4 F3000

; D
M101
G1 X1.6 Y15.6 F1200
G1 X3.8 Y15.6 F3000
G1 X4.4 Y15.0 F1800
G1 X4.4 Y5.0 F1200
G1 X3.8 Y4.4 F3000
G1 X1.6 Y4.4 F1800
M103

; A
G0 X6.0 Y4.4 F6000
M101
G1 X7.6 Y15.6 F1200
G1 X9.2 Y4.4 F3000
M103
G0 X6.6 Y9.8 F6000
M101
G1 X8.6 Y9.8 F1800
M103

; W
G0 X10.0 Y15.6 F6000
M101
G1 X10.8 Y4.4 F1200
G1 X11.8 Y10.2 F3000
G1 X12.6 Y4.4 F1800
G1 X13.6 Y15.6 F3000
M103

; N
G0 X14.4 Y4.4 F6000
M101
G1 X14.4 Y15.6 F1200
G1 X18.0 Y4.4 F3000
G1 X18.0 Y15.6 F1800
M103

G4 P250
M0
