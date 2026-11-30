// -----------------------------------------------------------------------------
// wls_gray_pkg — Binary ↔ Gray（全库共享）
// 调用：bin2gray(extended_bin) 或对 [W-1:0] 自展宽；gray2bin(gray, w) 再取 [W-1:0]
// -----------------------------------------------------------------------------

`ifndef WLS_MATH_PKG_SV
`define WLS_MATH_PKG_SV

package wls_math_pkg;

    // 二进制码转格雷码
    function automatic logic [W-1:0] bin2gray #(
            parameter int W = 1
        )(
            input logic [W-1:0] bin
        );
        return bin ^ (bin >> 1);
    endfunction
    // 格雷码转二进制码
    function automatic logic [W-1:0] gray2bin #(
            parameter int W = 1
        )(
            input logic [W-1:0] gray
        );
        logic [W-1:0] bin;
        bin      = '0;
        bin[W-1] = gray[W-1];
        for (int i = W - 2; i >= 0; i--) begin
            bin[i] = bin[i + 1] ^ gray[i];
        end
        return bin;
    endfunction

endpackage : wls_math_pkg
`endif