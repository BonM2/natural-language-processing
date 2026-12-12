# Bộ phân tích cú pháp DCG cho tiếng Việt — Báo cáo đồ án

| Học phần | Lớp | Học kỳ / Năm học |
| :--- | :--- | :--- |
| Ngôn ngữ học máy tính | [Mã lớp, VD: DCT123C1] | HK1 / 2026–2027 |

**Thành viên**
1. [Họ và tên] — [MSSV]
2. [Họ và tên] — [MSSV] *(xóa dòng này nếu làm cá nhân)*

**Môi trường:** SWI-Prolog [phiên bản, VD: 9.2.x] *(đối chiếu tự động bằng kịch bản mô phỏng backtracking Prolog chuẩn trên Python 3.13.5 tại môi trường kiểm tra cục bộ)*

---

## Tóm tắt

Đồ án tập trung vào việc thiết kế văn phạm phi ngữ cảnh (CFG), chuyển đổi sang văn phạm mệnh đề xác định (DCG) trong Prolog kèm các tham số phụ mang thông tin cú pháp, và xây dựng bộ dữ liệu kiểm thử cho một tập con tiếng Việt gồm năm hiện tượng ngữ pháp từ **H1** đến **H5** (nội động từ, động từ có bổ ngữ là cụm danh từ hoặc cụm động từ, cụm danh từ mở rộng, trạng ngữ chỉ thời gian đầu câu kèm cụm giới từ chỉ nơi chốn, và phủ định trước động từ). Văn phạm được xây dựng trên kho từ vựng cố định `lexicon.pl` (60 mục từ duy nhất, 62 sự kiện `entry/2` thuộc 19 lớp từ vựng và 4 ràng buộc loại từ `unit_for/2`). Tập CFG gồm 44 luật cấu trúc cụm từ và 12 nhóm luật tiền kết thúc ánh xạ từ `lexicon.pl`; khi chuyển sang DCG (`grammar.pl`), ba luật đệ quy trái của cụm danh từ (`NP -> NP ADJP | NP DEM | NP ADJP DEM`) được viết lại bằng tầng cơ sở `np_un/4` để đảm bảo dừng hữu hạn, đồng thời bổ sung các tham số phụ (`Subcat`, `VPForm`, `HasPP`, `NPKind`, `NounClass`, `AdvClass` và `unit_for/2`) nhằm loại bỏ chuỗi sai ngữ pháp và ngăn mơ hồ giả. Bên cạnh 20 câu hạt giống trong `corpus_seed.pl`, nhóm tự xây dựng **18 bản ghi phái sinh** (`derived.pl`, gồm 3 câu cho mỗi phép biến đổi `subst`, `neg`, `time`, `loc`, `dem`, `adjp`) và **11 ca kiểm thử** (`tests.pl`, gồm 3 câu mơ hồ và 4 cặp tối thiểu chuỗi bị bác bỏ – câu đối chứng). Kết quả chạy kiểm chứng đạt **100% trên cả ba tập**: **20/20** câu hạt giống, **18/18** câu phái sinh và **11/11** ca kiểm thử của nhóm đều có `Thiếu = 0` và `Thừa = 0`.

---

## 1 Giới thiệu

Mục tiêu của đồ án là xây dựng bộ phân tích cú pháp DCG (`s//1`) cho một tập con tiếng Việt có kiểm soát, vừa sinh đúng toàn bộ tập cây cú pháp chuẩn (kể cả các cây hợp lệ của câu mơ hồ gắn cụm giới từ), vừa bác bỏ được các chuỗi sai trật tự, thiếu thành phần hoặc vi phạm ràng buộc ngữ pháp nhờ cơ chế hợp nhất (unification) tham số phụ của Prolog.

**Phạm vi tiếng Việt được xử lý (H1–H5):**
- **H1 — Nội động từ:** Các động từ không nhận tân ngữ như *mỉm cười*, *học*, *làm việc*, *nghỉ* (ví dụ `s01`: *Lan đang mỉm cười.*, `s11`: *Hoa đang học ở nhà.*).
- **H2 — Động từ có bổ ngữ:** Ngoại động từ có tân ngữ là cụm danh từ (*đọc sách*, *mượn hai cuốn sách mới*, *học bài*) và động từ *thích* (lớp `vp_complement_verb`) nhận bổ ngữ là một cụm động từ trần không phó từ như *thích đọc sách* (`s06`).
- **H3 — Cụm danh từ mở rộng:** Cụm danh từ có thể chứa định từ (*các*, *những*, *mỗi*), số từ (*một*, *hai*, *ba*), danh từ chỉ đơn vị (*cuốn*, *quyển*, *tờ* đi đúng cặp `unit_for/2`), cụm tính từ (*mới*, *cũ*, *rất hay*), chỉ định từ (*này*, *đó*) và danh từ xưng hô *anh* đứng trước cụm danh từ chỉ người (*anh sinh viên đó*).
- **H4 — Trạng ngữ chỉ thời gian đầu câu + dấu phẩy và cụm giới từ chỉ nơi chốn:** Trạng ngữ thời gian (*hôm qua*, *hôm nay*, *sáng nay*, *tuần trước*, *tối qua*) đứng đầu câu kèm token dấu phẩy `','`; cụm giới từ chỉ nơi chốn (*ở*, *trong*, *tại* + cụm danh từ chỉ nơi chốn) gắn vào cuối `vp` hoặc cuối `s`.
- **H5 — Phủ định trước động từ:** Phó từ phủ định *không* hoặc *chưa* đứng trực tiếp trước động từ trong cụm động từ (`vp(neg('không'), v(...), ...)`).

**Những hiện tượng nằm ngoài phạm vi:**
- Câu nghi vấn (*có... không*, *ai*, *gì*, *ở đâu*), câu cầu khiến, câu cảm thán và câu bị động (*bị*, *được*).
- Câu ghép, câu phức có liên từ (*và*, *nhưng*, *vì*, *nếu... thì*) hoặc mệnh đề quan hệ (*mà*).
- Các cấu trúc có từ hai cụm giới từ nơi chốn trở lên trong một mệnh đề đơn, tổ hợp hai phó từ liên tiếp trước động từ (như *đang rất thích*), hoặc dùng phó từ mức độ *rất* trước các động từ ngoài *thích*.
- Dấu câu ngoài dấu phẩy sau trạng ngữ thời gian đầu câu, từ vựng ngoài 60 mục từ trong `lexicon.pl` và các danh từ chỉ đơn vị không có cặp tương ứng trong `unit_for/2` (*cái*, *con*).

---

## 2 Văn phạm

### 2.1 Dữ liệu và biểu diễn

**Tệp từ vựng (`lexicon.pl`):** Chứa tổng cộng **60 mục từ duy nhất** được khai báo qua **62 sự kiện `entry/2`** thuộc **19 lớp từ vựng** (hai từ đa nghĩa ngữ pháp có 2 lớp là `'học'` thuộc `intransitive` và `transitive`; `'thích'` thuộc `transitive` và `vp_complement_verb`) cùng **4 sự kiện `unit_for/2`** quy định cặp danh từ đơn vị – danh từ chính hợp lệ: `('cuốn', 'sách')`, `('cuốn', 'tạp chí')`, `('quyển', 'sách')`, `('tờ', 'báo')`. Bảng phân bố 19 lớp từ vựng:

