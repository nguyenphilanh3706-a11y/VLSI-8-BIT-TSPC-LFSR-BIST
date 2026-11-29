# CFSR_loop: thanh ghi dịch 8 bit chạy vòng kín (LFSR kẹt, CFSR tự thoát)

Testbench: `tb/tb_CFSR_loop.scs` + `tb/tb_CFSR_loop.exp`, schematic `TV3_CELLS / TB_CFSR_LOOP`, chạy qua config view `post`.
Flip-flop mẫu: `tb/dff_mau.scs` (cell `dff_mau` trong TV3_CELLS chỉ có symbol + CDF).
Khối liên quan: [XORTAP8.md](XORTAP8.md), [CFSR_FB.md](CFSR_FB.md), [CFSR_FB_OPT.md](CFSR_FB_OPT.md). Hướng dẫn chung: [../HUONG_DAN_TEST.md](../HUONG_DAN_TEST.md)

## 1. Mạch và công thức

5 thanh ghi 8 bit chạy cùng clock 1 GHz (CLK: vpulse 0 → 1,2 V, chu kỳ 1 ns, trễ 1 ns, sườn 20 ps):

| Nhóm | Khối hồi tiếp (sau layout) | Trạng thái đầu | Kỳ vọng |
|---|---|---|---|
| L | XORTAP8 (LFSR thuần) | 0000 0000 | kẹt ở 0 mãi |
| S | XORTAP8 (LFSR thuần) | 0000 0001 | đi 255 trạng thái khác 0 |
| C | CFSR_FB_CMOS | 0000 0000 | tự thoát khỏi 0, đi đủ 256 trạng thái |
| B | CFSR_FB | 0000 0000 | như C |
| P | CFSR_FB_OPT | 0000 0000 | như C |

Mỗi sườn lên CLK: Q0 ← FB, Qk ← Qk-1 (k = 1..7). FB tính từ trạng thái hiện tại:

```
LFSR:  FB = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7
CFSR:  FB = Q0 ⊕ Q5 ⊕ Q6 ⊕ Q7 ⊕ ¬(Q0 + … + Q6)
```

Vì sao L kẹt: ở 00000000, FB = 0, nên trạng thái kế vẫn là 00000000.
Vì sao C, B, P thoát: ở 00000000, Z = 1 làm FB = 1, nên trạng thái kế là 00000001; từ đó đi hết chuỗi 256 trạng thái rồi quay lại 0.

## 2. Flip-flop mẫu `dff_mau`

```
subckt dff_mau D CLK Q (tham số q0 = mức đầu)
  chốt chủ: công tắc D → m đóng khi CLK < 0,3 V, tụ 1 fF
  chốt tớ : công tắc m → s đóng khi CLK > 0,9 V, tụ 1 fF, Q = s
```

Đây là flip-flop lý tưởng (công tắc relay + nguồn áp phụ thuộc), chỉ để kiểm khối hồi tiếp trong vòng kín.
Nó không thay cho flip-flop TSPC của nhóm, nên tần số ở đây không phải f_max của hệ thống.

Trong Virtuoso, `dff_mau` là cell chỉ có symbol (chân D, CLK, Q) và CDF:
- `simInfo spectre`: termOrder (D CLK Q), componentName `dff_mau`, instParameters (q0).
- Mô hình nằm ở file `dff_mau.scs`. ADE L nạp file này qua Setup > Simulation Files > Definition Files (state đã ghi sẵn).
- Mức đầu của từng flip-flop: tham số `q0` của instance (chọn instance, phím q).

## 3. Kiểm tra

Bảng `.exp` ghi trạng thái 40 bit (L0..L7, S0..S7, C0..C7, B0..B7, P0..P7) ngay trước từng sườn lên CLK, 258 chu kỳ.
Lấy mẫu tại (k+1)·1 ns − 20 ps, STRICT.

Ví dụ 3 dòng đầu:

| k | L | S | C, B, P |
|---|---|---|---|
| 0 | 00 | 01 | 00 |
| 1 | 00 | 03 | 01 |
| 2 | 00 | 07 | 03 |

## 4. Chạy trong ADE L

1. Mở `TV3_CELLS / TB_CFSR_LOOP`, view `post` (khối hồi tiếp dùng view `av_extracted`), Launch > ADE L.
2. Load State `ade_NN_post`. Kiểm Setup > Simulation Files: Definition Files = `<TB_DIR>/dff_mau.scs`.
3. Netlist and Run (khoảng vài phút). `SO VECTOR DUNG` = 258.
4. ViVA: 5 bus L[7:0], S[7:0], C[7:0], B[7:0], P[7:0] dạng thập phân, cùng CLK.
   L nằm yên ở 0. S nhảy giữa các giá trị khác 0. C, B, P rời 0 ngay chu kỳ đầu.
5. Muốn chứng minh đủ 256 trạng thái: Calculator, vẽ bus P rồi đếm số giá trị khác nhau trong 256 chu kỳ đầu.
   Bảng `.exp` (sinh từ mô hình chuẩn) đã chứa đúng chuỗi đó, và 258/258 PASS nghĩa là mạch đi đúng từng bước.

## 5. Kết quả

Xem `KET_QUA_TV3.md` mục "Test bằng ADE L"; log `log/CFSR_loop_<corner>_post.log`, ảnh `anh/ade_l/CFSR_loop_*`.
