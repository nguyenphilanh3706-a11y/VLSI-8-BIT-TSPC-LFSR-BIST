# KẾT QUẢ TUẦN 3: LAYOUT VÀ MÔ PHỎNG SAU LAYOUT KHỐI BILBO 8 BIT

**Phân hệ:** BILBO & MISR (`QUOC_ANH_BILBO`), Thành viên 5 — Lê Công Quốc Anh
**Công nghệ:** gpdk090, VDD 1,2 V. Cadence Virtuoso IC 6.1.5, Encounter (EDI 13.1), Assura 4.1 (DRC, LVS, RCX).
**Ngày chạy:** 04/12/2026

## 1. Kết quả chính

Các khối ghép được đặt và đi dây bằng Encounter từ các cell lá trong `QUOC_ANH_BILBO`, cùng cấu hình P&R với khối CFSR của TV3. Mật độ lõi là 0,9, lề 1,4 µm, vòng nguồn Metal2/Metal3 rộng 0,3 µm và ray nguồn tên VDD/GND. GDS sau P&R được nhập lại vào thư viện thành view `layout`. Mọi instance trong view đó (cell lá, filler, via) đều trỏ về chính thư viện `QUOC_ANH_BILBO`. DRC, LVS và RCX được chạy lại trên view `layout` này.

Bảng 1. Kết quả layout các khối

| Cell | Thành phần | Transistor | Tổng diện tích cell (µm²) | Khung layout (µm) | Diện tích khung (µm²) | DRC | LVS | RCX (R / C) |
|---|---|---|---|---|---|---|---|---|
| `BILBO_Mux_Logic` | NAND2, INV, NOR2, XOR2 | 22 | 25,34 | 13,05 × 5,61 | 73,2 | 0 lỗi | Match | 100 / 104 |
| `BILBO_CELL` | `BILBO_Mux_Logic` + `TSPC_DFF_R` | 37 | 49,93 | 12,90 × 8,37 | 108,0 | 0 lỗi | Match | 160 / 163 |
| `BILBO_8BIT` | 8 `BILBO_CELL` + 3 `XOR2_X1` (hồi tiếp) | 332 | 439,66 | 24,98 × 24,93 | 622,6 | 0 lỗi | Match | 1519 / 1528 |
| `TSPC_DFF_R` (bản trong `QUOC_ANH_BILBO`) | cell lá | 15 | 24,59 | 8,91 × 2,76 | 24,6 | 0 lỗi | Match | 51 / 57 |

Ghi chú về Bảng 1:
- DRC dùng bộ luật `gpdk090/assura/drc.rul` (6800 luật). "0 lỗi" nghĩa là không luật nào bị vi phạm.
- LVS so layout với CDL xuất từ schematic của Quốc Anh (`netlist/*.cdl`).
- Cột RCX là số điện trở và tụ ký sinh trong view `av_extracted`.
- Khung layout lấy theo kích thước die của Encounter. Phần chênh so với tổng diện tích cell là lề, vòng nguồn và filler.
- Báo cáo của Encounter: 0 vi phạm hình học, 0 chồng lấn, kết nối không có lỗi (`pnr/*_geom.txt`, `pnr/*_conn.txt`).

Thư viện `QUOC_ANH_BILBO` hiện có các view sau:
- `BILBO_Mux_Logic`, `BILBO_CELL`, `BILBO_8BIT`: `schematic`, `symbol`, `layout`, `av_extracted`.
- `TSPC_DFF_R`, `INV_X1`, `NAND2_X1`, `NOR2_X1`, `XOR2_X1`: `layout`, `av_extracted`.
- `FILL1`, `FILL2`, `FILL4`, `FILL8`: chép từ `TV3_CELLS`.
- `M2_M1_HV`, `<khối>_VIA0`, …: cell via do Encounter sinh ra.

## 2. Hình minh chứng