| Lớp trong `entry/2` | Số mục từ | Nhãn cây | Ví dụ trong `lexicon.pl` |
| :--- | :---: | :--- | :--- |
| `proper_name` | 5 | `pn` | `'lan'`, `'minh'`, `'hoa'`, `'nam'`, `'an'` |
| `pronoun` | 1 | `pn` | `'anh ấy'` |
| `person_noun` | 3 | `n` | `'sinh viên'`, `'giảng viên'`, `'thủ thư'` |
| `object_noun` | 5 | `n` | `'sách'`, `'báo'`, `'tạp chí'`, `'máy tính'`, `'bài'` |
| `place_noun` | 3 | `n` | `'thư viện'`, `'nhà'`, `'lớp'` |
| `title_noun` | 1 | `n` | `'anh'` |
| `unit_noun` | 5 | `un` | `'cuốn'`, `'quyển'`, `'tờ'`, `'cái'`, `'con'` |
| `intransitive` | 4 | `v` | `'mỉm cười'`, `'học'`, `'làm việc'`, `'nghỉ'` |
| `transitive` | 9 | `v` | `'đọc'`, `'mượn'`, `'trả'`, `'tìm'`, `'xem'`, `'nộp'`, `'thích'`, `'làm'`, `'học'` |
| `vp_complement_verb` | 1 | `v` | `'thích'` |
| `aspect_adverb` | 2 | `adv` | `'đang'`, `'đã'` |
| `degree_adverb` | 1 | `adv` | `'rất'` |
| `negation` | 2 | `neg` | `'không'`, `'chưa'` |
| `adjective` | 4 | `adj` | `'mới'`, `'cũ'`, `'hay'`, `'khó'` |
| `determiner` | 3 | `det` | `'các'`, `'những'`, `'mỗi'` |
| `cardinal` | 3 | `cd` | `'một'`, `'hai'`, `'ba'` |
| `demonstrative` | 2 | `dem` | `'này'`, `'đó'` |
| `preposition` | 3 | `p` | `'ở'`, `'trong'`, `'tại'` |
| `time_adverb` | 5 | `advp_time` | `'hôm qua'`, `'hôm nay'`, `'sáng nay'`, `'tuần trước'`, `'tối qua'` |

**Tập 20 câu hạt giống (`corpus_seed.pl`):** Gồm 20 sự kiện `seed/4` (`s01`–`s20`) và 4 sự kiện `seed_alternative/2` (`s09`–`s12`, mỗi câu có thêm cây thứ hai khi cụm giới từ nơi chốn gắn lên nút `s`). Mỗi câu có thể mang nhiều mã hiện tượng: **H1** xuất hiện ở 3 câu (`s01`, `s11`, `s16`), **H2** ở 17 câu (`s02`–`s10`, `s12`–`s15`, `s17`–`s20`), **H3** ở 10 câu (`s02`, `s04`, `s06`–`s08`, `s12`, `s15`, `s17`, `s18`, `s20`), **H4** ở 6 câu (`s09`–`s12`, `s16`, `s19`) và **H5** ở 4 câu (`s13`–`s15`, `s20`).

**Quy ước biểu diễn:** Mọi token được viết thường, chuẩn Unicode NFC; mục từ nhiều tiếng là một atom duy nhất (`'sinh viên'`, `'tạp chí'`, `'sáng nay'`), bỏ dấu chấm cuối câu, giữ token `','` riêng sau trạng ngữ thời gian đầu câu. Cây cú pháp là term Prolog lồng nhau khớp với cây chuẩn trong `corpus_seed.pl`:

```text
Câu:   Minh mượn hai cuốn sách mới.
Token: ['minh', 'mượn', 'hai', 'cuốn', 'sách', 'mới']
Cây:   s(np(pn('minh')), vp(v('mượn'), np(det(cd('hai')), np(np(un('cuốn'), n('sách')), adjp(adj('mới'))))))
```

### 2.2 Văn phạm CFG

Ký hiệu khởi đầu là `S`. Toàn bộ 44 luật cấu trúc cụm từ của CFG (cùng 12 nhóm luật tiền kết thúc từ vựng) được thiết kế để vế phải khớp chính xác với các nút con trong `conventions.pdf`:

| STT | Luật CFG | Ví dụ cụm từ |
| :---: | :--- | :--- |
| 1 | `S -> NP VP` | *Lan đang mỉm cười* |
| 2 | `S -> NP VP PP` | *Hoa đang học ở nhà* |
| 3 | `S -> ADVP_TIME ',' NP VP` | *Hôm nay, Nam nghỉ* |
| 4 | `S -> ADVP_TIME ',' NP VP PP` | *Sáng nay, Nam học bài ở thư viện* |
| 5 | `NP -> PN` | *Lan*, *anh ấy* |
| 6 | `NP -> N` | *sách*, *sinh viên*, *thư viện* |
| 7 | `NP -> N ADJP` | *sách cũ* |
| 8 | `NP -> N DEM` | *sinh viên này* |
| 9 | `NP -> N ADJP DEM` | *tạp chí mới này* |
| 10 | `NP -> UN N` | *tờ báo*, *cuốn sách* |
| 11 | `NP -> NP ADJP` *(đệ quy trái)* | *cuốn sách mới*, *cuốn sách rất hay* |
| 12 | `NP -> NP DEM` *(đệ quy trái)* | *tờ báo đó* |
| 13 | `NP -> NP ADJP DEM` *(đệ quy trái)* | *cuốn tạp chí mới này* |
| 14 | `NP -> DET NP` | *các sinh viên*, *hai cuốn sách mới* |
| 15 | `NP -> N NP` | *anh sinh viên đó* |
| 16 | `DET -> CD` | *một*, *hai*, *ba* |
| 17 | `ADJP -> ADJ` | *mới*, *cũ* |
| 18 | `ADJP -> ADV ADJ` | *rất hay* |
| 19 | `PP -> P NP` | *ở thư viện*, *trong thư viện*, *tại nhà* |
| 20 | `ADVP -> ADV` | *đang*, *đã*, *rất* |
| 21 | `VP -> V` | *nghỉ* |
| 22 | `VP -> V PP` | *học ở lớp* |
| 23 | `VP -> ADVP V` | *đang mỉm cười* |
| 24 | `VP -> ADVP V PP` | *đang học ở nhà* |
| 25 | `VP -> NEG V` | *không nghỉ* |
| 26 | `VP -> NEG V PP` | *chưa học tại lớp* |
| 27 | `VP -> ADVP NEG V` | *đang không làm việc* |
| 28 | `VP -> ADVP NEG V PP` | *đang chưa nghỉ ở nhà* |
| 29 | `VP -> V NP` | *mượn hai cuốn sách mới* |
| 30 | `VP -> V NP PP` | *học bài ở thư viện* |
| 31 | `VP -> ADVP V NP` | *đang đọc sách* |
| 32 | `VP -> ADVP V NP PP` | *đang đọc sách trong thư viện* |
| 33 | `VP -> NEG V NP` | *không đọc sách* |
| 34 | `VP -> NEG V NP PP` | *không đọc sách ở nhà* |
| 35 | `VP -> ADVP NEG V NP` | *đã không trả tạp chí* |
| 36 | `VP -> ADVP NEG V NP PP` | *đang chưa nộp bài ở lớp* |
| 37 | `VP -> V VP` | *thích đọc sách* |
| 38 | `VP -> V VP PP` | *thích đọc báo ở thư viện* |
| 39 | `VP -> ADVP V VP` | *rất thích đọc sách* |
| 40 | `VP -> ADVP V VP PP` | *rất thích đọc báo ở thư viện* |
| 41 | `VP -> NEG V VP` | *không thích đọc sách* |
| 42 | `VP -> NEG V VP PP` | *chưa thích làm bài ở lớp* |
| 43 | `VP -> ADVP NEG V VP` | *đang không thích đọc báo* |
| 44 | `VP -> ADVP NEG V VP PP` | *đã không thích học ở nhà* |

