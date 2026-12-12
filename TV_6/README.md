# Thành viên 6 (Nguyễn Phi Lanh – 24119052) | Đo trễ & Tối ưu Full Adder 28T, Bộ cộng 4-bit RCA (`CUT_RCA_4bit`) và Toàn hệ thống `TOP_Level_BIST`

- **Thư viện Cadence OpenAccess (`.oa`):** [`TSPC_BIST_Lib`](./TSPC_BIST_Lib/TSPC_BIST_Lib) & [`TSPC_BIST_Lib.tar.gz`](./TSPC_BIST_Lib.tar.gz) *(đã cập nhật cân bằng stack 3-transistor và Check & Save 0 lỗi)*
- **Môi trường mô phỏng:** Cadence Virtuoso IC6.1.5 / Spectre 12.1 / ViVA XL trên PDK **gpdk090** (CMOS 90nm)
- **Quy ước đo trễ:** Đo tại ngưỡng **50% VDD → 50% VDD** ($0.60\text{ V}$ ở TT, $0.54\text{ V}$ ở WC), $t_p = (t_{pLH} + t_{pHL})/2$.

| Góc PVT | Section Model | $V_{DD}$ | Nhiệt độ | Mô tả |
| :--- | :---: | :---: | :---: | :--- |
| **TT (Typical)** | `NN` | 1.20 V | 27 °C | Điều kiện chuẩn |
| **WC (Worst-Case)** | `SS` | 1.08 V | 120 °C | Góc xấu nhất của toàn hệ thống |

---

## 1. Cân bằng sườn lên/xuống ($t_{pLH} \approx t_{pHL}$) cho Tế bào Full Adder 28T (`TSPC_BIST_Lib`)

Trong cấu trúc **Mirror Full Adder 28T** ban đầu ($W_p = 240\text{ nm}, W_n = 120\text{ nm}$ đồng nhất cho cả 28 transistor), các nhánh 2 transistor mắc nối tiếp có độ đối xứng rất cao, nhưng nhánh **3 PMOS mắc nối tiếp (`PM5–PM6–PM7`)** và **3 NMOS mắc nối tiếp (`NM15–NM16–NM17`)** bị tăng điện trở gấp $1.5\times$, khiến đường `B → Sum` (`A = 0, CIN = 0`) có độ lệch $|t_{pLH} - t_{pHL}|$ tới **28.8%** ($49.02\text{ ps}$ so với $65.48\text{ ps}$).

### Bảng điều chỉnh kích thước transistor trong `TSPC_BIST_Lib/schematic/sch.oa` ($L = 100\text{ nm}$)

| Nhóm mạch trong Full Adder 28T | Transistor trên Schematic | $W$ Cũ | **$W$ Mới** | Nguyên lý vật lý |
| :--- | :--- | :---: | :---: | :--- |
| Chuỗi **3 PMOS nối tiếp** kéo `Sumb` lên `VDD` (`A=B=CIN=0`) | `PM5`, `PM6`, `PM7` | `240n` | **`360n`** ($\times 1.5$) | Bù điện trở chuỗi 3 PMOS nối tiếp bằng đúng nhánh 2 PMOS ($3 \cdot \frac{R_0}{1.5} = 2R_0$) |
| Chuỗi **3 NMOS nối tiếp** kéo `Sumb` xuống `GND` (`A=B=CIN=1`) | `NM15`, `NM16`, `NM17` | `120n` | **`170n`** ($\times 1.42$) | Bù điện trở chuỗi 3 NMOS nối tiếp đối xứng với nhánh 2 NMOS (`120n`) |
| PMOS cổng đảo đệm ngõ ra `Sum` (`Sumb → Sum`) | `PM14` | `240n` | **`260n`** | Bù tỉ số độ linh động thực tế $\mu_n/\mu_p \approx 2.17$ của `gpdk090` |
| 21 transistor còn lại | `PM0..4, 8..12, 15`, `NM0..7, 18..25` | `240n` / `120n` | **Giữ nguyên** | Giữ điện dung tải đường nhớ `Cout` nhỏ nhất |

![Schematic TSPC_BIST_Lib sau khi cập nhật trên Virtuoso](delay_verification/waveforms/07_FA_Schematic_Updated_Virtuoso.png)

### Kết quả đo trễ Full Adder 28T (sau tối ưu: mọi đường đều có $|t_{pLH} - t_{pHL}| < 7.3\%$)

