# Kết quả TV3: cổng XOR, mạng hồi tiếp LFSR, CFSR

Virtuoso ADE L (Spectre), 27 °C, VDD 1,2 V. Số trễ và năng lượng trong các bảng là bảng Outputs của ADE L (chi tiết, ảnh, log: mục 14 đến 17; tổng hợp mọi phiên bản: mục 18); riêng các phép quét chọn kích thước ở mục 16 chạy netlist Spectre cùng testbench. Mỗi ngõ vào qua 2 INV_X1 đệm (giống ngõ ra flip-flop), mỗi ngõ ra tải 4 INV_X1.
Trễ = lần cắt 0,6 V cuối cùng của ngõ ra, tính từ giữa sườn vào, lấy lớn nhất trên mọi vector.
Tổng W = tổng bề rộng kênh của các transistor (đại diện diện tích trước khi vẽ layout).

Cách chạy testbench: `HUONG_DAN_TV3.md` mục 4.

## 1. Cổng XOR2 (9 vector, duyệt mọi cạnh của 2 ngõ vào)

| Cell | Transistor | Tổng W | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| XOR2_X1 (CMOS tĩnh) | 12 | 3,60 µm | 81,9 ps | 114,0 ps | 64,9 ps | 0,0108 pJ |
| XOR2_TG (cổng truyền) | 8 | 2,16 µm | 75,1 ps | 103,6 ps | 60,1 ps | 0,0113 pJ |
| XOR2_TG6 (6T) | 6 | 1,44 µm | 72,3 ps | 101,0 ps | 57,1 ps | 0,0099 pJ |

Trước layout, testbench `TB_XOR2_*_CMP` (ngõ vào qua 2 INV đệm, tải 4 INV_X1, 1 ns/vector).
XOR2_TG6 giảm 50% transistor và 60% tổng W so với CMOS, nhanh hơn 12 % (NN) và 11 % (SS), năng lượng thấp hơn 8 %.
Kích thước chọn sau khi quét 8 bộ bằng ADE L (mục 15.1): cặp đảo B (MN1/MP1) 0,24/0,48 µm, cổng truyền và inverter nhỏ nhất. Bộ 0,18/0,36 µm nhanh ngang (72,2 ps so với 72,3 ps ở NN) và tốn ít hơn 3 % năng lượng, nhưng sát kích thước tối thiểu nên giữ 0,24/0,48 µm làm dự trữ.

## 2. Mạng XOR hồi tiếp FB = Q0 ^ Q5 ^ Q6 ^ Q7 (16 tổ hợp)

| Khối | Transistor | Tổng W | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| XORTAP8_CMOS (3 XOR CMOS) | 36 | 10,80 µm | 128,6 ps | 180,5 ps | 101,1 ps | 0,0161 pJ |
| XORTAP8 (2 XOR 6T + 1 XOR CMOS) | 24 | 6,48 µm | 120,0 ps | 169,5 ps | 93,5 ps | 0,0137 pJ |

XORTAP8 giảm 33 % transistor, nhanh hơn 7 % (NN) và 6 % (SS), năng lượng thấp hơn 15 %.
Tầng cuối giữ XOR CMOS để phục hồi mức logic về ray trước khi vào XOR cuối của V2 (CFSR_FB). Đo lại bằng ADE L (mục 15.2): bản ba XOR 6T (XORTAP8_6T) không chậm hơn ở mức khối (116,9 ps so với 120,0 ps ở NN), nên con số "trễ tăng khoảng 25 %" trước đây không đúng với testbench hiện tại.

## 3. V2 (CFSR_FB): hồi tiếp đầy đủ (256 tổ hợp)

| Khối | Transistor | Tổng W | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| V1 (CFSR_FB_CMOS) (XOR CMOS, cây NOR2/NAND2) | 74 | 21,48 µm | 182,3 ps | 256,2 ps | 143,5 ps | 0,0271 pJ |
| V2 (CFSR_FB) (XORTAP8 + ZERO7 + XOR CMOS) | 56 | 15,84 µm | 174,2 ps | 244,1 ps | 138,4 ps | 0,0247 pJ |

V2 (CFSR_FB) giảm 24% transistor, 26% tổng W, 9 % năng lượng; ở SS (corner quyết định tần số) nhanh hơn 5 %.
ZERO7 phát hiện Q0..Q6 = 0 bằng 2 NOR3 + NAND2 + NOR2 (20T, thay cho 26T).
Các phương án đã thử và bỏ, đo lại bằng ADE L (mục 15.3): XOR 6T cả 4 cổng (V4 (CFSR_FB_6T4), 44T) chậm hơn 10 % và tốn thêm 11 % năng lượng; XOR 6T ở XORTAP8 (V3 (CFSR_FB_6T3), 50T) có trễ ngang V2 (CFSR_FB) (+1 %) và ít hơn 5 % năng lượng, nhưng đều kém V5 (CFSR_FB_OPT) (42T, 160,8 ps).

## 4. Mô hình chuẩn
LFSR (FB = Q0^Q5^Q6^Q7, dịch Q0 -> Q7) có 255 trạng thái khác nhau;
CFSR có 256 trạng thái, gồm cả 00000000. Bảng giá trị mong đợi của testbench sinh từ cùng công thức.

## 5. Testbench từng cell (tải FO4, ngõ vào sườn 20 ps)

| Cell | Vector | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|
| INV_X1 | 3/3 | 26,4 ps | 34,6 ps | 22,1 ps | 0,0038 pJ |
| NAND2_X1 | 9/9 | 33,3 ps | 44,1 ps | 27,7 ps | 0,0028 pJ |
| NOR2_X1 | 9/9 | 32,8 ps | 43,5 ps | 26,8 ps | 0,0031 pJ |
| NOR3_X1 | 9/9 | 39,1 ps | 51,8 ps | 31,9 ps | 0,0021 pJ |
| AOI21_X1 | 9/9 | 31,9 ps | 43,6 ps | 25,7 ps | 0,0030 pJ |
| XNOR2_X1 | 9/9 | 53,4 ps | 73,4 ps | 42,6 ps | 0,0079 pJ |
| XOR2_X1 | 9/9 | 47,3 ps | 65,6 ps | 37,7 ps | 0,0078 pJ |
| XOR2_TG | 9/9 | 46,5 ps | 63,2 ps | 37,8 ps | 0,0058 pJ |
| XOR2_TG6 | 9/9 | 39,9 ps | 55,4 ps | 31,5 ps | 0,0033 pJ |

Testbench `TB_<CELL>`: ngõ vào lấy trực tiếp từ nguồn PWL (không qua INV đệm), 500 ps/vector, STRICT, nên trễ nhỏ hơn bảng mục 1.
Cách dùng testbench và mô tả từng cell: `HUONG_DAN_TV3.md`, `huong_dan/`.

## 6. Schematic và symbol (thư viện TV3_CELLS)
Chân thống nhất của nhóm: VDD, GND. 12 cell: INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, XOR2_X1, XOR2_TG, XOR2_TG6,
XORTAP8, XORTAP8_CMOS, ZERO7, V2 (CFSR_FB), V1 (CFSR_FB_CMOS).
Dây nối thật: PMOS trên, NMOS dưới, MOS nối tiếp chồng dọc, ray VDD/GND.
Kết quả: 12 cell, schCheck 0 lỗi 0 cảnh báo; 288 chân khớp netlist.
Bản tối ưu thêm AOI21_X1, XNOR2_X1, V5 (CFSR_FB_OPT): schCheck 0 lỗi 0 cảnh báo; 153 chân khớp netlist.
Các cell và khối thêm sau (XOR2_TG6_SW, XORTAP8_6T, V3 (CFSR_FB_6T3), V4 (CFSR_FB_6T4), NOR3_LP, AOI21_LP, XNOR2_TG, V6 (CFSR_FB_OPT2),
XNOR2_TG6, XOR2_TG6B, NOR3_LP30, V7 (CFSR_FB_OPT3)) có schematic và symbol trong TV3_CELLS; ảnh `anh/schematic/`, `anh/symbol/`.

## 7. Layout và kiểm tra DRC/LVS (Assura 4.1, luật gpdk090)
Cell lá cao 2,76 µm, bước cột 0,27 µm, ray VDD/GND Metal1 dùng chung khi xếp liền hàng; chân Metal1.
Khối ghép đặt và đi dây bằng Encounter từ các cell lá (mật độ lõi 60 %, vòng nguồn Metal2/Metal3).

| Cell | Rộng x cao (µm) | Diện tích (µm²) | DRC | LVS |
|---|---|---|---|---|
| INV_X1 | 1,08 x 2,76 | 2,98 | 0 lỗi | Match |
| NAND2_X1 | 1,62 x 2,76 | 4,47 | 0 lỗi | Match |
| NOR2_X1 | 1,62 x 2,76 | 4,47 | 0 lỗi | Match |
| NOR3_X1 | 2,16 x 2,76 | 5,96 | 0 lỗi | Match |
| XOR2_X1 (CMOS 12T) | 4,86 x 2,76 | 13,41 | 0 lỗi | Match |
| XOR2_TG (8T) | 3,24 x 2,76 | 8,94 | 0 lỗi | Match |
| XOR2_TG6 (6T) | 2,70 x 2,76 | 7,45 | 0 lỗi | Match |
| NOR3_LP, NOR3_LP30 | 2,16 x 2,76 | 5,96 | 0 lỗi | Match |
| AOI21_LP | 2,16 x 2,76 | 5,96 | 0 lỗi | Match |
| XNOR2_TG (8T) | 3,24 x 2,76 | 8,94 | 0 lỗi | Match |
| XNOR2_TG6, XOR2_TG6B (6T) | 2,70 x 2,76 | 7,45 | 0 lỗi | Match |

