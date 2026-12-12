# KẾT QUẢ TUẦN 3: LAYOUT VÀ MÔ PHỎNG SAU LAYOUT KHỐI BILBO 8 BIT

**Phân hệ:** BILBO & MISR (`QUOC_ANH_BILBO`), Thành viên 5: Lê Công Quốc Anh
**Công nghệ:** gpdk090, VDD 1,2 V. Cadence Virtuoso IC 6.1.5, Encounter (EDI 13.1), Assura 4.1 (DRC, LVS, RCX).
**Ngày chạy:** 11/12/2026 (khối hồi tiếp CFSR_FB_OPT16, flip-flop TSPC_DFF_R_OPT). Kết quả với DFF W gốc ở mục 5.1, bản 04/12/2026 dùng 3 cổng XOR ở mục 7.

## 1. Thay đổi so với bản 04/12

| Phần | Bản 04/12 | Bản hiện tại |
|---|---|---|
| Khối hồi tiếp S0 | 3 `XOR2_X1` nối tiếp, S0 = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7 (LFSR, 255 trạng thái) | `CFSR_FB_OPT16` của TV3 (tên mới V34, 35 transistor), S0 = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7 ⊕ NOR(Q0..Q6). Thanh ghi đi qua đủ 256 trạng thái, kể cả 00000000 |
| Flip-flop | `TSPC_DFF_R` | `TSPC_DFF_R_OPT` của TV2 (xem ghi chú bên dưới) |
| Chân khối | Encounter tự đặt | Đặt theo thứ tự: D0..D7 bên trái, Q0..Q7 bên phải (Q0 dưới cùng), CLK RST C0 C1 ở cạnh dưới |
| Nhãn chân trong layout | cao, che layout | 0,4 µm (`BILBO_Mux_Logic`, `BILBO_CELL`), 0,6 µm (`BILBO_8BIT`) |
| Corner mô phỏng | NN | NN, SS, FF, trước và sau layout |

Khối hồi tiếp:
- Lấy từ nhánh `cell/XOR-CFSR-LOGIC(3)` của TV3, commit `4969bc4`: netlist `Vo_Minh_Tam/blocks/CFSR_FB_OPT16.scs`, layout O16 trong `Vo_Minh_Tam/layout/`.
- `CFSR_FB_OPT16` gồm 7 instance của 6 cell lá: `DPL_XOR_O16`, `INV_O16`, `XOR2_5T_O16`, `NAND3_O16` (2 cái), `OAI21_O16`, `XOR2_C2TG_NOINV_O16`. Layout các cell lá chép nguyên từ TV3 vào `QUOC_ANH_BILBO`. Mỗi cell đã chạy lại DRC (0 lỗi) và LVS (Match) trong thư viện này.
- Khối cần cả Q và QB của các tầng (Q0n..Q7n), nên chân QB của 8 `BILBO_CELL` được nối ra thay cho `noConn`.

Ghi chú về flip-flop:
- `TSPC_DFF_R_OPT` lấy từ nhánh `cell/TSPC_DFF(2)` của TV2, commit `f823716` (sizing ở commit `636c131`). So với `TSPC_DFF_R`: M9 W = 0,60 µm, M7/M8 0,29 µm, MP 0,65 µm, MN 0,44 µm, các transistor khác giữ nguyên.
- Layout OPT được TV2 sửa từ bản `TSPC_DFF_R` đã canh lưới của Quốc Anh (mục 4): chỉ đổi Oxide của M9, M7, M8, MP, MN (x = 5,24 đến 8,50 µm), Pimp bắt đầu từ y = 1,41 µm thay vì 1,56 µm và một thanh Poly dài thêm. Khung 8,91 × 2,76 µm, chân và ray nguồn giữ nguyên, nên P&R không đổi kích thước khối.
- TV2 đo sau layout: tpd 57,95 ps so với 63,10 ps của bản gốc (giảm 8,2 %). Với tải là khối V34: clk→Q 56,33 ps.
- Cell được chép nguyên (layout, schematic, symbol) vào `QUOC_ANH_BILBO` thành `TSPC_DFF_R_OPT`. Instance DFF trong schematic `BILBO_CELL` được đổi sang cell này (schCheck 0 lỗi, 0 cảnh báo). `TSPC_DFF_R` cũ vẫn giữ trong thư viện.
- `TSPC_DFF_S_OPT` chưa có layout, nhưng BILBO không dùng DFF có Set.

