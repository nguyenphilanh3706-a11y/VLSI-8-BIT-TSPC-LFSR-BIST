# Cổng XOR2 / XNOR2: XOR2_X1 (CMOS 12T), XOR2_TG (8T), XOR2_TG6 (6T), XNOR2_X1 (CMOS 12T)

Netlist: `cells/XOR2_X1`, `cells/XOR2_TG`, `cells/XOR2_TG6`, `cells/XNOR2_X1`; XOR2_X1 bản nén layout: lib `TV3_OPT`. Schematic: lib `TV3_CELLS` (`cadence/TV3_CELLS`).
Testbench:
- cell riêng: `TB_XOR2_X1`, `TB_XOR2_TG`, `TB_XOR2_TG6`, `TB_XNOR2_X1` (nguồn thẳng vào chân, 500 ps/vector, xem [CELL_CO_BAN.md](CELL_CO_BAN.md) mục 3);
- so sánh tải FO4: `TB_XOR2_X1_CMP`, `TB_XOR2_TG_CMP`, `TB_XOR2_TG6_CMP`, `TB_XNOR2_X1_CMP` (cùng kích thích, cùng tải);
- so sánh tải FO8 (8 INV_X1, giống ngõ ra lái cả thanh ghi 8 bit): `TB_XOR2_*_FO8`, `TB_XNOR2_X1_FO8`;
- sau layout: view `post` của các testbench so sánh (DUT dùng `av_extracted`); XOR2_X1 bản nén: testbench `TB_XOR2_X1_OPT_CMP`, `TB_XOR2_X1_OPT_FO8` (view `post`).
Quay lại hướng dẫn chung: [../HUONG_DAN_TEST.md](../HUONG_DAN_TEST.md)

## 1. Công thức vào / ra

```
Y = A ⊕ B = A·¬B + ¬A·B
```

| A | B | Y |
|---|---|---|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

Viết theo kiểu "chọn": `Y = A ? ¬B : B`. Nếu A = 0 thì Y lấy B; nếu A = 1 thì Y lấy ¬B. Hai bản TG xây theo cách này.

Chân (cả 3 cell): A, B (vào), Y (ra), VDD, GND.

XNOR2_X1: `Y = ¬(A ⊕ B)`, bảng sự thật đảo lại (00 → 1, 01 → 0, 10 → 0, 11 → 1).

## 2. Cấu trúc từng bản, mức điện áp ra

### 2.1 XOR2_X1: CMOS tĩnh, 12 transistor

```
An = ¬A, Bn = ¬B                         (2 inverter, MN0/MP0, MN1/MP1)
Y  = ¬(A·B + An·Bn)                      (cổng phức)
  kéo xuống: (MN2–MN3: A nối tiếp B) song song (MN4–MN5: An nối tiếp Bn)
  kéo lên  : (MP2 ∥ MP3: A, B) nối tiếp (MP4 ∥ MP5: An, Bn)
```

- Y = 0 khi A = B (một nhánh NMOS dẫn); Y = 1 khi A ≠ B (mạng PMOS dẫn).
- Ngõ ra luôn nối cứng tới VDD hoặc VSS, nên mức ra đủ 0 / 1,2 V. Ngõ vào chỉ thấy cổng MOS (tải điện dung).
- Nhược: 12 MOS, tổng W 3,60 µm; tín hiệu qua inverter rồi qua 2 MOS nối tiếp.

### 2.2 XOR2_TG: cổng truyền, 8 transistor

```
An = ¬A, Bn = ¬B                         (2 inverter)
TG1 = MN2 (cổng An) + MP2 (cổng A): dẫn khi A = 0, truyền B   → Y
TG2 = MN3 (cổng A)  + MP3 (cổng An): dẫn khi A = 1, truyền Bn → Y
```

- Mỗi TG có cả NMOS lẫn PMOS, nên truyền đủ cả mức 0 lẫn mức 1 (NMOS truyền 0 tốt, PMOS truyền 1 tốt).
- Y được nối tới B hoặc Bn qua TG, nên dòng nạp/xả tải của Y đi qua TG (điện trở R_TG) rồi tới cổng đang lái B hoặc Bn.

### 2.3 XOR2_TG6: 6 transistor

```
An = ¬A                                  (MN0/MP0)
MN2 (cổng An, nối B–Y) + MP2 (cổng A, nối B–Y): TG, dẫn khi A = 0  → Y = B
MN1 (cổng B, nối An–Y): dẫn khi B = 1    → Y = An
MP1 (cổng B, nối A–Y) : dẫn khi B = 0    → Y = A
```

Xét đủ 4 trường hợp:

| A B | Đường dẫn tới Y | Y | Mức ra |
|---|---|---|---|
| 0 0 | TG truyền B = 0; MP1 truyền A = 0 (PMOS truyền 0 kém) | 0 | đủ 0 V nhờ TG |
| 0 1 | TG truyền B = 1; MN1 truyền An = 1 (NMOS truyền 1 kém) | 1 | đủ 1,2 V nhờ TG |
| 1 0 | TG tắt; MP1 truyền A = 1 (PMOS truyền 1 tốt) | 1 | đủ 1,2 V |
| 1 1 | TG tắt; MN1 truyền An = 0 (NMOS truyền 0 tốt) | 0 | đủ 0 V |