**Luật tiền kết thúc (lấy từ `lexicon.pl`):**
- `PN`: `proper_name`, `pronoun` (*Lan*, *anh ấy*)
- `N`: `person_noun`, `object_noun`, `place_noun`, `title_noun` (*sinh viên*, *sách*, *nhà*, *anh*)
- `UN`: `unit_noun` (*cuốn*, *quyển*, *tờ*, *cái*, *con*)
- `V`: `intransitive`, `transitive`, `vp_complement_verb` (*mỉm cười*, *đọc*, *thích*)
- `ADV`: `aspect_adverb`, `degree_adverb` (*đang*, *đã*, *rất*)
- `NEG`: `negation` (*không*, *chưa*)
- `ADJ`: `adjective` (*mới*, *cũ*, *hay*, *khó*)
- `DET`: `determiner` (*các*, *những*, *mỗi*)
- `CD`: `cardinal` (*một*, *hai*, *ba*)
- `DEM`: `demonstrative` (*này*, *đó*)
- `P`: `preposition` (*ở*, *trong*, *tại*)
- `ADVP_TIME`: `time_adverb` (*hôm qua*, *hôm nay*, *sáng nay*, *tuần trước*, *tối qua*)

**Luật gây mơ hồ và luật đệ quy trái:**
- **Mơ hồ gắn kết cụm giới từ (PP attachment):** Cặp luật `S -> NP VP PP` (hoặc `S -> ADVP_TIME ',' NP VP PP`) và các luật `VP -> ... PP` cùng phân tích được cụm giới từ ở cuối câu: hoặc là con cuối của `VP` (bổ nghĩa cho động từ), hoặc là con cuối của `S` (bổ nghĩa cho cả câu). Ví dụ câu `s11` (*Hoa đang học ở nhà*) sinh ra 2 cây chuẩn:
  1. `s(np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('nhà')))))`
  2. `s(np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('nhà'))))`
- **Lưu ý mơ hồ ở CFG thuần cần kiểm soát khi chuyển sang DCG:** Nếu không có tham số phụ, các luật `NP -> NP ADJP | NP DEM | NP ADJP DEM` kết hợp với `NP -> N` sẽ trùng lặp với `NP -> N ADJP | N DEM | N ADJP DEM`; đồng thời `VP -> V VP` cho phép `VP` bổ ngữ bên trong tiếp tục mang `PP`, sinh thêm cây thừa cho câu có *thích ... ở thư viện*.
- **Luật đệ quy trái:** Ba luật 11, 12, 13 (`NP -> NP ADJP`, `NP -> NP DEM`, `NP -> NP ADJP DEM`) có vế phải bắt đầu trực tiếp bằng chính ký hiệu không kết thúc `NP` ở vế trái. Nếu chuyển nguyên văn sang DCG (Prolog thực thi đệ quy trái từ trên xuống), bộ phân tích sẽ lặp vô hạn.

### 2.3 Chuyển CFG thành DCG

**Cách viết lại luật đệ quy trái trước khi chuyển sang DCG:** Theo `conventions.pdf`, lớp lồng `np(np(un(U), n(N)), ...)` chỉ xuất hiện khi cụm danh từ có danh từ chỉ đơn vị (`UN N`) đi kèm `ADJP` và/hoặc `DEM` (trong khi `N` đứng một mình không có `un` chỉ tạo cấu trúc phẳng `np(n(N), ...)`). Do đó, nhóm tách riêng phi kết thúc không đệ quy `np_un(np(UN, N), Class) --> un(UN, U), n_common(N, Word, Class), { unit_for(U, Word) }.` làm tầng cơ sở cho bốn trường hợp:
- Không bổ ngữ sau: `np(Tree, un_bare, C) --> np_un(Tree, C).` (thay cho luật 10)
- Có `ADJP`, `DEM`, hoặc cả hai: `np(np(NP_UN, ADJP), un_mod, C) --> np_un(NP_UN, C), adjp(ADJP).`, `np(np(NP_UN, DEM), un_mod, C) --> np_un(NP_UN, C), dem(DEM).`, `np(np(NP_UN, ADJP, DEM), un_mod, C) --> np_un(NP_UN, C), adjp(ADJP), dem(DEM).` (thay cho các luật 11–13).
Cách viết lại này vừa triệt tiêu hoàn toàn đệ quy trái, vừa loại bỏ sự chồng chéo với `NP -> N ADJP | N DEM | N ADJP DEM`.

**Bảng đối chiếu CFG – DCG (`grammar.pl`):**

| STT | Luật CFG | Luật DCG tương ứng trong `grammar.pl` |
| :---: | :--- | :--- |
| 1 | `S -> NP VP` | `s(s(NP, VP)) --> np(NP, _, _), vp(VP, _, _).` |
| 2 | `S -> NP VP PP` | `s(s(NP, VP, PP)) --> np(NP, _, _), vp(VP, _, no_pp), pp(PP).` |
| 3 | `S -> ADVP_TIME ',' NP VP` | `s(s(AT, ',', NP, VP)) --> advp_time(AT), [','], np(NP, _, _), vp(VP, _, _).` |
| 4 | `S -> ADVP_TIME ',' NP VP PP` | `s(s(AT, ',', NP, VP, PP)) --> advp_time(AT), [','], np(NP, _, _), vp(VP, _, no_pp), pp(PP).` |
| 5 | `NP -> PN` | `np(np(PN), pn, person_noun) --> pn(PN).` |
| 6 | `NP -> N` | `np(np(N), common, C) --> n_common(N, _, C).` |
| 7 | `NP -> N ADJP` | `np(np(N, ADJP), common, C) --> n_common(N, _, C), adjp(ADJP).` |
| 8 | `NP -> N DEM` | `np(np(N, DEM), common, C) --> n_common(N, _, C), dem(DEM).` |
| 9 | `NP -> N ADJP DEM` | `np(np(N, ADJP, DEM), common, C) --> n_common(N, _, C), adjp(ADJP), dem(DEM).` |
| 10 | `NP -> UN N` | `np(Tree, un_bare, C) --> np_un(Tree, C).` |
| 11 | `NP -> NP ADJP` *(viết lại)* | `np(np(NP_UN, ADJP), un_mod, C) --> np_un(NP_UN, C), adjp(ADJP).` |
| 12 | `NP -> NP DEM` *(viết lại)* | `np(np(NP_UN, DEM), un_mod, C) --> np_un(NP_UN, C), dem(DEM).` |
| 13 | `NP -> NP ADJP DEM` *(viết lại)* | `np(np(NP_UN, ADJP, DEM), un_mod, C) --> np_un(NP_UN, C), adjp(ADJP), dem(DEM).` |
| 14 | `NP -> DET NP` | `np(np(DET, NP), det, C) --> det(DET), np(NP, Kind, C), { countable_np(Kind) }.` |
| 15 | `NP -> N NP` | `np(np(NT, NP), titled, person_noun) --> n_title(NT), np(NP, common, person_noun).` |
| 16 | `DET -> CD` | `det(det(CD)) --> cd(CD).` |
| 17 | `ADJP -> ADJ` | `adjp(adjp(ADJ)) --> adj(ADJ).` |
| 18 | `ADJP -> ADV ADJ` | `adjp(adjp(ADV, ADJ)) --> adv(ADV, degree_adverb), adj(ADJ).` |
| 19 | `PP -> P NP` | `pp(pp(P, NP)) --> p(P), np(NP, _, place_noun).` |
| 20 | `ADVP -> ADV` | `advp(advp(ADV), AdvClass) --> adv(ADV, AdvClass).` |
| 21 | `VP -> V` | `vp(vp(V), bare, no_pp) --> v(V, intransitive).` |
| 22 | `VP -> V PP` | `vp(vp(V, PP), full, has_pp) --> v(V, intransitive), pp(PP).` |
| 23 | `VP -> ADVP V` | `vp(vp(ADVP, V), full, no_pp) --> advp(ADVP, AC), v(V, intransitive), { advp_for_verb(AC, V) }.` |
| 24 | `VP -> ADVP V PP` | `vp(vp(ADVP, V, PP), full, has_pp) --> advp(ADVP, AC), v(V, intransitive), { advp_for_verb(AC, V) }, pp(PP).` |
| 25 | `VP -> NEG V` | `vp(vp(NEG, V), full, no_pp) --> neg(NEG), v(V, intransitive).` |
| 26 | `VP -> NEG V PP` | `vp(vp(NEG, V, PP), full, has_pp) --> neg(NEG), v(V, intransitive), pp(PP).` |
| 27 | `VP -> ADVP NEG V` | `vp(vp(ADVP, NEG, V), full, no_pp) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, intransitive).` |
| 28 | `VP -> ADVP NEG V PP` | `vp(vp(ADVP, NEG, V, PP), full, has_pp) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, intransitive), pp(PP).` |
| 29 | `VP -> V NP` | `vp(vp(V, NP), bare, no_pp) --> v(V, transitive), np(NP, _, _).` |
| 30 | `VP -> V NP PP` | `vp(vp(V, NP, PP), full, has_pp) --> v(V, transitive), np(NP, _, _), pp(PP).` |
| 31 | `VP -> ADVP V NP` | `vp(vp(ADVP, V, NP), full, no_pp) --> advp(ADVP, AC), v(V, transitive), { advp_for_verb(AC, V) }, np(NP, _, _).` |
| 32 | `VP -> ADVP V NP PP` | `vp(vp(ADVP, V, NP, PP), full, has_pp) --> advp(ADVP, AC), v(V, transitive), { advp_for_verb(AC, V) }, np(NP, _, _), pp(PP).` |
| 33 | `VP -> NEG V NP` | `vp(vp(NEG, V, NP), full, no_pp) --> neg(NEG), v(V, transitive), np(NP, _, _).` |
| 34 | `VP -> NEG V NP PP` | `vp(vp(NEG, V, NP, PP), full, has_pp) --> neg(NEG), v(V, transitive), np(NP, _, _), pp(PP).` |
| 35 | `VP -> ADVP NEG V NP` | `vp(vp(ADVP, NEG, V, NP), full, no_pp) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, transitive), np(NP, _, _).` |
| 36 | `VP -> ADVP NEG V NP PP` | `vp(vp(ADVP, NEG, V, NP, PP), full, has_pp) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, transitive), np(NP, _, _), pp(PP).` |
| 37 | `VP -> V VP` | `vp(vp(V, VP2), full, no_pp) --> v(V, vp_complement_verb), vp(VP2, bare, no_pp).` |
| 38 | `VP -> V VP PP` | `vp(vp(V, VP2, PP), full, has_pp) --> v(V, vp_complement_verb), vp(VP2, bare, no_pp), pp(PP).` |
| 39 | `VP -> ADVP V VP` | `vp(vp(ADVP, V, VP2), full, no_pp) --> advp(ADVP, AC), v(V, vp_complement_verb), { advp_for_verb(AC, V) }, vp(VP2, bare, no_pp).` |
| 40 | `VP -> ADVP V VP PP` | `vp(vp(ADVP, V, VP2, PP), full, has_pp) --> advp(ADVP, AC), v(V, vp_complement_verb), { advp_for_verb(AC, V) }, vp(VP2, bare, no_pp), pp(PP).` |
| 41 | `VP -> NEG V VP` | `vp(vp(NEG, V, VP2), full, no_pp) --> neg(NEG), v(V, vp_complement_verb), vp(VP2, bare, no_pp).` |
| 42 | `VP -> NEG V VP PP` | `vp(vp(NEG, V, VP2, PP), full, has_pp) --> neg(NEG), v(V, vp_complement_verb), vp(VP2, bare, no_pp), pp(PP).` |
| 43 | `VP -> ADVP NEG V VP` | `vp(vp(ADVP, NEG, V, VP2), full, no_pp) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, vp_complement_verb), vp(VP2, bare, no_pp).` |
| 44 | `VP -> ADVP NEG V VP PP` | `vp(vp(ADVP, NEG, V, VP2, PP), full, has_pp) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, vp_complement_verb), vp(VP2, bare, no_pp), pp(PP).` |

