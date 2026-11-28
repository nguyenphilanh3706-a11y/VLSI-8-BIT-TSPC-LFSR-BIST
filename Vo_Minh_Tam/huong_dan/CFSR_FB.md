# CFSR_FB: hồi tiếp đầy đủ 256 trạng thái (bản chính và bản CMOS)

Netlist: `blocks/CFSR_FB.scs`. Schematic: `TV3_CELLS / CFSR_FB`, `CFSR_FB_CMOS`. Testbench: `TB_CFSR_FB`, `TB_CFSR_FB_CMOS`.
Khối con: [XORTAP8.md](XORTAP8.md), [ZERO7.md](ZERO7.md), [XOR2.md](XOR2.md). Quay lại hướng dẫn chung: [../HUONG_DAN_TEST.md](../HUONG_DAN_TEST.md)

## 1. Công thức vào / ra

```
tap = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7              (XORTAP8)
Z   = ¬(Q0 + Q1 + … + Q6)            (ZERO7)
FB  = tap ⊕ Z
```

Chân: Q0..Q7 (vào), FB (ra), VDD, GND.

Trong thanh ghi dịch (Q0 → Q7, FB nạp vào Q0 ở mỗi sườn clock), FB này tạo bộ đếm de Bruijn đi qua đủ 256 trạng thái, gồm cả 00000000:
- Nếu chỉ dùng tap (LFSR), trạng thái 00000000 cho FB = 0, nên kẹt mãi; LFSR chỉ có 255 trạng thái.
- Thêm Z: khi Q0..Q6 đều 0 thì Z = 1, đảo FB. Có đúng 2 trạng thái như vậy:
  - Q = 0000 0000 (Q7 = 0): tap = 0 → FB = 1, thoát khỏi trạng thái 0.
  - Q = 1000 0000 (Q7 = 1): tap = 1 → FB = 0, đi vào trạng thái 0 thay vì nhảy qua nó.
  Ở mọi trạng thái khác Z = 0 nên FB = tap, giống hệt LFSR. Kết quả: 00000000 được chèn vào chuỗi 255 trạng thái.
- Mô hình chuẩn kiểm điều này: `scripts/lfsr_model.awk` (mode=cfsr cho 256 trạng thái khác nhau).

Một số dòng bảng sự thật (k = Q0 + 2·Q1 + … + 128·Q7, đúng thứ tự vector):

| k | Q7..Q0 | tap | Z | FB |
|---|---|---|---|---|
| 0 | 0000 0000 | 0 | 1 | 1 |
| 1 | 0000 0001 | 1 | 0 | 1 |
| 2 | 0000 0010 | 0 | 0 | 0 |
| 3 | 0000 0011 | 1 | 0 | 1 |
| 33 | 0010 0001 | 0 | 0 | 0 |
| 127 | 0111 1111 | 1 | 0 | 1 |
| 128 | 1000 0000 | 1 | 1 | 0 |
| 129 | 1000 0001 | 0 | 0 | 0 |
| 255 | 1111 1111 | 0 | 0 | 0 |

Toàn bộ 256 dòng: `tb/tb_CFSR_FB.exp` (giá trị mong đợi) và `log/CFSR_FB_<corner>.log` (giá trị đo).

## 2. Cấu trúc hai bản

| Bản | tap | Z | XOR cuối | MOS | Tổng W |
|---|---|---|---|---|---|
| CFSR_FB_CMOS | XORTAP8_CMOS (3 XOR CMOS) | 3 NOR2 + INV + 2 NAND2 + NOR2 | XOR2_X1 | 74 | 21,48 µm |
| CFSR_FB | XORTAP8 (2 XOR 6T + 1 XOR CMOS) | ZERO7 (2 NOR3 + NAND2 + NOR2) | XOR2_X1 | 56 | 15,84 µm |

Bản CMOS tính Z = NOR(NAND(NOR(Q0,Q1), NOR(Q2,Q3)), NAND(NOR(Q4,Q5), ¬Q6)), cũng ra ¬(Q0+…+Q6).

