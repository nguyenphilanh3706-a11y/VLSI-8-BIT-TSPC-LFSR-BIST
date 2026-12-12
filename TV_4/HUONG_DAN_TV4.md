# Hướng dẫn dùng phần việc của TV4

Dành cho các thành viên ghép khối của TV4 vào phần của mình (TV5, TV6) hoặc chạy lại kết quả. Tóm tắt kết quả: [KET_QUA_TV4.md](KET_QUA_TV4.md).

Công nghệ gpdk090, VDD 1,2 V, L = 0,1 µm. Chân nguồn thống nhất của nhóm: `VDD`, `GND`.

## 1. Lấy khối của TV4

| Cách | Làm gì |
|---|---|
| Virtuoso (schematic/symbol) | Thêm `SOFTINCLUDE <duong_dan>/Huynh_Anh_Tuan/cadence/cds.lib` vào `cds.lib` của bạn, rồi *Create → Instance* từ thư viện `tv4` ([cadence/README.md](cadence/README.md)) |
| Netlist Spectre | `include` theo thứ tự trong mục 4 dưới đây |
| Layout | GDS ở `layout/gds/`, hoặc thư viện `tv4_lay` trong `cadence/` |

## 2. Các khối và chân

| Khối | Chân (theo thứ tự subckt) | Chức năng |
|---|---|---|
| `TSPC_LFSR_8bit` | `CLK RST Q0 Q1 Q2 Q3 Q4 Q5 Q6 Q7 VDD GND` | LFSR 8 bit, P(x) = 1 + x + x⁶ + x⁷ + x⁸, flip-flop TSPC của TV2, **khối đề xuất** |
| `MS_LFSR_8bit` | như trên | cùng hàm, flip-flop master-slave `MS_DFF_SetReset` của TV1, khối chuẩn so sánh |
| `TSPC_LFSR_8bit_CMOS` | như trên | như TSPC_LFSR_8bit nhưng XOR hồi tiếp CMOS 36T (đối chứng) |
| `TSPC_CFSR_8bit` | như trên | 256 trạng thái (có 0x00), khối hồi tiếp V34 (CFSR_FB_O16) của TV3, flip-flop TSPC_DFF_R_OPT của TV2 |
| `LT_RTPG_8bit` | `Q0..Q7 CLK RST LP V0..V7 VDD GND` | bộ sinh mẫu ít chuyển mạch: nhận Q0..Q7 từ LFSR, ra V0..V7 tới CUT |

**Hành vi:**
- Thanh ghi dịch Q0 → Q7, D0 = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7, kích cạnh lên của CLK.
- `RST = 1` (tích cực mức cao): LFSR nạp seed **0x01** (Q0 = 1, Q1..Q7 = 0); CFSR về **0x00** rồi tự thoát; T-flip-flop trong LT_RTPG về 0.
- `LT_RTPG_8bit`: `LP = 0` thì V = Q (LFSR thường, 255 vector khác nhau); `LP = 1` thì chế độ ít chuyển mạch k = 2 (số bit lật giảm 50 %, 101 vector khác nhau).
- Chuỗi giá trị đúng ở từng chu kỳ: `golden_model/out/golden_lfsr_255.csv` (LFSR), `golden_cfsr_256.csv` (CFSR), `golden_lt_rtpg_k2.csv` (V khi LP = 1). Chu kỳ 0 là giá trị ngay sau khi nhả RST.

**Ghép LFSR với LT-RTPG và CUT (gợi ý cho TV5, TV6):** nối `Q0..Q7` của `TSPC_LFSR_8bit` vào `Q0..Q7` của `LT_RTPG_8bit`, dùng chung `CLK` và `RST`; `V0..V7` đưa vào CUT. Golden model đã tính chữ ký MISR tham khảo với CUT là bộ cộng 4 bit, A = V[3:0], B = V[7:4], MISR 8 bit cùng đa thức, reset 0x00, 255 chu kỳ: **0xDE** (LP = 0), **0x79** (LP = 1). Danh sách lỗi stuck-at và chữ ký tương ứng: `golden_model/out/fault_dictionary.csv`. Cấu trúc MISR cuối cùng do TV5 chốt; nếu khác thì báo TV4 để chạy lại golden model.

## 3. Quy tắc khi dùng (bắt buộc)