Mỗi hình gồm cửa sổ Virtuoso Layout Suite (mở chỉ đọc, hiện đủ phân cấp) và terminal in kết quả Assura của chính cell đó. Terminal in ba thứ: số luật vi phạm trong file `.err`, số luật đã kiểm và bảng LVS từ file `.csm`.

![Hình 1. Layout BILBO_Mux_Logic, DRC 0 lỗi, LVS Match](anh/BILBO_Mux_Logic_layout_drc_lvs.png)

![Hình 2. Layout BILBO_CELL, DRC 0 lỗi, LVS Match](anh/BILBO_CELL_layout_drc_lvs.png)

![Hình 3. Layout BILBO_8BIT, DRC 0 lỗi, LVS Match](anh/BILBO_8BIT_layout_drc_lvs.png)

![Hình 4. Layout TSPC_DFF_R sau khi canh theo lưới cột 0,27 µm, DRC 0 lỗi, LVS Match](anh/TSPC_DFF_R_layout_drc_lvs.png)

![Hình 5. View av_extracted của BILBO_CELL](anh/BILBO_CELL_av_extracted.png)

![Hình 6. View av_extracted của BILBO_8BIT](anh/BILBO_8BIT_av_extracted.png)

## 3. Chỉnh sửa layout của bản `TSPC_DFF_R` trong `QUOC_ANH_BILBO`

Layout gốc của TV2 rộng 8,68 µm. Số này không phải bội của bước cột 0,27 µm mà Encounter và các cell của TV3 dùng. Vì vậy bản `TSPC_DFF_R` trong thư viện của Quốc Anh được chỉnh bốn điểm dưới đây. Cả bốn chỉ đổi hình học, không đổi transistor hay kích thước W/L. Sau mỗi lần chỉnh, cell được chạy lại DRC (0 lỗi) và LVS (Match). Cell gốc của TV2 trong thư viện `TV2_TSPC` không bị đụng tới.

Bảng 2. Các chỉnh sửa trên `TSPC_DFF_R` và lý do

| # | Chỉnh sửa | Lỗi gặp khi chưa chỉnh |
|---|---|---|
| 1 | Nới bề rộng từ 8,68 lên 8,91 µm (33 cột): kéo dài ray Metal1, vùng tap (Oxide, Nimp, Pimp), Nwell và prBoundary | Encounter chỉ đặt được cell có bề rộng là bội của 0,27 µm |
| 2 | Đặt lại contact trên hai ray nguồn theo lưới cột, tâm tại x = 0,27(k + 1), mỗi ray 32 contact, giống các cell của TV3 | Hai hàng cell dùng chung ray nhưng contact không trùng lưới, gây CONT.W.1 và CONT.SP.1 (10 và 12 lỗi ở `BILBO_CELL`) |
| 3 | Nối dài pin Metal1 của D và RST lên đến y = 1,95 µm | Hai thanh Metal2 nội bộ (CLK và một nút trong) che cả D và RST, router không đặt được via và làm chập D với RST (LVS sai, METAL1.SP.1.1, METAL2.SP.1.1) |
| 4 | Đặt đáy Nwell ở y = 1,38 µm thay vì 1,32 µm, cho khớp các cell TV3 | Khe Nwell cao 0,06 µm giữa DFF và filler gây NW.SP.1 ở `BILBO_8BIT` |

Thứ tự chân trong CDL lấy theo schematic của từng cell, không theo symbol. Lần chạy đầu lấy theo symbol nên LVS của `BILBO_Mux_Logic` báo sai, dù layout đúng.

## 4. Mô phỏng trước và sau layout (ADE L)

`BILBO_8BIT` được mô phỏng trong ADE L ở corner NN, chạy tran 0–42 ns với maxstep 10 ps. Mỗi testbench chạy hai lần:
- Trước layout: view `schematic`.
- Sau layout: view config `post`. View này gán `BILBO_8BIT` sang `av_extracted`, gồm 1519 R và 1528 C ký sinh. Netlist sau layout có đủ 3047 phần tử R/C này.

