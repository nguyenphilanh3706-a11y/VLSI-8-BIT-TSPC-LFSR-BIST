# Mạng XOR hồi tiếp LFSR: XORTAP8, XORTAP8_CMOS

Netlist: `blocks/XORTAP8.scs` (cả 2 bản). Schematic: lib `TV3_CELLS` (`cadence/TV3_CELLS`). Testbench: `TB_XORTAP8`, `TB_XORTAP8_CMOS`.
Cell con: [XOR2.md](XOR2.md). Quay lại hướng dẫn chung: [../HUONG_DAN_TEST.md](../HUONG_DAN_TEST.md)

## 1. Công thức vào / ra

LFSR 8 bit, đa thức 1 + x + x⁶ + x⁷ + x⁸ (thanh ghi dịch Q0 → Q7, FB vào Q0):

```
FB = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7          (FB = 1 khi số bit 1 trong {Q0, Q5, Q6, Q7} là lẻ)
   = (Q0 ⊕ Q5) ⊕ (Q6 ⊕ Q7)      (cây 2 tầng: t05 = Q0⊕Q5, t67 = Q6⊕Q7, FB = t05⊕t67)
```

Chân: Q0, Q5, Q6, Q7 (vào), FB (ra), VDD, GND.

Bảng sự thật (k = Q0 + 2·Q5 + 4·Q6 + 8·Q7, đúng thứ tự vector trong testbench):

| k | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Q7 Q6 Q5 Q0 | 0000 | 0001 | 0010 | 0011 | 0100 | 0101 | 0110 | 0111 | 1000 | 1001 | 1010 | 1011 | 1100 | 1101 | 1110 | 1111 |
| FB | 0 | 1 | 1 | 0 | 1 | 0 | 0 | 1 | 1 | 0 | 0 | 1 | 0 | 1 | 1 | 0 |

Vì sao đa thức này: nó nguyên thủy, nên LFSR đi qua đủ 2⁸ − 1 = 255 trạng thái khác 0 rồi mới lặp lại.
Trạng thái 00000000 bị kẹt (FB = 0 mãi), nên LFSR không đi qua nó. CFSR sửa điều này (xem [CFSR_FB.md](CFSR_FB.md)).

## 2. Cấu trúc

| Bản | Tầng 1 (t05, t67) | Tầng 2 (FB) | MOS | Tổng W |
|---|---|---|---|---|
| XORTAP8_CMOS | 2 × XOR2_X1 | XOR2_X1 | 36 | 10,80 µm |
| XORTAP8 | 2 × XOR2_TG6 | XOR2_X1 | 24 | 6,48 µm |

Vì sao tầng 2 phải là XOR CMOS:
- Ngõ vào tầng 1 là Q của flip-flop (trong testbench là đệm INV_X1), đủ mạnh để XOR 6T lấy dòng.
- Ngõ ra t05, t67 của XOR 6T không phải nguồn mạnh: nó là chân Q nối qua một TG. Nếu tầng 2 cũng là XOR 6T, FB sẽ được nạp qua 2 TG nối tiếp tới flip-flop.
  Điện trở cộng dồn, sườn chậm, mức dễ suy. Netlist cũ đo được trễ tăng khoảng 25 %.
- XOR CMOS ở tầng 2 chỉ lấy t05/t67 vào cổng MOS (tải điện dung), rồi tự lái FB từ VDD/GND: phục hồi mức đủ 0 / 1,2 V.

Đường trễ dài nhất: Q0 (hoặc Q5, Q6, Q7) → XOR tầng 1 → XOR tầng 2 → FB.

## 3. Testbench và vector

Mỗi Qk qua 2 INV_X1 đệm (`Qk_s` → `Qk`); FB tải 4 INV_X1; T = 2 ns; 16 vector = mọi tổ hợp (bảng trên).
Ngưỡng đọc: 0,6 V tại t = (k+1)·2 ns − 20 ps.

## 4. Chạy trong ADE L

1. Mở `TV3_CELLS / TB_XORTAP8 / schematic`, ADE L, Load State `ade_NN`; nạp hàm kiểm tra như [XOR2.md](XOR2.md) bước 2; Run.
2. Outputs: `SO VECTOR DUNG` = 16, `v00..v15` = 1, trễ, công suất, năng lượng.
3. Xem nút trong t05, t67: Outputs > To Be Saved > Select On Schematic, Descend vào `XDUT`, click net `t05`, `t67`; chạy lại; Direct Plot.
   So mức ra của t05 (sau XOR 6T) với FB (sau XOR CMOS): FB phải sát 0 V và 1,2 V hơn.
4. Trễ riêng tầng 1: `delay(?wf1 VT("/Q0") ?value1 0.6 ?edge1 "either" ?nth1 1 ?wf2 VT("/XDUT/t05") ?value2 0.6 ?edge2 "either" ?nth2 1)`.
5. ViVA (`anh/viva_ade/XORTAP8_<corner>.png`): dải trên là `Q7,Q6,Q5,Q0` ghép thành số 0..15, dải dưới là FB.
   Đọc FB ở mỗi bậc thang so với bảng sự thật.

## 5. Kết quả (PASS 16/16 cả 3 corner)

Số dưới đây là trước layout, ADE L. Sau layout (`av_extracted`), tải FO8 và đủ 3 corner: `KET_QUA_TV3.md` mục 14.

| Khối | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|
| XORTAP8_CMOS | 128,6 ps | 180,5 ps | 101,1 ps | 0,0161 pJ |
| XORTAP8 | 120,0 ps | 169,5 ps | 93,5 ps | 0,0137 pJ |

XORTAP8 giảm 33 % MOS, nhanh hơn 6–7 %, năng lượng thấp hơn 15 %. Tụ nội của 2 XOR 6T nhỏ hơn nhiều so với 2 XOR CMOS.

Log: `log/XORTAP8_<corner>.log`, `log/XORTAP8_CMOS_<corner>.log`.
