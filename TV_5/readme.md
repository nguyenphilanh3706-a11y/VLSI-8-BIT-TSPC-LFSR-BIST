# BÁO CÁO TỔNG HỢP TIẾN ĐỘ & KẾT QUẢ KỸ THUẬT (TUẦN 1, 2, 3 & 4)
**Phân hệ:** Điều khiển Đa chế độ BILBO & Nén chữ ký MISR (`QUOC_ANH_BILBO`)  
**Người thực hiện:** Thành viên 5 — Lê Công Quốc Anh  
**Công nghệ & Công cụ:** CMOS 90nm (`gpdk090`, $V_{\text{DD}} = 1.2\text{ V}$) — Cadence Virtuoso IC 6.1.5 (Schematic, ADE L / ADE XL / Spectre)

---

## PHẦN I. TỔNG QUAN CÁC ĐẦU VIỆC ĐÃ HOÀN THÀNH

| Tuần | Mục tiêu kỹ thuật | Các cellview đã xây dựng trong `QUOC_ANH_BILBO` | Trạng thái nghiệm thu |
| :---: | :--- | :--- | :---: |
| **Tuần 1** | Thiết kế và kiểm chứng mạch tổ hợp điều khiển đa chế độ BILBO đơn bit. | • `BILBO_Mux_Logic` (`schematic`, `symbol`)<br>• `tb_BILBO_Mux_Logic` (`schematic`) | **Đạt 100%** (`0 errors`) |
| **Tuần 2** | Tích hợp thanh ghi đa năng 8-bit `BILBO_8BIT` hoàn chỉnh và chạy mô phỏng chuyển đổi tuần tự 4 chế độ. | • `BILBO_CELL` (`schematic`, `symbol`)<br>• `BILBO_8BIT` (`schematic`, `symbol`)<br>• `tb_BILBO_8BIT` (`schematic`) | **Đạt 100%** (`0 errors`) |
| **Tuần 3** | Layout các khối BILBO (đặt và đi dây bằng Encounter từ cell lá), kiểm tra DRC / LVS bằng Assura, trích ký sinh RCX, mô phỏng sau layout bằng ADE L ở NN, SS, FF. | • `BILBO_Mux_Logic`, `BILBO_CELL`, `BILBO_8BIT` (`layout`, `av_extracted`)<br>• `CFSR_FB_OPT16` và 6 cell lá O16 của TV3<br>• `TSPC_DFF_R` (`layout` canh lưới 0,27 µm, `av_extracted`)<br>• `TSPC_DFF_R_OPT` của TV2<br>• `tb_BILBO_8BIT_256` | DRC 0 lỗi, LVS Match; sau layout đúng 260/260 chu kỳ, đủ 256 trạng thái ở cả 3 corner, trễ CLK→Q lớn nhất 120,3 ps (SS) |
| **Tuần 4** | Đo đạc định lượng thông số trễ truyền lan ($t_{\text{pHL}}, t_{\text{pLH}}$), công suất tiêu thụ trung bình ($P_{\text{avg}}$) toàn hệ thống và phân tích thống kê Monte Carlo Mismatch ($N = 100$) đánh giá Yield. | • `tb_BILBO_Mux_Logic`, `tb_BILBO_CELL`, `tb_BILBO_8BIT` (cập nhật xung khởi tạo `RST` & tụ tải $10\text{ fF}$)<br>• `tb_BILBO_CELL/adexl` (`MonteCarlo.11` — LHS Mismatch) | **Đạt 100%** (`Yield = 100%`, $\sigma \le 5.06\text{ ps}$, $P_{\text{avg}} = 32.91\ \mu\text{W}$) |

Kết quả Tuần 3 (bảng số liệu, hình chụp Virtuoso, báo cáo Assura, mô phỏng trước và sau layout): `THUC_HANH_week3_layout/KET_QUA_LAYOUT.md`. `BILBO_8BIT` có 331 transistor, khung layout 25,275 × 24,93 µm.

---

## PHẦN II. CHI TIẾT CẤU TRÚC MẠCH & NGUYÊN LÝ HOẠT ĐỘNG ĐÃ THIẾT KẾ

### 1. Kiến trúc phân cấp từ Cell đơn bit đến Thanh ghi 8-bit (`BILBO_8BIT`)
Qua sơ đồ nguyên lý `BILBO_8BIT` đã vẽ trên Cadence Virtuoso, hệ thống được cấu thành từ **3 thành phần cốt lõi**:

