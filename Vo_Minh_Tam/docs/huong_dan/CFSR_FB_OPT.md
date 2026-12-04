# CFSR_FB_OPT: bản tối ưu 42 transistor

Netlist: `blocks/CFSR_FB_OPT.scs`. Schematic: `cadence/TV3_CELLS/CFSR_FB_OPT`. Testbench: `TB_CFSR_FB_OPT` (trước và sau layout).
Khối liên quan: [CFSR_FB.md](CFSR_FB.md), [XOR2.md](XOR2.md), [CELL_CO_BAN.md](CELL_CO_BAN.md). Hướng dẫn chung: [../HUONG_DAN_TEST.md](../HUONG_DAN_TEST.md)

## 1. Công thức vào / ra

Cùng hàm với CFSR_FB:

```
FB = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7 ⊕ Z,      Z = ¬(Q0 + Q1 + … + Q6)
```

Chân: Q0..Q7 (vào), FB (ra), VDD, GND. Bảng sự thật: giống hệt CFSR_FB (`tb/tb_CFSR_FB_OPT.exp` = 256 dòng).

## 2. Biến đổi để bớt cổng (vì sao 42T)

Đặt t05 = Q0 ⊕ Q5, t67 = Q6 ⊕ Q7. Khi đó FB = t67 ⊕ (t05 ⊕ Z).

1. Z = 1 kéo theo Q0 = Q5 = 0, tức t05 = 0. Vậy t05 và Z không bao giờ cùng bằng 1, nên
   `t05 ⊕ Z = t05 + Z` (XOR của hai biến loại trừ nhau bằng OR).
2. Trong t05 + Z, số hạng Z chỉ có tác dụng khi t05 = 0. Khi t05 = 0 và Q0 = 0 thì Q5 = 0, nên trong Z bỏ được Q5:
   `W = t05 + ¬(Q0+Q1+Q2) · ¬(Q3+Q4+Q6)`.
3. `FB = t67 ⊕ W = XNOR(t67, ¬W)`.

| Tín hiệu | Cổng | Hàm |
|---|---|---|
| t05 | XOR2_TG6 (Q0, Q5) | Q0 ⊕ Q5 |
| t67 | XOR2_TG6 (Q6, Q7) | Q6 ⊕ Q7 |
| n012 | NOR3_X1 (Q0, Q1, Q2) | ¬(Q0+Q1+Q2) |
| n346 | NOR3_X1 (Q3, Q4, Q6) | ¬(Q3+Q4+Q6) |
| wn | AOI21_X1 (A1 = n012, A2 = n346, B = t05) | ¬(n012·n346 + t05) = ¬W |
| FB | XNOR2_X1 (t67, wn) | ¬(t67 ⊕ ¬W) = t67 ⊕ W |

Tổng: 6 + 6 + 6 + 6 + 6 + 12 = 42 transistor (CFSR_FB: 56, CFSR_FB_CMOS: 74).

Vì sao tầng cuối là XNOR CMOS: FB lái ngõ D của flip-flop, cần mức đủ 0 / 1,2 V; XNOR2_X1 là cổng tĩnh, phục hồi mức sau XOR 6T.
Đường dài nhất: Q0 → XOR2_TG6 → AOI21 → XNOR2 → FB (3 cấp, thay cho 4 cấp của CFSR_FB).

## 3. Testbench và vector

Giống `TB_CFSR_FB`: 8 nguồn PWL `Q0_s..Q7_s` qua 2 INV_X1 đệm, FB tải 4 INV_X1, T = 2 ns, 256 vector (Q đếm 0 → 255).

## 4. Chạy trong ADE L

1. Mở `TV3_CELLS / TB_CFSR_FB_OPT / schematic` (trước layout) hoặc view `post` (sau layout), Launch > ADE L.
2. Session > Load State > Cellview: `ade_NN` (trước layout) hoặc `ade_NN_post` (sau layout).
3. Netlist and Run; đọc `SO VECTOR DUNG` = 256 và các số đo; bảng từng vector trong CIW.
4. Xem nút trong (Outputs > To Be Saved, Descend vào `XDUT`): `t05`, `wn`. `wn` = 0 khi t05 = 1 hoặc Q0..Q4, Q6 đều 0.

## 5. Kết quả

Xem bảng trong `KET_QUA_TV3.md` mục "Test bằng ADE L" (trước và sau layout, 3 corner); log `log/CFSR_FB_OPT_<tag>.log`.

## 6. Hai bản tối ưu tiếp: CFSR_FB_OPT2, CFSR_FB_OPT3

Cùng hàm FB, cùng chân, cùng testbench 256 vector. Bản CFSR_FB_OPT giữ nguyên để so sánh.

| Tín hiệu | CFSR_FB_OPT2 (38T) | CFSR_FB_OPT3 (36T) |
|---|---|---|
| t05 | XOR2_TG6 (Q0, Q5) | XOR2_TG6 (Q0, Q5) |
| t67 | XOR2_TG6 (Q6, Q7) | XNOR2_TG6 (Q6, Q7) cho ra ¬t67 |
| n012, n346 | NOR3_LP (pMOS 0,36 µm) | NOR3_LP30 (pMOS 0,30 µm) |
| wn = ¬W | AOI21_LP (pMOS 0,36 µm) | AOI21_LP |
| FB | XNOR2_TG (t67, wn): t67 làm tín hiệu chọn, wn qua một cổng truyền | XOR2_TG6B (¬t67, wn) = t67 ⊕ W |

Netlist: `blocks/CFSR_FB_OPT2.scs`, `blocks/CFSR_FB_OPT3.scs`. Testbench: `TB_CFSR_FB_OPT2`, `TB_CFSR_FB_OPT3` (FB tải 4 INV_X1),
`TB_CFSR_FB_OPT2_TAI`, `TB_CFSR_FB_OPT3_TAI` (FB tải 2 INV_X1, tương đương ngõ D của flip-flop TSPC_DFF_R); sau layout dùng view `post`.
Kết quả: `KET_QUA_TV3.md` mục 16, 17, 18; ảnh ADE L `anh/ade_l/CFSR_FB_OPT2*`, `anh/ade_l/CFSR_FB_OPT3*` (các lần chạy này không lưu log CIW).
