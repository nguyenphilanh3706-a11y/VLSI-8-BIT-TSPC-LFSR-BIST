# TV2: TSPC D Flip-Flop có Reset và Set (Nguyễn Phước An)

Công nghệ gpdk090, VDD 1,2 V, Spectre, Assura 4.1. Chân nguồn thống nhất của nhóm: VDD, GND. Cấu trúc thư mục theo chuẩn của TV3 (`cadence/`, `anh/`, bảng đối chiếu việc được giao), giữ thêm thư mục theo tuần.

## Đã làm được

| Hạng mục | Kết quả |
|---|---|
| Cell | `TSPC_DFF_R` (Reset bất đồng bộ) và `TSPC_DFF_S` (Set bất đồng bộ); mỗi cell 15 transistor gồm 2 keeper, một pha clock |
| Cellview | 2 cell có schematic, symbol, layout, av_extracted trong thư viện `TV2_TSPC` |
| Schematic | nối bằng dây thật (pMOS trên, nMOS dưới, ray VDD / GND), schCheck 0 lỗi 0 cảnh báo, chân từng MOS khớp netlist |
| Chức năng | 11/11 vector ở NN, SS, FF, trước và sau layout (ADE L); 90/90 điểm PVT sau layout |
| Tần số | 16/16 chu kỳ đúng từ 100 MHz đến 1,5 GHz, trước và sau layout (ADE L) |
| Setup / hold (NN, ADE L) | 30 / 20 ps trước layout, 40 / 30 ps sau layout, cả R và S |
| Layout | R 8,91 × 2,76 µm = 24,59 µm²; S 8,10 × 2,76 µm = 22,36 µm² (canh theo khung chung của nhóm, mục "Đối chiếu với chuẩn TV3"); stick diagram vẽ từ GDS |
| Kiểm tra vật lý | DRC 0 luật vi phạm, LVS Match, cả hai cell (chạy lại 06/12/2026 sau khi canh khung); RCX ra view av_extracted |
| Mô phỏng sau layout | ADE L với view av_extracted; thêm netlist RC `Tuan3/layout/*_rcx.scs`, chuỗi 8 FF, 45 điểm PVT (Tuần 3 và 4) |
| So sánh với MS-DFF của TV1 | ADE L, cùng testbench, 1 GHz, NN / SS / FF: ít hơn 42 % transistor, t_pcq thấp hơn 21 đến 39 %, công suất clock thấp hơn 25 đến 37 %, tổng công suất thấp hơn 38 đến 41 % (`KET_QUA_ADE_L.md` mục 5); Bảng A trước đó: `Tuan4/SO_SANH_TV1.md` |
| Báo cáo | Bản nháp Chương 3 phần TV2: `Tuan4/BAO_CAO_TUAN4.md` |

Kết quả đo trong Virtuoso (ADE L + ViVA): `KET_QUA_ADE_L.md`; cách chạy lại: `HUONG_DAN_TEST.md`.
Báo cáo tổng hợp việc đã làm kèm hình minh chứng (theo mẫu nhánh `report`): `BAO_CAO_TV2_MINH_CHUNG.md` / `.pdf`.

## Đối chiếu việc được giao

| Việc trong kế hoạch | Tệp |
|---|---|
| Schematic và Symbol cell TSPC | `cadence/TV2_TSPC`; ảnh `anh/schematic/`, `anh/symbol/` |
| Cellview: schematic, symbol, layout, extracted | `cadence/TV2_TSPC` (view `av_extracted`) |
| Tuần 1: chức năng, W/L chống chia sẻ điện tích | `Tuan1/` |
| Testbench ADE L: t_setup, t_hold, t_pcq, P_avg quét 100 MHz đến 1,5 GHz | `KET_QUA_ADE_L.md` mục 3, 4; `cadence/TV2_TSPC/TB_*`; `anh/ade_l/`; `log/` |
| Dạng sóng chứng minh chạy đúng với một pha CLK | `anh/ade_l/TSPC_DFF_*_<góc>.png`, `anh/viva_ade/` |
| Tuần 2: đo t_pcq, setup, hold, công suất, f_max; bảng so với TV1 | `Tuan2/`, `Tuan4/SO_SANH_TV1.md`, `KET_QUA_ADE_L.md` mục 5 |
| Tuần 3: stick diagram | `anh/stick/` (vẽ từ GDS) |
| Tuần 3: layout, DRC 0 lỗi, LVS Match, diện tích | `Tuan3/`, `anh/layout/`, `anh/drc_lvs/`, `assura/` |
| Tuần 4: PVT, Chương 3 | `Tuan4/` |
| Tuần 4: Chương 2, slide | chưa làm (Chương 2 là phần của TV1, slide tổng do TV6) |

## Số liệu chính