| Đường truyền | TT $t_{pLH}$ | TT $t_{pHL}$ | **TT $t_p$** | Độ lệch TT | WC $t_{pLH}$ | WC $t_{pHL}$ | **WC $t_p$** | Độ lệch WC |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `CIN → Cout` | 67.72 ps | 69.34 ps | **68.53 ps** | 2.4% | 154.20 ps | 150.70 ps | **152.45 ps** | 2.3% |
| `CIN → Sum` | 97.26 ps | 90.80 ps | **94.03 ps** | 6.9% | 213.94 ps | 209.23 ps | **211.59 ps** | 2.2% |
| `A → Cout` | 67.42 ps | 72.42 ps | **69.92 ps** | 7.2% | 154.24 ps | 155.52 ps | **154.88 ps** | 0.8% |
| `A → Sum` | 88.61 ps | 89.73 ps | **89.17 ps** | 1.3% | 194.53 ps | 207.78 ps | **201.16 ps** | 6.6% |
| **`B → Sum`** | **55.71 ps** | **55.02 ps** | **55.37 ps** | **1.2%** *(từ 28.8%)* | **130.13 ps** | **120.94 ps** | **125.54 ps** | **7.3%** *(từ 22.8%)* |

![Dạng sóng đo trễ Full Adder trên ViVA XL](delay_verification/waveforms/01_FA_TT_ViVA.png)

![So sánh sườn lên & sườn xuống B -> Sum trước và sau tối ưu](delay_verification/waveforms/06_FA_B_to_Sum_Before_vs_After_ViVA.png)

---

## 2. Trễ đường nhớ dài nhất Bộ cộng 4-bit (`CUT_RCA_4bit`)

- **Vector kích thích đường găng xấu nhất:** `A[3:0] = 1111`, `B[3:0] = 0000` (cả 4 bit ở chế độ *Propagate* $P_i = A_i \oplus B_i = 1$), `CIN: 0 → 1 → 0`, khóa tiêm lỗi tắt (`FAULT_SA0 = 0`, `FAULT_SA1_b = VDD`).
- **Chuỗi lan truyền nối tiếp:** `CIN → c1 → c2 → c3 → Cout` (và `S3`).

| Đường truyền trong RCA 4-bit | Sau tối ưu – TT $t_{pLH}$ / $t_{pHL}$ | **TT $t_p$** | Độ lệch TT | Sau tối ưu – WC $t_{pLH}$ / $t_{pHL}$ | **WC $t_p$** | Độ lệch WC |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `CIN → c1` (qua FA0) | 67.72 / 69.41 ps | **68.56 ps** | 2.5% | 154.20 / 150.90 ps | **152.55 ps** | 2.2% |
| `CIN → c2` (qua FA0..FA1) | 142.05 / 146.30 ps | **144.17 ps** | 2.9% | 325.07 / 318.65 ps | **321.86 ps** | 2.0% |
| `CIN → c3` (qua FA0..FA2) | 211.48 / 219.20 ps | **215.34 ps** | 3.6% | 485.03 / 477.61 ps | **481.32 ps** | 1.5% |
| **`CIN → Cout` (4 tầng nhớ)** | **268.95 / 277.25 ps** | **273.10 ps** | **3.0%** | **618.28 / 604.27 ps** | **611.27 ps** | **2.3%** |
| **`CIN → S3` (đường dài nhất)** | **319.38 / 303.07 ps** | **311.23 ps** | **5.2%** | **698.03 / 697.98 ps** | **698.00 ps** | **0.01%** |
| `A0 → Cout` (`B0=1`, generate tại FA0) | 266.81 / 272.23 ps | **269.52 ps** | 2.0% | 613.88 / 592.54 ps | **603.21 ps** | 3.5% |
| `A0 → S3` (`B0=1`, generate tại FA0) | 314.36 / 300.93 ps | **307.65 ps** | 4.4% | 686.29 / 693.58 ps | **689.94 ps** | 1.1% |

*(Ghi chú: Bản gốc trước khi chỉnh `PM5..7/NM15..17/PM14` có `CIN → Cout = 265.03 ps` (TT) / `593.38 ps` (WC) và `CIN → S3 = 300.17 ps` (TT) / `673.87 ps` (WC) như trên marker hình dưới).*

### Dạng sóng chuỗi nhớ bậc thang `CIN → c1 → c2 → c3 → Cout → S3` trên ViVA XL

![Chuỗi nhớ dài nhất RCA 4-bit góc TT](delay_verification/waveforms/02_RCA_4bit_TT_ViVA.png)

![Chuỗi nhớ dài nhất RCA 4-bit góc WC (SS, 1.08V, 120°C)](delay_verification/waveforms/03_RCA_4bit_WC_ViVA.png)

