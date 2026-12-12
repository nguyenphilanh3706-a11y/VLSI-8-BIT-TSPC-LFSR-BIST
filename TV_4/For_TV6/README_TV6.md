# Gói bàn giao của TV4 cho TV6 (CUT, top BIST)

Người gửi: TV4 – Huỳnh Anh Tuấn. Ngày 28/11/2026, cập nhật 12/12/2026 (số liệu đo lại bằng ADE L, cùng cách với cả nhóm). Công nghệ gpdk090, VDD 1,2 V, Cadence Virtuoso IC6.1.5.
Nguồn gốc: branch `module/LFSR-8BIT-PRPG(4)`, commit `365c199`. Gói này gồm đủ những gì cần để ghép khối bộ sinh mẫu (TPG) của TV4 vào hệ BIST.

Phần riêng cho TV5 (quy ước LFSR, chữ ký MISR theo `BILBO_8BIT`) nằm ở gói [`../For_TV5/`](../For_TV5/README_TV5.md); bảng chữ ký ở mục 5 dưới đây giống bên đó.

## 1. Trong gói có gì

| Thư mục | Nội dung | Dùng khi |
|---|---|---|
| `cadence/` | Thư viện Virtuoso `tv4` (schematic + symbol các cell, khối, testbench; view config `post` và `av_extracted` của các dải) và `tv4_lay` (layout dải `TSPC_LFSR_8bit`, `TSPC_CFSR_8bit`, `LT_RTPG_8bit`). Cách mở: [`cadence/README.md`](cadence/README.md) | Ghép bằng schematic: *Create → Instance → Library `tv4`*, view `symbol`; mô phỏng mẫu: mở ADE L của `tv4/tb_*` |
| `netlist/` | Netlist Spectre: `blocks/` (khối của TV4), `cells/`, `depend/` (cell TV1/TV2/TV3), `layout/rcx/` (netlist sau layout) | Ghép ở mức netlist |
| `layout/` | `TSPC_LFSR_8bit.gds`, `TSPC_CFSR_8bit.gds`, `LT_RTPG_8bit.gds` (đã gồm các cell con), `.cdl` để chạy LVS, `_rcx.sp` (netlist RC trích ra), `dien_tich.json` | Ghép layout top BIST |
| `golden/` | Chuỗi giá trị chuẩn từ golden model, vector V[7:0] tới CUT và **chữ ký MISR chuẩn tính theo cấu trúc BILBO_8BIT của TV5** | So kết quả mô phỏng top BIST |
| `hinh/` | Ảnh chụp trực tiếp trong Virtuoso: symbol, schematic, layout (cell lá và dải), kết quả Assura; ảnh ADE L và dạng sóng ViVA (`ade_*.png`, `viva_*.png`) | Đưa vào báo cáo hoặc slide |

## 2. Khối để ghép

| Khối (thư viện `tv4`) | Chân, theo thứ tự subckt | Chức năng |
|---|---|---|
| **`TSPC_LFSR_8bit`** | `CLK RST Q0 Q1 Q2 Q3 Q4 Q5 Q6 Q7 VDD GND` | LFSR 8 bit, P(x) = 1 + x + x⁶ + x⁷ + x⁸, dịch Q0 → Q7, D0 = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7. Flip-flop TSPC tối ưu của TV2 (FF0 `TSPC_DFF_S_OPT`, FF1–FF7 `TSPC_DFF_R_OPT`, từ 12/12/2026), XOR của TV3. 144 transistor |
| **`LT_RTPG_8bit`** | `Q0..Q7 CLK RST LP V0..V7 VDD GND` | Nhận Q0..Q7 từ LFSR, xuất V0..V7 tới CUT. `LP = 0`: V = Q (255 vector khác nhau). `LP = 1`: chế độ ít chuyển mạch k = 2 (số bit lật giảm 50 %, 101 vector khác nhau). 362 transistor |

Cách nối đề xuất cho top BIST:

```
CLK, RST ──┬─────────────────────────────┬───────────────────────┐
           ▼                             ▼                       ▼
   TSPC_LFSR_8bit ──Q[7:0]──► LT_RTPG_8bit ──V[7:0]──► CUT (TV6) ──Z[4:0]──► BILBO_8BIT (TV5) D[4:0]
                                  ▲ LP                 A = V[3:0], B = V[7:4]     D[7:5] = 0, C1C0: 10 → 01
```

## 3. Quy tắc bắt buộc