1. **8 tầng ô nhớ đa năng `BILBO_CELL` (`I0` đến `I7`):**
   - Mỗi cell `BILBO_CELL` kết hợp khối logic đa hợp điều khiển chế độ (`BILBO_Mux_Logic` — kiến trúc CMOS tĩnh) với 1 tầng D Flip-Flop kích cạnh lên (`CLK`) lõi TSPC có ngõ vào đặt lại (`RST`) — cấu trúc **CMOS tĩnh kết hợp lõi TSPC**.
   - **Giao tiếp từng tầng:** Nhận chung cặp tín hiệu chọn chế độ `C0, C1`, xung nhịp `CLK`, `RST`, nguồn `VDD`/`GND`, dữ liệu song song `Di` (`D0`–`D7`), dữ liệu dịch nối tiếp `Si`, và xuất ra cặp ngõ ra thuận/đảo `Q`, `QB` (các chân `QB` không dùng được gắn linh kiện `noConn` chuẩn quy tắc thiết kế).
   - **Chuỗi dịch tầng (Shift Chain):** Ngõ ra `Q` của tầng trước nối trực tiếp vào ngõ vào dịch nối tiếp `Si` của tầng kế tiếp theo chuỗi:
     $$S_0 \rightarrow I_0(Q_0) \rightarrow I_1(Q_1) \rightarrow I_2(Q_2) \rightarrow I_3(Q_3) \rightarrow I_4(Q_4) \rightarrow I_5(Q_5) \rightarrow I_6(Q_6) \rightarrow I_7(Q_7)$$

2. **Khối hồi tiếp `CFSR_FB_OPT16` (`XFB`):**
   - Từ Tuần 3, 3 cổng `XOR2_X1` cũ ($S_0 = Q_0 \oplus Q_5 \oplus Q_6 \oplus Q_7$, 255 trạng thái) được thay bằng khối `CFSR_FB_OPT16` của TV3 (tên mới V34, 35 transistor, commit `4969bc4` trên nhánh `cell/XOR-CFSR-LOGIC(3)`).
   - Hàm hồi tiếp: $S_0 = Q_0 \oplus Q_5 \oplus Q_6 \oplus Q_7 \oplus \overline{Q_0 + Q_1 + \dots + Q_6}$. Số hạng NOR giúp thanh ghi đi qua đủ 256 trạng thái, kể cả `00000000`.
   - Khối dùng cả `Q` và `QB` của các tầng (`Q0n`..`Q7n`), nên chân `QB` của 8 `BILBO_CELL` được nối ra thay cho `noConn`.
   - Flip-flop trong `BILBO_CELL` là `TSPC_DFF_R_OPT` của TV2 (commit `f823716`), layout cùng khung 8,91 × 2,76 µm với `TSPC_DFF_R`.

3. **Hệ thống chân giao tiếp (Pins) của khối `BILBO_8BIT`:**
   - **Ngõ vào điều khiển & nhịp:** `C0`, `C1`, `CLK`, `RST` (Input).
   - **Ngõ vào dữ liệu song song:** `D0, D1, D2, D3, D4, D5, D6, D7` (Input).
   - **Ngõ ra trạng thái / chữ ký:** `Q0, Q1, Q2, Q3, Q4, Q5, Q6, Q7` (Output).
   - **Nguồn nuôi:** `VDD` ($1.2\text{ V}$), `GND` ($0.0\text{ V}$).

### 2. Bảng chuyển đổi 4 chế độ hoạt động theo $C[1:0]$

| $C_1$ | $C_0$ | Tên chế độ | Phương trình trạng thái kế tiếp $Q_i^+$ | Cơ chế vận hành của `BILBO_8BIT` |
| :---: | :---: | :--- | :---: | :--- |
| `1` | `0` | **Reset Mode** | $0$ | Ép đồng bộ toàn bộ 8 bit $Q[7:0]$ về mức `0` (`0.0 V`) tại sườn lên xung nhịp `CLK`. |
| `1` | `1` | **Normal Mode** | $D_i$ | Hoạt động như thanh ghi chốt song song 8-bit thông thường, nạp trực tiếp bus `D[7:0]` ra `Q[7:0]`. |
| `0` | `0` | **Scan Mode** | $\overline{S_i}$ | Cấu hình thanh ghi dịch nối tiếp 8-bit có đảo pha giữa các tầng, phục vụ quét đọc/ghi chuỗi kiểm thử. |
| `0` | `1` | **Test Mode (MISR / PRSG)** | $D_i \oplus \overline{S_i}$ | Kết hợp vòng hồi tiếp XOR tại `S0` với dữ liệu đầu vào `D[7:0]` để nén dữ liệu thành chữ ký 8-bit (MISR) hoặc sinh chuỗi giả ngẫu nhiên (PRSG). |

