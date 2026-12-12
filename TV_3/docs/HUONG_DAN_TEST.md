# Hướng dẫn test chi tiết trong Virtuoso (ADE L + ViVA)

Áp dụng cho TV3 (thư mục `Vo_Minh_Tam`): cell lá, cổng XOR2, XORTAP8, ZERO7, V2 (CFSR_FB), V5 (CFSR_FB_OPT), V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3), vòng kín CFSR_loop,
trước và sau layout. Lib Virtuoso `TV3_CELLS` (`cadence/TV3_CELLS`), thư mục chạy trong VM `~/TSPC_TV3`.
Công nghệ gpdk090: VDD = 1,2 V, L = 0,1 µm, 27 °C, corner NN / SS / FF.

Hướng dẫn riêng từng cell và khối (công thức vào/ra, bảng sự thật, cấu trúc, cách test):

| File | Cell / khối |
|---|---|
| [huong_dan/CELL_CO_BAN.md](huong_dan/CELL_CO_BAN.md) | INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, AOI21_X1 |
| [huong_dan/XOR2.md](huong_dan/XOR2.md) | XOR2_X1, XOR2_TG, XOR2_TG6, XNOR2_X1; so sánh tải FO4 và FO8 |
| [huong_dan/XORTAP8.md](huong_dan/XORTAP8.md) | XORTAP8, XORTAP8_CMOS |
| [huong_dan/ZERO7.md](huong_dan/ZERO7.md) | ZERO7 |
| [huong_dan/CFSR_FB.md](huong_dan/CFSR_FB.md) | V2 (CFSR_FB), V1 (CFSR_FB_CMOS) |
| [huong_dan/CFSR_FB_OPT.md](huong_dan/CFSR_FB_OPT.md) | V5 (CFSR_FB_OPT) (42T); mục 6: V6 (CFSR_FB_OPT2) (38T), V7 (CFSR_FB_OPT3) (36T) |
| [huong_dan/CFSR_LOOP.md](huong_dan/CFSR_LOOP.md) | vòng kín 8 bit: LFSR kẹt, CFSR tự thoát |

---

## 0. Chuẩn bị từ repo (làm một lần)

Mọi thứ cần để chạy lại test đều có trong `Vo_Minh_Tam`:

| Trong repo | Là gì |
|---|---|
| `cadence/TV3_CELLS/` | Lib: schematic, symbol, layout, av_extracted của cell và khối; testbench `TB_*` (schematic), config view `post` (sau layout), state ADE `ade_NN/SS/FF` và `ade_NN_post/...`; cell `dff_mau` (symbol + CDF) |
| `cadence/TV3_BLK/`, `cadence/TV3_OPT/` | Layout cell con và via của khối; XOR2_X1 bản nén (bản sao dùng để test: `TV3_CELLS/XOR2_X1_OPT`) |
| `cadence/tb_ade.il` | Hàm Virtuoso: dựng testbench, tạo phiên ADE, kiểm từng vector, đo trễ, vẽ ViVA (bảng ở mục 6.7) |
| `cells/<CELL>/tb_<CELL>.scs`, `.exp` | Testbench cell lá: nguồn, DUT, tải; bảng giá trị mong đợi |
| `tb/tb_<tên>.scs`, `.exp` | Testbench so sánh XOR, FO8, khối, vòng kín |
| `tb/pwl/<tên>/*.pwl` | Dạng sóng vào cho nguồn `vpwlf` (mỗi dòng: thời gian, điện áp) |
| `tb/dff_mau.scs` | Mô hình flip-flop mẫu cho vòng kín |
| `cells/`, `blocks/` | Netlist thiết kế (đối chiếu với schematic) |

Các bước trong VM (user `buet`, PDK ở `~/cadence/gpdk090_v4.6`), `<repo>` là thư mục `Vo_Minh_Tam` đã clone:

```
mkdir -p ~/TSPC_TV3/tb_ade
cp -r <repo>/cadence ~/TSPC_TV3/
cp <repo>/cadence/tb_ade.il <repo>/tb/dff_mau.scs ~/TSPC_TV3/tb_ade/
cp <repo>/tb/tb_*.scs <repo>/tb/tb_*.exp <repo>/cells/*/tb_*.scs <repo>/cells/*/tb_*.exp ~/TSPC_TV3/tb_ade/
cp -r <repo>/tb/pwl ~/TSPC_TV3/tb_ade/
```

`cadence/cds.lib` đã có sẵn gpdk090, analogLib, basic, avTech, TV3_CELLS, TV3_BLK, TV3_OPT (sửa đường dẫn PDK nếu cài nơi khác).

Mở Virtuoso: `cd ~/TSPC_TV3/cadence && virtuoso &`. Trong CIW, mỗi lần mở Virtuoso gõ:

```
load("~/TSPC_TV3/tb_ade/tb_ade.il")
```

