# BÁO CÁO TIẾN ĐỘ: THIẾT KẾ TSPC D FLIP-FLOP CÓ RESET / SET (TV2)

Nguyễn Phước An (TV2) · Nhánh Git: `cell/TSPC_DFF(2)` · gpdk090, VDD = 1,2 V · Cadence Virtuoso IC6.1.5, Spectre, Assura 4.1 · Thư viện: `cadence/TV2_TSPC` · Trạng thái: **đã có schematic, symbol, layout, av_extracted; DRC 0, LVS Match; test ADE L trước và sau layout; PVT 45 điểm**

## 1. Tóm tắt việc đã làm

| Hạng mục | Kết quả | Minh chứng |
|---|---|---|
| Schematic và Symbol `TSPC_DFF_R` (Reset bất đồng bộ) và `TSPC_DFF_S` (Set bất đồng bộ) | 15 transistor mỗi cell (gồm 2 keeper), một pha clock; schematic nối dây thật, schCheck 0 lỗi | Hình 2.1 đến 2.4; `cadence/TV2_TSPC` |
| Chức năng | 11/11 vector ở NN, SS, FF, trước và sau layout (ADE L) | Bảng 3.1, Hình 3.2; `KET_QUA_ADE_L.md` |
| Đặc tính định thời, công suất, f_max | t_pcq, setup/hold, PDP/EDP, bộ chia 2, chuỗi 2 FF | Bảng 3.2, Hình 3.1; `Tuan2/` |
| Layout | R 8,91 × 2,76 µm = 24,59 µm²; S 8,10 × 2,76 µm = 22,36 µm² (canh theo khung chung của nhóm) | Hình 4.1, 4.2 |
| DRC / LVS | DRC 0 luật vi phạm; LVS Schematic and Layout Match, cả hai cell | Hình 4.3, 4.4 |
| Trích ký sinh và mô phỏng sau layout | view av_extracted: 57 tụ, 51 điện trở (R), 55 tụ, 51 điện trở (S); 11/11 vector; chuỗi 8 FF | Bảng 5.1; `assura/`, `Tuan3/layout/*_rcx.scs` |
| PVT | 45 điểm, đúng ở 45/45 | Bảng 5.2; `Tuan4/data/` |
| Quét tần số 100 MHz đến 1,5 GHz, setup / hold (ADE L) | 16/16 chu kỳ đúng đến 1,5 GHz; setup / hold 40 / 30 ps sau layout | Bảng 3.3, 3.4, Hình 3.3; `KET_QUA_ADE_L.md` |
| Stick diagram | vẽ từ GDS | Hình 4.5, 4.6 |
| So sánh với MS-DFF của TV1 | ADE L cùng testbench, trước layout: transistor −42 %, công suất clock −25 đến −37 %, tổng công suất −38 đến −41 % | Bảng 6.1, 6.2; `Tuan4/SO_SANH_TV1.md`, `KET_QUA_ADE_L.md` |

## 2. Thiết kế cell và Schematic

Cell gồm bốn tầng nối tiếp, ba nút động X, Y, QB và hai keeper PMOS yếu (W = 0,12 µm, L = 0,40 µm) giữ QB và Y khi clock dừng. Reset (cell R): RST = 1 ép Y về 0 nên Q = 0 bất kể CLK. Set (cell S): SET = 1 kéo QB về 0 nên Q = 1; chỉ nhả SET khi CLK = 0. Kích thước: L = 100 nm; PMOS 480 nm; NMOS 240 nm, riêng M4, M5 là 480 nm (tỉ lệ k = 2). Stack tầng 3 đặt M7 (cổng CLK) sát QB để nút giữa không chia sẻ điện tích với QB khi CLK đổi (QB lệch 1 mV, −3 mV, 2 mV ở NN, SS, FF).

Chân: R gồm D, CLK, RST, Q, QB, VDD, GND; S gồm D, CLK, SET, Q, QB, VDD, GND.

Schematic vẽ theo cột: mỗi tầng một cột, pMOS phía trên, nMOS phía dưới, ray VDD trên và GND dưới; CLK và RST/SET đi theo hai đường bên dưới ray GND rồi lên cổng. Mọi nối bằng dây (nhãn chỉ để đọc tên net), schCheck 0 lỗi 0 cảnh báo; chân của 15 MOS khớp netlist `cells/`.

