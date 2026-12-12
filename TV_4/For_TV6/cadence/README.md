# Thư viện Virtuoso của TV4

Hai thư viện OpenAccess (Virtuoso IC6.1.5, gpdk090) lấy từ máy ảo Cadence (thư viện `tv4` cập nhật 12/12/2026). Đã bỏ file khóa `*.cdslck`. Đã thử mở ở một thư mục mới bằng `cds.lib` dưới đây: mọi cellview mở được.

| Thư viện | Nội dung | Kích thước |
|---|---|---|
| `tv4/` | 49 cell schematic + symbol, 16 testbench schematic, view config `post`/`rcx` và `av_extracted` của các dải (64 cell) | ~7 MB |
| `tv4_lay/` | layout bốn dải `TSPC_LFSR_8bit`, `MS_LFSR_8bit`, `TSPC_CFSR_8bit`, `LT_RTPG_8bit` và các cell con (20 cell) | ~0,5 MB |

## Mở thư viện

1. `cds.lib` của bạn phải có sẵn `DEFINE gpdk090 ...` (đường dẫn PDK trên máy bạn).
2. Thêm một dòng vào `cds.lib` đó (đổi `<duong_dan>` thành chỗ bạn clone repo):

   ```text
   SOFTINCLUDE <duong_dan>/Huynh_Anh_Tuan/For_TV6/cadence/cds.lib
   ```

   File [`cds.lib`](cds.lib) ở đây chỉ có `DEFINE tv4 ./tv4` và `DEFINE tv4_lay ./tv4_lay`. Đường dẫn tương đối được tính theo vị trí của chính file này, nên không cần sửa.
3. Mở Virtuoso, vào *Library Manager*, sẽ thấy `tv4` và `tv4_lay`.

Muốn dùng khối của TV4 trong mạch của mình (ví dụ TV5/TV6 ghép BIST): *Create → Instance*, Library `tv4`, Cell `LT_RTPG_8bit` (hoặc `TSPC_LFSR_8bit`, `TSPC_CFSR_8bit`), View `symbol`. Chân và quy tắc reset/clock: [HUONG_DAN_TV4.md](../../HUONG_DAN_TV4.md).

## Thư viện `tv4`

| Nhóm | Cell | Ghi chú |
|---|---|---|
| Khối của TV4 | `TSPC_LFSR_8bit`, `TSPC_LFSR_8bit_CMOS`, `TSPC_CFSR_8bit`, `MS_LFSR_8bit`, `LT_RTPG_8bit`; `MS_LFSR_8bit_ck` (inverter tạo CLKB lấy nguồn VDDCK), `TSPC_CFSR_8bit_OPT3/_CMOS/_FB/_OPT` (thanh ghi 8 TSPC_DFF_R, so sánh khối hồi tiếp) | khối chính, symbol hình chữ nhật; `TSPC_LFSR_8bit`, `TSPC_CFSR_8bit`, `MS_LFSR_8bit`, `LT_RTPG_8bit` có thêm view `av_extracted` (sau layout) |
| Cell của TV4 | `AND2_T`, `MUX2_N`, `INV_CLK`, `DFF_MS` (lớp chuyển đổi), `DFF_MS_TMP`, `DFF_TSPC_TMP` (flip-flop tạm) | cổng dùng ký hiệu logic chuẩn; `DFF_MS_TMP`, `DFF_TSPC_TMP` không còn dùng |
| **Bản sao** cell TV1 | `MS_DFF_SetReset`, `TV1_NOR`, `TV1_TG`, `TV1_INV_QB` | vẽ từ netlist xuất từ thư viện của TV1 (`depend/tv1/`); **bản gốc là của TV1** |
| Testbench | `tb_TSPC_LFSR_8bit`, `tb_TSPC_LFSR_8bit_CMOS`, `tb_TSPC_CFSR_8bit`, `tb_MS_LFSR_8bit`, `tb_MS_LFSR_ck`, `tb_LT_RTPG_8bit`, `tb_LT_RTPG_clk2`, `tb_TSPC_LFSR_slew`, `tb_MS_LFSR_slew`, `tb_cmp_CFSR_CMOS/_FB/_OPT/_OPT3`; `tb_DO_TRE_LFSR`, `tb_DO_TRE_CFSR`, `tb_DO_TRE_LT` (đo trễ theo chuẩn nhóm, xem `Delay_Q/`) | đo bằng ADE L, khớp golden model 301/301 (`docs/3_mo_phong.md` trong repo TV4); view config `post` (sau layout), `rcx` (khối hồi tiếp TV3 sau layout) |
| **Bản sao** cell TV2 | `TSPC_DFF_S_OPT`, `TSPC_DFF_R_OPT` (đang dùng), `TSPC_DFF_S`, `TSPC_DFF_R` (bản gốc, thanh ghi so sánh khối hồi tiếp) | chép nguyên schematic + symbol từ thư viện `TV2_TSPC` của TV2; **bản gốc là của TV2** |
| **Bản sao** cell TV3 | `INV_X1`, `NAND2_X1`, `NOR2_X1`, `NOR3_X1`, `AOI21_X1`, `XNOR2_X1`, `XOR2_X1`, `XOR2_TG6`, `XORTAP8`, `XORTAP8_CMOS`, `ZERO7`, `CFSR_FB_CMOS`, `CFSR_FB`, `CFSR_FB_OPT`, `CFSR_FB_OPT3`, `CFSR_FB_O16` (V34, + `DPL_XOR_O16`, `INV_O16`, `XOR2_5T_O16`, `NAND3_O16`, `OAI21_O16`, `XOR2_C2TG_NOINV_O16`; + `NOR3_LP30`, `AOI21_LP`, `XNOR2_TG6`, `XOR2_TG6B`) | chép nguyên schematic + symbol từ thư viện `TV3_CELLS` của TV3 (đổi tham chiếu sang `tv4`); **bản gốc là của TV3** |