ADE L, NN, 27 °C, Q và QB tải FO4 (`KET_QUA_ADE_L.md`):

| Cell | Transistor | Diện tích (µm²) | t_pcq lên / xuống trước layout (ps) | t_pcq lên / xuống sau layout (ps) | Setup / hold sau layout (ps) | Năng lượng mỗi chu kỳ ở 1 GHz, sau layout: tổng / clock (fJ) |
|---|---|---|---|---|---|---|
| TSPC_DFF_R | 15 | 24,59 | 67,6 / 64,3 | 78,9 / 76,4 | 40 / 30 | 17,1 / 6,4 |
| TSPC_DFF_S | 15 | 22,36 | 69,1 / 83,8 | 82,0 / 100,0 | 40 / 30 | 19,1 / 6,1 |

PVT sau layout (`Tuan4/KET_QUA_TUAN4.md`): t_pcq xấu nhất ở SS 0,8 V 125 °C là 259,9 ps (R) và 333,9 ps (S).

## Đối chiếu với chuẩn TV3

| Mục | TV3 | TV2 | Kết quả |
|---|---|---|---|
| Chiều cao cell | 2,76 µm | 2,76 µm | trùng |
| Ray GND dưới, VDD trên, Metal1 | rộng 0,24 µm | rộng 0,24 µm | trùng |
| Chân tín hiệu | Metal1 | Metal1 | trùng |
| Tên chân nguồn | VDD, GND | VDD, GND | trùng |
| Bước cột | 0,27 µm | R 8,91 µm (33 cột), S 8,10 µm (30 cột); contact trên ray đặt theo lưới cột | trùng |
| Nwell | đáy ở y = 1,38 µm | đáy ở y = 1,38 µm | trùng |
| Tên chân Reset | (kế hoạch nhóm: RESET) | `RST` ở cell R, `SET` ở cell S | khác kế hoạch; giữ `RST` vì TV4, TV5 đã nối theo tên này |
| Cấu trúc thư mục | `cadence/`, `anh/`, `layout/` | `cadence/`, `anh/`, thư mục theo tuần | cùng chuẩn |
| Test trong Virtuoso | ADE L + ViVA, `tb_ade.il` | ADE L + ViVA, `tb_ade.il` | cùng chuẩn |

Layout đã được canh theo khung chung của nhóm (06/12/2026), giống bản `TSPC_DFF_R` TV5 đã sửa trong thư viện `QUOC_ANH_BILBO`. Chỉ đổi hình học, không đổi transistor hay W/L:

| # | Chỉnh sửa | R | S |
|---|---|---|---|
| 1 | Nới bề rộng lên bội của 0,27 µm: kéo dài ray Metal1, vùng tap, Nwell, prBoundary | 8,68 → 8,91 µm | 8,00 → 8,10 µm |
| 2 | Đặt lại contact trên hai ray, tâm tại x = 0,27(k + 1), như các cell TV3 | 32 contact mỗi ray | 29 contact mỗi ray |
| 3 | Nối dài pin Metal1 lên y = 1,95 µm để router đặt được via (hai thanh Metal2 nội bộ che pin) | D, RST | D, SET |
| 4 | Đáy Nwell từ y = 1,32 lên 1,38 µm, cho khớp cell TV3 và filler | có | có |

Sau khi sửa: DRC 0 luật vi phạm, LVS Match, RCX lại view `av_extracted`, chạy lại mọi testbench ADE L sau layout (`KET_QUA_ADE_L.md`). Nimp (0,26–1,20 µm) và Pimp (1,56–2,42 µm) giữ như cũ vì nằm trong vùng transistor; chúng không chạm implant của cell bên cạnh (TV3 dùng 0,26–1,00 và 1,50–2,42), DRC khối của TV5 đã qua với cách đặt này.

Bản layout gốc (8,68 và 8,00 µm) cùng ảnh, báo cáo Assura, GDS, view `av_extracted` và log ADE L sau layout cũ được giữ trong `ban_khung_goc/`. Các báo cáo theo tuần (`Tuan3/`, `Tuan4/`) giữ số của bản gốc.

### Ghép thử với cell của TV3 (DRC, LVS)

Ô `GHEP_THU/GHEP_TV2_TV3` đặt `TSPC_DFF_R` và `TSPC_DFF_S` sát cạnh các cell của TV3 (`INV_X1`, `NAND2_X1`, `XOR2_X1`, `FILL1`, `FILL2`, `FILL4`) trong ba hàng: hàng giữa lật (MX), dùng chung ray VDD với hàng dưới và ray GND với hàng trên. Mỗi hàng có hai DFF ở vị trí khác nhau, nên DFF giáp cell TV3 cả hai bên trái phải và giáp cả DFF lẫn cell TV3 ở hàng trên dưới. Hai ray GND được nối bằng một thanh Metal2, hai ray VDD bằng một thanh Metal2 khác, cả hai trên cột `FILL8` đầu hàng, thay cho vòng nguồn của P&R.