---

## PHẦN III. THIẾT LẬP MÔ PHỎNG SPECTRE (ADE L & ADE XL) ĐÃ CHẠY

### 1. Thông số môi trường & Bộ giải (Simulator Log)
- **Trình mô phỏng:** Cadence Spectre (khởi chạy từ Virtuoso ADE L trên `tb_BILBO_8BIT schematic` và ADE XL trên `tb_BILBO_CELL`).
- **Thư viện mô hình linh kiện:** `gpdk090.scs` (CMOS 90nm), nhiệt độ mô phỏng chuẩn $T = 27^\circ\text{C}$.
- **Loại phân tích:** Transient Analysis (`tran`), `Stop Time = 40n` (kiểm chứng chức năng 4 chế độ) và `Stop Time = 30n` (đo thông số trễ, công suất và Monte Carlo), mức chính xác `errpreset = moderate` / `liberal`, phương pháp tích phân `method = traponly`.
- **Hiệu năng giải mạch thực tế (trích từ Spectre Output Log):**
  - Tổng số bước thời gian hội tụ thành công (*Number of accepted tran steps*): **2088 steps**.
  - Thời gian giải bài toán DC ban đầu (*Initial condition solution time*): **105.983 ms**.
  - Tổng thời gian chạy phân tích Transient (*Total time required for tran analysis*): **4.19036 s**.
  - Bộ nhớ sử dụng đỉnh (*Peak resident memory used*): **50 Mbytes**.
  - Trạng thái kiểm tra mạch & mô phỏng: **0 errors**.

### 2. Cấu hình nguồn kích thích trên Testbench (`tb_BILBO_8BIT`)
- **Nguồn nuôi toàn mạch (`VDC`):** $V_{\text{DD}} = 1.2\text{ V}$, tham chiếu mass toàn cục `gnd!` ($0.0\text{ V}$).
- **Xung nhịp đồng bộ (`CLK`):** Xung vuông chu kỳ $T_{\text{CLK}} = 2.0\text{ ns}$ (tần số $f = 500\text{ MHz}$), độ rộng xung mức cao $1.0\text{ ns}$, biên độ $0.0\text{ V} \leftrightarrow 1.2\text{ V}$.
- **Tín hiệu Reset ban đầu (`RST`):** Mức cao $1.2\text{ V}$ từ $0\text{ ns} \rightarrow 5.0\text{ ns}$ (hoặc xung khởi tạo $0\text{ ns} \rightarrow 1.0\text{ ns}$ trong phép đo trễ/Monte Carlo để xóa sạch điện tích ký sinh trên các nút động TSPC), sau đó hạ xuống mức thấp $0.0\text{ V}$ trong suốt thời gian hoạt động còn lại.
- **Tải ngõ ra tiêu chuẩn (`C0`–`C7`):** Gắn tụ tải $C_L = 10\text{ fF}$ trên từng kênh ngõ ra `Q0`–`Q7` khi đo trễ và công suất thực tế.
- **Mẫu dữ liệu song song cố định (`D[7:0]`):** Thiết lập mẫu xen kẽ `8'b10101010`:
  - Các bit lẻ `D1, D3, D5, D7` nối mức logic `1` ($1.2\text{ V}$).
  - Các bit chẵn `D0, D2, D4, D6` nối mức logic `0` ($0.0\text{ V}$).