Các luật từ vựng và vị từ phụ trợ đi kèm trong `grammar.pl` (lưu ý trong `grammar.pl`, hai mệnh đề của `det//1` gồm `det(det(CD)) --> cd(CD).` ở STT 16 và `det(det(W)) --> [W], { entry(W, determiner) }.` được đặt liền kề nhau để không phát sinh cảnh báo `discontiguous`):
```prolog
:- encoding(utf8).
:- ensure_loaded(lexicon).

np_un(np(UN, N), Class) --> un(UN, U), n_common(N, Word, Class), { unit_for(U, Word) }.

countable_np(common).
countable_np(un_bare).
countable_np(un_mod).
countable_np(titled).

advp_for_verb(aspect_adverb, _).
advp_for_verb(degree_adverb, v('thích')).

pn(pn(W))              --> [W], { entry(W, proper_name) ; entry(W, pronoun) }.
n_common(n(W), W, C)   --> [W], { (C = person_noun ; C = object_noun ; C = place_noun), entry(W, C) }.
n_title(n(W))          --> [W], { entry(W, title_noun) }.
un(un(W), W)           --> [W], { entry(W, unit_noun) }.
v(v(W), Subcat)        --> [W], { (Subcat = intransitive ; Subcat = transitive ; Subcat = vp_complement_verb), entry(W, Subcat) }.
adv(adv(W), AC)        --> [W], { (AC = aspect_adverb ; AC = degree_adverb), entry(W, AC) }.
neg(neg(W))            --> [W], { entry(W, negation) }.
adj(adj(W))            --> [W], { entry(W, adjective) }.
det(det(W))            --> [W], { entry(W, determiner) }.
cd(cd(W))              --> [W], { entry(W, cardinal) }.
dem(dem(W))            --> [W], { entry(W, demonstrative) }.
p(p(W))                --> [W], { entry(W, preposition) }.
advp_time(advp_time(W)) --> [W], { entry(W, time_adverb) }.
```

### 2.4 Tham số phụ mang thông tin cú pháp

Văn phạm sử dụng năm nhóm tham số phụ truyền và hợp nhất trực tiếp giữa các nút:
1. **Tiểu loại động từ (`Subcat` trong `v/2`) và khung bổ ngữ của `vp/3`:** Vị từ `v(v(W), Subcat)` gắn nhãn `intransitive`, `transitive`, hoặc `vp_complement_verb`. Tại `vp/3`, các luật không có tân ngữ hợp nhất `Subcat = intransitive`, các luật có `np` tân ngữ hợp nhất `Subcat = transitive`, và các luật nhận `vp` bổ ngữ hợp nhất `Subcat = vp_complement_verb` đồng thời ép `VPForm = bare` và `HasPP = no_pp` ở cụm động từ con (`vp(VP2, bare, no_pp)`).
   - *Chuỗi sai bị CFG chấp nhận nhưng DCG bác bỏ:* `['hoa', 'nghỉ', 'sách']` (CFG khớp `VP -> V NP`, còn DCG bác bỏ vì `'nghỉ'` chỉ có `Subcat = intransitive` không hợp nhất được với `transitive`).
   - *Câu đúng đối chứng:* `['hoa', 'trả', 'sách']` (`'trả'` có `Subcat = transitive`, cho cây `s(np(pn('hoa')), vp(v('trả'), np(n('sách'))))`).
