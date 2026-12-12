# 4. Kết quả

[← 3. Mô phỏng](3_mo_phong.md) · [README](../README.md) · [5. Layout →](5_layout.md)

**Điều kiện:** ADE L (Virtuoso IC 6.1.5, Spectre MMSIM 12.1), gpdk090, 27 °C, VDD 1,2 V, T = 2 ns (500 MHz), 300 cạnh clock (301 vector, qua trọn chu kỳ 255). Mỗi Q tải 1 INV_X1; trong LT-RTPG mỗi V_i tải 4 INV_X1. Clock `vpulse` sườn 20 ps đi qua 2 INV_CLK đệm, cấp từ nguồn riêng. Cách đo ở [3. Mô phỏng](3_mo_phong.md).
**Trễ** = trễ CLK→Q lớn nhất trên mọi vector, tính từ giữa sườn clock lý tưởng (đã gồm 2 tầng đệm).
Cell TV3 commit `435f6f0`; TSPC_CFSR_8bit dùng V34 (`CFSR_FB_O16`, thư viện `TV3_L4` commit `6ce0f07`) và `TSPC_DFF_R_OPT` của TV2 (commit `eb113b4`). Bản TSPC (LFSR, LT-RTPG) dùng flip-flop tối ưu của TV2 từ 12/12/2026: FF0 `TSPC_DFF_S_OPT`, các FF khác `TSPC_DFF_R_OPT` (commit `eb113b4`); trước đó là TSPC_DFF_R/S (`25fc686`), số liệu bản cũ lưu ngoài repo. Bản MS dùng flip-flop của TV1 (MS_DFF_SetReset 26T, commit `fa999e9`, thân pMOS NOR nối VDD theo commit `069a482`).

Số liệu gốc: [`ade/so_lieu/`](../ade/so_lieu/) (CSV mỗi lượt chạy, bảng gộp [`TONG_HOP.md`](../ade/so_lieu/TONG_HOP.md)). Ảnh ADE L và ViVA của mọi testbench: [`images/ade/`](images/ade/).

## 4.1. Chức năng: 21/21 testbench PASS 301/301

| Mạch | T | Trễ NN / SS / FF (ps) | P_DUT NN / SS / FF (µW) | P_clock NN (µW) | Kết quả |
|---|---:|---|---|---:|---|
| MS_LFSR_8bit (cell TV1) | 234 | 126,4 / 177,0 / 99,4 | 63,6 / 59,4 / 69,2 | 11,2 | PASS ×3 |
| MS_LFSR_8bit, CLKB tính vào clock (`tb_MS_LFSR_ck`) | 234 | 126,4 / 177,0 / 99,4 | 58,6 / 54,6 / 63,8 | 16,3 | PASS ×3 |
| TSPC_LFSR_8bit (S_OPT + R_OPT của TV2) | 144 | 118,1 / 164,8 / 93,3 | 42,5 / 39,2 / 46,8 | 22,6 | PASS ×3 |
| TSPC_LFSR_8bit_CMOS | 156 | 116,9 / 163,5 / 92,3 | 44,2 / 40,8 / 48,6 | 22,6 | PASS ×3 |
| TSPC_CFSR_8bit (V34 của TV3 + TSPC_DFF_R_OPT của TV2) | 155 | 126,2 / 175,2 / 100,7 | 45,5 / 42,0 / 50,0 | 22,6 | PASS ×3 |
| LFSR + LT_RTPG, LP = 0 | 144 + 362 | 215,7 / 303,3 / 169,5 | 117,8 / 105,7 / 134,1 | 39,8 | PASS ×3 |
| LFSR + LT_RTPG, LP = 1 | 144 + 362 | 200,1 / 280,6 / 157,8 | 112,9 / 101,1 / 128,9 | 39,8 | PASS ×3 |

ADE L của `tb_TSPC_LFSR_8bit` ở NN: cột Outputs cho 301 vector đúng, trễ lớn nhất 118,1 ps, P_DUT 42,5 µW, P_clk 22,6 µW, P_tải 1,3 µW.

![ADE L tb_TSPC_LFSR_8bit NN](images/ade/ade_TSPC_LFSR.png)

### Dạng sóng trong ViVA (NN, 500 MHz, 0–42 ns)

TSPC_LFSR_8bit: nhả RST, seed 01 rồi `01 03 07 0F 1F 3F 7E FC F9 F2 …`

![ViVA TSPC_LFSR_8bit](images/ade/viva_TSPC_LFSR.png)

