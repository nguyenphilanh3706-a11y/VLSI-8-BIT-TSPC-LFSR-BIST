# KẾT QUẢ LAYOUT VÀ MÔ PHỎNG SAU LAYOUT: MS_DFF_SetReset

**Phân hệ:** flip-flop chủ tớ có Set/Reset (`MS_DFF_SetReset`, thư viện `24119080`), Thành viên 1
**Công nghệ:** gpdk090, VDD 1,2 V. Cadence Virtuoso IC 6.1.5, Encounter (EDI 13.1), Assura 4.1 (DRC, LVS, RCX).
**Ngày chạy:** 05/12/2026; vẽ lại theo khung 2,76 µm ngày 06/12/2026

## 1. Kết quả chính

`MS_DFF_SetReset` là DFF chủ tớ kích cạnh lên, gồm:
- 4 cổng truyền `TG`;
- 4 cổng `NOR` làm chốt và nhận SET, RESET;
- 1 cổng đảo `INV_QB` tạo Q_bar.

Tổng cộng có 26 transistor. RESET được ưu tiên hơn SET.

Ba cell lá được vẽ layout theo khung cao 2,76 µm với bước cột 0,27 µm, cùng mẫu với các cell của TV2, TV3 và TV5 (mục 3.1). PMOS 0,96 µm của `NOR` không vừa khung 2,76 µm nên được gập thành hai ngón 0,48 µm (NMOS 0,24 µm thành hai ngón 0,12 µm). Bản khung 3,24 µm trước đó được giữ nguyên trong `ban_khung_3u24/` (mục 3.2). Khối `MS_DFF_SetReset` được đặt và đi dây bằng Encounter từ ba cell lá này. GDS sau P&R được nhập lại vào thư viện `24119080` thành view `layout`. DRC, LVS và RCX được chạy lại trên chính view này.

Bảng 1. Kết quả layout

| Cell | Transistor | Khung layout (µm) | Diện tích (µm²) | DRC | LVS | RCX (R / C) |
|---|---|---|---|---|---|---|
| `INV_QB` | 2 | 1,08 × 2,76 | 2,98 | 0 lỗi | Match | |
| `NOR` | 4 (8 ngón) | 2,70 × 2,76 | 7,45 | 0 lỗi | Match | |
| `TG` | 2 | 1,08 × 2,76 | 2,98 | 0 lỗi | Match | |
| `MS_DFF_SetReset` | 26 | 11,85 × 8,37 | 99,2 | 0 lỗi | Match | 213 / 201 |

Ghi chú về Bảng 1:
- DRC dùng bộ luật `gpdk090/assura/drc.rul` (6800 luật). "0 lỗi" nghĩa là không luật nào bị vi phạm (file `.err` có 0 mục "Rule No").
- LVS so layout với CDL xuất từ schematic (`netlist/MS_DFF_SetReset.cdl`). Thứ tự chân lấy theo schematic của từng cell.
- LVS của `NOR` khớp vì Assura gộp các ngón song song (cùng cổng, cùng nguồn, máng) thành một transistor như schematic. Nút giữa của nhánh PMOS nối tiếp ở hai ngón được nối với nhau bằng Metal2.
- Cột RCX là số điện trở và tụ ký sinh trong view `av_extracted`. Netlist sau layout có 213 R, 201 C và 42 transistor: RCX giữ riêng từng ngón, mỗi `NOR` có 8 ngón.
- Tổng diện tích các cell logic là 44,71 µm²: 1 `INV_QB` 2,98, 4 `NOR` 29,81, 4 `TG` 11,92. Lõi có 2 hàng, mật độ đặt cell 90,91 % (`pnr/MS_DFF_SetReset_place.txt`). Phần còn lại của khung 99,2 µm² là lề, vòng nguồn, 2 `FILL1` và 1 `FILL4`.
- Encounter báo 0 vi phạm hình học, 0 chồng lấn, kết nối không có lỗi (`pnr/MS_DFF_SetReset_geom.txt`, `pnr/MS_DFF_SetReset_conn.txt`).

