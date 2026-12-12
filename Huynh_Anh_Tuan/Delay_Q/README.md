# Delay_Q – Đo trễ theo chuẩn chung của nhóm (TV4)

Cập nhật 12/12/2026: thêm **TSPC_CFSR_8bit mới (V34 của TV3 + TSPC_DFF_R_OPT của TV2)** và đo cả 3 corner NN, SS, FF. Bản cũ (11/12/2026, chỉ LFSR và LT-RTPG ở NN) không còn trong repo.

**Chuẩn nhóm:** VDD = 1,2 V; xung CLK t_r = t_f = 50 ps; tải C_L = 10 fF mỗi ngõ ra; đo tại mốc 50 % (0,6 V).
**Cách đo:** testbench schematic `tb_DO_TRE_LFSR`, `tb_DO_TRE_CFSR`, `tb_DO_TRE_LT` trong thư viện `tv4` ([`../cadence/tv4`](../cadence/README.md)), 27 °C, T = 2 ns (500 MHz), 40 cạnh clock, corner NN / SS / FF. Mỗi lần ngõ ra qua 0,6 V được ghép với cạnh lên CLK gần nhất trước đó; lấy trung bình, lớn nhất, nhỏ nhất cho cạnh lên (LH) và cạnh xuống (HL) của từng bit. t_pcq = trễ lớn nhất, t_ccq = trễ nhỏ nhất (Weste & Harris, mục 10.4.2: t_pcq dùng kiểm tra setup ở corner chậm SS, t_ccq dùng kiểm tra hold ở corner nhanh FF). Không chạy Monte Carlo (nhóm không giao cho TV4).

Mạch: LFSR dùng TSPC_DFF_S (FF0) + TSPC_DFF_R của TV2 và XORTAP8 của TV3; CFSR dùng 8 TSPC_DFF_R_OPT của TV2 và khối hồi tiếp V34 (`CFSR_FB_O16`) của TV3; LT-RTPG nối sau LFSR.

## Kết quả (ps)

| Đường | NN t_pcq / t_ccq | SS t_pcq / t_ccq | FF t_pcq / t_ccq | Bit chậm nhất |
|---|---|---|---|---|
| LFSR 8 bit, CLK → Q[7:0] | **103,7** / 76,6 | **146,5** / 107,1 | 80,3 / **60,0** | Q0 cạnh xuống |
| **CFSR 8 bit (V34 + R_OPT), CLK → Q[7:0]** | **95,2** / 65,8 | **133,6** / 93,1 | 74,8 / **50,6** | Q6 cạnh lên |
| LT-RTPG LP = 1, CLK → V[7:0] | 142,4 / 132,3 | 199,9 / 189,7 | 111,4 / 101,1 | V7 cạnh lên |
| LT-RTPG LP = 0, CLK → V[7:0] (gồm cả LFSR) | 164,5 / 132,6 | 235,4 / 190,1 | 126,4 / 101,5 | V0 cạnh xuống |
| LT-RTPG LP = 0, Q → V (qua MUX) | 96,0 / 78,8 | 137,2 / 114,4 | 74,1 / 59,7 | V6 cạnh lên |

### Nhận xét

- **CFSR mới nhanh hơn LFSR:** t_pcq NN 95,2 so với 103,7 ps (−8,2 %), SS 133,6 so với 146,5 ps (−8,8 %). Q1–Q4 trung bình NN: CFSR 74,0 / 66,4 ps (LH / HL), LFSR 76,7 / 78,1 ps. TSPC_DFF_R_OPT kéo cạnh xuống nhanh hơn rõ (HL −15 %); LFSR chậm nhất ở Q0 vì FF0 là TSPC_DFF_S và Q0 còn kéo mạng XOR hồi tiếp. Ở CFSR, bit chậm nhất là Q6 cạnh lên (Q6 và QB6 cùng vào khối V34).
- **Kiểm tra hold:** t_ccq nhỏ nhất của CFSR ở FF là 50,6 ps (LFSR 60,0 ps): số cần dùng khi ghép với BILBO/MISR.
- **Kiểm tra lại số cũ:** số của LFSR và LT-RTPG trùng với lần đo 11/12/2026 (103,7; 142,4; 164,5; 96,0 ps), và với lần đo bổ sung SS/FF (146,5 / 60,0 ps), nên phần đo cũ vẫn đúng.
- **Không so trực tiếp với số ADE L:** số trễ này khác số trễ trong [`../ade/`](../ade/README.md) (126,2 ps với CFSR) vì điều kiện khác: ở `ade/` clock sườn 20 ps đi qua 2 inverter đệm (trễ tính cả 2 tầng đệm) và tải là 1 INV_X1; ở đây CLK nối thẳng nguồn, sườn 50 ps, tải 10 fF theo chuẩn nhóm.

