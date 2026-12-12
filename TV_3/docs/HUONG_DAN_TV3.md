# Hướng dẫn TV3: cell, testbench, cách mô phỏng

Công nghệ gpdk090, VDD 1,2 V, L = 0,1 µm cho mọi transistor. Chân nguồn thống nhất của nhóm: VDD, GND.

## 1. Thư mục
| Thư mục | Nội dung |
|---|---|
| `cadence/` | thư viện Virtuoso (schematic, symbol, layout, av_extracted) và `cds.lib` |
| `cells/<CELL>/<CELL>.scs` | netlist cell (subckt) |
| `cells/<CELL>/tb_<CELL>.scs`, `.exp` | testbench cell và bảng giá trị mong đợi |
| `cells/cells.scs` | include chung các cell cơ bản |
| `blocks/` | khối ghép: XORTAP8, ZERO7, V2 (CFSR_FB), V5 (CFSR_FB_OPT), V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3), V8 (CFSR_FB_OPT4) đến V38 (OPT19) và bản đối chứng |
| `tb/` | testbench khối và testbench so sánh XOR (`*_cmp`), mỗi cái có bản NN/SS/FF |

## 2. Giới thiệu cell

### Cổng cơ bản
| Cell | Hàm | T | Kích thước (W, µm) | Ghi chú |
|---|---|---|---|---|
| INV_X1 | Y = !A | 2 | N 0,12 / P 0,24 | P gấp đôi N để cân bằng sườn lên/xuống |
| NAND2_X1 | Y = !(A.B) | 4 | N 0,24 nối tiếp / P 0,24 song song | N nối tiếp nên rộng gấp đôi |
| NOR2_X1 | Y = !(A+B) | 4 | N 0,12 song song / P 0,48 nối tiếp | P nối tiếp (p1) rộng gấp 4 lần N |
| NOR3_X1 | Y = !(A+B+C) | 6 | N 0,12 song song / P 0,48 nối tiếp 3 tầng | dùng trong ZERO7, V5 (CFSR_FB_OPT) |
| AOI21_X1 | Y = !(A1.A2 + B) | 6 | N A1-A2 0,24 nối tiếp, B 0,12 / P 0,48 | dùng trong V5 (CFSR_FB_OPT) |
| NOR3_LP | Y = !(A+B+C) | 6 | N 0,12 / P 0,36 nối tiếp | dùng trong V6 (CFSR_FB_OPT2) |
| NOR3_LP30 | Y = !(A+B+C) | 6 | N 0,12 / P 0,30 nối tiếp | dùng trong V7 (CFSR_FB_OPT3) |
| AOI21_LP | Y = !(A1.A2 + B) | 6 | như AOI21_X1, P 0,36 | dùng trong V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3) |

### Cổng XOR2 (Y = A ^ B)
| Cell | Kiểu | T | Tổng W | Nguyên lý |
|---|---|---|---|---|
| XOR2_X1 | CMOS tĩnh | 12 | 3,60 µm | 2 inverter tạo An, Bn + cổng phức Y = !(A.B + An.Bn); ngõ ra luôn được kéo về ray |
| XOR2_TG | cổng truyền 8T | 8 | 2,16 µm | 2 inverter + 2 cổng truyền: A=0 cho B qua, A=1 cho Bn qua |
| XOR2_TG6 | cổng truyền 6T | 6 | 1,44 µm | 1 inverter (An) + 1 cổng truyền + cặp MP1/MN1 lấy nguồn từ A/An đảo B; cặp này rộng gấp đôi để kéo Y nhanh |
| XNOR2_X1 | CMOS tĩnh (Y = !(A ^ B)) | 12 | 3,60 µm | như XOR2_X1, cổng phức Y = !(A.Bn + An.B); tầng cuối của V5 (CFSR_FB_OPT) |
| XNOR2_TG | cổng truyền 8T (Y = !(A ^ B)) | 8 | 1,44 µm | A chọn giữa B và Bn qua 2 cổng truyền 0,12/0,24 µm; tầng cuối của V6 (CFSR_FB_OPT2) |
| XNOR2_TG6 | cổng truyền 6T (Y = !(A ^ B)) | 6 | 1,44 µm | như XOR2_TG6, đổi vai A/An ở cổng truyền và cặp đảo; tạo !(Q6 ^ Q7) trong V7 (CFSR_FB_OPT3) |
| XOR2_TG6B | cổng truyền 6T | 6 | 1,80 µm | XOR2_TG6 có inverter An cỡ 2 (0,24/0,48 µm); tầng cuối của V7 (CFSR_FB_OPT3) |
| XOR2_TG6_SW | cổng truyền 6T | 6 | theo wn, wp | XOR2_TG6 với cặp đảo B là biến thiết kế, dùng để quét kích thước |

