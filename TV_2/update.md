# Cập nhật TV2 (TSPC_DFF)

Chi tiết số liệu xem `TOI_UU_TPD.md`.

## 12/12/2026: layout TSPC_DFF_S_OPT, Monte Carlo, góc SS/FF

- Layout `TSPC_DFF_S_OPT`: M9 và MSP mỗi con 2 ngón 0,49 µm, đặt thành nhánh nối tiếp thứ hai chèn vào x = 5,48. Bề rộng 9,45 µm (35 × 0,27). DRC 0, LVS Match, RCX ra `av_extracted`. Chi tiết: `TOI_UU_TPD.md`.
- Monte Carlo t_pcq của `TSPC_DFF_R_OPT` trên ADE XL: 100 điểm, Process + Mismatch, mean 49,29 ps, std 2,51 ps. Ảnh `anh/monte_carlo/mc_TSPC_DFF_R_OPT.png`. gpdk090 chỉ có thống kê mismatch nên Process không tạo sai lệch.
- Setup, hold sau layout ở SS, FF (R và S): setup 50 ps (SS), 30 ps (FF); hold 30 ps (SS), 20 ps (FF). Bảng ở `KET_QUA_ADE_L.md` mục 4.
- f_max sau layout (mục 4b của `KET_QUA_ADE_L.md`, testbench mới `TB_TSPC_DFF_*_F2000M` đến `F8000M`): R 3,5 / 2,5 / 4,5 GHz, S 3,0 / 2,0 / 3,5 GHz ở NN / SS / FF.

## 11/12/2026: vẽ layout TSPC_DFF_R_OPT, mô phỏng sau layout (f823716)

- Tìm lại W của `TSPC_DFF_R_OPT` để layout vừa khung cao 2,76 µm. M9 0,60; M7, M8 0,29; MP 0,65; MN 0,44 µm. Các MOS khác giữ W gốc.
- Layout `TSPC_DFF_R_OPT` mới là bản sao của `TSPC_DFF_R`, chỉ nới khuếch tán M9, M7, M8, MP, MN và hạ Pimp xuống y = 1,41. Độ rộng 8,91 µm, chân, rail, Nwell giữ nguyên. Layout `TSPC_DFF_R` gốc không đổi.
- Assura: DRC 0 vi phạm, LVS Match, RCX ra view `av_extracted`. File trong `assura/TSPC_DFF_R_OPT.*`, ảnh `anh/drc_lvs/TSPC_DFF_R_OPT.png`.
- Mạch thử mới `TB_TSPC_DFF_R_PL`, `TB_TSPC_DFF_R_OPT_PL` (state `ade_truoc`, `ade_post`) để so trước và sau layout.

| | tpd trước layout (ps) | tpd sau layout (ps) | Lệch tpHL/tpLH sau layout |
|---|---|---|---|
| TSPC_DFF_R gốc | 49,54 | 63,10 | 4,3 % |
| TSPC_DFF_R_OPT | 46,67 | 57,95 | 1,2 % |

- Với tải CFSR_FB_OPT16: clk→Q 56,33 ps, clk→QB 40,77 ps, 34/34 trạng thái đúng. Setup 35,7 ps.
- Đã báo TV5 thay `TSPC_DFF_R_OPT` vào BILBO.
- `TSPC_DFF_S_OPT` chưa có layout (M9, MSP 0,98 µm không vừa khung).

## 11/12/2026: tối ưu tpd, đo với tải CFSR (636c131)

- Thêm cell `TSPC_DFF_R_OPT`, `TSPC_DFF_S_OPT` (W mới) và `TSPC_DFF_R_W`, `TSPC_DFF_S_W` (W theo biến). Bản gốc giữ nguyên.
- Mạch thử `TB_TSPC_DFF_*_TPD`, `TB_TSPC_DFF_*_TPD_SETUP`, `TB_TSPC_DFF_R_O16` với state `ade_goc`, `ade_toi_uu`.
- `TSPC_DFF_S_OPT`: tpd 55,90 xuống 50,28 ps, lệch tpHL/tpLH 24,1 % xuống 2,6 %.
- Chân QB đã có sẵn trong schematic, symbol, layout của R và S. QB lên xuống đủ mức nên không cần tăng tầng lái QB.