![Hình 2.1: Schematic TSPC_DFF_R (ảnh chụp Virtuoso)](anh/schematic/TSPC_DFF_R.png)

![Hình 2.2: Symbol TSPC_DFF_R](anh/symbol/TSPC_DFF_R.png)

![Hình 2.3: Schematic TSPC_DFF_S](anh/schematic/TSPC_DFF_S.png)

![Hình 2.4: Symbol TSPC_DFF_S](anh/symbol/TSPC_DFF_S.png)

## 3. Mô phỏng chức năng và đặc tính

### 3.1 Chức năng

Testbench 11 vector, 500 MHz, tải FO4: mức logic nghiêm ngặt (Q ≥ 0,9·VDD hoặc ≤ 0,1·VDD khi lấy mẫu), D giữ nhiều chu kỳ, RST/SET ép khi CLK = 0 và CLK = 1, rồi nhả.

| Cell | NN | SS | FF |
|---|---|---|---|
| `TSPC_DFF_R` | PASS 11/11 | PASS 11/11 | PASS 11/11 |
| `TSPC_DFF_S` | PASS 11/11 | PASS 11/11 | PASS 11/11 |

### 3.2 Định thời và công suất (NN, 27 °C, tải FO4 trên Q và QB, clock dốc 50 ps)

| Cell | t_pcq lên / xuống (ps) | Setup xấu nhất NN / SS / FF (ps) | T_min bộ chia 2, nối QB → D, NN / SS / FF (ps) | P_avg 1 GHz, D ngẫu nhiên (µW) |
|---|---|---|---|---|
| R | 82,6 / 92,7 | 30 / 50 / 30 | 150 / 220 / 120 | 9,62 |
| S | 88,3 / 121,0 | 30 / 50 / 30 | 180 / 250 / 140 | 9,28 |

Chuỗi 2 FF nối thẳng: T nhỏ nhất vẫn đúng là 138 ps (NN), 200 ps (SS), 111 ps (FF). Giữ dữ liệu: Q giữ đúng hơn 20 µs khi clock dừng ở 16/16 điều kiện đã thử (R và S, FF 125 °C và NN 27 °C), nên f_min dưới 50 kHz.

![Hình 3.1: t_CQ (nét liền) và t_DQ (nét đứt) theo t_DC; t_CQ phẳng rồi tăng vọt gần setup](Tuan2/img/tcq_tdq_tdc.png)

### 3.3 Test lại trong Virtuoso ADE L (trước và sau layout)

Mọi testbench dựng thành schematic `TB_*` trong `TV2_TSPC`, chạy trong ADE L; số đọc ở bảng Outputs, bảng từng vector in ra CIW (`log/`). Sau layout dùng view `av_extracted`. MOS có as/ad tính theo W (callback CDF), Q và QB tải FO4. Chi tiết: `KET_QUA_ADE_L.md`, cách chạy: `HUONG_DAN_TEST.md`.

![Hình 3.2: ADE L và ViVA, TB_TSPC_DFF_R ở NN: 11/11 vector đúng với một pha CLK](anh/ade_l/TSPC_DFF_R_NN.png)

Bảng 3.3: quét tần số, NN (D theo mẫu 16 chu kỳ; P clock = VDD × điện tích nạp vào chân CLK).

| Cell | f | Đúng | t_pcq lên / xuống trước / sau layout (ps) | P_avg trước / sau layout (µW) | P clock trước / sau layout (µW) |
|---|---|---|---|---|---|
| R | 100 MHz | 16/16 | 67,6 / 64,2 ; 78,8 / 76,4 | 1,76 / 2,04 | 0,44 / 0,64 |
| R | 500 MHz | 16/16 | 67,6 / 64,3 ; 78,8 / 76,4 | 7,37 / 8,75 | 2,17 / 3,19 |
| R | 1 GHz | 16/16 | 67,7 / 64,3 ; 79,1 / 76,4 | 14,37 / 17,12 | 4,32 / 6,37 |
| R | 1,5 GHz | 16/16 | 68,0 / 64,2 ; 79,4 / 76,4 | 21,36 / 25,49 | 6,49 / 9,55 |
| S | 100 MHz | 16/16 | 69,1 / 83,8 ; 82,0 / 100,0 | 1,92 / 2,22 | 0,44 / 0,61 |
| S | 500 MHz | 16/16 | 69,1 / 83,9 ; 82,1 / 100,1 | 8,20 / 9,71 | 2,19 / 3,06 |
| S | 1 GHz | 16/16 | 69,3 / 83,9 ; 82,4 / 100,1 | 16,05 / 19,08 | 4,37 / 6,11 |
| S | 1,5 GHz | 16/16 | 69,6 / 83,8 ; 82,9 / 100,0 | 23,90 / 28,44 | 6,56 / 9,17 |

