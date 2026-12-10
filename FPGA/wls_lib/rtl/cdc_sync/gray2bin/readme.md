# gray2bin

格雷码转二进制，组合逻辑。最高位直接相等，其余位 `bin[i] = bin[i+1] ^ gray[i]`。

`gray_sync` 里用的是 `wls_math_pkg` 里同名函数；本模块是可单独例化的转换器。
