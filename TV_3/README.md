# TV3: cổng XOR, thư viện cổng cơ bản, CFSR (Võ Minh Tâm)

Công nghệ gpdk090, VDD 1,2 V, Spectre, Assura 4.1, Encounter. Chân nguồn thống nhất của nhóm: VDD, GND.

## Đã làm được

| Hạng mục | Kết quả |
|---|---|
| Cổng XOR2 | 3 cấu trúc: CMOS tĩnh 12T (XOR2_X1), cổng truyền 8T (XOR2_TG), cổng truyền 6T (XOR2_TG6); so sánh trễ, năng lượng, diện tích ở NN/SS/FF, tải FO4 và FO8, trước và sau layout |
| Thư viện cổng cơ bản | INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, AOI21_X1, XNOR2_X1; testbench từng cell PASS cả 3 corner |
| Mạng hồi tiếp LFSR | XORTAP8: FB = Q0 ^ Q5 ^ Q6 ^ Q7 (đa thức 1 + x + x^6 + x^7 + x^8), 24T thay cho 36T |
| Chống kẹt trạng thái 0 | ZERO7 (phát hiện Q0..Q6 = 0) và V2 (CFSR_FB): LFSR 255 trạng thái thành 256 trạng thái, đúng 256/256 tổ hợp |
| Bản tối ưu | V5 (CFSR_FB_OPT) (42T): cùng hàm V2 (CFSR_FB), gộp nhánh phát hiện 0 vào cổng AOI21; XOR2_X1 layout nén 17 xuống 15 cột |
| Bản tối ưu 2 | V6 (CFSR_FB_OPT2) (38T): tầng cuối XNOR cổng truyền 8T (XNOR2_TG), NOR3 và AOI21 pMOS 0,36 µm; so với V5 (CFSR_FB_OPT) nhanh hơn 8 đến 15 %, ít năng lượng hơn, khung layout 94,2 µm² thay cho 99,2 µm² (`docs/KET_QUA_TV3.md` mục 16) |
| Bản tối ưu 3 | V7 (CFSR_FB_OPT3) (36T): tối ưu theo tải thật (ngõ D của một flip-flop TSPC); x2 bằng XNOR 6T, tầng cuối XOR 6T có cổng đảo trong cỡ 2, NOR3 pMOS 0,30 µm; sau layout nhanh hơn V6 (OPT2) 6,6 đến 7,6 % và ít hơn 6,5 % năng lượng ở tải thật, khung 91,7 µm² (`docs/KET_QUA_TV3.md` mục 17) |
| Cellview | 15 cell lá và 10 khối (giữ mọi bản tinh chỉnh) có đủ schematic, symbol, layout, av_extracted trong cùng thư viện TV3_CELLS; ảnh chụp Virtuoso schematic, symbol, DRC/LVS cho từng cell ở `anh/` |
| Kiểm tra vật lý | DRC 0 lỗi, LVS Match với netlist xuất từ schematic Virtuoso cho mọi cell và khối |
| Chống kẹt trong vòng kín | khối sau layout + flip-flop mẫu, 1 GHz: LFSR thuần kẹt ở 00000000, CFSR tự thoát và đi đủ 256 trạng thái ở NN/SS/FF |
| Mô phỏng sau layout | Trích R + C bằng Assura RCX, mọi testbench PASS ở NN/SS/FF; 6 cell mới của OPT2/OPT3 trễ NN tăng 7,8 đến 22,5 % (`docs/KET_QUA_TV3.md` mục 17.4, báo cáo Bảng 5.5) |
| Tối ưu tpd (tuần 2-3) | 31 phiên bản mới V8 (CFSR_FB_OPT4) đến V38 (OPT19), dùng cả Q và QB của flip-flop TSPC_DFF_R (TV2). Bản chọn V34 (CFSR_FB_OPT16) (35T): cả đường 85,07 ps trước layout, nhanh hơn V7 (OPT3) 27,5 % ở cùng mạch thử 1 ns (`Update.md` mục 1 đến 6, `docs/KET_QUA_TV3.md` mục 20) |
| Layout 4 bản tốt nhất | V34 (OPT16), V28 (OPT13), V31 (OPT15), V24 (OPT11): 20 cell lá mới (thư viện TV3_L4) và 8 khối đặt, đi dây bằng Encounter (1 hàng và 3 hàng), DRC 0 lỗi, LVS khớp, RCX; V34 (OPT16) 1 hàng sau layout tpd 82,02 ps, cả đường 134,50 ps (`docs/KET_QUA_TV3.md` mục 21) |
| Ghép với TV2, TV5 | TV2 dùng tải V34 đo DFF và vẽ layout TSPC_DFF_R_OPT; TV5 ghép V34 với TSPC_DFF_R_OPT trong BILBO, sau layout đúng 256 trạng thái ở NN/SS/FF (`docs/KET_QUA_TV3.md` mục 22) |
| Thư viện TV3_L4, Monte Carlo, SS/FF | `cadence/TV3_L4` đủ 4 view cho 24 cell; Monte Carlo ADE XL 100 điểm (V34 tpd 58,59 ± 6,67 ps); sau layout V34 SS 118,24 ps, FF 62,57 ps (`docs/KET_QUA_TV3.md` mục 23) |
| Tên phiên bản V1..V38 | Mỗi phiên bản một số duy nhất, bảng đối chiếu tên cũ trong `docs/TEN_PHIEN_BAN.md`; V34 (OPT16) = V34, V28 (OPT13) = V28, V31 (OPT15) = V31, V24 (OPT11) = V24 |
| Báo cáo | Phần Chương 3 (mạng hồi tiếp, XOR, chống kẹt trạng thái 0, tối ưu); báo cáo riêng TV3 `docs/BAO_CAO_TV3.docx` (schematic, cách tối ưu, mọi phiên bản kèm số liệu và ảnh Virtuoso) |

