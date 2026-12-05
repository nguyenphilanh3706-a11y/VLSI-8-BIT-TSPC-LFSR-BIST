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
Tầng cuối giữ XOR CMOS để phục hồi mức logic về ray trước khi vào XOR cuối của CFSR_FB. Đo lại bằng ADE L (mục 15.2): bản ba XOR 6T (XORTAP8_6T) không chậm hơn ở mức khối (116,9 ps so với 120,0 ps ở NN), nên con số "trễ tăng khoảng 25 %" trước đây không đúng với testbench hiện tại.

## 3. CFSR_FB: hồi tiếp đầy đủ (256 tổ hợp)

| Khối | Transistor | Tổng W | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| CFSR_FB_CMOS (XOR CMOS, cây NOR2/NAND2) | 74 | 21,48 µm | 182,3 ps | 256,2 ps | 143,5 ps | 0,0271 pJ |
| CFSR_FB (XORTAP8 + ZERO7 + XOR CMOS) | 56 | 15,84 µm | 174,2 ps | 244,1 ps | 138,4 ps | 0,0247 pJ |

CFSR_FB giảm 24% transistor, 26% tổng W, 9 % năng lượng; ở SS (corner quyết định tần số) nhanh hơn 5 %.
ZERO7 phát hiện Q0..Q6 = 0 bằng 2 NOR3 + NAND2 + NOR2 (20T, thay cho 26T).
Các phương án đã thử và bỏ, đo lại bằng ADE L (mục 15.3): XOR 6T cả 4 cổng (CFSR_FB_6T4, 44T) chậm hơn 10 % và tốn thêm 11 % năng lượng; XOR 6T ở XORTAP8 (CFSR_FB_6T3, 50T) có trễ ngang CFSR_FB (+1 %) và ít hơn 5 % năng lượng, nhưng đều kém CFSR_FB_OPT (42T, 160,8 ps).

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
XORTAP8, XORTAP8_CMOS, ZERO7, CFSR_FB, CFSR_FB_CMOS.
Dây nối thật: PMOS trên, NMOS dưới, MOS nối tiếp chồng dọc, ray VDD/GND.
Kết quả: 12 cell, schCheck 0 lỗi 0 cảnh báo; 288 chân khớp netlist.
Bản tối ưu thêm AOI21_X1, XNOR2_X1, CFSR_FB_OPT: schCheck 0 lỗi 0 cảnh báo; 153 chân khớp netlist.
Các cell và khối thêm sau (XOR2_TG6_SW, XORTAP8_6T, CFSR_FB_6T3, CFSR_FB_6T4, NOR3_LP, AOI21_LP, XNOR2_TG, CFSR_FB_OPT2,
XNOR2_TG6, XOR2_TG6B, NOR3_LP30, CFSR_FB_OPT3) có schematic và symbol trong TV3_CELLS; ảnh `anh/schematic/`, `anh/symbol/`.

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
| CFSR_FB | 62,6 | 104,3 | 18,79 x 14,47 | 0 lỗi | Match |
| CFSR_FB_CMOS | 83,5 | 139,1 | 18,79 x 17,23 | 0 lỗi | Match |

XOR2_TG6 nhỏ hơn XOR2_X1 44 %; CFSR_FB nhỏ hơn CFSR_FB_CMOS 25 % (diện tích cell).
Cellview: cell lá và khối đều có schematic, symbol, layout, av_extracted trong `TV3_CELLS` (`TV3_BLK` giữ layout cell con và via của khối).
LVS trên thư viện Virtuoso so với netlist xuất từ schematic (`layout/cdl/`) Match cả 15 cell và bản XOR2_X1 nén.
GDS: `layout/gds/`; báo cáo LVS khối: `layout/assura/`; ảnh layout: `layout/hinh/`.

## 8. Mô phỏng sau layout (Assura RCX, R + C)
Testbench sau layout: config view `post` của `TB_<tên>`, khối cần thử dùng view `av_extracted` (Assura RCX, R + C),
INV_X1 đệm và tải giữ schematic. Netlist RCX dạng Spectre `layout/rcx/<CELL>_rcx.scs` giữ để đối chiếu.
Mọi testbench sau layout PASS (XOR 9/9, XORTAP8 16/16, CFSR_FB 256/256 ở cả NN/SS/FF).

