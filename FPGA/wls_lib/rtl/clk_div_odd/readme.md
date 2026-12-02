# clk_div_odd

奇数分频，占空比约 50%。`DIV` 为 **≥ 3 的奇数**，默认 5。

上升沿计数得到高电平 `(DIV-1)/2` 个输入周期的 `clk_pos`，下降沿把该波形再延半拍，`clk_out = clk_pos | clk_neg`。