| Quy tắc | Lý do |
|---|---|
| `RST = 1` thì LFSR nạp seed **0x01**, T-flip-flop của LT_RTPG về 0. **Chỉ nhả RST (1 → 0) khi CLK = 0** | Quy tắc của cell TSPC (TV2). Testbench của TV4 nhả RST ở giữa chu kỳ đầu (0,5T) |
| **Sườn clock ≤ 200 ps** | TSPC sai từ sườn 300 ps. Testbench của TV4 cho clock qua 2 inverter `INV_CLK`. Cây clock của top BIST cần giữ sườn cỡ này hoặc nhanh hơn |
| **Mỗi dải TSPC một nhánh đệm clock riêng** | Sau layout, một cặp `INV_CLK` kéo cả `TSPC_LFSR_8bit` lẫn `LT_RTPG_8bit` (16 flip-flop) làm sườn chậm, corner FF sai. Thêm một `INV_CLK` riêng cho `LT_RTPG_8bit` thì PASS cả 3 corner (xem testbench `tv4/tb_LT_RTPG_clk2`, instance `XCK3`) |
| Không nối tải vào chân `QB` của `TSPC_DFF_S_OPT/R_OPT` | `QB` là nút động bên trong cell |
| Tải đã kiểm tra: mỗi Q một INV_X1, mỗi V bốn INV_X1 | Tải CUT nặng hơn thì chạy lại để kiểm trễ |
| Một nguồn clock chung cho LFSR, LT_RTPG và BILBO; `LP` chỉ đổi khi RST = 1 hoặc giữa hai lần chạy | Tránh làm lệch chuỗi vector so với golden model |

## 4. Số liệu đã kiểm (ADE L, 500 MHz, 300 chu kỳ, so với golden model)

| Khối | Kết quả | Trễ CLK→ra lớn nhất NN / SS / FF | Công suất NN |
|---|---|---|---|
| `TSPC_LFSR_8bit` trước layout | 301/301 ở NN, SS, FF | 118,1 / 164,8 / 93,3 ps | P_DUT 42,5 µW, P_clock 22,6 µW |
| `TSPC_LFSR_8bit` sau layout | 301/301 ở NN, SS, FF; PVT 27/27 điểm | 214,8 / 304,7 / 167,1 ps | 66,8 + 39,6 µW |
| `TSPC_LFSR_8bit` + `LT_RTPG_8bit`, LP = 0 | 301/301 ở NN, SS, FF | 215,7 / 303,3 / 169,5 ps | P_tải CUT 7,00 µW |
| `TSPC_LFSR_8bit` + `LT_RTPG_8bit`, LP = 1 | 301/301 ở NN, SS, FF | 200,1 / 280,6 / 157,8 ps | P_tải CUT 4,09 µW (**−41,6 %**) |
| `TSPC_CFSR_8bit` sau layout | 301/301 ở NN, SS, FF | 247,6 / 350,0 / 193,7 ps | 76,8 + 40,1 µW |
| `TSPC_LFSR_8bit` + `LT_RTPG_8bit` sau layout, LP = 0 | 301/301 ở NN, SS, FF | 324,1 / 462,8 / 250,6 ps | P_tải CUT 8,20 µW |
| `TSPC_LFSR_8bit` + `LT_RTPG_8bit` sau layout, LP = 1 | 301/301 ở NN, SS, FF | 269,8 / 384,2 / 209,2 ps | P_tải CUT 4,58 µW (**−44,1 %**) |

- Dải `TSPC_LFSR_8bit` sau layout đúng tới 2,63 GHz (NN) và 1,82 GHz (SS).
- Layout (12/12/2026, flip-flop S_OPT/R_OPT của TV2): 82,08 × 2,76 µm = 226,54 µm², một hàng, ray VDD/GND Metal1 dùng khuôn cell của TV3. Assura cho DRC 0 lỗi và LVS khớp.
- Chân ra ở Metal4: `CLK`, `RST`, `Q0..Q7`; nhãn nguồn `VDD`, `GND` ở Metal1.
- **Layout `LT_RTPG_8bit`** (12/12/2026, T-FF là `TSPC_DFF_R_OPT`): 171,72 × 2,76 µm = 474,0 µm², một hàng cùng khuôn, DRC 0 lỗi, LVS khớp. Chân Metal4: `Q0..Q7`, `CLK`, `RST`, `LP`, `V0..V7`; thứ tự subckt như bảng mục 2. Lát bit đặt từ trái sang phải theo thứ tự 2, 1, 0, 7, 6, 5, 4, 3, nên chân Q, V không xếp theo thứ tự số. Đặt ngay sau `TSPC_LFSR_8bit` trong cùng hàng hoặc hàng kế tiếp, nối Q0..Q7 bằng Metal4 ngắn nhất có thể, nhất là **Q0** (tải nặng nhất: vào XOR hồi tiếp của LFSR và hai lát bit 0, 7).
- **Tần số của khối sinh mẫu (LFSR + LT_RTPG) sau layout:** 2,27 GHz ở NN, **1,61 GHz ở SS** (cả LP = 0 và LP = 1), tức dùng được cả dải 1,2–1,5 GHz ở mọi corner. Lề ở SS so với 1,5 GHz chỉ vài phần trăm: dây và tải thêm khi ghép top có thể kéo giới hạn xuống, nên kiểm lại sau khi ghép.
- **Layout `TSPC_CFSR_8bit`** (12/12/2026, V34 của TV3 + `TSPC_DFF_R_OPT` của TV2): 88,02 × 2,76 µm = 242,9 µm², DRC 0 lỗi, LVS khớp; sau layout đúng tới 1,96 GHz (NN) và 1,37 GHz (SS). Chân giống `TSPC_LFSR_8bit`. Chỉ cần khi top BIST dùng chuỗi 256 trạng thái.
- Ảnh Virtuoso: `hinh/virtuoso_layout_TSPC_CFSR_8bit_hoi_tiep.png`, `hinh/virtuoso_layout_LT_RTPG_8bit_dau.png`; hình toàn dải `hinh/layout_*.png`.