Đường dẫn nguồn PWL, file model và `dff_mau.scs` đã ghi sẵn trong schematic/state là `/home/buet/TSPC_TV3/tb_ade/...`
và `/home/buet/cadence/gpdk090_v4.6/...`. Nếu máy khác đường dẫn, đặt biến môi trường trước khi mở Virtuoso
(`export TB_DIR=<thư mục chứa .scs/.exp/pwl>`, `export TB_MODEL=<file gpdk090.scs>`), rồi dựng lại bằng
`tbBuild("<tên>")` và `tbAde("<tên>" "NN")` (mục 6.7). Hai lệnh này ghi đè schematic `TB_<TÊN>` và state `ade_<corner>`.

Danh sách testbench (tên dùng trong `tbBuild`, `tbAde`):

| Nhóm | Tên | Sau layout (`?post`) |
|---|---|---|
| Cell lá (500 ps/vector, STRICT) | INV_X1, NAND2_X1, NOR2_X1, NOR3_X1, AOI21_X1, XNOR2_X1, XOR2_X1, XOR2_TG, XOR2_TG6 | không |
| So sánh XOR tải FO4 (1 ns/vector, có đệm, đo năng lượng) | XOR2_X1_cmp, XOR2_TG_cmp, XOR2_TG6_cmp, XNOR2_X1_cmp, XOR2_X1_OPT_cmp | có (XOR2_X1_OPT chỉ chạy sau layout) |
| So sánh XOR tải FO8 | XOR2_X1_fo8, XOR2_TG_fo8, XOR2_TG6_fo8, XNOR2_X1_fo8, XOR2_X1_OPT_fo8 | có |
| Khối | XORTAP8, XORTAP8_CMOS, V2 (CFSR_FB), V1 (CFSR_FB_CMOS), V5 (CFSR_FB_OPT) | có |
| Vòng kín | CFSR_loop | luôn chạy sau layout (`?post t`) |
| Cell thêm sau (500 ps/vector, STRICT) | NOR3_LP, AOI21_LP, XNOR2_TG, XNOR2_TG6, XOR2_TG6B, NOR3_LP30 | không |
| So sánh XNOR cổng truyền | XNOR2_TG_cmp | không |
| Phương án đối chứng | XOR2_TG6_SW_cmp (quét wn, wp), XORTAP8_6T, V3 (CFSR_FB_6T3), V4 (CFSR_FB_6T4) | có (V3 (CFSR_FB_6T3), V4 (CFSR_FB_6T4)) |
| Bản tối ưu sau | V6 (CFSR_FB_OPT2), V7 (CFSR_FB_OPT3) (tải 4 INV), CFSR_FB_OPT2_tai, CFSR_FB_OPT3_tai (tải thật 2 INV) | có |

---

## 1. Testbench gồm những gì, vì sao

Schematic `TB_CFSR_FB` (tương tự cho các mạch khác):

```
 nguồn PWL ──► INV_X1 ──► INV_X1 ──► Q0..Q7 ──► [ CFSR_FB ] ──► FB ──► 4 × INV_X1 (tải)
 (vpwlf)        đệm 1      đệm 2                    (DUT)
 VVDD (hoặc Vvdd) = 1,2 V (vdc)   VGND = 0 V (vdc)
```

| Thành phần | Vì sao |
|---|---|
| Nguồn `vpwlf` (analogLib), sườn 20 ps | Đọc dạng sóng từ file PWL; mỗi vector giữ T = 2 ns (XOR: 1 ns). |
| 2 INV_X1 đệm ở mỗi ngõ vào | Nguồn lý tưởng có sườn dốc vô hạn, không giống thực tế. Qua 2 inverter, sườn vào có độ dốc thật (giống ngõ ra flip-flop), giữ đúng cực tính. |
| 4 INV_X1 làm tải (FO4) | Ngõ ra thật luôn lái cổng khác. Tải FO4 là chuẩn so sánh trễ giữa các thiết kế. |
| Nguồn VDD riêng (`VVDD` ở testbench khối, `Vvdd` ở testbench cell) | Đo dòng `IT("/VVDD/PLUS")` (hoặc `/Vvdd/PLUS`) → công suất, năng lượng. |

Lưu ý: công suất đo ở VVDD gồm cả đệm và tải. So sánh hai thiết kế vẫn công bằng vì đệm và tải giống hệt nhau.

---

## 2. Tụ ký sinh

### 2.1 Các tụ trong một MOS

| Tụ | Công thức | Ghi chú |
|---|---|---|
| Tụ cổng | C_g ≈ C_ox · W · L | C_ox = ε_ox / t_ox; tụ lớn nhất, quyết định tải của cổng sau |
| Tụ chồng cổng–máng/nguồn | C_ov = C_gdo · W | phần cổng phủ lên vùng khuếch tán (gây hiệu ứng Miller) |
| Tụ tiếp giáp đáy | C_j · AS (hoặc AD) | AS, AD = diện tích vùng nguồn/máng |
| Tụ tiếp giáp cạnh | C_jsw · PS (hoặc PD) | PS, PD = chu vi vùng nguồn/máng |

