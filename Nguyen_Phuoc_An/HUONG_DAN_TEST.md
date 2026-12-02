# Hướng dẫn test TV2 trong Virtuoso (ADE L + ViVA)

Áp dụng cho `TSPC_DFF_R` và `TSPC_DFF_S` (thư mục `Nguyen_Phuoc_An`), trước layout (schematic) và sau layout (view `av_extracted`).
Lib Virtuoso `TV2_TSPC` (`cadence/TV2_TSPC`), thư mục chạy trong VM `~/TV2_PROJ`. gpdk090, VDD = 1,2 V, 27 °C, corner NN / SS / FF.
Kết quả: `KET_QUA_ADE_L.md`.

## 0. Chuẩn bị từ repo (làm một lần)

| Trong repo | Là gì |
|---|---|
| `cadence/TV2_TSPC/` | Lib: schematic, symbol, layout, av_extracted của hai cell; `INV_X1` (tải FO4, chép từ `TV3_CELLS`); testbench `TB_*`, config view `post`, state ADE `ade_<corner>` |
| `cadence/tb_ade.il` | Hàm Virtuoso: dựng testbench, tạo phiên ADE, kiểm từng vector, đo t_pcq, công suất clock, setup, hold, vẽ ViVA (mục 5) |
| `tb/tb_<tên>.scs`, `.exp` | Testbench (nguồn, DUT, tải) và bảng giá trị mong đợi |
| `tb/pwl/<tên>/*.pwl` | Dạng sóng vào cho nguồn `vpwlf` (mỗi dòng: thời gian, điện áp) |
| `log/` | Log CIW của từng lần chạy (bảng từng vector, bảng quét setup/hold) |
| `anh/ade_l/` | Ảnh ADE L (bảng Outputs) + ViVA của từng lần chạy |

Trong VM (user `buet`, PDK ở `~/cadence/gpdk090_v4.6`), `<repo>` là thư mục `Nguyen_Phuoc_An` đã clone:

```
mkdir -p ~/TV2_PROJ/tb_ade
cp -r <repo>/cadence ~/TV2_PROJ/
cp <repo>/tb/tb_* <repo>/cadence/tb_ade.il ~/TV2_PROJ/tb_ade/
cp -r <repo>/tb/pwl ~/TV2_PROJ/tb_ade/
cd ~/TV2_PROJ/cadence && virtuoso &
```

Trong CIW: `load("~/TV2_PROJ/tb_ade/tb_ade.il")`. Nếu đặt thư mục khác, đặt biến môi trường `TB_DIR` trước khi mở Virtuoso.
Testbench so sánh với TV1 (`TB_SO_SANH_TV1`) cần thêm thư viện `VLSI_TV1` của TV1 (nhánh `cell/MS_DFF(1)`), xem mục 4.

## 1. Testbench

Mọi testbench: VDD = 1,2 V, clock cạnh 50 ps, cạnh lên ở (k + 0,5)·T, Q và QB mỗi ngõ tải 4 `INV_X1` (FO4).
Mỗi chu kỳ k có một dòng trong `.exp`: giá trị Q, QB mong đợi lấy mẫu ở (k + 1)·T − 10 ps, ngưỡng nghiêm (≥ 90 % hoặc ≤ 10 % VDD).

| Testbench | T | Mục đích |
|---|---|---|
| `TB_TSPC_DFF_R`, `TB_TSPC_DFF_S` | 2 ns | Chức năng 11 vector: D giữ nhiều chu kỳ, RST/SET ép khi CLK = 1 và CLK = 0, nhả |
| `TB_TSPC_DFF_R_F<f>`, `TB_TSPC_DFF_S_F<f>` | 1/f | Quét tần số 100 MHz, 250 MHz, 500 MHz, 1 GHz, 1,25 GHz, 1,5 GHz: D theo mẫu 16 chu kỳ (8 lần lên, 8 lần xuống), đo t_pcq, P_avg, công suất clock |
| `TB_TSPC_DFF_R_SETUP`, `TB_TSPC_DFF_S_SETUP` | 2 ns | D đổi trước cạnh t_DC, t_DC giảm từ 300 ps xuống −100 ps (bước 10 ps, mỗi giá trị một lần D lên và một lần D xuống) |
| `TB_TSPC_DFF_R_HOLD`, `TB_TSPC_DFF_S_HOLD` | 2 ns | D đổi sau cạnh t_CD, t_CD giảm từ 200 ps xuống −150 ps; giá trị mới phải được chốt ở cạnh sau |
| `TB_SO_SANH_TV1` | 1 ns | R, S và MS-DFF của TV1 cùng D, cùng clock, mỗi cell một nguồn VDD và một nguồn CLK riêng |

## 2. Các Outputs trong ADE L