| Khối | Diện tích cell (µm²) | Lõi (µm²) | Cả vòng nguồn (µm) | DRC | LVS |
|---|---|---|---|---|---|
| XORTAP8 | 28,3 | 47,2 | 14,74 x 11,71 | 0 lỗi | Match |
| XORTAP8_CMOS | 40,2 | 67,1 | 18,34 x 11,71 | 0 lỗi | Match |
| ZERO7 | 20,9 | 34,8 | 12,49 x 11,71 | 0 lỗi | Match |
| V2 (CFSR_FB) | 62,6 | 104,3 | 18,79 x 14,47 | 0 lỗi | Match |
| V1 (CFSR_FB_CMOS) | 83,5 | 139,1 | 18,79 x 17,23 | 0 lỗi | Match |

XOR2_TG6 nhỏ hơn XOR2_X1 44 %; V2 (CFSR_FB) nhỏ hơn V1 (CFSR_FB_CMOS) 25 % (diện tích cell).
Cellview: cell lá và khối đều có schematic, symbol, layout, av_extracted trong `TV3_CELLS` (`TV3_BLK` giữ layout cell con và via của khối).
LVS trên thư viện Virtuoso so với netlist xuất từ schematic (`layout/cdl/`) Match cả 15 cell và bản XOR2_X1 nén.
GDS: `layout/gds/`; báo cáo LVS khối: `layout/assura/`; ảnh layout: `layout/hinh/`.

## 8. Mô phỏng sau layout (Assura RCX, R + C)
Testbench sau layout: config view `post` của `TB_<tên>`, khối cần thử dùng view `av_extracted` (Assura RCX, R + C),
INV_X1 đệm và tải giữ schematic. Netlist RCX dạng Spectre `layout/rcx/<CELL>_rcx.scs` giữ để đối chiếu.
Mọi testbench sau layout PASS (XOR 9/9, XORTAP8 16/16, V2 (CFSR_FB) 256/256 ở cả NN/SS/FF).

| Cell / khối | Trễ NN trước → sau | Trễ SS sau | Trễ FF sau | Năng lượng NN sau |
|---|---|---|---|---|
| XOR2_X1 | 81,9 → 100,1 ps | 139,9 ps | 78,9 ps | 0,0125 pJ |
| XOR2_TG | 75,1 → 91,6 ps | 127,2 ps | 72,8 ps | 0,0134 pJ |
| XOR2_TG6 | 72,3 → 90,8 ps | 127,7 ps | 70,9 ps | 0,0117 pJ |
| XORTAP8_CMOS | 128,6 → 174,8 ps | 247,1 ps | 136,5 ps | 0,0213 pJ |
| XORTAP8 | 120,0 → 171,4 ps | 244,1 ps | 132,6 ps | 0,0186 pJ |
| V1 (CFSR_FB_CMOS) | 182,3 → 259,5 ps | 367,8 ps | 202,1 ps | 0,0367 pJ |
| V2 (CFSR_FB) | 174,2 → 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |

Trễ sau layout lớn hơn trước layout 20 đến 52 % vì thêm tụ và điện trở dây. Cả trước và sau layout đều dùng as/ad/ps/pd
đúng theo W (callback CDF). Bảng cũ đo bằng netlist viết tay không ghi as/ad nên model lấy mặc định 1 µm², làm số trước layout lớn hơn số sau layout.
Sau layout XOR cổng truyền nhanh hơn CMOS (90,8 và 91,6 so với 100,1 ps ở NN);
V2 (CFSR_FB) nhanh hơn V1 (CFSR_FB_CMOS) 3 % ở NN và SS, tốn ít hơn 9 % năng lượng.

## 9. XOR2 với tải 8 cổng (FO8)
Testbench `TB_XOR2_*_FO8` giống bản so sánh mục 1 nhưng ngõ ra tải 8 INV_X1 (tương đương 8 ngõ vào D
của thanh ghi 8 bit); sau layout: view `post`.

| Cell | Trễ NN trước / sau | Trễ SS trước / sau | Trễ FF trước / sau | Năng lượng NN trước / sau |
|---|---|---|---|---|
| XOR2_X1 | 100,2 / 118,3 ps | 139,5 / 165,4 ps | 79,5 / 93,5 ps | 0,0194 / 0,0213 pJ |
| XOR2_TG | 99,4 / 116,0 ps | 137,0 / 160,7 ps | 79,7 / 92,5 ps | 0,0230 / 0,0253 pJ |
| XOR2_TG6 | 101,8 / 115,2 ps | 141,5 / 159,9 ps | 81,1 / 91,9 ps | 0,0216 / 0,0241 pJ |
| XNOR2_X1 | 101,8 / 119,0 ps | 141,6 / 166,4 ps | 80,9 / 94,0 ps | 0,0194 / 0,0211 pJ |

Với tải 8 cổng, sau layout các cấu trúc chênh nhau dưới 4 ps ở NN và dưới 7 ps ở SS; XOR2_X1 tốn ít năng lượng nhất trong ba cổng XOR2 (ngõ ra được kéo thẳng về ray),
XOR2_TG6 có diện tích nhỏ nhất. Vì vậy tầng đầu mạng hồi tiếp (ngõ vào từ flip-flop, tải 1 cổng) dùng XOR2_TG6,
tầng cuối (lái ngõ D) dùng XOR2_X1 / XNOR2_X1.

## 10. Bản tối ưu V5 (CFSR_FB_OPT) (so sánh với V2 (CFSR_FB))

Bản cũ V2 (CFSR_FB), V1 (CFSR_FB_CMOS) giữ nguyên để so sánh. Bản tối ưu thêm các file:
`blocks/CFSR_FB_OPT.scs`, `cells/AOI21_X1`, `cells/XNOR2_X1`, `tb/tb_CFSR_FB_OPT*`, `tb/tb_XNOR2_X1_*`,
`layout/gds/{CFSR_FB_OPT,AOI21_X1,XNOR2_X1,XOR2_X1_OPT}.gds`, `layout/rcx/*OPT*`, `layout/rcx/*XNOR2_X1*`, `layout/rcx/AOI21_X1_rcx.scs`.

### 10.1 Rút gọn logic
Khi Z = NOR(Q0..Q6) = 1 thì Q0 = Q5 = Q6 = 0, nên (Q0 ^ Q5) và Z không thể cùng bằng 1: phép XOR giữa chúng
thay được bằng phép OR. Thêm nữa, khi Q0 ^ Q5 = 0 và Q0 = 0 thì Q5 = 0, nên nhánh phát hiện 0 bỏ được Q5:

  FB = (Q6 ^ Q7) ^ W,  W = (Q0 ^ Q5) | NOR3(Q0, Q1, Q2) & NOR3(Q3, Q4, Q6)

!W lấy từ một cổng AOI21 (6T) thay cho NAND2 + NOR2 + một XOR CMOS. Tầng cuối là XNOR2 CMOS (phục hồi mức logic):
FB = XNOR(Q6 ^ Q7, !W). Đúng cả 256/256 tổ hợp (kiểm tra bằng mô hình và mô phỏng ở NN/SS/FF).

| Khối | Cấu trúc | Transistor | Tổng W | Số tầng trên đường dài nhất |
|---|---|---|---|---|
| V1 (CFSR_FB_CMOS) | 4 XOR CMOS + NOR2/NAND2/INV | 74 | 21,48 µm | 4 |
| V2 (CFSR_FB) | XORTAP8 + ZERO7 + XOR CMOS | 56 | 15,84 µm | 4 |
| V5 (CFSR_FB_OPT) | 2 XOR2_TG6 + 2 NOR3 + AOI21 + XNOR2 CMOS | 42 | 12,12 µm | 3 |

Kích thước giữ như cell gốc sau khi quét 5 phương án (giảm pMOS của AOI21, NOR3, XNOR2 xuống 0,36 µm; inverter XNOR2
0,18 µm; tăng nMOS ngõ B của AOI21 lên 0,24 µm): mọi phương án đều chậm hơn từ 1 đến 6 % mà năng lượng gần như không đổi.

### 10.2 Cell mới và cell nén lại

| Cell | Hàm | T | Rộng x cao (µm) | Diện tích (µm²) | Trễ FO4 NN / SS / FF | DRC | LVS |
|---|---|---|---|---|---|---|---|
| AOI21_X1 | Y = !(A1.A2 + B) | 6 | 2,16 x 2,76 | 5,96 | 31,9 / 43,6 / 25,7 ps | 0 lỗi | Match |
| XNOR2_X1 | Y = !(A ^ B) | 12 | 4,32 x 2,76 | 11,92 | 53,4 / 73,4 / 42,6 ps | 0 lỗi | Match |
| XOR2_X1 bản nén (thư viện TV3_OPT) | Y = A ^ B | 12 | 4,32 x 2,76 | 11,92 | như XOR2_X1 | 0 lỗi | Match |

XOR2_X1 cũ rộng 17 cột (4,86 µm, 2 chỗ đứt khuếch tán). Thứ tự transistor mới chỉ còn 1 chỗ đứt: 15 cột, nhỏ hơn 11 %.
Cấu trúc 2 inverter + cổng phức không đặt được trên một vệt khuếch tán liền cho cả hai hàng, nên 15 cột là mức nhỏ nhất.
Sau layout bản nén có trễ như bản cũ (FO4 NN 100,1 / 100,1 ps; FO8 NN 118,3 / 118,3 ps), năng lượng thấp hơn 2 % (0,0123 / 0,0125 pJ); testbench `TB_XOR2_X1_OPT_CMP`, `TB_XOR2_X1_OPT_FO8`.
Ảnh so sánh: `layout/hinh/XOR2_X1.png`, `layout/hinh/XOR2_X1_OPT.png`.