Trong gpdk090, callback CDF tính AS, AD, PS, PD từ W (diff kéo dài 0,28 µm):

```
AS = AD = W × 0,28 µm            (W = 0,24 µm → CDF ghi as = 67.2f, đơn vị m², tức 0,0672 µm²)
PS = PD = 2 × (W + 0,28 µm)      (W = 0,24 µm → 1,04 µm)
W = 0,12 µm (tối thiểu): AS = 0,0696 µm², PS = 1,16 µm (dùng chiều dài 0,58 µm)
```

Vì sao phải chạy callback CDF: khi đặt W bằng lệnh trong CIW mà không chạy callback, AS/AD giữ giá trị của W = 120 n.
Còn netlist `.scs` viết tay không ghi AS/AD thì model gpdk090 lấy mặc định AS = AD = 1 µm², gấp khoảng 10 lần thực tế.
Hai trường hợp đó cho trễ và năng lượng sai. Vì vậy số đo bằng ADE L (`KET_QUA_TV3.md`, mục "Test bằng ADE L") thấp hơn số đo bằng netlist viết tay.
Kiểm tra: chọn MOS trên schematic, phím `q`, xem ô as/ad/ps/pd.

### 2.2 Tụ tải của một nút

```
C_L = C_máng(cổng lái) + Σ C_g(các cổng nối vào) + C_dây
```

- C_máng: tụ tiếp giáp + C_ov của các MOS nối vào ngõ ra.
- Σ C_g: ở ngõ ra DUT là 4 × C_in(INV_X1), với C_in(INV_X1) = C_g(N 0,12/0,1) + C_g(P 0,24/0,1).
- C_dây: trước layout bằng 0; sau layout lấy từ RCX (extracted view).

### 2.3 Đo tụ trong Virtuoso

1. ADE L: Analyses > dc, bật Save DC Operating Point; Run.
2. Results > Print > DC Operating Points, click lên MOS: xem `cgg` (tụ cổng tổng), `cdd`, `cgs`, `cgd`.
3. Hoặc trong Calculator: `OP("/XDUT/I0/MN0" "cgg")`.
4. Cách gián tiếp từ năng lượng: C_hiệu dụng = E_mỗi phép / VDD² (xem mục 3.3).

---

## 3. Năng lượng và công suất

### 3.1 Vì sao nạp tụ tốn C·VDD²

Khi ngõ ra lên 0 → VDD, nguồn đẩy điện tích Q = C_L·VDD qua PMOS, nên nguồn cấp năng lượng Q·VDD = C_L·VDD².
Một nửa (½·C_L·VDD²) mất thành nhiệt trên PMOS, một nửa nằm trong tụ.
Khi ngõ ra xuống VDD → 0, nửa còn lại xả thành nhiệt trên NMOS. Vậy mỗi chu kỳ 0→1→0 tốn C_L·VDD².

### 3.2 Công thức

```
P_động  = α · C_L · VDD² · f          (α: xác suất chuyển 0→1 mỗi chu kỳ)
P_ngắn mạch: lúc chuyển mạch, N và P cùng dẫn → dòng xuyên VDD → GND (sườn càng chậm càng lớn)
P_rò    = I_rò · VDD                  (dòng dưới ngưỡng khi mạch đứng yên)
P_TB    = VDD · |I_TB(VDD)|           (đo trực tiếp, gồm cả 3 thành phần)
E/phép  = P_TB · T                    (T = thời gian một vector)
```

### 3.3 Đo trong ADE L (Outputs)

| Tên output | Biểu thức | Giải thích |
|---|---|---|
| `cong suat TB (uW)` | `-1.2e6 * average(IT("/VVDD/PLUS"))` | Dòng vào cực + của nguồn mang dấu âm khi nguồn cấp điện, nên nhân −1. Nhân 1,2 V được W, nhân 1e6 được µW. |
| `nang luong / phep (pJ)` | `-1.2e12 * 2e-09 * average(IT("/VVDD/PLUS"))` | P_TB × T (T = 2 ns), đổi ra pJ. |

Ví dụ V2 (CFSR_FB), NN: P_TB = 12,37 µW → E = 12,37 µW × 2 ns = 0,0247 pJ
→ C_hiệu dụng = 0,0247 pJ / 1,2² = 17 fF mỗi vector (gồm DUT, đệm và tải).

Muốn tách năng lượng riêng của DUT: thêm một nguồn VDD riêng chỉ cho DUT (VDD_DUT) và đo `IT("/VDUT/PLUS")`.

---

## 4. Điện áp ngõ ra: thế nào là đúng mức logic

### 4.1 Cách lấy mẫu

Mỗi vector k được lấy mẫu ở cuối chu kỳ, khi ngõ ra đã ổn định:

```
t_mẫu = (k + 1) · T − 20 ps
V_ra  = value(VT("/FB") t_mẫu)
```

