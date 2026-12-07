# 5. Layout dải LFSR, CFSR và LT-RTPG 8 bit

[← 4. Kết quả](4_ket_qua.md) · [README](../README.md)

Tuần 3: layout hai dải LFSR 8 bit (`TSPC_LFSR_8bit`, `MS_LFSR_8bit`; dải MS làm lại ngày 06/12/2026 với layout của TV1) khớp bước (pitch-matched) với cell của TV3, kiểm tra DRC/LVS bằng Assura, trích RC và mô phỏng hậu layout so với golden model. Ngày 04/12/2026 làm thêm layout dải `TSPC_CFSR_8bit` và `LT_RTPG_8bit` (mục 5.6).

> **Cả hai dải dùng layout flip-flop thật.** Dải TSPC dùng layout của TV2 (`TSPC_DFF_S`, `TSPC_DFF_R`, branch `cell/TSPC_DFF(2)` commit `ac228bf`, bản sao trong [`depend/tv2/layout/`](../depend/tv2/NGUON.md)). Dải MS dùng các cell con trong layout của TV1 (`NOR`, `TG`, `INV_QB`, `FILL2`, commit `2d9711a`, 06/12/2026, khung cao 2,76 µm; bản sao đổi tên `TV1_*` trong [`depend/tv1/layout/`](../depend/tv1/NGUON.md)), xếp thành 8 flip-flop `MS_DFF_SetReset` trong một hàng. Số của dải TSPC dùng flip-flop tạm (21/11) giữ ở cuối mục 5.5 để đối chiếu.

> Mọi ảnh layout trong mục này chụp trực tiếp trong Virtuoso Layout Suite (GDS nhập bằng `strmin` vào thư viện `tv4_lay`, gắn tech `gpdk090`), ngày 28/11/2026.

## 5.1. Khuôn cell (lấy từ GDS của TV3)

| Thông số | Giá trị |
|---|---|
| Chiều cao cell | 2,76 µm, ray GND ở dưới, VDD ở trên (Metal1, rộng 0,30 µm), dùng chung khi đặt cạnh nhau |
| Bước cột | 0,27 µm; cột tiếp xúc (C) và cột cổng poly (G) xen kẽ |
| NMOS / PMOS | khuếch tán NMOS từ y = 0,52 µm (W ≥ 0,24) hoặc tâm 0,64 µm; PMOS tâm 2,00 µm; L = 0,10 µm |
| Nwell | y = 1,38 … 3,00 µm, phủ ra ngoài biên 0,12 µm |
| Tiếp xúc đế / giếng | dãy contact dưới ray GND và ray VDD, cách 0,27 µm |
| Đi dây trong cell | Metal1 dọc theo cột, Metal2 ngang trên 7 rãnh (y = 0,50 … 2,24 µm, cách 0,29 µm) |
| Đi dây giữa các cell | Metal3 dọc từ chân lên, Metal4 ngang trên 8 rãnh (y = 0,38 … 2,41 µm); dải CFSR, LT-RTPG và MS dùng 10 rãnh (mục 5.6) |
| Chân | nhãn Metal1/Metal2 trong cell, Metal4 ở dải (layermap gpdk090), biên `prBoundary` |

Nhờ cùng khuôn, các cell của TV3 (XOR2_TG6, XOR2_X1), của TV2 (TSPC_DFF_S/R), của TV1 (NOR, TG, INV_QB, FILL) và của TV4 đặt sát nhau thành một hàng, ray nguồn nối liền mà không cần dây phụ. Cell TV2 cùng chiều cao 2,76 µm, cùng vị trí ray, dãy tiếp xúc đế/giếng và Nwell như khuôn trên, nhưng không theo bước cột 0,27 µm (rộng 8,00 / 8,68 µm); điều này không ảnh hưởng vì các cell chỉ cần khớp ray khi đặt sát nhau.

## 5.2. Cell lá

Flip-flop TSPC của TV2 (layout, DRC/LVS do TV2 làm; TV4 chạy lại DRC/LVS khi ghép dải):

| Cell | Transistor | Kích thước (µm) | Diện tích (µm²) | Chân |
|---|---:|---|---:|---|
| TSPC_DFF_S (FF0, nạp seed) | 15 | 8,00 × 2,76 | 22,08 | D CLK SET Q QB VDD GND |
| TSPC_DFF_R (FF1–FF7) | 15 | 8,68 × 2,76 | 23,96 | D CLK RST Q QB VDD GND |

| TSPC_DFF_S | TSPC_DFF_R |
|---|---|
| ![TSPC_DFF_S](images/layout_TSPC_DFF_S.png) | ![TSPC_DFF_R](images/layout_TSPC_DFF_R.png) |

Cell con trong layout flip-flop master-slave của TV1 (commit `2d9711a`; DRC/LVS từng cell do TV1 chạy, TV4 chạy lại khi ghép dải). TV1 đặt-đi dây khối `MS_DFF_SetReset` bằng Encounter thành 2 hàng (core 49,68 µm², cả khối 99,19 µm²) nên không đặt thẳng vào một hàng với XOR của TV3; TV4 lấy các cell con, cùng khung 2,76 µm và cùng ray như TV3, rồi tự xếp:

