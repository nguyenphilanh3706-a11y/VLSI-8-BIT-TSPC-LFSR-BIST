# TV4 – Lõi PRNG/LFSR 8 bit và kiểm chứng toán học

Phần việc của **Thành viên 4 – Huỳnh Anh Tuấn** trong đồ án *8-bit TSPC LFSR BIST* (Cadence Virtuoso IC6.1.5, gpdk090, VDD 1,2 V).

Bộ sinh mẫu giả ngẫu nhiên 8 bit (PRPG) với đa thức nguyên thủy **P(x) = 1 + x + x⁶ + x⁷ + x⁸**, làm theo hai kiểu flip-flop để so sánh: master-slave cổng truyền (bản chuẩn) và TSPC một pha clock (bản đề xuất). Kèm theo bộ sinh mẫu ít chuyển mạch LT-RTPG và một golden model MATLAB để kiểm chứng từng chu kỳ.

| Hạng mục | Trạng thái |
|---|---|
| Golden model MATLAB (255 trạng thái, đa thức nguyên thủy, Golomb, CFSR, LT-RTPG) | Xong |
| MS_LFSR_8bit, TSPC_LFSR_8bit, TSPC_CFSR_8bit, LT_RTPG_8bit (netlist + schematic/symbol) | Xong; bản TSPC dùng flip-flop của TV2, bản MS dùng flip-flop của TV1 |
| Mô phỏng ADE L trước layout, 300 chu kỳ, 3 corner NN/SS/FF | 21/21 lần chạy PASS 301/301 |
| f_max, độ dốc sườn clock, so sánh MS và TSPC | Xong (cell thật của TV1 và TV2) |
| PVT: 3 corner × VDD 0,8/1,0/1,2 V × 0/27/125 °C | **Xong**: 81/81 điểm PASS 301/301 (MS, TSPC trước layout, TSPC sau layout) |
| So sánh 4 khối hồi tiếp CFSR của TV3 trong thanh ghi TSPC | Xong: 24/24 lần chạy PASS 301/301 |
| Layout dải TSPC_LFSR_8bit, MS_LFSR_8bit, TSPC_CFSR_8bit, LT_RTPG_8bit (khuôn cell TV3) | Xong: DRC 0 lỗi, LVS khớp, trích RC ra `av_extracted` |
| Mô phỏng hậu layout (ADE L, config `av_extracted`) NN/SS/FF | 15/15 lần chạy PASS 301/301 |

> **Trạng thái phần TV4: Hoàn thành.** Mọi số liệu đo bằng **ADE L trong Virtuoso** (testbench schematic, cột Outputs so với golden model), cùng cách với các thành viên khác; cách đo ở [3. Mô phỏng](docs/3_mo_phong.md). Bản MS chỉ dùng để so sánh.

> **Đọc nhanh:** [KET_QUA_TV4.md](KET_QUA_TV4.md) (tóm tắt kết quả, đối chiếu mục tiêu) · [HUONG_DAN_TV4.md](HUONG_DAN_TV4.md) (chân khối, quy tắc dùng, cách chạy lại) · [Delay_Q/](Delay_Q/README.md) (đo trễ theo chuẩn nhóm) · [cadence/](cadence/README.md) (thư viện Virtuoso `tv4`, `tv4_lay`) · [`report1,4.docx`](docs/report1%2C4.docx) (Chương 1 + Chương 4) · [Gói cho TV5](For_TV5/README_TV5.md) · [Gói cho TV6](For_TV6/README_TV6.md).

