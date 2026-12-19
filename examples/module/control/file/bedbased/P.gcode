; ----------------------------------------------------------
; Letter P path for file-based control example
; Units: mm
; M106 without S: the source power is processStrategy.power of the input file.
; ----------------------------------------------------------

G28
G90
G21
M149 K
M140 S353.15

; Layer start
G1 F900
G1 Z0.5

; -----------------
; Letter: P
; -----------------
G1 X4.0 Y2.0 F900
M106           ; Turn laser ON (no S: power = processStrategy.power of the input)
G1 X4.0 Y8.0 F240
G1 X5.4 Y8.0 F240
G1 X6.0 Y7.3 F240
G1 X6.0 Y6.2 F240
G1 X5.4 Y5.5 F240
G1 X4.0 Y5.5 F240
M107

G4 P500