## Đối chiếu việc được giao

| Việc trong kế hoạch | File bàn giao |
|---|---|
| Schematic, Symbol, Layout, Extracted của INV, NAND2, NOR2, XOR2 | `cadence/TV3_CELLS`: INV_X1, NAND2_X1, NOR2_X1, XOR2_X1, XOR2_TG, XOR2_TG6 |
| XOR2 CMOS 12T và cổng truyền 6T/8T, chọn bản tối ưu | `docs/KET_QUA_TV3.md` mục 1, 9, 11; chọn XOR2_TG6 cho tầng đầu, XOR CMOS/XNOR CMOS cho tầng lái ngõ D |
| Mạch CFSR theo Hình 15.19b, hoạt động đúng | `cadence/TV3_CELLS`: V2 (CFSR_FB), V1 (CFSR_FB_CMOS), V3 (CFSR_FB_6T3), V4 (CFSR_FB_6T4), V5 (CFSR_FB_OPT), V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3); `tb/tb_CFSR_loop_*.scs` |
| Tuần 1: dạng sóng chứng minh bảng chân trị | `anh/dang_song/`; testbench schematic `tb_<CELL>` trong TV3_CELLS, ảnh schematic mọi testbench ADE L `anh/schematic_tb/`; chứng minh vào/ra XOR2 và sụt áp cổng truyền (`tb/tb_tg_sut_ap.scs`, `anh/tg_drop/`, `docs/KET_QUA_TV3.md` mục 19) |
| Tuần 2: trễ và công suất XOR2 tải 8 bit | `docs/KET_QUA_TV3.md` mục 9, 11; `tb_XOR2_FO8` |
| Tuần 3: stick diagram | `anh/stick/` (vẽ từ layout) |
| Tuần 3: layout, ảnh DRC 0 lỗi và LVS Match, diện tích | `anh/drc_lvs/` (mọi cell có layout), `layout/assura/cell_view/`, `docs/KET_QUA_TV3.md` mục 7 |
| Tuần 4: phần Chương 3 | `docs/BAO_CAO_CHUONG3_TV3.docx`, `.pdf`, `.md`; báo cáo TV3 đầy đủ `docs/BAO_CAO_TV3.docx`, `.pdf`; slide tuần 1-2 `docs/SLIDE_TV3_TUAN1_2.pptx` |
| Cung cấp thư viện cổng cho nhóm | `cadence/`, cách dùng ở `docs/HUONG_DAN_TV3.md` mục 6 |

## Số liệu chính (sau layout, corner NN, đo bằng ADE L, khối cần thử dùng view av_extracted)

