// femto_regfile.v
// Banco de registros de FemtoRV32 (32 x 32 bits) en FLIP-FLOPS (antes: macro OpenRAM
// sky130_sram_32x32_1rw1r en femto_regfile_sram.v). Dos puertos de lectura (rs1, rs2) y uno de
// escritura (rd).
//
// Interfaz y protocolo idénticos a los del banco con SRAM, para que el núcleo no cambie:
//   lectura : rd_en=1 con rd_addr1 / rd_addr2 en el ciclo N -> rd_data1 / rd_data2
//             válidos en el ciclo N+1 (las direcciones se registran en el flanco que cierra N;
//             el dato se captura en el flanco que cierra N+1).
//             A diferencia de la SRAM, el dato NO pasa a X al terminar el ciclo: se mantiene
//             hasta la siguiente lectura (o hasta que se escriba ese registro).
//   escritura: wr_en=1 en el ciclo N -> mem[wr_addr] <= wr_data en el flanco que cierra N
//             (el registro cambia en N+1).
//
// Las direcciones de lectura se guardan en 10 flip-flops (con enable rd_en) y los datos salen
// por lectura combinacional del arreglo: no hacen falta 64 flip-flops de salida (el núcleo ya
// captura rs1/rs2 en READ_REGS).
//
// x0 no lo gestiona este módulo: el núcleo no escribe en x0 (rf_wr_en) y lo lee como 0
// (rs1_zero / rs2_zero). Se conserva la entrada mem[0] para mantener los 32 índices.
//
// Sin reset: el arreglo no se inicializa (como la SRAM); un reset síncrono sobre 1024
// flip-flops costaría área. En simulación (BENCH) se pone a 0, como hacía el banco original.

module femto_regfile (
    input  wire        clk,
    input  wire        rd_en,
    input  wire [4:0]  rd_addr1,
    output wire [31:0] rd_data1,
    input  wire [4:0]  rd_addr2,
    output wire [31:0] rd_data2,
    input  wire        wr_en,
    input  wire [4:0]  wr_addr,
    input  wire [31:0] wr_data
);

    reg [31:0] mem [0:31];

    reg [4:0] rd_addr1_q;
    reg [4:0] rd_addr2_q;

    always @(posedge clk) begin
        if (rd_en) begin
            rd_addr1_q <= rd_addr1;
            rd_addr2_q <= rd_addr2;
        end
        if (wr_en)
            mem[wr_addr] <= wr_data;
    end

    assign rd_data1 = mem[rd_addr1_q];
    assign rd_data2 = mem[rd_addr2_q];

`ifdef BENCH
    // Simulación: se ponen a 0 los 32 registros, como hacía el initial del banco original.
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            mem[i] = 0;
    end
`endif

endmodule
