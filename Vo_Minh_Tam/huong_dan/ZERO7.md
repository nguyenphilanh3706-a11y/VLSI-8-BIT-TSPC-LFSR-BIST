# ZERO7: phát hiện Q0..Q6 = 0

Netlist: `blocks/CFSR_FB.scs` (subckt `ZERO7`). Schematic: `TV3_CELLS / ZERO7`. Dùng trong [CFSR_FB.md](CFSR_FB.md).
Cell con: [CELL_CO_BAN.md](CELL_CO_BAN.md). Quay lại hướng dẫn chung: [../HUONG_DAN_TEST.md](../HUONG_DAN_TEST.md)

## 1. Công thức vào / ra

```
Z = ¬(Q0 + Q1 + Q2 + Q3 + Q4 + Q5 + Q6)      (Z = 1 chỉ khi cả 7 bit bằng 0)
```

Chân: Q0..Q6 (vào), Z (ra), VDD, GND. 128 tổ hợp vào, chỉ một tổ hợp (0000000) cho Z = 1.

## 2. Cấu trúc (20 transistor) và chứng minh

```
n012 = NOR3(Q0, Q1, Q2)      = 1 ⇔ Q0 = Q1 = Q2 = 0
n345 = NOR3(Q3, Q4, Q5)      = 1 ⇔ Q3 = Q4 = Q5 = 0
a    = NAND2(n012, n345)     = 0 ⇔ Q0..Q5 đều 0
Z    = NOR2(a, Q6)           = 1 ⇔ a = 0 và Q6 = 0 ⇔ Q0..Q6 đều 0
```

Vì sao tách như vậy, không dùng NOR7 một tầng:
- NOR7 cần 7 PMOS nối tiếp: điện trở kéo lên quá lớn (hoặc phải rộng 7 lần), rất chậm.
- Chia 3 tầng (NOR3 → NAND2 → NOR2): nhiều nhất 3 MOS nối tiếp, mọi cổng là cổng CMOS phục hồi mức.
- Bản CMOS cũ (trong CFSR_FB_CMOS) dùng 3 NOR2 + INV + 2 NAND2 + NOR2 = 26 transistor; ZERO7 còn 20.

## 3. Test

ZERO7 không có testbench riêng. Nó được kiểm đầy đủ trong `TB_CFSR_FB`:
- CFSR_FB = tap ⊕ Z, với tap = Q0⊕Q5⊕Q6⊕Q7 đã đúng (XORTAP8 PASS).
- 256 vector của CFSR_FB chứa mọi tổ hợp Q0..Q6 (mỗi tổ hợp xuất hiện 2 lần, với Q7 = 0 và 1).
- Nếu Z sai ở tổ hợp nào, FB ở vector đó sẽ sai, và CIW báo FAIL. Kết quả: 256/256 PASS ở cả 3 corner, nên Z đúng với cả 128 tổ hợp.

Xem Z trực tiếp trong ADE L của `TB_CFSR_FB`:
1. Outputs > To Be Saved > Select On Schematic, Descend vào `XDUT`, click net `z` (và `a`, `n012`, `n345`), Run.
2. Direct Plot: Z chỉ lên 1,2 V trong 2 khoảng: vector 0 (Q = 0000 0000) và vector 128 (Q = 1000 0000), tức t = 0–2 ns và 256–258 ns.
3. Calculator: `value(VT("/XDUT/z") 1.98n)` ≈ 1,2 V; `value(VT("/XDUT/z") 3.98n)` ≈ 0 V.

Muốn test riêng: tạo schematic với 7 nguồn `vpulse` (chu kỳ 2, 4, …, 128 ns để đếm nhị phân), tải 4 INV_X1 ở Z, tran 256 ns.
Output `value(VT("/Z") 1.98n)` phải ≈ 1,2 V; các thời điểm khác ≈ 0 V.