| Chế độ | Mức 1 | Mức 0 | Dùng cho |
|---|---|---|---|
| Thường | V > VDD/2 = 0,6 V | V < 0,6 V | XORTAP8, V2 (CFSR_FB) |
| STRICT | V > 0,9·VDD = 1,08 V | V < 0,1·VDD = 0,12 V | cổng XOR2 (bắt cả trường hợp mức logic bị suy) |

### 4.2 Vì sao ngõ ra có thể bị suy mức

- NMOS truyền mức 1 kém: ngõ ra chỉ lên tới VDD − V_tn (khoảng 0,8–0,9 V), vì NMOS tắt khi V_GS < V_tn.
- PMOS truyền mức 0 kém: ngõ ra chỉ xuống tới |V_tp|.
- Cổng truyền đủ cặp (TG) truyền cả hai mức tốt. XOR 6T có nhánh chỉ một loại MOS, nên mức có thể hơi suy.
- Vì vậy XORTAP8 dùng XOR 6T ở tầng 1 (ngõ vào là Q của flip-flop, đủ mạnh), còn tầng cuối dùng XOR CMOS để phục hồi mức đủ 0 / VDD.
  Hai XOR 6T nối tiếp làm mức suy dồn lại, trễ tăng.

### 4.3 Kiểm trong ViVA

- Đặt marker ngang 0,6 V (Marker > Create Marker > Horizontal), đọc giao điểm.
- Calculator: `ymax(clip(VT("/FB") 2n 4n))`, `ymin(...)` để thấy mức 1 / 0 của từng vector.

---

## 5. Dòng ra và độ trễ

### 5.1 Dòng lái

MOS bão hòa (mô hình bậc hai):

```
I_D = ½ · μ · C_ox · (W/L) · (V_GS − V_t)²
```

90 nm bị bão hòa vận tốc, nên dùng mô hình alpha:  I_D ∝ (W/L) · (V_GS − V_t)^α, với α ≈ 1,3.

- PMOS rộng gấp 2 lần NMOS (0,24 so với 0,12 µm) vì độ linh động lỗ trống μ_p ≈ μ_n / 2–3. Như vậy dòng kéo lên ≈ dòng kéo xuống, trễ lên ≈ trễ xuống.
- Nhánh nối tiếp k MOS: điện trở tăng k lần, nên phải rộng k lần mới giữ được dòng (NOR3: PMOS 0,48 µm).

### 5.2 Trễ

```
t_p ≈ C_L · (VDD/2) / I_TB      hoặc     t_p ≈ 0,69 · R_tđ · C_L
```

Trễ tăng khi C_L tăng (thêm tải, thêm tụ ký sinh) hoặc dòng giảm (MOS nhỏ, V_t cao).
Corner SS: V_t cao, μ thấp → dòng nhỏ → chậm nhất. Đây là corner quyết định tần số tối đa.
Corner FF: ngược lại → nhanh nhất, tốn năng lượng nhất (rò lớn hơn).

### 5.3 Đo trong ADE L

`tre lon nhat (ps)` = với mỗi vector cần đo, lần cắt 0,6 V cuối cùng của ngõ ra trong chu kỳ, trừ đi kT + 10 ps (giữa sườn vào); lấy giá trị lớn nhất.

Tự đo bằng Calculator:

```
delay(?wf1 VT("/Q0") ?value1 0.6 ?edge1 "either" ?nth1 1
      ?wf2 VT("/FB") ?value2 0.6 ?edge2 "either" ?nth2 1)
cross(VT("/FB") 0.6 1 "either")          ; thời điểm FB cắt 0,6 V lần đầu
riseTime(VT("/FB") 0 nil 1.2 nil 10 90)   ; thời gian lên 10–90 %
```

### 5.4 Xem dòng trong ViVA

- Dòng nguồn: `IT("/VVDD/PLUS")`, thấy xung dòng mỗi lần ngõ ra chuyển mạch.
- Dòng một chân của DUT: ADE L > Outputs > To Be Saved > Select On Schematic, click chân (ô vuông nhỏ ở chân) của `XDUT`, chạy lại, rồi Results > Direct Plot > Transient Signal.
- Đỉnh dòng: `ymax(abs(IT("/VVDD/PLUS")))`.

---

## 6. Từng bước test bằng ADE L

### 6.1 Mở testbench có sẵn

1. Làm mục 0 (copy lib, `load` hàm). CIW: File > Open, lib `TV3_CELLS`, cell `TB_CFSR_FB`, view `schematic`.
2. Launch > ADE L.
3. Session > Load State > chọn Cellview, state `ade_NN` (hoặc `ade_SS`, `ade_FF`) > OK.
   Sau layout: mở view `post` của testbench (config, Launch > ADE L hỏi mở config: chọn yes), state `ade_NN_post`.
   XOR2_X1 bản layout nén (15 cột): cell `XOR2_X1_OPT` trong TV3_CELLS (chép schematic, symbol, av_extracted từ `TV3_OPT/XOR2_X1`), testbench `TB_XOR2_X1_OPT_CMP`, `TB_XOR2_X1_OPT_FO8`.
   Load State nạp sẵn model, analysis và Outputs bên dưới.

