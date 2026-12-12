# Nguồn các file của TV3 trong thư mục này

Bản sao **chỉ đọc** từ repo nhóm `nguyenphilanh3706-a11y/VLSI-8-BIT-TSPC-LFSR-BIST`, branch `cell/XOR-CFSR-LOGIC(3)`, commit `435f6f0` (21/11/2026, "Thêm bản tối ưu CFSR_FB_OPT, cell AOI21_X1, XNOR2_X1 và XOR2_X1 nén"; đang chờ gộp vào `main` qua PR #2), thư mục `Vo_Minh_Tam/`. Giữ nguyên đường dẫn như trong repo của TV3.

| File | Nội dung | TV4 dùng để |
|---|---|---|
| `cells/INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, XOR2_X1, XOR2_TG6` (+ `XOR2_TG`, TV4 không dùng) | Cổng cơ bản, nguồn `VDD GND` | Ghép LFSR, AND2, MUX, flip-flop tạm |
| `cells/AOI21_X1, XNOR2_X1` | Cổng thêm cho bản tối ưu (`cells.scs` của TV3 đã include) | Bên trong CFSR_FB_OPT |
| `blocks/XORTAP8.scs` | `XORTAP8` (2 × XOR2_TG6 + 1 × XOR2_X1, 24T) và `XORTAP8_CMOS` (3 × XOR2_X1, 36T, đối chứng): FB = Q0 ^ Q5 ^ Q6 ^ Q7 | Mạng hồi tiếp của MS/TSPC_LFSR_8bit (XORTAP8), TSPC_LFSR_8bit_CMOS (XORTAP8_CMOS) |
| `blocks/CFSR_FB_O16.scs`, `layout/gds|cdl/*_O16.*` | V34 = `CFSR_FB_O16` 35T (thư viện `TV3_L4`, commit `6ce0f07`; netlist từ `b37e1ef`, rút gọn bỏ as/ad, đổi thứ tự chân theo symbol), 6 cell lá O16 (GDS xuất bằng `strmout`, CDL của TV3) | **TSPC_CFSR_8bit** (256 trạng thái) từ 12/12/2026 |
| `blocks/CFSR_FB_OPT3.scs` | `CFSR_FB_OPT3` 36T (commit `9e64f25`), bản tối ưu theo tải thật của CFSR_FB_OPT (cùng hàm) | TSPC_CFSR_8bit 04/12–11/12/2026; nay ở `TSPC_CFSR_8bit_OPT3` (so sánh) |
| `cells/NOR3_LP30, AOI21_LP, XNOR2_TG6, XOR2_TG6B` (+ `NOR3_LP`, `XNOR2_TG`, `blocks/CFSR_FB_OPT2.scs`, TV4 không dùng) | Cổng của bản tối ưu OPT3 (`9e64f25`) | Bên trong CFSR_FB_OPT3 |
| `blocks/CFSR_FB_OPT.scs` | `CFSR_FB_OPT` 42T, bản tối ưu của CFSR_FB (cùng hàm) | TSPC_CFSR_8bit tới 03/12/2026; giữ để so sánh |
| `blocks/CFSR_FB.scs` | `CFSR_FB` 56T và `CFSR_FB_CMOS` 74T, TV3 giữ để so sánh | Chỉ để đối chiếu số liệu cũ |
| `layout/gds/XOR2_TG6.gds, XOR2_X1.gds` | Layout cell của TV3 | Đặt trong hai dải LFSR 8 bit |
| `layout/gds/AOI21_X1.gds, XNOR2_X1.gds` | Layout cell của TV3 | Dự phòng cho layout TSPC_CFSR_8bit |
| `layout/rcx/CFSR_FB_rcx.scs, CFSR_FB_OPT_rcx.scs, CFSR_FB_CMOS_rcx.scs` | Netlist sau layout (Assura RCX, R + C) của 3 khối hồi tiếp CFSR | So sánh 3 khối trong thanh ghi TSPC ([docs/4_ket_qua.md](../../docs/4_ket_qua.md) mục 4.3) |
| `layout/gds/CFSR_FB_OPT3.gds, NOR3_LP30.gds, AOI21_LP.gds, XNOR2_TG6.gds, XOR2_TG6B.gds`, `layout/cdl/CFSR_FB_OPT3.cdl` | Layout và CDL của TV3 (`9e64f25`) | Trích RCX cho CFSR_FB_OPT3 |
| `layout/rcx/CFSR_FB_OPT3_rcx.scs` | Netlist RCX chính thức của TV3 (`Vo_Minh_Tam/layout/rcx/CFSR_FB_OPT3_rcx.scs`, commit `7765c29`, 06/12/2026): khối P&R, 36 MOS, 187 R, 193 C. TV4 chỉ đổi tên subckt thành `CFSR_FB_OPT3_RCX` và thêm vỏ bọc `CFSR_FB_OPT3` cùng thứ tự chân với netlist schematic. Bản TV4 tự trích trước đó (251 R, 212 C) còn trong lịch sử git | So sánh OPT3 trong thanh ghi TSPC (mục 4.3.2) |

Không sửa các file này. Khi TV3 cập nhật repo: chép lại đè thư mục này rồi chạy lại mô phỏng Spectre.

Lịch sử đồng bộ:
- **19/11/2026**, `86e42ee`: chân nguồn `VSS` → `GND`; `TSPC_LFSR_8bit_TG` đổi thành `TSPC_LFSR_8bit_CMOS`.
- **22/11/2026**, `435f6f0`: thêm AOI21_X1, XNOR2_X1, CFSR_FB_OPT; `TSPC_CFSR_8bit` chuyển từ CFSR_FB (56T) sang CFSR_FB_OPT (42T). Các cell còn lại giống hệt `86e42ee`. Bỏ `check.awk`, `lfsr_model.awk` vì branch của TV3 không còn hai file này.
- **22/11/2026**, `195bacb` ("Hoàn thiện tài liệu và Chương 3 của TV3"): TV3 thêm thư viện Virtuoso, testbench vòng kín, ảnh, báo cáo. Các file netlist và GDS ở đây **giống hệt** `435f6f0` (đã so bằng `git diff`). Lấy thêm 3 netlist RCX của khối hồi tiếp vào `layout/rcx/`.
- **04/12/2026**, `9e64f25`: thêm CFSR_FB_OPT3 (36T) và các cell NOR3_LP30, AOI21_LP, XNOR2_TG6, XOR2_TG6B (kèm NOR3_LP, XNOR2_TG, CFSR_FB_OPT2 vì `cells.scs` của TV3 include); `TSPC_CFSR_8bit` chuyển từ CFSR_FB_OPT (42T) sang CFSR_FB_OPT3. `XORTAP8.scs`, `CFSR_FB.scs` chỉ thêm biến thể đối chứng ở cuối file, các mạch cũ không đổi.
- **06/12/2026**, `7765c29`: TV3 đưa netlist RCX chính thức của CFSR_FB_OPT3 (187 R, 193 C); TV4 thay bản tự trích bằng bản này và chạy lại 3 testbench + quét f_max NN/SS: số liệu không đổi ở độ chính xác của bảng. TV3 không đổi netlist, GDS của cell.
- **12/12/2026**, `6ce0f07` (TV3_L4): `TSPC_CFSR_8bit` chuyển sang V34 (`CFSR_FB_O16`) cùng `TSPC_DFF_R_OPT` của TV2, đồng bộ với TV3, TV5. Bản OPT3 giữ tên `TSPC_CFSR_8bit_OPT3` để so sánh.
