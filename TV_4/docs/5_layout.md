# 5. Layout dải LFSR, CFSR và LT-RTPG 8 bit

[← 4. Kết quả](4_ket_qua.md) · [README](../README.md)

Tuần 3: layout hai dải LFSR 8 bit (`TSPC_LFSR_8bit`, `MS_LFSR_8bit`; dải MS làm lại ngày 06/12/2026 với layout của TV1) khớp bước (pitch-matched) với cell của TV3, kiểm tra DRC/LVS bằng Assura, trích RC (`av_extracted`) và mô phỏng hậu layout bằng ADE L so với golden model. Ngày 04/12/2026 làm thêm layout dải `TSPC_CFSR_8bit` và `LT_RTPG_8bit` (mục 5.6).

> **Cả hai dải dùng layout flip-flop thật.** Dải TSPC dùng layout của TV2: từ 12/12/2026 là bản tối ưu `TSPC_DFF_S_OPT` (FF0) và `TSPC_DFF_R_OPT` (FF1–FF7) (branch `cell/TSPC_DFF(2)` commit `eb113b4`, GDS xuất bằng `strmout`, bản sao trong [`depend/tv2/layout/`](../depend/tv2/NGUON.md)); trước đó là `TSPC_DFF_S`, `TSPC_DFF_R` (`ac228bf`). Dải MS dùng các cell con trong layout của TV1 (`NOR`, `TG`, `INV_QB`, `FILL2`, commit `2d9711a`, 06/12/2026, khung cao 2,76 µm; bản sao đổi tên `TV1_*` trong [`depend/tv1/layout/`](../depend/tv1/NGUON.md)), xếp thành 8 flip-flop `MS_DFF_SetReset` trong một hàng.

> Mọi ảnh layout trong mục này chụp trực tiếp trong Virtuoso Layout Suite (GDS nhập bằng `strmin` vào thư viện `tv4_lay`, gắn tech `gpdk090`); ảnh dải TSPC_LFSR_8bit, LT_RTPG_8bit và hai flip-flop S_OPT/R_OPT chụp lại ngày 12/12/2026.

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

Nhờ cùng khuôn, các cell của TV3 (XOR2_TG6, XOR2_X1), của TV2 (TSPC_DFF_S_OPT/R_OPT), của TV1 (NOR, TG, INV_QB, FILL) và của TV4 đặt sát nhau thành một hàng, ray nguồn nối liền mà không cần dây phụ. Cell TV2 cùng chiều cao 2,76 µm, cùng vị trí ray, dãy tiếp xúc đế/giếng và Nwell như khuôn trên, nhưng không theo bước cột 0,27 µm (rộng 8,00 / 8,68 µm); điều này không ảnh hưởng vì các cell chỉ cần khớp ray khi đặt sát nhau.

## 5.2. Cell lá

Flip-flop TSPC của TV2 (layout, DRC/LVS do TV2 làm; TV4 chạy lại DRC/LVS khi ghép dải):

| Cell | Transistor | Kích thước (µm) | Diện tích (µm²) | Chân |
|---|---:|---|---:|---|
| TSPC_DFF_S_OPT (FF0, nạp seed) | 15 | 9,45 × 2,76 | 26,08 | D CLK SET Q QB VDD GND |
| TSPC_DFF_R_OPT (FF1–FF7, T-FF của LT-RTPG, 8 FF của CFSR) | 15 | 8,91 × 2,76 | 24,59 | D CLK RST Q QB VDD GND |

Bản gốc TSPC_DFF_S (8,00 µm) và TSPC_DFF_R (8,68 µm) dùng tới 11/12/2026. Bản tối ưu có Metal1/Metal2 chân D, SET/RST, CLK như bản gốc; S_OPT rộng hơn 1,45 µm nên chân Q dời sang x = 7,88–9,05 µm.

