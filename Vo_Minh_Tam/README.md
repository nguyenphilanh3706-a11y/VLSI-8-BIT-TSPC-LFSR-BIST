# TV3: cổng XOR, thư viện cổng cơ bản, CFSR (Võ Minh Tâm)

Công nghệ gpdk090, VDD 1,2 V, Spectre, Assura 4.1, Encounter. Chân nguồn thống nhất của nhóm: VDD, GND.

## Đã làm được

| Hạng mục | Kết quả |
|---|---|
| Cổng XOR2 | 3 cấu trúc: CMOS tĩnh 12T (XOR2_X1), cổng truyền 8T (XOR2_TG), cổng truyền 6T (XOR2_TG6); so sánh trễ, năng lượng, diện tích ở NN/SS/FF, tải FO4 và FO8, trước và sau layout |
| Thư viện cổng cơ bản | INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, AOI21_X1, XNOR2_X1; testbench từng cell PASS cả 3 corner |
| Mạng hồi tiếp LFSR | XORTAP8: FB = Q0 ^ Q5 ^ Q6 ^ Q7 (đa thức 1 + x + x^6 + x^7 + x^8), 24T thay cho 36T |
| Chống kẹt trạng thái 0 | ZERO7 (phát hiện Q0..Q6 = 0) và CFSR_FB: LFSR 255 trạng thái thành 256 trạng thái, đúng 256/256 tổ hợp |
| Bản tối ưu | CFSR_FB_OPT (42T): cùng hàm CFSR_FB, gộp nhánh phát hiện 0 vào cổng AOI21; XOR2_X1 layout nén 17 xuống 15 cột |
| Bản tối ưu 2 | CFSR_FB_OPT2 (38T): tầng cuối XNOR cổng truyền 8T (XNOR2_TG), NOR3 và AOI21 pMOS 0,36 µm; so với CFSR_FB_OPT nhanh hơn 8 đến 15 %, ít năng lượng hơn, khung layout 94,2 µm² thay cho 99,2 µm² (`docs/KET_QUA_TV3.md` mục 16) |
| Bản tối ưu 3 | CFSR_FB_OPT3 (36T): tối ưu theo tải thật (ngõ D của một flip-flop TSPC); x2 bằng XNOR 6T, tầng cuối XOR 6T có cổng đảo trong cỡ 2, NOR3 pMOS 0,30 µm; sau layout nhanh hơn OPT2 6,6 đến 7,6 % và ít hơn 6,5 % năng lượng ở tải thật, khung 91,7 µm² (`docs/KET_QUA_TV3.md` mục 17) |
| Cellview | 15 cell lá và 10 khối (giữ mọi bản tinh chỉnh) có đủ schematic, symbol, layout, av_extracted trong cùng thư viện TV3_CELLS; ảnh chụp Virtuoso schematic, symbol, DRC/LVS cho từng cell ở `anh/` |
| Kiểm tra vật lý | DRC 0 lỗi, LVS Match với netlist xuất từ schematic Virtuoso cho mọi cell và khối |
| Chống kẹt trong vòng kín | khối sau layout + flip-flop mẫu, 1 GHz: LFSR thuần kẹt ở 00000000, CFSR tự thoát và đi đủ 256 trạng thái ở NN/SS/FF |
| Mô phỏng sau layout | Trích R + C bằng Assura RCX, mọi testbench PASS ở NN/SS/FF |
| Báo cáo | Phần Chương 3 (mạng hồi tiếp, XOR, chống kẹt trạng thái 0, tối ưu); báo cáo riêng TV3 `docs/BAO_CAO_TV3.docx` (schematic, cách tối ưu, mọi phiên bản kèm số liệu và ảnh Virtuoso) |

## Đối chiếu việc được giao

