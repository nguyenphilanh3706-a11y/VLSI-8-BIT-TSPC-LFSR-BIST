# TV4 – Lõi PRNG/LFSR 8 bit và kiểm chứng toán học

Phần việc của **Thành viên 4 – Huỳnh Anh Tuấn** trong đồ án *8-bit TSPC LFSR BIST* (Cadence Virtuoso IC6.1.5, gpdk090, VDD 1,2 V).

Bộ sinh mẫu giả ngẫu nhiên 8 bit (PRPG) với đa thức nguyên thủy **P(x) = 1 + x + x⁶ + x⁷ + x⁸**, làm theo hai kiểu flip-flop để so sánh: master-slave cổng truyền (bản chuẩn) và TSPC một pha clock (bản đề xuất). Kèm theo bộ sinh mẫu ít chuyển mạch LT-RTPG và một golden model MATLAB để kiểm chứng từng chu kỳ.

| Hạng mục | Trạng thái |
|---|---|
| Golden model MATLAB (255 trạng thái, đa thức nguyên thủy, Golomb, CFSR, LT-RTPG) | Xong |
| MS_LFSR_8bit, TSPC_LFSR_8bit, TSPC_CFSR_8bit, LT_RTPG_8bit (netlist + schematic/symbol) | Xong; bản TSPC dùng flip-flop của TV2, bản MS dùng flip-flop của TV1 |
| Mô phỏng Spectre trước layout, 300 chu kỳ, 3 corner NN/SS/FF | 27/27 testbench PASS 301/301 (TSPC với flip-flop TV2, MS với flip-flop TV1) |
| f_max, độ dốc sườn clock, so sánh MS và TSPC trước layout | Xong (cell thật của TV1 và TV2; MS chạy lại 06/12 sau khi TV1 sửa thân pMOS của NOR) |
| PVT: 3 corner × VDD 0,8/1,0/1,2 V × 0/27/125 °C | **Xong**: 81/81 điểm PASS 301/301 (MS, TSPC trước layout, TSPC sau layout) |
| Công suất mạng clock đo riêng | Xong (24/11): gồm cả inverter tạo CLKB của bản MS |
| Thay flip-flop TV2 (TSPC) | **Xong** (22/11): netlist (15/15 testbench TSPC PASS 301/301) và layout (commit TV2 `ac228bf`) |
| Thay flip-flop TV1 (MS) | **Xong**: netlist (24/11, `MS_DFF_SetReset` commit TV1 `fa999e9`; thân pMOS NOR theo `069a482`) và layout (06/12, cell con layout TV1 commit `2d9711a`) |
| Layout dải TSPC_LFSR_8bit và MS_LFSR_8bit (khuôn cell TV3), DRC/LVS/RCX | Xong: DRC 0 lỗi, LVS khớp. TSPC dùng layout flip-flop TV2, MS dùng cell con layout flip-flop TV1 |
| Layout dải TSPC_CFSR_8bit và LT_RTPG_8bit (04/12) | Xong: DRC 0 lỗi, LVS khớp ([5.6](docs/5_layout.md#56-dải-tspc_cfsr_8bit-và-lt_rtpg_8bit-04122026)) |
| Mô phỏng hậu layout (RCX) NN/SS/FF | 6/6 testbench PASS 301/301; thêm 9/9 cho CFSR và LFSR + LT-RTPG (04/12) |

> **Trạng thái phần TV4: Hoàn thành.** Bản MS chỉ dùng để so sánh. So sánh MS/TSPC đã dùng cell thật của TV1 và TV2 ở cả trước và sau layout (06/12/2026).

> **Đọc nhanh:** [KET_QUA_TV4.md](KET_QUA_TV4.md) (tóm tắt kết quả 1 trang) · [HUONG_DAN_TV4.md](HUONG_DAN_TV4.md) (chân khối, quy tắc dùng, cách chạy lại) · [Delay_Q/](Delay_Q/README.md) (đo trễ theo chuẩn nhóm) · [cadence/](cadence/README.md) (thư viện Virtuoso `tv4`, `tv4_lay`) · [`report1,4.docx`](report1,4.docx) (Chương 1 + Chương 4) · [Gói cho TV5](For_TV5/README_TV5.md) · [Gói cho TV6](For_TV6/README_TV6.md).

> **Flip-flop đang dùng:** bản TSPC dùng **cell thật của TV2** (TSPC_DFF_R/S 15T, có keeper) cả ở netlist (commit `25fc686`) lẫn layout (commit `ac228bf`). Bản MS dùng **cell thật của TV1** (`MS_DFF_SetReset` 26T) ở netlist (commit `fa999e9`, thân pMOS NOR nối VDD theo commit `069a482`) và layout (cell con NOR/TG/INV_QB, commit `2d9711a`). Cách thay: [Thiết kế mạch, 2.5](docs/2_thiet_ke_mach.md#25-thay-flip-flop-tạm).

## Kết quả chính

![So sánh MS và TSPC](docs/images/so_sanh_MS_TSPC.png)

| Trước layout, NN, 27 °C, 500 MHz | Transistor | Trễ CLK→Q | P_DUT (logic) | P mạng clock | P_DUT + P_clock | f_max NN / SS |
|---|---:|---:|---:|---:|---:|---:|
| MS_LFSR_8bit (cell TV1) | 234 | 141,2 ps | 63,8 µW | 19,0 µW | 82,8 µW | 3,23 / 2,27 GHz |
| **TSPC_LFSR_8bit (cell TV2)** | **144** | **143,1 ps** | **42,0 µW** | **24,0 µW** | **66,0 µW** | **4,17 / 2,86 GHz** |
| TSPC so với MS | **−38,5 %** | +1,3 % | **−34,1 %** | +26 % | **−20,2 %** | **×1,29 / ×1,26** |

Hai bản đều dùng netlist có `as/ad` (TV1 có sẵn; netlist TV2 được thêm theo đúng quy ước TV2 dùng trong bảng so sánh của TV2, [`scripts/add_asad.py`](scripts/add_asad.py)). P mạng clock = 2 inverter đệm clock, cộng inverter tạo CLKB nằm trong khối MS. Mỗi flip-flop: 15T so với 26T (**−42,3 %**). Kết luận: TSPC ít transistor hơn, tổng công suất thấp hơn và f_max cao hơn; trễ gần ngang MS; mạng clock của TSPC tốn hơn vì MOS nối clock của cell TV2 rộng 240–480 nm (cổng truyền của TV1 chỉ 120 nm).

**PVT** (500 MHz, 3 corner × VDD 0,8/1,0/1,2 V × 0/27/125 °C, cùng lưới với TV2): **81/81 điểm PASS 301/301** cho MS (TV1), TSPC trước layout và TSPC sau layout. Trễ xấu nhất ở SS, 0,8 V, 125 °C: MS 472,5 ps, TSPC 475,1 ps, TSPC sau layout 776,8 ps (vẫn dưới chu kỳ 2 ns). [`results/pvt/`](results/pvt/)

![PVT](docs/images/pvt_tre.png)

**Sau layout** (trích RC, NN, 500 MHz; TSPC dùng layout flip-flop TV2, MS dùng cell con layout flip-flop TV1; chi tiết ở [5. Layout](docs/5_layout.md)):

| | Diện tích dải | Trễ CLK→Q | P_DUT + P_clock | f_max NN / SS |
|---|---:|---:|---:|---:|
| MS_LFSR_8bit (cell TV1) | 485,87 µm² | 454,2 ps | 210,3 µW | 1,30 / 0,91 GHz |
| **TSPC_LFSR_8bit (cell TV2)** | **218,10 µm²** | **238,8 ps** | **102,3 µW** | **2,63 / 1,85 GHz** |
| TSPC so với MS | **−55,1 %** | **−47,4 %** | **−51,4 %** | **×2,02 / ×2,04** |

Tính riêng cell một flip-flop: 23,96 µm² (TSPC_DFF_R) so với 44,71 µm² (4 NOR + 4 TG + INV_QB của TV1), **−46,4 %**; dải MS còn thêm 64 cell đệm FILL2 (95,4 µm²) để kéo chân cổng truyền ra ngoài. Sau layout MS chậm đi nhiều hơn TSPC (trễ ×3,2 so với ×1,7) vì dải dài 176 µm: dây Q0 vào khối XOR dài 151 µm, CLK/CLKB 161 µm, trong khi cổng truyền chỉ 120 nm.

![So sánh sau layout](docs/images/so_sanh_hau_layout.png)

![Layout TSPC_LFSR_8bit](docs/images/layout_TSPC_LFSR_8bit.png)

- **Đúng chức năng:** cả 4 mạch LFSR/CFSR và LT-RTPG khớp golden model ở **301/301 trạng thái** (300 cạnh clock, qua trọn chu kỳ 255 và quay về seed 0x01) ở cả 3 corner.
- **TSPC_CFSR_8bit dùng CFSR_FB_OPT3 của TV3 (từ 04/12/2026):** đúng 256 trạng thái ở cả 3 corner; so với CFSR_FB_OPT dùng trước đó: 162 → **156** transistor, P_DUT **−2,2 %**, trễ ≈ −1 %, f_max SS trước layout 2,22 → **2,33 GHz**, f_max NN không đổi (3,33 GHz trước layout, 3,57 GHz với RCX của khối) vì giới hạn nằm ở flip-flop ([4.3.2](docs/4_ket_qua.md#432-cfsr_fb_opt3-của-tv3-trong-thanh-ghi-tspc-04122026)). So sánh các khối cũ: [4.3.1](docs/4_ket_qua.md#431-so-sánh-3-khối-hồi-tiếp-cfsr-của-tv3-trong-thanh-ghi-tspc-22112026).
- **Layout CFSR và LT-RTPG (04/12/2026):** dải `TSPC_CFSR_8bit` 84,02 × 2,76 µm (231,9 µm²) và `LT_RTPG_8bit` 169,88 × 2,76 µm (468,9 µm²), DRC 0 lỗi, LVS khớp. Hậu layout PASS 301/301 ở NN/SS/FF; CFSR trễ NN 210,2 ps, f_max NN 2,22 GHz, SS 1,54 GHz (vẫn trên mục tiêu 1,2–1,5 GHz). LT-RTPG với LP = 1 giảm công suất tải CUT −46,9 % (NN). Khối sinh mẫu LFSR + LT-RTPG sau layout đạt f_max ≥ 2,00 GHz (NN) và **1,56 GHz (SS)**, tức chạy đúng ở cả dải 1,2–1,5 GHz ở mọi corner. Mỗi dải TSPC cần nhánh đệm clock riêng: dùng chung một cặp INV_CLK cho 16 flip-flop thì sườn clock chậm, corner FF sai 7/301. Chi tiết: [5.6](docs/5_layout.md#56-dải-tspc_cfsr_8bit-và-lt_rtpg_8bit-04122026).
- **Tải clock:** 32 cổng MOS nối clock (TSPC) so với 66 (MS), không cần tạo CLKB; nhưng tổng độ rộng cổng nối clock của TSPC lớn hơn nên công suất mạng clock cao hơn MS 26 % (trước layout).
- **LT-RTPG bật (LP = 1):** công suất tải ngõ vào CUT giảm **44,8 %**; golden model dự đoán giảm 50 % số bit lật.
- **Giới hạn của TSPC:** với flip-flop TV2 (có `as/ad`), sai khi sườn clock ≥ 300 ps (netlist gốc không `as/ad`: ≥ 600 ps), trong khi MS của TV1 vẫn đúng tới 1000 ps, nên cây clock phải giữ sườn ≤ 200 ps (2 INV_CLK đệm hiện cho sườn khoảng 85–95 ps ở bản TSPC, 35–40 ps ở bản MS, đo 10–90 %); ngoài ra cần đủ lề hold khi Q của flip-flop trước nối thẳng vào D (lỗi race của flip-flop tạm ở hậu layout corner FF đã sửa; dải dùng layout flip-flop TV2 không bị, xem [5. Layout](docs/5_layout.md#lỗi-race-tìm-thấy-ở-hậu-layout-của-bản-flip-flop-tạm-2111-và-cách-sửa)).

![Dạng sóng Q[7:0] của TSPC_LFSR_8bit trong ViVA, 42 ns đầu](docs/images/wave_tspc_0-42ns.png)

## Kiến trúc

```mermaid
flowchart LR
    CLK([CLK]) --> FF
    RST([RST]) --> FF
    subgraph LFSR["TSPC_LFSR_8bit / MS_LFSR_8bit"]
        FF["8 flip-flop<br/>Q0 → Q1 → … → Q7<br/>RST: FF0 SET, FF1–7 RST → seed 0x01"]
        XT["XORTAP8 (TV3)<br/>D0 = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7"]
        FF -- "Q0, Q5, Q6, Q7" --> XT
        XT -- D0 --> FF
    end
    FF -- "Q[7:0]" --> LT["LT_RTPG_8bit<br/>a_i = Q_i · Q_(i+1)<br/>T-FF: tq_i ⊕= a_i"]
    LP([LP]) --> LT
    LT -- "V[7:0] = LP ? tq : Q" --> CUT["CUT cộng 4 bit (TV6)"]
    CUT --> MISR["MISR / BILBO (TV5)"]
```

| Khối | Mô tả | Transistor |
|---|---|---:|
| `MS_LFSR_8bit` | bản chuẩn: 8 DFF_MS (MS_DFF_SetReset của TV1) + XORTAP8 + INV_CLK tạo CLKB | 234 |
| `TSPC_LFSR_8bit` | bản đề xuất: 8 flip-flop TSPC của TV2 + XORTAP8, một pha clock | 144 |
| `TSPC_LFSR_8bit_CMOS` | đối chứng mạng hồi tiếp: XORTAP8_CMOS (3 XOR CMOS 12T) | 156 |
| `TSPC_CFSR_8bit` | LFSR đầy đủ 256 trạng thái (thêm 0x00), dùng CFSR_FB_OPT3 của TV3 | 156 |
| `LT_RTPG_8bit` | bộ sinh mẫu ít chuyển mạch (k = 2) | 362 |

Schematic TSPC_LFSR_8bit trong Virtuoso (thêm ảnh khối, symbol, testbench ở [Thiết kế mạch, 2.6](docs/2_thiet_ke_mach.md#26-ảnh-schematic-trong-virtuoso)):

![Schematic TSPC_LFSR_8bit](docs/images/sch_TSPC_LFSR_8bit.png)

## Cấu trúc thư mục

```text
Huynh_Anh_Tuan/
├── README.md                 trang này
├── KET_QUA_TV4.md            tóm tắt kết quả 1 trang
├── HUONG_DAN_TV4.md          hướng dẫn dùng khối, quy tắc, chạy lại
├── report1,4.docx            Chương 1 + Chương 4
├── docs/                     tài liệu kỹ thuật
│   ├── 1_golden_model.md     kiểm chứng toán học
│   ├── 2_thiet_ke_mach.md    cell, khối, chân, cách thay flip-flop
│   ├── 3_mo_phong.md         testbench, cách chạy Spectre / ngspice / Virtuoso
│   ├── 4_ket_qua.md          toàn bộ bảng kết quả và dạng sóng
│   ├── 5_layout.md           layout dải LFSR, CFSR, LT-RTPG 8 bit, DRC/LVS/RCX, hậu layout
│   └── images/
├── golden_model/
│   ├── lfsr_golden_tv4.m     golden model MATLAB (R2019b trở lên)
│   └── out/                  bảng giá trị chuẩn (CSV/HEX), từ điển lỗi, báo cáo kiểm chứng
├── cells/                    cell của TV4: INV_CLK, AND2_T, MUX2_N, lớp chuyển đổi DFF_MS, flip-flop tạm DFF_MS_TMP, DFF_TSPC_TMP (không còn dùng)
├── blocks/                   LFSR_8bit.scs, LT_RTPG_8bit.scs
├── tb/                       testbench Spectre NN/SS/FF + giá trị mong đợi .exp (sinh từ golden model)
├── layout/
│   ├── gds/                  GDS cell lá của TV4 (INV_CLK, DFF_*_TMP) và bốn dải 8 bit
│   ├── cdl/                  netlist so sánh LVS
│   ├── assura/               báo cáo LVS
│   ├── rcx/                  netlist trích RC (HSPICE) + bản include Spectre cho testbench hậu layout
│   └── dien_tich.json        kích thước, diện tích, rãnh Metal4
├── scripts/
│   ├── gen_tb.py             sinh testbench từ golden_model/out
│   ├── run_tv4.sh            chạy Spectre và kiểm tra từng vector
│   ├── run_fmax.sh           quét chu kỳ clock tìm f_max
│   ├── run_slew.sh           quét độ dốc sườn clock
│   ├── do_suon.py            đo sườn clock 10–90 % tại chân CLK từ kết quả Spectre
│   ├── run_pvt.sh            quét PVT (corner × VDD × nhiệt độ)
│   ├── add_asad.py           thêm as/ad cho netlist TV2 (so sánh công bằng với TV1)
│   ├── gen_tb_cfsr_cmp.py, run_cfsr_cmp.sh  so sánh các khối hồi tiếp CFSR của TV3 trong thanh ghi TSPC
│   ├── check_tv4.awk         so dạng sóng với .exp, đo trễ và công suất
│   ├── count_tx.py           đếm transistor, cổng nối clock
│   ├── ve_so_sanh.py         vẽ biểu đồ so sánh MS và TSPC (trước và sau layout)
│   ├── cadence/              SKILL: tạo thư viện tv4, ve_dep/ vẽ schematic + symbol (ký hiệu cổng chuẩn) từ netlist, mô phỏng OCEAN
│   ├── hinh/                 ghép dạng sóng ViVA với dải giá trị bus (ảnh symbol/schematic/layout trong docs chụp trực tiếp từ Virtuoso)
│   ├── layout/               sinh layout (Python + gdstk), Assura DRC/LVS/RCX, đổi netlist RCX sang Spectre
│   └── ngspice/              kiểm tra logic nhanh không cần Cadence
├── results/                  kết quả Spectre dạng chữ (RESULT, f_max, sườn clock, PVT, số transistor)
├── For_TV5/                  gói gửi TV5: quy ước LFSR, chuỗi vector và chữ ký MISR chuẩn theo BILBO_8BIT
├── For_TV6/                  gói gửi TV6: thư viện Virtuoso, netlist, layout, golden, ảnh để ghép top BIST
└── depend/                  bản sao phần của thành viên khác mà mạch TV4 dùng (dependencies), chỉ đọc
    ├── tv1/                  bản sao flip-flop MS của TV1: netlist MS_DFF_SetReset (fa999e9, 069a482), GDS/CDL cell con layout (2d9711a)
    ├── tv2/                  bản sao flip-flop TSPC của TV2 (branch TV2): netlist TSPC_DFF_R/S (25fc686), bản thêm as/ad, layout GDS/CDL/RCX (ac228bf)
    └── tv3/                  bản sao cell TV3 (branch TV3, commit 435f6f0; CFSR_FB_OPT3 và cell mới lấy từ 9e64f25) mà khối LFSR dùng, kèm GDS và RCX khối CFSR
```

## Chạy nhanh

Gõ trong terminal, đứng ở thư mục `Huynh_Anh_Tuan/` (không gõ trong CIW của Virtuoso). Lệnh Spectre và Assura chạy trong terminal Linux của máy có Cadence; lệnh Python chạy được trên máy bất kỳ có Python 3.

```bash
# 1. Golden model (MATLAB): tạo golden_model/out/*.csv
cd golden_model && matlab -batch lfsr_golden_tv4        # hoặc mở MATLAB và chạy lfsr_golden_tv4

# 2. Sinh testbench từ golden model (Python 3, máy nào cũng được)
python3 scripts/gen_tb.py

# 3. Mô phỏng Spectre (máy có Cadence MMSIM, model gpdk090)
bash scripts/run_tv4.sh                                  # tất cả testbench NN/SS/FF (trước layout + hậu layout)
bash scripts/run_tv4.sh tb/tb_TSPC_LFSR_NN.scs           # chạy một testbench
bash scripts/run_pvt.sh tb_TSPC_LFSR_post "NN SS FF" "0.8 1.0 1.2" "0 27 125"   # PVT 27 điểm

# 4. Layout (Python 3 + gdstk) và Assura DRC/LVS/RCX (máy có Assura)
python3 scripts/layout/build_layout.py
python3 scripts/layout/build_layout_2.py                  # dải TSPC_CFSR_8bit và LT_RTPG_8bit
bash scripts/layout/assura.sh drc TSPC_LFSR_8bit
bash scripts/layout/assura.sh lvs TSPC_LFSR_8bit
```

Đường dẫn model gpdk090 mặc định là `/home/buet/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs` (biến `MODEL` trong `scripts/gen_tb.py`). Chi tiết: [docs/3_mo_phong.md](docs/3_mo_phong.md).

## Tài liệu

1. [Golden model và kiểm chứng toán học](docs/1_golden_model.md)
2. [Thiết kế mạch: cell, khối, chân](docs/2_thiet_ke_mach.md)
3. [Testbench và cách mô phỏng](docs/3_mo_phong.md)
4. [Kết quả đầy đủ](docs/4_ket_qua.md)
5. [Layout dải LFSR, CFSR, LT-RTPG 8 bit, DRC/LVS/RCX, hậu layout](docs/5_layout.md)

## Phụ thuộc vào thành viên khác

| Thành viên | Dùng gì | Trạng thái |
|---|---|---|
| TV1 | `MS_DFF_SetReset` (26T): netlist và các cell con layout (NOR, TG, INV_QB, FILL2) | **đã dùng**: netlist (commit `fa999e9`, thân pMOS NOR theo `069a482`) và layout (commit `2d9711a`, 06/12). Ghi chú: [depend/tv1/NGUON.md](depend/tv1/NGUON.md) |
| TV2 | `TSPC_DFF_R`, `TSPC_DFF_S` (15T, có keeper) | **đã dùng**: netlist (commit `25fc686`) và layout (GDS, CDL, RCX, commit `ac228bf`), 22/11 |
| TV3 | INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, XOR2_X1, XOR2_TG6, AOI21_X1, XNOR2_X1, XORTAP8, CFSR_FB_OPT3 (NOR3_LP30, AOI21_LP, XNOR2_TG6, XOR2_TG6B); khuôn cell và GDS XOR2_TG6, XOR2_X1 cho layout | đã dùng, branch TV3 commit `435f6f0`; từ 04/12 TSPC_CFSR_8bit dùng CFSR_FB_OPT3 (commit `9e64f25`); đã thử 4 khối CFSR trong thanh ghi TSPC |
| TV5, TV6 | nhận V[7:0] từ LT_RTPG_8bit cho CUT và MISR | gói bàn giao riêng cho từng người: [`For_TV5/`](For_TV5/README_TV5.md) (quy ước LFSR, chữ ký MISR chuẩn theo `BILBO_8BIT`), [`For_TV6/`](For_TV6/README_TV6.md) (thư viện Virtuoso, netlist, layout, golden, ảnh để ghép top BIST) |

Quy ước chung của nhóm: chân nguồn `VDD`, `GND`; tín hiệu reset hiện đặt tên `RST`, tích cực mức cao.

## Tài liệu tham khảo

- N. H. E. Weste, D. M. Harris, *CMOS VLSI Design: A Circuits and Systems Perspective*, 4th ed., 2011: Bảng 11.8 (đa thức LFSR), chương 10 (flip-flop TSPC).
- J. Yuan, C. Svensson, "High-speed CMOS circuit technique," *IEEE JSSC*, vol. 24, no. 1, 1989.
- S. Wang, S. K. Gupta, "LT-RTPG: A new test-per-scan BIST TPG for low switching activity," *IEEE Trans. CAD*, vol. 25, no. 8, pp. 1565–1574, 2006.
- G. Giustolisi, R. Mita, G. Palumbo, G. Scotti, "A Novel Clock Gating Approach for the Design of Low-Power Linear Feedback Shift Registers," *IEEE Access*, vol. 10, pp. 99702–99708, 2022, doi:10.1109/ACCESS.2022.3207151.
- Vinodhini, "Low-Power Linear Feedback Shift Register Using TSPC Flip-Flop and Clock Gating," *ICAECT 2025*, IEEE, doi:10.1109/ICAECT63952.2025.10958909.