| TSPC_DFF_S_OPT | TSPC_DFF_R_OPT |
|---|---|
| ![TSPC_DFF_S_OPT](images/layout_TSPC_DFF_S_OPT.png) | ![TSPC_DFF_R_OPT](images/layout_TSPC_DFF_R_OPT.png) |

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
| **TSPC_LFSR_8bit** | TSPC_DFF_S_OPT + 7 TSPC_DFF_R_OPT (TV2) + 2 XOR2_TG6 + XOR2_X1 | 82,08 × 2,76 | **226,54** |
| MS_LFSR_8bit | INV_CLK + 8 × (4 TV1_NOR + 4 TV1_TG + TV1_INV_QB + 8 TV1_FILL2) + 2 XOR2_TG6 + XOR2_X1 | 176,04 × 2,76 | 485,87 |
| TSPC so với MS | | | **−53,4 %** |
| TSPC_LFSR_8bit với TSPC_DFF_S/R gốc (đến 11/12/2026, để đối chiếu) | | 79,02 × 2,76 | 218,10 |
| TSPC_LFSR_8bit bản 21/11 (8 DFF_TSPC_TMP, để đối chiếu) | | 57,78 × 2,76 | 159,47 |

Tính riêng cell flip-flop, TSPC_DFF_R_OPT rộng 8,91 µm (24,59 µm²) so với 16,20 µm (44,71 µm²) của 9 cell con TV1, nhỏ hơn **45,0 %**; mỗi flip-flop TSPC 15T so với 26T. Dải MS còn thêm 64 cell TV1_FILL2 (95,4 µm², 20 % chiều dài dải): mỗi cổng truyền phải có chỗ ra hai bên cho cầu Metal1 nối chân a, b (xem đi dây bên dưới). Không có FILL thì dải MS vẫn rộng 141,48 µm (390,5 µm²), TSPC vẫn nhỏ hơn 42,0 %. Khối 2 hàng do TV1 tự đặt-đi dây cũng lớn gấp đôi cell TV2 (core 49,68 µm² so với 24,59 µm² của TSPC_DFF_R_OPT).

![TSPC_LFSR_8bit](images/layout_TSPC_LFSR_8bit.png)

Ảnh chụp trong Virtuoso (GDS nhập bằng `strmin` vào thư viện `tv4_lay`, gắn tech `gpdk090`): đầu dải (FF0 = TSPC_DFF_S_OPT, FF1, FF2) và cuối dải (FF7 + XOR2_TG6 × 2 + XOR2_X1):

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
| TSPC_DFF_S_OPT, TSPC_DFF_R_OPT (GDS của TV2) | 0 lỗi (TV2 chạy) | khớp (TV2 chạy; khớp lại trong LVS của dải) |
| **TSPC_LFSR_8bit** (flip-flop S_OPT/R_OPT của TV2, 12/12) | **0 lỗi** | **khớp** (TSPC_DFF_S_OPT, TSPC_DFF_R_OPT, XOR2_TG6, XOR2_X1, top) |
| TV1_NOR, TV1_TG, TV1_INV_QB (GDS của TV1) | 0 lỗi (TV1 chạy) | khớp trong LVS của dải |
| **MS_LFSR_8bit** (cell TV1, 06/12) | **0 lỗi** | **khớp** (INV_CLK, TV1_NOR, TV1_TG, TV1_INV_QB, XOR2_TG6, XOR2_X1, top) |
| Cell TV3 dùng trong dải: XOR2_TG6, XOR2_X1 | 0 lỗi | khớp |

Lần DRC đầu của dải với cell TV2 báo 16 lỗi METAL2.A.1 (đệm Metal2 0,26 × 0,26 µm = 0,068 µm² < 0,08 µm²) tại các điểm kéo chân D/SET/RST; đổi đệm thành 0,26 × 0,32 µm thì sạch.

Báo cáo LVS của lần chạy cuối: [`layout/assura/`](../layout/assura/) (dòng LVS lấy từ bước LVS trong `assura.sh rcx`). Netlist so sánh `layout/cdl/*.cdl` sinh thẳng từ netlist Spectre đã mô phỏng (`scs2cdl.py`), nên LVS khớp nghĩa là layout đúng với mạch đã kiểm chứng bằng golden model.