| Cell / khối | Transistor | Diện tích cell (µm²) | Trễ | Năng lượng |
|---|---|---|---|---|
| XOR2_X1 (CMOS 12T) | 12 | 13,41 (bản nén 11,92) | 100,1 ps | 0,0125 pJ |
| XOR2_TG (8T) | 8 | 8,94 | 91,6 ps | 0,0134 pJ |
| XOR2_TG6 (6T) | 6 | 7,45 | 90,8 ps | 0,0117 pJ |
| XORTAP8 | 24 | 28,3 | 171,4 ps | 0,0186 pJ |
| V1 (CFSR_FB_CMOS) (đối chứng) | 74 | 83,5 | 259,5 ps (SS 367,8 ps) | 0,0367 pJ |
| V2 (CFSR_FB) | 56 | 62,6 | 251,9 ps (SS 356,6 ps) | 0,0334 pJ |
| V3 (CFSR_FB_6T3) (đối chứng) | 50 | 56,6 | 261,7 ps (SS 371,1 ps) | 0,0321 pJ |
| V4 (CFSR_FB_6T4) (đối chứng) | 44 | 50,7 | 291,7 ps (SS 416,0 ps) | 0,0391 pJ |
| V5 (CFSR_FB_OPT) (tối ưu) | 42 | 44,7 | 220,6 ps (SS 316,2 ps) | 0,0292 pJ |
| V6 (CFSR_FB_OPT2) | 38 | 41,7 | 203,8 ps (SS 290,5 ps) | 0,0285 pJ |
| V7 (CFSR_FB_OPT3) (bản chọn) | 36 | 40,2 | 193,8 ps (SS 277,1 ps) | 0,0267 pJ |

So với V2 (CFSR_FB), V5 (CFSR_FB_OPT) giảm 25 % transistor, 29 % diện tích cell, 12 % trễ, 13 % năng lượng;
khung layout cả vòng nguồn 99,2 µm² (V2 (CFSR_FB): 271,9 µm²; cùng cấu hình P&R mới: 123,8 µm²).
So sánh đầy đủ: `docs/KET_QUA_TV3.md` mục 10, 16, 17, tổng hợp mọi phiên bản ở mục 18.
V7 (CFSR_FB_OPT3) với tải thật (ngõ D của một flip-flop TSPC, khoảng 2 INV_X1) sau layout: 177,6 ps (NN), 256,5 ps (SS), 0,0217 pJ, nhanh hơn V6 (CFSR_FB_OPT2) (192,3 ps, 274,5 ps, 0,0232 pJ).
Kết luận: V7 (CFSR_FB_OPT3) là phiên bản tốt nhất, đứng đầu mọi cột của bảng trên (transistor, diện tích, trễ, năng lượng); ở góc FF cũng nhanh nhất (151,6 ps).
Hai phương án dùng nhiều XOR 6T được giữ làm đối chứng (đo trước layout, ADE L, NN): V3 (CFSR_FB_6T3) (50T) 175,8 ps, 0,0235 pJ; V4 (CFSR_FB_6T4) (44T) 192,2 ps, 0,0274 pJ; so với V2 (CFSR_FB) 174,2 ps, 0,0247 pJ và V5 (CFSR_FB_OPT) 160,8 ps, 0,0223 pJ (`docs/KET_QUA_TV3.md` mục 15.3). Sau layout (NN): V3 (CFSR_FB_6T3) 261,7 ps, 0,0321 pJ; V4 (CFSR_FB_6T4) 291,7 ps, 0,0391 pJ.

## Thư mục