### 6.2 Nếu tự thiết lập từ đầu

| Bước | Menu ADE L | Giá trị |
|---|---|---|
| Model | Setup > Model Libraries | `/home/buet/cadence/gpdk090_v4.6/models/spectre/gpdk090.scs`, Section `NN` |
| Nhiệt độ | Setup > Temperature | 27 |
| Analysis | Analyses > Choose > tran | Stop 512n (CFSR), Accuracy moderate; Options > maxstep 20p |
| Lưu tín hiệu | Outputs > Save All | Nets: allpub; Currents: all; nestlvl 1 (chỉ net cấp testbench, file nhỏ) |
| Outputs | Outputs > Setup | thêm các biểu thức ở mục 6.3 |
| Lưu | Session > Save State > Cellview | tên `ade_NN` |

### 6.3 Các Outputs đã dùng

| Name | Expression | Ý nghĩa |
|---|---|---|
| SO VECTOR DUNG | `tbSummary("CFSR_FB" "NN")` | số vector đúng (256/256), in bảng từng vector ra CIW |
| tre lon nhat (ps) | `tbDelay("CFSR_FB")` | trễ lớn nhất |
| cong suat TB (uW) | `-1.2e6 * average(IT("/VVDD/PLUS"))` | công suất trung bình |
| nang luong / phep (pJ) | `-1.2e12 * 2e-09 * average(IT("/VVDD/PLUS"))` | năng lượng mỗi vector |
| v00 … v255 | `tbVec("CFSR_FB" k)` | 1 = vector k đúng, 0 = sai |

`tbSummary`, `tbDelay` và `tbVec` là hàm trong `cadence/tb_ade.il` (nạp ở mục 0). Chúng đọc bảng mong đợi
`tb_CFSR_FB.exp` trong `TB_DIR` và so với `VT(...)` tại từng điểm lấy mẫu.
Không có các hàm này vẫn kiểm được bằng biểu thức chuẩn: `value(VT("/FB") 1.98n)` cho vector 0, `value(VT("/FB") 3.98n)` cho vector 1, …

Ở ADE L, phải tick cột Plot thì dòng biểu thức mới được tính sau khi chạy.

### 6.4 Chạy và đọc kết quả

1. Simulation > Netlist and Run (nút xanh).
2. Bảng Outputs: cột Value hiện số. Kéo rộng cột Value để đọc đủ chữ số.
3. CIW (cửa sổ log) in:
   ```
   ==== V2 (CFSR_FB) NN: 256 vector, T = 2 ns, lay mau (k+1)T - 20 ps, nguong VDD/2 ====
     k kq    FB(mong/thuc)   mo ta
     0 PASS  FB=1/1   Q0=0 Q1=0 ... Q7=0
   ...
   ==== V2 (CFSR_FB) NN: PASS 256/256 vector dung ====
   ```
4. Results > Direct Plot > Transient Signal, click net Q0..Q7, FB trên schematic để vẽ trong ViVA.
5. Xem bus Q dạng thập phân: Calculator, nhập
   `VT("/Q0") / 1.2 + 2*VT("/Q1") / 1.2 + ... + 128*VT("/Q7") / 1.2`, rồi Plot. Hoặc chọn 8 trace,
   bấm chuột phải > Create Bus, Radix = Decimal.
6. Lưu ảnh ViVA: File > Save Image.

### 6.5 Chạy 3 corner

- Cách 1: load lần lượt `ade_NN`, `ade_SS`, `ade_FF` rồi Run. Mỗi state có thư mục kết quả riêng (`~/simulation/<corner>/`).
- Cách 2: Tools > Corners, thêm 3 corner với Model Section NN / SS / FF, chạy một lần; bảng kết quả có cột cho từng corner.

### 6.6 Quét tham số (ví dụ quét W của cặp đảo B trong XOR2_TG6)

1. Trong schematic XOR2_TG6, đặt W của MN1 = `wn`, MP1 = `2*wn`.
2. ADE L: Variables > Copy From Cellview, gán `wn = 240n`.
3. Tools > Parametric Analysis: biến `wn`, từ 120n tới 480n, bước 60n. Run.
4. Outputs `tre lon nhat` và `nang luong` hiện thành đường cong theo `wn`, từ đó chọn kích thước.

---

### 6.7 Các hàm trong `cadence/tb_ade.il`

