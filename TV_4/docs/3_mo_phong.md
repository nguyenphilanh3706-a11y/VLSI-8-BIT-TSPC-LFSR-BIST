# 3. Testbench và cách mô phỏng (ADE L)

[← 2. Thiết kế mạch](2_thiet_ke_mach.md) · [README](../README.md) · [4. Kết quả →](4_ket_qua.md) · [5. Layout →](5_layout.md)

Từ 12/12/2026 mọi số liệu của TV4 đo bằng **ADE L trong Virtuoso**, giống cách các thành viên khác trong nhóm. Testbench là schematic trong thư viện `tv4`. ADE L netlist từ schematic rồi chạy Spectre, và các cột Outputs tính kết quả ngay trong ADE. Các lượt quét nhiều điểm (f_max, PVT, sườn clock) chạy bằng OCEAN. OCEAN gọi cùng bộ netlist và Spectre với ADE L, chỉ khác là chạy tự động từng điểm.

## 3.1. Luồng kiểm chứng

```mermaid
flowchart LR
    M["golden_model/lfsr_golden_tv4.m<br/>(MATLAB)"] -- "bảng mong đợi" --> E["ade/exp/*.exp"]
    S["Schematic testbench<br/>tv4/tb_*"] --> A["ADE L<br/>(Spectre, gpdk090)"]
    E --> O["Outputs ADE<br/>ade/tv4_ade.il"]
    A --> O
    O --> R["số vector đúng /301<br/>trễ CLK→Q max<br/>P_DUT, P_clk, P_tải"]
    A -. "quét nhiều điểm" .-> C["OCEAN<br/>ade/batch/*.il"] --> V["ade/so_lieu/*.csv"]
```

## 3.2. Testbench (schematic trong thư viện `tv4`)

