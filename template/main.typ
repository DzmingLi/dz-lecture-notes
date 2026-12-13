#import "@local/dz-lecture-notes:0.1.0": style, title-page, chapter-contents

#set document(title: [计算机系统讲义], author: "作者姓名")
#set text(lang: "zh")
#set page(paper: "us-letter")
#show: style

#title-page()

= 信息的表示

#chapter-contents()

== 无符号整数

计算机用固定长度的二进制位串保存整数。对于 $n$ 位无符号整数，可以表示的数值从 $0$ 到 $2^n - 1$。这里的位宽包括所有数位。#footnote[位宽由数据类型或指令决定。]

=== 按位权展开

设第 $i$ 位为 $b_i$，其位权是 $2^i$。整个数值可写为

$ sum_(i = 0)^(n - 1) b_i 2^i $ <binary-value>

例如，按#link(<binary-value>)[上式]计算，四位二进制数 $1011$ 对应的十进制数是 $8 + 2 + 1 = 11$。

#pagebreak()

== 有符号整数

同一串二进制位可以有不同的解释。在补码（two's complement）中，最高位的位权为 $-2^(n - 1)$，其余位权与无符号表示相同。
