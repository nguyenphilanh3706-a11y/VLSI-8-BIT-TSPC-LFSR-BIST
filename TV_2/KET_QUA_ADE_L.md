# Kết quả đo TV2 trong Virtuoso (ADE L + ViVA)

Nguyễn Phước An (TV2) · `TSPC_DFF_R`, `TSPC_DFF_S` · gpdk090, VDD = 1,2 V, 27 °C · Lib `cadence/TV2_TSPC` · Cách chạy: `HUONG_DAN_TEST.md`.

Mọi số dưới đây là giá trị Outputs của phiên ADE L; bảng từng vector và bảng quét được in ra CIW và lưu ở `log/<testbench>_<góc>.log`.
Ảnh mỗi lần chạy (bảng Outputs + dạng sóng ViVA) ở `anh/ade_l/<testbench>_<góc>.png`; ảnh ViVA lưu riêng ở `anh/viva_ade/`.
"Sau layout" là view `av_extracted` (Assura RCX, R và C) qua config view `post`; tải `INV_X1` giữ schematic.
Layout đã canh theo khung chung của nhóm (R 8,91 µm, S 8,10 µm, Nwell từ 1,38 µm; README mục "Đối chiếu với chuẩn TV3"). Mọi số sau layout dưới đây chạy lại ngày 06/12/2026 trên layout này; số của layout gốc 8,68 / 8,00 µm và log cũ ở `ban_khung_goc/log/`. Hai bản lệch nhau nhiều nhất 0,1 ps và 0,02 µW, setup / hold không đổi.

## 1. Cellview và kiểm tra vật lý

| Hạng mục | R | S | Minh chứng |
|---|---|---|---|
| Schematic | vẽ lại bằng dây nối thật (trước đây chỉ nối bằng nhãn net), giữ nguyên 15 MOS và kích thước; schCheck 0 lỗi, 0 cảnh báo | như R | `anh/schematic/` |
| Chân của từng MOS so với netlist `cells/` | khớp cả 15 MOS | khớp cả 15 MOS | CDL xuất lại từ schematic: `Tuan3/layout/*.cdl` |
| Symbol | tên cell dời xuống giữa hàng CLK và RST, không còn đè chữ CLK, QB | như R | `anh/symbol/` |
| DRC (Assura, 6800 luật) | 0 vi phạm | 0 vi phạm | `anh/drc_lvs/`, `assura/*.drc.err`, `*.drc.sum` |
| LVS với CDL từ schematic mới | Match | Match | `assura/*.lvs.csm` |
| View `av_extracted` (RCX R + C) | 15 MOS, 57 tụ, 51 điện trở | 15 MOS, 55 tụ, 51 điện trở | `cadence/TV2_TSPC/*/av_extracted`, `assura/*.rcx.log` |
| Stick diagram (vẽ từ GDS) | có | có | `anh/stick/` |

MOS trong schematic được chạy lại callback CDF (W → as, ad, ps, pd). Trước đây mọi MOS giữ as = ad = 0,0696 µm², giá trị mặc định ứng với W = 120 nm.

## 2. Chức năng, T = 2 ns, Q và QB tải FO4 (`TB_TSPC_DFF_R`, `TB_TSPC_DFF_S`)

11 vector (D giữ nhiều chu kỳ, RST/SET ép khi CLK = 1 và CLK = 0, nhả), ngưỡng nghiêm ≥ 90 % / ≤ 10 % VDD.

| Cell | Góc | Vector đúng | t_pcq Q lên / xuống (ps) | P_avg từ VDD (µW) | Năng lượng clock / chu kỳ (fJ) |
|---|---|---|---|---|---|
| R | NN | 11/11 | 67,6 / 64,3 | 8,79 | 4,30 |
| R | SS | 11/11 | 93,4 / 90,2 | 8,09 | 4,16 |
| R | FF | 11/11 | 53,7 / 50,0 | 9,71 | 4,47 |
| R | NN sau layout | 11/11 | 78,9 / 76,4 | 10,23 | 6,30 |
| R | SS sau layout | 11/11 | 109,9 / 107,2 | 9,52 | 6,15 |
| R | FF sau layout | 11/11 | 62,2 / 59,5 | 11,17 | 6,48 |
| S | NN | 11/11 | 69,1 / 83,8 | 11,86 | 4,90 |
| S | SS | 11/11 | 95,7 / 119,7 | 10,44 | 4,74 |
| S | FF | 11/11 | 54,8 / 64,6 | 13,61 | 5,08 |
| S | NN sau layout | 11/11 | 82,0 / 100,0 | 13,60 | 6,61 |
| S | SS sau layout | 11/11 | 114,6 / 142,8 | 12,17 | 6,44 |
| S | FF sau layout | 11/11 | 64,6 / 76,9 | 15,35 | 6,80 |