| Testbench | Mạch | Corner | Ghi chú |
|---|---|---|---|
| `tb_TSPC_LFSR_8bit` | TSPC_LFSR_8bit | NN, SS, FF | mỗi Q tải 1 INV_X1 |
| `tb_TSPC_LFSR_8bit_CMOS` | TSPC_LFSR_8bit_CMOS | NN, SS, FF | như trên |
| `tb_TSPC_CFSR_8bit` | TSPC_CFSR_8bit (V34 + TSPC_DFF_R_OPT) | NN, SS, FF | 256 trạng thái từ 0x00 |
| `tb_MS_LFSR_8bit` | MS_LFSR_8bit (cell TV1) | NN, SS, FF | inverter tạo CLKB lấy nguồn VDD của DUT |
| `tb_MS_LFSR_ck` | MS_LFSR_8bit_ck | NN, SS, FF | inverter tạo CLKB lấy nguồn VDDCK: P_clk gồm cả phần tạo CLKB |
| `tb_LT_RTPG_8bit` | TSPC_LFSR_8bit + LT_RTPG_8bit | NN, SS, FF | biến `lp` = 0 / 1; mỗi V_i tải 4 INV_X1 (giả lập ngõ vào CUT) |
| `tb_TSPC_LFSR_slew`, `tb_MS_LFSR_slew` | clock nối thẳng nguồn, không qua đệm | NN | quét độ dốc sườn clock (biến `trf`) |
| `tb_cmp_CFSR_CMOS`, `tb_cmp_CFSR_FB`, `tb_cmp_CFSR_OPT`, `tb_cmp_CFSR_OPT3` | thanh ghi 8 TSPC_DFF_R với khối hồi tiếp CFSR_FB_CMOS / CFSR_FB / CFSR_FB_OPT / CFSR_FB_OPT3 của TV3 | NN, SS, FF | so sánh khối hồi tiếp ([4.4](4_ket_qua.md#44-so-sánh-khối-hồi-tiếp-cfsr-của-tv3-trong-thanh-ghi-tspc)) |

Sau layout không có testbench riêng: cùng testbench nhưng chạy view **config** để chọn netlist trích RC của khối (`av_extracted`, Assura RCX):

| Config | Khối gắn `av_extracted` |
|---|---|
| `tb_TSPC_LFSR_8bit/post`, `tb_TSPC_CFSR_8bit/post`, `tb_MS_LFSR_8bit/post` | cả khối thanh ghi |
| `tb_LT_RTPG_clk2/post` | TSPC_LFSR_8bit và LT_RTPG_8bit (hai dải layout, clock vào từng dải qua 1 tầng đệm) |
| `tb_cmp_CFSR_{CMOS,FB,OPT,OPT3}/rcx` | chỉ khối hồi tiếp của TV3, flip-flop vẫn là schematic |

**Kích thích** (giống nhau ở mọi testbench; biến thiết kế `tclk`, `vdd`, `trf`, `lp`):
- RST = 1 trong [0; 0,5T] rồi về 0; cạnh lên clock thứ k ở thời điểm kT;
- **300 cạnh clock → 301 vector** (k = 0..300): đi qua trọn chu kỳ 255, quay về seed 0x01 rồi chạy tiếp 45 chu kỳ;
- CLK là `vpulse` lý tưởng (sườn `trf` = 20 ps) qua 2 tầng `INV_CLK` để có sườn và tải thật;
- `tran` dài 301,2·T, `errpreset = moderate`, `maxstep = 20 ps`, 27 °C;
- Model Libraries: `gpdk090.scs` section NN / SS / FF, thêm `ade/luu_tin_hieu.scs` (lưu dòng 3 nguồn và các nút CLK, RST, Q, V).

**Ba nguồn riêng** để tách công suất:

| Nguồn | Cấp cho | Cột Outputs |
|---|---|---|
| `VVDD` | mạch đang thử (DUT) | `P_DUT_uW` |
| `VVDDCK` | 2 INV_CLK đệm clock | `P_clk_uW` |
| `VVDDL` | tải INV_X1 ở ngõ ra | `P_tai_uW` (công suất ngõ vào CUT) |

![Testbench tb_TSPC_LFSR_8bit](images/ade/sch_tb_TSPC_LFSR_8bit.png)

## 3.3. Các cột Outputs (`ade/tv4_ade.il`)

Nạp `load("<repo>/Huynh_Anh_Tuan/ade/tv4_ade.il")` trong CIW trước khi mở ADE. Mỗi testbench có 5 cột:

| Cột | Biểu thức | Ý nghĩa |
|---|---|---|
| `so_vector_dung_301` | `tv4aPass("<exp>" VAR("tclk") VAR("vdd"))` | số vector đúng; lấy mẫu tại (k+1)T − 5 % T, mức logic phải cách ray ≤ 10 % VDD |
| `tre_max_ps` | `tv4aTre(...)` | trễ CLK→Q lớn nhất: lần cắt VDD/2 cuối cùng của mỗi ngõ ra trong chu kỳ k, trừ kT + 10 ps (giữa sườn clock lý tưởng, đã gồm 2 tầng đệm) |
| `P_DUT_uW`, `P_clk_uW`, `P_tai_uW` | `tv4aP("/VVDD/PLUS" VAR("vdd"))` … | VDD × trung bình \|dòng\| của từng nguồn trên cả 301 chu kỳ |

Bảng mong đợi `ade/exp/{lfsr,cfsr,lt_lp0,lt_lp1}.exp` sinh từ golden model MATLAB:
```text
T 2e-09                          chu kỳ clock (s)
MARGIN 1e-10                     lấy mẫu 5 % T trước cạnh kế tiếp
STRICT 1                         mức ra phải cách ray <= 10 % VDD
OUT Q0 Q1 Q2 Q3 Q4 Q5 Q6 Q7
V 0 0 10000000 ; k=0 Q=01        vector k, có đo trễ (0/1), bit mong đợi theo thứ tự OUT
V 1 1 11000000 ; k=1 Q=03
```
Mạch đạt khi **mọi** vector đúng (301/301).

![ADE L tb_TSPC_LFSR_8bit NN](images/ade/ade_TSPC_LFSR.png)

## 3.4. Chạy hàng loạt bằng OCEAN

| File | Nội dung | Kết quả |
|---|---|---|
| `ade/batch/a_500MHz_truoc_layout.il` | 7 mạch × NN/SS/FF, 500 MHz | `ade/so_lieu/a_500MHz_truoc_layout.csv` |
| `ade/batch/a2_so_sanh_cfsr.il` | 4 khối hồi tiếp × (schematic, RCX) × 3 corner | `a2_so_sanh_cfsr.csv` |
| `ade/batch/b_500MHz_sau_layout.il` | 5 mạch sau layout × 3 corner | `b_500MHz_sau_layout.csv` |
| `ade/batch/c_fmax_truoc_layout.il`, `d_fmax_sau_layout.il` | quét chu kỳ, bước 10–20 ps, dừng sau 2 điểm sai liên tiếp | `c_*.csv`, `d_fmax_sau_layout.csv` |
| `ade/batch/e_pvt.il` | 3 corner × VDD 0,8/1,0/1,2 V × 0/27/125 °C | `e_pvt.csv` |
| `ade/batch/f_suon_clock.il` | sườn clock 20–1000 ps, NN | `f_suon_clock.csv` |

```bash
cd ~/cds_work                                  # thư mục có cds.lib khai thư viện tv4
ocean -nograph < Huynh_Anh_Tuan/ade/batch/c_fmax_truoc_layout.il > c.log
python3 Huynh_Anh_Tuan/ade/tong_hop.py         # gom CSV thành ade/so_lieu/TONG_HOP.md
```

Mỗi dòng CSV: `nhan, cell, corner, T_ps, VDD, temp_C, trf_ps, ket_qua, dung, tong, tre_max_ps, P_DUT_uW, P_clk_uW, P_tai_uW, E_DUT_pJ, E_clk_pJ`. Điểm đã có trong CSV không chạy lại (chạy tiếp được khi bị ngắt). Muốn chạy song song nhiều tiến trình OCEAN thì đặt `tv4aTag` khác nhau để mỗi tiến trình có thư mục netlist riêng. f_max là chu kỳ nhỏ nhất mà nó và mọi chu kỳ lớn hơn đều đúng 301/301. PVT đổi mọi nguồn 1,2 V (DUT, clock, tải, xung CLK/RST) theo biến `vdd`, và kiểm tra ở ngưỡng VDD/2.

Đường dẫn trong các file `.il` (`/home/buet/pjck_tv4/gh10/ade/`, model `/home/buet/cadence/gpdk090_v4.6/...`) là của máy ảo TV4; đổi lại nếu chạy ở máy khác.

## 3.5. Ảnh minh chứng

`ade/anh/chup_anh.sh` mở từng testbench trong ADE L (NN, 500 MHz), chạy, chụp cửa sổ ADE (cột Outputs có giá trị) rồi mở kết quả trong ViVA dạng strip (0–42 ns) và chụp toàn màn hình; `ade/anh/cat_vung_do_thi.py` cắt ảnh ViVA chỉ giữ vùng đồ thị. Ảnh nằm ở `docs/images/ade/` (`ade_<mạch>.png`, `viva_<mạch>.png`). `ade/anh/tv4_bieu_do.il` vẽ các đường quét từ CSV thành đồ thị ViVA (`bd_*.png`).

## 3.6. Virtuoso: thư viện `tv4`

Schematic và symbol vẽ tự động từ netlist (thư viện `tv4` tạo trước bằng `scripts/cadence/tv4_lib.il`), nên luôn khớp với mạch đã mô phỏng. Bản đã vẽ sẵn (thư viện `tv4` gồm cả testbench và config, layout `tv4_lay`) có trong [`cadence/`](../cadence/README.md): chỉ cần thêm một dòng `SOFTINCLUDE` vào `cds.lib` là mở được.

```bash
cd scripts/cadence/ve_dep
python3 run.py                       # kiem tra hinh hoc + anh xem truoc (prev/)
python3 emit_skill.py ve_dep.il      # netlist -> SKILL
```

Trong CIW (cần thư viện `tv4` gắn gpdk090 và thư viện của TV2, TV3 khai báo với tên `TV2_NEW`, `TV3_NEW` để chép cell):
```lisp
load("<thu muc>/scripts/cadence/ve_dep/ve_dep.il")   ; chep cell TV2/TV3, ve symbol + schematic + testbench, chay schCheck
```
Config sau layout: `ade/sau_layout/rcx_dfii.sh` chạy Assura LVS + RCX xuất `av_extracted`, rồi `load("ade/sau_layout/tv4_cfg.il")` chép `av_extracted` vào `tv4` và tạo các view config ở 3.2.