TSPC_CFSR_8bit (V34 + TSPC_DFF_R_OPT): reset về 00 rồi `00 01 03 07 …` (đủ 256 trạng thái, kể cả 00):

![ViVA TSPC_CFSR_8bit](images/ade/viva_TSPC_CFSR.png)

MS_LFSR_8bit dùng cell `MS_DFF_SetReset` của TV1: cùng chuỗi như bản TSPC.

![ViVA MS_LFSR_8bit](images/ade/viva_MS_LFSR.png)

LT-RTPG tắt và bật (ngõ ra V[7:0] tới CUT): khi LP = 1 các bit lật thưa hơn hẳn.

![ViVA LT-RTPG LP=0](images/ade/viva_LT_LP0.png)

![ViVA LT-RTPG LP=1](images/ade/viva_LT_LP1.png)

Ảnh ADE L và ViVA của các testbench còn lại (`ade_*.png`, `viva_*.png`) cùng thư mục [`images/ade/`](images/ade/).

## 4.2. So sánh ở NN

| Trước layout, NN, 500 MHz | MS_LFSR_8bit (TV1) | TSPC_LFSR_8bit (S_OPT/R_OPT, TV2) | TSPC so với MS |
|---|---:|---:|---:|
| Transistor khối / mỗi flip-flop | 234 / 26 | 144 / 15 | −38,5 % / −42,3 % |
| MOS nối CLK/CLKB (gồm inverter tạo CLKB) | 66 | 32 | −51,5 % |
| Trễ CLK→Q lớn nhất | 126,4 ps | 118,1 ps | −6,6 % |
| P_DUT (logic, không gồm tạo CLKB) | 58,6 µW | 42,5 µW | −27,4 % |
| P mạng clock (2 INV_CLK đệm + inverter tạo CLKB) | 16,3 µW | 22,6 µW | +38,8 % |
| **P_DUT + P_clock** | **74,8 µW** | **65,1 µW** | **−13,0 %** |
| Năng lượng mỗi chu kỳ (DUT + clock) | 0,150 pJ | 0,130 pJ | −13,0 % |
| f_max NN / SS | 4,17 / 2,94 GHz | 5,26 / 3,85 GHz | ×1,26 / ×1,31 |

Ở SS và FF tỉ lệ gần như giữ nguyên: tổng công suất −13,1 % (SS) và −13,0 % (FF), trễ −6,9 % và −6,1 %.

So với bản dùng flip-flop gốc TSPC_DFF_S/R của TV2 (đo cùng cách trước khi đổi, 12/12/2026: 132,8 ps; 37,9 + 22,2 = 60,1 µW): bản S_OPT/R_OPT giảm trễ 11,1 % nhưng P_DUT tăng 12,2 % và P_clock tăng 1,7 % (tổng +8,3 %), vì TV2 làm rộng M9, M7, M8 và tầng ra để giảm tpd; f_max trước layout không đổi (mục 4.3).

Nhận xét:
- **Transistor và công suất logic:** TSPC thắng rõ. Mỗi flip-flop TV2 có 15T so với 26T của TV1 (4 NOR2 + 4 cổng truyền + inverter Q_bar).
- **Trễ:** với flip-flop tối ưu, TSPC nhanh hơn MS 6,6 % (bản TSPC_DFF_S/R gốc chậm hơn MS 5 %): cổng truyền của TV1 nhỏ (120 nm) nên nút trong nhẹ, Q của TV1 lấy thẳng từ NOR2; bản S_OPT/R_OPT bù lại bằng tầng ra và nhánh kéo xuống rộng hơn.
- **Mạng clock:** TSPC có ít MOS nối clock hơn một nửa nhưng mỗi MOS rộng 290–480 nm, tổng độ rộng cổng nối clock khoảng 13,8 µm (8 × 1,73 µm) so với 7,7 µm của MS (8 × 4 cổng truyền × 0,24 µm), nên tốn công suất clock hơn. Muốn giảm công suất clock cần thu nhỏ các MOS nối clock của cell TSPC (việc của TV2).

Các so sánh khác (cùng flip-flop TV2):