| Thư mục / file | Nội dung |
|---|---|
| `cells/` | netlist và testbench 15 cell lá (testbench chạy trong ADE L qua `TB_<CELL>`) |
| `blocks/` | XORTAP8, ZERO7, V2 (CFSR_FB), V5 (CFSR_FB_OPT), V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3) và bản đối chứng CMOS (V3 (CFSR_FB_6T3), V4 (CFSR_FB_6T4) nằm trong `tb/tb_CFSR_FB_6T*.scs`) |
| `tb/` | testbench khối, so sánh XOR/XNOR (FO4, FO8), vòng kín; corner chọn trong ADE L |
| `cadence/` | thư viện Virtuoso TV3_CELLS, TV3_BLK, TV3_BLK6, TV3_BLKO2, TV3_BLKO3, TV3_OPT và `cds.lib` |
| `layout/gds/` | GDS cell lá, cell lấp (FILL), khối; `*_OPT.gds` là bản tối ưu |
| `layout/assura/` | báo cáo DRC/LVS khối; `cell_view/` là báo cáo của từng cellview trong thư viện |
| `layout/cdl/` | netlist xuất từ schematic Virtuoso, dùng cho LVS |
| `layout/rcx/` | netlist trích ký sinh (đối chiếu với view `av_extracted` dùng khi test sau layout) |
| `layout/hinh/` | ảnh layout vẽ từ GDS |
| `anh/` | ảnh chụp Virtuoso (schematic, dạng sóng, DRC/LVS) và stick diagram; `anh/schematic_tb/` schematic các testbench TB_*, `anh/tg_drop/` dạng sóng ViVA sụt áp qua transistor truyền; `anh/layout/` layout 7 phiên bản V2 (CFSR_FB) chụp trong Virtuoso (schematic, symbol của mọi phiên bản V2 (CFSR_FB) và XORTAP8 chụp lại ngày 7/12) |
| `blocks/CFSR_FB_OPT4.scs` .. `CFSR_FB_OPT19.scs` | 31 phiên bản tối ưu tpd tuần 3 (`_goc` là bản trước khi chỉnh W) |
| `tb/tb_CFSR_FB_<bản>_1ns.scs` | mạch thử 1 ns mỗi trạng thái, ngõ vào qua 2 INV, dùng Q và Qn, tải 2 INV_X1, chạy độc lập bằng Spectre |
| `tb/tb_CFSR_FB_O16_PL_1ns.scs` ... | cùng mạch thử với khối sau layout (RCX); `_3H_` là bản xếp 3 hàng. O16, O13, O15, O11 ứng với V34 (OPT16), V28 (OPT13), V31 (OPT15), V24 (OPT11) |
| `layout/gds/CFSR_FB_O*.gds`, `*_O1[1356].gds` | GDS 4 khối (1 hàng, `_3H` 3 hàng) và 20 cell lá thư viện TV3_L4; CDL ở `layout/cdl/`, DRC/LVS ở `layout/assura/`, RCX ở `layout/rcx/` |
| `Update.md` | nhật ký thay đổi theo tuần |
| `docs/KET_QUA_TV3.md` | bảng kết quả đầy đủ |
| `docs/HUONG_DAN_TV3.md` | mô tả cell, cách chạy testbench, ADE L, layout |
| `docs/HUONG_DAN_TEST.md` | cách test bằng ADE L + ViVA: chuẩn bị từ repo, tụ ký sinh, năng lượng, mức ra, dòng, trễ, từng bước ADE L |
| `docs/huong_dan/` | từng cell / khối: công thức vào-ra, bảng sự thật, cấu trúc, cách test (CELL_CO_BAN, XOR2, XORTAP8, ZERO7, V2 (CFSR_FB), V5 (CFSR_FB_OPT), CFSR_LOOP) |
| `cadence/tb_ade.il` | hàm Virtuoso dựng testbench `TB_*`, phiên ADE L, chấm từng vector, vẽ ViVA |
| `tb/pwl/` | dạng sóng vào (nguồn vpwlf) của các testbench `TB_*` |
| `log/` | bảng từng vector (log CIW) của cả 208 lần chạy ADE L (114 lần bộ chính, `bien_the*.log` 31 lần, V6 (CFSR_FB_OPT2) và V7 (CFSR_FB_OPT3) 24 lần, 6 cell mới 21 lần trước layout và 18 lần sau layout) |
| `anh/ade_l/`, `anh/viva_ade/` | ảnh ADE L (bảng Outputs) + ViVA và ảnh dạng sóng ViVA riêng (`tbView`) của cả 208 lần chạy |
| `docs/BAO_CAO_CHUONG3_TV3.md`, `.docx`, `.pdf` | phần Chương 3 của báo cáo nhóm |
| `docs/BAO_CAO_TV3.docx`, `.pdf` | báo cáo riêng TV3: thiết kế schematic, chứng minh XOR2 và sụt áp cổng truyền, cách tối ưu, mọi phiên bản (số liệu, ảnh ADE L, DRC/LVS) |
| `docs/SLIDE_TV3_TUAN1_2.pptx` | slide báo cáo tuần 1-2 |
| `docs/TAI_LIEU_THAM_KHAO.md` | sách và bài báo tham khảo (chuẩn APA), đoạn lấy từ mỗi tài liệu và lý do |

Thư viện Virtuoso trong `cadence/`: `TV3_CELLS` (cell lá và khối, đủ 4 view), `TV3_BLK`, `TV3_BLK6`, `TV3_BLKO2`, `TV3_BLKO3`
(layout cell con và via của các khối, phải giữ kèm), `TV3_OPT` (XOR2_X1 bản nén). Mở: `cd cadence && virtuoso &` (cần cài sẵn gpdk090 v4.6).

## Còn lại

- TV4 đã dùng V7 (CFSR_FB_OPT3) trong LFSR 8 bit (nhánh `module/LFSR-8BIT-PRPG(4)`). Còn đo trễ đường hồi tiếp và f_max
  khi ghép với flip-flop TSPC thật; vòng kín của TV3 mô phỏng bằng flip-flop mẫu lý tưởng nên chưa phải số f_max của hệ thống.
- V34 (CFSR_FB_OPT16): chỉnh lại W theo tụ dây thật sau layout, đặt cell theo thứ tự tín hiệu; đo SS/FF sau layout của riêng khối V34 (vòng kín với DFF TV2 đã chạy trong BILBO của TV5).
- Layout TV3_L4 mới có GDS, chưa đưa vào thư viện Virtuoso trong `cadence/` (chưa có schematic, symbol, av_extracted cho 20 cell mới).
