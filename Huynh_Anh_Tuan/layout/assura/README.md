# Kết quả Assura 4.1 (gpdk090)

Chạy bằng `scripts/layout/assura.sh` trên GDS trong `layout/gds/`, ngày 21/11/2026; dải TSPC_LFSR_8bit chạy lại ngày 22/11/2026 với layout flip-flop của TV2, dải MS_LFSR_8bit chạy lại ngày 06/12/2026 với cell con layout flip-flop của TV1.

| Cell / dải | DRC (`drc.rul`) | LVS (`extract.rul` + `compare.rul`) |
|---|---|---|
| DFF_TSPC_TMP (không còn dùng trong dải) | 0 lỗi | khớp |
| DFF_MS_TMP (không còn dùng trong dải) | 0 lỗi | khớp |
| INV_CLK | 0 lỗi | khớp |
| TSPC_LFSR_8bit (TSPC_DFF_S_OPT/R_OPT của TV2, 12/12/2026) | 0 lỗi | khớp ([`TSPC_LFSR_8bit_lvs.csm`](TSPC_LFSR_8bit_lvs.csm)) |
| MS_LFSR_8bit (TV1_NOR/TG/INV_QB của TV1, 06/12/2026) | 0 lỗi | khớp ([`MS_LFSR_8bit_lvs.csm`](MS_LFSR_8bit_lvs.csm)) |
| TSPC_CFSR_8bit (V34 của TV3 + TSPC_DFF_R_OPT của TV2, 12/12/2026) | 0 lỗi | khớp ([`TSPC_CFSR_8bit_lvs.csm`](TSPC_CFSR_8bit_lvs.csm)) |
| LT_RTPG_8bit (TSPC_DFF_R_OPT của TV2, XOR2_X1/NAND2_X1/INV_X1 của TV3, 12/12/2026) | 0 lỗi | khớp ([`LT_RTPG_8bit_lvs.csm`](LT_RTPG_8bit_lvs.csm)) |
| XOR2_TG6, XOR2_X1 (GDS của TV3, `depend/tv3/layout/gds/`) | 0 lỗi | khớp |
| TSPC_DFF_S_OPT, TSPC_DFF_R_OPT (GDS của TV2, `depend/tv2/layout/gds/`) | 0 lỗi (TV2) | khớp trong LVS của dải |
| TV1_NOR, TV1_TG, TV1_INV_QB (GDS của TV1, `depend/tv1/layout/gds/`) | 0 lỗi (TV1) | khớp trong LVS của dải |

DRC 0 lỗi nghĩa là file `<cell>.err` của Assura rỗng. LVS so layout với `layout/cdl/<cell>.cdl` (sinh từ netlist Spectre đã mô phỏng); với hai dải, Assura so theo phân cấp: từng cell lá rồi tới cell top.