Bảng 3.4: setup và hold, NN (t_CQ không quá 1,1 lần giá trị chuẩn, bước 10 ps, hướng xấu là D xuống).

| Cell | Setup trước / sau layout (ps) | Hold trước / sau layout (ps) |
|---|---|---|
| R | 30 / 40 | 20 / 30 |
| S | 30 / 40 | 20 / 30 |

![Hình 3.3: t_CQ theo t_DC trong ViVA, TSPC_DFF_R sau layout (đường đỏ D lên, vàng D xuống)](anh/ade_l/TSPC_DFF_R_setup_NN_post_curve.png)

## 4. Layout, DRC và LVS

Mỗi cell cao 2,76 µm: hàng pMOS ở trên, hàng nMOS ở dưới; GND Metal1 ở mép dưới, VDD Metal1 ở mép trên (rộng 0,24 µm); chân tín hiệu Metal1; dây Metal1 và Metal2.

![Hình 4.1: Layout TSPC_DFF_R (Virtuoso Layout Suite)](anh/layout/TSPC_DFF_R.png)

![Hình 4.2: Layout TSPC_DFF_S (Virtuoso Layout Suite)](anh/layout/TSPC_DFF_S.png)

| Cell | Kích thước (µm) | Diện tích (µm²) | Số cột cổng | DRC | LVS |
|---|---|---|---|---|---|
| R | 8,91 × 2,76 | 24,59 | 11 | 0 luật vi phạm | Match |
| S | 8,10 × 2,76 | 22,36 | 10 | 0 luật vi phạm | Match |

![Hình 4.3: Layout và kết quả Assura DRC, LVS, TSPC_DFF_R (0 / 6800 luật vi phạm, LVS matched)](anh/drc_lvs/TSPC_DFF_R.png)

![Hình 4.4: Layout và kết quả Assura DRC, LVS, TSPC_DFF_S](anh/drc_lvs/TSPC_DFF_S.png)

Ngày 06/12/2026 layout được canh theo khung chung của nhóm: bề rộng nới lên bội của bước cột 0,27 µm (R 8,68 → 8,91 µm, S 8,00 → 8,10 µm), contact trên ray đặt theo lưới cột, pin D và RST / SET nối dài lên y = 1,95 µm cho router, đáy Nwell từ 1,32 lên 1,38 µm. Transistor và W/L không đổi. Sau đó DRC, LVS (so với CDL `Tuan3/layout/*.cdl`) và RCX chạy lại; báo cáo Assura: `assura/`. Bản gốc giữ trong `ban_khung_goc/`.

![Hình 4.5: Stick diagram TSPC_DFF_R (vẽ từ GDS)](anh/stick/TSPC_DFF_R.png)

![Hình 4.6: Stick diagram TSPC_DFF_S](anh/stick/TSPC_DFF_S.png)

## 5. Sau layout và PVT

### 5.1 Mô phỏng sau layout (Assura RCX, netlist trích RC)

| Cell | Transistor | Tụ ký sinh | t_pcq NN, lên / xuống (ps) | t_pcq SS, lên / xuống (ps) | t_pcq FF, lên / xuống (ps) | Glitch tĩnh lớn nhất ở Q (mV) |
|---|---|---|---|---|---|---|
| R | 15 | 55 | 75,7 / 74,6 | 105,2 / 104,6 | 59,9 / 58,2 | 1 |
| S | 15 | 54 | 78,9 / 97,3 | 109,9 / 138,8 | 62,3 / 75,0 | 3 |