> **Flip-flop đang dùng:** bản TSPC dùng **cell thật của TV2**, từ 12/12/2026 là bản tối ưu `TSPC_DFF_S_OPT` (FF0) và `TSPC_DFF_R_OPT` (15T, có keeper, commit `eb113b4`) cả ở netlist lẫn layout; trước đó là TSPC_DFF_R/S (`25fc686`, layout `ac228bf`). Bản MS dùng **cell thật của TV1** (`MS_DFF_SetReset` 26T) ở netlist (commit `fa999e9`, thân pMOS NOR nối VDD theo commit `069a482`) và layout (cell con NOR/TG/INV_QB, commit `2d9711a`). Cách thay: [Thiết kế mạch, 2.5](docs/2_thiet_ke_mach.md#25-thay-flip-flop-tạm).

## Kết quả chính

| Trước layout, NN, 27 °C, 500 MHz | Transistor | Trễ CLK→Q | P_DUT (logic) | P mạng clock | P_DUT + P_clock | f_max NN / SS |
|---|---:|---:|---:|---:|---:|---:|
| MS_LFSR_8bit (cell TV1) | 234 | 126,4 ps | 58,6 µW | 16,3 µW | 74,8 µW | 4,17 / 2,94 GHz |
| **TSPC_LFSR_8bit (cell TV2, S_OPT/R_OPT)** | **144** | **118,1 ps** | **42,5 µW** | **22,6 µW** | **65,1 µW** | **5,26 / 3,85 GHz** |
| TSPC so với MS | **−38,5 %** | **−6,6 %** | **−27,4 %** | +38,8 % | **−13,0 %** | **×1,26 / ×1,31** |

P mạng clock = 2 inverter đệm clock, cộng inverter tạo CLKB nằm trong khối MS (`tb_MS_LFSR_ck`). Mỗi flip-flop: 15T so với 26T (**−42,3 %**). Kết luận: TSPC ít transistor hơn, tổng công suất thấp hơn, trễ thấp hơn và f_max cao hơn MS; mạng clock của TSPC tốn hơn vì MOS nối clock của cell TV2 rộng 290–480 nm (cổng truyền của TV1 chỉ 120 nm). So với flip-flop gốc TSPC_DFF_S/R, bản tối ưu giảm trễ 11,1 % nhưng tăng P_DUT + P_clock 8,3 %; f_max trước layout không đổi.

![ADE L tb_TSPC_LFSR_8bit NN](docs/images/ade/ade_TSPC_LFSR.png)

**PVT** (500 MHz, 3 corner × VDD 0,8/1,0/1,2 V × 0/27/125 °C, cùng lưới với TV2): **81/81 điểm PASS 301/301** cho MS (TV1), TSPC trước layout và TSPC sau layout. Trễ xấu nhất ở SS, 0,8 V, 125 °C: MS 420,1 ps, TSPC 396,6 ps, TSPC sau layout 711,1 ps (vẫn dưới chu kỳ 2 ns). [`ade/so_lieu/e_pvt.csv`](ade/so_lieu/e_pvt.csv)

**Sau layout** (`av_extracted`, NN, 500 MHz; TSPC dùng layout flip-flop S_OPT/R_OPT của TV2, MS dùng cell con layout flip-flop TV1; chi tiết ở [5. Layout](docs/5_layout.md)):

| | Diện tích dải | Trễ CLK→Q | P_DUT + P_clock | f_max NN / SS |
|---|---:|---:|---:|---:|
| MS_LFSR_8bit (cell TV1) | 485,87 µm² | 448,3 ps | 208,3 µW | 1,32 / 0,93 GHz |
| **TSPC_LFSR_8bit (cell TV2, S_OPT/R_OPT)** | **226,54 µm²** | **214,8 ps** | **106,4 µW** | **2,63 / 1,82 GHz** |
| TSPC so với MS | **−53,4 %** | **−52,1 %** | **−48,9 %** | **×2,0 / ×2,0** |

Tính riêng cell một flip-flop: 24,59 µm² (TSPC_DFF_R_OPT) so với 44,71 µm² (4 NOR + 4 TG + INV_QB của TV1), **−45,0 %**; dải MS còn thêm 64 cell đệm FILL2 (95,4 µm²) để kéo chân cổng truyền ra ngoài. Sau layout MS chậm đi nhiều hơn TSPC (trễ ×3,5 so với ×1,8) vì dải dài 176 µm: dây Q0 vào khối XOR dài 151 µm, CLK/CLKB 161 µm, trong khi cổng truyền chỉ 120 nm.

![f_max sau layout](docs/images/ade/bd_fmax_sau_layout.png)

![Layout TSPC_LFSR_8bit](docs/images/layout_TSPC_LFSR_8bit.png)

- **Đúng chức năng:** cả 4 mạch LFSR/CFSR và LT-RTPG khớp golden model ở **301/301 trạng thái** (300 cạnh clock, qua trọn chu kỳ 255 và quay về seed 0x01) ở cả 3 corner, trước và sau layout.
- **TSPC_CFSR_8bit dùng khối hồi tiếp V34 (`CFSR_FB_O16`) của TV3 và `TSPC_DFF_R_OPT` của TV2**, cùng lựa chọn với TV3, TV5: đúng 256 trạng thái ở cả 3 corner, 155 transistor. So sánh các khối hồi tiếp của TV3 trong thanh ghi TSPC: [4.4](docs/4_ket_qua.md#44-so-sánh-khối-hồi-tiếp-cfsr-của-tv3-trong-thanh-ghi-tspc).
- **Layout CFSR và LT-RTPG:** dải `TSPC_CFSR_8bit` 88,02 × 2,76 µm (242,9 µm²) và `LT_RTPG_8bit` 171,72 × 2,76 µm (474,0 µm²), DRC 0 lỗi, LVS khớp. Hậu layout PASS 301/301 ở NN/SS/FF; CFSR trễ NN 247,6 ps, f_max NN 1,96 GHz, SS **1,37 GHz** (ở SS chưa tới 1,5 GHz). Khối sinh mẫu LFSR + LT-RTPG sau layout đạt f_max 2,27 GHz (NN) và **1,61 GHz (SS, cả LP = 0 và LP = 1)**, tức chạy đúng ở cả dải 1,2–1,5 GHz ở mọi corner. Mỗi dải TSPC có nhánh đệm clock riêng. Chi tiết: [5.6](docs/5_layout.md#56-dải-tspc_cfsr_8bit-và-lt_rtpg_8bit-04122026).
- **Tải clock:** 32 cổng MOS nối clock (TSPC) so với 66 (MS), không cần tạo CLKB; nhưng tổng độ rộng cổng nối clock của TSPC lớn hơn nên công suất mạng clock cao hơn MS 38,8 % (trước layout).
- **LT-RTPG bật (LP = 1):** công suất tải ngõ vào CUT giảm **41,6 %** trước layout và **44,1 %** sau layout (NN); golden model dự đoán giảm 50 % số bit lật.
- **Giới hạn của TSPC:** sai khi sườn clock ≥ 300 ps, trong khi MS của TV1 vẫn đúng tới 1000 ps, nên cây clock phải giữ sườn ≤ 200 ps ([4.6](docs/4_ket_qua.md#46-độ-dốc-sườn-clock-nn-t--2-ns-clock-nối-thẳng-nguồn)).

![Dạng sóng Q[7:0] của TSPC_LFSR_8bit trong ViVA, 42 ns đầu](docs/images/ade/viva_TSPC_LFSR.png)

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
| `TSPC_CFSR_8bit` | LFSR đầy đủ 256 trạng thái (thêm 0x00), dùng khối hồi tiếp V34 (CFSR_FB_O16) của TV3 và TSPC_DFF_R_OPT của TV2 | 155 |
| `LT_RTPG_8bit` | bộ sinh mẫu ít chuyển mạch (k = 2) | 362 |

Schematic TSPC_LFSR_8bit trong Virtuoso (thêm ảnh khối, symbol, testbench ở [Thiết kế mạch, 2.6](docs/2_thiet_ke_mach.md#26-ảnh-schematic-trong-virtuoso)):

![Schematic TSPC_LFSR_8bit](docs/images/sch_TSPC_LFSR_8bit.png)

## Cấu trúc thư mục

```text
Huynh_Anh_Tuan/
├── README.md                 trang này
├── KET_QUA_TV4.md            tóm tắt kết quả, đối chiếu mục tiêu
├── HUONG_DAN_TV4.md          hướng dẫn dùng khối, quy tắc, chạy lại
├── docs/                     tài liệu kỹ thuật
│   ├── 1_golden_model.md … 5_layout.md
│   ├── so_transistor.md      số transistor từng cell, khối (scripts/count_tx.py)
│   ├── report1,4.docx        Chương 1 + Chương 4 của báo cáo
│   └── images/               ảnh; images/ade/: ảnh ADE L, ViVA, đồ thị quét, schematic testbench
├── golden_model/             golden model MATLAB và bảng giá trị chuẩn (out/)
├── ade/                      đo bằng ADE L: hàm Outputs, OCEAN, số liệu (so_lieu/), sau layout, chụp ảnh (README riêng)
├── cadence/                  thư viện Virtuoso tv4 (cell, khối, testbench, config, av_extracted) và tv4_lay
├── cells/, blocks/           netlist Spectre: cell của TV4 và các khối 8 bit
├── layout/                   GDS, CDL, báo cáo LVS, netlist RCX của bốn dải, dien_tich.json
├── scripts/                  count_tx.py; cadence/ (vẽ schematic, symbol, testbench từ netlist); layout/ (sinh layout, Assura)
├── Delay_Q/                  đo trễ theo chuẩn nhóm
├── For_TV5/, For_TV6/        gói bàn giao cho TV5 (MISR) và TV6 (top BIST)
└── depend/                   bản sao phần của TV1, TV2, TV3 mà mạch TV4 dùng, chỉ đọc (nguồn ghi trong NGUON.md)
```

## Chạy nhanh

```bash
# 1. Golden model (MATLAB): tạo golden_model/out/*.csv, rồi bảng mong đợi cho ADE L (Python 3)
cd golden_model && matlab -batch lfsr_golden_tv4 && cd ..
python3 ade/gen_exp.py

# 2. Mở thư viện tv4 (thêm vào cds.lib): SOFTINCLUDE <duong_dan>/Huynh_Anh_Tuan/cadence/cds.lib
```

```lisp
; 3. Trong CIW: nạp hàm cho cột Outputs, rồi mở ADE L của tv4/tb_TSPC_LFSR_8bit (schematic, hoặc config "post" cho sau layout)
load("<duong_dan>/Huynh_Anh_Tuan/ade/tv4_ade.il")
```

```bash
# 4. Chạy cả bảng bằng OCEAN (máy có Cadence, đứng ở thư mục có cds.lib khai thư viện tv4)
ocean -nograph < <duong_dan>/Huynh_Anh_Tuan/ade/batch/a_500MHz_truoc_layout.il
python3 <duong_dan>/Huynh_Anh_Tuan/ade/tong_hop.py

# 5. Layout (Python 3 + gdstk) và Assura DRC/LVS (máy có Assura)
python3 scripts/layout/build_layout.py
python3 scripts/layout/build_layout_2.py                  # dải TSPC_CFSR_8bit, LT_RTPG_8bit, MS_LFSR_8bit
bash scripts/layout/assura.sh drc TSPC_LFSR_8bit
```

Đường dẫn trong `ade/*.il` (thư mục làm việc, model gpdk090 `/home/buet/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs`) là của máy ảo TV4. Chi tiết: [docs/3_mo_phong.md](docs/3_mo_phong.md).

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
| TV2 | `TSPC_DFF_S_OPT`, `TSPC_DFF_R_OPT` (15T, có keeper, bản tối ưu tpd) cho LFSR, CFSR, LT-RTPG từ 12/12/2026; `TSPC_DFF_R` cho thanh ghi so sánh khối hồi tiếp | **đã dùng**: netlist, GDS, CDL commit `eb113b4` (bản gốc `TSPC_DFF_R/S`: `25fc686`, layout `ac228bf`) |
| TV3 | INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, XOR2_X1, XOR2_TG6, AOI21_X1, XNOR2_X1, XORTAP8, CFSR_FB_O16 (V34: DPL_XOR_O16, INV_O16, XOR2_5T_O16, NAND3_O16, OAI21_O16, XOR2_C2TG_NOINV_O16); khuôn cell và GDS cho layout | đã dùng, branch TV3 commit `435f6f0`; từ 12/12 TSPC_CFSR_8bit dùng V34 (thư viện `TV3_L4`, commit `6ce0f07`); đã so 5 khối CFSR trong thanh ghi TSPC |
| TV5, TV6 | nhận V[7:0] từ LT_RTPG_8bit cho CUT và MISR | gói bàn giao riêng cho từng người: [`For_TV5/`](For_TV5/README_TV5.md) (quy ước LFSR, chữ ký MISR chuẩn theo `BILBO_8BIT`), [`For_TV6/`](For_TV6/README_TV6.md) (thư viện Virtuoso, netlist, layout, golden, ảnh để ghép top BIST) |

Quy ước chung của nhóm: chân nguồn `VDD`, `GND`; tín hiệu reset hiện đặt tên `RST`, tích cực mức cao.

## Tài liệu tham khảo

- N. H. E. Weste, D. M. Harris, *CMOS VLSI Design: A Circuits and Systems Perspective*, 4th ed., 2011: Bảng 11.8 (đa thức LFSR), chương 10 (flip-flop TSPC).
- J. Yuan, C. Svensson, "High-speed CMOS circuit technique," *IEEE JSSC*, vol. 24, no. 1, 1989.
- S. Wang, S. K. Gupta, "LT-RTPG: A new test-per-scan BIST TPG for low switching activity," *IEEE Trans. CAD*, vol. 25, no. 8, pp. 1565–1574, 2006.
- G. Giustolisi, R. Mita, G. Palumbo, G. Scotti, "A Novel Clock Gating Approach for the Design of Low-Power Linear Feedback Shift Registers," *IEEE Access*, vol. 10, pp. 99702–99708, 2022, doi:10.1109/ACCESS.2022.3207151.
- Vinodhini, "Low-Power Linear Feedback Shift Register Using TSPC Flip-Flop and Clock Gating," *ICAECT 2025*, IEEE, doi:10.1109/ICAECT63952.2025.10958909.
