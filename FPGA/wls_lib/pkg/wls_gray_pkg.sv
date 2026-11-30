// -----------------------------------------------------------------------------
// wls_gray_pkg — Binary ↔ Gray（全库共享）
// 调用：bin2gray(extended_bin) 或对 [W-1:0] 自展宽；gray2bin(gray, w) 再取 [W-1:0]
// -----------------------------------------------------------------------------

`ifndef WLS_GRAY_PKG_SV
`define WLS_GRAY_PKG_SV

package wls_gray_pkg;

    parameter int WLS_GRAY_MAX_W = 32;

    function automatic logic [WLS_GRAY_MAX_W-1:0] bin2gray (
            input logic [WLS_GRAY_MAX_W-1:0] bin
        );
        return bin ^ (bin >> 1);
    endfunction

    function automatic logic [WLS_GRAY_MAX_W-1:0] gray2bin (
            input logic [WLS_GRAY_MAX_W-1:0] gray,
            input int unsigned              w
        );
        logic [WLS_GRAY_MAX_W-1:0] bin;
        bin      = '0;
        bin[w-1] = gray[w-1];
        for (int i = w - 2; i >= 0; i--) begin
            bin[i] = bin[i + 1] ^ gray[i];
        end
        return bin;
    endfunction

endpackage : wls_gray_pkg

`endif