2. **Kiểm tra cặp đơn vị – danh từ (`U`, `Word` và `unit_for/2`):** Vị từ `np_un/2` mang atom danh từ đơn vị `U` từ `un/2` và atom danh từ chính `Word` từ `n_common/3`, rồi kiểm chứng `{ unit_for(U, Word) }`. Nhờ vậy các chuỗi ghép sai loại từ như `['nam', 'mượn', 'tờ', 'sách']` bị bác bỏ, trong khi `['nam', 'mượn', 'tờ', 'báo']` được chấp nhận.
3. **Ngăn gắn hai `PP` và ràng buộc danh từ nơi chốn (`HasPP`, `NounClass`):** `pp/1` chỉ nhận `np(NP, _, place_noun)`, chặn `['lan', 'học', 'ở', 'sách']`; còn `HasPP` (`no_pp` / `has_pp`) ngăn `S -> ... VP PP` gắn thêm `PP` khi `VP` đã chứa `PP`.
4. **Hạn chế phân bố phó từ mức độ (`AdvClass`) và `NP` có định từ (`NPKind`):** `adjp/1` hợp nhất `AdvClass = degree_adverb` (chặn `*sách đang hay`), còn `advp_for_verb/2` chỉ cho phép `degree_adverb` (`'rất'`) đứng trước `v('thích')` (chặn `*anh ấy rất đọc sách`). Tham số `NPKind` qua `countable_np/1` chặn `det` đứng trước danh từ riêng/đại từ hoặc một `det` khác (`*các lan`, `*hai một cuốn sách`), còn `n_title` chỉ ghép với `np(_, common, person_noun)` để chặn `*anh thư viện đó`.

---

## 3 Dữ liệu

### 3.1 Câu phái sinh

**Nguyên tắc chọn câu gốc và viết cây chuẩn:** Nhóm chọn các câu gốc từ `corpus_seed.pl` sao cho điều kiện áp dụng từng phép biến đổi ở Mục 3.2 của yêu cầu đồ án hoàn toàn thỏa mãn (không dùng hai bản ghi ví dụ `'s16_neg'` và `'s03_loc'` trong tài liệu hướng dẫn):
- Với **`subst`**, giữ nguyên cấu trúc cây gốc và chỉ thay lá bằng từ cùng lớp trong `lexicon.pl` (nếu thay danh từ/đơn vị từ thì vẫn thỏa `unit_for/2`).
- Với **`neg`**, chọn câu gốc có `vp` bắt đầu trực tiếp bằng `v(...)` (không có `advp` hay `neg`: `s04`, `s09`, `s19`), chèn `neg('không')` hoặc `neg('chưa')` ngay trước `v(...)`.
- Với **`time`**, chọn câu gốc chưa có `advp_time` (`s02`, `s05`, `s12`), đổi `s(NP, VP[, PP])` thành `s(advp_time(T), ',', NP, VP[, PP])`.
- Với **`loc`**, chọn câu gốc chưa có `pp` (`s01`, `s13`, `s17`), bổ sung `pp(p(P), np(n(Place)))` vào cuối câu và viết **đầy đủ 2 cây chuẩn** (cây A gắn `pp` làm con cuối của `vp`, cây B gắn `pp` làm con cuối của `s`).
- Với **`dem`** và **`adjp`**, chọn câu gốc có tân ngữ là cụm danh từ chưa có `dem` (`s05`, `s14`, `s20`) hoặc chưa có `adjp` (`s10`, `s15`, `s20`), tuân thủ thứ tự `ADJP` đứng trước `DEM` và lồng `np(np(un(U), n(N)), ...)` khi tân ngữ có `un`.
- Nếu câu gốc vốn có 2 cây chuẩn (`s09`, `s10`, `s11`, `s12`), câu phái sinh kế thừa đủ cả 2 cây chuẩn.

**Ví dụ đầy đủ (trường hợp 2 cây chuẩn — phép `loc` trên `s13`):**
- *Câu gốc `s13`:* `['lan', 'không', 'đọc', 'sách']`, cây chuẩn: `s(np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách'))))`.
- *Phép biến đổi `loc`:* Chèn cụm giới từ chỉ nơi chốn *ở nhà* (`pp(p('ở'), np(n('nhà')))`) vào cuối câu.
- *Câu phái sinh `s13_loc`:* *Lan không đọc sách ở nhà.* — Token: `['lan', 'không', 'đọc', 'sách', 'ở', 'nhà']`.
- *Hai cây chuẩn:*
  - Cây 1 (gắn vào `vp`): `s(np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách')), pp(p('ở'), np(n('nhà')))))`
  - Cây 2 (gắn vào `s`): `s(np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách'))), pp(p('ở'), np(n('nhà'))))`

**Bảng tổng hợp 18 câu phái sinh (`derived.pl`):**

| STT | Mã | Số câu phái sinh | Mã các câu gốc đã dùng |
| :---: | :--- | :---: | :--- |
| 1 | `subst` | 3 | `s01`, `s11`, `s17` |
| 2 | `neg` | 3 | `s04`, `s09`, `s19` |
| 3 | `time` | 3 | `s02`, `s05`, `s12` |
| 4 | `loc` | 3 | `s01`, `s13`, `s17` |
| 5 | `dem` | 3 | `s05`, `s14`, `s20` |
| 6 | `adjp` | 3 | `s10`, `s15`, `s20` |
| | **Tổng** | **18** | **14 câu gốc khác nhau (`s01`–`s02`, `s04`–`s05`, `s09`–`s15`, `s17`, `s19`–`s20`)** |

Danh sách chi tiết 18 sự kiện `derived/5`:
```prolog
derived('s01_subst', 's01', subst, ['lan', 'đang', 'làm việc'],
  [s(np(pn('lan')), vp(advp(adv('đang')), v('làm việc')))]).
derived('s11_subst', 's11', subst, ['hoa', 'đang', 'học', 'ở', 'thư viện'],
  [s(np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('thư viện'))))),
   s(np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('thư viện'))))]).
derived('s17_subst', 's17', subst, ['sinh viên', 'này', 'mượn', 'một', 'quyển', 'sách'],
  [s(np(n('sinh viên'), dem('này')), vp(v('mượn'), np(det(cd('một')), np(un('quyển'), n('sách')))))]).

derived('s04_neg', 's04', neg, ['minh', 'không', 'mượn', 'hai', 'cuốn', 'sách', 'mới'],
  [s(np(pn('minh')), vp(neg('không'), v('mượn'), np(det(cd('hai')), np(np(un('cuốn'), n('sách')), adjp(adj('mới'))))))]).
derived('s09_neg', 's09', neg, ['sáng nay', ',', 'nam', 'không', 'học', 'bài', 'ở', 'thư viện'],
  [s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài')), pp(p('ở'), np(n('thư viện'))))),
   s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài'))), pp(p('ở'), np(n('thư viện'))))]).
derived('s19_neg', 's19', neg, ['tuần trước', ',', 'minh', 'chưa', 'trả', 'tạp chí'],
  [s(advp_time('tuần trước'), ',', np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('tạp chí'))))]).

derived('s02_time', 's02', time, ['sáng nay', ',', 'các', 'sinh viên', 'đang', 'làm', 'bài'],
  [s(advp_time('sáng nay'), ',', np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('làm'), np(n('bài'))))]).
derived('s05_time', 's05', time, ['hôm qua', ',', 'hoa', 'đã', 'trả', 'sách'],
  [s(advp_time('hôm qua'), ',', np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('sách'))))]).
derived('s12_time', 's12', time, ['hôm nay', ',', 'các', 'sinh viên', 'đang', 'đọc', 'sách', 'trong', 'thư viện'],
  [s(advp_time('hôm nay'), ',', np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('đọc'), np(n('sách')), pp(p('trong'), np(n('thư viện'))))),
   s(advp_time('hôm nay'), ',', np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('đọc'), np(n('sách'))), pp(p('trong'), np(n('thư viện'))))]).

derived('s01_loc', 's01', loc, ['lan', 'đang', 'mỉm cười', 'ở', 'lớp'],
  [s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười'), pp(p('ở'), np(n('lớp'))))),
   s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')), pp(p('ở'), np(n('lớp'))))]).
derived('s13_loc', 's13', loc, ['lan', 'không', 'đọc', 'sách', 'ở', 'nhà'],
  [s(np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách')), pp(p('ở'), np(n('nhà'))))),
   s(np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách'))), pp(p('ở'), np(n('nhà'))))]).
derived('s17_loc', 's17', loc, ['sinh viên', 'này', 'mượn', 'một', 'cuốn', 'sách', 'tại', 'thư viện'],
  [s(np(n('sinh viên'), dem('này')), vp(v('mượn'), np(det(cd('một')), np(un('cuốn'), n('sách'))), pp(p('tại'), np(n('thư viện'))))),
   s(np(n('sinh viên'), dem('này')), vp(v('mượn'), np(det(cd('một')), np(un('cuốn'), n('sách')))), pp(p('tại'), np(n('thư viện'))))]).

derived('s05_dem', 's05', dem, ['hoa', 'đã', 'trả', 'sách', 'đó'],
  [s(np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('sách'), dem('đó'))))]).
derived('s14_dem', 's14', dem, ['minh', 'chưa', 'trả', 'sách', 'này'],
  [s(np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('sách'), dem('này'))))]).
derived('s20_dem', 's20', dem, ['nam', 'không', 'mượn', 'tờ', 'báo', 'đó'],
  [s(np(pn('nam')), vp(neg('không'), v('mượn'), np(np(un('tờ'), n('báo')), dem('đó'))))]).

derived('s10_adjp', 's10', adjp, ['hôm qua', ',', 'minh', 'mượn', 'sách', 'hay', 'ở', 'thư viện'],
  [s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách'), adjp(adj('hay'))), pp(p('ở'), np(n('thư viện'))))),
   s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách'), adjp(adj('hay')))), pp(p('ở'), np(n('thư viện'))))]).
derived('s15_adjp', 's15', adjp, ['sinh viên', 'này', 'không', 'nộp', 'bài', 'khó'],
  [s(np(n('sinh viên'), dem('này')), vp(neg('không'), v('nộp'), np(n('bài'), adjp(adj('khó')))))]).
derived('s20_adjp', 's20', adjp, ['nam', 'không', 'mượn', 'tờ', 'báo', 'cũ'],
  [s(np(pn('nam')), vp(neg('không'), v('mượn'), np(np(un('tờ'), n('báo')), adjp(adj('cũ')))))]).
```