### 10.3 Layout khối
Đặt và đi dây lại bằng Encounter: mật độ lõi 0,9 (cũ 0,6), lề 1,4 µm, vòng nguồn Metal2/Metal3 rộng 0,3 µm (cũ 0,6 µm).
Các cấu hình đã thử: mật độ 0,95 còn 4 lỗi DRC; 0,9 / 0,85 / 0,8 / 0,7 đều sạch.

| Khối | Diện tích cell | Khung cả vòng nguồn | DRC | LVS |
|---|---|---|---|---|
| V2 (CFSR_FB) (layout cũ, mật độ 0,6, vòng 0,6 µm) | 62,6 µm² | 18,79 x 14,47 = 271,9 µm² | 0 lỗi | Match |
| V2 (CFSR_FB) (cùng cấu hình P&R mới, để so công bằng) | 62,6 µm² | 14,79 x 8,37 = 123,8 µm² | 0 lỗi | Match |
| V5 (CFSR_FB_OPT) | 44,7 µm² | 11,85 x 8,37 = 99,2 µm² | 0 lỗi | Match |

Cellview: V5 (CFSR_FB_OPT), AOI21_X1, XNOR2_X1 đủ 4 view trong TV3_CELLS; XOR2_X1 bản nén đủ 4 view trong TV3_OPT.

### 10.4 Kết quả (256 tổ hợp, mọi corner PASS)

| Khối | Trễ NN trước → sau | Trễ SS sau | Trễ FF sau | Năng lượng NN sau |
|---|---|---|---|---|
| V1 (CFSR_FB_CMOS) | 182,3 → 259,5 ps | 367,8 ps | 202,1 ps | 0,0367 pJ |
| V2 (CFSR_FB) | 174,2 → 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |
| V5 (CFSR_FB_OPT) | 160,8 → 220,6 ps | 316,2 ps | 169,9 ps | 0,0292 pJ |

| V5 (CFSR_FB_OPT) so với | Transistor | Diện tích cell | Trễ NN | Trễ SS | Năng lượng | Diện tích x trễ x năng lượng |
|---|---|---|---|---|---|---|
| V2 (CFSR_FB) | -25 % | -29 % | -12 % | -11 % | -13 % | -45 % |
| V1 (CFSR_FB_CMOS) | -43 % | -46 % | -15 % | -14 % | -20 % | -64 % |

Đường dài nhất của V5 (CFSR_FB_OPT) đi qua NOR3 (3 pMOS nối tiếp), AOI21 rồi XNOR2.
Chạy lại: `TB_CFSR_FB_OPT` (schematic, `ade_NN`) và view `post` (`ade_NN_post`), cách chạy ở `HUONG_DAN_TV3.md` mục 4.

## 11. Trễ và công suất XOR2 (sau layout)

| Cổng | Tải | Trễ NN | Trễ SS | Trễ FF | Công suất NN | Công suất SS | Công suất FF |
|---|---|---|---|---|---|---|---|
| XOR2_X1 (CMOS 12T) | FO4 | 100,1 ps | 139,9 ps | 78,9 ps | 12,50 µW | 11,83 µW | 13,34 µW |
| XOR2_TG (8T) | FO4 | 91,6 ps | 127,2 ps | 72,8 ps | 13,35 µW | 12,47 µW | 14,42 µW |
| XOR2_TG6 (6T) | FO4 | 90,8 ps | 127,7 ps | 70,9 ps | 11,74 µW | 11,01 µW | 12,63 µW |
| XNOR2_X1 (CMOS 12T) | FO4 | 100,8 ps | 140,9 ps | 79,4 ps | 12,39 µW | 11,73 µW | 13,23 µW |
| XOR2_X1 (CMOS 12T) | 8 cổng | 118,3 ps | 165,4 ps | 93,5 ps | 21,25 µW | 19,89 µW | 22,86 µW |
| XOR2_TG (8T) | 8 cổng | 116,0 ps | 160,7 ps | 92,5 ps | 25,35 µW | 23,39 µW | 27,61 µW |
| XOR2_TG6 (6T) | 8 cổng | 115,2 ps | 159,9 ps | 91,9 ps | 24,08 µW | 22,35 µW | 26,04 µW |
| XNOR2_X1 (CMOS 12T) | 8 cổng | 119,0 ps | 166,4 ps | 94,0 ps | 21,07 µW | 19,73 µW | 22,64 µW |

Công suất là công suất trung bình lấy từ nguồn VDD của cả testbench (cổng, inverter đệm và tải) khi mỗi vector kéo dài
1 ns. Tính cả bộ đệm vì cổng truyền lấy một phần dòng từ ngõ vào.
XOR2_TG6 tốn ít công suất nhất ở FO4; với tải 8 cổng XOR2_X1 / XNOR2_X1 tốn ít nhất.

## 12. CFSR trong vòng kín

Testbench `TB_CFSR_LOOP` (view `post`, state `ade_<corner>_post`): khối hồi tiếp sau layout (`av_extracted`) nối với 8 flip-flop mẫu (`tb/dff_mau.scs`, lý tưởng).
Bảng `tb/tb_CFSR_loop.exp` so cả 40 bit ở từng chu kỳ: 258/258 đúng ở mỗi corner.

| Thanh ghi | Trạng thái đầu | Kết quả sau 258 chu kỳ 1 GHz (NN, SS, FF) |
|---|---|---|
| LFSR thuần (XORTAP8) | 00000000 | kẹt ở 00000000 |
| LFSR thuần (XORTAP8) | 00000001 | 255 trạng thái, không qua 00000000, lặp lại ở chu kỳ 255 |
| V1 (CFSR_FB_CMOS) | 00000000 | tự thoát, 256 trạng thái, về 00000000 ở chu kỳ 256 |
| V2 (CFSR_FB) | 00000000 | tự thoát, 256 trạng thái, về 00000000 ở chu kỳ 256 |
| V5 (CFSR_FB_OPT) | 00000000 | tự thoát, 256 trạng thái, về 00000000 ở chu kỳ 256 |

Dạng sóng: `anh/dang_song/CFSR_loop.png`. Flip-flop mẫu không có trễ và tải của TSPC, vì vậy kết quả này kiểm chức năng,
không phải f_max. V6 (CFSR_FB_OPT2) và V7 (CFSR_FB_OPT3) chưa đưa vào vòng kín; hai khối có cùng hàm FB với V5 (CFSR_FB_OPT) và đúng 256/256 tổ hợp ở testbench khối (mục 16, 17).

## 13. Testbench schematic trong Virtuoso

TV3_CELLS có `tb_<CELL>` cho 15 cell, khối và `tb_XOR2_FO8`. Mô phỏng NN từ schematic: mọi tổ hợp ngõ vào đều đúng
(tới 256/256 với các khối CFSR). Các testbench `tb_<CELL>` này dùng nguồn vpulse, chỉ để xem chức năng.
Bộ testbench ADE L đầy đủ (`TB_<tên>`, đúng kích thích và bảng mong đợi của `tb/`, `cells/`) và kết quả ở mục 14.
Các MOS trong schematic đã chạy callback CDF (as/ad/ps/pd theo W) trước khi đo ở mục 14.

## 14. Test bằng ADE L trong Virtuoso (114 lần chạy, đều PASS)

Mỗi testbench là schematic `TB_<tên>` trong `TV3_CELLS`, chạy bằng ADE L (state `ade_<corner>`, sau layout `ade_<corner>_post` trên config view `post`
dùng `av_extracted`). Số vector đúng, trễ, công suất, năng lượng là bảng Outputs của ADE; bảng từng vector trong log CIW (`log/<tên>_<corner>.log`).
Ảnh ADE + ViVA: `anh/ade_l/`, ảnh ViVA: `anh/viva_ade/`. Các lần chạy ở mục 15 đến 17 nằm ngoài 114 lần này (tổng số: mục 18.3). Cách test: `HUONG_DAN_TEST.md`, từng cell: `huong_dan/`.
Trước khi chạy, MOS trong schematic đã chạy callback CDF gpdk090 (as/ad/ps/pd theo W), nên số ở đây khác số đo bằng netlist viết tay (mục 1 đến 13).
Năng lượng = công suất trung bình nguồn VDD × chu kỳ vector, gồm cả tầng đệm và tải (giống nhau giữa các bản so sánh).

### 14.1 Cell lá (tải FO4, 500 ps/vector, STRICT, trước layout)

| Mạch | Vector đúng | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|
| INV_X1 | 3/3 | 26,4 ps | 34,6 ps | 22,1 ps | 0,0038 pJ |
| NAND2_X1 | 9/9 | 33,3 ps | 44,1 ps | 27,7 ps | 0,0028 pJ |
| NOR2_X1 | 9/9 | 32,8 ps | 43,5 ps | 26,8 ps | 0,0031 pJ |
| NOR3_X1 | 9/9 | 39,1 ps | 51,8 ps | 31,9 ps | 0,0021 pJ |
| AOI21_X1 | 9/9 | 31,9 ps | 43,6 ps | 25,7 ps | 0,0030 pJ |
| XNOR2_X1 | 9/9 | 53,4 ps | 73,4 ps | 42,6 ps | 0,0079 pJ |
| XOR2_X1 | 9/9 | 47,3 ps | 65,6 ps | 37,7 ps | 0,0078 pJ |
| XOR2_TG | 9/9 | 46,5 ps | 63,2 ps | 37,8 ps | 0,0058 pJ |
| XOR2_TG6 | 9/9 | 39,9 ps | 55,4 ps | 31,5 ps | 0,0033 pJ |