| Hàm | Làm gì |
|---|---|
| `tbBuild("CFSR_FB")` | Đọc `tb_CFSR_FB.scs`, ghi file PWL vào `TB_DIR/pwl/CFSR_FB/`, vẽ schematic `TV3_CELLS/TB_CFSR_FB`: mỗi nguồn là `vpwlf` (hoặc `vdc`), mỗi khối là symbol trong `TV3_CELLS`. Bố cục theo tầng tín hiệu: cột 0 là nguồn, mỗi tầng (đệm, khối cần thử, tải) một cột; chuỗi nguồn → đệm nằm trên một hàng, các hàng cách đều; nguồn VDD/GND một hàng phía trên. Net nối giữa hai cột kề nhau được vẽ dây thật (thẳng, hoặc qua trục dọc giữa hai cột), các net còn lại (VDD, GND, hồi tiếp) nối bằng nhãn net. Chạy schCheck, so net của từng chân với file `.scs` (in `chan sai=0`), lưu; nếu có chân sai thì tự vẽ lại chỉ bằng nhãn net (`tbRoute = nil`) |
| `tbAde("CFSR_FB" "NN")` | Mở phiên ADE L cho `TB_CFSR_FB`: model section NN, tran theo dòng `tran` của file `.scs`, lưu net cấp testbench, thêm Outputs (mục 6.3), thư mục kết quả `~/simulation/NN/`, lưu state `ade_NN` |
| `tbReadExp("CFSR_FB")` | Đọc `tb_CFSR_FB.exp`: chu kỳ T, MARGIN, STRICT, danh sách ngõ ra, từng vector (giá trị mong đợi, có đo trễ hay không, mô tả) |
| `tbVec("CFSR_FB" k)` | 1 nếu mọi ngõ ra của vector k đúng mức tại (k+1)·T − MARGIN, ngược lại 0 |
| `tbSummary("CFSR_FB" "NN")` | In bảng từng vector ra CIW (PASS/FAIL, giá trị mong đợi/thực tế theo bus), trả về số vector đúng |
| `tbDelay("CFSR_FB")` | Trễ lớn nhất: lần cắt 0,6 V của ngõ ra trong chu kỳ vector, trừ kT + 10 ps |
| `tbView("CFSR_FB" "NN")` | Mở cửa sổ ViVA dạng strip: bus vào (Q[7:0]) và ra hiện giá trị thập phân; lưu ảnh vào `TB_DIR/img/` |
| `tbFixCdf("TV3_CELLS")` | Chạy callback CDF gpdk090 cho mọi MOS trong lib để as/ad/ps/pd đúng theo W (mục 2.1) |
| `tbAde("CFSR_FB" "NN" ?post t)` | Như trên nhưng sau layout: tạo config view `post` (cell cần thử dùng view `av_extracted`, INV_X1 đệm/tải giữ schematic), state `ade_NN_post` |
| `tbConfig("CFSR_FB" t)` | Chỉ tạo config view (gọi bên trong `tbAde ?post`) |
| `tbDffCell()` | Tạo cell `dff_mau` (symbol D, CLK, Q + CDF: termOrder, tham số q0); `tbBuild("CFSR_loop")` tự gọi |
| `tbUniq(l)`, `tbParse(file)`, `tbTran(tb)` | Hàm phụ: bỏ phần tử trùng, đọc nguồn/instance của `.scs`, đọc dòng tran |

Dựng lại toàn bộ (trước layout, sau layout, vòng kín):

```
pre  = list("INV_X1" "NAND2_X1" "NOR2_X1" "NOR3_X1" "AOI21_X1" "XNOR2_X1" "XOR2_X1" "XOR2_TG" "XOR2_TG6"
            "XOR2_X1_cmp" "XOR2_TG_cmp" "XOR2_TG6_cmp" "XNOR2_X1_cmp" "XOR2_X1_fo8" "XOR2_TG_fo8" "XOR2_TG6_fo8"
            "XNOR2_X1_fo8" "XORTAP8" "XORTAP8_CMOS" "CFSR_FB" "CFSR_FB_CMOS" "CFSR_FB_OPT")
post = list("XOR2_X1_cmp" "XOR2_TG_cmp" "XOR2_TG6_cmp" "XNOR2_X1_cmp" "XOR2_X1_fo8" "XOR2_TG_fo8" "XOR2_TG6_fo8"
            "XNOR2_X1_fo8" "XORTAP8" "XORTAP8_CMOS" "CFSR_FB" "CFSR_FB_CMOS" "CFSR_FB_OPT")
foreach(tb append(pre list("CFSR_loop")) tbBuild(tb))
foreach(tb pre  foreach(c list("NN" "SS" "FF") tbAde(tb c)))
foreach(tb post foreach(c list("NN" "SS" "FF") tbAde(tb c ?post t)))
foreach(c list("NN" "SS" "FF") tbAde("CFSR_loop" c ?post t))
foreach(tb list("XOR2_X1_OPT_cmp" "XOR2_X1_OPT_fo8")
  tbBuild(tb) foreach(c list("NN" "SS" "FF") tbAde(tb c ?post t)))
```

Các testbench thêm sau (cell mới, CFSR_FB_6T3/6T4, CFSR_FB_OPT2/OPT3) dựng và chạy cùng cách; chép thêm `tb/*.scs`, `tb/*.exp`
và `cells/<CELL>/tb_<CELL>.*` của chúng vào `~/TSPC_TV3/tb_ade` trước:

