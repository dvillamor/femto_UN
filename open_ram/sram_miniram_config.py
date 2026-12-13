# Configuración OpenRAM de la mini RAM (variables .data/.bss):
# 16 palabras x 32 bits, 1 puerto RW, escritura por byte, sky130A.
# Compilar con `make ram miniram` (raiz del repo, podman; antes una vez `make ram-setup`).

word_size      = 32
num_words      = 16
write_size     = 8        # escritura por byte -> wmask0[3:0]
# Con 16 palabras solo se puede generar words_per_row = 1: con 2 u 4 quedan menos de 16 filas y el
# decodificador jerarquico de OpenRAM falla ("Not enough rows"). Genera 309.6 x 154.65 um.
words_per_row  = 1
num_rw_ports   = 1
num_r_ports    = 0
num_w_ports    = 0
# Según la documentación del curso, la 32x32 1RW exige columna de reserva
# (din0/dout0 de 33 bits y spare_wen0). Si el generador la rechaza o no la crea,
# ajustar blackbox, wrapper y modelo.
num_spare_cols = 1

# "sky130" es el modulo de OpenRAM (openram/technology/sky130) y trabaja sobre el PDK sky130A de
# Tiny Tapeout (PDK=sky130A en el Makefile). No existe un modulo "sky130A".
tech_name      = "sky130"
use_nix        = False
nominal_corner_only = True
analytical_delay    = True
route_supplies      = "ring"
check_lvsdrc        = True

output_name = "sky130_sram_miniram_32x32"
output_path = "macro_sky130_sram_miniram_32x32"