### 14.2 So sánh XOR2 / XNOR2 (ngõ vào qua 2 INV đệm, 1 ns/vector)

| Mạch | Tải | Trễ NN trước / sau layout | Trễ SS trước / sau | Trễ FF trước / sau | Năng lượng NN trước / sau |
|---|---|---|---|---|---|
| XOR2_X1 (CMOS 12T) | FO4 | 81,9 / 100,1 ps | 114,0 / 139,9 ps | 64,9 / 78,9 ps | 0,0108 / 0,0125 pJ |
| XOR2_X1 (CMOS 12T) | FO8 | 100,2 / 118,3 ps | 139,5 / 165,4 ps | 79,5 / 93,5 ps | 0,0194 / 0,0213 pJ |
| XOR2_TG (8T) | FO4 | 75,1 / 91,6 ps | 103,6 / 127,2 ps | 60,1 / 72,8 ps | 0,0113 / 0,0134 pJ |
| XOR2_TG (8T) | FO8 | 99,4 / 116,0 ps | 137,0 / 160,7 ps | 79,7 / 92,5 ps | 0,0230 / 0,0253 pJ |
| XOR2_TG6 (6T) | FO4 | 72,3 / 90,8 ps | 101,0 / 127,7 ps | 57,1 / 70,9 ps | 0,0099 / 0,0117 pJ |
| XOR2_TG6 (6T) | FO8 | 101,8 / 115,2 ps | 141,5 / 159,9 ps | 81,1 / 91,9 ps | 0,0216 / 0,0241 pJ |
| XNOR2_X1 (CMOS 12T) | FO4 | 84,0 / 100,8 ps | 116,7 / 140,9 ps | 66,6 / 79,4 ps | 0,0109 / 0,0124 pJ |
| XNOR2_X1 (CMOS 12T) | FO8 | 101,8 / 119,0 ps | 141,6 / 166,4 ps | 80,9 / 94,0 ps | 0,0194 / 0,0211 pJ |
| XOR2_X1_OPT (layout nén) | FO4 | - / 100,1 ps | - / 139,9 ps | - / 78,9 ps | - / 0,0123 pJ |
| XOR2_X1_OPT (layout nén) | FO8 | - / 118,3 ps | - / 165,5 ps | - / 93,5 ps | - / 0,0210 pJ |

Mọi lần chạy: 9/9 vector đúng. XOR2_X1_OPT chỉ có bản sau layout (schematic giống XOR2_X1).

### 14.3 Khối hồi tiếp (trước / sau layout)

| Khối | Vector | Trễ NN trước / sau | Trễ SS trước / sau | Trễ FF trước / sau | Năng lượng NN trước / sau |
|---|---|---|---|---|---|
| XORTAP8_CMOS | 16/16 | 128,6 / 174,8 ps | 180,5 / 247,1 ps | 101,1 / 136,5 ps | 0,0161 / 0,0213 pJ |
| XORTAP8 | 16/16 | 120,0 / 171,4 ps | 169,5 / 244,1 ps | 93,5 / 132,6 ps | 0,0137 / 0,0186 pJ |
| V1 (CFSR_FB_CMOS) | 256/256 | 182,3 / 259,5 ps | 256,2 / 367,8 ps | 143,5 / 202,1 ps | 0,0271 / 0,0367 pJ |
| V2 (CFSR_FB) | 256/256 | 174,2 / 251,9 ps | 244,1 / 356,6 ps | 138,4 / 196,7 ps | 0,0247 / 0,0334 pJ |
| V5 (CFSR_FB_OPT) | 256/256 | 160,8 / 220,6 ps | 228,8 / 316,2 ps | 124,6 / 169,9 ps | 0,0223 / 0,0292 pJ |

Sau layout, V5 (CFSR_FB_OPT) nhanh nhất ở mọi corner (SS: 316,2 ps so với 356,6 ps của V2 (CFSR_FB) và 367,8 ps của bản CMOS) và tốn ít năng lượng nhất.

### 14.4 Vòng kín CFSR_loop (khối sau layout + flip-flop mẫu, 1 GHz, 258 chu kỳ)

| Corner | Trạng thái đúng | Công suất TB (5 thanh ghi) |
|---|---|---|
| NN | 258/258 | 49,52 µW |
| SS | 258/258 | 47,23 µW |
| FF | 258/258 | 52,58 µW |

L (LFSR thuần, bắt đầu 00) nằm yên ở 00; S (LFSR, bắt đầu 01) đi 255 trạng thái; C, B, P (ba bản CFSR) rời 00 ngay chu kỳ đầu và đi đủ 256 trạng thái.


## 15. Đo lại bằng ADE L ba nhận định cũ (trước layout, 25 lần chạy, đều PASS)

Mỗi lần chạy có log trong `log/bien_the.log`, ảnh ADE L trong `anh/ade_l/` (tên `<tb>_<góc>[_wn.._wp..].png`).
Testbench: `tb/tb_XOR2_TG6_SW_cmp` (schematic TB_XOR2_TG6_SW_CMP), `tb/tb_XORTAP8_6T`, `tb/tb_CFSR_FB_6T3`, `tb/tb_CFSR_FB_6T4`; cell trong `cadence/TV3_CELLS`.

### 15.1 Quét cặp đảo B của XOR2_TG6 (cell XOR2_TG6_SW, biến thiết kế wn, wp; tải FO4, 9/9 vector)

| MN1/MP1 (µm) | Trễ NN (ps) | Trễ SS (ps) | Năng lượng NN (pJ) |
|---|---|---|---|
| 0,12/0,24 | 77,2 | 107,0 | 0,0095 |
| 0,18/0,36 | 72,2 | 101,0 | 0,0096 |
| 0,24/0,48 (chọn) | 72,3 | 101,0 | 0,0099 |
| 0,30/0,60 | 74,1 | 103,0 | 0,0102 |
| 0,36/0,72 | 77,0 | 107,0 | 0,0106 |
| 0,48/0,96 | 83,6 | 116,1 | 0,0113 |
| 0,24/0,24 | 79,7 | 110,9 | 0,0095 |
| 0,24/0,72 | 75,6 | 105,8 | 0,0104 |

### 15.2 Hai XOR 6T nối tiếp (16/16 vector)

| Khối | Transistor | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|
| XORTAP8_CMOS | 36 | 128,6 ps | 180,5 ps | 101,1 ps | 0,0161 pJ |
| XORTAP8 (chọn) | 24 | 120,0 ps | 169,5 ps | 93,5 ps | 0,0137 pJ |
| XORTAP8_6T | 18 | 116,9 ps | 163,9 ps | 92,3 ps | 0,0140 pJ |

### 15.3 Các phương án V2 (CFSR_FB) (256/256 vector)

| Khối | Transistor | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|
| V1 (CFSR_FB_CMOS) | 74 | 182,3 ps | 256,2 ps | 143,5 ps | 0,0271 pJ |
| V2 (CFSR_FB) | 56 | 174,2 ps | 244,1 ps | 138,4 ps | 0,0247 pJ |
| V3 (CFSR_FB_6T3) | 50 | 175,8 ps | 247,4 ps | 138,2 ps | 0,0235 pJ |
| V4 (CFSR_FB_6T4) | 44 | 192,2 ps | 274,7 ps | 150,0 ps | 0,0274 pJ |
| V5 (CFSR_FB_OPT) | 42 | 160,8 ps | 228,8 ps | 124,6 ps | 0,0223 pJ |

Sau layout (Encounter, mật độ lõi 0,6 như V2 (CFSR_FB); DRC 0 lỗi, LVS Match; view av_extracted, ADE L, 256/256 vector ở cả ba góc;
log `log/bien_the_post.log`, layout trong `cadence/TV3_BLK6` và `layout/gds/`):

| Khối | Diện tích cell | Khung layout | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| V2 (CFSR_FB) | 62,6 µm² | 271,9 µm² | 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |
| V3 (CFSR_FB_6T3) | 56,6 µm² | 17,59 × 14,47 = 254,5 µm² | 261,7 ps | 371,1 ps | 203,9 ps | 0,0321 pJ |
| V4 (CFSR_FB_6T4) | 50,7 µm² | 16,39 × 14,47 = 237,2 µm² | 291,7 ps | 416,0 ps | 227,0 ps | 0,0391 pJ |
| V5 (CFSR_FB_OPT) | 44,7 µm² | 99,2 µm² (cấu hình P&R mới) | 220,6 ps | 316,2 ps | 169,9 ps | 0,0292 pJ |

Nhận xét: V5 (CFSR_FB_OPT) vẫn tốt nhất cả về số transistor, trễ và năng lượng. V4 (CFSR_FB_6T4) chậm nhất vì XOR cuối là cổng truyền lái tải ngõ ra.

## 16. V6 (CFSR_FB_OPT2): tối ưu tiếp V5 (CFSR_FB_OPT) (38T)

Cùng hàm FB với V5 (CFSR_FB_OPT), kiểm đủ 256/256 tổ hợp ở NN, SS, FF, trước và sau layout (ADE L, cùng testbench và tải 4 INV_X1).

### 16.1 Thay đổi so với V5 (CFSR_FB_OPT)