| Ô ghép | Layout TV2 | Kích thước (µm) | Assura DRC (6800 luật) | Assura LVS |
|---|---|---|---|---|
| `GHEP_TV2_TV3` | đã canh khung (8,91 / 8,10 µm) | 27,00 × 8,28 | **0 luật vi phạm** | **Match** (128 MOS, 13 cell) |
| `GHEP_TV2GOC_TV3` | bản gốc (8,68 / 8,00 µm) | 25,05 × 8,28 | 2 luật, 76 lỗi: CONT.W.1 (33), CONT.SP.1 (43) | không chạy |

Với bản gốc, các contact trên ray nguồn không nằm trên lưới cột 0,27 µm. Ở chỗ hai cell dùng chung ray, contact của cell này chồng lệch lên contact của cell kia, sinh 76 lỗi contact. Các cell TV3 phía sau DFF cũng bị lệch khỏi lưới cột (vị trí 92,78 cột). Bản đã canh khung không còn lỗi nào. (Ô đối chứng dựng ở bước trước, đầu hàng là `FILL2` và chỉ nối ray GND; thứ tự các cell trong mỗi hàng giống ô đã canh khung.)

LVS so ô ghép với netlist `assura/ghep_tv3/GHEP_TV2_TV3.cdl`: 13 cell (6 DFF, 3 `INV_X1`, 2 `NAND2_X1`, 2 `XOR2_X1`) chung VDD và GND, mỗi chân tín hiệu là một net riêng để hở. Kết quả Match ở cả 5 cell con và ở cấp ô ghép. Vậy khi đặt sát nhau, các cell chỉ nối với nhau qua ray nguồn, không có chân tín hiệu nào bị chập sang cell bên cạnh hay hàng trên dưới.

### Ghép thử với cell của mọi thành viên (TV1, TV3, TV4)

Ô `GHEP_THU/GHEP_TV2_ALL` dựng cùng cách: ba hàng, hàng giữa lật, hai thanh Metal2 nối ray GND và ray VDD trên cột `FILL8` đầu hàng. Mỗi DFF của TV2 giáp cell của thành viên khác cả hai bên và ở hàng trên dưới:

| Hàng | Thứ tự cell (trái sang phải) |
|---|---|
| dưới (R0) | `FILL8` · `INV_QB` (TV1) · **`TSPC_DFF_R`** · `NOR` (TV1) · **`TSPC_DFF_S`** · `INV_CLK` (TV4) · `XOR2_TG6` (TV3) · `TG` (TV1) · `FILL1` (TV1) |
| giữa (MX) | `FILL8` · **`TSPC_DFF_S`** · `TG` (TV1) · **`TSPC_DFF_R`** · `DFF_MS_TMP` (TV4) · `NOR` (TV1) |
| trên (R0) | `FILL8` · `INV_CLK` (TV4) · **`TSPC_DFF_R`** · `INV_QB` (TV1) · **`TSPC_DFF_S`** · `NAND2_X1` (TV3) · `NOR` (TV1) |

| Ô ghép | Kích thước (µm) | Assura DRC (6800 luật) | Assura LVS |
|---|---|---|---|
| `GHEP_TV2_ALL` | 32,13 × 8,28 | **0 luật vi phạm** | **Match** (18 cell, 148 MOS; cả 9 loại cell con matched) |

Layout lấy từ: TV1 thư viện `VLSI_TV1` bản khung 2,76 µm (nhánh `cell/MS_DFF(1)`), TV3 thư viện `TV3_CELLS`, TV4 thư viện `tv4_lay` (nhánh `module/LFSR-8BIT-PRPG(4)`, thư mục `For_TV6/cadence`). Netlist CDL: `assura/ghep_tv3/GHEP_TV2_ALL.cdl`.

![Ô ghép thử TV2 với cell TV1, TV3, TV4: Assura DRC 0 luật vi phạm, LVS Match](anh/ghep_tv3/GHEP_TV2_ALL.png)

Đối chiếu với các bản sao cell TV2 mà thành viên khác đang dùng:

| Thành viên | Bản sao cell TV2 | So với bản hiện tại của TV2 |
|---|---|---|
| TV5 (`QUOC_ANH_BILBO`) | `TSPC_DFF_R` đã sửa 4 điểm | trùng hoàn toàn: 266/266 hình giống nhau (so bằng SKILL trên hai view `layout`) |
| TV4 (`tv4_lay`) | `TSPC_DFF_R`, `TSPC_DFF_S` từ GDS gốc 8,68 / 8,00 µm | là bản gốc; muốn dùng bản mới thì nhập lại `Tuan3/layout/TV2_TSPC.gds` và đặt lại các dải (R rộng thêm 0,23 µm, S thêm 0,10 µm; tên và thứ tự chân không đổi) |