## 5. Chuỗi vector và chữ ký MISR chuẩn (`golden/`)

| File | Nội dung |
|---|---|
| `golden_lfsr_255.csv`, `.hex` | Q[7:0] ở từng chu kỳ (chu kỳ 0 = 0x01 ngay sau khi nhả RST), qua trọn 255 trạng thái |
| `golden_lfsr_300.csv` | 301 trạng thái cho testbench 300 cạnh clock |
| `golden_lt_rtpg_k2.csv` | V[7:0] khi LP = 1 |
| `golden_cfsr_256.csv` | Chuỗi 256 trạng thái của `TSPC_CFSR_8bit`, có trạng thái 0x00 |
| **`chu_ky_misr.csv`** | Chữ ký sau 255 chu kỳ khi không có lỗi và với 10 lỗi stuck-at ở ngõ ra CUT, cho 2 cấu trúc MISR và 2 cách lấy mẫu |
| **`vector_lfsr_cut_misr.csv`** | Từng cạnh clock: V, Z = V[3:0] + V[7:4], và giá trị MISR của `BILBO_8BIT` (TV5) ngay sau cạnh đó. Dùng để dò lỗi theo từng chu kỳ |
| `misr_bilbo_tv5.py` | Script tạo hai file trên (Python 3, không cần thư viện thêm). Đổi CUT hay cách nối thì sửa hàm `cut()` rồi chạy lại |
| `fault_dictionary.csv` | Từ golden model MATLAB của TV4 |

**Chữ ký chuẩn sau đúng 255 cạnh clock ở chế độ Test (C1C0 = 01)**, MISR reset về 0x00, CUT là bộ cộng 4 bit, Z → D4..D0, D7..D5 = 0:

| Cách lấy mẫu | LP = 0 | LP = 1 |
|---|---|---|
| **A** – MISR nhận Z của V(1)…V(255), tức MISR chậm hơn LFSR một chu kỳ (golden model TV4) | **0xDE** | **0x79** |
| **B** – LFSR và MISR reset và nhả cùng lúc; ở cạnh thứ t, MISR chốt Z của V(t−1), bắt đầu từ seed 0x01 | **0xEF** | **0x3C** |

- `BILBO_8BIT` của TV5 dùng `Q⁺ = D ⊕ ¬S`; sau đúng 255 chu kỳ chữ ký vẫn bằng golden model của TV4, chỉ giá trị trung gian khác (giải thích trong gói TV5). So từng chu kỳ theo cột `MISR_TV5_*` trong `vector_lfsr_cut_misr.csv` (cách B).
- Chọn **một** cách lấy mẫu (A hoặc B) cho top BIST rồi báo TV4. Với cả hai cấu trúc và cả hai cách, đủ 10/10 lỗi SA0/SA1 ở ngõ ra CUT đều làm chữ ký khác chữ ký đúng. Lưu ý: chạy đúng 255 chu kỳ thì SA0 và SA1 trên cùng một dây cho cùng chữ ký, nên phát hiện được lỗi nhưng không phân biệt được SA0 với SA1.
- Testbench chỉ chạy 40 ns thì mới được khoảng 5 chu kỳ ở chế độ Test, chưa so được chữ ký. Cần chạy ít nhất 255 chu kỳ: 510 ns ở 500 MHz, cộng thời gian reset.

## 6. Mô phỏng (ADE L, trong máy ảo Cadence)

- Mở thư viện `tv4` trong gói (`cadence/`), mở ADE L của `tb_TSPC_LFSR_8bit` hoặc `tb_LT_RTPG_8bit` (biến `lp` = 0 / 1). Sau layout: view config `post` (`tb_LT_RTPG_clk2/post` cho LFSR + LT-RTPG).
- Model Libraries: `/home/buet/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs`, section NN / SS / FF. `tran` 301,2 chu kỳ, `moderate`, `maxstep` 20 ps.
- Cột Outputs so với golden model: `ade/tv4_ade.il` trong repo TV4 (xem `docs/3_mo_phong.md`).
- Ghép ở mức netlist: thứ tự `include` model gpdk090 → cell TV3 → XORTAP8/CFSR → cell TV2 → cell TV4 → `blocks/`; netlist sau layout của các dải ở `netlist/layout/rcx/`.

## 7. Liên hệ

Thay đổi khối, chân hay cấu trúc MISR/CUT thì báo TV4 để chạy lại golden model và cập nhật chữ ký chuẩn.