- **Kịch bản quét 4 chế độ của cặp tín hiệu `(C1, C0)` (mỗi chế độ dài $10\text{ ns}$):**
  - **`0.0 ns – 10.0 ns`:** `C1 = 1.2 V` (`1`), `C0 = 0.0 V` (`0`) $\rightarrow$ **Reset Mode**.
  - **`10.0 ns – 20.0 ns`:** `C1 = 1.2 V` (`1`), `C0 = 1.2 V` (`1`) $\rightarrow$ **Normal Mode**.
  - **`20.0 ns – 30.0 ns`:** `C1 = 0.0 V` (`0`), `C0 = 0.0 V` (`0`) $\rightarrow$ **Scan Mode**.
  - **`30.0 ns – 40.0 ns`:** `C1 = 0.0 V` (`0`), `C0 = 1.2 V` (`1`) $\rightarrow$ **Test / MISR Mode**.

### 3. Biểu thức đo đạc tự động trong Virtuoso Calculator (Tuần 4)
- **Đo trễ truyền lan khối tổ hợp (`tb_BILBO_Mux_Logic`):** Đo tại ngưỡng 50% biên độ nguồn ($0.6\text{ V}$) từ ngõ vào `Di` đến ngõ ra `net2` (`D_OUT`) tại mốc chuyển mạch $10\text{ ns}$ (cạnh xuống $t_{\text{pHL}}$) và $20\text{ ns}$ (cạnh lên $t_{\text{pLH}}$).
- **Đo trễ truyền lan từ xung nhịp ra ngõ ra (`tb_BILBO_CELL` & `tb_BILBO_8BIT`):**
  - Trễ cạnh xuống ($t_{\text{pHL}}$): `delay(?wf1 clip(VT("/CLK") 1.15e-08 1.3e-08) ?value1 0.6 ?edge1 "rising" ?nth1 1 ?wf2 clip(VT("/net5") 1.15e-08 1.5e-08) ?value2 0.6 ?edge2 "falling" ?nth2 1)`
  - Trễ cạnh lên ($t_{\text{pLH}}$): `delay(?wf1 clip(VT("/CLK") 2.15e-08 2.3e-08) ?value1 0.6 ?edge1 "rising" ?nth1 1 ?wf2 clip(VT("/net5") 2.15e-08 2.5e-08) ?value2 0.6 ?edge2 "rising" ?nth2 1)`
- **Đo công suất tiêu thụ trung bình toàn chip (`tb_BILBO_8BIT`):** `average(getData(":pwr"))` tính tích phân công suất tức thời từ nguồn nuôi $V_{\text{DD}} = 1.2\text{ V}$ trong khoảng $0 \rightarrow 30\text{ ns}$.
- **Thiết lập Monte Carlo (ADE XL):** Chạy trên `tb_BILBO_CELL` với biến thiên bất đối xứng linh kiện (**Mismatch**), số lượng mẫu $N = 100$, phương pháp lấy mẫu phân tầng đều **Latin Hypercube Sampling (LHS)** (`MonteCarlo.11`).

---

## PHẦN IV. BẢNG THÔNG SỐ & KẾT QUẢ MÔ PHỎNG ĐẠT ĐƯỢC

### 1. Bảng kết quả kiểm chứng Cell đơn bit `BILBO_Mux_Logic` (Tuần 1 — `0 ns` đến `160 ns`)

| Khoảng thời gian | $(C_1, C_0)$ | Chế độ | Ngõ vào $(D_i, S_i)$ | Điện áp đo $V(D_{\text{OUT}})$ | Mức logic | Đối chiếu lý thuyết |
| :---: | :---: | :--- | :---: | :---: | :---: | :---: |
| `0 ns – 10 ns` | `(1, 1)` | Normal | `(1, 1)` | `1.20 V` | `1` | Đạt ($D_{\text{OUT}} = D_i = 1$) |
| `10 ns – 20 ns` | `(1, 1)` | Normal | `(0, 1)` | `0.00 V` | `0` | Đạt ($D_{\text{OUT}} = D_i = 0$) |
| `20 ns – 30 ns` | `(1, 1)` | Normal | `(1, 0)` | `1.20 V` | `1` | Đạt ($D_{\text{OUT}} = D_i = 1$) |
| `30 ns – 40 ns` | `(1, 1)` | Normal | `(0, 0)` | `0.00 V` | `0` | Đạt ($D_{\text{OUT}} = D_i = 0$) |
| `40 ns – 80 ns` | `(1, 0)` | Reset | Mọi tổ hợp | `0.00 V` | `0` | Đạt ($D_{\text{OUT}} = 0$ ổn định) |
| `80 ns – 90 ns` | `(0, 1)` | Test/MISR | `(1, 1)` | `1.20 V` | `1` | Đạt ($1 \oplus \overline{1} = 1$) |
| `90 ns – 100 ns` | `(0, 1)` | Test/MISR | `(0, 1)` | `0.00 V` | `0` | Đạt ($0 \oplus \overline{1} = 0$) |
| `100 ns – 110 ns` | `(0, 1)` | Test/MISR | `(1, 0)` | `0.00 V` | `0` | Đạt ($1 \oplus \overline{0} = 0$) |
| `110 ns – 120 ns` | `(0, 1)` | Test/MISR | `(0, 0)` | `1.20 V` | `1` | Đạt ($0 \oplus \overline{0} = 1$) |
| `120 ns – 140 ns` | `(0, 0)` | Scan | `(X, 1)` | `0.00 V` | `0` | Đạt ($D_{\text{OUT}} = \overline{S_i} = 0$) |
| `140 ns – 160 ns` | `(0, 0)` | Scan | `(X, 0)` | `1.20 V` | `1` | Đạt ($D_{\text{OUT}} = \overline{S_i} = 1$) |