| Vị trí | V5 (CFSR_FB_OPT) | V6 (CFSR_FB_OPT2) | Lý do |
|---|---|---|---|
| Tầng cuối | XNOR2_X1, CMOS 12T | XNOR2_TG, 8T: x2 = Q6 ^ Q7 (đến sớm) làm tín hiệu chọn, ngõ ra AOI21 (đến muộn) chỉ qua một cổng truyền | Tín hiệu muộn không còn đi qua cổng đảo và hai MOS nối tiếp của XNOR CMOS; ngõ ra AOI21 vẫn là cổng tĩnh nên mức logic được phục hồi trước cổng truyền |
| AOI21 | AOI21_X1, pMOS 0,48 µm | AOI21_LP, pMOS 0,36 µm | Tải lên NOR3 nhỏ hơn, trễ khối nhỏ hơn bản 0,48 µm |
| NOR3 (hai cổng) | NOR3_X1, pMOS 0,48 µm | NOR3_LP, pMOS 0,36 µm | Không nằm trên đường tới hạn; tải lên Q0..Q6 và năng lượng nhỏ hơn |
| XOR 6T (hai cổng) | XOR2_TG6 | giữ nguyên | Tăng cỡ đều làm trễ tăng |

Cách chọn: quét kích thước từng cổng và hai dạng tầng cuối bằng netlist Spectre (cùng testbench), giữ phương án có tích
năng lượng × trễ nhỏ nhất ở NN và SS; bản 36T (XNOR 6T cho x2 và XOR 6T ở tầng cuối) tốn ít hơn khoảng 3 % năng lượng
nhưng chậm hơn khoảng 4 % và có hai lớp cổng truyền nối tiếp ở ngõ ra nên không chọn. Số cuối cùng đo lại trong ADE L.

### 16.2 Kết quả ADE L

| Khối | Transistor | Tổng W | Diện tích cell | Khung layout | Trễ NN trước / sau | Trễ SS trước / sau | Trễ FF trước / sau | Năng lượng NN trước / sau |
|---|---|---|---|---|---|---|---|---|
| V5 (CFSR_FB_OPT) | 42 | 12,12 µm | 44,7 µm² | 11,85 × 8,37 = 99,2 µm² | 160,8 / 220,6 ps | 228,8 / 316,2 ps | 124,6 / 169,9 ps | 0,0223 / 0,0292 pJ |
| V6 (CFSR_FB_OPT2) | 38 | 8,88 µm | 41,7 µm² | 11,25 × 8,37 = 94,2 µm² | 138,0 / 203,8 ps | 195,3 / 290,5 ps | 107,8 / 157,5 ps | 0,0208 / 0,0285 pJ |

Năng lượng SS trước layout 0,0190 pJ, FF 0,0234 pJ. Layout: Encounter (UTIL 0,9, MARG 1,4, vòng nguồn 0,3 µm như V5 (CFSR_FB_OPT)),
DRC 0 lỗi, LVS Match, view av_extracted 196 điện trở và 201 tụ. Ba cell mới XNOR2_TG, NOR3_LP, AOI21_LP: DRC 0 lỗi, LVS Match.

### 16.3 Cell mới (ADE L, trước layout, đều 9/9 vector)

| Cell | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN | Cell cũ cùng chức năng (NN) |
|---|---|---|---|---|---|
| NOR3_LP (tải FO4) | 46,1 ps | 65,2 ps | 36,3 ps | 0,0020 pJ | NOR3_X1: 39,1 ps, 0,0021 pJ |
| AOI21_LP (tải FO4) | 39,3 ps | 54,1 ps | 31,5 ps | 0,0030 pJ | AOI21_X1: 31,9 ps, 0,0030 pJ |
| XNOR2_TG (tải FO4) | 43,7 ps | 59,7 ps | 35,3 ps | 0,0054 pJ | XNOR2_X1: 53,4 ps, 0,0079 pJ |
| XNOR2_TG so sánh (ngõ vào qua 2 INV đệm) | 70,7 ps | 98,0 ps | 56,3 ps | 0,0102 pJ | XNOR2_X1: 84,0 ps, 0,0109 pJ |

NOR3_LP và AOI21_LP đứng riêng chậm hơn bản 0,48 µm vì pMOS nhỏ hơn. Trong V6 (CFSR_FB_OPT2), NOR3 nằm ở nhánh còn dư thời
gian, còn AOI21 nhỏ hơn thì tải lên hai NOR3 phía trước nhỏ hơn; quét kích thước (mục 16.1) cho thấy
cỡ 0,36 µm cho tích năng lượng × trễ nhỏ nhất. Testbench: TB_NOR3_LP, TB_AOI21_LP, TB_XNOR2_TG,
TB_XNOR2_TG_CMP (netlist `cells/<CELL>/tb_<CELL>.scs`, `tb/tb_XNOR2_TG_cmp.scs`).

### 16.4 Thử tối ưu thêm (netlist Spectre cùng testbench, không đổi thiết kế)

| Phép thử | Kết quả (NN) | Kết luận |
|---|---|---|
| Tách cỡ từng nhánh: nMOS/pMOS chân B của AOI21, nMOS/pMOS cổng truyền, cổng đảo dữ liệu và cổng đảo chọn của XNOR2_TG, pMOS NOR3 0,30 và 0,42 µm, pMOS AOI21 0,30 µm (15 biến thể) | 136,4 đến 147,0 ps so với 138,8 ps; tốt nhất (nMOS cổng truyền 0,24 µm) nhanh hơn 1,7 % | Mọi thay đổi nằm trong khoảng ±2 ps quanh bản đã chọn, trễ sườn lên và sườn xuống đã cân bằng (136 / 137 ps); không đáng làm lại layout |
| Hình dạng khối khi đặt và đi dây: 3 hàng (tỷ lệ 1,0) và 1 hàng (tỷ lệ 0,5; 0,3; 0,15 đều ra 1 hàng) | 3 hàng 11,25 × 8,37 = 94,2 µm²: 204,0 ps (SS 290,8 ps); 1 hàng 19,65 × 5,61 = 110,2 µm²: 213,5 ps (SS 305,1 ps) | Giữ 3 hàng: nhỏ hơn và nhanh hơn; cả hai DRC 0 lỗi, LVS Match |

Mức tăng trễ sau layout (138 lên 204 ps) gồm ký sinh bên trong cell (cell XNOR2_X1 riêng lẻ đã tăng khoảng 20 %) và dây giữa
các cell và chân vào. Muốn giảm tiếp phải làm layout thủ công cả khối (dùng chung vùng khuếch tán, bỏ vòng nguồn của P&R)
hoặc đổi kiến trúc vòng hồi tiếp (tính trước FB), việc này cần ghép với flip-flop của TV2.

## 17. V7 (CFSR_FB_OPT3): tối ưu theo tải thật (36T)

Tải thật của FB (đọc từ netlist nhóm): TV4 nối FB vào ngõ D của một flip-flop TSPC_DFF_R (TV2) trong `TSPC_CFSR_8bit`;
ngõ D chỉ vào cổng pMOS 0,48 µm và nMOS 0,24 µm, tương đương khoảng 2 cổng INV_X1. BILBO của TV5 có mạng hồi tiếp riêng.
Testbench tải thật: `tb/tb_CFSR_FB_OPT2_tai.scs`, `tb/tb_CFSR_FB_OPT3_tai.scs` (2 INV_X1 ở FB); bản `tb_CFSR_FB_OPT3.scs` giữ tải 4 INV_X1 như các khối khác.

### 17.1 Thay đổi so với V6 (CFSR_FB_OPT2)

| Vị trí | V6 (CFSR_FB_OPT2) | V7 (CFSR_FB_OPT3) |
|---|---|---|
| x2 = Q6 ^ Q7 | XOR2_TG6 | XNOR2_TG6 (6T, mới) cho ra !x2 |
| Tầng cuối | XNOR2_TG (8T) | XOR2_TG6B (6T, mới): XOR 6T có cổng đảo trong cỡ 2 (0,24 / 0,48 µm) |
| NOR3 (hai cổng) | NOR3_LP, pMOS 0,36 µm | NOR3_LP30 (mới), pMOS 0,30 µm |
| AOI21, XOR x1 | AOI21_LP, XOR2_TG6 | giữ nguyên |
| L | 100 nm | 100 nm (quét L = 0,12 và 0,15 µm ở từng cổng: trễ bằng hoặc tăng tới 28 %, năng lượng không giảm) |

FB = !x2 ^ !W = x2 ^ W, giữ cùng hàm. Mức ngõ ra ở thời điểm lấy mẫu vẫn đủ 1,199 V / 0 V ở NN, SS, FF.

### 17.2 Kết quả ADE L (256/256 tổ hợp ở mọi lần chạy)

| Khối | Transistor | Diện tích cell | Khung layout | Tải | Trễ NN trước / sau | Trễ SS trước / sau | Trễ FF trước / sau | Năng lượng NN trước / sau |
|---|---|---|---|---|---|---|---|---|
| V6 (CFSR_FB_OPT2) | 38 | 41,7 µm² | 11,25 × 8,37 = 94,2 µm² | 4 INV | 138,0 / 203,8 ps | 195,3 / 290,5 ps | 107,8 / 157,5 ps | 0,0208 / 0,0285 pJ |
| V7 (CFSR_FB_OPT3) | 36 | 40,2 µm² | 10,95 × 8,37 = 91,7 µm² | 4 INV | 138,9 / 193,8 ps | 196,1 / 277,1 ps | 108,9 / 151,6 ps | 0,0199 / 0,0267 pJ |
| V6 (CFSR_FB_OPT2) | 38 | | | 2 INV (tải thật) | 125,1 / 192,3 ps | 176,1 / 274,5 ps | 97,8 / 148,5 ps | 0,0162 / 0,0232 pJ |
| V7 (CFSR_FB_OPT3) | 36 | | | 2 INV (tải thật) | 119,1 / 177,6 ps | 170,8 / 256,5 ps | 93,7 / 138,3 ps | 0,0154 / 0,0217 pJ |