Schematic và symbol của TV4 (và bản sao cell TV1) được vẽ tự động từ netlist Spectre bằng `scripts/cadence/ve_dep/` (thư mục `Huynh_Anh_Tuan` của repo) (sinh SKILL `ve_dep.il`): cổng logic dùng ký hiệu chuẩn (INV, AND, NOR, TG, MUX), khối dùng hình chữ nhật có tam giác clock; dây đi theo hàng và kênh, đủ dây nguồn, tín hiệu, chân vào/ra. Kiểm tra 07/12/2026: 15 cell của TV4 và 3 testbench schCheck 0 lỗi 0 cảnh báo; netlist xuất từ Virtuoso của mọi cell khớp netlist gốc (so đồ thị bằng `netcmp.py`); testbench giữ nguyên nguồn, tham số và tên net. Cell của TV2, TV3 chép nguyên từ thư viện của hai bạn (XORTAP8, ZERO7 có sẵn 3 và 2 cảnh báo trong bản gốc của TV3). Netlist là nguồn chính: khi sửa mạch thì sửa netlist rồi chạy lại `ve_dep`, không sửa tay trong thư viện này.

Ảnh của thư viện: [docs/2_thiet_ke_mach.md](../../docs/2_thiet_ke_mach.md) mục 2.6.

## Thư viện `tv4_lay`

Layout **nhập từ GDS** (`layout/gds/*.gds`, sinh bằng `scripts/layout/build_layout.py` và `build_layout_2.py`) bằng lệnh:

```bash
strmin -library tv4_lay -strmFile layout/gds/TSPC_LFSR_8bit.gds -attachTechFileOfLib gpdk090 -topCell TSPC_LFSR_8bit
```

Thư viện chỉ có view `layout`, không có schematic đi kèm. LVS so với netlist CDL trong `layout/cdl/` bằng `scripts/layout/assura.sh`. Cell `TSPC_DFF_S_OPT`, `TSPC_DFF_R_OPT` (và bản gốc `TSPC_DFF_S`, `TSPC_DFF_R`) trong thư viện này là layout của TV2 (GDS `depend/tv2/layout/gds/`); `XOR2_TG6`, `XOR2_X1`, `XOR2_TG6B`, `XNOR2_TG6`, `NOR3_LP30`, `AOI21_LP`, `NAND2_X1`, `INV_X1` là layout của TV3; `TV1_NOR`, `TV1_TG`, `TV1_INV_QB`, `TV1_FILL2` là cell con trong layout flip-flop của TV1 (GDS `depend/tv1/layout/gds/TV1_cells.gds`, commit TV1 `2d9711a`).

| Cell | Nội dung |
|---|---|
| `TSPC_LFSR_8bit` | dải TSPC: TSPC_DFF_S_OPT + 7 TSPC_DFF_R_OPT (TV2) + 2 XOR2_TG6 + XOR2_X1 (TV3), 82,08 × 2,76 µm (12/12/2026) |
| `MS_LFSR_8bit` | dải MS: INV_CLK + 8 flip-flop MS_DFF_SetReset của TV1 (mỗi cái 4 TV1_NOR + 4 TV1_TG + TV1_INV_QB, TG kẹp giữa hai TV1_FILL2) + 2 XOR2_TG6 + XOR2_X1, 176,04 × 2,76 µm (06/12/2026) |
| `TSPC_CFSR_8bit` | dải CFSR: 8 TSPC_DFF_R_OPT (TV2) + khối V34 trải phẳng (7 cell lá O16 của TV3), 88,02 × 2,76 µm (12/12/2026) |
| `LT_RTPG_8bit` | dải LT-RTPG: 8 khối (TSPC_DFF_R_OPT của TV2 + XOR2_X1, NAND2_X1, INV_X1 của TV3), 171,72 × 2,76 µm (12/12/2026) |
| `TSPC_DFF_S_OPT`, `TSPC_DFF_R_OPT`, `TV1_*`, `INV_CLK`, các cell TV3 ở trên | cell con (`DFF_MS_TMP` còn trong thư viện, không dùng) |

Mở layout thấy cả nội dung cell con: *Options → Display*, đặt *Stop level* = 20 (hoặc bấm Shift+F).