### 2. Bảng kết quả kiểm chứng Thanh ghi `BILBO_8BIT` (Tuần 2 — `0 ns` đến `40 ns` trên ViVA)

| Khung thời gian | Mã chế độ $(C_1, C_0)$ | Chế độ hoạt động | Diễn biến dạng sóng đo được trên 8 kênh ngõ ra `Q[7:0]` | Trạng thái nhị phân $Q[7:0]$ | Đánh giá |
| :---: | :---: | :--- | :--- | :---: | :---: |
| **`0.0 ns – 10.0 ns`** | `(1, 0)` | **Reset Mode** | Cả 8 đường `Q0` đến `Q7` giữ ổn định ở mức điện áp `0.00 V`, hoàn toàn không bị ảnh hưởng bởi dữ liệu vào `D[7:0] = 10101010`. | `00000000` | **Đạt 100%** |
| **`10.0 ns – 20.0 ns`** | `(1, 1)` | **Normal Mode** | Ngay tại sườn lên xung nhịp `CLK` ở $t = 12.0\text{ ns}$, các kênh lẻ `Q1, Q3, Q5, Q7` chuyển lên `1.20 V`, trong khi các kênh chẵn `Q0, Q2, Q4, Q6` giữ `0.00 V` cho tới hết $20.0\text{ ns}$. | `10101010` | **Đạt 100%** |
| **`20.0 ns – 30.0 ns`** | `(0, 0)` | **Scan Mode** | Sau mỗi sườn lên `CLK` ($22\text{ ns}, 24\text{ ns}, 26\text{ ns}, 28\text{ ns}$), bit trạng thái dịch tuần tự kèm đảo pha qua từng tầng Flip-Flop, tạo hiệu ứng bậc thang dịch bit lan truyền rõ nét từ `Q0` $\rightarrow$ `Q1` $\rightarrow$ `Q2` $\rightarrow$ `Q3` $\rightarrow$ `Q4`. | Dịch nối tiếp từng chu kỳ | **Đạt 100%** |
| **`30.0 ns – 40.0 ns`** | `(0, 1)` | **Test Mode (MISR)** | Vòng hồi tiếp XOR đa thức cực đại trộn dữ liệu `D[7:0]` với trạng thái hiện tại, khiến toàn bộ 8 bit `Q0`–`Q7` biến thiên liên tục tạo chuỗi mã chữ ký nén qua các sườn lên clock ($32\text{ ns}, 34\text{ ns}, 36\text{ ns}, 38\text{ ns}$). | Nén chữ ký liên tục | **Đạt 100%** |

### 3. Bảng tổng hợp thông số định lượng Trễ, Công suất & Monte Carlo (Tuần 4)