Trích RC (Assura RCX, R + C nối đất) xuất thẳng thành view **`av_extracted`** trong Virtuoso (`ade/sau_layout/rcx_dfii.sh`: GDS nhập vào thư viện `tv4_post` bằng `strmin`, Assura LVS + RCX ở chế độ DFII). View này chép vào thư viện `tv4` (`ade/sau_layout/tv4_cfg.il`), và testbench sau layout chạy trong ADE L qua view config ([3.2](3_mo_phong.md#32-testbench-schematic-trong-thư-viện-tv4)). LVS ở bước này cũng khớp cho cả 4 dải (TSPC_LFSR_8bit, TSPC_CFSR_8bit, MS_LFSR_8bit, LT_RTPG_8bit) và khối CFSR_FB_OPT3 của TV3.

Dải MS có 364 MOS trong layout so với 234 của netlist vì INV_CLK vẽ 2 ngón và trong layout TV1 mỗi MOS của NOR (pMOS 960 nm, nMOS 240 nm) chia 2 ngón (234 + 2 + 32 × 4 = 364); LVS gộp ngón nên vẫn khớp. 40 net nội bộ của 8 flip-flop MS (m1, m2, m3, s1, s2) đều đi qua Metal3/Metal4 giữa các cell con, nên dải MS có nhiều R, C dây hơn hẳn dải TSPC.

## 5.5. Mô phỏng hậu layout

> Số của cả hai dải đều dùng layout flip-flop thật (TSPC: TV2, MS: TV1). So sánh trước layout ở [4.2](4_ket_qua.md#42-so-sánh-ở-nn); PVT của dải TSPC sau layout ở [4.7](4_ket_qua.md#47-pvt).

ADE L, cùng testbench schematic với trước layout (cùng 300 cạnh clock, cùng tải, cùng clock qua 2 INV_CLK đệm), chạy view config `post` để khối LFSR lấy `av_extracted`. Số liệu: [`ade/so_lieu/b_500MHz_sau_layout.csv`](../ade/so_lieu/b_500MHz_sau_layout.csv), [`d_fmax_sau_layout.csv`](../ade/so_lieu/d_fmax_sau_layout.csv).

| Dải (hậu layout) | Corner | Kết quả | Trễ CLK→Q (ps) | P_DUT (µW) | P_clock (µW) |
|---|---|---|---:|---:|---:|
| TSPC_LFSR_8bit (flip-flop S_OPT/R_OPT của TV2) | NN | PASS 301/301 | 214,8 | 66,8 | 39,6 |
| | SS | PASS 301/301 | 304,7 | 62,2 | 38,8 |
| | FF | PASS 301/301 | 167,1 | 72,5 | 40,7 |
| MS_LFSR_8bit (cell TV1) | NN | PASS 301/301 | 448,3 | 165,2 | 43,2 |
| | SS | PASS 301/301 | 635,4 | 156,8 | 42,8 |
| | FF | PASS 301/301 | 347,0 | 175,2 | 43,7 |

![ADE L: TSPC_LFSR_8bit sau layout, NN](images/ade/ade_TSPC_LFSR_post.png)

![ViVA: TSPC_LFSR_8bit sau layout, NN, 0–42 ns](images/ade/viva_TSPC_LFSR_post.png)

So sánh ở NN, 500 MHz, sau layout:

| | TSPC_LFSR_8bit | MS_LFSR_8bit | TSPC so với MS |
|---|---:|---:|---:|
| Diện tích dải (µm²) | 226,54 | 485,87 | −53,4 % |
| Diện tích cell một flip-flop (µm²) | 24,59 (TSPC_DFF_R_OPT) | 44,71 (9 cell con TV1) | −45,0 % |
| Trễ CLK→Q (ps) | 214,8 | 448,3 | −52,1 % |
| P_DUT + P_clock (µW) | 106,4 | 208,3 | −48,9 % |
| f_max NN (301/301 đúng) | 2,63 GHz (380 ps đúng, 370 ps sai) | 1,32 GHz (760 ps đúng, 740 ps sai) | ×2,0 |
| f_max SS | 1,82 GHz (550 ps đúng, 540 ps sai) | 0,93 GHz (1080 ps đúng, 1060 ps sai) | ×2,0 |

Ở SS và FF tỉ lệ gần như giữ nguyên: trễ −52,0 % và −51,8 %, tổng công suất −49,4 % và −48,3 %.

So với dải dùng TSPC_DFF_S/R gốc (đo trước khi đổi: 233,9 ps; 61,1 + 38,9 = 100,1 µW; 2,63 / 1,85 GHz): trễ −8,2 %, công suất +6,3 %, f_max NN không đổi, SS giảm một bước quét (540 → 550 ps).

![f_max sau layout](images/ade/bd_fmax_sau_layout.png)

Nhận xét:
- Cả ba corner đều đúng 301/301, **không có lỗi race** như flip-flop tạm ở corner FF (xem phần lịch sử bên dưới).
- So với trước layout (cùng flip-flop): trễ tăng 82 % (118,1 → 214,8 ps), f_max NN giảm một nửa (5,26 → 2,63 GHz), SS giảm 53 % (3,85 → 1,82 GHz). P_clock tăng 75 % (22,6 → 39,6 µW) vì 2 INV_CLK đệm phải nạp dây CLK chạy dọc hơn 60 µm của dải; P_DUT tăng 57 % (42,5 → 66,8 µW) do tụ dây của các net Q và net nội bộ.
- Đường giới hạn đi qua khối hồi tiếp: Q0 → XOR2_TG6 → XOR2_X1 → D0 của FF0. Trong layout, dây Q0 chạy từ FF0 tới khối XOR ở cuối hàng (khoảng 64 µm) và dây D0 quay về đầu hàng (khoảng 77 µm).
- **So với MS của TV1 sau layout**, TSPC hơn ở mọi chỉ số: diện tích −53,4 %, trễ −52,1 %, công suất −48,9 %, f_max gấp 2 lần ở cả NN và SS. Trước layout TSPC chỉ nhanh hơn 6,6 % và hơn 13,0 % về công suất, nên phần chênh lớn thêm sau layout đến từ dây.
- **Vì sao MS chậm đi nhiều sau layout** (trễ 126,4 → 448,3 ps, ×3,5; TSPC ×1,8): dải MS dài 176 µm (gấp 2,2 lần TSPC), nên dây Q0 từ FF0 tới khối XOR ở cuối hàng dài 151 µm (TSPC khoảng 64 µm), CLK và CLKB chạy dọc 161 µm. Q0 được kéo bởi NOR của TV1 (nMOS 240 nm) và CLKB bởi một INV_CLK; mỗi net nội bộ của flip-flop thêm tụ dây lớn hơn tải cổng của cổng truyền 120 nm. P_DUT tăng từ 63,6 lên 165,2 µW, phần lớn do nạp các tụ dây này (CLKB nạp từ nguồn DUT vì INV_CLK nằm trong dải).
- f_max SS của MS sau layout (0,93 GHz) thấp hơn mục tiêu 1,2–1,5 GHz; bản MS chỉ là khối chuẩn để so sánh, không dùng trong BIST.

### Lỗi race tìm thấy ở hậu layout của bản flip-flop tạm (21/11) và cách sửa

Lần chạy đầu (DFF_TSPC_TMP có MN1 rộng 0,24 µm), TSPC_LFSR_8bit hậu layout **sai ở corner FF** (13/301 trạng thái đúng), trong khi NN, SS và cả mô phỏng trước layout đều đúng. Vector sai đầu tiên là vector 13: Q4 phải về 0 nhưng tại thời điểm lấy mẫu vẫn ở 0,93 V; sau đó trạng thái sai lan ra cả thanh ghi.

Nguyên nhân là race trong tầng 1 của TSPC: ngay sau cạnh lên của clock, Q3 của flip-flop trước đổi 0 → 1; ở corner FF thay đổi này đến D của FF4 rất sớm, MN1 kéo X xuống và cắt MN2 trong lúc Y của FF4 đang xả chưa xong. Y bị kẹt ở mức giữa (tầng 2 không còn nạp lại khi CLK = 1), nên ở tầng 3 cả nhánh kéo lên (MP4) lẫn nhánh kéo xuống (MN4–MN5) cùng dẫn, QB nằm ở mức trung gian và Q4 không về được 0. Trước layout lề thời gian này vẫn đủ; tụ dây thêm vào sau layout (trên Y, X và Q) làm lề âm ở corner nhanh nhất nên lỗi chỉ lộ ra ở hậu layout.

Thử hai cách trên chính netlist RCX ở corner FF: giảm MN1 xuống 0,12 µm (X xả chậm lại) → PASS, trễ 157,1 ps, P_DUT 63,0 µW; tăng MN2, MN3 lên 0,48 µm (Y xả nhanh hơn) → PASS, trễ 154,8 ps, P_DUT 65,5 µW nhưng tăng tải clock. Chọn **giảm MN1 xuống 0,12 µm** vì không đụng tới tải clock và tốn ít diện tích khuếch tán hơn. Đã sửa netlist `cells/DFF_TSPC_TMP`, vẽ lại cell, chạy lại DRC/LVS/RCX và toàn bộ mô phỏng trước và sau layout của các mạch dùng flip-flop TSPC; mọi số liệu trong tài liệu này là của bản đã sửa.

> Đã kiểm tra lại với layout flip-flop TV2 (22/11): dải 8 bit nối Q → D thẳng, hậu layout corner FF **PASS 301/301**, không có lỗi race này.

## 5.6. Dải TSPC_CFSR_8bit và LT_RTPG_8bit (04/12/2026)

Hai khối còn lại của TV4 cũng được làm layout (ngày 12/12/2026 dải CFSR làm lại với V34 của TV3 và TSPC_DFF_R_OPT của TV2, dải LT-RTPG làm lại với T-FF TSPC_DFF_R_OPT), cùng khuôn cao 2,76 µm và cùng cách đi dây Metal3 dọc + Metal4 ngang như dải LFSR, để TV6 có đủ layout khi ghép top BIST. Cell bên trong dùng nguyên layout của bạn, không sửa:

| Dải | Thành phần (thứ tự đặt từ trái sang phải) | Kích thước (µm) | Diện tích (µm²) |
|---|---|---|---:|
| **TSPC_CFSR_8bit** (155T) | FF4, FF3, FF2, NAND3, FF5, NAND3, FF1, FF6, DPL_XOR, INV, XOR2_5T, FF0, OAI21, FF7, XOR2_C2TG_NOINV. Flip-flop: 8 TSPC_DFF_R_OPT của TV2 (rộng 8,91 µm). Khối hồi tiếp: 7 cell lá O16 của V34 (TV3, `TV3_L4`), đặt xen giữa các flip-flop để D0 và Q0 ngắn | 88,02 × 2,76 | **242,94** |
| **LT_RTPG_8bit** (362T) | INV_X1 tạo LPB, rồi 8 lát bit theo thứ tự 2, 1, 0, 7, 6, 5, 4, 3 (xem cuối mục); mỗi lát: NAND2_X1 + INV_X1 (AND2_T), 3 NAND2_X1 (MUX2_N), XOR2_X1, TSPC_DFF_R_OPT (T-FF, từ 12/12/2026). NAND2, INV, XOR2_X1 là cell của TV3; T-FF là cell của TV2 | 171,72 × 2,76 | **473,95** |

![TSPC_CFSR_8bit](images/layout_TSPC_CFSR_8bit.png)

![LT_RTPG_8bit (hai nửa dải, trên: x = 0…85 µm, dưới: x = 85…170 µm)](images/layout_LT_RTPG_8bit.png)

Ảnh chụp trong Virtuoso (GDS nhập bằng `strmin` vào `tv4_lay`), ghép từ các khung 12 µm. Phóng to: vùng khối hồi tiếp CFSR (DPL_XOR, INV, XOR2_5T giữa FF6 và FF0) và đầu dải LT-RTPG (INV tạo LPB + lát bit 2):

![Virtuoso: khối hồi tiếp trong dải TSPC_CFSR_8bit](images/virtuoso_layout_TSPC_CFSR_8bit_hoi_tiep.png)

![Virtuoso: đầu dải LT_RTPG_8bit](images/virtuoso_layout_LT_RTPG_8bit_dau.png)

Những điểm khác dải LFSR (`scripts/layout/build_layout_2.py`, `tv3access.py`, chế độ `smart` của `rowgen.py`; dải TSPC_LFSR_8bit sinh lại vẫn giống hệt từng hình; từ 06/12 dải MS cũng sinh bằng file này, mục 5.3):

- **10 rãnh Metal4** trải trên cả chiều cao cell (y = 0,075 … 2,685 µm, kể cả phía trên ray nguồn Metal1) thay cho 8 rãnh giữa: khối hồi tiếp CFSR và LT-RTPG có tới 9–10 net song song.
- **Chân cell TV3 chỉ có Metal1** (NAND2, INV, NOR3, AOI21): đặt Via1 ngay trên sóc Metal1 rộng 0,15 µm (cách đầu sóc ≥ 0,06 µm theo VIA1.E.2), thêm đệm Metal2 0,26 × 0,32 µm, rồi Via2 + Metal3 như các chân khác. Không sửa cell TV3.
- **Chân sát nhau 0,27 µm** (ví dụ B và Y của NAND2, A và Y của INV): router chọn rãnh sao cho hai đoạn Metal3 đi về hai phía khác nhau. Với NAND2 đặt trước INV hoặc XOR2_X1, điểm nối Y được dời sang phải 0,29 µm bằng đệm Metal2 nằm trên đúng dải Metal2 của Y trong cell. Với INV tạo LPB, điểm nối A dời sang trái 0,29 µm.
- XNOR2_TG6 của TV3 có Metal3 nội bộ (net Y): xem là vật cản khi đi Metal3 của net khác.
- Thứ tự đặt cell tìm bằng cách thử nhiều cách sắp xếp, giữ cách đi được dây với tổng chiều dài dây nhỏ nhất.

**DRC, LVS, RCX** (Assura 4.1, gpdk090):

| Dải | DRC | LVS |
|---|---|---|
| TSPC_CFSR_8bit | **0 lỗi** | **khớp** (TSPC_DFF_R_OPT, DPL_XOR_O16, INV_O16, XOR2_5T_O16, NAND3_O16, OAI21_O16, XOR2_C2TG_NOINV_O16, top) |
| LT_RTPG_8bit | **0 lỗi** | **khớp** (INV_X1, NAND2_X1, XOR2_X1, TSPC_DFF_R_OPT, top) |

Lần DRC đầu của dải CFSR báo 2 lỗi METAL1.SP.1.1: đệm Metal1 thêm cho chân Y của NAND3_O16 cách thanh Metal1 cùng net 0,04 µm; đã lấp khe bằng Metal1 cùng net (`build_layout_2.py`). Cell lá O16 chỉ có Metal1 ở vài chân: Via1 + đệm Metal2 đặt ở mức hàng như các cell TV3 khác (`O16_PAD`, `M1PINS`).

**Mô phỏng hậu layout** (ADE L, config `post`; 500 MHz):

| Hậu layout | Corner | Kết quả | Trễ (ps) | P_DUT (µW) | P_clock (µW) | P tải CUT (µW) |
|---|---|---|---:|---:|---:|---:|
| TSPC_CFSR_8bit | NN | PASS 301/301 | 247,6 | 76,8 | 40,1 | – |
| | SS | PASS 301/301 | 350,0 | 71,9 | 39,2 | – |
| | FF | PASS 301/301 | 193,7 | 82,9 | 41,1 | – |
| TSPC_LFSR_8bit + LT_RTPG_8bit, LP = 1 | NN | PASS 301/301 | 269,8 | 160,8 | 88,0 | 4,58 |
| | SS | PASS 301/301 | 384,2 | 149,3 | 86,4 | 3,79 |
| | FF | PASS 301/301 | 209,2 | 175,2 | 89,9 | 5,69 |
| TSPC_LFSR_8bit + LT_RTPG_8bit, LP = 0 | NN | PASS 301/301 | 324,1 | 168,2 | 88,0 | 8,20 |
| | SS | PASS 301/301 | 462,8 | 156,3 | 86,4 | 7,12 |
| | FF | PASS 301/301 | 250,6 | 183,1 | 89,9 | 9,58 |

Ở testbench LT-RTPG (`tb_LT_RTPG_clk2`), cả hai dải dùng `av_extracted`. P_DUT và P_clock là của cả hai dải.

![ADE L: TSPC_CFSR_8bit sau layout, NN](images/ade/ade_TSPC_CFSR_post.png)

![ADE L: LFSR + LT_RTPG sau layout, LP = 1, NN](images/ade/ade_LT_LP1_post.png)

![ViVA: LFSR + LT_RTPG sau layout, LP = 1, 0–42 ns](images/ade/viva_LT_LP1_post.png)

| TSPC_CFSR_8bit | Trước layout | Sau layout | Thay đổi |
|---|---:|---:|---:|
| Trễ CLK→Q NN | 126,2 ps | 247,6 ps | +96,2 % |
| P_DUT + P_clock NN | 68,1 µW | 116,9 µW | +71,7 % |
| f_max NN | 4,00 GHz (250 ps) | **1,96 GHz** (510 ps đúng, 500 ps sai) | −51 % |
| f_max SS | 2,78 GHz (360 ps) | **1,37 GHz** (730 ps đúng, 720 ps sai) | −51 % |

Nhận xét:

- Cả hai dải đúng golden model ở cả 3 corner sau layout. f_max của dải CFSR là 1,96 GHz ở NN và 1,37 GHz ở SS: đạt 1,2 GHz ở mọi corner nhưng ở SS chưa tới 1,5 GHz. V34 nhận cả Q và QB của 8 flip-flop (thêm 8 net QB đi dọc dải) nên dây hồi tiếp nhiều hơn LFSR; f_max sau layout của CFSR thấp hơn LFSR (1,96 so với 2,63 GHz ở NN). Bản OPT3 cũ (khối hồi tiếp không dùng QB) đạt 2,27 / 1,59 GHz, so sánh ở [4.4](4_ket_qua.md#44-so-sánh-khối-hồi-tiếp-cfsr-của-tv3-trong-thanh-ghi-tspc).
- **Cây clock khi ghép LFSR với LT-RTPG:** dùng chung một cặp INV_CLK cho cả 16 flip-flop của hai dải thì sau layout dây CLK tổng cộng khoảng 250 µm làm sườn clock chậm, vượt giới hạn sườn của TSPC (xem [4.6](4_ket_qua.md#46-độ-dốc-sườn-clock-nn-t--2-ns-clock-nối-thẳng-nguồn)); ở corner FF thanh ghi LFSR rơi về 0. Testbench hậu layout của LT-RTPG vì vậy cho mỗi dải **một nhánh đệm clock riêng** (ckb → INV_CLK → CLK cho LFSR, ckb → INV_CLK → CLKT cho LT-RTPG), như một cây clock thực tế; khi đó cả 3 corner đều đúng. **TV6 cần lưu ý khi ghép top BIST: mỗi khối TSPC nên có nhánh đệm clock riêng, sườn ≤ 200 ps.**
- **LT-RTPG sau layout:** bật LP = 1 giảm công suất tải ngõ vào CUT 8,20 → 4,58 µW (**−44,1 %** ở NN; SS −46,8 %, FF −40,6 %), gần mức −41,6 % trước layout và −50 % số bit lật của golden model. Trễ tới V khi LP = 1 thấp hơn LP = 0 (269,8 so với 324,1 ps ở NN).

**Thứ tự lát bit của LT_RTPG_8bit và tần số tối đa**

Lát bit i dùng Q(i) và Q(i+1), riêng lát bit 7 dùng Q7 và Q0 (quay vòng), nên đặt 8 lát thẳng hàng thì luôn có một net Q chạy gần hết chiều dài dải (khoảng 150 µm). Thứ tự **2, 1, 0, 7, 6, 5, 4, 3** để net dài đó là Q3 (chỉ nối ngõ D của FF4 trong LFSR). Q0 là bit tải nặng nhất (ngõ ra FF0, vào XOR hồi tiếp) nên được giữ ngắn: tụ dây 1,91 fF, như các bit khác. Thứ tự gập vòng (0, 7, 1, 6, …) không đi đủ dây được trên 10 rãnh Metal4.

| LFSR + LT_RTPG | NN | SS |
|---|---|---|
| f_max trước layout, LP = 0 / LP = 1 | 3,85 / 4,17 GHz | 2,78 / 3,03 GHz |
| **f_max sau layout**, LP = 0 / LP = 1 | **2,27 / 2,27 GHz** (440 ps đúng, 420 ps sai) | **1,61 / 1,61 GHz** (620 ps đúng, 600 ps sai) |

Khối sinh mẫu (LFSR + LT_RTPG) chạy đúng ở **cả dải mục tiêu 1,2–1,5 GHz ở mọi corner**; ở SS lề còn vài phần trăm so với 1,5 GHz và hơn 30 % so với 1,2 GHz. Số liệu: [`ade/so_lieu/d_fmax_sau_layout.csv`](../ade/so_lieu/d_fmax_sau_layout.csv).

## 5.7. Cách chạy lại

Bước 1 chạy trên máy nào có Python 3 cũng được (Windows, Linux). Bước 2–4 chạy trên máy có Cadence (Assura 4.1, Virtuoso/ADE L, gpdk090), ví dụ máy ảo CentOS của nhóm. Lệnh `bash` gõ trong terminal; lệnh `load(...)` gõ trong CIW của Virtuoso.

```bash
# 1. Sinh GDS + CDL + hình xem nhanh vào out/hinh_layout/ (Python 3, gdstk, matplotlib)
pip install gdstk matplotlib
python3 scripts/layout/build_layout.py              # cell lá + TSPC_LFSR_8bit
python3 scripts/layout/build_layout_2.py            # TSPC_CFSR_8bit, LT_RTPG_8bit, MS_LFSR_8bit

# 2. DRC (terminal máy Cadence; biến PDK trỏ tới gpdk090_v4.6)
bash scripts/layout/assura.sh drc TSPC_LFSR_8bit

# 3. Nhập GDS vào thư viện tv4_post, Assura LVS + RCX xuất view av_extracted
bash ade/sau_layout/rcx_dfii.sh
```

```lisp
; 4. Trong CIW: chép av_extracted vào tv4, tạo view config, rồi mở ADE L với view "post"
load("<repo>/Huynh_Anh_Tuan/ade/sau_layout/tv4_cfg.il")
load("<repo>/Huynh_Anh_Tuan/ade/tv4_ade.il")
```

Chạy cả bảng sau layout bằng OCEAN: `ocean -nograph < ade/batch/b_500MHz_sau_layout.il` (500 MHz) và `ade/batch/d_fmax_sau_layout.il` (f_max), xem [3.4](3_mo_phong.md#34-chạy-hàng-loạt-bằng-ocean).

Để xem trong Virtuoso: *File → Import → Stream*, chọn `layout/gds/TSPC_LFSR_8bit.gds`, tech library `gpdk090`.

| File | Nội dung |
|---|---|
| `scripts/layout/cellgen.py` | khuôn cell, sinh cell lá từ danh sách cột, gán rãnh Metal2 |
| `scripts/layout/rowgen.py` | đặt cell thành hàng, đi dây Metal3/Metal4, nối GND, chân |
| `scripts/layout/pinaccess.py` | tìm vùng đặt Via2 của từng chân trong cell |
| `scripts/layout/scs2cdl.py` | netlist Spectre → CDL cho LVS |
| `scripts/layout/render.py` | vẽ hình PNG xem nhanh từ GDS (ghi vào `out/hinh_layout/`; ảnh trong tài liệu chụp từ Virtuoso) |
| `scripts/layout/build_layout.py` | cell lá của TV4 và dải TSPC_LFSR_8bit (GDS + CDL của TV2 trong `depend/tv2/layout/`), CDL, hình, cập nhật `dien_tich.json` |
| `scripts/layout/build_layout_2.py` | dải `TSPC_CFSR_8bit`, `LT_RTPG_8bit` (mục 5.6) và `MS_LFSR_8bit` (cell con layout TV1), ghép cell của TV1/TV2/TV3, cập nhật `dien_tich.json` |
| `scripts/layout/tv3access.py` | điểm nối Via1 + đệm Metal2 cho chân chỉ có Metal1 trong cell của TV3 |
| `scripts/layout/assura.sh` | DRC / LVS trên GDS |
| `ade/sau_layout/rcx_dfii.sh`, `tv4_cfg.il` | LVS + RCX ra `av_extracted`, config sau layout cho ADE L |