---

## 3. Đo định thời Toàn hệ thống Top-Level (`TOP_Level_BIST`)

**Đường găng đồng bộ giữa hai cạnh lên `CLK`:**
$$\text{CLK}\uparrow \xrightarrow{t_{cq,\text{LFSR}}} \text{TSPC\_LFSR\_8bit } Q[7:0] \xrightarrow{t_{\text{RCA}}} \text{CUT\_RCA\_4bit } (S_3,\text{Cout}) \xrightarrow{t_{\text{mux}}} \text{BILBO\_Mux\_Logic } (D_{\text{in}}) \xrightarrow{t_{\text{setup}}} \text{BILBO\_8BIT}$$

### 3a. Phân rã thời gian đến cực đại (Arrival Time) qua 255 chu kỳ BIST

| Thành phần trên đường găng | Thời điểm đến tối đa sau `CLK ↑` (**TT**) | Thời điểm đến tối đa sau `CLK ↑` (**WC**) |
| :--- | :---: | :---: |
| $t_{cq}$ của LFSR (`CLK → Q0..Q7`) | **76.90 ps** (`I0.net33`) | **168.50 ps** (`I0.net33`) |
| Tới ngõ ra RCA (`S3` – `I0.net24`) | **343.28 ps** (trễ RCA $\approx 266.4\text{ ps}$) | **787.05 ps** (trễ RCA $\approx 618.6\text{ ps}$) |
| **Tới chân `D` của DFF BILBO (`I0.I2.K3.net17`)** | **416.85 ps** (trễ Mux $\approx 73.6\text{ ps}$) | **949.64 ps** (trễ Mux $\approx 162.6\text{ ps}$) |
| $t_{cq}$ ngõ ra chữ ký BILBO (`CLK → SIG[7:0]`) | **50.30 ps** (`SIG5`) | **109.95 ps** (`SIG5`) |

### 3b. Kiểm chứng tần số đồng bộ cực đại ($f_{\max}$) bằng đối chiếu chữ ký 255 chu kỳ (`SIG[7:0] = 11101111`)

| Chu kỳ $T_{\text{clk}}$ | Tần số $f$ | Góc **TT** (1.2 V, 27 °C) | Góc **WC** (SS, 1.08 V, 120 °C) |
| :---: | :---: | :---: | :---: |
| 2.00 ns | 500 MHz | PASS (`11101111`) | PASS (`11101111`) |
| **1.00 ns** | **1.00 GHz** | PASS (`11101111`) | **PASS (`11101111`) – Ngưỡng $f_{\max}$ đồng bộ WC** |
| 0.90 ns | 1.11 GHz | PASS | FAIL ($t_{\text{arrival}} = 949.6\text{ ps} > 900\text{ ps}$) |
| 0.50 ns | 2.00 GHz | PASS (`11101111`) | FAIL |
| **0.45 ns** | **2.22 GHz** | **PASS (`11101111`) – Ngưỡng $f_{\max}$ đồng bộ TT** | FAIL |
| 0.40 ns | 2.50 GHz | FAIL ($t_{\text{arrival}} = 416.9\text{ ps} > 400\text{ ps}$) | FAIL |

![Đường găng Top-Level BIST trên ViVA XL](delay_verification/waveforms/04_TOP_CriticalPath_TT_ViVA.png)

![Chữ ký SIG[7:0] = 11101111 sau 255 chu kỳ tại T_clk = 450 ps (2.22 GHz)](delay_verification/waveforms/05_TOP_255cyc_2222MHz_TT_ViVA.png)

---

## 4. Thiết kế Vật lý Layout, Kiểm chứng Assura DRC / LVS / PEX & Mô phỏng Post-Layout

Cả hai khối **`TSPC_BIST_Lib` (Full Adder 28T)** và **`CUT_RCA_4bit` (Bộ cộng 4-bit RCA kèm khóa tiêm lỗi `SA0/SA1`)** đã được thiết kế Layout full-custom trên `gpdk090` theo đúng **chuẩn chiều cao hàng cell `2.76 µm` (ray `VDD` – `GND` `Metal1`) và bước cổng `0.54 µm`** của toàn nhóm.

### 4a. Kết quả Sign-off Vật lý (Assura DRC / LVS / RCX)