```
pre2  = list("NOR3_LP" "AOI21_LP" "XNOR2_TG" "XNOR2_TG6" "XOR2_TG6B" "NOR3_LP30" "XNOR2_TG_cmp" "XORTAP8_6T"
             "CFSR_FB_6T3" "CFSR_FB_6T4" "CFSR_FB_OPT2" "CFSR_FB_OPT3" "CFSR_FB_OPT2_tai" "CFSR_FB_OPT3_tai")
post2 = list("CFSR_FB_6T3" "CFSR_FB_6T4" "CFSR_FB_OPT2" "CFSR_FB_OPT3" "CFSR_FB_OPT2_tai" "CFSR_FB_OPT3_tai")
foreach(tb pre2 tbBuild(tb) foreach(c list("NN" "SS" "FF") tbAde(tb c)))
foreach(tb post2 foreach(c list("NN" "SS" "FF") tbAde(tb c ?post t)))
```
Ảnh ADE L của các lần chạy này: `anh/ade_l/<tên>_<góc>[_post].png`; log CIW chỉ có cho XORTAP8_6T, V3 (CFSR_FB_6T3), V4 (CFSR_FB_6T4) (`log/bien_the*.log`).

Mỗi `tbAde` mở một cửa sổ ADE L. Bấm Run trên từng cửa sổ, hoặc gõ `sevNetlistAndRun(<session>)` trong CIW, với session là giá trị `tbAde` trả về.

---

### 6.8 Đo tpd và so sánh W (testbench `TB_<CELL>_TPD`)

Có 11 testbench: `TB_INV_X1_TPD`, `TB_NAND2_X1_TPD`, `TB_NOR2_X1_TPD`, `TB_NOR3_X1_TPD`, `TB_AOI21_X1_TPD`, `TB_XOR2_X1_TPD`, `TB_XNOR2_X1_TPD`,
`TB_XOR2_TG_TPD`, `TB_XNOR2_TG_TPD`, `TB_XOR2_TG6_TPD`, `TB_XNOR2_TG6_TPD`. DUT là cell `<CELL>_W`: W mỗi transistor là biểu thức của biến thiết kế
(`k` nhân chung; `s_N`, `s_P`, ... theo nhóm), nên đổi W chỉ cần đổi biến trong ADE L.

Chạy (chỉ dùng ADE L):
1. Làm mục 0 (copy lib, `load` hàm `tb_ade.il`).
2. CIW: File > Open, lib `TV3_CELLS`, cell `TB_INV_X1_TPD`, view `schematic`.
3. Trên cửa sổ schematic: Launch > ADE L.
4. ADE L: Session > Load State > Cellview, chọn state `ade_toi_uu` (kích thước đã chọn) hoặc `ade_goc` (kích thước gốc) > OK.
5. Bấm Netlist and Run (nút xanh bên phải, hoặc Simulation > Netlist and Run).
6. Chạy xong:
   - bảng Outputs, cột Value: `SO VECTOR DUNG`, `tpHL (ps)`, `tpLH (ps)`, `tpd = (tpHL+tpLH)/2 (ps)`, `lech |tpHL-tpLH| (ps)`, `tpd ca duong, tu nguon (ps)`;
   - ViVA tự mở và vẽ nguồn (`Ain`), chân vào DUT (`A`) và ngõ ra `Y`, vì các dòng này đã tick cột Plot trong state.
   Cửa sổ đồ thị có tên "Virtuoso Visualization & Analysis XL": đó là tên của ViVA trong IC6.1.5, vẫn là kết quả của ADE L.

   ![ADE L sau khi chạy](../anh/ade_l/TB_INV_X1_TPD_outputs.png)

   ![ViVA tự vẽ sau khi chạy](../anh/ade_l/TB_INV_X1_TPD_viva.png)

7. Xem cách đo một số trễ: trong ViVA, Marker > Create Marker > Horizontal tại 0,6 V; đặt Vertical marker tại lần `A` cắt 0,6 V và lần `Y` cắt 0,6 V. tp = hiệu hai vạch dọc.

So sánh W (vẫn trong ADE L):
1. Sau khi Load State, chọn Tools > Parametric Analysis.
2. Cột Variable gõ `k` (nhân đều mọi W) hoặc biến tỷ lệ (`s_P`, với XOR2_TG/XNOR2_TG là `s_TP`, với XOR2_TG6/XNOR2_TG6 là `s_BP`); tick Sweep; cột Inclusion List gõ ví dụ `0.5 0.75 1 1.25 1.5 2 3`.
3. Bấm Run (nút trên cửa sổ Parametric Analysis). Chạy xong, ViVA vẽ mỗi dòng Outputs thành một đường theo biến quét:
   tpHL, tpLH, tpd của cell và tpd cả đường. Điểm chọn là điểm có tpd cả đường nhỏ nhất trong các điểm có tpHL, tpLH lệch ≤ 5 %.