| So sánh | Kết quả (NN) |
|---|---|
| **XORTAP8 (24T) so với XORTAP8_CMOS (36T)**, cùng TSPC | P_DUT −3,8 % (42,5 so với 44,2 µW), nhưng trễ CLK→Q +1,0 % (118,1 so với 116,9 ps): XOR2_TG6 lấy tín hiệu thẳng từ Q nên Q0, Q5, Q6, Q7 tải nặng hơn |
| **CFSR so với LFSR** (TSPC, cùng flip-flop tối ưu) | thêm 11 transistor (V34 35T thay XORTAP8 24T), P_DUT +7,0 % (45,5 so với 42,5 µW), trễ +6,9 % (126,2 so với 118,1 ps): V34 nhận thêm 8 net QB nên tải đặt lên nút QB bên trong flip-flop; đổi lại có đủ 256 trạng thái |
| **LT-RTPG bật (LP = 1)** | công suất tải ngõ vào CUT 7,00 → 4,09 µW (**−41,6 %**; SS −44,8 %, FF −37,7 %); golden model dự đoán −50 % số bit lật; trễ lớn nhất đến V giảm 7,2 % |

## 4.3. Tần số tối đa

Mỗi điểm chạy đủ 300 chu kỳ; f_max là chu kỳ nhỏ nhất mà nó và mọi chu kỳ lớn hơn đều đúng 301/301 (bước quét 10 ps trước layout, 10–20 ps sau layout). Số liệu: [`c_fmax_truoc_layout.csv`](../ade/so_lieu/c_fmax_truoc_layout.csv), [`d_fmax_sau_layout.csv`](../ade/so_lieu/d_fmax_sau_layout.csv).

| Mạch | NN | SS | FF |
|---|---|---|---|
| MS_LFSR_8bit (cell TV1) | **4,17 GHz** (240 ps đúng, 230 ps sai) | **2,94 GHz** (340 ps đúng, 330 ps sai) | – |
| TSPC_LFSR_8bit (S_OPT/R_OPT) | **5,26 GHz** (190 ps đúng, 180 ps sai) | **3,85 GHz** (260 ps đúng, 250 ps sai) | **6,67 GHz** (150 ps đúng, 140 ps sai) |
| TSPC_CFSR_8bit (V34 + TSPC_DFF_R_OPT) | **4,00 GHz** (250 ps đúng, 240 ps sai) | **2,78 GHz** (360 ps đúng, 350 ps sai) | – |
| LFSR + LT_RTPG, LP = 0 / LP = 1 | 3,85 / 4,17 GHz | 2,78 / 3,03 GHz | – |
| MS_LFSR_8bit, sau layout | **1,32 GHz** (760 ps đúng, 740 ps sai) | **0,93 GHz** (1080 ps đúng, 1060 ps sai) | – |
| TSPC_LFSR_8bit, sau layout | **2,63 GHz** (380 ps đúng, 370 ps sai) | **1,82 GHz** (550 ps đúng, 540 ps sai) | – |
| TSPC_CFSR_8bit, sau layout | **1,96 GHz** (510 ps đúng, 500 ps sai) | **1,37 GHz** (730 ps đúng, 720 ps sai) | – |
| **LFSR + LT_RTPG, sau layout**, LP = 0 / LP = 1 | **2,27 / 2,27 GHz** (440 ps đúng, 420 ps sai) | **1,61 / 1,61 GHz** (620 ps đúng, 600 ps sai) | – |

![f_max trước layout](images/ade/bd_fmax_truoc_layout.png)

