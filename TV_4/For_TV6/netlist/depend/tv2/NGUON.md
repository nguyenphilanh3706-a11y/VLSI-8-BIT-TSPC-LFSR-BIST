# Nguồn các file của TV2 trong thư mục này

Bản sao **chỉ đọc** từ repo nhóm `nguyenphilanh3706-a11y/VLSI-8-BIT-TSPC-LFSR-BIST`, branch `cell/TSPC_DFF(2)`, commit `25fc686` (22/11/2026, "Week 1 - Summary"), thư mục `Nguyen_Phuoc_An/cells/`. Giữ nguyên nội dung; `cells/cells.scs` là file include do TV4 thêm.

| File | Cell | Chân | TV4 dùng để |
|---|---|---|---|
| `cells/TSPC_DFF_R/TSPC_DFF_R.scs` | TSPC DFF kích cạnh lên, Reset bất đồng bộ (RST = 1 → Q = 0), 15T có 2 keeper | `D CLK RST Q QB VDD GND` | thanh ghi so sánh khối hồi tiếp (mục 4.4); trước 12/12/2026 cũng là FF1..FF7 của LFSR và T-FF của LT_RTPG_8bit |
| `cells/TSPC_DFF_R_OPT/TSPC_DFF_R_OPT.scs`, `layout/gds/TSPC_DFF_R_OPT.gds`, `layout/cdl/TSPC_DFF_R_OPT.cdl` | bản tối ưu tpd của TSPC_DFF_R (commit `eb113b4`, 12/12/2026): M9 0,60; M7, M8 0,29; MP 0,65; MN 0,44 µm; layout rộng 8,91 µm. GDS xuất từ thư viện `TV2_TSPC` bằng `strmout`, CDL từ `assura/` của TV2 | `D CLK RST Q QB VDD GND` | từ 12/12/2026: 8 FF của TSPC_CFSR_8bit, FF1..FF7 của TSPC_LFSR_8bit (và `_CMOS`), 8 T-FF của LT_RTPG_8bit |
| `cells/TSPC_DFF_S_OPT/TSPC_DFF_S_OPT.scs`, `layout/gds/TSPC_DFF_S_OPT.gds`, `layout/cdl/TSPC_DFF_S_OPT.cdl` | bản tối ưu tpd của TSPC_DFF_S (commit `eb113b4`): M9, MSP 0,98; M7, M8 0,29; MN 0,36 µm; layout rộng 9,45 µm (chân Q dời sang x 7,88–9,05 µm). GDS xuất từ `TV2_TSPC` bằng `strmout`, CDL từ `assura/` của TV2 | `D CLK SET Q QB VDD GND` | từ 12/12/2026: FF0 của TSPC_LFSR_8bit (nạp seed 0x01) |
| `cells/TSPC_DFF_S/TSPC_DFF_S.scs` | TSPC DFF kích cạnh lên, Set bất đồng bộ (SET = 1 → Q = 1), 15T có 2 keeper | `D CLK SET Q QB VDD GND` | FF0 của các LFSR TSPC đến 11/12/2026 (bản cũ, lưu ngoài repo) |

Quy tắc của TV2 được giữ: chỉ nhả `SET` khi `CLK = 0` (testbench của TV4 nhả RST/SET ở 0,5T, trước cạnh clock đầu tiên ở T); `QB` là nút động bên trong, để hở, không nối tải.

Layout (thêm 22/11/2026), từ commit `ac228bf` ("Week 3 - summary"), thư mục `Nguyen_Phuoc_An/Tuan3/layout/`:

| File | Nội dung | TV4 dùng để |
|---|---|---|
| `layout/gds/TV2_TSPC.gds` | GDS hai cell `TSPC_DFF_S` (8,00 × 2,76 µm) và `TSPC_DFF_R` (8,68 × 2,76 µm), cao 2,76 µm như khuôn TV3 | Đặt vào dải `TSPC_LFSR_8bit` (`scripts/layout/build_layout.py`) |
| `layout/cdl/TSPC_DFF_S.cdl`, `TSPC_DFF_R.cdl` | Netlist LVS của TV2 | Ghép vào `layout/cdl/TSPC_LFSR_8bit.cdl` |
| `layout/rcx/TSPC_DFF_S_rcx.scs`, `TSPC_DFF_R_rcx.scs` | Netlist trích RC của từng cell (TV2) | Đối chiếu; testbench hậu layout của TV4 dùng RCX của cả dải |

Netlist cell trong `cells/` ở `ac228bf` giống hệt `25fc686`. Cell TV2 chỉ có pad Metal1 ở chân D, SET, RST; TV4 nối các chân này ở mức dải (không sửa cell), xem [docs/5_layout.md](../../../../docs/5_layout.md).

Không sửa các file này. Khi TV2 cập nhật: chép lại đè rồi chạy lại mô phỏng.