| Cell / khối | Trễ NN trước → sau | Trễ SS sau | Trễ FF sau | Năng lượng NN sau |
|---|---|---|---|---|
| XOR2_X1 | 81,9 → 100,1 ps | 139,9 ps | 78,9 ps | 0,0125 pJ |
| XOR2_TG | 75,1 → 91,6 ps | 127,2 ps | 72,8 ps | 0,0134 pJ |
| XOR2_TG6 | 72,3 → 90,8 ps | 127,7 ps | 70,9 ps | 0,0117 pJ |
| XORTAP8_CMOS | 128,6 → 174,8 ps | 247,1 ps | 136,5 ps | 0,0213 pJ |
| XORTAP8 | 120,0 → 171,4 ps | 244,1 ps | 132,6 ps | 0,0186 pJ |
| CFSR_FB_CMOS | 182,3 → 259,5 ps | 367,8 ps | 202,1 ps | 0,0367 pJ |
| CFSR_FB | 174,2 → 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |

Trễ sau layout lớn hơn trước layout 20 đến 52 % vì thêm tụ và điện trở dây. Cả trước và sau layout đều dùng as/ad/ps/pd
đúng theo W (callback CDF). Bảng cũ đo bằng netlist viết tay không ghi as/ad nên model lấy mặc định 1 µm², làm số trước layout lớn hơn số sau layout.
Sau layout XOR cổng truyền nhanh hơn CMOS (90,8 và 91,6 so với 100,1 ps ở NN);
CFSR_FB nhanh hơn CFSR_FB_CMOS 3 % ở NN và SS, tốn ít hơn 9 % năng lượng.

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

## 10. Bản tối ưu CFSR_FB_OPT (so sánh với CFSR_FB)

Bản cũ CFSR_FB, CFSR_FB_CMOS giữ nguyên để so sánh. Bản tối ưu thêm các file:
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
| CFSR_FB_CMOS | 4 XOR CMOS + NOR2/NAND2/INV | 74 | 21,48 µm | 4 |
| CFSR_FB | XORTAP8 + ZERO7 + XOR CMOS | 56 | 15,84 µm | 4 |
| CFSR_FB_OPT | 2 XOR2_TG6 + 2 NOR3 + AOI21 + XNOR2 CMOS | 42 | 12,12 µm | 3 |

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
| CFSR_FB (layout cũ, mật độ 0,6, vòng 0,6 µm) | 62,6 µm² | 18,79 x 14,47 = 271,9 µm² | 0 lỗi | Match |
| CFSR_FB (cùng cấu hình P&R mới, để so công bằng) | 62,6 µm² | 14,79 x 8,37 = 123,8 µm² | 0 lỗi | Match |
| CFSR_FB_OPT | 44,7 µm² | 11,85 x 8,37 = 99,2 µm² | 0 lỗi | Match |

Cellview: CFSR_FB_OPT, AOI21_X1, XNOR2_X1 đủ 4 view trong TV3_CELLS; XOR2_X1 bản nén đủ 4 view trong TV3_OPT.

### 10.4 Kết quả (256 tổ hợp, mọi corner PASS)

| Khối | Trễ NN trước → sau | Trễ SS sau | Trễ FF sau | Năng lượng NN sau |
|---|---|---|---|---|
| CFSR_FB_CMOS | 182,3 → 259,5 ps | 367,8 ps | 202,1 ps | 0,0367 pJ |
| CFSR_FB | 174,2 → 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |
| CFSR_FB_OPT | 160,8 → 220,6 ps | 316,2 ps | 169,9 ps | 0,0292 pJ |

| CFSR_FB_OPT so với | Transistor | Diện tích cell | Trễ NN | Trễ SS | Năng lượng | Diện tích x trễ x năng lượng |
|---|---|---|---|---|---|---|
| CFSR_FB | -25 % | -29 % | -12 % | -11 % | -13 % | -45 % |
| CFSR_FB_CMOS | -43 % | -46 % | -15 % | -14 % | -20 % | -64 % |

Đường dài nhất của CFSR_FB_OPT đi qua NOR3 (3 pMOS nối tiếp), AOI21 rồi XNOR2.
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
| CFSR_FB_CMOS | 00000000 | tự thoát, 256 trạng thái, về 00000000 ở chu kỳ 256 |
| CFSR_FB | 00000000 | tự thoát, 256 trạng thái, về 00000000 ở chu kỳ 256 |
| CFSR_FB_OPT | 00000000 | tự thoát, 256 trạng thái, về 00000000 ở chu kỳ 256 |