4. Loại điểm làm W nhỏ hơn 0,12 µm (ví dụ `k = 0.75` ở XNOR2_TG, XOR2_TG6).

Giá trị chọn và kết quả: `Vo_Minh_Tam/Update.md` mục 4.

### 6.9 So sánh 4 bản tốt nhất (thư viện `TV3_CB4`, `TV3_CFSR4`, `TV3_TB4`)

Cell cơ bản nằm ở `TV3_CB4`, khối CFSR ở `TV3_CFSR4`, testbench ở `TV3_TB4` (kết quả: `docs/KET_QUA_TV3.md` mục 24).

Chạy bằng tay trong ADE L:
1. Làm mục 0, chép thêm `tb/tb_CFSR4_*.scs`, `tb/tb_CFSR4_*.exp` và `tb/pwl/CFSR4_*` vào `~/TSPC_TV3/tb_ade/`.
2. CIW: File > Open, lib `TV3_TB4`, cell `TB_CFSR4_V34` (hoặc `_V24`, `_V28`, `_V31`, `_CMP`), view `schematic`; Launch > ADE L.
3. ADE L: Session > Load State > Cellview, state `ade_NN` > OK; bấm Netlist and Run.
4. Bảng Outputs: `SO VECTOR DUNG`, `FB tpLH (ps)`, `FB tpHL (ps)`, `FB tpd (ps)`, `FB ca duong (ps)`, `FB nang luong khoi / phep (fJ)`, `Spectre tran CPU (s)`, `Spectre tran elapsed (s)`; testbench `_CMP` có 5 dòng đo cho từng ngõ ra `V24_FB`, `V28_FB`, `V31_FB`, `V34_FB`.
   Cột Value hẹp, kéo rộng khung Outputs hoặc xem bảng in ra CIW (bước 6).
5. Thời gian thực thi cũng xem được trong Results > Output Log: dòng "Total time required for tran analysis".

Dựng lại từ đầu (CIW, sau khi `load` file `tb_ade.il`):
```
tbLib = "TV3_TB4"  tbSymLibs = list("TV3_CFSR4" "TV3_CELLS")
tbBuild("CFSR4_V34")
tbAde("CFSR4_V34" "NN" ?extra list(list("FB tpd (ps)" "(tbTpB(\"CFSR4_V34\" \"FB\" \"rise\") + tbTpB(\"CFSR4_V34\" \"FB\" \"fall\")) / 2")
                              list("Spectre tran CPU (s)" "tbSimTime(\"TB_CFSR4_V34\" \"NN\" \"cpu\")")))
```
`tbSymLibs` cho `tbBuild` tìm symbol khối ở `TV3_CFSR4` và INV_X1 đệm/tải ở `TV3_CELLS`.

6. Bảng so sánh đủ 4 bản trong CIW: mở kết quả từng testbench rồi gọi các hàm đo, ví dụ
   `openResults("~/simulation/NN/TB_CFSR4_V34/spectre/schematic/psf") selectResult('tran) tbTpB("CFSR4_V34" "FB" "rise")`.

Các hàm thêm trong `tb_ade.il`:

| Hàm | Làm gì |
|---|---|
| `tbTpB(tb net "rise"/"fall"/"full")` | tpLH / tpHL: từ lần cắt 0,6 V cuối cùng của ngõ vào khối (dòng `IN` trong `.exp`) tới lần cắt của `net`, lấy lớn nhất; `"full"`: cả đường từ giữa sườn nguồn |
| `tbSimTime(cell corner "cpu"/"elapsed")` | Đọc thời gian Spectre chạy tran trong `~/simulation/<corner>/<cell>/spectre/schematic/psf/spectre.out` |
| `tbAde(... ?extra list(list(tên biểu_thức) ...))` | Thêm dòng Outputs tùy ý vào phiên ADE L |

## 7. Kiểm nhanh khi kết quả lạ

| Hiện tượng | Kiểm |
|---|---|
| Trễ, năng lượng lớn bất thường | as/ad của MOS (mục 2.1); maxstep quá lớn |
| Một vector FAIL | Xem dòng đó trong CIW, mở ViVA tại thời điểm (k+1)·T, xem mức có bị suy (mục 4.2) |
| Value trống | Chưa tick Plot ở cột Outputs; hoặc chưa `load(".../tb_ade.il")` (mục 0) |
| ADE báo "another session running" | Chỉ là cảnh báo khi mở 2 phiên cùng testbench; mỗi state có thư mục kết quả riêng |
| Đĩa VM đầy | save allpub ở mạch lớn tốn nhiều GB; dùng Save Options chỉ lưu ngõ vào/ra và VVDD |

Kết quả: `KET_QUA_TV3.md` mục "Test bằng ADE L"; ảnh ADE + ViVA `anh/ade_l/`, ảnh ViVA `anh/viva_ade/`, log CIW `log/`.