Tên chân giữ `RST` vì TV4 (LFSR, LT_RTPG) và TV5 (BILBO) đều đã nối theo tên này.

Ảnh layout kèm kết quả Assura: `anh/ghep_tv3/`; báo cáo DRC, LVS và netlist CDL: `assura/ghep_tv3/`; ô ghép thử: `cadence/GHEP_THU` (cần thêm thư viện `TV3_CELLS` của TV3, ghi chú trong `cadence/cds.lib`).

![Ô ghép thử TV2 (đã canh khung) với cell TV3: Assura DRC 0 luật vi phạm, LVS Match](anh/ghep_tv3/GHEP_TV2_TV3.png)

![Ô ghép thử TV2 bản gốc với cell TV3: 76 lỗi contact trên ray nguồn](anh/ghep_tv3/GHEP_TV2GOC_TV3.png)

Điểm còn khác kế hoạch: tên chân `RST` (kế hoạch ghi `RESET`). Giữ nguyên vì các khối của TV4 và TV5 đã dùng `RST`; đổi tên phải sửa schematic, layout, LVS của TV2 và cả các khối đó.

## Thư mục

| Thư mục / file | Nội dung |
|---|---|
| `cadence/` | thư viện Virtuoso `TV2_TSPC` (schematic, symbol, layout, av_extracted, testbench `TB_*`, state ADE), `cds.lib`, `tb_ade.il` (hàm dựng testbench, phiên ADE L, đo) |
| `tb/` | testbench `tb_<tên>.scs` và bảng mong đợi `.exp` của các `TB_*`; `pwl/` là dạng sóng vào |
| `anh/` | ảnh chụp thật từ Virtuoso: `schematic/`, `symbol/`, `layout/`, `drc_lvs/`, `ade_l/` (ADE L + ViVA), `viva_ade/`; `stick/` vẽ từ GDS |
| `assura/` | báo cáo Assura DRC (`.drc.err`, `.drc.sum`), LVS (`.lvs.csm`), RCX (`.rcx.log`) |
| `log/` | log CIW của từng lần chạy ADE L (bảng từng vector, bảng quét setup / hold, bảng so sánh với TV1) |
| `cells/` | netlist và testbench của hai cell |
| `Tuan1/` | thiết kế, kết quả chức năng và định thời Tuần 1 |
| `Tuan2/` | đường t_CQ theo t_DC, setup/hold, công suất, f_max |
| `Tuan3/` | layout, GDS, CDL (xuất từ schematic), netlist RC, kết quả sau layout |
| `ban_khung_goc/` | bản layout gốc 8,68 / 8,00 µm và kết quả sau layout của nó |
| `Tuan4/` | PVT 45 điểm (Bảng B), bản nháp Chương 3, Bảng A so sánh với TV1 (`SO_SANH_TV1.md`; số đo thô và netlist MS-DFF trong `so_sanh/`) |
| `KET_QUA_ADE_L.md`, `HUONG_DAN_TEST.md` | kết quả và cách chạy các test ADE L |

Mỗi báo cáo có bản `.md` và `.pdf`.

## Mở thư viện Virtuoso

```
cd Nguyen_Phuoc_An/cadence && virtuoso &
```

Cần gpdk090 v4.6; sửa đường dẫn trong `cadence/cds.lib` nếu cài ở nơi khác. Library Manager → `TV2_TSPC` → `TSPC_DFF_R` hoặc `TSPC_DFF_S` → view `schematic`, `symbol`, `layout`, `av_extracted`.
Testbench `TB_SO_SANH_TV1` cần thêm thư viện `VLSI_TV1` của TV1 (`HUONG_DAN_TEST.md` mục 4).

## Ghi chú về ảnh

- `anh/schematic/`, `anh/symbol/`: Virtuoso Schematic / Symbol Editor, mở chỉ đọc.
- `anh/layout/`: cửa sổ Virtuoso Layout Suite, mở chỉ đọc.
- `anh/drc_lvs/`: cửa sổ Layout Suite của cell và cửa sổ kết quả Assura DRC (0 luật vi phạm, 6800 luật đã kiểm) và LVS (matched).
- `anh/ade_l/`: cửa sổ ADE L (bảng Outputs) và ViVA của từng lần chạy; `_curve` là đồ thị t_CQ theo t_DC / t_CD.
- Ảnh trong `Tuan3/img/` và `anh/stick/` được vẽ lại từ dữ liệu layout, không phải ảnh chụp.

## Còn lại

- Ghép dải 8 bit với TV4; thống nhất tên chân (bảng trên).
- So diện tích layout với MS-DFF khi TV1 có layout.
- Slide phần TV2.