## 2. Kết quả layout

Các khối được đặt và đi dây bằng Encounter từ cell lá trong `QUOC_ANH_BILBO`. Cấu hình P&R giống khối CFSR của TV3: mật độ lõi 0,9, lề 1,4 µm, vòng nguồn Metal2/Metal3 rộng 0,3 µm, ray nguồn tên VDD/GND. GDS sau P&R được nhập lại thành view `layout`. DRC, LVS và RCX chạy trên view này.

Bảng 1. Kết quả layout các khối

| Cell | Thành phần | Transistor | Tổng diện tích cell (µm²) | Khung layout (µm) | Diện tích khung (µm²) | DRC | LVS | RCX (R / C) |
|---|---|---|---|---|---|---|---|---|
| `BILBO_Mux_Logic` | NAND2, INV, NOR2, XOR2 | 22 | 25,34 | 13,05 × 5,61 | 73,2 | 0 lỗi | Match | 97 / 101 |
| `BILBO_CELL` | `BILBO_Mux_Logic` + `TSPC_DFF_R_OPT` | 37 | 49,93 | 12,90 × 8,37 | 108,0 | 0 lỗi | Match | 167 / 172 |
| `BILBO_8BIT` | 8 `BILBO_CELL` + `CFSR_FB_OPT16` | 331 | 445,63 | 25,275 × 24,93 | 630,1 | 0 lỗi | Match | 1556 / 1549 |

Ghi chú về Bảng 1:
- DRC dùng bộ luật `gpdk090/assura/drc.rul` (6800 luật).
- LVS so layout với `netlist/<khối>.cdl`. CDL của `BILBO_8BIT` có subckt `CFSR_FB_OPT16` lấy từ CDL của TV3.
- Cột RCX là số instance `presistor` và `pcapacitor` trong view `av_extracted`.
- Số transistor đếm trong CDL. View `av_extracted` của `BILBO_8BIT` có 336 MOS vì một số transistor nhiều finger được tách ra.
- `verifyGeometry` của Encounter trên `BILBO_8BIT` báo 6 lỗi "SHORT: Regular Via … & Blockage of Cell XFB_*" (`pnr/BILBO_8BIT_geom.txt`). Đây là via đặt lên vùng OBS khai báo trong LEF của các cell O16, không phải chập thật: Assura DRC trên GDS 0 lỗi và LVS Match. Kiểm tra kết nối không có lỗi (`pnr/*_conn.txt`).

Thư viện `QUOC_ANH_BILBO` có thêm:
- `CFSR_FB_OPT16`: `schematic`, `symbol`.
- `DPL_XOR_O16`, `INV_O16`, `XOR2_5T_O16`, `NAND3_O16`, `OAI21_O16`, `XOR2_C2TG_NOINV_O16`: `layout`, `schematic`, `symbol`.
- `M2_M1_VV`: via dùng trong layout các cell O16.
- `TSPC_DFF_R_OPT`: `layout`, `schematic`, `symbol` (chép từ TV2).
- `tb_BILBO_8BIT_256`: testbench 256 trạng thái (mục 5).

## 3. Hình minh chứng

Mỗi hình gồm Virtuoso Layout Suite (mở chỉ đọc, hiện đủ phân cấp) và terminal in kết quả Assura của chính cell đó: số luật vi phạm trong `.err`, số luật đã kiểm và bảng LVS trong `.csm`.

![Hình 1. Layout BILBO_Mux_Logic, DRC 0 lỗi, LVS Match](anh/BILBO_Mux_Logic_layout_drc_lvs.png)

![Hình 2. Layout BILBO_CELL, DRC 0 lỗi, LVS Match](anh/BILBO_CELL_layout_drc_lvs.png)

![Hình 3. Layout BILBO_8BIT với CFSR_FB_OPT16 và TSPC_DFF_R_OPT, DRC 0 lỗi, LVS Match](anh/BILBO_8BIT_layout_drc_lvs.png)