XOR2_TG6 ít transistor nhất nhưng ngõ ra không phục hồi mức logic, nên không đặt hai tầng 6T nối tiếp.

### Khối ghép
| Khối | Chức năng | T |
|---|---|---|
| XORTAP8 | FB = Q0 ^ Q5 ^ Q6 ^ Q7 (đa thức 1 + x + x^6 + x^7 + x^8): tầng 1 hai XOR2_TG6, tầng 2 XOR2_X1 phục hồi mức | 24 |
| XORTAP8_CMOS | bản đối chứng, 3 XOR2_X1 | 36 |
| ZERO7 | Z = 1 khi Q0..Q6 = 0: NOR(NAND(NOR3(Q0,Q1,Q2), NOR3(Q3,Q4,Q5)), Q6) | 20 |
| V2 (CFSR_FB) | FB = XORTAP8 ^ ZERO7: đưa trạng thái 00000000 vào chuỗi, LFSR 255 -> 256 trạng thái | 56 |
| V1 (CFSR_FB_CMOS) | bản đối chứng: XOR CMOS + cây NOR2/NAND2/INV | 74 |
| V5 (CFSR_FB_OPT) | bản tối ưu, cùng hàm V2 (CFSR_FB): FB = (Q6 ^ Q7) ^ [(Q0 ^ Q5) + NOR3(Q0,Q1,Q2).NOR3(Q3,Q4,Q6)] | 42 |
| XORTAP8_6T | đối chứng: XORTAP8 với cả 3 XOR là XOR2_TG6 | 18 |
| V3 (CFSR_FB_6T3) | đối chứng: V2 (CFSR_FB) dùng XORTAP8_6T | 50 |
| V4 (CFSR_FB_6T4) | đối chứng: V2 (CFSR_FB) với cả 4 XOR là XOR2_TG6 | 44 |
| V6 (CFSR_FB_OPT2) | cùng hàm V5 (CFSR_FB_OPT); tầng cuối XNOR2_TG, NOR3_LP, AOI21_LP | 38 |
| V8 (CFSR_FB_OPT4) .. V38 (OPT19) | 31 phiên bản tối ưu tpd tuần 3, chân `Q0..Q7 Q0n..Q7n FB VDD GND` (dùng cả Q và QB của flip-flop); xem `Update.md` | 32 đến 44 |
| V34 (CFSR_FB_OPT16) | bản chọn tuần 3: FB = Q7 ⊕ OAI21(NAND3(Q5n,Q1n,Q2n), NAND3(Q3n,Q4n,Q6n), (Q5 ⊕ Q6) ⊕ Q0n); có layout (thư viện TV3_L4) | 35 |
| V7 (CFSR_FB_OPT3) | bản chọn tuần 1-2, tối ưu theo tải thật (ngõ D flip-flop TSPC): XNOR2_TG6 cho !(Q6 ^ Q7), tầng cuối XOR2_TG6B, NOR3_LP30, AOI21_LP | 36 |

Số liệu trễ, năng lượng và so sánh: `KET_QUA_TV3.md`.

## 3. Testbench