Sau layout, với tải thật, V7 (CFSR_FB_OPT3) nhanh hơn V6 (CFSR_FB_OPT2) 7,6 % (NN), 6,6 % (SS), 6,9 % (FF), ít hơn 6,5 % năng lượng,
bớt 2 transistor và nhỏ hơn 2,7 % khung layout. Với tải 4 INV cũng nhanh hơn 3,7 đến 4,9 % sau layout.
Layout: XNOR2_TG6 vẽ mới (9 cột, 2,70 µm; Y nối qua Metal3), XOR2_TG6B và NOR3_LP30 sửa từ XOR2_TG6 và NOR3_LP;
ba cell và khối: DRC 0 lỗi, LVS Match; khối P&R cùng cấu hình (UTIL 0,9, vòng nguồn 0,3 µm), view av_extracted 187 điện trở và 193 tụ. Netlist RCX của khối và 6 cell mới: `layout/rcx/<CELL>_rcx.scs`.

### 17.3 Cell mới (ADE L, trước layout, tải FO4, đều 9/9 vector)

| Cell | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|
| XNOR2_TG6 | 49,7 ps | 68,2 ps | 40,2 ps | 0,0046 pJ |
| XOR2_TG6B | 27,6 ps | 38,2 ps | 21,9 ps | 0,0031 pJ |
| NOR3_LP30 | 54,7 ps | 77,5 ps | 43,0 ps | 0,0021 pJ |

Testbench: TB_XNOR2_TG6, TB_XOR2_TG6B, TB_NOR3_LP30 (netlist `cells/<CELL>/tb_<CELL>.scs`).

### 17.4 Sáu cell mới sau layout (ADE L, config view `post` dùng `av_extracted`, tải FO4, đều 9/9 vector)

| Cell | Trễ NN trước / sau | Trễ SS trước / sau | Trễ FF trước / sau | Năng lượng NN trước / sau |
|---|---|---|---|---|
| NOR3_LP | 46,1 / 49,7 ps | 65,2 / 70,4 ps | 36,3 / 39,0 ps | 0,0020 / 0,0021 pJ |
| AOI21_LP | 39,3 / 44,1 ps | 54,1 / 60,8 ps | 31,5 / 35,3 ps | 0,0030 / 0,0033 pJ |
| XNOR2_TG | 43,7 / 49,4 ps | 59,7 / 67,9 ps | 35,3 / 39,7 ps | 0,0054 / 0,0062 pJ |
| XNOR2_TG6 | 49,7 / 60,4 ps | 68,2 / 83,5 ps | 40,2 / 48,4 ps | 0,0046 / 0,0052 pJ |
| XOR2_TG6B | 27,6 / 33,8 ps | 38,2 / 46,9 ps | 21,9 / 26,6 ps | 0,0031 / 0,0036 pJ |
| NOR3_LP30 | 54,7 / 59,1 ps | 77,5 / 83,9 ps | 43,0 / 46,3 ps | 0,0021 / 0,0022 pJ |

Trễ NN sau layout tăng 7,8 % (NOR3_LP), 12,2 % (AOI21_LP), 13,0 % (XNOR2_TG), 21,5 % (XNOR2_TG6), 22,5 % (XOR2_TG6B), 8,0 % (NOR3_LP30);
XOR2_TG6B vẫn là cell nhanh nhất sau layout (33,8 ps ở NN). Báo cáo: mục 5.4, Bảng 5.5 của `docs/BAO_CAO_TV3.docx`. Ảnh `anh/ade_l/<CELL>_<góc>_post.png`, `anh/viva_ade/<CELL>_<góc>_post.png`,
log `log/<CELL>_<góc>_post.log`, netlist RCX `layout/rcx/<CELL>_rcx.scs`.

## 18. Tổng hợp mọi phiên bản khối hồi tiếp

### 18.1 Số liệu sau layout (tải 4 INV_X1, ADE L, 256/256 vector ở NN, SS, FF)

| Phiên bản | Hướng tối ưu | Transistor | Tổng W | Diện tích cell | Khung layout | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|---|---|---|
| V1 (CFSR_FB_CMOS) | đối chứng | 74 | 21,48 µm | 83,5 µm² | 323,8 µm² | 259,5 ps | 367,8 ps | 202,1 ps | 0,0367 pJ |
| V2 (CFSR_FB) | kiến trúc (ZERO7, XOR 6T tầng đầu) | 56 | 15,84 µm | 62,6 µm² | 271,9 µm² | 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |
| V3 (CFSR_FB_6T3) | cấu trúc cổng (3 XOR 6T) | 50 | 13,68 µm | 56,6 µm² | 254,5 µm² | 261,7 ps | 371,1 ps | 203,9 ps | 0,0321 pJ |
| V4 (CFSR_FB_6T4) | cấu trúc cổng (4 XOR 6T) | 44 | 11,52 µm | 50,7 µm² | 237,2 µm² | 291,7 ps | 416,0 ps | 227,0 ps | 0,0391 pJ |
| V5 (CFSR_FB_OPT) | logic (AOI21, bỏ Q5) | 42 | 12,12 µm | 44,7 µm² | 99,2 µm² | 220,6 ps | 316,2 ps | 169,9 ps | 0,0292 pJ |
| V6 (CFSR_FB_OPT2) | kiến trúc tầng cuối, kích thước | 38 | 8,88 µm | 41,7 µm² | 94,2 µm² | 203,8 ps | 290,5 ps | 157,5 ps | 0,0285 pJ |
| V7 (CFSR_FB_OPT3) | theo tải thật, kích thước | 36 | 8,88 µm | 40,2 µm² | 91,7 µm² | 193,8 ps | 277,1 ps | 151,6 ps | 0,0267 pJ |

Khung layout của bốn bản đầu đặt và đi dây với mật độ lõi 0,6, vòng nguồn 0,6 µm; các bản OPT với mật độ 0,9, vòng nguồn 0,3 µm
(cùng cấu hình này V2 (CFSR_FB) chiếm 123,8 µm²). Tổng W của V3 (CFSR_FB_6T3), V4 (CFSR_FB_6T4), V7 (CFSR_FB_OPT3) cộng từ kích thước trong netlist.
So với V1 (CFSR_FB_CMOS), V7 (CFSR_FB_OPT3) ít hơn 51 % transistor, 52 % diện tích cell, 25 % trễ (NN và SS), 27 % năng lượng.
Phiên bản tốt nhất là V7 (CFSR_FB_OPT3): ít transistor nhất, diện tích cell và khung nhỏ nhất, trễ thấp nhất ở cả ba góc và năng lượng thấp nhất trong 7 phiên bản;
với tải thật vẫn nhanh hơn V6 (CFSR_FB_OPT2) (177,6 / 256,5 ps so với 192,3 / 274,5 ps ở NN / SS, mục 17.2). Đây là bản chọn; TV4 đã dùng bản này trong LFSR 8 bit (nhánh `module/LFSR-8BIT-PRPG(4)`).

### 18.2 Bằng chứng của từng phiên bản

| Phiên bản | Schematic, symbol | Ảnh ADE L | Log CIW | Layout, DRC/LVS |
|---|---|---|---|---|
| V1 (CFSR_FB_CMOS), V2 (CFSR_FB), V5 (CFSR_FB_OPT) | `anh/schematic/`, `anh/symbol/` | `anh/ade_l/<tên>_<góc>[_post].png` | `log/<tên>_<góc>[_post].log` | `layout/hinh/`, `anh/drc_lvs/`, `layout/assura/` |
| V3 (CFSR_FB_6T3), V4 (CFSR_FB_6T4) | `anh/schematic/`, `anh/symbol/` | `anh/ade_l/<tên>_<góc>[_post].png` | `log/bien_the.log`, `log/bien_the_post.log` | `anh/drc_lvs/`, `layout/gds/` |
| V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3) | `anh/schematic/`, `anh/symbol/` | `anh/ade_l/<tên>[_tai]_<góc>[_post].png` | `log/<tên>[_tai]_<góc>[_post].log` | `layout/hinh/`, `anh/drc_lvs/`, `layout/gds/` |

### 18.3 Số lần chạy ADE L

208 lần, đều PASS, mỗi lần có ảnh ADE L trong `anh/ade_l/` và ảnh dạng sóng ViVA trong `anh/viva_ade/`: 114 lần bộ testbench chính (mục 14), 31 lần ở mục 15 (log `bien_the*.log`),
45 lần cho 6 cell mới và V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3) (mục 16, 17). Log CIW của 45 lần chạy này (V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3): tải 4 INV và tải thật, 3 góc, trước và sau layout; 6 cell mới: 3 góc) in lại từ kết quả mô phỏng bằng `tbReport` trong `tb_ade.il`, số trùng bảng mục 16.2, 16.3, 17.2, 17.3. Thêm 18 lần sau layout của 6 cell mới (mục 17.4, 3 góc), log CIW cắt từ CDS.log của phiên chạy.

Báo cáo Word đầy đủ (schematic, cách tối ưu, mọi phiên bản kèm ảnh): `docs/BAO_CAO_TV3.docx`, bản PDF `docs/BAO_CAO_TV3.pdf`.

## 19. Sụt áp khi truyền mức qua transistor đơn

Testbench `tb/tb_tg_sut_ap.scs` (Spectre, NN, VDD 1,2 V): nMOS 0,24/0,1 µm truyền 1, pMOS 0,48/0,1 µm truyền 0, cổng truyền
truyền 1 và 0; mỗi ngõ ra tải INV_X1 + 2 fF, INV tầng sau có nguồn riêng để đo dòng tĩnh. Số đọc ở marker 1 ns của ViVA
(`anh/tg_drop/tg_muc_ra.png`, `anh/tg_drop/tg_dong_tinh.png`).

