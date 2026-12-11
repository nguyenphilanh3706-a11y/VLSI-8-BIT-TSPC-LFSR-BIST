# Delay_Q – Đo trễ theo chuẩn chung của nhóm (TV4)

**Chuẩn nhóm:** VDD = 1,2 V; xung CLK t_r = t_f = 50 ps; tải C_L = 10 fF mỗi ngõ ra; đo tại mốc 50 % (0,6 V).
**Cách đo:** ADE từ testbench schematic `tb_DO_TRE_LFSR`, `tb_DO_TRE_LT` trong thư viện `tv4` (`../cadence/tv4`), corner NN, 27 °C, T = 2 ns (500 MHz), 40 cạnh clock. Mạch dùng cell gốc: TSPC_DFF_R/S của TV2, XORTAP8 của TV3. Không chạy Monte Carlo (nhóm không giao cho TV4).

## Kết quả

| Đại lượng | Giá trị |
|---|---|
| LFSR 8 bit, trễ CLK → Q[7:0] lớn nhất (t_pcq) | **103,7 ps** (Q0 cạnh xuống; Q0 còn kéo mạng XOR hồi tiếp) |
| LFSR, Q1–Q4 | t_pLH 76,7 ps, t_pHL 78,1 ps (t_pd 77,4 ps) |
| LFSR, Q5–Q7 | t_pd 80–85 ps |
| LT-RTPG, LP = 1: CLK → V[7:0] | **142,4 ps** lớn nhất (lên 142,3 / xuống 132,5 ps) |
| LT-RTPG, LP = 0: Q → V qua MUX | **96,0 ps** lớn nhất |
| LT-RTPG, LP = 0: CLK → V (gồm cả LFSR) | 164,5 ps lớn nhất |

Bảng từng bit: [`so_lieu/bang_tre.txt`](so_lieu/bang_tre.txt), số thô [`so_lieu/tre.csv`](so_lieu/tre.csv), 24 biểu thức Calculator `delay()` kèm giá trị: [`so_lieu/bieu_thuc_calculator.txt`](so_lieu/bieu_thuc_calculator.txt).

## Ảnh (chụp từ cửa sổ Virtuoso trong máy ảo)

| File | Nội dung |
|---|---|
| `00_sch_tb_DO_TRE_LFSR.png`, `00_sch_tb_DO_TRE_LT.png` | Schematic testbench: nguồn 1,2 V, CLK sườn 50 ps, tụ 10 fF mỗi ngõ ra |
| `01_LFSR_Q_0-42ns.png`, `02_LFSR_Q_canh_30ns.png` | Dạng sóng ViVA LFSR (toàn đoạn và phóng to cạnh 30 ns, 7 bit cùng lật) |
| `03_LT_LP0_canh_30ns.png` | LT-RTPG, LP = 0: Q qua MUX ra V |
| `04_LT_LP1_V_0-42ns.png`, `05_LT_LP1_V_canh_10ns.png` | LT-RTPG, LP = 1: ngõ ra V[7:0] của T-FF |
| `06_ADE_tb_DO_TRE_LFSR.png`, `07_ADE_tb_DO_TRE_LT_LP1.png` | Cửa sổ ADE: biến thiết kế, phân tích tran, Outputs là biểu thức `delay()` |
| `08_bang_tre.png` | Bảng số mở trong cửa sổ Virtuoso |

## Chạy lại
Testbench sinh bằng [`../scripts/cadence/ve_dep`](../scripts/cadence/ve_dep/README.md) (`ONLY_TB=DO python3 emit_skill.py ve_do.il`, rồi `load` trong CIW). Đo: `load("script/do_tre_ade.il")` trong CIW (sửa đường dẫn kết quả nếu khác máy).

## Chưa làm
- **Flip-flop tối ưu của TV2 (`TSPC_DFF_R_OPT`, `TSPC_DFF_S_OPT`, 11/12/2026):** chưa thay vào các dải TSPC. `TSPC_DFF_S_OPT` (FF0 của LFSR) chưa có layout, nên chưa vẽ lại dải; khi TV2 có đủ layout thì thay cả hai, đo lại bảng trên và chạy lại hậu layout.
