# 3. Testbench và cách mô phỏng

[← 2. Thiết kế mạch](2_thiet_ke_mach.md) · [README](../README.md) · [4. Kết quả →](4_ket_qua.md) · [5. Layout →](5_layout.md)

## 3.1. Luồng kiểm chứng

```mermaid
flowchart LR
    M["golden_model/lfsr_golden_tv4.m<br/>(MATLAB)"] -- "out/*.csv" --> G["scripts/gen_tb.py"]
    G -- "tb/*.scs<br/>tb/*.exp" --> S["Spectre<br/>scripts/run_tv4.sh"]
    S -- "tran.tran (psfascii)" --> C["scripts/check_tv4.awk"]
    C --> R["PASS n/301<br/>trễ CLK→Q, công suất<br/>dòng RESULT"]
    N["scripts/ngspice/<br/>precheck_ngspice.py"] -. "kiểm tra nối dây trước" .-> S
```

## 3.2. Testbench (`tb/`)

| Testbench | Mạch | Corner | Ghi chú |
|---|---|---|---|
| `tb_MS_LFSR` | MS_LFSR_8bit | NN, SS, FF | mỗi Q tải 1 INV_X1 |
| `tb_TSPC_LFSR` | TSPC_LFSR_8bit | NN, SS, FF | như trên |
| `tb_TSPC_LFSR_CMOS` | TSPC_LFSR_8bit_CMOS | NN, SS, FF | như trên |
| `tb_TSPC_CFSR` | TSPC_CFSR_8bit | NN, SS, FF | chuỗi 256 trạng thái từ 0x00 |
| `tb_LT_RTPG_LP0`, `tb_LT_RTPG_LP1` | TSPC_LFSR_8bit + LT_RTPG_8bit, LP = 0 / 1 | NN, SS, FF | mỗi V_i tải 4 INV_X1 (giả lập ngõ vào CUT) |
| `tb_MS_LFSR_slew`, `tb_TSPC_LFSR_slew` | clock nối thẳng nguồn, không qua đệm | NN | quét độ dốc sườn clock |
| `tb_MS_LFSR_post`, `tb_TSPC_LFSR_post` | netlist trích RC sau layout (`layout/rcx/*_post.scs`) | NN, SS, FF | giống `tb_*_LFSR`, chỉ thay khối LFSR; xem [5. Layout](5_layout.md) |

Mỗi testbench gồm: thân `tb_<tên>.scs`, ba file corner `tb_<tên>_<NN|SS|FF>.scs` (chỉ khác `section=` của model) và bảng mong đợi `tb_<tên>.exp`. Tất cả sinh bằng `python3 scripts/gen_tb.py`, không sửa tay (trừ các bản `_asad`, `_ck` thêm ngày 24/11, xem 3.4).

**Kích thích** (T = 2 ns, 500 MHz):
- RST = 1 trong [0; 0,5T] rồi về 0; cạnh lên clock thứ k tại thời điểm kT;
- **300 cạnh clock → 301 vector** (k = 0..300): đi qua trọn chu kỳ 255, quay về seed 0x01 rồi chạy tiếp 45 chu kỳ;
- clock lý tưởng (sườn 20 ps) qua 2 tầng `INV_CLK` để có sườn và tải thật.

**Ba nguồn riêng** để tách công suất:

| Nguồn | Cấp cho | Đo |
|---|---|---|
| `VVDD` | mạch đang thử (DUT) | P_DUT |
| `VVDDCK` | 2 INV_CLK đệm clock | P_clock |
| `VVDDL` | tải INV_X1 ở ngõ ra | P_tải (công suất ngõ vào CUT) |

**Bảng mong đợi `.exp`** (cùng định dạng với TV3, thêm nhiều ngõ ra):
```text
T 2e-09                          chu kỳ clock (s)
MARGIN 1e-10                     lấy mẫu tại (k+1)T - MARGIN = 5 % T trước cạnh kế tiếp
STRICT 1                         mức ra phải cách ray <= 10 % VDD
OUT Q0 Q1 Q2 Q3 Q4 Q5 Q6 Q7
V 0 0 10000000 ; k=0 Q=01        vector k, có đo trễ (0/1), bit mong đợi theo thứ tự OUT
V 1 1 11000000 ; k=1 Q=03
```