### 3.2 Bộ kiểm thử của nhóm

Bộ `tests.pl` gồm **11 ca kiểm thử (`tc01`–`tc11`)**, không trùng với các ca ví dụ `t01`–`t03` trong tài liệu yêu cầu:

**1. Ba câu mơ hồ (`tc01`–`tc03`, mỗi câu có 2 cây kỳ vọng):**
- **`tc01`:** `['anh', 'sinh viên', 'này', 'rất', 'thích', 'đọc', 'báo', 'ở', 'thư viện']` (*Anh sinh viên này rất thích đọc báo ở thư viện.*)
  - *Nguồn gốc mơ hồ:* Cụm giới từ `pp(p('ở'), np(n('thư viện')))` có thể gắn làm con cuối của `vp` chính (bổ nghĩa cho cụm *thích đọc báo*) hoặc làm con cuối của `s` (bổ nghĩa địa điểm cho cả câu). Do `vp_complement_verb` ép cụm động từ con (`đọc báo`) phải ở dạng trần (`bare`, `no_pp`), văn phạm không tạo thêm cây thứ ba sai quy ước.
- **`tc02`:** `['tối qua', ',', 'giảng viên', 'không', 'đọc', 'một', 'cuốn', 'tạp chí', 'mới', 'này', 'tại', 'nhà']` (*Tối qua, giảng viên không đọc một cuốn tạp chí mới này tại nhà.*)
  - *Nguồn gốc mơ hồ:* Cụm giới từ *tại nhà* gắn vào `vp` hoặc gắn vào `s`; đồng thời kiểm tra tổ hợp đầy đủ H2 + H3 (số từ, đơn vị từ, cụm tính từ, chỉ định từ) + H4 + H5.
- **`tc03`:** `['các', 'giảng viên', 'đã', 'học', 'tại', 'lớp']` (*Các giảng viên đã học tại lớp.*)
  - *Nguồn gốc mơ hồ:* Cụm giới từ *tại lớp* gắn vào `vp` hoặc gắn vào `s`. Ca này đồng thời kiểm chứng động từ lưỡng tính `'học'` (vừa là `intransitive` vừa là `transitive`): khi không có tân ngữ, nhánh `transitive` bị chặn, không gây mơ hồ giả.

**2. Bốn cặp chuỗi bị bác bỏ – câu đối chứng tối thiểu (`tc04`–`tc11`):**

| Cặp | Mã | Chuỗi token | Kỳ vọng | Thông tin trong văn phạm đã chặn chuỗi sai |
| :---: | :---: | :--- | :---: | :--- |
| 1 | `tc04` | `['nam', 'làm việc', 'bài']` | `[]` | `Subcat` trong `v/2`: `'làm việc'` chỉ là `intransitive`, không thể khớp `transitive` có tân ngữ `'bài'`. |
| 1 | `tc05` | `['nam', 'làm', 'bài']` | 1 cây | Thay `'làm việc'` bằng `'làm'` (`transitive`), câu hợp lệ. |
| 2 | `tc06` | `['an', 'tìm', 'một', 'quyển', 'báo']` | `[]` | Vị từ `{ unit_for(U, Word) }` trong `np_un/2`: `'quyển'` chỉ đi với `'sách'`, không đi với `'báo'`. |
| 2 | `tc07` | `['an', 'tìm', 'một', 'tờ', 'báo']` | 1 cây | Thay `'quyển'` bằng `'tờ'`, thỏa `unit_for('tờ', 'báo')`. |
| 3 | `tc08` | `['anh ấy', 'rất', 'đọc', 'sách']` | `[]` | Ràng buộc `advp_for_verb(degree_adverb, v('thích'))`: phó từ mức độ `'rất'` không đứng trước `'đọc'`. |
| 3 | `tc09` | `['anh ấy', 'rất', 'thích', 'sách']` | 1 cây | Thay `'đọc'` bằng `'thích'`, thỏa `advp_for_verb/2`. |
| 4 | `tc10` | `['anh', 'thư viện', 'đó', 'đang', 'nghỉ']` | `[]` | Ràng buộc `np(NP, common, person_noun)` ở luật `n_title`: `'thư viện'` thuộc `place_noun` nên bị bác bỏ. |
| 4 | `tc11` | `['anh', 'thủ thư', 'đó', 'đang', 'nghỉ']` | 1 cây | Thay `'thư viện'` bằng `'thủ thư'` (`person_noun`), câu hợp lệ. |

---

## 4 Kết quả

Áp dụng quy tắc đối chiếu ở Mục 4.3 của tài liệu yêu cầu: với mỗi câu, ghi `Kỳ vọng` (số cây chuẩn), `Trả về` (số cây văn phạm tạo ra qua `findall/3`), `Khớp` (số cây chuẩn mà văn phạm tạo ra); từ đó `Thiếu = Kỳ vọng - Khớp` và `Thừa = Trả về - Khớp`. Một câu **đạt** khi `Thiếu = 0` và `Thừa = 0`. Bảng đối chiếu chi tiết từng câu đặt tại **Phụ lục A**.

Tất cả 49 mục kiểm tra (20 câu hạt giống, 18 câu phái sinh, 11 ca kiểm thử của nhóm) đều đạt tuyệt đối **100%** (`Thiếu = 0`, `Thừa = 0` ở mọi dòng):

| Tập | Số câu | Số câu đạt |
| :--- | :---: | :---: |
| Hạt giống (`corpus_seed.pl`) | 20 | 20 |
| Phái sinh (`derived.pl`) | 18 | 18 |
| Kiểm thử của nhóm (`tests.pl`) | 11 | 11 |
| **Tổng cộng** | **49** | **49** |

Trong tập hạt giống, mỗi câu có thể mang đồng thời nhiều mã hiện tượng nên một câu được đếm vào mọi hiện tượng ghi trong `seed/4` của câu đó (tổng số lượt đếm là 40 lượt trên 20 câu):