Trước layout, TSPC (TV2) đạt **1,26 lần** (NN) và **1,31 lần** (SS) tần số của MS (TV1). Đổi sang flip-flop S_OPT/R_OPT không làm f_max trước layout thay đổi (190 / 260 ps như bản TSPC_DFF_S/R gốc) dù trễ CLK→Q ở 500 MHz giảm 11 %: f_max bị giới hạn ở chỗ khác trong chu kỳ (thời gian lập của FF0 qua mạng XOR hồi tiếp), không chỉ ở trễ CLK→Q; sau layout ở SS còn giảm một bước quét (540 → 550 ps) vì dải dài thêm 3 µm; sau layout khoảng **2 lần** ở cả NN và SS ([5.5](5_layout.md#55-mô-phỏng-hậu-layout)). Khối sinh mẫu LFSR + LT_RTPG sau layout (đường giao cho TV6) chạy đúng ở cả dải mục tiêu 1,2–1,5 GHz ở mọi corner; dải TSPC_CFSR_8bit sau layout chỉ tới 1,37 GHz ở SS ([5.6](5_layout.md#56-dải-tspc_cfsr_8bit-và-lt_rtpg_8bit-04122026)).

## 4.4. So sánh khối hồi tiếp CFSR của TV3 trong thanh ghi TSPC

Thanh ghi 8 TSPC_DFF_R của TV2 lần lượt gắn 4 khối hồi tiếp của TV3: `CFSR_FB_CMOS` (74T), `CFSR_FB` (56T), `CFSR_FB_OPT` (42T), `CFSR_FB_OPT3` (36T; testbench `tb_cmp_CFSR_*`). Mỗi khối chạy hai bản: schematic và `av_extracted` của layout TV3 (config `rcx`, flip-flop vẫn là schematic). Kích thích, tải và bảng golden model giống `tb_TSPC_CFSR_8bit`. Bản chính `TSPC_CFSR_8bit` dùng V34 với `TSPC_DFF_R_OPT` (cuối mục). Cả 24 lần chạy ở 500 MHz (4 khối × 2 bản × NN/SS/FF) đều **PASS 301/301**, tức thanh ghi tự thoát khỏi 0x00 và đi đủ 256 trạng thái. Số liệu: [`a2_so_sanh_cfsr.csv`](../ade/so_lieu/a2_so_sanh_cfsr.csv), f_max trong [`c_*.csv`](../ade/so_lieu/).

| Khối hồi tiếp | T khối / thanh ghi | P_DUT NN 500 MHz (µW) | Trễ CLK→Q NN / SS / FF (ps) | f_max NN | f_max SS |
|---|---|---|---|---|---|
| CFSR_FB_CMOS | 74 / 194 | 43,79 | 118,5 / 165,3 / 93,8 | 4,76 GHz (210 ps) | 3,33 GHz (300 ps) |
| CFSR_FB | 56 / 176 | 40,91 | 123,6 / 171,0 / 98,3 | 4,55 GHz (220 ps) | 3,23 GHz (310 ps) |
| CFSR_FB_OPT | 42 / 162 | 40,21 | 122,0 / 169,0 / 96,9 | 5,00 GHz (200 ps) | 3,70 GHz (270 ps) |
| **CFSR_FB_OPT3** | **36 / 156** | **38,77** | **120,3 / 166,8 / 95,5** | **5,00 GHz** (200 ps) | 3,57 GHz (280 ps) |
| CFSR_FB_CMOS, sau layout | 74 / 194 | 49,25 | 125,6 / 175,5 / 99,2 | 3,70 GHz (270 ps) | 2,56 GHz (390 ps) |
| CFSR_FB, sau layout | 56 / 176 | 45,41 | 133,2 / 184,3 / 105,8 | 3,57 GHz (280 ps) | 2,44 GHz (410 ps) |
| CFSR_FB_OPT, sau layout | 42 / 162 | 43,96 | 129,8 / 179,8 / 103,1 | 4,17 GHz (240 ps) | 3,03 GHz (330 ps) |
| **CFSR_FB_OPT3, sau layout** | **36 / 156** | **42,31** | **128,0 / 178,3 / 101,5** | **4,17 GHz** (240 ps) | **3,03 GHz** (330 ps) |

Chu kỳ trong ngoặc là điểm nhỏ nhất còn đúng; điểm kế tiếp (−10 ps) đã sai.

![f_max: so sánh khối hồi tiếp CFSR](images/ade/bd_fmax_so_sanh_cfsr.png)

ADE L của thanh ghi với CFSR_FB_OPT3 sau layout khối (`tb_cmp_CFSR_OPT3`, config `rcx`), NN:

![ADE L cmp_OPT3_rcx](images/ade/ade_cmp_OPT3_rcx.png)

| So sánh trong thanh ghi | Schematic | Sau layout khối |
|---|---|---|
| OPT3 so với FB: transistor (khối / thanh ghi) | −35,7 % / −11,4 % | −35,7 % / −11,4 % |
| OPT3 so với FB: P_DUT NN | −5,2 % | −6,8 % |
| OPT3 so với FB: f_max NN / SS | +10,0 % / +10,7 % | +16,7 % / +24,2 % |
| OPT3 so với OPT: P_DUT NN | −3,6 % | −3,8 % |
| OPT3 so với OPT: trễ CLK→Q NN | −1,4 % | −1,4 % |
| OPT3 so với OPT: f_max NN / SS | không đổi / −3,6 % | không đổi / không đổi |

Nhận xét:
- **Mọi bản tối ưu đúng chức năng trong thanh ghi thật** (256 trạng thái, tự thoát 0x00, cả 3 corner). Q0 lấy D0 từ khối hồi tiếp, nên f_max do đường CLK→Q → khối hồi tiếp → D0 của FF0 quyết định; khối hồi tiếp nhanh hơn thì f_max tăng.
- **Sau layout khối, OPT và OPT3 cho f_max cao nhất** (4,17 GHz ở NN, 3,03 GHz ở SS), hơn CFSR_FB 16,7 % / 24,2 % và CFSR_FB_CMOS 12,6 % / 18,2 %. Trước layout CFSR_FB_CMOS (74T) có trễ thấp nhất vì cổng CMOS tĩnh kéo tải mạnh, nhưng sau layout khối lớn nhất này thêm nhiều tụ dây nhất.
- **Công suất chỉ giảm vài phần trăm**: P_DUT chủ yếu do 8 flip-flop TSPC được clock mỗi chu kỳ, còn khối hồi tiếp chỉ chiếm phần nhỏ. Mức giảm năng lượng mà TV3 báo là con số **của riêng khối**, không phải của cả thanh ghi.
- OPT3 so với OPT: ít transistor hơn, P_DUT −3,6 %, trễ −1,4 %; f_max NN như nhau ở cả hai bản. Ở SS schematic OPT3 chậm hơn một bước quét (280 so với 270 ps), sau layout khối hai bản như nhau.

### V34 với TSPC_DFF_R_OPT (bản dùng trong TSPC_CFSR_8bit từ 12/12/2026)

TV3 chốt khối hồi tiếp V34 (`CFSR_FB_O16`, 35T, dùng cả Q và QB của flip-flop) cho top-level, TV2 có `TSPC_DFF_R_OPT` (tpd sau layout giảm 8,2 % so với TSPC_DFF_R), TV5 dùng cặp này trong BILBO. TSPC_CFSR_8bit chuyển sang cặp này cho đồng bộ với nhóm. Đo cùng cách với các bản ở trên:

| 500 MHz | OPT3 + TSPC_DFF_R | **V34 + TSPC_DFF_R_OPT** |
|---|---|---|
| Transistor thanh ghi | 156 | 155 |
| Trước layout: trễ NN / SS / FF | 120,3 / 166,8 / 95,5 ps | 126,2 / 175,2 / 100,7 ps |
| Trước layout: P_DUT NN | 38,8 µW | 45,5 µW |
| Trước layout: f_max NN / SS | 5,00 / 3,57 GHz | 4,00 / 2,78 GHz |
| Sau layout dải: trễ NN / SS / FF | 205,6 / 291,1 / 160,3 ps | 247,6 / 350,0 / 193,7 ps |
| Sau layout dải: P_DUT / P_clk NN | 63,7 / 37,7 µW | 76,8 / 40,1 µW |
| Sau layout dải: f_max NN / SS | 2,27 / 1,59 GHz | 1,96 / 1,37 GHz |
| Diện tích dải | 231,90 µm² | 242,94 µm² |

- Trong thanh ghi TSPC_CFSR_8bit, V34 + R_OPT chậm hơn và tốn công suất hơn OPT3 + R: trễ sau layout +20 %, P_DUT +21 %, f_max −14 %. V34 nhận thêm 8 net QB từ flip-flop nên dải phải đi thêm dây, và tải đặt lên nút QB bên trong flip-flop.
- f_max sau layout ở SS là 1,37 GHz: đạt 1,2 GHz nhưng chưa tới 1,5 GHz. Khối sinh mẫu đưa vào top BIST (LFSR + LT_RTPG) không dùng TSPC_CFSR_8bit nên không bị ảnh hưởng.

## 4.5. Số transistor ([`so_transistor.md`](so_transistor.md))

| Cell / khối | T | MOS nối CLK/CLKB |
|---|---:|---:|
| MS_DFF_SetReset (TV1) | 26 | 8 |
| DFF_TSPC_TMP (tạm, không còn dùng) | 17 | 4 |
| TSPC_DFF_S_OPT / TSPC_DFF_R_OPT (TV2, đang dùng) / TSPC_DFF_R, TSPC_DFF_S (bản gốc) | 15 / 15 / 15 / 15 | 4 / 4 / 4 / 4 |
| XORTAP8 / XORTAP8_CMOS / CFSR_FB_O16 (V34) (CFSR_FB_OPT3, CFSR_FB_OPT, CFSR_FB) | 24 / 36 / 35 (36, 42, 56) | 0 |
| AND2_T / MUX2_N | 6 / 12 | 0 |
| MS_LFSR_8bit (cell TV1) / TSPC_LFSR_8bit | 234 / 144 | 66 / 32 |
| TSPC_LFSR_8bit_CMOS / TSPC_CFSR_8bit | 156 / 155 | 32 / 32 |
| LT_RTPG_8bit | 362 | 32 |

## 4.6. Độ dốc sườn clock (NN, T = 2 ns, clock nối thẳng nguồn)

Testbench `tb_TSPC_LFSR_slew`, `tb_MS_LFSR_slew`: CLK là `vpulse` nối thẳng chân CLK (không qua đệm), quét biến `trf`. Số liệu: [`f_suon_clock.csv`](../ade/so_lieu/f_suon_clock.csv).

| Sườn lên/xuống | 20 ps | 100 ps | 200 ps | 300 ps | 400 ps | 600 ps | 800 ps | 1000 ps |
|---|---|---|---|---|---|---|---|---|
| MS_LFSR_8bit (cell TV1) | đúng | đúng | đúng | đúng | đúng | đúng | đúng | đúng |
| TSPC_LFSR_8bit (S_OPT/R_OPT, TV2) | đúng | đúng | đúng | **sai** (6/301) | sai (5/301) | sai (1/301) | sai (2/301) | – |

![Độ dốc sườn clock](images/ade/bd_suon_clock.png)

TSPC dùng chung một pha clock cho cả ba tầng; khi sườn chậm, có khoảng thời gian các tầng kế tiếp cùng mở nên dữ liệu có thể chạy xuyên qua (race), đây là giới hạn đã biết của TSPC. Dải LFSR với flip-flop TV2 (bản tối ưu, giống bản gốc) đúng tới sườn 200 ps và sai từ 300 ps; MS của TV1 đúng tới 1000 ps. Cây clock nên giữ sườn ≤ 200 ps; 2 tầng INV_CLK đệm trong testbench cho sườn tại chân CLK nhỏ hơn mức này nên đạt.

## 4.7. PVT

500 MHz, 300 chu kỳ, 3 corner (NN/SS/FF) × VDD 0,8 / 1,0 / 1,2 V × nhiệt độ 0 / 27 / 125 °C (cùng lưới PVT của TV2). Mọi nguồn 1,2 V trong testbench (DUT, clock, tải, xung CLK/RST) đổi theo biến `vdd`; kiểm tra ở ngưỡng VDD/2, mức logic phải cách ray ≤ 10 % VDD. Số liệu: [`e_pvt.csv`](../ade/so_lieu/e_pvt.csv).

| Mạch | Điểm PASS | Trễ nhỏ nhất (FF, 1,2 V, 0 °C) | Trễ lớn nhất (SS, 0,8 V, 125 °C) | P_DUT + P_clock ở 0,8 / 1,2 V (NN, 27 °C) |
|---|---:|---:|---:|---|
| MS_LFSR_8bit (cell TV1), trước layout | **27/27** | 91,0 ps | 420,1 ps | 28,9 / 74,8 µW |
| TSPC_LFSR_8bit (S_OPT/R_OPT), trước layout | **27/27** | 86,6 ps | 396,6 ps | 25,6 / 65,1 µW |
| TSPC_LFSR_8bit, sau layout | **27/27** | 156,3 ps | 711,1 ps | 41,9 / 106,4 µW |

![PVT TSPC_LFSR_8bit sau layout](images/ade/bd_pvt_TSPC_LFSR_post.png)

Nhận xét:
- Cả 81 điểm đúng 301/301: hai bản đều làm việc ở 500 MHz trên toàn dải VDD 0,8–1,2 V và 0–125 °C, kể cả TSPC sau layout ở góc xấu nhất (711,1 ps, lề khoảng 1,3 ns so với chu kỳ 2 ns).
- Trễ của TSPC trước layout so với MS từ −11,3 % đến +0,9 % tùy điểm (thấp hơn ở hầu hết các điểm); tổng công suất DUT + clock của TSPC thấp hơn ở mọi điểm (−10,9 % đến −15,7 %).
- Nhiệt độ 125 °C làm trễ tăng 23–42 % so với 27 °C; VDD 0,8 V làm trễ tăng 51–80 % so với 1,2 V.

Đồ thị PVT của hai bản trước layout: [`bd_pvt_TSPC_LFSR.png`](images/ade/bd_pvt_TSPC_LFSR.png), [`bd_pvt_MS_LFSR.png`](images/ade/bd_pvt_MS_LFSR.png).

## 4.8. Việc tiếp theo

1. Ghép với BILBO/MISR của TV5 và CUT của TV6 khi có.