**Kiểm tra** (`scripts/check_tv4.awk`, mở rộng từ `check.awk` của TV3 (bản 14/11)): đọc `tran.tran` (psfascii), so từng ngõ ra ở từng vector, đo trễ CLK→Q lớn nhất (lần cắt VDD/2 cuối của ngõ ra, tính từ giữa sườn clock lý tưởng, đã gồm 2 tầng đệm) và công suất trung bình của 3 nguồn. Mạch đạt khi **mọi** vector đúng.

## 3.3. Chạy Spectre

Cần Cadence MMSIM (Spectre) và model gpdk090. Đường dẫn model nằm ở biến `MODEL` trong `scripts/gen_tb.py` (mặc định `/home/buet/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs`); đổi xong chạy lại `gen_tb.py`.

```bash
cd Huynh_Anh_Tuan
bash scripts/run_tv4.sh                                   # 30 testbench NN/SS/FF: 24 trước layout + 6 hậu layout (khoảng 70 phút)
bash scripts/run_tv4.sh tb/tb_TSPC_LFSR_NN.scs            # một testbench
```

Kết quả trong `out/` (không đưa lên git):

| File | Nội dung |
|---|---|
| `out/<tb>.check` | PASS/FAIL, số vector đúng, vector có trễ lớn nhất, công suất 3 nguồn |
| `out/spectre_results.txt` | một dòng `RESULT` mỗi lần chạy |
| `out/<tb>/tran.tran.gz` | dạng sóng (nén; đặt `KEEP_RAW=1` để giữ nguyên) |

Ví dụ một dòng kết quả:
```text
PASS: 301/301 vector dung, 0 sai
RESULT tb_TSPC_LFSR_NN PASS 301/301 T=2e-09 tre_ps=186.6 P_dut_uW=63.456 P_clk_uW=24.047 P_tai_uW=3.300 ...
```

Xem dạng sóng: `gunzip out/tb_TSPC_LFSR_NN/tran.tran.gz && viva -datadir out/tb_TSPC_LFSR_NN &`.

## 3.4. Tần số tối đa và độ dốc sườn clock

```bash
# f_max: quét chu kỳ clock (ps), mỗi điểm chạy đủ 301 vector
bash scripts/run_fmax.sh tb_TSPC_LFSR NN "500 400 350 320 300 280 260 250"
bash scripts/run_fmax.sh tb_MS_LFSR   SS "1000 900 800 700 650 600"

# Sườn clock: quét thời gian lên/xuống (ps), T = 2 ns
bash scripts/run_slew.sh tb_TSPC_LFSR_slew NN "20 100 200 300 400 600 800"
```

f_max là tần số cao nhất mà mọi vector đều đúng và mọi chu kỳ dài hơn cũng đúng. Kết quả: `out/fmax_<tb>_<corner>.txt`, `out/slew_<tb>_<corner>.txt`.

### PVT

```bash
# 3 corner x VDD x nhiet do, 500 MHz, moi diem 301 vector; ket qua out/pvt_<tb>.txt
bash scripts/run_pvt.sh tb_TSPC_LFSR_post "NN SS FF" "0.8 1.0 1.2" "0 27 125"
bash scripts/run_pvt.sh tb_MS_LFSR        "NN SS FF" "0.8 1.0 1.2" "0 27 125"
```

Script đổi mọi nguồn 1,2 V trong testbench (DUT, clock, tải, xung CLK/RST) thành VDD đang quét, đổi `temp`, rồi kiểm tra bằng `check_tv4.awk -v VDDV=<VDD>` (ngưỡng VDD/2, mức logic cách ray ≤ 10 % VDD). Mỗi bản 27 điểm, khoảng 3 phút mỗi điểm.

### Testbench thêm ngày 24/11/2026

| Testbench | Khác với bản gốc | Dùng để |
|---|---|---|
| `tb_TSPC_LFSR_asad_{NN,SS,FF}`, `tb_TSPC_LFSR_asad_slew_NN` | include `depend/tv2/cells_asad/` (netlist TV2 thêm as/ad, sinh bằng `scripts/add_asad.py`) | so sánh công bằng với MS của TV1 (netlist TV1 có as/ad) |
| `tb_MS_LFSR_ck_{NN,SS,FF}` | inverter tạo CLKB bên trong khối MS lấy nguồn từ VVDDCK | P_clk của MS gồm cả công suất tạo CLKB (công suất mạng clock đầy đủ) |