Bảng từng bit cả 3 corner: [`so_lieu/bang_tre.txt`](so_lieu/bang_tre.txt); số thô [`so_lieu/tre.csv`](so_lieu/tre.csv); 32 biểu thức Calculator `delay()` (NN, cạnh đầu sau 20 ns) kèm giá trị: [`so_lieu/bieu_thuc_calculator.txt`](so_lieu/bieu_thuc_calculator.txt) – chính các biểu thức này nằm trong cột Outputs của phiên ADE ở ảnh 09–12.

## Ảnh (chụp từ cửa sổ Virtuoso trong máy ảo, 12/12/2026)

| File | Nội dung |
|---|---|
| `00_sch_tb_DO_TRE_LFSR.png`, `00_sch_tb_DO_TRE_CFSR.png`, `00_sch_tb_DO_TRE_LT.png` | Schematic testbench: nguồn 1,2 V, CLK sườn 50 ps, tụ 10 fF mỗi ngõ ra |
| `01_LFSR_Q_0-42ns.png`, `02_LFSR_Q_canh_30ns.png` | ViVA LFSR: toàn đoạn 0–42 ns và phóng to cạnh 30 ns |
| `03_CFSR_Q_0-42ns.png`, `04_CFSR_Q_canh_30ns.png` | ViVA CFSR (V34 + R_OPT): reset về 00 rồi 01, 03, 07, …; phóng to cạnh 30 ns |
| `05_LT_LP0_Q_V_0-42ns.png`, `06_LT_LP0_Q_V_canh_30ns.png` | LT-RTPG LP = 0: Q qua MUX ra V |
| `07_LT_LP1_V_0-42ns.png`, `08_LT_LP1_V_canh_10ns.png` | LT-RTPG LP = 1: ngõ ra V[7:0] của T-FF |
| `09_ADE_tb_DO_TRE_LFSR.png` … `12_ADE_tb_DO_TRE_LT_LP1.png` | Cửa sổ ADE: biến thiết kế (tclk, trf = 50p, lp), phân tích tran 82,4 ns, Outputs là biểu thức `delay()` từng bit kèm giá trị |
| `13_bang_tre.png` | Bảng số `bang_tre.txt` mở trong cửa sổ Virtuoso |

## Chạy lại
1. Vẽ testbench: [`../scripts/cadence/ve_dep`](../scripts/cadence/ve_dep/README.md) – `ONLY_TB=DO python3 emit_skill.py ve_do.il` (3 testbench) hoặc `ONLY_TB=DOC` (chỉ `tb_DO_TRE_CFSR`), rồi `load` trong CIW.
2. Đo: `load("script/do_tre_ade.il")` trong CIW (OCEAN, 4 testbench × 3 corner), ra `tre.csv`, `calc.txt`, `outs.il`; `python3 script/lam_bang.py` trong thư mục kết quả để tạo `bang_tre.txt`.
3. Ảnh: `script/chup_do_tre.sh` trong máy ảo (dùng `script/dt_anh.il` cùng `tv4_ade.il`, `tv4_anh.il` của [`../ade/`](../ade/README.md)); cắt vùng đồ thị ViVA như [`../ade/anh/cat_vung_do_thi.py`](../ade/anh/cat_vung_do_thi.py).

Đường dẫn trong các script là của máy ảo TV4 (`/home/buet/...`, thư mục chia sẻ `/mnt/hgfs/cadence-work`); đổi lại nếu chạy ở máy khác.

## Chưa làm
- LFSR và LT-RTPG vẫn dùng TSPC_DFF_R/S gốc: `TSPC_DFF_S_OPT` (FF0) của TV2 chưa có layout, nên chưa thay vào dải LFSR.