Bảng 3 so sánh hai lần chạy.

Cách kiểm từng chu kỳ:
- Tại mỗi cạnh lên của CLK (2, 4, …, 40 ns), hàm `bbCheck` tính Q mong đợi theo mô hình: Qi⁺ = (Di·C0) ⊕ ¬(Si + C1), với S0 = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7 và Si = Q(i−1). Khi RST = 1 thì Q = 0. C1, C0 và RST được đọc 50 ps trước cạnh CLK.
- Q mong đợi được so với Q đo 1,8 ns sau cạnh, ở ngưỡng VDD/2.
- Bảng từng chu kỳ được in ra CIW và lưu trong `mo_phong/log/`.

Testbench:
- `tb_BILBO_8BIT` là testbench gốc của Quốc Anh, giữ nguyên.
  - Nguồn C0 (V3) đặt `per = 20`, tức 20 s chứ không phải 20 ns. Vì vậy C0 chỉ lên 1 trong 10–20 ns.
  - Mạch chạy Reset (0–10 ns), Normal (10–20 ns), rồi Scan đến hết (20–42 ns). Chế độ Test (MISR) không được chạy.
- `tb_BILBO_8BIT_4CD` là bản chép, chỉ sửa V3 thành `per = 20n`. Bản này chạy đủ bốn chế độ:
  - Reset (C1C0 = 10): 0–10 ns
  - Normal (11): 10–20 ns
  - Scan (00): 20–30 ns
  - Test (01): 30–40 ns

Bảng 3. Kết quả mô phỏng `BILBO_8BIT`, NN, VDD 1,2 V, CLK 500 MHz

| Testbench | View | Chu kỳ đúng | Trễ CLK→Q lớn nhất (ps) | Công suất TB (µW) | Năng lượng / chu kỳ (fJ) |
|---|---|---|---|---|---|
| `tb_BILBO_8BIT_4CD` | schematic | 20/20 | 50,9 | 38,1 | 76,3 |
| `tb_BILBO_8BIT_4CD` | av_extracted | 20/20 | 75,7 | 53,0 | 106,0 |
| `tb_BILBO_8BIT` (gốc) | schematic | 20/20 | 51,1 | 40,3 | 80,6 |
| `tb_BILBO_8BIT` (gốc) | av_extracted | 20/20 | 75,9 | 56,4 | 112,8 |

Ghi chú về Bảng 3:
- Trễ CLK→Q tính từ lúc CLK cắt VDD/2 đi lên đến lúc Qi cắt VDD/2. Giá trị trong bảng là lớn nhất trên mọi lần Q0..Q7 đổi mức sau 4,5 ns, tức sau khi hết reset.
- Công suất là −1,2 V × dòng trung bình qua nguồn V0 (VDD của `BILBO_8BIT`), lấy trên toàn khoảng 0–42 ns. Năng lượng mỗi chu kỳ bằng công suất × 2 ns.

Nhận xét:
- Sau layout, mạch vẫn đúng 20/20 chu kỳ ở cả hai testbench. Trong chế độ Test, chuỗi Q[7:0] là 00101010 → 00000000 → 01010101 → 11111111 → 10101011, khớp mô hình MISR.
- Ký sinh làm trễ CLK→Q tăng khoảng 49 % (50,9 → 75,7 ps) và công suất tăng khoảng 39 % (38,1 → 53,0 µW). Trễ vẫn rất nhỏ so với chu kỳ 2 ns.
- Testbench gốc cho cùng kết luận. Công suất của nó cao hơn một chút vì giai đoạn 30–40 ns chạy Scan, với nhiều bit đổi mức hơn.

Trước khi chạy, schematic `BILBO_8BIT` đã được Check and Save lại. Bản lưu cuối của Quốc Anh (25/11, 15:53) chưa được trích kết nối lại, nên ADE báo lỗi OSSHNL-109. Lần Check and Save này:
- schCheck báo 0 lỗi, 0 cảnh báo.
- Kết nối của mọi instance trước và sau khi trích lại giống hệt nhau.