Bảng 5.1 là số của Tuần 3 trên layout gốc (8,68 / 8,00 µm, netlist `Tuan3/layout/*_rcx.scs`). Số ADE L trên layout đã canh khung ở `KET_QUA_ADE_L.md` mục 2.

Chức năng sau layout đúng 11/11 vector ở NN, SS, FF. Chuỗi 8 FF nối thẳng (7 R và 1 S, tải FO4): dịch đúng ở cả ba góc khi cạnh clock từ 200 ps trở xuống; ở cạnh 400 ps sai ở NN và FF, đúng ở SS.

### 5.2 PVT 45 điểm (sau layout)

| | R | S |
|---|---|---|
| Điểm đúng chức năng | 45/45 | 45/45 |
| t_pcq NN, 1,2 V, 27 °C (ps) | 75,9 | 97,4 |
| t_pcq xấu nhất, SS, 0,8 V, 125 °C (ps) | 259,9 | 333,9 |
| t_pcq tốt nhất, FF, 1,2 V, 0 °C (ps) | 54,8 | 69,1 |
| T_min bộ chia 2, NN (ps) | 130 | 130 |
| T_min bộ chia 2, SS, 0,8 V, 125 °C (ps) | 500 | 500 |

## 6. So sánh với MS-DFF của TV1 (trước layout)

Cùng điều kiện: NN, 27 °C, có `as/ad`, Q tải FO4, QB hở. MS-DFF tính 26 transistor cộng 2 transistor của inverter clock ngoài.

| Chỉ tiêu | R | S | MS-DFF | TSPC thấp hơn |
|---|---|---|---|---|
| Transistor | 15 | 15 | 26 (+2) | 42% |
| Diện tích cổng W×L (µm²) | 0,600 | 0,600 | 1,128 | 47% |
| t_pcq lên / xuống NN (ps) | 45,9 / 50,3 | 47,3 / 61,4 | 60,0 / 79,1 | 20 đến 38% |
| Setup xấu nhất NN (ps) | 20 | 20 | 50 | 60% |
| T_min bộ chia 2 (QB → D), NN (ps) | 90 | 110 | 160 | 31 đến 44% |
| P_avg 1 GHz, D ngẫu nhiên (µW) | 4,51 | 4,43 | 4,78 (gồm inverter clock) | 6 đến 7% |
| P_avg 1 GHz, D = 0101 (µW) | 12,03 | 12,26 | 24,38 | 50 đến 51% |
| P_avg 1 GHz, D toàn 0 (µW) | 6,91 | 6,69 | 1,80 | TSPC cao hơn 272 đến 284% |

Công suất phụ thuộc mạnh vào mẫu D nên không kết luận một con số chung. Số đo thô và netlist MS-DFF dùng để so sánh nằm trong `Tuan4/so_sanh/`. Số trong mục 3.2 và 5 đo trong điều kiện khác (tải FO4 cả trên QB, chưa có `as/ad` ở Tuần 1 và 2), nên chậm hơn số trong mục này; không so trực tiếp hai bảng.

Bảng 6.2: đo lại trong ADE L (`TB_SO_SANH_TV1`): R, S và schematic `MS_DFF_SetReset` của TV1 trong một testbench, 1 GHz, D theo mẫu 16 chu kỳ, mỗi cell một nguồn VDD và một nguồn CLK riêng; công suất clock của MS-DFF gồm inverter tạo CLKB.

| Góc | Cell | t_pcq lên / xuống (ps) | P cell (µW) | P clock (µW) | Tổng (µW) |
|---|---|---|---|---|---|
| NN | R | 46,1 / 50,7 | 8,58 | 4,30 | 12,88 |
| NN | S | 47,6 / 61,9 | 8,60 | 4,34 | 12,94 |
| NN | MS-DFF | 61,3 / 80,7 | 15,22 | 6,20 | 21,41 |
| SS | R / S / MS-DFF | 63,3 / 71,3; 65,5 / 88,4; 84,9 / 111,5 | 8,13; 8,12; 14,34 | 4,16; 4,20; 5,59 | 12,29; 12,32; 19,93 |
| FF | R / S / MS-DFF | 36,6 / 39,3; 37,7 / 47,6; 48,6 / 64,1 | 9,26; 9,32; 16,30 | 4,44; 4,50; 7,01 | 13,70; 13,82; 23,31 |