| Việc trong kế hoạch | File bàn giao |
|---|---|
| Schematic, Symbol, Layout, Extracted của INV, NAND2, NOR2, XOR2 | `cadence/TV3_CELLS`: INV_X1, NAND2_X1, NOR2_X1, XOR2_X1, XOR2_TG, XOR2_TG6 |
| XOR2 CMOS 12T và cổng truyền 6T/8T, chọn bản tối ưu | `docs/KET_QUA_TV3.md` mục 1, 9, 11; chọn XOR2_TG6 cho tầng đầu, XOR CMOS/XNOR CMOS cho tầng lái ngõ D |
| Mạch CFSR theo Hình 15.19b, hoạt động đúng | `cadence/TV3_CELLS`: CFSR_FB, CFSR_FB_CMOS, CFSR_FB_6T3, CFSR_FB_6T4, CFSR_FB_OPT, CFSR_FB_OPT2, CFSR_FB_OPT3; `tb/tb_CFSR_loop_*.scs` |
| Tuần 1: dạng sóng chứng minh bảng chân trị | `anh/dang_song/`; testbench schematic `tb_<CELL>` trong TV3_CELLS |
| Tuần 2: trễ và công suất XOR2 tải 8 bit | `docs/KET_QUA_TV3.md` mục 9, 11; `tb_XOR2_FO8` |
| Tuần 3: stick diagram | `anh/stick/` (vẽ từ layout) |
| Tuần 3: layout, ảnh DRC 0 lỗi và LVS Match, diện tích | `anh/drc_lvs/` (mọi cell có layout), `layout/assura/cell_view/`, `docs/KET_QUA_TV3.md` mục 7 |
| Tuần 4: phần Chương 3 | `docs/BAO_CAO_CHUONG3_TV3.docx`, `docs/BAO_CAO_CHUONG3_TV3.md`; báo cáo TV3 đầy đủ `docs/BAO_CAO_TV3.docx` |
| Cung cấp thư viện cổng cho nhóm | `cadence/`, cách dùng ở `docs/HUONG_DAN_TV3.md` mục 6 |

## Số liệu chính (sau layout, corner NN, đo bằng ADE L, khối cần thử dùng view av_extracted)

| Cell / khối | Transistor | Diện tích cell (µm²) | Trễ | Năng lượng |
|---|---|---|---|---|
| XOR2_X1 (CMOS 12T) | 12 | 13,41 (bản nén 11,92) | 100,1 ps | 0,0125 pJ |
| XOR2_TG (8T) | 8 | 8,94 | 91,6 ps | 0,0134 pJ |
| XOR2_TG6 (6T) | 6 | 7,45 | 90,8 ps | 0,0117 pJ |
| XORTAP8 | 24 | 28,3 | 171,4 ps | 0,0186 pJ |
| CFSR_FB_CMOS (đối chứng) | 74 | 83,5 | 259,5 ps (SS 367,8 ps) | 0,0367 pJ |
| CFSR_FB | 56 | 62,6 | 251,9 ps (SS 356,6 ps) | 0,0334 pJ |
| CFSR_FB_6T3 (đối chứng) | 50 | 56,6 | 261,7 ps (SS 371,1 ps) | 0,0321 pJ |
| CFSR_FB_6T4 (đối chứng) | 44 | 50,7 | 291,7 ps (SS 416,0 ps) | 0,0391 pJ |
| CFSR_FB_OPT (tối ưu) | 42 | 44,7 | 220,6 ps (SS 316,2 ps) | 0,0292 pJ |
| CFSR_FB_OPT2 | 38 | 41,7 | 203,8 ps (SS 290,5 ps) | 0,0285 pJ |
| CFSR_FB_OPT3 (bản chọn) | 36 | 40,2 | 193,8 ps (SS 277,1 ps) | 0,0267 pJ |

So với CFSR_FB, CFSR_FB_OPT giảm 25 % transistor, 29 % diện tích cell, 12 % trễ, 13 % năng lượng;
khung layout cả vòng nguồn 99,2 µm² (CFSR_FB: 271,9 µm²; cùng cấu hình P&R mới: 123,8 µm²).
So sánh đầy đủ: `docs/KET_QUA_TV3.md` mục 10, 16, 17, tổng hợp mọi phiên bản ở mục 18.
CFSR_FB_OPT3 với tải thật (ngõ D của một flip-flop TSPC, khoảng 2 INV_X1) sau layout: 177,6 ps (NN), 256,5 ps (SS), 0,0217 pJ.
Hai phương án dùng nhiều XOR 6T được giữ làm đối chứng (đo trước layout, ADE L, NN): CFSR_FB_6T3 (50T) 175,8 ps, 0,0235 pJ; CFSR_FB_6T4 (44T) 192,2 ps, 0,0274 pJ; so với CFSR_FB 174,2 ps, 0,0247 pJ và CFSR_FB_OPT 160,8 ps, 0,0223 pJ (`docs/KET_QUA_TV3.md` mục 15.3). Sau layout (NN): CFSR_FB_6T3 261,7 ps, 0,0321 pJ; CFSR_FB_6T4 291,7 ps, 0,0391 pJ.