Dạng sóng (một pha CLK duy nhất, RST/SET, Q, QB): `anh/ade_l/TSPC_DFF_R_NN.png` và các ảnh cùng tên theo góc.

## 3. Quét tần số 100 MHz đến 1,5 GHz, NN (`TB_TSPC_DFF_*_F<f>`)

D theo mẫu 16 chu kỳ (10 lần đổi), Q và QB tải FO4. Công suất clock = VDD × điện tích nạp vào chân CLK (mục 2 của `HUONG_DAN_TEST.md`).

| Cell | f | Vector đúng | Trước layout: t_pcq lên / xuống (ps) | P_avg (µW) | P clock (µW) | Sau layout: t_pcq lên / xuống (ps) | P_avg (µW) | P clock (µW) |
|---|---|---|---|---|---|---|---|---|
| R | 100 MHz | 16/16 | 67,6 / 64,2 | 1,76 | 0,44 | 78,8 / 76,4 | 2,04 | 0,64 |
| R | 250 MHz | 16/16 | 67,6 / 64,3 | 3,87 | 1,09 | 78,8 / 76,4 | 4,56 | 1,59 |
| R | 500 MHz | 16/16 | 67,6 / 64,3 | 7,37 | 2,17 | 78,8 / 76,4 | 8,75 | 3,19 |
| R | 1 GHz | 16/16 | 67,7 / 64,3 | 14,37 | 4,32 | 79,1 / 76,4 | 17,12 | 6,37 |
| R | 1,25 GHz | 16/16 | 67,8 / 64,2 | 17,87 | 5,41 | 79,2 / 76,4 | 21,31 | 7,95 |
| R | 1,5 GHz | 16/16 | 68,0 / 64,2 | 21,36 | 6,49 | 79,4 / 76,4 | 25,49 | 9,55 |
| S | 100 MHz | 16/16 | 69,1 / 83,8 | 1,92 | 0,44 | 82,0 / 100,0 | 2,22 | 0,61 |
| S | 250 MHz | 16/16 | 69,1 / 83,9 | 4,27 | 1,10 | 82,0 / 100,1 | 5,03 | 1,53 |
| S | 500 MHz | 16/16 | 69,1 / 83,9 | 8,20 | 2,19 | 82,1 / 100,1 | 9,71 | 3,06 |
| S | 1 GHz | 16/16 | 69,3 / 83,9 | 16,05 | 4,37 | 82,4 / 100,1 | 19,08 | 6,11 |
| S | 1,25 GHz | 16/16 | 69,4 / 83,9 | 19,98 | 5,46 | 82,6 / 100,1 | 23,77 | 7,64 |
| S | 1,5 GHz | 16/16 | 69,6 / 83,8 | 23,90 | 6,56 | 82,9 / 100,0 | 28,44 | 9,17 |

Nhận xét:
- Cả hai cell đúng 16/16 chu kỳ ở mọi tần số đến 1,5 GHz, trước và sau layout. Mục tiêu của kế hoạch (> 1,2 đến 1,5 GHz) đạt.
- t_pcq gần như không đổi theo tần số. Ở 1,5 GHz nửa chu kỳ là 333 ps, vẫn gấp hơn 3 lần t_pcq sau layout.
- P_avg và công suất clock tăng tuyến tính theo f. Năng lượng mỗi chu kỳ không đổi: khoảng 14,4 fJ (R, trước layout), trong đó clock 4,3 fJ; sau layout lần lượt 17,1 và 6,4 fJ.
- Sau layout, năng lượng clock tăng khoảng 48 % do tụ dây và tụ tiếp giáp trên đường CLK.

## 4. Setup và hold, T = 2 ns (`TB_TSPC_DFF_*_SETUP`, `_HOLD`)