![Hình 4. Layout TSPC_DFF_R sau khi canh theo lưới cột 0,27 µm, DRC 0 lỗi, LVS Match](anh/TSPC_DFF_R_layout_drc_lvs.png)

![Hình 5. View av_extracted của BILBO_CELL](anh/BILBO_CELL_av_extracted.png)

![Hình 6. View av_extracted của BILBO_8BIT](anh/BILBO_8BIT_av_extracted.png)

## 4. Chỉnh sửa layout của bản `TSPC_DFF_R` trong `QUOC_ANH_BILBO`

Layout gốc của TV2 rộng 8,68 µm, không phải bội của bước cột 0,27 µm mà Encounter và các cell TV3 dùng. Bản trong thư viện của Quốc Anh được chỉnh bốn điểm dưới đây. Cả bốn chỉ đổi hình học, không đổi transistor hay W/L. Sau mỗi lần chỉnh, cell chạy lại DRC (0 lỗi) và LVS (Match). Cell gốc của TV2 không bị đụng tới.

Bảng 2. Các chỉnh sửa trên `TSPC_DFF_R` và lý do

| # | Chỉnh sửa | Lỗi gặp khi chưa chỉnh |
|---|---|---|
| 1 | Nới bề rộng từ 8,68 lên 8,91 µm (33 cột): kéo dài ray Metal1, vùng tap, Nwell và prBoundary | Encounter chỉ đặt được cell có bề rộng là bội của 0,27 µm |
| 2 | Đặt lại contact trên hai ray nguồn theo lưới cột, tâm tại x = 0,27(k + 1), mỗi ray 32 contact | Hai hàng cell dùng chung ray nhưng contact lệch lưới, gây CONT.W.1 và CONT.SP.1 |
| 3 | Nối dài pin Metal1 của D và RST lên đến y = 1,95 µm | Router không đặt được via, làm chập D với RST |
| 4 | Đặt đáy Nwell ở y = 1,38 µm thay vì 1,32 µm | Khe Nwell 0,06 µm giữa DFF và filler gây NW.SP.1 |

## 5. Mô phỏng 256 trạng thái trước và sau layout (ADE L)

Testbench `tb_BILBO_8BIT_256`:
- D0..D7 = 1 (nối nguồn VDC 1,2 V). Khi đó ở chế độ Test (C1C0 = 01), Qi⁺ = Si, tức thanh ghi chạy như CFSR.
- RST = 1 và C1C0 = 10 trong 0–4 ns, sau đó RST = 0, C1C0 = 01.
- CLK chu kỳ 2 ns (500 MHz). Tran 0–522 ns, 260 chu kỳ.
- Mỗi corner chạy hai lần: view `schematic` và view config `post` (gán `BILBO_8BIT` sang `av_extracted`, netlist sau layout có 1556 R và 1549 C).

Cách kiểm:
- Tại mỗi cạnh lên của CLK, hàm `bbCheck` tính Q mong đợi theo Qi⁺ = (Di·C0) ⊕ ¬(Si + C1), với Si = Q(i−1) và S0 = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7 ⊕ NOR(Q0..Q6). Khi RST = 1 thì Q = 0. Q mong đợi được so với Q đo ở ngưỡng VDD/2.
- Hàm `bbStates` đếm số giá trị Q khác nhau từ chu kỳ 3 đến 258 và kiểm chu kỳ 259 quay về trạng thái đầu.
- Bảng từng chu kỳ in ra CIW, lưu trong `mo_phong/log/tb_BILBO_8BIT_256_*.log`.

Bảng 3. `tb_BILBO_8BIT_256`, VDD 1,2 V, 27 °C, CLK 500 MHz

| Corner | View | Chu kỳ đúng | Số trạng thái | Trễ CLK→Q lớn nhất (ps) | Công suất TB (µW) | Năng lượng / chu kỳ (fJ) |
|---|---|---|---|---|---|---|
| NN | schematic | 260/260 | 256 | 55,6 | 57,7 | 115,3 |
| NN | av_extracted | 260/260 | 256 | 86,9 | 81,5 | 163,0 |
| SS | schematic | 260/260 | 256 | 75,6 | 53,4 | 106,8 |
| SS | av_extracted | 260/260 | 256 | 120,3 | 77,3 | 154,5 |
| FF | schematic | 260/260 | 256 | 44,9 | 63,9 | 127,7 |
| FF | av_extracted | 260/260 | 256 | 69,1 | 87,6 | 175,3 |