Mỗi testbench cell có cùng cấu trúc:
- model `gpdk090.scs section=NN` (đổi thành SS / FF cho corner chậm / nhanh);
- nguồn `Vvdd` 1,2 V, `Vgnd` 0 V;
- ngõ vào là nguồn PWL, mỗi vector giữ 500 ps, sườn 20 ps; dãy vector đi qua mọi tổ hợp và mỗi lần đổi một ngõ vào;
- DUT `XDUT`, ngõ ra Y tải 4 INV_X1 (FO4);
- phân tích `tran`, `maxstep=1p`, `errpreset=conservative`, lưu ngõ vào và Y.

| Testbench | Vector |
|---|---|
| tb_INV_X1 | A: 0 1 0 |
| tb_NAND2_X1, tb_NOR2_X1, tb_XOR2_X1, tb_XOR2_TG, tb_XOR2_TG6 | AB: 00 10 00 01 11 10 11 01 00 |
| tb_NOR3_X1 | ABC: 000 100 110 010 011 111 101 001 000 |
| tb_AOI21_X1 | A1 A2 B: 000 100 110 010 011 111 101 001 000 |
| tb_XNOR2_X1 | AB: như tb_XOR2_X1, Y mong đợi đảo lại |
| tb/tb_XOR2_*_cmp | 9 vector, ngõ vào qua 2 INV đệm, có đo năng lượng |
| tb/tb_XORTAP8*, tb/tb_CFSR_FB* | 16 / 256 tổ hợp, ngõ vào qua 2 INV đệm; `*_tai` dùng tải thật 2 INV_X1 ở FB |
| tb/tb_CFSR_FB_<bản>_1ns | 256 trạng thái, 1 ns mỗi trạng thái, Qn lấy giữa 2 INV đệm, FB tải 2 INV_X1; chạy `spectre tb_CFSR_FB_OPT16_1ns.scs`, đo tp tại 0,6 V |
| tb/tb_CFSR_FB_<O16/O13/O15/O11>_PL_1ns, `_3H_PL_1ns` | như trên, khối thay bằng netlist RCX sau layout (1 hàng / 3 hàng) |

File `.exp` cạnh testbench ghi giá trị mong đợi của Y ở cuối mỗi vector:
```
T 5e-10          chu kỳ vector (s)
MARGIN 1e-11     lấy mẫu tại (k+1)T - MARGIN
STRICT 1         mức ra phải cách ray <= 10% VDD
OUT Y
V <k> <đo trễ 0|1> <Y mong đợi> ; <mô tả>
```

## 4. Chạy test (Virtuoso ADE L + ViVA)

Mọi test chạy trong Virtuoso, không dùng lệnh spectre ngoài: testbench là schematic `TB_<tên>` trong `TV3_CELLS`,
mỗi testbench có state ADE L cho NN / SS / FF (trước layout) và view `post` + state `ade_<corner>_post` (sau layout).

1. Chuẩn bị một lần: [HUONG_DAN_TEST.md](HUONG_DAN_TEST.md) mục 0 (chép `cadence/`, `tb/`, `cells/*/tb_*` vào `~/TSPC_TV3`).
2. `cd ~/TSPC_TV3/cadence && virtuoso &`; CIW: `load("~/TSPC_TV3/tb_ade/tb_ade.il")`.
3. Mở `TV3_CELLS / TB_<tên> / schematic` (hoặc view `post`), Launch > ADE L, Session > Load State > Cellview > `ade_NN`.
4. Netlist and Run. Bảng Outputs: số vector đúng, trễ lớn nhất, công suất, năng lượng, từng vector (1 = đúng).
   CIW in bảng từng vector (mong đợi / thực tế). ViVA: Results > Direct Plot.

Cách đo và vì sao (tụ ký sinh, năng lượng, mức điện áp, dòng, trễ), từng bước ADE L: [HUONG_DAN_TEST.md](HUONG_DAN_TEST.md).
Công thức vào/ra và cách test riêng từng cell / khối: thư mục [huong_dan/](huong_dan/).
Kết quả: `KET_QUA_TV3.md` mục "Test bằng ADE L"; ảnh `anh/ade_l/`, `anh/viva_ade/`; log CIW `log/`.

## 5. Layout, extracted và mô phỏng sau layout

