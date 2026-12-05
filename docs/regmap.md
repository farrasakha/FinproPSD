# Peta Register AXI-Lite (pet_axi)

Base address default: `0x43C00000` (cek di Address Editor Vivado). Semua register 32 bit.

| Offset | Nama | Arah | Isi |
| --- | --- | --- | --- |
| 0x00 | STATUS | PS baca | [6:0] fullness, [14:8] happiness, [22:16] energy, [30:24] health |
| 0x04 | STATE | PS baca | [1:0] phase, [2] sick, [4:3] mood, [6:5] stage, [7] paused, [8] fast, [12:9] crit |
| 0x08 | AGE | PS baca | [15:0] age_days |
| 0x0C | CMD | PS tulis | bit0 feed, bit1 play, bit2 sleep/wake, bit3 heal (pulsa 1 clock) |
| 0x10 | HIST_ADDR | PS tulis | [8:0] alamat baca BRAM riwayat (0-359) |
| 0x14 | HIST_DATA | PS baca | data riwayat pada HIST_ADDR, format sama dengan STATUS |
| 0x18 | HIST_INFO | PS baca | [8:0] alamat tulis berikutnya, [9] buffer sudah penuh |

Kode phase: 00 EGG, 01 AWAKE, 10 SLEEP, 11 GONE
Kode mood: 00 SAD, 01 NORMAL, 10 HAPPY
Kode stage: 00 egg, 01 baby, 10 teen, 11 adult

Sampel terbaru ada di alamat `(HIST_INFO[8:0] - 1 + 360) % 360`.