| Khối thiết kế (Cell) | Tham số đo đạc | Biểu thức / Điều kiện đo | Giá trị danh định (Nominal) | Thống kê Monte Carlo ($N = 100$, LHS Mismatch) | Đánh giá |
| :--- | :--- | :--- | :---: | :---: | :---: |
| **`BILBO_Mux_Logic`**<br>(Tổ hợp CMOS tĩnh) | Trễ cạnh xuống ($t_{\text{pHL}}$)<br>Trễ cạnh lên ($t_{\text{pLH}}$) | `Di` $\rightarrow$ `net2` ($C_L = 10\text{ fF}$)<br>Ngưỡng đo $0.6\text{ V}$ | **`122.351 ps`**<br>**`119.965 ps`** | — | **Đạt** |
| **`BILBO_CELL`**<br>(CMOS tĩnh + lõi TSPC) | Trễ cạnh xuống ($t_{\text{pHL}}$)<br>Trễ cạnh lên ($t_{\text{pLH}}$) | `CLK` $\rightarrow$ `Q` (mốc `1.15e-08 s`)<br>`CLK` $\rightarrow$ `Q` (mốc `2.15e-08 s`) | **`72.5778 ps`**<br>**`71.2008 ps`** | $\mu = 73.52\text{ ps}$, $\sigma = 5.06\text{ ps}$ (`64.5 – 94.68 ps`)<br>$\mu = 71.60\text{ ps}$, $\sigma = 4.35\text{ ps}$ (`61.65 – 85.95 ps`) | **Yield 100%** |
| **`BILBO_8BIT`**<br>(Thanh ghi 8-bit hoàn chỉnh) | Trễ cạnh xuống ($t_{\text{pHL}}$)<br>Trễ cạnh lên ($t_{\text{pLH}}$)<br>Công suất trung bình ($P_{\text{avg}}$) | `CLK` $\rightarrow$ `Q` (tải $8 \times 10\text{ fF}$)<br>`CLK` $\rightarrow$ `Q` (tải $8 \times 10\text{ fF}$)<br>`average(getData(":pwr"))` | **`78.6592 ps`**<br>**`78.1574 ps`**<br>**`32.9055 µW`** | — | **Đạt** |

### 4. Tổng hợp các chỉ tiêu chất lượng điện học đạt được
- **Biên độ logic đầy đủ (Full Rail-to-Rail Swing):** Điện áp ngõ ra mức cao đạt chuẩn $V_{\text{OH}} = 1.20\text{ V}$ và mức thấp đạt chuẩn $V_{\text{OL}} = 0.00\text{ V}$ trên tất cả các kênh `Q0`–`Q7` tại tần số xung nhịp $500\text{ MHz}$, không xảy ra suy giảm điện áp ngưỡng ($V_t$ drop).
- **Độ tin cậy định thời & dự trữ thời gian lớn:** Trễ truyền lan toàn thanh ghi 8-bit kèm tải $10\text{ fF}$ chỉ đạt $78.66\text{ ps}$ ($t_{\text{pHL}}$) và $78.16\text{ ps}$ ($t_{\text{pLH}}$), chỉ tăng $\sim 6.5\text{ ps}$ so với tế bào đơn bit `BILBO_CELL` ($72.58\text{ ps} / 71.20\text{ ps}$) và chiếm dưới $4\%$ chu kỳ xung nhịp $2.0\text{ ns}$ ($500\text{ MHz}$).
- **Kháng biến thiên quy trình (Monte Carlo Yield = 100%):** Với xung khởi tạo `RST` ($0 \rightarrow 1\text{ ns}$) và phương pháp rải mẫu phân tầng đều Latin Hypercube ($100$ mẫu Mismatch), tế bào `BILBO_CELL` đạt tỷ lệ hội tụ tuyệt đối **100/100 mẫu**, phân bố Gaussian cân đối với độ lệch chuẩn $\sigma \le 5.06\text{ ps}$ ($< 7\%$ giá trị trung bình).
- **Hiệu quả năng lượng thấp:** Toàn bộ thanh ghi 8-bit `BILBO_8BIT` kèm mạng hồi tiếp và tải điện dung tiêu thụ công suất trung bình chỉ $32.9055\ \mu\text{W}$ ($\approx 4.11\ \mu\text{W/bit}$) ở nguồn nuôi $1.2\text{ V}$.
- **Sẵn sàng chuyển giao & đóng gói:** Toàn bộ thư viện `QUOC_ANH_BILBO`, tệp định nghĩa `cds.lib`, bản vẽ chế tạo `BILBO_8BIT.gds` và dữ liệu mô phỏng đã được dọn sạch tệp khóa `.cdslck` và đóng gói hoàn chỉnh phục vụ tích hợp hệ thống BIST tổng thể.