| Cell (tên trong `tv4_lay`) | Transistor | Kích thước (µm) | Diện tích (µm²) | Số cell mỗi flip-flop |
|---|---:|---|---:|---:|
| TV1_NOR (NOR2, làm luôn SET/RESET) | 4 | 2,70 × 2,76 | 7,45 | 4 |
| TV1_TG (cổng truyền 120 nm) | 2 | 1,08 × 2,76 | 2,98 | 4 |
| TV1_INV_QB (ra Q_bar) | 2 | 1,08 × 2,76 | 2,98 | 1 |
| TV1_FILL2 (đệm, không có transistor) | 0 | 0,54 × 2,76 | 1,49 | 8 (hai bên mỗi TG) |
| **Một flip-flop MS_DFF_SetReset** (không tính FILL) | **26** | 16,20 × 2,76 | **44,71** | |

Cell của TV4 (DFF_TSPC_TMP từ 22/11 và DFF_MS_TMP từ 06/12 không còn dùng trong dải, giữ lại để đối chiếu):

| Cell | Transistor | Cột | Kích thước (µm) | Diện tích (µm²) |
|---|---:|---:|---|---:|
| DFF_TSPC_TMP | 17 | 21 | 5,94 × 2,76 | 16,39 |
| DFF_MS_TMP (4 cổng truyền + 4 NOR2, vẽ phẳng) | 24 | 33 | 9,18 × 2,76 | 25,34 |
| INV_CLK (2 ngón, tạo CLKB cho bản MS) | 4 | 5 | 1,62 × 2,76 | 4,47 |

| DFF_TSPC_TMP | DFF_MS_TMP | INV_CLK |
|---|---|---|
| ![DFF_TSPC_TMP](images/layout_DFF_TSPC_TMP.png) | ![DFF_MS_TMP](images/layout_DFF_MS_TMP.png) | ![INV_CLK](images/layout_INV_CLK.png) |

Thứ tự cột của DFF_TSPC_TMP (C = tiếp xúc, G = cổng; N / P là net phía NMOS / PMOS):

```text
C0  RSTB/RSTB   G1  RST         C2  GND/VDD   G3  D        C4  X/p1      G5  CLK (P)
C6  Y/X         G7  X (N)       C8  n1/Y      G9  CLK      C10 GND/VDD   G11 RSTB
C12 n3/QB       G13 Y           C14 n2/p2     G15 CLK (N)  C16 QB/p2     G17 SET
C18 GND/VDD     G19 QB          C20 Q/Q
```

Các net dùng chung nguồn (GND/VDD ở C2, C10, C18) chia đều để mỗi nhánh nối tiếp chỉ dài 1–2 transistor; Metal2 nội bộ được gán rãnh tự động (`cellgen.autoroute`) sao cho hai chân cùng cột không chạm nhau.

## 5.3. Dải LFSR 8 bit

Hai dải đều là **một hàng cao 2,76 µm**: 8 flip-flop Q0 → Q7 nối tiếp, rồi mạng hồi tiếp XORTAP8 của TV3 (XOR2_TG6(Q0, Q5), XOR2_TG6(Q6, Q7), XOR2_X1 ra D0). Bản MS có thêm INV_CLK ở đầu hàng tạo CLKB; mỗi flip-flop MS là 9 cell con của TV1 đặt theo thứ tự TG → NOR → TG → NOR (master) rồi TG → NOR → TG → NOR → INV_QB (slave), mỗi TG kẹp giữa hai TV1_FILL2.

| Dải | Thành phần | Kích thước (µm) | Diện tích (µm²) |
|---|---|---|---:|
| **TSPC_LFSR_8bit** | TSPC_DFF_S + 7 TSPC_DFF_R (TV2) + 2 XOR2_TG6 + XOR2_X1 | 79,02 × 2,76 | **218,10** |
| MS_LFSR_8bit | INV_CLK + 8 × (4 TV1_NOR + 4 TV1_TG + TV1_INV_QB + 8 TV1_FILL2) + 2 XOR2_TG6 + XOR2_X1 | 176,04 × 2,76 | 485,87 |
| TSPC so với MS | | | **−55,1 %** |
| TSPC_LFSR_8bit bản 21/11 (8 DFF_TSPC_TMP, để đối chiếu) | | 57,78 × 2,76 | 159,47 |

Tính riêng cell flip-flop, TSPC_DFF_R rộng 8,68 µm (23,96 µm²) so với 16,20 µm (44,71 µm²) của 9 cell con TV1, nhỏ hơn **46,4 %**; mỗi flip-flop TSPC 15T so với 26T. Dải MS còn thêm 64 cell TV1_FILL2 (95,4 µm², 20 % chiều dài dải): mỗi cổng truyền phải có chỗ ra hai bên cho cầu Metal1 nối chân a, b (xem đi dây bên dưới). Không có FILL thì dải MS vẫn rộng 141,48 µm (390,5 µm²), TSPC vẫn nhỏ hơn 44,1 %. Khối 2 hàng do TV1 tự đặt-đi dây cũng lớn gấp đôi cell TV2 (core 49,68 µm² so với 23,96 µm² của TSPC_DFF_R).

![TSPC_LFSR_8bit](images/layout_TSPC_LFSR_8bit.png)