Cấu hình P&R (`pnr/log_MS_DFF_SetReset.txt`):
- `floorPlan -r 1.0 0.9 1.4 1.4 1.4 1.4`: tỉ lệ 1, mật độ lõi 0,9, lề 1,4 µm;
- vòng nguồn VDD/GND bằng Metal2/Metal3, rộng 0,3 µm;
- filler FILL8, FILL4, FILL2, FILL1;
- `globalDetailRoute`.

Thư viện `24119080` sau khi làm layout có thêm:
- `INV_QB`, `NOR`, `TG`: view `layout`.
- `FILL1`, `FILL2`, `FILL4`, `FILL8`: cell filler cùng khung (chỉ ray nguồn, tap, Nwell).
- `MS_DFF_SetReset`: view `layout` (thay layout cũ) và `av_extracted`.
- `M2_M1_VV`, `M3_M2_VH`, `M4_M3_HV`, `M5_M4_VH`, `MS_DFF_SetReset_VIA0..2`: cell via do Encounter sinh ra.
- `MS_DFF_SetReset_tb`, `MS_DFF_SetReset_timing`: state ADE L `ade_NN` (trước layout) và `ade_NN_post` (sau layout).

## 2. Hình minh chứng layout

Mỗi hình gồm cửa sổ Virtuoso Layout Suite (mở chỉ đọc, hiện đủ phân cấp) và terminal in kết quả Assura của chính cell đó. Terminal in ba thứ:
- số luật vi phạm trong file `.err`;
- số luật đã kiểm;
- bảng LVS trong file `.csm`.

![Hình 1. Layout MS_DFF_SetReset sau P&R, DRC 0 lỗi, LVS Match](anh/MS_DFF_SetReset_layout_drc_lvs.png)

![Hình 2. Layout INV_QB, DRC 0 lỗi, LVS Match](anh/INV_QB_layout_drc_lvs.png)

![Hình 3. Layout NOR, DRC 0 lỗi, LVS Match](anh/NOR_layout_drc_lvs.png)

![Hình 4. Layout TG (poly cổng tách đôi: gn ở dưới, gp ở trên), DRC 0 lỗi, LVS Match](anh/TG_layout_drc_lvs.png)

![Hình 5. View av_extracted của MS_DFF_SetReset: 213 R, 201 C, 42 transistor (ngón)](anh/MS_DFF_SetReset_av_extracted.png)

## 3. Những điểm phải sửa trước khi làm layout

Bảng 2. Các điểm đã sửa và lý do

| # | Điểm sửa | Lý do |
|---|---|---|
| 1 | Gán tech của thư viện `24119080` từ `US_8ths` sang `gpdk090` | Tech `US_8ths` không có lớp Metal1, Poly, Oxide…; mọi lệnh vẽ layout báo "Invalid layer" |
| 2 | Schematic `NOR`: bulk của PMOS `PM1` (PMOS dưới trong nhánh nối tiếp) nối VDD thay vì nút giữa `net17` | Trong layout, bulk PMOS là Nwell, luôn nối VDD. Nếu giữ bulk ở `net17`, LVS không thể khớp. Bản schematic gốc vẫn còn trong lịch sử git (commit 25b7666) |
| 3 | Bỏ layout cũ của `MS_DFF_SetReset` | View `layout` cũ chỉ chứa 3 instance trỏ về chính nó, không có hình học |
| 4 | Pad Metal1 của cổng TG nới lên 0,18 × 0,40 µm | Pad 0,18 × 0,28 µm có diện tích 0,0504 µm², nhỏ hơn mức tối thiểu của METAL1.A.1 |
| 5 | `FILL1` nới Nwell ra 0,05 µm và implant ra 0,06 µm mỗi bên | Cell rộng 0,27 µm làm Nwell và vùng implant hẹp hơn luật NW.W.1, NIMP.A.1, PIMP.A.1 |
| 6 | Encounter chỉ dùng via `M2_M1_VV` | Via `M2_M1_HV` có Metal1 rộng 0,26 µm, đặt trên hai pad cổng của TG gây 16 lỗi METAL1.SP.1.1 |
| 7 | Khung cell từ 3,24 µm xuống 2,76 µm; `NOR` gập ngón | Ray VDD, Nwell, implant của TV1 phải trùng TV2, TV3, TV5 thì các cell mới đặt chung hàng được (mục 3.1) |