Dạng sóng: `anh/dang_song/CFSR_loop.png`. Flip-flop mẫu không có trễ và tải của TSPC, vì vậy kết quả này kiểm chức năng,
không phải f_max. CFSR_FB_OPT2 và CFSR_FB_OPT3 chưa đưa vào vòng kín; hai khối có cùng hàm FB với CFSR_FB_OPT và đúng 256/256 tổ hợp ở testbench khối (mục 16, 17).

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
| CFSR_FB_CMOS | 256/256 | 182,3 / 259,5 ps | 256,2 / 367,8 ps | 143,5 / 202,1 ps | 0,0271 / 0,0367 pJ |
| CFSR_FB | 256/256 | 174,2 / 251,9 ps | 244,1 / 356,6 ps | 138,4 / 196,7 ps | 0,0247 / 0,0334 pJ |
| CFSR_FB_OPT | 256/256 | 160,8 / 220,6 ps | 228,8 / 316,2 ps | 124,6 / 169,9 ps | 0,0223 / 0,0292 pJ |

Sau layout, CFSR_FB_OPT nhanh nhất ở mọi corner (SS: 316,2 ps so với 356,6 ps của CFSR_FB và 367,8 ps của bản CMOS) và tốn ít năng lượng nhất.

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

### 15.3 Các phương án CFSR_FB (256/256 vector)

| Khối | Transistor | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|
| CFSR_FB_CMOS | 74 | 182,3 ps | 256,2 ps | 143,5 ps | 0,0271 pJ |
| CFSR_FB | 56 | 174,2 ps | 244,1 ps | 138,4 ps | 0,0247 pJ |
| CFSR_FB_6T3 | 50 | 175,8 ps | 247,4 ps | 138,2 ps | 0,0235 pJ |
| CFSR_FB_6T4 | 44 | 192,2 ps | 274,7 ps | 150,0 ps | 0,0274 pJ |
| CFSR_FB_OPT | 42 | 160,8 ps | 228,8 ps | 124,6 ps | 0,0223 pJ |

Sau layout (Encounter, mật độ lõi 0,6 như CFSR_FB; DRC 0 lỗi, LVS Match; view av_extracted, ADE L, 256/256 vector ở cả ba góc;
log `log/bien_the_post.log`, layout trong `cadence/TV3_BLK6` và `layout/gds/`):

| Khối | Diện tích cell | Khung layout | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| CFSR_FB | 62,6 µm² | 271,9 µm² | 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |
| CFSR_FB_6T3 | 56,6 µm² | 17,59 × 14,47 = 254,5 µm² | 261,7 ps | 371,1 ps | 203,9 ps | 0,0321 pJ |
| CFSR_FB_6T4 | 50,7 µm² | 16,39 × 14,47 = 237,2 µm² | 291,7 ps | 416,0 ps | 227,0 ps | 0,0391 pJ |
| CFSR_FB_OPT | 44,7 µm² | 99,2 µm² (cấu hình P&R mới) | 220,6 ps | 316,2 ps | 169,9 ps | 0,0292 pJ |

Nhận xét: CFSR_FB_OPT vẫn tốt nhất cả về số transistor, trễ và năng lượng. CFSR_FB_6T4 chậm nhất vì XOR cuối là cổng truyền lái tải ngõ ra.

## 16. CFSR_FB_OPT2: tối ưu tiếp CFSR_FB_OPT (38T)

Cùng hàm FB với CFSR_FB_OPT, kiểm đủ 256/256 tổ hợp ở NN, SS, FF, trước và sau layout (ADE L, cùng testbench và tải 4 INV_X1).

### 16.1 Thay đổi so với CFSR_FB_OPT

| Vị trí | CFSR_FB_OPT | CFSR_FB_OPT2 | Lý do |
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
| CFSR_FB_OPT | 42 | 12,12 µm | 44,7 µm² | 11,85 × 8,37 = 99,2 µm² | 160,8 / 220,6 ps | 228,8 / 316,2 ps | 124,6 / 169,9 ps | 0,0223 / 0,0292 pJ |
| CFSR_FB_OPT2 | 38 | 8,88 µm | 41,7 µm² | 11,25 × 8,37 = 94,2 µm² | 138,0 / 203,8 ps | 195,3 / 290,5 ps | 107,8 / 157,5 ps | 0,0208 / 0,0285 pJ |

Năng lượng SS trước layout 0,0190 pJ, FF 0,0234 pJ. Layout: Encounter (UTIL 0,9, MARG 1,4, vòng nguồn 0,3 µm như CFSR_FB_OPT),
DRC 0 lỗi, LVS Match, view av_extracted 196 điện trở và 201 tụ. Ba cell mới XNOR2_TG, NOR3_LP, AOI21_LP: DRC 0 lỗi, LVS Match.

