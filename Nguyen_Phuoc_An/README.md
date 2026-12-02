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
| Layout | R 8,68 × 2,76 µm = 23,96 µm²; S 8,00 × 2,76 µm = 22,08 µm²; stick diagram vẽ từ GDS |
| Kiểm tra vật lý | DRC 0 luật vi phạm, LVS Match với CDL xuất từ schematic mới, cả hai cell (02/12/2026); RCX ra view av_extracted |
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
| TSPC_DFF_R | 15 | 23,96 | 67,6 / 64,3 | 78,9 / 76,4 | 40 / 30 | 17,1 / 6,4 |
| TSPC_DFF_S | 15 | 22,08 | 69,1 / 83,8 | 82,1 / 100,0 | 40 / 30 | 19,1 / 6,1 |

PVT sau layout (`Tuan4/KET_QUA_TUAN4.md`): t_pcq xấu nhất ở SS 0,8 V 125 °C là 259,9 ps (R) và 333,9 ps (S).

## Đối chiếu với chuẩn TV3

| Mục | TV3 | TV2 | Kết quả |
|---|---|---|---|
| Chiều cao cell | 2,76 µm | 2,76 µm | trùng |
| Ray GND dưới, VDD trên, Metal1 | rộng 0,24 µm | rộng 0,24 µm | trùng |
| Chân tín hiệu | Metal1 | Metal1 | trùng |
| Tên chân nguồn | VDD, GND | VDD, GND | trùng |
| Bước cột | 0,27 µm | không theo lưới này (8,68 và 8,00 µm không phải bội của 0,27) | chưa trùng |
| Tên chân Reset | (kế hoạch nhóm: RESET) | `RST` ở cell R, `SET` ở cell S | khác kế hoạch, chưa đổi |
| Cấu trúc thư mục | `cadence/`, `anh/`, `layout/` | `cadence/`, `anh/`, thư mục theo tuần | cùng chuẩn |
| Test trong Virtuoso | ADE L + ViVA, `tb_ade.il` | ADE L + ViVA, `tb_ade.il` | cùng chuẩn |

Hai điểm chưa trùng cần nhóm thống nhất trước khi TV4 ghép dải 8 bit: đổi `RST` thành `RESET` (phải sửa schematic, layout và chạy lại LVS) và canh chiều rộng cell theo bước cột 0,27 µm.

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

- Ghép dải 8 bit với TV4; thống nhất tên chân và bước cột (bảng trên).
- Setup / hold, f_max ở góc SS, FF sau layout (hiện ADE L ở NN).
- So diện tích layout với MS-DFF khi TV1 có layout.
- Slide phần TV2.