Giới hạn là offset nhỏ nhất còn chốt đúng và t_CQ ≤ 1,1 × t_CQ chuẩn (mục 3 của `HUONG_DAN_TEST.md`), bước quét 10 ps; lấy hướng xấu hơn.

| Cell | Góc | Setup D lên / D xuống (ps) | Setup (ps) | Hold D lên / D xuống (ps) | Hold (ps) |
|---|---|---|---|---|---|
| R | NN trước layout | 10 / 30 | **30** | 10 / 20 | **20** |
| R | NN sau layout | 10 / 40 | **40** | 10 / 30 | **30** |
| S | NN trước layout | 10 / 30 | **30** | 10 / 20 | **20** |
| S | NN sau layout | 10 / 40 | **40** | 10 / 30 | **30** |
| R | SS sau layout | 20 / 50 | **50** | 20 / 30 | **30** |
| R | FF sau layout | 10 / 30 | **30** | 10 / 20 | **20** |
| S | SS sau layout | 20 / 50 | **50** | 20 / 30 | **30** |
| S | FF sau layout | 10 / 30 | **30** | 10 / 20 | **20** |

- D xuống (Q xuống) là hướng xấu hơn ở cả setup và hold. Hướng còn lại được quét xen kẽ: sau lần sai đầu tiên của chuỗi, Q không còn đúng trạng thái để đo tiếp. Vì vậy số của D lên là giới hạn trên của giá trị thật, còn số của hướng xấu (in đậm) là đúng.
- Hold dương 20 đến 30 ps: tầng đầu (M1, M2, M3) vẫn theo D cho đến khi CLK lên gần hết sườn 50 ps. Cửa sổ lấy mẫu (setup + hold) là 50 ps trước layout và 70 ps sau layout.
- Đường t_CQ theo t_DC và theo t_CD vẽ trong ViVA: `anh/ade_l/TSPC_DFF_*_setup_*_curve.png` và `TSPC_DFF_*_hold_*_curve.png`. t_CQ phẳng ở offset lớn, tăng vọt gần giới hạn rồi không chốt được. Bảng từng điểm: `log/TSPC_DFF_*_setup_*.log`, `_hold_*.log`.

## 4b. f_max sau layout, NN / SS / FF (`TB_TSPC_DFF_*_F<f>`)

Cùng mẫu D 16 chu kỳ và tải FO4 như mục 3, nhưng cạnh CLK và D là 20 ps. Tần số tăng dần theo các bước 2; 2,5; 3; 3,5; 4; 4,5; 5 GHz… Tiêu chí: đủ 16/16 vector, nghĩa là Q đạt 90 % (hoặc 10 %) VDD trước thời điểm lấy mẫu (k+1)T − 10 ps. Bước lấy mẫu là 0,5 GHz nên f_max nằm giữa mức đạt và mức sai.

| Cell | Góc | Mức đạt (16/16) | Mức sai | f_max |
|---|---|---|---|---|
| R | NN | 3,5 GHz | 4,0 GHz (11/16) | ≈ 3,5 GHz |
| R | SS | 2,5 GHz | 3,0 GHz (11/16) | ≈ 2,5 GHz |
| R | FF | 4,5 GHz | 5,0 GHz (11/16) | ≈ 4,5 GHz |
| S | NN | 3,0 GHz | 3,5 GHz (10/16) | ≈ 3,0 GHz |
| S | SS | 2,0 GHz | 2,5 GHz (10/16) | ≈ 2,0 GHz |
| S | FF | 3,5 GHz | 4,0 GHz (10/16) | ≈ 3,5 GHz |

- Ở mức sai, Q vẫn đổi đúng logic nhưng chưa lên đủ mức trước thời điểm lấy mẫu (`anh/ade_l/TSPC_DFF_R_f3003M_SS_post.png`). Giới hạn đến từ t_pcq sau layout so với nửa chu kỳ.
- S thấp hơn R một bước vì t_pcq khi Q xuống của S lớn hơn (mục 2).
- Số này thấp hơn bảng f_max ở `Tuan1/` (6,8 GHz cho R ở NN) vì bảng đó đo trước layout và lấy mẫu ở cạnh kế tiếp.
- Ảnh ViVA của mức đạt và mức sai: `anh/ade_l/TSPC_DFF_*_f<f>M_<góc>_post.png`. Log: `log/TSPC_DFF_*_f<f>M_<góc>_post.log`.