## Thư mục

| Thư mục / file | Nội dung |
|---|---|
| `cells/` | netlist và testbench 15 cell lá (testbench chạy trong ADE L qua `TB_<CELL>`) |
| `blocks/` | XORTAP8, ZERO7, CFSR_FB, CFSR_FB_OPT, CFSR_FB_OPT2, CFSR_FB_OPT3 và bản đối chứng CMOS (CFSR_FB_6T3, CFSR_FB_6T4 nằm trong `tb/tb_CFSR_FB_6T*.scs`) |
| `tb/` | testbench khối, so sánh XOR/XNOR (FO4, FO8), vòng kín; corner chọn trong ADE L |
| `cadence/` | thư viện Virtuoso TV3_CELLS, TV3_BLK, TV3_BLK6, TV3_BLKO2, TV3_BLKO3, TV3_OPT và `cds.lib` |
| `layout/gds/` | GDS cell lá, cell lấp (FILL), khối; `*_OPT.gds` là bản tối ưu |
| `layout/assura/` | báo cáo DRC/LVS khối; `cell_view/` là báo cáo của từng cellview trong thư viện |
| `layout/cdl/` | netlist xuất từ schematic Virtuoso, dùng cho LVS |
| `layout/rcx/` | netlist trích ký sinh (đối chiếu với view `av_extracted` dùng khi test sau layout) |
| `layout/hinh/` | ảnh layout vẽ từ GDS |
| `anh/` | ảnh chụp Virtuoso (schematic, dạng sóng, DRC/LVS) và stick diagram |
| `docs/KET_QUA_TV3.md` | bảng kết quả đầy đủ |
| `docs/HUONG_DAN_TV3.md` | mô tả cell, cách chạy testbench, ADE L, layout |
| `docs/HUONG_DAN_TEST.md` | cách test bằng ADE L + ViVA: chuẩn bị từ repo, tụ ký sinh, năng lượng, mức ra, dòng, trễ, từng bước ADE L |
| `docs/huong_dan/` | từng cell / khối: công thức vào-ra, bảng sự thật, cấu trúc, cách test (CELL_CO_BAN, XOR2, XORTAP8, ZERO7, CFSR_FB, CFSR_FB_OPT, CFSR_LOOP) |
| `cadence/tb_ade.il` | hàm Virtuoso dựng testbench `TB_*`, phiên ADE L, chấm từng vector, vẽ ViVA |
| `tb/pwl/` | dạng sóng vào (nguồn vpwlf) của các testbench `TB_*` |
| `log/` | bảng từng vector (log CIW) của 169 lần chạy ADE L (114 lần bộ chính, `bien_the*.log` 31 lần, CFSR_FB_OPT2 và CFSR_FB_OPT3 24 lần); 21 lần chạy của 6 cell mới chỉ có ảnh trong `anh/ade_l/` |
| `anh/ade_l/`, `anh/viva_ade/` | ảnh ADE L (bảng Outputs) + ViVA của cả 190 lần chạy; ảnh dạng sóng ViVA riêng của 114 lần chạy bộ chính |
| `docs/BAO_CAO_CHUONG3_TV3.md`, `.docx` | phần Chương 3 của báo cáo nhóm |
| `docs/BAO_CAO_TV3.docx` | báo cáo riêng TV3: thiết kế schematic, cách tối ưu, mọi phiên bản (số liệu, ảnh ADE L, DRC/LVS) |
| `docs/TAI_LIEU_THAM_KHAO.md` | sách và bài báo tham khảo (chuẩn APA), đoạn lấy từ mỗi tài liệu và lý do |

Thư viện Virtuoso trong `cadence/`: `TV3_CELLS` (cell lá và khối, đủ 4 view), `TV3_BLK`, `TV3_BLK6`, `TV3_BLKO2`, `TV3_BLKO3`
(layout cell con và via của các khối, phải giữ kèm), `TV3_OPT` (XOR2_X1 bản nén). Mở: `cd cadence && virtuoso &` (cần cài sẵn gpdk090 v4.6).

## Còn lại

- TV4 đã dùng CFSR_FB_OPT3 trong LFSR 8 bit (nhánh `module/LFSR-8BIT-PRPG(4)`). Còn đo trễ đường hồi tiếp và f_max
  khi ghép với flip-flop TSPC thật; vòng kín của TV3 mô phỏng bằng flip-flop mẫu lý tưởng nên chưa phải số f_max của hệ thống.