| Nội dung | Vị trí |
|---|---|
| Layout + av_extracted 9 cell lá, gồm AOI21_X1, XNOR2_X1 (và FILL1/2/4/8 lấp chỗ trống) | `cadence/TV3_CELLS` |
| Layout + av_extracted 6 khối (XORTAP8, ZERO7, V2 (CFSR_FB), V5 (CFSR_FB_OPT), bản CMOS) | `cadence/TV3_CELLS` (cell con và via: `cadence/TV3_BLK`) |
| Layout + av_extracted 2 phương án đối chứng (V3 (CFSR_FB_6T3), V4 (CFSR_FB_6T4)) | `cadence/TV3_CELLS` (cell con và via: `cadence/TV3_BLK6`), GDS trong `layout/gds/` |
| V6 (CFSR_FB_OPT2) và 3 cell mới (XNOR2_TG, NOR3_LP, AOI21_LP): schematic, symbol, layout, av_extracted; testbench TB_CFSR_FB_OPT2 (view `post` sau layout), TB_XNOR2_TG, TB_XNOR2_TG_CMP, TB_NOR3_LP, TB_AOI21_LP | `cadence/TV3_CELLS` (cell con và via của khối: `cadence/TV3_BLKO2`), netlist `blocks/CFSR_FB_OPT2.scs`, `cells/XNOR2_TG`, `cells/NOR3_LP`, `cells/AOI21_LP`; GDS, CDL, RCX trong `layout/`; kết quả `docs/KET_QUA_TV3.md` mục 16 |
| V7 (CFSR_FB_OPT3) và 3 cell mới (XNOR2_TG6, XOR2_TG6B, NOR3_LP30): schematic, symbol, layout, av_extracted; testbench TB_CFSR_FB_OPT3, TB_CFSR_FB_OPT3_TAI, TB_CFSR_FB_OPT2_TAI (tải thật, view `post` sau layout), TB_XNOR2_TG6, TB_XOR2_TG6B, TB_NOR3_LP30 | `cadence/TV3_CELLS` (cell con và via của khối: `cadence/TV3_BLKO3`), netlist `blocks/CFSR_FB_OPT3.scs`, `cells/XNOR2_TG6`, `cells/XOR2_TG6B`, `cells/NOR3_LP30`; GDS, CDL trong `layout/`; kết quả `docs/KET_QUA_TV3.md` mục 17 |
| Màu dây schematic: ngõ vào xanh lá, ngõ ra đỏ, dây nối trong giữa các cell và transistor cam, VDD và GND giữ màu mặc định | schematic của 20 cell và khối trong `cadence/TV3_CELLS`; ảnh mẫu `anh/schematic_mau/CFSR_FB_OPT.png` |
| Symbol cổng logic theo hình dạng IEEE Std 91-1984: INV tam giác có vòng tròn, NAND chữ D, NOR khiên, XOR khiên có cung kép, XNOR thêm vòng tròn, AOI21 ghép AND vào NOR; khối lớn (ZERO7, XORTAP8, V2 (CFSR_FB)) giữ khung chữ nhật có tên. Pin Y đặt giữa thân để chân ra thẳng (cổng 2 ngõ vào y = 0,375; NOR3, AOI21 y = 0,5), dây Y trong schematic cha nối thêm một đoạn ngắn tới chỗ cũ; ADE L cho kết quả như cũ | symbol của 11 cell trong `cadence/TV3_CELLS`; ảnh mẫu `anh/schematic_mau/symbol_ieee.png` |
| XOR2_X1 bản nén 15 cột (so sánh với XOR2_X1 17 cột) | `cadence/TV3_OPT` |
| Layout 4 bản tuần 3 (V34 (OPT16), V28 (OPT13), V31 (OPT15), V24 (OPT11)): 20 cell lá thư viện TV3_L4 và 8 khối P&R (1 hàng, `_3H` 3 hàng) | GDS `layout/gds/CFSR_FB_O*.gds` và `*_O1[1356].gds`, CDL `layout/cdl/`, DRC/LVS `layout/assura/`, RCX `layout/rcx/`; kết quả `docs/KET_QUA_TV3.md` mục 21. Xem trong Virtuoso: File > Import > Stream vào một thư viện mới gắn gpdk090 |
| GDS từng cell và từng khối (khối đã gộp cell lá) | `layout/gds/` |
| Báo cáo DRC/LVS | `layout/assura/`, `layout/assura/cell_view/`, ảnh `anh/drc_lvs/` |
| Ảnh layout | `layout/hinh/` |
| Netlist trích ký sinh (Spectre) và testbench sau layout | `layout/rcx/` |