| Hiện tượng (tập hạt giống) | Số câu | Số câu đạt |
| :--- | :---: | :---: |
| H1 (`s01`, `s11`, `s16`) | 3 | 3 |
| H2 (`s02`–`s10`, `s12`–`s15`, `s17`–`s20`) | 17 | 17 |
| H3 (`s02`, `s04`, `s06`–`s08`, `s12`, `s15`, `s17`, `s18`, `s20`) | 10 | 10 |
| H4 (`s09`–`s12`, `s16`, `s19`) | 6 | 6 |
| H5 (`s13`–`s15`, `s20`) | 4 | 4 |

Bảng tổng hợp theo 6 phép biến đổi trên tập phái sinh (`derived.pl`):

| Phép biến đổi (tập phái sinh) | Số câu | Số câu đạt |
| :--- | :---: | :---: |
| `subst` | 3 | 3 |
| `neg` | 3 | 3 |
| `time` | 3 | 3 |
| `loc` | 3 | 3 |
| `dem` | 3 | 3 |
| `adjp` | 3 | 3 |

Ngoài 49 ca trên, nhóm còn kiểm thử bổ sung 10 chuỗi bất hợp lệ khác (thiếu tân ngữ `['lan', 'đang']`, đảo trật tự `['đọc', 'sách', 'lan']`, danh từ đơn vị không nằm trong `unit_for/2` `['lan', 'đang', 'đọc', 'một', 'cái', 'sách']`, thiếu dấu phẩy sau trạng ngữ thời gian `['hôm qua', 'nam', 'học', 'bài']`, cụm giới từ không phải nơi chốn `['lan', 'học', 'ở', 'sách']`, định từ trước tên riêng `['các', 'lan', 'đang', 'nghỉ']`, từ ngoài từ vựng `['lan', 'đang', 'chạy']`, phó từ thời/thể trước tính từ `['sách', 'đang', 'hay']`, kết hợp sai trật tự `neg`–`advp` `['lan', 'chưa', 'đang', 'đọc', 'sách']` và `['nam', 'không', 'rất', 'thích', 'sách']`). Tất cả 10/10 chuỗi đều trả về `[]` và dừng hữu hạn.

---

## 5 Phân tích lỗi

Toàn bộ **20/20 câu hạt giống**, **18/18 câu phái sinh** và **11/11 ca kiểm thử của nhóm** đều đạt (`Thiếu = 0`, `Thừa = 0`) và không có bất kỳ hiện tượng mơ hồ giả (cây lặp lại trong danh sách nghiệm `Ts`) nào phát sinh.

| Mã câu | Thiếu/Thừa | Nguyên nhân | Giải thích |
| :--- | :---: | :--- | :--- |
| *(Không có câu lỗi)* | 0 / 0 | Không phát sinh lỗi | Toàn bộ 49/49 câu đạt `Thiếu = 0`, `Thừa = 0` và không có mơ hồ giả. |

Trong quá trình thiết kế văn phạm, bốn điểm dễ gây lỗi đã được phát hiện và xử lý triệt để trước khi nghiệm thu:
1. **Đệ quy trái trên `NP`:** Nếu giữ nguyên `NP -> NP ADJP | NP DEM | NP ADJP DEM` khi chuyển sang DCG sẽ gây lặp vô hạn; đã xử lý bằng tầng cơ sở `np_un/2`.
2. **Động từ đa lớp (`'học'`, `'thích'`):** `'học'` thuộc cả `intransitive` và `transitive`, `'thích'` thuộc cả `transitive` và `vp_complement_verb`; nhờ tách riêng các nhánh `vp/3` theo `Subcat` và ràng buộc danh từ/tân ngữ, văn phạm không sinh nghiệm trùng.
3. **Bổ ngữ cụm động từ của `'thích'`:** Nếu không gắn `VPForm = bare` và `HasPP = no_pp` lên cụm động từ con, câu như `tc01` (*Anh sinh viên này rất thích đọc báo ở thư viện*) sẽ sinh thêm cây thứ 3 sai quy ước (gắn `PP` vào `vp` con `đọc báo`).
4. **Danh từ xưng hô `'anh'`:** Nếu dùng `NP -> N NP` không phân biệt `n_title` và `n_common`, các câu có 2 danh từ kề nhau hoặc thiếu tân ngữ sẽ tạo ra phân tích sai; việc tách `n_title` kết hợp `np(NP, common, person_noun)` đã chặn hoàn toàn lỗi này.

---

## 6 Kết luận

**Tóm tắt kết quả:** Đồ án đã xây dựng hoàn chỉnh văn phạm CFG (44 luật cụm từ + 12 nhóm luật từ vựng) và văn phạm DCG tương ứng (`grammar.pl`) bao phủ đầy đủ 5 hiện tượng H1–H5 trên kho từ vựng `lexicon.pl`. Cùng với bộ dữ liệu kiểm thử gồm 20 câu hạt giống, 18 câu phái sinh và 11 ca kiểm thử tự thiết kế, hệ thống đạt tỷ lệ chính xác **49/49 câu (100%)** với `Thiếu = 0` và `Thừa = 0` trên mọi tập, không xuất hiện mơ hồ giả và dừng hữu hạn trên mọi chuỗi bị bác bỏ.

**Hạn chế của văn phạm và dữ liệu:**
- *Về văn phạm:* Chưa xử lý câu ghép/phức, mệnh đề quan hệ, câu hỏi/câu bị động, nhiều cụm giới từ nối tiếp, hoặc một số tổ hợp phó từ – phủ định ít gặp nếu chưa có quy ước cây chuẩn riêng. Việc mở rộng các hiện tượng mới đòi hỏi bổ sung luật ở `s` và `vp` mà không phá vỡ tính phẳng của `vp(...)`.
- *Về dữ liệu:* Bộ từ vựng cố định 60 mục từ và chỉ 4 cặp `unit_for/2` nên nhiều từ vựng đã khai báo (`'cái'`, `'con'`, `'máy tính'`) chưa có cặp `unit_for/2` đi kèm; các chuỗi dùng từ ngoài `lexicon.pl` đều bị bác bỏ theo đúng đặc tả của đồ án.

---

## Đóng góp của thành viên

| Thành viên | Phần việc đã thực hiện | Minh chứng (tệp, luật, mã câu, mục báo cáo) |
| :--- | :--- | :--- |
| [Họ và tên, MSSV] | Thiết kế CFG/DCG, viết `derived.pl` và `tests.pl`, chạy đối chiếu và biên soạn báo cáo | `grammar.pl` (44 luật cấu trúc + luật từ vựng), `derived.pl` (18 câu `subst`–`adjp`), `tests.pl` (`tc01`–`tc11`), Mục 1–6 & Phụ lục A–C |
| [Họ và tên, MSSV] *(nếu làm cặp)* | *(Ghi rõ phần việc thực hiện và minh chứng nếu làm nhóm 2 người)* | *(Mã câu / luật / mục phụ trách)* |

---

## Tài liệu tham khảo

1. Tài liệu học phần *Ngôn ngữ học máy tính*: *Bộ phân tích cú pháp DCG cho tiếng Việt — Yêu cầu đồ án* (`4pdf.net_requirements_thap.pdf`), HK1 / 2026–2027.
2. Tài liệu học phần *Ngôn ngữ học máy tính*: *Bộ phân tích cú pháp DCG cho tiếng Việt — Quy ước token, dữ liệu và cây cú pháp* (`4pdf.net_conventions_thap.pdf`).
3. Kho dữ liệu được cung cấp của đồ án: `corpus_seed.pl` (20 câu hạt giống) và `lexicon.pl` (60 mục từ vựng, 4 cặp `unit_for/2`).
4. SWI-Prolog Documentation — Definite Clause Grammars (`phrase/2`, `phrase/3`): https://www.swi-prolog.org/pldoc/man?section=DCG.

---

## A Bảng đối chiếu từng câu