| Trường hợp | VY tại 1 ns | Mức theo mô hình | Dòng nguồn INV tầng sau |
|---|---|---|---|
| nMOS truyền 1 | 0,957 V | VDD − Vtn = 0,889 V | 0,955 µA |
| pMOS truyền 0 | 0,308 V | \|Vtp\| = 0,372 V | 9,31 µA |
| Cổng truyền, truyền 1 | 1,200 V | VDD = 1,2 V | 0,026 µA |
| Cổng truyền, truyền 0 | 1,8 µV | 0 V | 0,059 µA |

Transistor đơn chỉ đưa Y tới gần VDD − Vtn và |Vtp| (lệch 64 đến 68 mV do dòng dưới ngưỡng), cổng truyền đạt đúng ray.
Mức sụt làm INV tầng sau có dòng tĩnh 0,955 µA và 9,31 µA, so với dưới 0,1 µA khi nhận mức đủ. Chứng minh: báo cáo
`docs/BAO_CAO_TV3.docx` mục 2.5; chứng minh vào/ra ba cổng XOR2: mục 3.3 (Bảng 3.4).

## 20. Tối ưu tpd tuần 3: V8 (CFSR_FB_OPT4) đến V38 (OPT19) (Spectre, NN, trước layout)

Mạch thử B (`tb/tb_CFSR_FB_<bản>_1ns.scs`): 256 trạng thái, 1 ns mỗi trạng thái, mỗi ngõ vào qua 2 INV_X1, Qn lấy ở nút giữa hai INV (giống chân QB của TSPC_DFF_R), FB tải 2 INV_X1.
tp đo tại 0,6 V, lấy sườn chậm nhất; tpd = (tpHL + tpLH)/2; "cả đường" tính từ nguồn qua 2 INV đệm tới FB.
Chọn: đúng 256/256, lệch tpHL và tpLH không quá 5 % của tpd, rồi lấy cả đường nhỏ nhất. Bảng đủ 31 bản và các bước đột phá: `Update.md` mục 3 và 6.

| Hạng | Bản | T | tpd (ps) | lệch | cả đường (ps) |
|---|---|---|---|---|---|
| 1 | V34 (CFSR_FB_OPT16) | 35 | 54,47 | 1,28 (2,3 %) | 85,07 |
| 2 | V28 (CFSR_FB_OPT13) | 35 | 53,57 | 2,66 (5,0 %) | 87,50 |
| 3 | V31 (CFSR_FB_OPT15) | 35 | 57,91 | 1,51 (2,6 %) | 88,09 |
| 4 | V24 (CFSR_FB_OPT11) | 35 | 59,16 | 1,18 (2,0 %) | 91,74 |
| | V7 (CFSR_FB_OPT3) (tuần 2, đối chứng) | 36 | 86,67 | 2,50 (2,9 %) | 117,40 |

Hàm logic: FB = Q7 ⊕ U, U = OAI21(m012, m346, t056n), t056n = (Q5 ⊕ Q6) ⊕ Q0n, m012 = NAND3(Q0n, Q1n, Q2n), m346 = NAND3(Q3n, Q4n, Q6n);
V31 (OPT15), V34 (OPT16) dùng m125 = NAND3(Q5n, Q1n, Q2n). Tầng cuối XOR 6T không cổng đảo trong (dùng Q7 và Q7n).

## 21. Layout 4 bản tốt nhất (V34 (OPT16), V28 (OPT13), V31 (OPT15), V24 (OPT11))

### 21.1 Cell lá (thư viện TV3_L4)
- Khuôn 2,76 µm, bước cột 0,27 µm như TV3_CELLS. W lấy đúng từ netlist đã chỉnh; transistor W lớn chia 2 ngón song song.
- 20 cell: `DPL_XOR_O16`, `INV_O16` (dùng chung V34 (OPT16), V28 (OPT13), V31 (OPT15)), `DPL_XOR_O11`, `INV_O11`, và `XOR2_5T_<bản>`, `NAND3_<bản>`, `OAI21_<bản>`, `XOR2_C2TG_NOINV_<bản>` cho từng bản.
- Cả 20 cell DRC 0 lỗi, LVS khớp với `layout/cdl/<cell>.cdl`. Bề rộng: OPT16/13/15 tổng 16,74 µm (46,20 µm²), V24 (OPT11) 16,20 µm (44,71 µm²).

### 21.2 Khối (Encounter, vòng nguồn M3/M2, đi dây từ M2)
| Cách xếp | Khung OPT16/13/15 | Khung V24 (OPT11) | File |
|---|---|---|---|
| 1 hàng (UTIL 0,85) | 25,89 x 8,95 µm | 25,25 x 8,95 µm | `layout/gds/CFSR_FB_<bản>.gds` |
| 3 hàng (UTIL 0,6) | 15,49 x 14,47 µm | 15,19 x 14,47 µm | `layout/gds/CFSR_FB_<bản>_3H.gds` |

Cả 8 khối: DRC 0 lỗi, LVS khớp (`layout/assura/CFSR_FB_<bản>*.err`, `.csm`), RCX trong `layout/rcx/CFSR_FB_<bản>_rcx.scs` và `_3H_rcx.scs`.

### 21.3 Trễ sau layout (mạch thử B, Spectre, NN, ps, 256/256 ở mọi bản)
Mạch thử: `tb/tb_CFSR_FB_<bản>_PL_1ns.scs` (1 hàng), `tb/tb_CFSR_FB_<bản>_3H_PL_1ns.scs` (3 hàng).

| Bản | tpd trước layout | tpd 1 hàng | lệch 1 hàng | cả đường 1 hàng | tpd 3 hàng | lệch 3 hàng | cả đường 3 hàng |
|---|---|---|---|---|---|---|---|
| V34 (CFSR_FB_OPT16) | 54,47 | **82,02** | 0,99 | **134,50** | 91,18 | 9,49 | 143,82 |
| V28 (CFSR_FB_OPT13) | 53,57 | 90,42 | 1,89 | 151,00 | 87,15 | 1,20 | 143,60 |
| V31 (CFSR_FB_OPT15) | 57,91 | 87,13 | 4,53 | 133,84 | 91,16 | 16,63 | 142,01 |
| V24 (CFSR_FB_OPT11) | 59,16 | 95,15 | 5,22 | 145,57 | 92,23 | 5,29 | 142,43 |

- V34 (CFSR_FB_OPT16) xếp 1 hàng là bản tốt nhất sau layout: tpd 82,02 ps, lệch 1,2 %, cả đường 134,50 ps. V31 (OPT15) 1 hàng có cả đường 133,84 ps nhưng lệch 5,2 %, vượt ngưỡng.
- tpd tăng khoảng 50 % so với trước layout. Bỏ hết tụ trong netlist RCX của V34 (OPT16) thì tpd còn 52,17 ps: phần tăng đến từ tụ dây (1 đến 2 fF mỗi net), lớn hơn nhiều lần tải cổng của transistor 0,2 µm.
- Xếp 1 hàng cho dây ngắn hơn theo chiều tín hiệu, V34 (OPT16) giảm từ 91,18 xuống 82,02 ps.

## 22. Ghép V34 với DFF của TV2 và BILBO của TV5

Tên phiên bản V1..V38 xem `docs/TEN_PHIEN_BAN.md`; báo cáo ngắn và schematic từng phiên bản ở nhánh `report`, `REPORT/Vo_Minh_Tam/`.

- TV2 (nhánh `cell/TSPC_DFF(2)`, commit 636c131, f823716): chọn TSPC_DFF_R_OPT và TSPC_DFF_S_OPT, có chân QB. Đo với tải V34: clk→Q lớn nhất 56,03 ps, clk→QB 37,08 ps, QB đủ mức nên không cần tầng lái thêm. Layout TSPC_DFF_R_OPT: DRC 0 lỗi, LVS khớp, RCX; tpd sau layout 57,95 ps (bản gốc 63,10 ps). S_OPT chưa có layout.
- TV5 (nhánh `module/BILBO-MISR(5)`, commit 3ef8e6b): BILBO dùng khối hồi tiếp V34 (lấy Q0n..Q7n từ QB) và TSPC_DFF_R_OPT; P&R lại, DRC 0 lỗi, LVS khớp, RCX; ADE L NN/SS/FF trước và sau layout đều đúng 256 trạng thái.

## 23. Monte Carlo (ADE XL) và góc SS/FF sau layout

Thư viện `cadence/TV3_L4` (20 cell lá và 4 khối 1 hàng CFSR_FB_O16 = V34, O13 = V28, O15 = V31, O11 = V24) có đủ schematic, symbol, layout, av_extracted; Assura LVS khớp cả 24 cell.

### 23.1 Monte Carlo 100 điểm (ADE XL, tích Process + Mismatch, NN, 27 °C)

gpdk090 chỉ định nghĩa thống kê mismatch (`gpdk090_mos.scs`, section `stat_mis`), không có khối process, nên ô Process không tạo sai lệch; toàn bộ độ trải là do mismatch. Cell lá: 2 INV_X1 đệm vào, tải 4 INV_X1; khối V34: mạch thử B (256 trạng thái, 1 ns, tải 2 INV_X1). Cả 7 đối tượng đạt 100/100.