Ảnh chụp trong Virtuoso (GDS nhập bằng `strmin` vào thư viện `tv4_lay`, gắn tech `gpdk090`): đầu dải (FF0 = TSPC_DFF_S, FF1, FF2) và cuối dải (FF7 + XOR2_TG6 × 2 + XOR2_X1):

![Virtuoso: đầu dải TSPC_LFSR_8bit](images/virtuoso_layout_TSPC_LFSR_8bit_dau.png)

![Virtuoso: cuối dải TSPC_LFSR_8bit](images/virtuoso_layout_TSPC_LFSR_8bit_cuoi.png)

![Virtuoso: toàn dải TSPC_LFSR_8bit](images/virtuoso_layout_TSPC_LFSR_8bit_toan.png)

![MS_LFSR_8bit](images/layout_MS_LFSR_8bit.png)

Ảnh chụp trong Virtuoso, đầu dải MS (INV_CLK tạo CLKB, flip-flop FF0: TG, NOR xen TV1_FILL2):

![Virtuoso: đầu dải MS_LFSR_8bit](images/virtuoso_layout_MS_LFSR_8bit_ff0.png)

Đi dây giữa các cell (`scripts/layout/rowgen.py`):

- mỗi chân có một Via2 đặt trên đoạn Metal2 của chính net đó trong cell (vị trí tìm bằng `pinaccess.py`, gộp các lớp Poly/Contact/Metal1/Via1/Metal2 để biết điểm nào thuộc net nào);
- từ đó Metal3 đi dọc lên rãnh Metal4 ngang của net; rãnh Metal4 được gán theo thuật toán left-edge để các đoạn trên cùng rãnh không chồng nhau;
- chân SET/RESET không dùng của flip-flop MS (chân B của 2 NOR) nối xuống GND bằng một đoạn Metal2 ngắn xuống ray (cell TV2 chỉ có một trong hai chân nên không cần);
- cell TV1: cổng truyền chỉ rộng 1,08 µm và đã có Metal2 nội bộ cho gp, gn, nên chân a, b được kéo ra bằng cầu Metal1 sang cell TV1_FILL2 hai bên rồi mới lên Via1/Via2; chân gp dời Via2 sang phải 0,30 µm để CLK và CLKB mỗi net chỉ cần một rãnh Metal4; chân OUT của NOR (sóc Metal1 rộng 0,12 µm) đặt Via1 ở y = 1,99 µm với đệm Metal1 0,26 µm (luật VIA1.E.1, VIA1.E.2). Các hình này vẽ ở mức dải trong `build_layout_2.py`, không sửa cell TV1;
- cell TV2: CLK và Q đặt Via2 thẳng trên đoạn Metal2 có sẵn (y = 1,10 µm). D, SET, RST chỉ có pad Metal1 ở y = 1,2–1,6 µm và bị Metal2 nội bộ của net khác chạy ngang phía trên, nên ở mức dải vẽ thêm (không sửa cell TV2) một sóc Metal1 rộng 0,12 µm kéo xuống y = 0,50 µm, rồi Via1 + đệm Metal2 0,26 × 0,32 µm (luật METAL2.A.1, diện tích ≥ 0,08 µm²) + Via2 (`drop()` trong `build_layout.py`);
- chân của dải (CLK, RST, Q0…Q7) đặt nhãn Metal4 ngay trên đoạn dây của net, VDD/GND là nhãn Metal1 trên ray.

Số rãnh Metal4 dùng: TSPC 6/8; MS dùng 10 rãnh trải cả chiều cao cell như dải CFSR (mục 5.6) vì mỗi flip-flop có 5 net nội bộ đi giữa các cell con (xem `metal4_tracks` trong [`layout/dien_tich.json`](../layout/dien_tich.json)).

## 5.4. DRC, LVS, trích RC (Assura 4.1, gpdk090)

| Cell / dải | DRC | LVS |
|---|---|---|
| DFF_TSPC_TMP | 0 lỗi | khớp |
| INV_CLK | 0 lỗi | khớp |
| TSPC_DFF_S, TSPC_DFF_R (GDS của TV2) | 0 lỗi (TV2 chạy) | khớp (TV2 chạy; khớp lại trong LVS của dải) |
| **TSPC_LFSR_8bit** (flip-flop TV2, 22/11) | **0 lỗi** | **khớp** (TSPC_DFF_S, TSPC_DFF_R, XOR2_TG6, XOR2_X1, top) |
| TV1_NOR, TV1_TG, TV1_INV_QB (GDS của TV1) | 0 lỗi (TV1 chạy) | khớp trong LVS của dải |
| **MS_LFSR_8bit** (cell TV1, 06/12) | **0 lỗi** | **khớp** (INV_CLK, TV1_NOR, TV1_TG, TV1_INV_QB, XOR2_TG6, XOR2_X1, top) |
| Cell TV3 dùng trong dải: XOR2_TG6, XOR2_X1 | 0 lỗi | khớp |

Lần DRC đầu của dải với cell TV2 báo 16 lỗi METAL2.A.1 (đệm Metal2 0,26 × 0,26 µm = 0,068 µm² < 0,08 µm²) tại các điểm kéo chân D/SET/RST; đổi đệm thành 0,26 × 0,32 µm thì sạch.

![Kết quả Assura của TSPC_LFSR_8bit trong máy ảo](images/virtuoso_assura_TSPC_LFSR_8bit.png)