Mỗi câu một dòng cho cả ba tập (`Hạt giống`: 20 câu, `Phái sinh`: 18 câu, `Kiểm thử`: 11 câu — tổng 49 dòng).

| Tập | Mã câu | Câu | Kỳ vọng | Trả về | Khớp | Đạt? |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| Hạt giống | `s01` | Lan đang mỉm cười. | 1 | 1 | 1 | có |
| Hạt giống | `s02` | Các sinh viên đang làm bài. | 1 | 1 | 1 | có |
| Hạt giống | `s03` | Lan đang đọc sách. | 1 | 1 | 1 | có |
| Hạt giống | `s04` | Minh mượn hai cuốn sách mới. | 1 | 1 | 1 | có |
| Hạt giống | `s05` | Hoa đã trả sách. | 1 | 1 | 1 | có |
| Hạt giống | `s06` | Anh sinh viên đó rất thích đọc sách. | 1 | 1 | 1 | có |
| Hạt giống | `s07` | Nam đang đọc một cuốn sách rất hay. | 1 | 1 | 1 | có |
| Hạt giống | `s08` | Anh ấy đang tìm một cuốn tạp chí cũ. | 1 | 1 | 1 | có |
| Hạt giống | `s09` | Sáng nay, Nam học bài ở thư viện. | 2 | 2 | 2 | có |
| Hạt giống | `s10` | Hôm qua, Minh mượn sách ở thư viện. | 2 | 2 | 2 | có |
| Hạt giống | `s11` | Hoa đang học ở nhà. | 2 | 2 | 2 | có |
| Hạt giống | `s12` | Các sinh viên đang đọc sách trong thư viện. | 2 | 2 | 2 | có |
| Hạt giống | `s13` | Lan không đọc sách. | 1 | 1 | 1 | có |
| Hạt giống | `s14` | Minh chưa trả sách. | 1 | 1 | 1 | có |
| Hạt giống | `s15` | Sinh viên này không nộp bài. | 1 | 1 | 1 | có |
| Hạt giống | `s16` | Hôm nay, Nam nghỉ. | 1 | 1 | 1 | có |
| Hạt giống | `s17` | Sinh viên này mượn một cuốn sách. | 1 | 1 | 1 | có |
| Hạt giống | `s18` | An tìm ba quyển sách cũ. | 1 | 1 | 1 | có |
| Hạt giống | `s19` | Tuần trước, Minh trả tạp chí. | 1 | 1 | 1 | có |
| Hạt giống | `s20` | Nam không mượn tờ báo. | 1 | 1 | 1 | có |
| Phái sinh | `s01_subst` | Lan đang làm việc. | 1 | 1 | 1 | có |
| Phái sinh | `s11_subst` | Hoa đang học ở thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s17_subst` | Sinh viên này mượn một quyển sách. | 1 | 1 | 1 | có |
| Phái sinh | `s04_neg` | Minh không mượn hai cuốn sách mới. | 1 | 1 | 1 | có |
| Phái sinh | `s09_neg` | Sáng nay, Nam không học bài ở thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s19_neg` | Tuần trước, Minh chưa trả tạp chí. | 1 | 1 | 1 | có |
| Phái sinh | `s02_time` | Sáng nay, các sinh viên đang làm bài. | 1 | 1 | 1 | có |
| Phái sinh | `s05_time` | Hôm qua, Hoa đã trả sách. | 1 | 1 | 1 | có |
| Phái sinh | `s12_time` | Hôm nay, các sinh viên đang đọc sách trong thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s01_loc` | Lan đang mỉm cười ở lớp. | 2 | 2 | 2 | có |
| Phái sinh | `s13_loc` | Lan không đọc sách ở nhà. | 2 | 2 | 2 | có |
| Phái sinh | `s17_loc` | Sinh viên này mượn một cuốn sách tại thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s05_dem` | Hoa đã trả sách đó. | 1 | 1 | 1 | có |
| Phái sinh | `s14_dem` | Minh chưa trả sách này. | 1 | 1 | 1 | có |
| Phái sinh | `s20_dem` | Nam không mượn tờ báo đó. | 1 | 1 | 1 | có |
| Phái sinh | `s10_adjp` | Hôm qua, Minh mượn sách hay ở thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s15_adjp` | Sinh viên này không nộp bài khó. | 1 | 1 | 1 | có |
| Phái sinh | `s20_adjp` | Nam không mượn tờ báo cũ. | 1 | 1 | 1 | có |
| Kiểm thử | `tc01` | Anh sinh viên này rất thích đọc báo ở thư viện. | 2 | 2 | 2 | có |
| Kiểm thử | `tc02` | Tối qua, giảng viên không đọc một cuốn tạp chí mới này tại nhà. | 2 | 2 | 2 | có |
| Kiểm thử | `tc03` | Các giảng viên đã học tại lớp. | 2 | 2 | 2 | có |
| Kiểm thử | `tc04` | `['nam', 'làm việc', 'bài']` *(phải bác bỏ)* | 0 | 0 | 0 | có |
| Kiểm thử | `tc05` | Nam làm bài. | 1 | 1 | 1 | có |
| Kiểm thử | `tc06` | `['an', 'tìm', 'một', 'quyển', 'báo']` *(phải bác bỏ)* | 0 | 0 | 0 | có |
| Kiểm thử | `tc07` | An tìm một tờ báo. | 1 | 1 | 1 | có |
| Kiểm thử | `tc08` | `['anh ấy', 'rất', 'đọc', 'sách']` *(phải bác bỏ)* | 0 | 0 | 0 | có |
| Kiểm thử | `tc09` | Anh ấy rất thích sách. | 1 | 1 | 1 | có |
| Kiểm thử | `tc10` | `['anh', 'thư viện', 'đó', 'đang', 'nghỉ']` *(phải bác bỏ)* | 0 | 0 | 0 | có |
| Kiểm thử | `tc11` | Anh thủ thư đó đang nghỉ. | 1 | 1 | 1 | có |

---

## B Cách chạy

Mở SWI-Prolog trong thư mục chứa `grammar.pl`, `lexicon.pl`, `corpus_seed.pl`, `derived.pl` và `tests.pl`:

```prolog
% Nạp văn phạm (tự động nạp lexicon.pl qua ensure_loaded(lexicon))
?- [grammar].

% Liệt kê mọi cây cú pháp của một câu và đếm số cây N
?- findall(T, phrase(s(T), ['lan', 'đang', 'mỉm cười']), Ts), length(Ts, N).

% Kiểm tra văn phạm có tạo ra đúng một cây chuẩn cụ thể hay không
?- phrase(s(s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')))),
          ['lan', 'đang', 'mỉm cười']).

% Nạp và kiểm tra một câu phái sinh hoặc ca kiểm thử từ derived.pl / tests.pl
?- [corpus_seed, derived, tests].
?- derived('s13_loc', _, _, Tokens, GoldTrees),
   findall(T, phrase(s(T), Tokens), Ts), length(Ts, N).
?- test_case(tc01, Tokens, ExpectedTrees),
   findall(T, phrase(s(T), Tokens), Ts), length(Ts, N).
```

---

## C Danh mục sản phẩm nộp

| Tệp | Nội dung | Đã có |
| :--- | :--- | :---: |
| `report.pdf` | Báo cáo này (xuất từ `report.md`) | ☐ |
| `grammar.pl` | Văn phạm DCG, ký hiệu khởi đầu `s//1`; nạp không lỗi, không cảnh báo | ☑ |
| `lexicon.pl` | Bản sao chính xác tệp được cung cấp | ☑ |
| `corpus_seed.pl` | Bản sao chính xác tệp được cung cấp | ☑ |
| `derived.pl` | 18 bản ghi `derived/5` (3 cho mỗi phép biến đổi) | ☑ |
| `tests.pl` | 11 ca `test_case/3` (3 câu mơ hồ và 4 cặp chuỗi bị bác bỏ – câu đối chứng) | ☑ |