Đường trễ:
- Nhánh tap: Q → XOR (tầng 1) → XOR (tầng 2) → XOR cuối → FB: 3 cấp XOR.
- Nhánh Z: Q → NOR3 → NAND2 → NOR2 → XOR cuối → FB: 3 cổng + XOR cuối.

Hai nhánh xấp xỉ nhau, nên trễ CFSR_FB chỉ lớn hơn XORTAP8 một cấp XOR (120 → 174 ps ở NN).

Phương án đã thử và bỏ (đo bằng netlist cũ): dùng XOR 6T cả 4 cổng (44T) thì trễ tăng gần gấp rưỡi, vì nhiều TG nối tiếp; dùng XOR 6T cho 2 tầng đầu (50T) thì chậm hơn bản chọn.

## 3. Testbench và vector

- 8 nguồn PWL `Q0_s..Q7_s`, mỗi nguồn qua 2 INV_X1 đệm → `Q0..Q7`; FB tải 4 INV_X1.
- T = 2 ns, 256 vector: vector k đặt Q = k (nhị phân), tức đếm 0 → 255; tổng 512 ns.
- Vector k > 0 có đo trễ; ngưỡng đọc 0,6 V tại t = (k+1)·2 ns − 20 ps.

## 4. Chạy trong ADE L

1. Mở `TV3_CELLS / TB_CFSR_FB / schematic`, Launch > ADE L, Session > Load State > Cellview > `ade_NN`.
2. CIW: `load("~/TSPC_TV3/tb_ade/tb_ade.il")` (chuẩn bị ở [mục 0 hướng dẫn chung](../HUONG_DAN_TEST.md#0-chuẩn-bị-từ-repo-làm-một-lần)). Netlist and Run (khoảng 1 phút).
3. Outputs: `SO VECTOR DUNG` = 256, `tre lon nhat (ps)`, `cong suat TB (uW)`, `nang luong / phep (pJ)`; dòng `v000..v255` = 1.
4. CIW in bảng 256 dòng `k PASS FB=mong/thuc Q0=.. … Q7=..`, giống `log/CFSR_FB_NN.log`.
5. ViVA (`anh/viva_ade/CFSR_FB_<corner>.png`): dải `Q[7:0]` là đường bậc thang 0 → 255 (mỗi bậc 2 ns), dải FB bên dưới.
   Muốn xem kỹ, phóng to (zoom) một đoạn, ví dụ 250–262 ns quanh vector 128: FB = 0 ở vector 128, Z lên 1 (xem [ZERO7.md](ZERO7.md)).
6. Kiểm một vector bằng tay trong Calculator: `value(VT("/FB") (128+1)*2n - 20p)` ≈ 0 V; `value(VT("/FB") 1.98n)` ≈ 1,2 V.
7. Lặp lại với `ade_SS`, `ade_FF`; làm tương tự cho `TB_CFSR_FB_CMOS` để so.

## 5. Kết quả (PASS 256/256 cả 3 corner)

Số dưới đây là trước layout, ADE L. Sau layout (`av_extracted`), tải FO8 và đủ 3 corner: `KET_QUA_TV3.md` mục 14.

| Khối | Trễ NN | Trễ SS | Trễ FF | Công suất NN | Năng lượng NN |
|---|---|---|---|---|---|
| CFSR_FB_CMOS | 182,3 ps | 256,2 ps | 143,5 ps | 13,57 µW | 0,0271 pJ |
| CFSR_FB | 174,2 ps | 244,1 ps | 138,4 ps | 12,37 µW | 0,0247 pJ |

- CFSR_FB giảm 24 % MOS, 26 % tổng W, 9 % năng lượng, nhanh hơn 5 % ở SS.
- SS là corner quyết định tần số: thanh ghi chạy được khi T_clk > t_clk→Q + t_FB(SS) + t_setup. Với t_FB = 244 ps, phần hồi tiếp không phải giới hạn ở vài trăm MHz.
- Năng lượng gồm cả đệm và tải (giống nhau ở 2 bản), nên phần chênh 0,0024 pJ đến từ DUT: ít tụ cổng và tụ máng hơn.