Điểm 2 làm thay đổi mạch so với bản tuần 1: thân PMOS dưới chịu hiệu ứng thân khác trước. Vì vậy mọi số "trước layout" trong mục 4 được chạy lại với schematic đã sửa. Trễ CLK→Q tăng khoảng 1–2 ps so với số tuần 1 (68,4 so với 67,4 ps; 90,7 so với 88,4 ps).

### 3.1 Khung cell so với các thành viên khác

Bảng 2b. Khung cell lá đo trong Virtuoso (prBoundary và hình học của từng lớp, đơn vị µm)

| Thành viên, cell | Khung | Ray GND (Metal1) | Ray VDD (Metal1) | Nwell (y) | Nimp NMOS (y) | Pimp PMOS (y) | Rộng là bội 0,27 |
|---|---|---|---|---|---|---|---|
| TV1 `INV_QB`, `NOR`, `TG` (bản mới) | 1,08 / 2,70 / 1,08 × 2,76 | 0 – 0,24 | 2,52 – 2,76 | 1,38 – 3,00 | 0,26 – 1,00 | 1,50 – 2,42 | có |
| TV1 bản cũ (`ban_khung_3u24/`) | 1,08 / 1,62 / 1,08 × 3,24 | 0 – 0,24 | 3,00 – 3,24 | 1,38 – 3,48 | 0,26 – 1,00 | 1,50 – 2,90 | có |
| TV2 `TSPC_DFF_S`, `TSPC_DFF_R` | 8,00 / 8,68 × 2,76 | 0 – 0,24 | 2,52 – 2,76 | 1,32 – 3,00 | 0,26 – 1,20 | 1,56 – 2,42 | không |
| TV3 `INV_X1`, `NOR3_LP` | 1,08 / 2,16 × 2,76 | 0 – 0,24 | 2,52 – 2,76 | 1,38 – 3,00 | 0,26 – 1,00 | 1,50 – 2,42 | có |
| TV5 `INV_X1`, `TSPC_DFF_R` | 1,08 / 8,91 × 2,76 | 0 – 0,24 | 2,52 – 2,76 | 1,38 – 3,00 | 0,26 – 1,00 / 1,20 | 1,50 / 1,56 – 2,42 | có |

Ghi chú về Bảng 2b:
- Mọi cell có ray Metal1 rộng 0,24 µm (thêm 0,06 µm ra ngoài khung) và Nwell, implant tràn 0,12 µm / 0,02 µm ra hai bên, nên đặt sát nhau thì ray và Nwell tự nối.
- Bản TV1 mới trùng TV3 và TV5 ở mọi lớp. TV2 lệch Nwell 0,06 µm và chiều rộng không là bội của 0,27 µm; TV5 đã vẽ lại `TSPC_DFF_R` thành 8,91 µm. Flip-flop của TV2 không được sửa ở đây.

### 3.2 Bản khung 3,24 µm (bản cũ)

Bản layout đầu tiên (05/12/2026) dùng khung 3,24 µm để `NOR` chứa PMOS 0,96 µm trong một ngón. Toàn bộ kết quả bản này (ảnh, Assura, GDS, LEF, báo cáo P&R, log mô phỏng, KET_QUA) được giữ trong `ban_khung_3u24/`: khối 9,45 × 9,33 µm = 88,2 µm², DRC 0 lỗi, LVS Match, RCX 154 R / 150 C, sau layout tCQ 88,7 / 118,1 ps. Thư viện Virtuoso của bản này được lưu trong VM ở `~/TV1_PROJ/backup/khung3u24_20261206.tgz`.

## 4. Mô phỏng trước và sau layout (ADE L)

Hai testbench của TV1 được mô phỏng trong ADE L ở corner NN, chạy tran 0–22 ns với maxstep 5 ps:
- `MS_DFF_SetReset_tb`: có xung SET và RESET.
- `MS_DFF_SetReset_timing`: SET và RESET nối GND.

Cả hai dùng CLK 500 MHz (chu kỳ 2 ns, sườn 50 ps) và tải 5 fF ở Q và Q_bar. Mỗi testbench chạy hai lần:
- Trước layout: view `schematic`.
- Sau layout: switch view list đặt `av_extracted` trước `schematic`. Chỉ `MS_DFF_SetReset` có view này, nên chỉ cell đó được thay bằng netlist có ký sinh.