- Bỏ được inverter của B và một TG: chỉ còn 6 MOS, tổng W 1,44 µm (−60 % so với CMOS).
- Cặp MN1/MP1 rộng gấp đôi (0,24 / 0,48 µm) vì nó lái Y một mình khi A = 1; quét 8 bộ kích thước, đây là điểm cân bằng trễ và năng lượng.
- Điểm yếu: Y được lái trực tiếp từ chân A hoặc B (không qua cổng phục hồi). Cổng phía trước phải đủ mạnh, và không nên nối tiếp nhiều tầng XOR 6T: mỗi tầng thêm một điện trở R_TG vào đường nạp tụ (xem [XORTAP8.md](XORTAP8.md)).

### 2.4 XNOR2_X1: CMOS tĩnh, 12 transistor

```
An = ¬A, Bn = ¬B
Y  = ¬(A·Bn + An·B)
  kéo xuống: (MN2–MN3: A nối tiếp Bn) song song (MN4–MN5: An nối tiếp B)
  kéo lên  : (MP2 ∥ MP3: An, B) nối tiếp (MP4 ∥ MP5: A, Bn)
```

Cùng khung với XOR2_X1, chỉ đổi chỗ A/An (hoặc B/Bn) ở cổng phức. CFSR_FB_OPT dùng nó ở tầng cuối:
FB = XNOR(t67, ¬W) = t67 ⊕ W, mức ra phục hồi đủ để lái ngõ D.

## 3. Testbench và vector

Mỗi ngõ vào qua 2 INV_X1 đệm (nguồn `A0`, `B0` → `A`, `B`); Y tải 4 INV_X1; T = 1 ns.
9 vector duyệt mọi cạnh (A đổi, B đổi, cả hai đổi):

| k | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|---|
| A B | 00 | 01 | 11 | 10 | 00 | 10 | 11 | 01 | 00 |
| Y mong đợi (XOR) | 0 | 1 | 0 | 1 | 0 | 1 | 0 | 1 | 0 |
| Y mong đợi (XNOR) | 1 | 0 | 1 | 0 | 1 | 0 | 1 | 0 | 1 |

Chế độ STRICT: mức 1 phải > 1,08 V, mức 0 phải < 0,12 V tại t = (k+1)·1 ns − 20 ps. Chế độ này bắt được trường hợp TG truyền mức bị suy.

Bản FO8 dùng cùng 9 vector, chỉ thay tải 4 INV_X1 bằng 8 INV_X1. So FO4 với FO8 cho thấy trễ tăng theo C_L:
t_p ≈ C_L · (VDD/2) / I, nên cổng có dòng lái yếu (TG, phụ thuộc cổng phía trước) tăng trễ nhiều hơn cổng CMOS.

## 4. Chạy trong ADE L

1. Mở `TV3_CELLS / TB_XOR2_TG6_CMP / schematic`, Launch > ADE L, Session > Load State > Cellview > `ade_NN`.
2. CIW: `load("~/TSPC_TV3/tb_ade/tb_ade.il")` (chuẩn bị ở [mục 0 hướng dẫn chung](../HUONG_DAN_TEST.md#0-chuẩn-bị-từ-repo-làm-một-lần)).
3. Netlist and Run. Đọc Outputs: `SO VECTOR DUNG` = 9, `tre lon nhat (ps)`, `cong suat TB (uW)`, `nang luong / phep (pJ)`, `v00..v08` = 1.
4. Xem nút trong: Results > Direct Plot > Transient Signal, click trên schematic của cell (Descend vào `XDUT`) để vẽ `An`. Chỉ vẽ được nếu đã lưu (Outputs > To Be Saved).
5. Đo mức ra từng vector bằng Calculator: `value(VT("/Y") 1.98n)`, `value(VT("/Y") 2.98n)`, …
6. So 3 cell: mở cùng lúc 3 ViVA, hoặc vẽ `VT("/Y")` của 3 lần chạy trên một cửa sổ (Results Browser, kéo thả).

## 5. Kết quả (PASS 9/9 cả 3 corner)

Số dưới đây là trước layout, ADE L. Sau layout (`av_extracted`), tải FO8 và đủ 3 corner: `KET_QUA_TV3.md` mục 14.

| Cell | MOS | Tổng W | Trễ NN | Trễ SS | Trễ FF | Năng lượng NN |
|---|---|---|---|---|---|---|
| XOR2_X1 | 12 | 3,60 µm | 81,9 ps | 114,0 ps | 64,9 ps | 0,0108 pJ |
| XOR2_TG | 8 | 2,16 µm | 75,1 ps | 103,6 ps | 60,1 ps | 0,0113 pJ |
| XOR2_TG6 | 6 | 1,44 µm | 72,3 ps | 101,0 ps | 57,1 ps | 0,0099 pJ |

Vì sao TG6 nhanh và ít năng lượng hơn: ít MOS hơn, nên tụ ký sinh nội (tụ máng, tụ cổng của inverter B) nhỏ hơn.
Tín hiệu đi qua 1 TG thay vì inverter cộng 2 MOS nối tiếp. Đổi lại, dòng nạp Y lấy từ cổng lái B (đệm INV_X1 thứ hai).

Ảnh: `anh/ade_l/XOR2_*_cmp_<corner>.png`, `anh/viva_ade/…`; log từng vector: `log/XOR2_*_cmp_<corner>.log`.