### 16.3 Cell mới (ADE L, trước layout, đều 9/9 vector)

| Cell | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN | Cell cũ cùng chức năng (NN) |
|---|---|---|---|---|---|
| NOR3_LP (tải FO4) | 46,1 ps | 65,2 ps | 36,3 ps | 0,0020 pJ | NOR3_X1: 39,1 ps, 0,0021 pJ |
| AOI21_LP (tải FO4) | 39,3 ps | 54,1 ps | 31,5 ps | 0,0030 pJ | AOI21_X1: 31,9 ps, 0,0030 pJ |
| XNOR2_TG (tải FO4) | 43,7 ps | 59,7 ps | 35,3 ps | 0,0054 pJ | XNOR2_X1: 53,4 ps, 0,0079 pJ |
| XNOR2_TG so sánh (ngõ vào qua 2 INV đệm) | 70,7 ps | 98,0 ps | 56,3 ps | 0,0102 pJ | XNOR2_X1: 84,0 ps, 0,0109 pJ |

NOR3_LP và AOI21_LP đứng riêng chậm hơn bản 0,48 µm vì pMOS nhỏ hơn. Trong CFSR_FB_OPT2, NOR3 nằm ở nhánh còn dư thời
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

## 17. CFSR_FB_OPT3: tối ưu theo tải thật (36T)

Tải thật của FB (đọc từ netlist nhóm): TV4 nối FB vào ngõ D của một flip-flop TSPC_DFF_R (TV2) trong `TSPC_CFSR_8bit`;
ngõ D chỉ vào cổng pMOS 0,48 µm và nMOS 0,24 µm, tương đương khoảng 2 cổng INV_X1. BILBO của TV5 có mạng hồi tiếp riêng.
Testbench tải thật: `tb/tb_CFSR_FB_OPT2_tai.scs`, `tb/tb_CFSR_FB_OPT3_tai.scs` (2 INV_X1 ở FB); bản `tb_CFSR_FB_OPT3.scs` giữ tải 4 INV_X1 như các khối khác.

### 17.1 Thay đổi so với CFSR_FB_OPT2

| Vị trí | CFSR_FB_OPT2 | CFSR_FB_OPT3 |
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
| CFSR_FB_OPT2 | 38 | 41,7 µm² | 11,25 × 8,37 = 94,2 µm² | 4 INV | 138,0 / 203,8 ps | 195,3 / 290,5 ps | 107,8 / 157,5 ps | 0,0208 / 0,0285 pJ |
| CFSR_FB_OPT3 | 36 | 40,2 µm² | 10,95 × 8,37 = 91,7 µm² | 4 INV | 138,9 / 193,8 ps | 196,1 / 277,1 ps | 108,9 / 151,6 ps | 0,0199 / 0,0267 pJ |
| CFSR_FB_OPT2 | 38 | | | 2 INV (tải thật) | 125,1 / 192,3 ps | 176,1 / 274,5 ps | 97,8 / 148,5 ps | 0,0162 / 0,0232 pJ |
| CFSR_FB_OPT3 | 36 | | | 2 INV (tải thật) | 119,1 / 177,6 ps | 170,8 / 256,5 ps | 93,7 / 138,3 ps | 0,0154 / 0,0217 pJ |

Sau layout, với tải thật, CFSR_FB_OPT3 nhanh hơn CFSR_FB_OPT2 7,6 % (NN), 6,6 % (SS), 6,9 % (FF), ít hơn 6,5 % năng lượng,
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

Trễ NN sau layout tăng 8 % (NOR3_LP, NOR3_LP30) đến 22 và 23 % (XNOR2_TG6, XOR2_TG6B). Ảnh `anh/ade_l/<CELL>_<góc>_post.png`, `anh/viva_ade/<CELL>_<góc>_post.png`,
log `log/<CELL>_<góc>_post.log`, netlist RCX `layout/rcx/<CELL>_rcx.scs`.

## 18. Tổng hợp mọi phiên bản khối hồi tiếp

### 18.1 Số liệu sau layout (tải 4 INV_X1, ADE L, 256/256 vector ở NN, SS, FF)