| Khối thiết kế | Kích thước Khung Cell ($W \times H$) | Diện tích Cell | Assura DRC | Assura LVS | Assura RCX (`av_extracted`) |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **`TSPC_BIST_Lib`** *(Full Adder 28T)* | `14.58 µm × 2.76 µm` *(Nwell: 14.82 × 3.14 µm)* | **40.24 µm²** *(46.53 µm²)* | **0 Errors** | **Schematic and Layout Match** | 14 NMOS, 14 PMOS, 121 $R_p$, 116 $C_p$ |
| **`CUT_RCA_4bit`** *(4×FA + Fault SA0/SA1)* | `63.72 µm × 2.76 µm` *(Nwell: 63.96 × 3.14 µm)* | **175.87 µm²** *(200.83 µm²)* | **0 Errors** | **Schematic and Layout Match** | 60 NMOS, 60 PMOS, 550 $R_p$, 503 $C_p$ |

![Layout Full Adder 28T trên Virtuoso Layout Suite L](delay_verification/waveforms/08_FA_28T_Layout_Virtuoso.png)

![View av_extracted (RCX PEX) của Full Adder 28T](delay_verification/waveforms/09_FA_28T_PEX_Extracted_Virtuoso.png)

![Layout hoàn chỉnh bộ cộng 4-bit CUT_RCA_4bit](delay_verification/waveforms/10_CUT_RCA_4bit_Layout_Virtuoso.png)

### 4b. Đối chiếu trễ Pre-Layout (Schematic) vs Post-Layout (PEX `av_extracted`)

| Khối & Đường truyền | Pre-Layout TT $t_p$ | **Post-Layout PEX TT ($t_{pLH}$ / $t_{pHL}$ / $t_p$)** | Độ lệch sườn PEX TT | Pre-Layout WC $t_p$ | **Post-Layout PEX WC $t_p$** |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **FA:** `CIN → Cout` | 68.53 ps | 135.35 / 138.03 / **136.69 ps** | **2.0%** | 152.45 ps | **305.22 ps** |
| **FA:** `CIN → Sum` | 94.03 ps | 179.24 / 162.99 / **171.11 ps** | **9.5%** | 211.59 ps | **387.07 ps** |
| **FA:** `A → Cout` | 69.92 ps | 137.96 / 144.41 / **141.18 ps** | **4.6%** | 154.88 ps | **314.44 ps** |
| **FA:** `A → Sum` | 89.17 ps | 168.93 / 164.96 / **166.95 ps** | **2.4%** | 201.16 ps | **377.63 ps** |
| **FA:** **`B → Sum`** | 55.37 ps | 90.14 / 89.19 / **89.67 ps** | **1.1%** | 125.54 ps | **202.81 ps** |
| **RCA 4-bit:** **`CIN → Cout`** | 273.10 ps | 548.49 / 565.43 / **556.96 ps** | **3.0%** | 611.27 ps | **1247.91 ps** |
| **RCA 4-bit:** **`CIN → S3`** | 311.23 ps | 648.76 / 614.00 / **631.38 ps** | **5.5%** | 698.00 ps | **1418.50 ps** |
| **RCA 4-bit:** `A0 → Cout` | 269.52 ps | 553.02 / 563.83 / **558.42 ps** | **1.9%** | 603.21 ps | **1251.35 ps** |
| **RCA 4-bit:** `A0 → S3` | 307.65 ps | 647.16 / 618.53 / **632.85 ps** | **4.5%** | 689.94 ps | **1421.94 ps** |

![Dạng sóng Pre-Layout vs Post-Layout PEX của CUT_RCA_4bit trên ViVA XL](delay_verification/waveforms/11_CUT_RCA_4bit_Pre_vs_PostLayout_ViVA.png)

---

## 5. Cấu trúc thư mục kiểm chứng đi kèm

- [`TSPC_BIST_Lib/`](./TSPC_BIST_Lib/TSPC_BIST_Lib) & [`TSPC_BIST_Lib.tar.gz`](./TSPC_BIST_Lib.tar.gz): Thư viện Cadence OpenAccess `.oa` đầy đủ 4 view (`schematic`, `symbol`, `layout`, `av_extracted`).
- [`delay_verification/waveforms/`](./delay_verification/waveforms): 11 ảnh chụp màn hình gốc từ Cadence Virtuoso Schematic Editor, Layout Suite L & ViVA XL.
- [`delay_verification/drc_lvs_pex_reports/`](./delay_verification/drc_lvs_pex_reports): Các file báo cáo Assura DRC (`0 errors`), LVS (`Schematic and Layout Match`), RCX log và netlist PEX `av_extracted.scs`.
- [`delay_verification/netlists_and_scripts/`](./delay_verification/netlists_and_scripts): Bộ testbench Spectre (`.scs`), script đo tự động Ocean (`.ocn`), script sinh Layout và log kết quả đo Pre/Post-Layout.