| Quy tắc | Lý do |
|---|---|
| Chỉ nhả `RST` (1 → 0) khi `CLK = 0` | quy tắc của cell TSPC của TV2; testbench của TV4 nhả ở 0,5T, cạnh clock đầu tiên ở T |
| Sườn clock ≤ 200 ps (testbench của TV4 cho clock qua 2 tầng INV_CLK đệm) | TSPC sai từ sườn 300 ps, do race qua các tầng cùng mở ([docs/4_ket_qua.md, 4.6](docs/4_ket_qua.md#46-độ-dốc-sườn-clock-nn-t--2-ns-clock-nối-thẳng-nguồn)) |
| Không nối tải vào chân `QB` của flip-flop TSPC (TSPC_DFF_S_OPT/R_OPT) | `QB` là nút động bên trong cell TV2 |
| Tải đã kiểm: mỗi Q 1 INV_X1, mỗi V 4 INV_X1 | tải nặng hơn thì chạy lại để kiểm trễ |
| Tần số: 500 MHz là điểm đo chính của mọi khối; sau layout dải TSPC_LFSR_8bit đúng tới 2,63 GHz (NN) và 1,82 GHz (SS) | dải TSPC_CFSR_8bit sau layout đúng tới 1,96 GHz (NN) và 1,37 GHz (SS); LFSR + LT_RTPG_8bit sau layout đúng tới 2,27 GHz (NN) và 1,61 GHz (SS, cả LP = 0 và LP = 1), nên cả dải 1,2–1,5 GHz dùng được ở mọi corner; xem [docs/5_layout.md](docs/5_layout.md) |

## 4. Mô phỏng bằng ADE L

Testbench schematic có sẵn trong thư viện `tv4` (`tb_TSPC_LFSR_8bit`, `tb_LT_RTPG_8bit`, `tb_TSPC_CFSR_8bit`…): kích thích, tải, ba nguồn đo công suất riêng (`VVDD`, `VVDDCK`, `VVDDL`). Sau layout: mở view config `post` của cùng testbench, khối lấy `av_extracted`. Cột Outputs so với golden model nằm trong `ade/tv4_ade.il` (nạp trong CIW trước khi mở ADE). Cách dựng và cách đo: [docs/3_mo_phong.md](docs/3_mo_phong.md).

Ghép ở mức netlist Spectre (không qua schematic), thứ tự `include`:

```text
include "/home/buet/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs" section=NN
include "depend/tv3/cells/cells.scs"           // cell TV3: INV_X1, XOR2_X1, XOR2_TG6, NOR3, AOI21, XNOR2...
include "depend/tv3/blocks/XORTAP8.scs"        // mạng XOR hồi tiếp của TV3
include "depend/tv3/blocks/CFSR_FB_OPT3.scs"   // khối hồi tiếp CFSR_FB_OPT3 của TV3 (bản so sánh TSPC_CFSR_8bit_OPT3)
include "depend/tv3/blocks/CFSR_FB_O16.scs"    // khối hồi tiếp V34 của TV3 (TSPC_CFSR_8bit)
include "depend/tv2/cells/cells.scs"           // TSPC_DFF_S_OPT, TSPC_DFF_R_OPT (đang dùng), TSPC_DFF_R, TSPC_DFF_S của TV2
include "cells/cells.scs"                      // cell của TV4: AND2_T, MUX2_N, INV_CLK, lớp DFF_MS (tự include MS_DFF_SetReset của TV1)
include "blocks/LFSR_8bit.scs"                 // MS/TSPC_LFSR_8bit, _CMOS, TSPC_CFSR_8bit
include "blocks/LT_RTPG_8bit.scs"              // LT_RTPG_8bit
```

Netlist trích RC sau layout của các dải (HSPICE): `layout/rcx/<dải>_rcx.sp`, cùng chân với khối trong `blocks/`.

## 5. Chạy lại kết quả

| Bước | Lệnh | Máy |
|---|---|---|
| Golden model | `cd golden_model && matlab -batch lfsr_golden_tv4` | máy có MATLAB |
| Bảng mong đợi cho ADE L | `python3 ade/gen_exp.py` | bất kỳ (Python 3) |
| ADE L một testbench | CIW: `load("<repo>/Huynh_Anh_Tuan/ade/tv4_ade.il")`, mở ADE L của `tv4/tb_*` | máy ảo Cadence |
| Cả bảng (500 MHz, f_max, PVT, sườn clock) | `ocean -nograph < ade/batch/<file>.il`, rồi `python3 ade/tong_hop.py` | máy ảo Cadence |
| Layout (GDS, CDL, hình) | `python3 scripts/layout/build_layout.py`, `build_layout_2.py` | bất kỳ (Python 3 + gdstk, matplotlib) |
| DRC / LVS | `bash scripts/layout/assura.sh drc\|lvs TSPC_LFSR_8bit` | máy ảo Cadence (Assura 4.1) |
| RCX ra `av_extracted`, config sau layout | `bash ade/sau_layout/rcx_dfii.sh`, rồi CIW: `load("ade/sau_layout/tv4_cfg.il")` | máy ảo Cadence |

Chi tiết từng bước: [docs/3_mo_phong.md](docs/3_mo_phong.md), [docs/5_layout.md](docs/5_layout.md) mục 5.7.

## 6. Nguồn gốc file của thành viên khác

Bản sao chỉ đọc trong `depend/`, ghi commit nguồn ở `depend/tv2/NGUON.md` và `depend/tv3/NGUON.md`. Khi TV2/TV3 cập nhật branch, TV4 chép lại rồi chạy lại mô phỏng; không sửa các file này.