## 3.5. Virtuoso: thư viện `tv4`

Schematic và symbol vẽ tự động từ netlist, nên luôn khớp với mạch đã mô phỏng. Bản đã vẽ sẵn (thư viện `tv4` và layout `tv4_lay`) có trong [`cadence/`](../cadence/README.md): chỉ cần thêm một dòng `SOFTINCLUDE` vào `cds.lib` là mở được, không phải chạy lại các bước dưới.

```bash
python3 scripts/cadence/gen_skill.py        # netlist -> scripts/cadence/tv4_build.il
```

Trong CIW của Virtuoso:
```lisp
load("<thu muc>/scripts/cadence/tv4_lib.il")     ; tao thu vien tv4 gan gpdk090 (neu chua co), them DEFINE vao cds.lib
tv4Overwrite = t                                 ; (tuy chon) ve lai cell da co
load("<thu muc>/scripts/cadence/tv4_build.il")   ; ve schematic + symbol tung cell, chay schCheck, in so loi
```

Thư viện tạo tại `/home/buet/pjck_tv4/tv4` (biến `path` trong `tv4_lib.il`), nhật ký `/home/buet/pjck_tv4/tv4_build_log.txt`; đổi hai đường dẫn này nếu máy khác. `tv4_build.il` xóa cell cũ (hoặc CDF cũ) trước khi vẽ lại, để không bật hộp thoại "Overwrite Base Cell CDF".

Mô phỏng bằng ADE L: tạo cell testbench có DUT lấy từ `tv4`, nguồn `vdc` 1,2 V cho VDD, `vpulse` cho CLK (chu kỳ 2 ns, sườn 20 ps) và RST (1 → 0 tại 1 ns); Model Libraries trỏ tới `gpdk090.scs`, section NN; `tran` 602 ns, `moderate`; cách dựng giống testbench Spectre ở mục 3.2.

Vẽ lại khối cho dễ đọc, dựng testbench schematic và mô phỏng ngay trong Virtuoso (luồng ADE/OCEAN), trong CIW:
```lisp
load("<thu muc>/scripts/cadence/ve_khoi_de_doc.il")
vkAll()                                                   ; TSPC_LFSR_8bit, _CMOS, TSPC_CFSR_8bit, LT_RTPG_8bit
vkTb("tb_TSPC_LFSR_8bit" "TSPC_LFSR_8bit")                ; tuong tu: tb_TSPC_CFSR_8bit, ("tb_LT_RTPG_8bit" "LT")
vkSim("tb_TSPC_LFSR_8bit" "NN" '("CLK" "RST" "Q0" "Q1" "Q2" "Q3" "Q4" "Q5" "Q6" "Q7") nil "<thu muc ra>")
vkExport("TSPC_LFSR_8bit" "schematic" "<ra>.png" 4800 2700)
```
`vkSim` ghi giá trị các tín hiệu tại (k+1)T − 0,1 ns ra file `<tb>_<corner>_mau.txt`, so với bảng `.exp` như testbench netlist (22/11/2026: tb_TSPC_LFSR, tb_TSPC_CFSR, tb_LT_RTPG LP = 0 và 1 đều 301/301; 04/12/2026: tb_TSPC_CFSR_8bit với CFSR_FB_OPT3, NN, 301/301). Ảnh dạng sóng chụp từ ViVA rồi ghép dải giá trị bus bằng `scripts/hinh/ghep_dang_song.py`.

## 3.6. Kiểm tra nhanh bằng ngspice (không cần Cadence)

```bash
python3 scripts/ngspice/precheck_ngspice.py                 # 6 testbench NN
python3 scripts/ngspice/precheck_ngspice.py tb_TSPC_LFSR    # một testbench
```

Script dịch netlist Spectre sang SPICE, dùng mô hình MOS level 1 giả (VT 0,35 V) và cùng bảng `.exp`. Chỉ để bắt lỗi nối dây, thứ tự chân, logic trước khi chạy Spectre; số trễ và công suất ở đây **không** dùng làm kết quả. Đã bắt được 2 lỗi trước khi vào Spectre: trùng tên nút hoa/thường (SPICE không phân biệt `d` và `D`) và chia sẻ điện tích ở chân SET của TSPC tạm.