Ảnh trên là terminal trong máy ảo Cadence in tóm tắt file báo cáo Assura (`.sum`, `.err`, `.csm`) của lần chạy cuối; dòng LVS lấy từ bước LVS trong `assura.sh rcx`. Báo cáo LVS gốc: [`layout/assura/`](../layout/assura/). Netlist so sánh `layout/cdl/*.cdl` sinh thẳng từ netlist Spectre đã mô phỏng (`scs2cdl.py`), nên LVS khớp nghĩa là layout đúng với mạch đã kiểm chứng bằng golden model.

Trích RC đầy đủ (R + C nối đất, decoupled), netlist trong [`layout/rcx/`](../layout/rcx/):

| Dải | MOS | Điện trở | Tụ |
|---|---:|---:|---:|
| TSPC_LFSR_8bit (flip-flop TV2) | 144 | 1087 | 666 |
| MS_LFSR_8bit (cell TV1) | 364 | 2680 | 1881 |

MS có 364 MOS trong layout so với 234 của netlist vì INV_CLK vẽ 2 ngón và trong layout TV1 mỗi MOS của NOR (pMOS 960 nm, nMOS 240 nm) chia 2 ngón (234 + 2 + 32 × 4 = 364); LVS gộp ngón nên vẫn khớp. Số điện trở và tụ gấp khoảng 2,5 lần dải TSPC vì 40 net nội bộ của 8 flip-flop (m1, m2, m3, s1, s2) đều đi qua Metal3/Metal4 giữa các cell con.

## 5.5. Mô phỏng hậu layout