Mở xem: `cd cadence && virtuoso &` (cần gpdk090 v4.6, sửa đường dẫn trong `cadence/cds.lib` nếu cài nơi khác), Library Manager -> `TV3_CELLS` hoặc `TV3_BLK` -> view `layout` / `av_extracted`.
Khuôn cell: cao 2,76 µm, bước cột 0,27 µm, ray GND (dưới) và VDD (trên) Metal1 rộng 0,24 µm, chân tín hiệu Metal1.
Cell khác nhóm làm cùng khuôn này thì xếp liền hàng với cell TV3 được (dùng chung ray).

Mô phỏng sau layout: trong ADE L mở view `post` của testbench (config: khối cần thử dùng view `av_extracted`,
INV_X1 đệm/tải giữ schematic), Load State `ade_NN_post`, Run. Bản XOR2_X1 nén: `TB_XOR2_X1_OPT_CMP`, `TB_XOR2_X1_OPT_FO8`, view `post`.
Vòng kín CFSR (khối sau layout + flip-flop mẫu): `TB_CFSR_LOOP`, view `post`, xem [huong_dan/CFSR_LOOP.md](huong_dan/CFSR_LOOP.md).
Netlist RCX dạng Spectre trong `layout/rcx/` giữ để đối chiếu với view `av_extracted`.

## 6. Thành viên khác dùng thư viện TV3

Thêm vào `cds.lib` của mình (thay `<repo>` bằng đường dẫn đã clone). Ba dòng đầu đủ cho cell lá và các khối cũ; layout của CFSR_FB_6T3/6T4, V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3) cần thêm TV3_BLK6, TV3_BLKO2, TV3_BLKO3:
```
DEFINE TV3_CELLS <repo>/Vo_Minh_Tam/cadence/TV3_CELLS
DEFINE TV3_BLK <repo>/Vo_Minh_Tam/cadence/TV3_BLK
DEFINE TV3_OPT <repo>/Vo_Minh_Tam/cadence/TV3_OPT
DEFINE TV3_BLK6 <repo>/Vo_Minh_Tam/cadence/TV3_BLK6
DEFINE TV3_BLKO2 <repo>/Vo_Minh_Tam/cadence/TV3_BLKO2
DEFINE TV3_BLKO3 <repo>/Vo_Minh_Tam/cadence/TV3_BLKO3
```
Schematic: Create -> Instance -> `TV3_CELLS`, view `symbol`. Layout: cùng thư viện, view `layout`.

| Tên trong kế hoạch | Cell | Chân |
|---|---|---|
| INV | INV_X1 | A, Y, VDD, GND |
| NAND2 | NAND2_X1 | A, B, Y, VDD, GND |
| NOR2 | NOR2_X1 | A, B, Y, VDD, GND |
| XOR2 CMOS 12T | XOR2_X1 | A, B, Y, VDD, GND |
| XOR2 TG 8T / 6T | XOR2_TG / XOR2_TG6 | A, B, Y, VDD, GND |
| Mạng XOR hồi tiếp | XORTAP8 | Q0, Q5, Q6, Q7, FB, VDD, GND |
| CFSR | V7 (CFSR_FB_OPT3) (TV4 đang dùng; các bản cũ V2 (CFSR_FB), V5 (CFSR_FB_OPT), V6 (CFSR_FB_OPT2) cùng chân) | Q0..Q7, FB, VDD, GND |

Nối FB vào ngõ D của flip-flop Q0. Mô phỏng vòng kín mẫu: testbench `TB_CFSR_LOOP` (view `post`) trong ADE L, xem [huong_dan/CFSR_LOOP.md](huong_dan/CFSR_LOOP.md).
