# bin2gray

二进制转格雷码，组合逻辑：`gray = bin ^ (bin >> 1)`。

`gray_sync` 里用的是 `wls_math_pkg` 里同名函数；本模块是可单独例化的转换器。