Ghi chú về Bảng 3:
- Trễ CLK→Q tính từ lúc CLK cắt VDD/2 đi lên đến lúc Qi cắt VDD/2, lấy lớn nhất trên mọi lần Q0..Q7 đổi mức sau khi hết reset.
- Công suất là −1,2 V × dòng trung bình qua nguồn V0 (VDD của `BILBO_8BIT`) trên 0–522 ns. Năng lượng mỗi chu kỳ bằng công suất × 2 ns.

Nhận xét:
- Ở cả 3 corner, trước và sau layout, mạch đúng 260/260 chu kỳ và đi qua đủ 256 trạng thái, chu kỳ 257 quay về trạng thái đầu.
- Ký sinh làm trễ CLK→Q tăng khoảng 54–59 % và công suất tăng khoảng 37–45 %. Trễ lớn nhất (120,3 ps, SS sau layout) vẫn nhỏ so với chu kỳ 2 ns.
- So với DFF W gốc (mục 5.1), sau layout trễ CLK→Q giảm 13,1 % (NN), 13,5 % (SS), 12,9 % (FF). Công suất tăng 5,1 % (NN), 5,1 % (SS), 5,2 % (FF) do transistor M7, M8, M9, MP, MN rộng hơn.
- Công suất ở SS thấp hơn NN vì dòng rò và dòng ngắn mạch nhỏ hơn. FF ngược lại.

### 5.1. Kết quả với DFF W gốc (`TSPC_DFF_R`, commit `332b32b`)

Cùng testbench, cùng khối hồi tiếp V34, chỉ khác flip-flop là `TSPC_DFF_R` W gốc. Ảnh và log của lần chạy này có trong commit `332b32b`.

Bảng 3a. `tb_BILBO_8BIT_256` với `TSPC_DFF_R` W gốc

| Corner | View | Chu kỳ đúng | Số trạng thái | Trễ CLK→Q lớn nhất (ps) | Công suất TB (µW) | Năng lượng / chu kỳ (fJ) |
|---|---|---|---|---|---|---|
| NN | schematic | 260/260 | 256 | 59,4 | 52,3 | 104,5 |
| NN | av_extracted | 260/260 | 256 | 100,0 | 77,5 | 155,1 |
| SS | schematic | 260/260 | 256 | 80,9 | 48,3 | 96,6 |
| SS | av_extracted | 260/260 | 256 | 139,0 | 73,5 | 147,1 |
| FF | schematic | 260/260 | 256 | 48,0 | 58,1 | 116,2 |
| FF | av_extracted | 260/260 | 256 | 79,3 | 83,3 | 166,6 |

![Hình 7. tb_BILBO_8BIT_256, NN trước layout](anh/ade_l/tb_BILBO_8BIT_256_NN.png)

![Hình 8. tb_BILBO_8BIT_256, NN sau layout](anh/ade_l/tb_BILBO_8BIT_256_NN_post.png)

![Hình 9. tb_BILBO_8BIT_256, NN sau layout, phóng to 0–40 ns](anh/ade_l/tb_BILBO_8BIT_256_NN_post_0_40ns.png)

![Hình 10. tb_BILBO_8BIT_256, SS trước layout](anh/ade_l/tb_BILBO_8BIT_256_SS.png)

![Hình 11. tb_BILBO_8BIT_256, SS sau layout](anh/ade_l/tb_BILBO_8BIT_256_SS_post.png)

![Hình 12. tb_BILBO_8BIT_256, FF trước layout](anh/ade_l/tb_BILBO_8BIT_256_FF.png)

![Hình 13. tb_BILBO_8BIT_256, FF sau layout](anh/ade_l/tb_BILBO_8BIT_256_FF_post.png)

Mỗi hình gồm ADE L (cột Outputs có số chu kỳ đúng, số trạng thái, trễ, công suất, năng lượng) và ViVA (CLK, RST, C1, C0, Q0..Q7, Q[7:0] dạng thập phân).