> Số của cả hai dải đều dùng layout flip-flop thật (TSPC: TV2, MS: TV1). So sánh trước layout ở [4.2](4_ket_qua.md#42-so-sánh-ở-nn); PVT của dải TSPC sau layout (27/27 điểm PASS) ở [4.7](4_ket_qua.md#47-pvt).

Testbench `tb/tb_*_post_{NN,SS,FF}.scs` giống hệt testbench trước layout (cùng 300 cạnh clock, cùng tải, cùng clock qua 2 INV_CLK đệm), chỉ thay khối LFSR bằng netlist trích RC `layout/rcx/<dải>_post.scs`. Kết quả so với golden model ([`results/hau_layout.txt`](../results/hau_layout.txt)):

| Dải (hậu layout) | Corner | Kết quả | Trễ CLK→Q (ps) | P_DUT (µW) | P_clock (µW) |
|---|---|---|---:|---:|---:|
| TSPC_LFSR_8bit (flip-flop TV2) | NN | PASS 301/301 | 238,8 | 61,5 | 40,7 |
| | SS | PASS 301/301 | 335,7 | 57,2 | 39,9 |
| | FF | PASS 301/301 | 186,8 | 66,8 | 41,8 |
| MS_LFSR_8bit (cell TV1) | NN | PASS 301/301 | 454,2 | 165,3 | 45,0 |
| | SS | PASS 301/301 | 643,8 | 156,9 | 44,6 |
| | FF | PASS 301/301 | 351,5 | 175,4 | 45,5 |

So sánh ở NN, 500 MHz, sau layout:

![So sánh sau layout](images/so_sanh_hau_layout.png)

| | TSPC_LFSR_8bit | MS_LFSR_8bit | TSPC so với MS |
|---|---:|---:|---:|
| Diện tích dải (µm²) | 218,10 | 485,87 | −55,1 % |
| Diện tích cell một flip-flop (µm²) | 23,96 (TSPC_DFF_R) | 44,71 (9 cell con TV1) | −46,4 % |
| Trễ CLK→Q (ps) | 238,8 | 454,2 | −47,4 % |
| P_DUT + P_clock (µW) | 102,3 | 210,3 | −51,4 % |
| f_max NN (301/301 đúng) | 2,63 GHz (380 ps đúng, 370 ps sai) | 1,30 GHz (770 ps đúng, 740 ps sai) | ×2,02 |
| f_max SS | 1,85 GHz (540 ps đúng, 530 ps sai) | 0,91 GHz (1100 ps đúng, 1050 ps sai) | ×2,04 |

Ở SS và FF tỉ lệ gần như giữ nguyên: trễ −47,9 % và −46,9 %, tổng công suất −51,8 % và −50,8 %.

Nhận xét:
- Cả ba corner đều đúng 301/301, **không có lỗi race** như flip-flop tạm ở corner FF (xem phần lịch sử bên dưới). Ở flip-flop TV2, nMOS tầng 1 (M3, 0,24 µm) nhỏ hơn hai nMOS nối tiếp của tầng 2 (M4, M5, 0,48 µm) và có keeper trên nút Y; đây có thể là lý do lề hold đủ, nhưng chưa tách riêng để chứng minh.
- So với trước layout (cùng flip-flop TV2): trễ tăng 28 % (186,6 → 238,8 ps), f_max NN giảm 24 % (3,45 → 2,63 GHz), SS giảm 22 % (2,38 → 1,85 GHz). P_clock tăng 70 % (24,0 → 40,7 µW) vì 2 INV_CLK đệm phải nạp dây CLK chạy dọc 60 µm của dải. P_DUT lại giảm nhẹ (63,5 → 61,5 µW), có thể vì netlist trước layout không có `ad/as/pd/ps` nên Spectre lấy diện tích khuếch tán mặc định lớn hơn thực tế (TV2 cũng ghi nhận điều này ở mức cell).
- Ở các điểm sai đã mở log (NN 350 ps, SS 530 ps), bit sai đầu tiên là **Q0** (vector 9), tức đường giới hạn đi qua khối hồi tiếp: Q0 → XOR2_TG6 → XOR2_X1 → D0 của FF0. Trong layout, dây Q0 dài 62 µm và dây D0 quay về đầu hàng dài 75 µm.
- **Thử đặt khối XOR ở đầu hàng** (trước FF0, `TSPC_XOR=-1`) để rút dây Q0, D0 (còn 19 µm và 4 µm), đổi lại Q5–Q7 dài 60–73 µm. DRC 0, LVS khớp, 3 corner PASS; trễ CLK→Q giảm 6,5 % (223,2 ps) nhưng f_max NN không tăng (400 ps đúng, 380 ps sai 295/301), nên giữ cách đặt cũ (XOR cuối hàng, cùng kiểu với dải MS). Số liệu ở [`results/hau_layout.txt`](../results/hau_layout.txt).
- **So với MS của TV1 sau layout**, TSPC hơn ở mọi chỉ số: diện tích −55,1 %, trễ −47,4 %, công suất −51,4 %, f_max gấp khoảng 2 lần ở cả NN và SS. Trước layout hai bản gần ngang về trễ (+1,3 %) và TSPC chỉ hơn 20,2 % về công suất, nên phần chênh lớn thêm sau layout đến từ dây.
- **Vì sao MS chậm đi nhiều sau layout** (trễ 141,2 → 454,2 ps, ×3,2; TSPC ×1,7): dải MS dài 176 µm (gấp 2,2 lần TSPC), nên dây Q0 từ FF0 tới khối XOR ở cuối hàng dài 151 µm (TSPC 62 µm), CLK và CLKB chạy dọc 161 µm. Trong RCX, tụ dây của Q0 là 32 fF và của CLKB là 45 fF, trong khi Q0 được kéo bởi NOR của TV1 (nMOS 240 nm) và CLKB bởi một INV_CLK; 40 net nội bộ của flip-flop mỗi net thêm khoảng 2,8–3,3 fF dây, lớn hơn tải cổng của cổng truyền 120 nm. Ở các điểm sai đã mở log (NN 740 ps, SS 1050 ps), bit sai đầu tiên cũng là **Q0**, giống bản TSPC. P_DUT tăng từ 69,8 lên 165,3 µW, phần lớn do nạp các tụ dây này (CLKB nạp từ nguồn DUT vì INV_CLK nằm trong dải).
- f_max SS của MS sau layout (0,91 GHz) thấp hơn mục tiêu 1,2–1,5 GHz; bản MS chỉ là khối chuẩn để so sánh, không dùng trong BIST.

Dải TSPC bản 21/11 (8 DFF_TSPC_TMP của TV4), để đối chiếu: 159,47 µm²; NN 201,5 ps, P_DUT 54,7 µW, P_clock 35,1 µW; SS 283,6 ps; FF 157,1 ps; f_max NN 3,45 GHz. Flip-flop tạm nhỏ và nhanh hơn vì không có keeper và chỉ có 17T kích thước nhỏ, nhưng không có keeper nên không giữ được trạng thái khi clock dừng.

### Lỗi race tìm thấy ở hậu layout của bản flip-flop tạm (21/11) và cách sửa

Lần chạy đầu (DFF_TSPC_TMP có MN1 rộng 0,24 µm), TSPC_LFSR_8bit hậu layout **sai ở corner FF** (13/301 trạng thái đúng), trong khi NN, SS và cả mô phỏng trước layout đều đúng. Vector sai đầu tiên là vector 13: Q4 phải về 0 nhưng tại thời điểm lấy mẫu vẫn ở 0,93 V; sau đó trạng thái sai lan ra cả thanh ghi.

Nguyên nhân là race trong tầng 1 của TSPC: ngay sau cạnh lên của clock, Q3 của flip-flop trước đổi 0 → 1; ở corner FF thay đổi này đến D của FF4 rất sớm, MN1 kéo X xuống và cắt MN2 trong lúc Y của FF4 đang xả chưa xong. Y bị kẹt ở mức giữa (tầng 2 không còn nạp lại khi CLK = 1), nên ở tầng 3 cả nhánh kéo lên (MP4) lẫn nhánh kéo xuống (MN4–MN5) cùng dẫn, QB nằm ở mức trung gian và Q4 không về được 0. Trước layout lề thời gian này vẫn đủ; tụ dây thêm vào sau layout (trên Y, X và Q) làm lề âm ở corner nhanh nhất nên lỗi chỉ lộ ra ở hậu layout.

Thử hai cách trên chính netlist RCX ở corner FF: giảm MN1 xuống 0,12 µm (X xả chậm lại) → PASS, trễ 157,1 ps, P_DUT 63,0 µW; tăng MN2, MN3 lên 0,48 µm (Y xả nhanh hơn) → PASS, trễ 154,8 ps, P_DUT 65,5 µW nhưng tăng tải clock. Chọn **giảm MN1 xuống 0,12 µm** vì không đụng tới tải clock và tốn ít diện tích khuếch tán hơn. Đã sửa netlist `cells/DFF_TSPC_TMP`, vẽ lại cell, chạy lại DRC/LVS/RCX và toàn bộ mô phỏng trước và sau layout của các mạch dùng flip-flop TSPC; mọi số liệu trong tài liệu này là của bản đã sửa.

> Đã kiểm tra lại với layout flip-flop TV2 (22/11): dải 8 bit nối Q → D thẳng, hậu layout corner FF **PASS 301/301**, không có lỗi race này.

## 5.6. Dải TSPC_CFSR_8bit và LT_RTPG_8bit (04/12/2026)

Hai khối còn lại của TV4 cũng được làm layout, cùng khuôn cao 2,76 µm và cùng cách đi dây Metal3 dọc + Metal4 ngang như dải LFSR, để TV6 có đủ layout khi ghép top BIST. Cell bên trong dùng nguyên layout của bạn, không sửa:

| Dải | Thành phần (thứ tự đặt từ trái sang phải) | Kích thước (µm) | Diện tích (µm²) |
|---|---|---|---:|
| **TSPC_CFSR_8bit** (156T) | XOR2_TG6B, FF0, FF1, AOI21_LP, NOR3_LP30, XOR2_TG6, FF2, FF3, NOR3_LP30, FF4…FF7, XNOR2_TG6. Flip-flop: 8 TSPC_DFF_R của TV2. Khối hồi tiếp: 6 cell của CFSR_FB_OPT3 (TV3), đặt xen giữa các flip-flop | 84,02 × 2,76 | **231,90** |
| **LT_RTPG_8bit** (362T) | INV_X1 tạo LPB, rồi 8 lát bit theo thứ tự 2, 1, 0, 7, 6, 5, 4, 3 (xem cuối mục); mỗi lát: NAND2_X1 + INV_X1 (AND2_T), 3 NAND2_X1 (MUX2_N), XOR2_X1, TSPC_DFF_R (T-FF). NAND2, INV, XOR2_X1 là cell của TV3; T-FF là cell của TV2 | 169,88 × 2,76 | **468,87** |

![TSPC_CFSR_8bit](images/layout_TSPC_CFSR_8bit.png)

![LT_RTPG_8bit (hai nửa dải, trên: x = 0…85 µm, dưới: x = 85…170 µm)](images/layout_LT_RTPG_8bit.png)

Ảnh chụp trong Virtuoso (GDS nhập bằng `strmin` vào `tv4_lay`), ghép từ các khung 12 µm. Phóng to: vùng khối hồi tiếp CFSR (x = 18…30 µm: FF1, AOI21_LP, NOR3_LP30, XOR2_TG6, FF2) và đầu dải LT-RTPG (INV tạo LPB + lát bit 2):

![Virtuoso: khối hồi tiếp trong dải TSPC_CFSR_8bit](images/virtuoso_layout_TSPC_CFSR_8bit_hoi_tiep.png)

![Virtuoso: đầu dải LT_RTPG_8bit](images/virtuoso_layout_LT_RTPG_8bit_dau.png)

Những điểm khác dải LFSR (`scripts/layout/build_layout_2.py`, `tv3access.py`, chế độ `smart` của `rowgen.py`; dải TSPC_LFSR_8bit sinh lại vẫn giống hệt từng hình; từ 06/12 dải MS cũng sinh bằng file này, mục 5.3):

- **10 rãnh Metal4** trải trên cả chiều cao cell (y = 0,075 … 2,685 µm, kể cả phía trên ray nguồn Metal1) thay cho 8 rãnh giữa: khối hồi tiếp CFSR và LT-RTPG có tới 9–10 net song song.
- **Chân cell TV3 chỉ có Metal1** (NAND2, INV, NOR3, AOI21): đặt Via1 ngay trên sóc Metal1 rộng 0,15 µm (cách đầu sóc ≥ 0,06 µm theo VIA1.E.2), thêm đệm Metal2 0,26 × 0,32 µm, rồi Via2 + Metal3 như các chân khác. Không sửa cell TV3.
- **Chân sát nhau 0,27 µm** (ví dụ B và Y của NAND2, A và Y của INV): router chọn rãnh sao cho hai đoạn Metal3 đi về hai phía khác nhau. Với NAND2 đặt trước INV hoặc XOR2_X1, điểm nối Y được dời sang phải 0,29 µm bằng đệm Metal2 nằm trên đúng dải Metal2 của Y trong cell. Với INV tạo LPB, điểm nối A dời sang trái 0,29 µm.
- XNOR2_TG6 của TV3 có Metal3 nội bộ (net Y): xem là vật cản khi đi Metal3 của net khác.
- Thứ tự đặt cell tìm bằng cách thử nhiều cách sắp xếp, giữ cách đi được dây với tổng chiều dài dây nhỏ nhất.

**DRC, LVS, RCX** (Assura 4.1, gpdk090):

| Dải | DRC | LVS | RCX (MOS / R / C) |
|---|---|---|---|
| TSPC_CFSR_8bit | **0 lỗi** | **khớp** (TSPC_DFF_R, XOR2_TG6B, NOR3_LP30, AOI21_LP, XOR2_TG6, XNOR2_TG6, top) | 156 / 1176 / 743 |
| LT_RTPG_8bit | **0 lỗi** | **khớp** (INV_X1, NAND2_X1, XOR2_X1, TSPC_DFF_R, top) | 362 / 2432 / 1727 |

Lần DRC đầu của dải CFSR báo lỗi lưới 0,005 µm (đoạn Metal3 ngắn được nối dài đối xứng quanh điểm giữa lệch lưới) và VIA1.E.2 (Via1 sát đầu sóc Metal1); đã sửa trong `rowgen.py` (nối dài về phía rãnh, giữ lưới) và `tv3access.py`.

**Mô phỏng hậu layout** (testbench như trước layout, khối thay bằng netlist RCX; 500 MHz):

| Hậu layout | Corner | Kết quả | Trễ (ps) | P_DUT (µW) | P_clock (µW) | P tải CUT (µW) |
|---|---|---|---:|---:|---:|---:|
| TSPC_CFSR_8bit | NN | PASS 301/301 | 210,2 | 64,0 | 39,5 | – |
| | SS | PASS 301/301 | 297,8 | 59,8 | 38,7 | – |
| | FF | PASS 301/301 | 163,7 | 69,3 | 40,6 | – |
| TSPC_LFSR_8bit + LT_RTPG_8bit, LP = 1 | NN | PASS 301/301 | 282,2 | 154,9 | 89,5 | 7,26 |
| | SS | PASS 301/301 | 402,2 | 143,2 | 88,0 | 6,57 |
| | FF | PASS 301/301 | 218,5 | 169,3 | 91,4 | 8,26 |
| TSPC_LFSR_8bit + LT_RTPG_8bit, LP = 0 | NN | PASS 301/301 | 356,1 | 162,9 | 89,5 | 13,68 |
| | SS | PASS 301/301 | 501,3 | 150,7 | 88,0 | 12,75 |
| | FF | PASS 301/301 | 278,3 | 177,9 | 91,4 | 14,87 |

Ở testbench LT-RTPG, cả hai dải dùng netlist RCX. P_DUT và P_clock là của cả hai dải.

| TSPC_CFSR_8bit | Trước layout | Sau layout | Thay đổi |
|---|---:|---:|---:|
| Trễ CLK→Q NN | 163,5 ps | 210,2 ps | +28,6 % |
| P_DUT + P_clock NN | 89,7 µW | 103,5 µW | +15,4 % |
| f_max NN | 3,33 GHz (300 ps) | **2,22 GHz** (450 ps đúng, 420 ps sai) | −33 % |
| f_max SS | 2,33 GHz (430 ps) | **1,54 GHz** (650 ps đúng, 600 ps sai) | −34 % |

Nhận xét:

- Cả hai dải đúng golden model ở cả 3 corner sau layout. f_max của dải CFSR (2,22 GHz ở NN, 1,54 GHz ở SS) vẫn trên mức mục tiêu 1,2–1,5 GHz của đề tài. Mức giảm f_max lớn hơn dải LFSR (−24 %) vì vòng hồi tiếp CFSR dài hơn: Q6, Q7 ở cuối hàng đi tới XNOR2_TG6, rồi net t67n chạy ngược về XOR2_TG6B ở đầu hàng (khoảng 80 µm).
- **Cây clock khi ghép LFSR với LT-RTPG:** lần chạy đầu dùng một cặp INV_CLK cho cả 16 flip-flop của hai dải. Kết quả: NN và SS đúng, nhưng **FF sai** (thanh ghi LFSR rơi về 0 từ vector 7). Sau layout, dây CLK tổng cộng khoảng 250 µm làm sườn clock chậm, vượt giới hạn sườn của TSPC (xem 4.4). Testbench hậu layout của LT-RTPG vì vậy cho mỗi dải **một nhánh đệm clock riêng** (ckb → INV_CLK → CLK cho LFSR, ckb → INV_CLK → CLKT cho LT-RTPG), như một cây clock thực tế; khi đó cả 3 corner đều đúng. **TV6 cần lưu ý khi ghép top BIST: mỗi khối TSPC nên có nhánh đệm clock riêng, sườn ≤ 200 ps.**
- **LT-RTPG sau layout:** bật LP = 1 giảm công suất tải ngõ vào CUT 13,67 → 7,26 µW (**−46,9 %** ở NN; SS −48,5 %, FF −44,4 %), gần mức −44,8 % trước layout và −50 % số bit lật của golden model. Trễ tới V khi LP = 1 thấp hơn LP = 0 (282,2 so với 356,1 ps ở NN).
- Số liệu: [`results/hau_layout_cfsr_lt.txt`](../results/hau_layout_cfsr_lt.txt), f_max: [`results/fmax/`](../results/fmax/).

**Thứ tự lát bit của LT_RTPG_8bit và tần số tối đa**

Lát bit i dùng Q(i) và Q(i+1), riêng lát bit 7 dùng Q7 và Q0 (quay vòng), nên đặt 8 lát thẳng hàng thì luôn có một net Q chạy gần hết chiều dài dải (khoảng 150 µm). Thứ tự **2, 1, 0, 7, 6, 5, 4, 3** để net dài đó là Q3 (chỉ nối ngõ D của FF4 trong LFSR). Q0 là bit tải nặng nhất (ngõ ra TSPC_DFF_S, vào XOR hồi tiếp) nên được giữ ngắn: tụ dây 1,91 fF, như các bit khác. Thứ tự gập vòng (0, 7, 1, 6, …) không đi đủ dây được trên 10 rãnh Metal4.

| LFSR + LT_RTPG | NN | SS |
|---|---|---|
| f_max trước layout, LP = 0 / LP = 1 | 2,63 / 2,78 GHz | 1,79 / 2,00 GHz |
| **f_max sau layout**, LP = 0 và LP = 1 | **≥ 2,00 GHz** (đúng mọi điểm đã thử, nhỏ nhất 500 ps) | **1,56 GHz** (640 ps đúng, 610 ps sai) |

Khối sinh mẫu (LFSR + LT_RTPG) chạy đúng ở **cả dải mục tiêu 1,2–1,5 GHz ở mọi corner**; ở SS lề còn khoảng 4 % so với 1,5 GHz và 30 % so với 1,2 GHz. Số liệu: [`results/fmax/`](../results/fmax/) (`tb_LT_RTPG_*`).

## 5.7. Cách chạy lại

Các lệnh gõ trong **terminal**, đứng ở thư mục gốc `Huynh_Anh_Tuan/`, không gõ trong CIW của Virtuoso:
- bước 1 và lệnh `rcx2scs.py` ở bước 3: máy nào có Python 3 cũng được (Windows, Linux);
- bước 2 và lệnh `run_tv4.sh` ở bước 3: terminal Linux của máy có Cadence (Assura 4.1, Spectre, gpdk090), ví dụ máy ảo CentOS của nhóm.

Chỉ phần xem layout cuối mục mới làm trong giao diện Virtuoso.

```bash
# 1. Sinh GDS + CDL + hình xem nhanh vào out/hinh_layout/ (Python 3, gdstk, matplotlib)
pip install gdstk matplotlib
python3 scripts/layout/build_layout.py

# 2. DRC / LVS / RCX (terminal máy Cadence; biến PDK trỏ tới gpdk090_v4.6)
bash scripts/layout/assura.sh drc TSPC_LFSR_8bit
bash scripts/layout/assura.sh lvs TSPC_LFSR_8bit
bash scripts/layout/assura.sh rcx TSPC_LFSR_8bit

# 3. Đổi netlist RCX (HSPICE) sang Spectre (Python 3) rồi mô phỏng hậu layout (terminal máy Cadence)
python3 scripts/layout/rcx2scs.py out/assura/rcx_TSPC_LFSR_8bit/TSPC_LFSR_8bit_rcx.sp \
        layout/rcx/TSPC_LFSR_8bit_post.scs TSPC_LFSR_8bit "CLK RST Q0 Q1 Q2 Q3 Q4 Q5 Q6 Q7 VDD GND"
bash scripts/run_tv4.sh tb/tb_TSPC_LFSR_post_NN.scs

# 4. Dải TSPC_CFSR_8bit, LT_RTPG_8bit (mục 5.6) và MS_LFSR_8bit (cell TV1, mục 5.3): sinh GDS + CDL rồi chạy bước 2, 3 với tên dải tương ứng
python3 scripts/layout/build_layout_2.py            # cả ba dải; hoặc thêm tham số CFSR / LT / MS
bash scripts/run_tv4.sh tb/tb_TSPC_CFSR_post_NN.scs
bash scripts/run_tv4.sh tb/tb_LT_RTPG_post_LP1_NN.scs
bash scripts/run_tv4.sh tb/tb_MS_LFSR_post_NN.scs
```

Để xem trong Virtuoso: *File → Import → Stream*, chọn `layout/gds/TSPC_LFSR_8bit.gds`, tech library `gpdk090`.

| File | Nội dung |
|---|---|
| `scripts/layout/cellgen.py` | khuôn cell, sinh cell lá từ danh sách cột, gán rãnh Metal2 |
| `scripts/layout/rowgen.py` | đặt cell thành hàng, đi dây Metal3/Metal4, nối GND, chân |
| `scripts/layout/pinaccess.py` | tìm vùng đặt Via2 của từng chân trong cell |
| `scripts/layout/scs2cdl.py` | netlist Spectre → CDL cho LVS |
| `scripts/layout/render.py` | vẽ hình PNG xem nhanh từ GDS (ghi vào `out/hinh_layout/`; ảnh trong tài liệu chụp từ Virtuoso) |
| `scripts/layout/build_layout.py` | cell lá của TV4 và dải TSPC_LFSR_8bit (GDS + CDL của TV2 trong `depend/tv2/layout/`), CDL, hình, cập nhật `dien_tich.json`; biến `TSPC_XOR` đổi chỗ đặt khối XOR, `MS_TMP=1` sinh lại dải MS cũ với flip-flop tạm |
| `scripts/layout/assura.sh` | DRC / LVS / RCX trên GDS |
| `scripts/layout/rcx2scs.py` | netlist RCX → file include Spectre cho testbench hậu layout |
| `scripts/layout/build_layout_2.py` | dải `TSPC_CFSR_8bit`, `LT_RTPG_8bit` (mục 5.6) và `MS_LFSR_8bit` (cell con layout TV1), ghép cell của TV1/TV2/TV3, cập nhật `dien_tich.json` |
| `scripts/layout/tv3access.py` | điểm nối Via1 + đệm Metal2 cho chân chỉ có Metal1 trong cell của TV3 |