## 5. So sánh với MS-DFF của TV1, 1 GHz (`TB_SO_SANH_TV1`)

R, S và `MS_DFF_SetReset` của TV1 (schematic trong thư viện `VLSI_TV1`) trong cùng một testbench: cùng D (mẫu 16 chu kỳ), cùng dạng clock, Q tải FO4, QB / Q_bar để hở.
Mỗi cell một nguồn VDD và một nguồn CLK riêng. Công suất clock của MS-DFF gồm điện tích nạp chân CLK và công suất inverter tạo CLKB (`INV_QB` của TV1, nguồn riêng).
Trước layout vì TV1 chưa có layout. Bảng in ra CIW bởi output `tv2CmpTable()`: `log/SO_SANH_TV1_<góc>.log`.

| Góc | Cell | Số MOS | W × L cổng (µm²) | t_pcq lên / xuống (ps) | P cell (µW) | P clock (µW) | Tổng (µW) |
|---|---|---|---|---|---|---|---|
| NN | R | 15 | 0,600 | 46,1 / 50,7 | 8,58 | 4,30 | 12,88 |
| NN | S | 15 | 0,600 | 47,6 / 61,9 | 8,60 | 4,34 | 12,94 |
| NN | MS-DFF | 26 (+2 inverter clock) | 1,128 | 61,3 / 80,7 | 15,22 | 6,20 | 21,41 |
| SS | R | 15 | 0,600 | 63,3 / 71,3 | 8,13 | 4,16 | 12,29 |
| SS | S | 15 | 0,600 | 65,5 / 88,4 | 8,12 | 4,20 | 12,32 |
| SS | MS-DFF | 26 (+2) | 1,128 | 84,9 / 111,5 | 14,34 | 5,59 | 19,93 |
| FF | R | 15 | 0,600 | 36,6 / 39,3 | 9,26 | 4,44 | 13,70 |
| FF | S | 15 | 0,600 | 37,7 / 47,6 | 9,32 | 4,50 | 13,82 |
| FF | MS-DFF | 26 (+2) | 1,128 | 48,6 / 64,1 | 16,30 | 7,01 | 23,31 |

TSPC so với MS-DFF (âm là TSPC nhỏ hơn):

| | R, NN | S, NN | R, SS / FF | Mục tiêu kế hoạch |
|---|---|---|---|---|
| Số transistor | −42 % (−46 % nếu tính inverter clock) | −42 % | | ≥ 45 % |
| Tổng W × L cổng | −47 % | −47 % | | |
| t_pcq lên / xuống | −25 / −37 % | −22 / −23 % | −25 / −36 %, −25 / −39 % | |
| Công suất cell | −44 % | −43 % | −43 %, −43 % | |
| Công suất clock | −31 % | −30 % | −26 %, −37 % | 35 đến 50 % |
| Tổng công suất | −40 % | −40 % | −38 %, −41 % | |

- Mục tiêu giảm ≥ 45 % transistor đạt khi tính cả inverter clock mà MS-DFF cần (15 so với 28). Nếu chỉ tính cell (15 so với 26) thì giảm 42 %.
- Công suất clock giảm 25 đến 37 % tùy góc và cell (R ở NN: 31 %), thấp hơn mức 35 đến 50 % của kế hoạch ở NN và SS. TSPC chỉ còn một đường clock, nhưng chân CLK của nó nối vào cổng 4 MOS (M2, M6 rộng 480 nm, M5 480 nm, M7 240 nm). Ở MS-DFF, 8 MOS cổng truyền chia cho CLK và CLKB đều chỉ rộng 120 nm.
- Diện tích layout chưa so được: view `layout` của `MS_DFF_SetReset` trong thư viện TV1 chỉ chứa 3 instance trỏ vào schematic, không có hình vẽ. Layout của R là 23,96 µm², của S là 22,08 µm².
- Mẫu D ở đây có 10 lần đổi trong 16 chu kỳ. Công suất phụ thuộc mạnh vào mẫu D (Bảng A trong `Tuan4/SO_SANH_TV1.md`): với D toàn 0, MS-DFF tốn ít hơn TSPC.