Cách chạy lại trong Virtuoso:
1. Trong CIW, chạy `load("THUC_HANH_week3_layout/mo_phong/tb_bilbo.il")`.
2. Chạy `bbAde("tb_BILBO_8BIT_256" "NN")` cho trước layout, hoặc `bbAde("tb_BILBO_8BIT_256" "SS" t)` cho sau layout ở SS. Corner là `"NN"`, `"SS"` hoặc `"FF"`.
3. Trong cửa sổ ADE vừa mở, bấm Run.

Cột Outputs gọi các hàm trong `tb_bilbo.il`, nên phải nạp file này trước khi bấm Run.

## 6. Cách mở và kiểm tra lại

```
cd QUOC_ANH_BILBO_backup/QUOC_ANH_BILBO_backup && virtuoso &
```

1. Mở Library Manager, chọn `QUOC_ANH_BILBO`, rồi chọn `BILBO_8BIT` (hoặc `BILBO_CELL`, `BILBO_Mux_Logic`) với view `layout` hay `av_extracted`.
2. `cds.lib` phải khai báo `gpdk090`, `QUOC_ANH_BILBO` và `TV3_CELLS`. Để mở view `av_extracted` cần thêm `analogLib`.
3. Chạy lại DRC và LVS bằng Assura (menu Assura → Run DRC / Run LVS, bộ luật `gpdk090/assura`). Với LVS, đặt netlist schematic là `netlist/<khối>.cdl`.

## 7. Bản 04/12/2026 (3 cổng XOR, chỉ corner NN)

Bản này dùng 3 `XOR2_X1` làm hồi tiếp (332 transistor, khung 24,98 × 24,93 µm). Ảnh và log của bản này còn trong `anh/ade_l/tb_BILBO_8BIT*` và `mo_phong/log/tb_BILBO_8BIT_NN*.log`, `tb_BILBO_8BIT_4CD_NN*.log`. Hàm `bbCheck` hiện tại dùng hồi tiếp mới, nên muốn chạy lại bản cũ phải dùng `tb_bilbo.il` của commit trước.

Bảng 4. Kết quả bản 04/12, NN, VDD 1,2 V, CLK 500 MHz, tran 0–42 ns

| Testbench | View | Chu kỳ đúng | Trễ CLK→Q lớn nhất (ps) | Công suất TB (µW) | Năng lượng / chu kỳ (fJ) |
|---|---|---|---|---|---|
| `tb_BILBO_8BIT_4CD` | schematic | 20/20 | 50,9 | 38,1 | 76,3 |
| `tb_BILBO_8BIT_4CD` | av_extracted | 20/20 | 75,7 | 53,0 | 106,0 |
| `tb_BILBO_8BIT` (gốc) | schematic | 20/20 | 51,1 | 40,3 | 80,6 |
| `tb_BILBO_8BIT` (gốc) | av_extracted | 20/20 | 75,9 | 56,4 | 112,8 |

`tb_BILBO_8BIT_4CD` là bản chép của testbench gốc, chỉ sửa nguồn C0 thành `per = 20n` để chạy đủ 4 chế độ Reset, Normal, Scan, Test.

## 8. Thư mục

| Thư mục / file | Nội dung |
|---|---|
| `anh/` | ảnh layout và Assura (Hình 1 đến 6); `anh/ade_l/`: ADE L và ViVA |
| `mo_phong/` | `tb_bilbo.il` (phiên ADE L, hàm kiểm từng chu kỳ và đếm trạng thái), `log/` (bảng từng chu kỳ in từ CIW) |
| `assura/` | báo cáo Assura từng cell: DRC (`.drc.err`, `.drc.sum`), LVS (`.lvs.csm`), RCX (`.rcx.log`) |
| `gds/` | GDS sau P&R của ba khối; `QUOC_ANH_BILBO.gds` là GDS các cell lá của bản 04/12 |
| `netlist/` | CDL (cho LVS) và Verilog phẳng xuống cell lá (đầu vào Encounter) |
| `pnr/` | báo cáo Encounter: tóm tắt, kiểm tra hình học, kiểm tra kết nối |

## 9. Còn lại

- Bàn giao `BILBO_8BIT` (layout, av_extracted) cho TV6 ghép hệ thống BIST.