| Output | Biểu thức | Ý nghĩa |
|---|---|---|
| `SO VECTOR DUNG` | `tbSummary(tb corner)` | số vector đúng; in bảng từng vector ra CIW |
| `cong suat TB (uW)` | `-1.2e6 * average(IT("/Vvdd/PLUS"))` | P_avg lấy từ VDD: cell và tải FO4 |
| `t_pcq Q len (ps)`, `t_pcq Q xuong (ps)` | `tv2Tpcq("rising")`, `tv2Tpcq("falling")` | trung bình (Q cắt VDD/2) − (CLK lên cắt VDD/2) trên mọi cạnh có Q đổi; bỏ lần Q đổi do RST/SET |
| `cong suat clock (uW)` | `tv2Pclk()` | VDD × trung bình max(−I_VCLK, 0): mạch lái clock CMOS phải lấy từ VDD lượng điện tích nạp vào chân CLK |
| `nang luong clock / chu ky (fJ)` | `tv2Eclk(tb)` | công suất clock × T |
| `setup (ps)`, `hold (ps)` | `tv2Table("setup")`, `tv2Table("hold")` | in bảng quét ra CIW, trả giới hạn (mục 3) |
| `vNN ...` | `tbVec(tb k)` | 1 = vector k đúng mọi bit mong đợi |

Công suất clock không lấy bằng V × I của nguồn clock: nguồn lý tưởng nạp rồi lấy lại năng lượng của tụ cổng nên tích phân V × I gần 0. Mạch lái thật (inverter) lấy C·VDD² mỗi chu kỳ từ VDD, đúng bằng VDD × điện tích nạp vào chân CLK.

## 3. Đo setup và hold

Mỗi chu kỳ D đổi đúng một lần. `tv2Sweep` lấy thời điểm cắt VDD/2 của CLK, D, Q trong kết quả:

- **Setup:** t_DC = (CLK lên) − (D đổi). Chu kỳ đúng khi Q đổi trong 1 ns sau cạnh và Q sau cạnh 0,9 ns bằng giá trị D mới.
- **Hold:** t_CD = (D đổi) − (CLK lên). Chu kỳ đúng khi Q sau cạnh bằng giá trị D trước lần đổi đó.
- t_CQ chuẩn là t_CQ của chu kỳ đầu (D xa cạnh nhất) cùng hướng. Giới hạn là offset nhỏ nhất còn chốt đúng và t_CQ ≤ 1,1 × t_CQ chuẩn, xét theo thứ tự quét đến lần sai đầu tiên. Kết quả lấy hướng xấu hơn (D lên hoặc D xuống).
- `tv2Curve` vẽ t_CQ theo t_DC (hoặc t_CD) trong cửa sổ ViVA mới, mỗi hướng một đường.

## 4. So sánh với MS-DFF của TV1

`TB_SO_SANH_TV1` đặt `MS_DFF_SetReset` của TV1 (thư viện `VLSI_TV1`) cạnh hai cell TSPC. CLKB của MS-DFF lấy từ inverter `INV_QB` (TV1) cấp nguồn riêng `VDDC`.
Schematic của TV1 gọi cell con trong thư viện tên `24119080`, nên `cds.lib` cần cả hai tên (thư mục thứ hai là bản sao của thư mục thứ nhất):

```
DEFINE VLSI_TV1 <đường dẫn>/VLSI_TV1
DEFINE 24119080 <đường dẫn>/24119080
```

Outputs riêng của testbench này (`tv2CmpAde(corner)`), cho từng cell R, S, MS: số transistor và tổng W × L cổng (`tv2Count`, đếm đệ quy trong schematic), t_pcq lên / xuống, công suất cell (nguồn VDD riêng), công suất clock (R, S: điện tích nạp chân CLK; MS: điện tích nạp chân CLK cộng công suất inverter clock).
TV1 chưa có layout (view `layout` chỉ chứa 3 instance trỏ vào schematic), nên phép so sánh là trước layout.

## 5. Các hàm trong `cadence/tb_ade.il`

| Hàm | Việc |
|---|---|
| `tbBuild("TSPC_DFF_R_f1000M")` | Dựng schematic `TB_<TÊN>` từ `tb_<tên>.scs`: nguồn `vpwlf` / `vpulse` / `vdc`, DUT, tải |
| `tbFixCdf("TV2_TSPC")` | Chạy callback CDF gpdk090 cho mọi MOS (W → as, ad, ps, pd) |
| `tv2Ade(tb corner ?post t)` | Phiên ADE L: model section theo corner, tran theo dòng `tran` của `.scs`, Outputs ở mục 2; `?post t` dùng config view `post` (cell TSPC lấy view `av_extracted`, `INV_X1` giữ schematic) |
| `tv2CmpAde(corner)` | Phiên ADE L cho `TB_SO_SANH_TV1` |
| `tbView(tb tag)` | Cửa sổ ViVA: mỗi ngõ vào và ngõ ra một strip, lưu ảnh |
| `tv2Curve(tb tag "setup")` | Đồ thị t_CQ theo t_DC (hoặc t_CD) |
| `tbReport(tb corner [view])` | In lại bảng từng vector từ kết quả đã lưu, không chạy lại mô phỏng |

Chạy một testbench trong CIW:

```
load("~/TV2_PROJ/tb_ade/tb_ade.il")
s = tv2Ade("TSPC_DFF_R_setup" "NN")        ; tên theo file tb/tb_<tên>.scs; ?post t cho sau layout
sevNetlistAndRun(s)                          ; xong thì Outputs có giá trị, CIW in bảng
tv2Curve("TSPC_DFF_R_setup" "NN" "setup")
```