So với MS-DFF: công suất clock thấp hơn 25 đến 37 % (R ở NN: 31 %), tổng công suất thấp hơn 38 đến 41 %, t_pcq thấp hơn 21 đến 39 %. Mức giảm công suất clock ở NN và SS thấp hơn mục tiêu 35 đến 50 % của kế hoạch, vì chân CLK của TSPC nối vào 4 cổng MOS rộng (480 nm), còn cổng truyền của MS-DFF chỉ rộng 120 nm. t_pcq khớp Bảng A trong khoảng 0,5 ps.

![Hình 6.1: ADE L và ViVA, TB_SO_SANH_TV1 ở NN: QR, QS, QM đúng 16/16 chu kỳ](anh/ade_l/SO_SANH_TV1_NN.png)

## 7. Đối chiếu việc được giao và chuẩn TV3

| Việc trong kế hoạch | Trạng thái | Tệp |
|---|---|---|
| Schematic và Symbol cell TSPC | Hoàn thành (schematic vẽ lại bằng dây thật) | `cadence/TV2_TSPC`, `anh/schematic/`, `anh/symbol/` |
| Tuần 1: chức năng, W/L chống chia sẻ điện tích | Hoàn thành | `Tuan1/` |
| Tuần 2: t_pcq, setup, hold, công suất, f_max; bảng so với TV1 | Hoàn thành | `Tuan2/`, `Tuan4/SO_SANH_TV1.md` |
| Testbench ADE L: t_setup, t_hold, t_pcq, P_avg quét 100 MHz đến 1,5 GHz; công suất clock so với TV1 | Hoàn thành | `KET_QUA_ADE_L.md`, `anh/ade_l/`, `log/` |
| Tuần 3: layout, DRC 0, LVS Match, diện tích | Hoàn thành | `Tuan3/`, `anh/` |
| Tuần 4: PVT, bản nháp Chương 3 | Hoàn thành | `Tuan4/` |
| Stick diagram | Hoàn thành | `anh/stick/` |
| View `av_extracted` trong thư viện; ảnh dạng sóng chụp từ ViVA | Hoàn thành | `cadence/TV2_TSPC`, `anh/ade_l/`, `anh/viva_ade/` |
| Slide phần TV2 | Chưa làm | |

Đối chiếu với TV3: chiều cao cell 2,76 µm, ray Metal1 0,24 µm, chân Metal1, tên chân VDD/GND, bề rộng theo bước cột 0,27 µm và đáy Nwell 1,38 µm đều trùng (sau khi canh khung ngày 06/12/2026). Ghép thử hai DFF sát các cell TV3 trong ba hàng (hàng giữa lật, dùng chung ray): Assura DRC 0 luật vi phạm, LVS Match (128 MOS, không chân tín hiệu nào bị chập); ghép thêm với cell của TV1 (`INV_QB`, `NOR`, `TG`) và TV4 (`INV_CLK`, `DFF_MS_TMP`) cũng cho DRC 0, LVS Match (148 MOS); bản `TSPC_DFF_R` trong thư viện của TV5 trùng hoàn toàn với bản này; cùng ô ghép với layout gốc có 76 lỗi contact trên ray dùng chung (README, mục "Ghép thử với cell của TV3"; `anh/ghep_tv3/`). Còn khác: chân Reset tên `RST` (kế hoạch ghi `RESET`), cần nhóm thống nhất trước khi ghép dải 8 bit với TV4.

## 8. Cách kiểm lại

```
cd Nguyen_Phuoc_An/cadence && virtuoso &
```

Library Manager → `TV2_TSPC` → `TSPC_DFF_R` hoặc `TSPC_DFF_S` → các view `schematic`, `symbol`, `layout`, `av_extracted`; testbench `TB_*` mở bằng ADE L theo `HUONG_DAN_TEST.md`. Cần gpdk090 v4.6; sửa đường dẫn trong `cadence/cds.lib` nếu cài ở nơi khác. Số liệu chi tiết nằm trong `Tuan1/` đến `Tuan4/` (mỗi báo cáo có bản `.md` và `.pdf`); bản tổng hợp cấu trúc thư mục ở `README.md`.