| Đối tượng | tpHL Mean ± σ (ps) | tpLH Mean ± σ (ps) | tpd Mean ± σ (ps) | tpd Min–Max (ps) | Ảnh |
|---|---|---|---|---|---|
| INV_O16 | 9,884 ± 0,849 | 24,74 ± 2,099 | 17,31 ± 1,118 | 14,70 – 20,16 | `anh/monte_carlo/mc_INV_O16.png` |
| NAND3_O16 | 30,08 ± 1,843 | 53,82 ± 7,875 | 41,95 ± 3,937 | 35,46 – 54,67 | `anh/monte_carlo/mc_NAND3_O16.png` |
| OAI21_O16 | 24,63 ± 1,680 | 65,18 ± 5,592 | 44,91 ± 2,681 | 38,86 – 50,73 | `anh/monte_carlo/mc_OAI21_O16.png` |
| DPL_XOR_O16 | 26,70 ± 3,128 | 28,15 ± 2,635 | 27,43 ± 2,192 | 22,21 – 33,76 | `anh/monte_carlo/mc_DPL_XOR_O16.png` |
| XOR2_5T_O16 | 35,50 ± 4,150 | 30,59 ± 2,584 | 33,04 ± 2,515 | 27,06 – 45,28 | `anh/monte_carlo/mc_XOR2_5T_O16.png` |
| XOR2_C2TG_NOINV_O16 | 20,77 ± 2,424 | 33,69 ± 2,532 | 27,23 ± 2,222 | 22,88 – 36,07 | `anh/monte_carlo/mc_XOR2_C2TG_NOINV_O16.png` |
| CFSR_FB_O16 (V34, 256 trạng thái) | 58,35 ± 9,194 | 58,83 ± 4,960 | 58,59 ± 6,672 | 48,71 – 79,05 | `anh/monte_carlo/mc_CFSR_FB_O16`.png` |

### 23.2 Góc SS, FF sau layout (RCX 1 hàng, mạch thử B, ADE L / CIW)

| Bản | Góc | tpHL | tpLH | Lệch | tpd | Cả đường | Đúng |
|---|---|---|---|---|---|---|---|
| V34 | FF | 61,57 | 63,57 | 2,00 | 62,57 | 103,55 | 256/256 |
| V34 | NN | 81,53 | 82,51 | 0,99 | 82,02 | 134,50 | 256/256 |
| V34 | SS | 116,05 | 120,44 | 4,40 | 118,24 | 183,34 | 256/256 |
| V28 | FF | 69,90 | 68,88 | 1,02 | 69,39 | 117,52 | 256/256 |
| V28 | NN | 91,37 | 89,47 | 1,89 | 90,42 | 151,00 | 256/256 |
| V28 | SS | 131,99 | 128,74 | 3,26 | 130,36 | 213,40 | 256/256 |
| V31 | FF | 68,51 | 65,47 | 3,05 | 66,99 | 103,49 | 256/256 |
| V31 | NN | 89,39 | 84,87 | 4,53 | 87,13 | 133,84 | 256/256 |
| V31 | SS | 128,80 | 121,69 | 7,11 | 125,25 | 188,07 | 256/256 |
| V24 | FF | 70,99 | 73,92 | 2,93 | 72,45 | 112,95 | 256/256 |
| V24 | NN | 92,55 | 97,76 | 5,22 | 95,15 | 145,57 | 256/256 |
| V24 | SS | 133,55 | 143,05 | 9,50 | 138,30 | 206,85 | 256/256 |

Ở góc SS, V34 vẫn nhanh nhất (cả đường 183,34 ps); lệch hai sườn của V24 ở SS là 9,50 ps (6,9 %).

## 24. So sánh 4 bản tốt nhất bằng thư viện riêng (ADE L, NN, trước layout)

Ba thư viện mới trong `cadence/` (đã khai báo trong `cadence/cds.lib`):

| Thư viện | Nội dung |
|---|---|
| `TV3_CB4` | 28 cell cơ bản của 4 bản (7 cell mỗi bản): `XOR2_t56_<bản>`, `INV_t56n_<bản>`, `XOR2_t056n_<bản>`, `NAND3_m012_<bản>`, `NAND3_m346_<bản>`, `OAI21_U_<bản>`, `XOR2_FB_<bản>`; schematic vẽ dây thật, symbol IEEE |
| `TV3_CFSR4` | 4 khối `CFSR_FB_V24`, `CFSR_FB_V28`, `CFSR_FB_V31`, `CFSR_FB_V34`, mọi cổng lấy từ `TV3_CB4` (schCheck 0 lỗi) |
| `TV3_TB4` | 5 testbench: `TB_CFSR4_V24`, `TB_CFSR4_V28`, `TB_CFSR4_V31`, `TB_CFSR4_V34` (mỗi bản một mạch) và `TB_CFSR4_CMP` (4 khối dùng chung ngõ vào); mỗi testbench có state `ade_NN` |

Mạch thử B (`tb/tb_CFSR4_<bản>.scs`): 256 trạng thái, 1 ns mỗi trạng thái, ngõ vào qua 2 INV_X1, Qn lấy ở nút giữa, FB tải 2 INV_X1, khối có nguồn VDD riêng (`VVDDD`) để đo năng lượng của riêng khối.
tp đo tại 0,6 V, lấy sườn chậm nhất, tính từ lần cắt cuối của ngõ vào khối tới FB; cả đường tính từ giữa sườn nguồn.
Thời gian thực thi là thời gian Spectre chạy phân tích tran (dòng "Total time required for tran analysis" trong `spectre.out`), mỗi testbench chạy 3 lần trong ADE L.

Ảnh: bảng tổng hợp in ra CIW `anh/so_sanh_4ban/CFSR4_bang_ciw.png`; cửa sổ ADE L `anh/so_sanh_4ban/CFSR4_<bản>_ade.png`; dạng sóng ViVA `anh/so_sanh_4ban/CFSR4_<bản>_viva.png`; schematic testbench `anh/so_sanh_4ban/sch_TB_CFSR4_*.png`.

### 24.1 Trễ và năng lượng (mỗi bản một testbench)

| Bản | Đúng | tpLH (ps) | tpHL (ps) | tpd (ps) | Lệch (ps) | Cả đường (ps) | Năng lượng khối / phép (fJ) |
|---|---|---|---|---|---|---|---|
| V24 (CFSR_FB_OPT11) | 256/256 | 59,46 | 57,64 | 58,55 | 1,83 | 92,38 | 6,39 |
| V28 (CFSR_FB_OPT13) | 256/256 | 55,26 | 52,45 | **53,86** | 2,81 | 88,60 | 5,92 |
| V31 (CFSR_FB_OPT15) | 256/256 | 58,97 | 56,76 | 57,86 | 2,22 | 88,88 | **5,52** |
| V34 (CFSR_FB_OPT16) | 256/256 | 54,98 | 53,50 | 54,24 | **1,48** | **85,24** | 5,69 |

tpd lệch không quá 1,1 % so với mục 20 (W trong schematic làm tròn theo lưới 5 nm của gpdk090). V34 vẫn có cả đường nhỏ nhất và lệch tpHL/tpLH nhỏ nhất; V28 có tpd nhỏ nhất nhưng lệch 5,2 %.

### 24.2 Thời gian thực thi Spectre (tran, 3 lần chạy ADE L mỗi testbench, giây)

| Testbench | CPU lần 1 | CPU lần 2 | CPU lần 3 | CPU nhỏ nhất | CPU trung bình | Thời gian thực trung bình |
|---|---|---|---|---|---|---|
| TB_CFSR4_V24 | 29,43 | 28,12 | 28,51 | 28,12 | 28,69 | 28,71 |
| TB_CFSR4_V28 | 27,88 | 28,18 | 29,39 | 27,88 | 28,48 | 28,70 |
| TB_CFSR4_V31 | 27,99 | 28,35 | 28,90 | 27,99 | 28,41 | 28,46 |
| TB_CFSR4_V34 | 27,42 | 28,84 | 28,65 | 27,42 | 28,30 | 29,29 |
| TB_CFSR4_CMP (4 khối) | 74,29 | 82,45 | 83,35 | 74,29 | 80,03 | 80,16 |

Bốn bản đều có 35 transistor nên thời gian mô phỏng gần như bằng nhau: trung bình 28,30 đến 28,69 s, chênh nhau khoảng 1,4 %, nhỏ hơn độ dao động giữa các lần chạy của cùng một bản (tới 1,5 s). Chạy 4 khối trong một mạch mất 80 s, ít hơn tổng 4 lần chạy riêng (khoảng 114 s) vì phần nguồn và đệm chỉ tính một lần.

### 24.3 Bốn khối chung ngõ vào (TB_CFSR4_CMP)

| Bản | Đúng | tpLH (ps) | tpHL (ps) | tpd (ps) | Lệch (ps) | Cả đường (ps) | Năng lượng khối / phép (fJ) |
|---|---|---|---|---|---|---|---|
| V24 | 256/256 | 71,77 | 69,59 | 70,68 | 2,18 | 178,53 | 8,13 |
| V28 | 256/256 | 61,70 | 61,80 | 61,75 | 0,09 | 167,42 | 7,77 |
| V31 | 256/256 | 61,16 | 65,39 | 63,27 | 4,23 | 174,33 | 7,11 |
| V34 | 256/256 | 60,52 | 59,81 | 60,16 | 0,71 | 169,30 | 7,42 |

Mỗi INV đệm lái 4 khối nên sườn vào chậm hơn: tpd tăng 5 đến 12 ps và cả đường tăng 79 đến 86 ps so với mục 24.1. Trong cùng điều kiện, V28 và V34 vẫn nhanh nhất; số của bảng này chỉ dùng để so các bản với nhau, không thay cho mục 24.1.