Không dùng view config vì tên thư viện `24119080` bắt đầu bằng chữ số, làm Virtuoso 6.1.5 bị lỗi khi mở config.

Cách kiểm đúng sai (hàm `msCheck` trong `mo_phong/tb_tv1.il`):
- Mô hình mong đợi được xử lý theo sự kiện:
  - tại cạnh lên của CLK, q = D, với D đọc 50 ps trước cạnh;
  - RESET = 1 thì q = 0 (ưu tiên);
  - SET = 1 thì q = 1, bất đồng bộ.
- Q và Q_bar đo được so với mô hình tại mỗi cạnh lên CLK + 0,9 ns và + 1,9 ns, ở ngưỡng VDD/2.
- Một điểm chỉ được kiểm khi mô hình đã ổn định ít nhất 0,35 ns. Điểm 16,93 ns cách cạnh lên của RESET đúng 0,40 ns, nên ngưỡng 0,40 ns làm điểm này lúc được tính, lúc không, tùy sai số làm tròn.
- Bảng từng điểm kiểm được in ra CIW và lưu trong `mo_phong/log/`.

Bảng 3. Kết quả mô phỏng, NN, VDD 1,2 V, CLK 500 MHz

| Testbench | View | Điểm kiểm đúng | tCQ Q lên (ps) | tCQ Q xuống (ps) | SET→Q (ps) | RESET→Q (ps) | Công suất 0–22 ns (µW) | Công suất 5–21 ns (µW) | Năng lượng / chu kỳ (fJ) |
|---|---|---|---|---|---|---|---|---|---|
| `MS_DFF_SetReset_tb` | schematic | 21/21 | 68,4 | 90,7 | 89,2 | 40,1 | 18,6 | 20,2 | 40,4 |
| `MS_DFF_SetReset_tb` | av_extracted | 21/21 | 90,7 | 120,4 | 116,8 | 46,8 | 23,8 | 26,0 | 52,0 |
| `MS_DFF_SetReset_timing` | schematic | 21/21 | 68,4 | 90,7 | | | 13,9 | 5,3 | 10,6 |
| `MS_DFF_SetReset_timing` | av_extracted | 21/21 | 90,7 | 120,4 | | | 15,9 | 6,9 | 13,8 |

Ghi chú về Bảng 3:
- tCQ tính từ lúc CLK cắt VDD/2 đi lên đến lúc Q cắt VDD/2, lấy giá trị lớn nhất. Các lần Q đổi mức do SET/RESET không được tính.
- SET→Q tính từ cạnh lên SET đến Q lên; RESET→Q tính từ cạnh lên RESET đến Q xuống.
- Công suất bằng −1,2 V nhân dòng trung bình qua nguồn V0 (VDD của DFF). Nguồn tạo CLKB (V1) không được tính.
- Cửa sổ 5–21 ns giống cửa sổ trong báo cáo tuần 1. Năng lượng mỗi chu kỳ bằng công suất 5–21 ns × 2 ns.

Nhận xét:
- Sau layout, cả hai testbench vẫn đúng 21/21 điểm kiểm.
- Ký sinh làm tCQ tăng khoảng 33 % (68,4 → 90,7 ps khi Q lên; 90,7 → 120,4 ps khi Q xuống). SET→Q tăng 31 %. RESET→Q chỉ tăng 17 %, vì RESET kéo Q xuống qua một cổng NOR.
- Công suất tăng khoảng 30 % (20,2 → 26,0 µW ở testbench có SET/RESET; 5,3 → 6,9 µW ở testbench timing). Nguyên nhân là tụ ký sinh trên các nút CLK, CLKB và nút chốt, cùng dây nối các ngón của `NOR`.
- Ở testbench timing, công suất 5–21 ns trước layout là 5,3 µW, gần với 5,17 µW của báo cáo tuần 1. Khoảng chênh nhỏ đến từ điểm sửa 2 ở mục 3.
- tCQ lớn nhất sau layout là 120 ps, chỉ khoảng 6 % chu kỳ 2 ns.
- So với bản khung 3,24 µm (88,7 / 118,1 ps, 24,3 µW), bản 2,76 µm chậm hơn khoảng 2 ps và tốn thêm khoảng 7 % công suất vì `NOR` gập ngón có thêm dây và tụ.

