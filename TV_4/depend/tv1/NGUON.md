# Nguồn các file của TV1 trong thư mục này

Bản sao từ repo nhóm `nguyenphilanh3706-a11y/VLSI-8-BIT-TSPC-LFSR-BIST` (Lê Thành Tài, thư viện Virtuoso `VLSI_TV1`): netlist từ branch `cell/MS_DFF(1)` commit `fa999e9` (23/11/2026), thân pMOS của NOR theo commit `069a482` (05/12/2026), layout từ commit `2d9711a` (06/12/2026, vẽ lại theo khung cao 2,76 µm).

| File | Cell | Chân | TV4 dùng để |
|---|---|---|---|
| `cells/MS_DFF_SetReset/MS_DFF_SetReset.scs` | D flip-flop master-slave cổng truyền, kích cạnh lên, SET/RESET bất đồng bộ tích cực cao; 26T = 4 NOR2 (16T) + 4 TG (8T) + 1 inverter ra Q_bar (2T) | `D CLK CLKB SET RESET Q Q_bar VDD GND` | 8 flip-flop của `MS_LFSR_8bit` (qua lớp `cells/DFF_MS`) |
| `cells/cells.scs` | file include do TV4 thêm | | |
| `layout/gds/TV1_cells.gds` | cell con trong layout của TV1: `TV1_NOR` (2,70 µm), `TV1_TG` (1,08 µm), `TV1_INV_QB` (1,08 µm), `TV1_FILL1/2/4`; cao 2,76 µm | như netlist | xếp 8 flip-flop trong dải layout `MS_LFSR_8bit` |
| `layout/cdl/TV1_cells.cdl` | netlist CDL của 3 cell con trên (cho LVS) | | LVS dải `MS_LFSR_8bit` |

Cách lấy netlist: schematic `VLSI_TV1/MS_DFF_SetReset` trong máy ảo Cadence, xuất bằng OCEAN `createNetlist` (24/11/2026). Schematic của TV1 gọi cell con từ thư viện tên `24119080`, nên TV4 khai thêm thư viện này (cùng nội dung `VLSI_TV1`) trong `cds.lib` để netlist. Chỉ đổi tên cell con (`NOR`, `TG`, `INV_QB` → `TV1_NOR`, `TV1_TG`, `TV1_INV_QB`) để không trùng tên với cell khác và bỏ `m=(1)*(1)`; kích thước, nối dây và `as/ad/ps/pd` giữ nguyên.

Kích thước: NOR2 pMOS 960n/100n, nMOS 240n/100n; TG pMOS và nMOS 120n/100n; inverter Q_bar 480n/240n. CLKB lấy từ inverter ngoài cell (khối `MS_LFSR_8bit` dùng một `INV_CLK` chung cho 8 flip-flop).

Thân (bulk) pMOS `PM1` của cell `NOR` nối VDD theo schematic TV1 đã sửa (commit `069a482`).

Layout (commit `2d9711a`, file gốc `VLSI_TV1_layout/gds/24119080_cells.gds`): TV1 đặt-đi dây khối `MS_DFF_SetReset` bằng Encounter thành 2 hàng (core 49,68 µm², cả khối 99,19 µm²), nên không xếp thẳng vào một hàng cùng XOR của TV3 được. TV4 lấy các cell con `NOR`, `TG`, `INV_QB`, `FILL1/2/4` (cùng khung 2,76 µm, ray GND/VDD như TV3), đổi tên thành `TV1_*` và tự xếp, đi dây 8 flip-flop trong một hàng (`scripts/layout/build_layout_2.py`, hàm `ms`). Hình vẽ và kích thước cell giữ nguyên; DRC/LVS của từng cell do TV1 chạy, TV4 chạy lại cho cả dải.