![Hình 7. ADE L và ViVA, tb_BILBO_8BIT_4CD trước layout (schematic), 20/20 chu kỳ](anh/ade_l/tb_BILBO_8BIT_4CD_NN.png)

![Hình 8. ADE L và ViVA, tb_BILBO_8BIT_4CD sau layout (av_extracted), 20/20 chu kỳ](anh/ade_l/tb_BILBO_8BIT_4CD_NN_post.png)

![Hình 9. ADE L và ViVA, tb_BILBO_8BIT gốc trước layout](anh/ade_l/tb_BILBO_8BIT_NN.png)

![Hình 10. ADE L và ViVA, tb_BILBO_8BIT gốc sau layout](anh/ade_l/tb_BILBO_8BIT_NN_post.png)

Mỗi hình gồm hai cửa sổ:
- ADE L, có cột Outputs.
- ViVA, có các strip CLK, RST, C1, C0, Q0..Q7 và Q[7:0] ở dạng thập phân.

Cách chạy lại trong Virtuoso:
1. Trong CIW, chạy `load("THUC_HANH_week3_layout/mo_phong/tb_bilbo.il")`.
2. Chạy `bbAde("tb_BILBO_8BIT_4CD" "NN")` cho trước layout, hoặc `bbAde("tb_BILBO_8BIT_4CD" "NN" t)` cho sau layout.
3. Trong cửa sổ ADE vừa mở, bấm Run.

Có thể mở lại các state đã lưu (`ade_NN`, `ade_NN_post`) qua Session → Load State. Cột Outputs gọi các hàm trong `tb_bilbo.il`, nên phải nạp file này trước khi bấm Run.

## 5. Cách mở và kiểm tra lại

```
cd QUOC_ANH_BILBO_backup/QUOC_ANH_BILBO_backup && virtuoso &
```

1. Mở Library Manager, chọn `QUOC_ANH_BILBO`, rồi chọn `BILBO_8BIT` (hoặc `BILBO_CELL`, `BILBO_Mux_Logic`) với view `layout` hay `av_extracted`.
2. `cds.lib` phải khai báo `gpdk090`, `QUOC_ANH_BILBO` và `TV3_CELLS`, vì schematic `BILBO_Mux_Logic` dùng `TV3_CELLS/INV_X1`. Để mở view `av_extracted` cần thêm `analogLib`.
3. Chạy lại DRC và LVS: dùng Assura, menu Assura → Run DRC / Run LVS, bộ luật `gpdk090/assura`. Với LVS, đặt netlist schematic là file `netlist/<khối>.cdl`.

## 6. Thư mục

| Thư mục / file | Nội dung |
|---|---|
| `anh/` | ảnh chụp từ Virtuoso (Hình 1 đến 6); `anh/ade_l/`: ADE L và ViVA (Hình 7 đến 10) |
| `mo_phong/` | `tb_bilbo.il` (phiên ADE L, hàm kiểm từng chu kỳ), `log/` (bảng từng chu kỳ in từ CIW và giá trị Outputs) |
| `assura/` | báo cáo Assura từng cell: DRC (`.drc.err`, `.drc.sum`), LVS (`.lvs.csm`), RCX (`.rcx.log`) |
| `gds/` | GDS sau P&R của ba khối; `QUOC_ANH_BILBO.gds` là GDS các cell lá |
| `netlist/` | CDL (cho LVS) và Verilog phẳng xuống cell lá (đầu vào Encounter) |
| `pnr/` | báo cáo Encounter: tóm tắt, kiểm tra hình học, kiểm tra kết nối |

## 7. Còn lại

- Mô phỏng sau layout ở corner SS và FF. Hiện mới chạy NN.
- Bàn giao `BILBO_8BIT` (layout, av_extracted) cho TV6 ghép hệ thống BIST.