![Hình 6. ADE L và ViVA, MS_DFF_SetReset_tb trước layout (schematic), 21/21 điểm kiểm](anh/ade_l/MS_DFF_SetReset_tb_NN.png)

![Hình 7. ADE L và ViVA, MS_DFF_SetReset_tb sau layout (av_extracted), 21/21 điểm kiểm](anh/ade_l/MS_DFF_SetReset_tb_NN_post.png)

![Hình 8. ADE L và ViVA, MS_DFF_SetReset_timing trước layout](anh/ade_l/MS_DFF_SetReset_timing_NN.png)

![Hình 9. ADE L và ViVA, MS_DFF_SetReset_timing sau layout](anh/ade_l/MS_DFF_SetReset_timing_NN_post.png)

Mỗi hình gồm hai cửa sổ:
- ADE L, có cột Outputs.
- ViVA, có các strip CLK, CLKB, D, SET, RESET, Q và Q_bar. Testbench timing không có strip SET và RESET.

Cách chạy lại trong Virtuoso:
1. Trong CIW, chạy `load("VLSI_TV1_layout/mo_phong/tb_tv1.il")`.
2. Chạy `msAde("MS_DFF_SetReset_tb" "NN")` cho trước layout, hoặc `msAde("MS_DFF_SetReset_tb" "NN" t)` cho sau layout. Testbench timing chạy tương tự với tên `"MS_DFF_SetReset_timing"`.
3. Trong cửa sổ ADE vừa mở, bấm Run.

Có thể mở lại các state đã lưu (`ade_NN`, `ade_NN_post`) qua Session → Load State. Cột Outputs gọi các hàm trong `tb_tv1.il`, nên phải nạp file này trước khi bấm Run. Biến `msModel` trỏ tới `~/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs`; nếu PDK nằm chỗ khác, đặt biến môi trường `TB_MODEL` trước khi nạp.

## 5. Cách mở và kiểm tra lại

1. Mở Library Manager, chọn `24119080`, rồi chọn `MS_DFF_SetReset` (hoặc `INV_QB`, `NOR`, `TG`) với view `layout` hay `av_extracted`.
2. `cds.lib` phải khai báo `gpdk090` và `DEFINE 24119080 <đường dẫn>/VLSI_TV1`. Để mở view `av_extracted` cần thêm `analogLib`.
3. Chạy lại DRC và LVS: dùng Assura, menu Assura → Run DRC / Run LVS, bộ luật `gpdk090/assura`. Với LVS, đặt netlist schematic là file `netlist/MS_DFF_SetReset.cdl`.

## 6. Thư mục

| Thư mục / file | Nội dung |
|---|---|
| `anh/` | ảnh chụp layout và av_extracted từ Virtuoso (Hình 1 đến 5); `anh/ade_l/`: ADE L và ViVA (Hình 6 đến 9) |
| `mo_phong/` | `tb_tv1.il` (phiên ADE L, hàm kiểm và đo), `log/` (bảng kiểm in từ CIW và giá trị Outputs) |
| `assura/` | báo cáo Assura từng cell: DRC (`.drc.err`, `.drc.sum`), LVS (`.lvs.csm`), RCX (`.rcx.log`) |
| `gds/` | `MS_DFF_SetReset.gds` sau P&R; `24119080_cells.gds` là GDS các cell lá |
| `netlist/` | CDL (cho LVS), Verilog phẳng (đầu vào Encounter), LEF các cell, netlist Spectre của view `av_extracted` |
| `pnr/` | báo cáo Encounter: tóm tắt, đặt cell, kiểm tra hình học, kiểm tra kết nối, DEF |
| `ban_khung_3u24/` | bản layout khung 3,24 µm trước khi vẽ lại (cùng cấu trúc thư mục, kèm KET_QUA cũ) |

## 7. Còn lại

- Mô phỏng sau layout ở corner SS và FF. Hiện mới chạy NN.
- Đo lại t_setup và t_hold trên view `av_extracted`. Tuần 1 mới đo trên schematic.
