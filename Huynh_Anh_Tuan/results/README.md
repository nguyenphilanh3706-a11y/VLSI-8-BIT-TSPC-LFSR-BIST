# Kết quả mô phỏng dạng chữ

Spectre, gpdk090, cell TV3 commit `435f6f0`. Bản TSPC trước layout dùng flip-flop của TV2 (commit `25fc686`, chạy 22/11/2026); bản MS dùng flip-flop của TV1 (`MS_DFF_SetReset`, commit `fa999e9`, thân pMOS NOR nối VDD theo commit `069a482`, chạy 06/12/2026); mô phỏng hậu layout: TSPC dùng layout flip-flop TV2 (22/11/2026), MS dùng cell con layout flip-flop TV1 (commit `2d9711a`, 06/12/2026). Bảng tổng hợp và giải thích: [docs/4_ket_qua.md](../docs/4_ket_qua.md).

| File | Sinh bởi | Nội dung |
|---|---|---|
| `spectre_500MHz.txt` | `scripts/run_tv4.sh` | 24 dòng `RESULT` (8 mạch × NN/SS/FF, gồm `tb_TSPC_LFSR_asad` và `tb_MS_LFSR_ck`): PASS/FAIL, số vector đúng, trễ, công suất 3 nguồn |
| `chi_tiet_24-11/*.check` | `scripts/run_tv4.sh` | log chi tiết của 3 testbench TSPC có as/ad chạy 24/11 |
| `chi_tiet_06-12/*.check` | `scripts/run_tv4.sh` | log chi tiết của 9 testbench MS chạy 06/12 (cell TV1 trước layout, đo cả mạng clock `_ck`, sau layout `_post`) |
| `pvt/<tb>.txt` | `scripts/run_pvt.sh` | PVT 27 điểm (NN/SS/FF × 0,8/1,0/1,2 V × 0/27/125 °C) cho MS, TSPC trước layout (as/ad), TSPC sau layout |
| `spectre_chi_tiet.txt` | `scripts/run_tv4.sh` | log đầy đủ: vector có trễ lớn nhất, công suất và năng lượng mỗi chu kỳ từng nguồn |
| `fmax/<tb>_<corner>.txt` | `scripts/run_fmax.sh` | quét chu kỳ clock cho MS_LFSR (cell TV1) và TSPC_LFSR (`_asad`: có as/ad) ở NN/SS/FF; `*_post_*` là bản hậu layout (`tb_TSPC_LFSR_post_ff_tam_NN` là bản 21/11 với flip-flop tạm; `tb_TSPC_CFSR_post_NN/SS` là dải TSPC_CFSR_8bit, 04/12); `tb_LT_RTPG_<LP0|LP1>_*` là LFSR + LT_RTPG trước layout và `tb_LT_RTPG_post_*` sau layout |
| `hau_layout.txt` | `scripts/run_tv4.sh` | dòng `RESULT` của 6 testbench hậu layout (TSPC với layout flip-flop TV2, MS với cell layout TV1), thử đặt khối XOR đầu hàng, bản 21/11 với flip-flop tạm kèm lỗi race và hai cách sửa |
| `hau_layout_cfsr_lt.txt`, `hau_layout_cfsr_lt_chi_tiet.txt` | `scripts/run_tv4.sh` | 9 testbench hậu layout chạy 04/12/2026: `tb_TSPC_CFSR_post` (dải TSPC_CFSR_8bit) và `tb_LT_RTPG_post_LP0/LP1` (dải TSPC_LFSR_8bit + LT_RTPG_8bit, nhánh clock riêng cho mỗi dải) ở NN/SS/FF; bản chi tiết có log từng testbench |
| `slew/<tb>_NN.txt` | `scripts/run_slew.sh` | quét độ dốc sườn clock |
| `cfsr_cmp/` | `scripts/run_cfsr_cmp.sh` | So sánh CFSR_FB_CMOS / CFSR_FB / CFSR_FB_OPT (netlist schematic và RCX của TV3, branch `195bacb`, 22/11/2026) và CFSR_FB_OPT3 (TV3 `9e64f25`, 04/12/2026; bản sau layout chạy lại 06/12/2026 với netlist RCX chính thức của TV3, `7765c29`) trong thanh ghi TSPC: `spectre_500MHz*.txt` (24 testbench), `fmax_cmp_CFSR_<khối>_<NN\|SS>.txt` |
| `so_transistor.md` | `scripts/count_tx.py` | số transistor và MOS nối clock của mỗi cell/khối |

Cột trong dòng `RESULT`: `T` chu kỳ (s), `tre_ps` trễ CLK→Q lớn nhất, `P_dut_uW` / `P_clk_uW` / `P_tai_uW` công suất trung bình của nguồn VVDD / VVDDCK / VVDDL, `E_*_pJ` năng lượng mỗi chu kỳ.