| Phiên bản | Hướng tối ưu | Transistor | Tổng W | Diện tích cell | Khung layout | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|---|---|---|
| CFSR_FB_CMOS | đối chứng | 74 | 21,48 µm | 83,5 µm² | 323,8 µm² | 259,5 ps | 367,8 ps | 202,1 ps | 0,0367 pJ |
| CFSR_FB | kiến trúc (ZERO7, XOR 6T tầng đầu) | 56 | 15,84 µm | 62,6 µm² | 271,9 µm² | 251,9 ps | 356,6 ps | 196,7 ps | 0,0334 pJ |
| CFSR_FB_6T3 | cấu trúc cổng (3 XOR 6T) | 50 | 13,68 µm | 56,6 µm² | 254,5 µm² | 261,7 ps | 371,1 ps | 203,9 ps | 0,0321 pJ |
| CFSR_FB_6T4 | cấu trúc cổng (4 XOR 6T) | 44 | 11,52 µm | 50,7 µm² | 237,2 µm² | 291,7 ps | 416,0 ps | 227,0 ps | 0,0391 pJ |
| CFSR_FB_OPT | logic (AOI21, bỏ Q5) | 42 | 12,12 µm | 44,7 µm² | 99,2 µm² | 220,6 ps | 316,2 ps | 169,9 ps | 0,0292 pJ |
| CFSR_FB_OPT2 | kiến trúc tầng cuối, kích thước | 38 | 8,88 µm | 41,7 µm² | 94,2 µm² | 203,8 ps | 290,5 ps | 157,5 ps | 0,0285 pJ |
| CFSR_FB_OPT3 | theo tải thật, kích thước | 36 | 8,88 µm | 40,2 µm² | 91,7 µm² | 193,8 ps | 277,1 ps | 151,6 ps | 0,0267 pJ |

Khung layout của bốn bản đầu đặt và đi dây với mật độ lõi 0,6, vòng nguồn 0,6 µm; các bản OPT với mật độ 0,9, vòng nguồn 0,3 µm
(cùng cấu hình này CFSR_FB chiếm 123,8 µm²). Tổng W của CFSR_FB_6T3, CFSR_FB_6T4, CFSR_FB_OPT3 cộng từ kích thước trong netlist.
So với CFSR_FB_CMOS, CFSR_FB_OPT3 ít hơn 51 % transistor, 52 % diện tích cell, 25 % trễ (NN và SS), 27 % năng lượng.
Bản chọn là CFSR_FB_OPT3; TV4 đã dùng bản này trong LFSR 8 bit (nhánh `module/LFSR-8BIT-PRPG(4)`).

### 18.2 Bằng chứng của từng phiên bản

| Phiên bản | Schematic, symbol | Ảnh ADE L | Log CIW | Layout, DRC/LVS |
|---|---|---|---|---|
| CFSR_FB_CMOS, CFSR_FB, CFSR_FB_OPT | `anh/schematic/`, `anh/symbol/` | `anh/ade_l/<tên>_<góc>[_post].png` | `log/<tên>_<góc>[_post].log` | `layout/hinh/`, `anh/drc_lvs/`, `layout/assura/` |
| CFSR_FB_6T3, CFSR_FB_6T4 | `anh/schematic/`, `anh/symbol/` | `anh/ade_l/<tên>_<góc>[_post].png` | `log/bien_the.log`, `log/bien_the_post.log` | `anh/drc_lvs/`, `layout/gds/` |
| CFSR_FB_OPT2, CFSR_FB_OPT3 | `anh/schematic/`, `anh/symbol/` | `anh/ade_l/<tên>[_tai]_<góc>[_post].png` | `log/<tên>[_tai]_<góc>[_post].log` | `layout/hinh/`, `anh/drc_lvs/`, `layout/gds/` |

### 18.3 Số lần chạy ADE L

208 lần, đều PASS, mỗi lần có ảnh ADE L trong `anh/ade_l/` và ảnh dạng sóng ViVA trong `anh/viva_ade/`: 114 lần bộ testbench chính (mục 14), 31 lần ở mục 15 (log `bien_the*.log`),
45 lần cho 6 cell mới và CFSR_FB_OPT2, CFSR_FB_OPT3 (mục 16, 17). Log CIW của 45 lần chạy này (CFSR_FB_OPT2, CFSR_FB_OPT3: tải 4 INV và tải thật, 3 góc, trước và sau layout; 6 cell mới: 3 góc) in lại từ kết quả mô phỏng bằng `tbReport` trong `tb_ade.il`, số trùng bảng mục 16.2, 16.3, 17.2, 17.3. Thêm 18 lần sau layout của 6 cell mới (mục 17.4, 3 góc), log CIW cắt từ CDS.log của phiên chạy.

Báo cáo Word đầy đủ (schematic, cách tối ưu, mọi phiên bản kèm ảnh): `docs/BAO_CAO_TV3.docx`.
