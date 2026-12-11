:- encoding(utf8).

% 18 bản ghi phái sinh: derived(Id, ParentId, Transform, Tokens, GoldTrees).
% Mỗi phép biến đổi (subst, neg, time, loc, dem, adjp) có 3 câu từ 3 câu gốc khác nhau.

% --- 1. subst ---
derived('s01_subst', 's01', subst, ['lan', 'đang', 'làm việc'],
  [s(np(pn('lan')), vp(advp(adv('đang')), v('làm việc')))]).

derived('s11_subst', 's11', subst, ['hoa', 'đang', 'học', 'ở', 'thư viện'],
  [s(np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('thư viện'))))),
   s(np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('thư viện'))))]).

derived('s17_subst', 's17', subst, ['sinh viên', 'này', 'mượn', 'một', 'quyển', 'sách'],
  [s(np(n('sinh viên'), dem('này')), vp(v('mượn'), np(det(cd('một')), np(un('quyển'), n('sách')))))]).

% --- 2. neg ---
derived('s04_neg', 's04', neg, ['minh', 'không', 'mượn', 'hai', 'cuốn', 'sách', 'mới'],
  [s(np(pn('minh')), vp(neg('không'), v('mượn'), np(det(cd('hai')), np(np(un('cuốn'), n('sách')), adjp(adj('mới'))))))]).

derived('s09_neg', 's09', neg, ['sáng nay', ',', 'nam', 'không', 'học', 'bài', 'ở', 'thư viện'],
  [s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài')), pp(p('ở'), np(n('thư viện'))))),
   s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài'))), pp(p('ở'), np(n('thư viện'))))]).

derived('s19_neg', 's19', neg, ['tuần trước', ',', 'minh', 'chưa', 'trả', 'tạp chí'],
  [s(advp_time('tuần trước'), ',', np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('tạp chí'))))]).

% --- 3. time ---
derived('s02_time', 's02', time, ['sáng nay', ',', 'các', 'sinh viên', 'đang', 'làm', 'bài'],
  [s(advp_time('sáng nay'), ',', np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('làm'), np(n('bài'))))]).

derived('s05_time', 's05', time, ['hôm qua', ',', 'hoa', 'đã', 'trả', 'sách'],
  [s(advp_time('hôm qua'), ',', np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('sách'))))]).

derived('s12_time', 's12', time, ['hôm nay', ',', 'các', 'sinh viên', 'đang', 'đọc', 'sách', 'trong', 'thư viện'],
  [s(advp_time('hôm nay'), ',', np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('đọc'), np(n('sách')), pp(p('trong'), np(n('thư viện'))))),
   s(advp_time('hôm nay'), ',', np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('đọc'), np(n('sách'))), pp(p('trong'), np(n('thư viện'))))]).

% --- 4. loc ---
derived('s01_loc', 's01', loc, ['lan', 'đang', 'mỉm cười', 'ở', 'lớp'],
  [s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười'), pp(p('ở'), np(n('lớp'))))),
   s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')), pp(p('ở'), np(n('lớp'))))]).

derived('s13_loc', 's13', loc, ['lan', 'không', 'đọc', 'sách', 'ở', 'nhà'],
  [s(np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách')), pp(p('ở'), np(n('nhà'))))),
   s(np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách'))), pp(p('ở'), np(n('nhà'))))]).

derived('s17_loc', 's17', loc, ['sinh viên', 'này', 'mượn', 'một', 'cuốn', 'sách', 'tại', 'thư viện'],
  [s(np(n('sinh viên'), dem('này')), vp(v('mượn'), np(det(cd('một')), np(un('cuốn'), n('sách'))), pp(p('tại'), np(n('thư viện'))))),
   s(np(n('sinh viên'), dem('này')), vp(v('mượn'), np(det(cd('một')), np(un('cuốn'), n('sách')))), pp(p('tại'), np(n('thư viện'))))]).

% --- 5. dem ---
derived('s05_dem', 's05', dem, ['hoa', 'đã', 'trả', 'sách', 'đó'],
  [s(np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('sách'), dem('đó'))))]).

derived('s14_dem', 's14', dem, ['minh', 'chưa', 'trả', 'sách', 'này'],
  [s(np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('sách'), dem('này'))))]).

derived('s20_dem', 's20', dem, ['nam', 'không', 'mượn', 'tờ', 'báo', 'đó'],
  [s(np(pn('nam')), vp(neg('không'), v('mượn'), np(np(un('tờ'), n('báo')), dem('đó'))))]).

% --- 6. adjp ---
derived('s10_adjp', 's10', adjp, ['hôm qua', ',', 'minh', 'mượn', 'sách', 'hay', 'ở', 'thư viện'],
  [s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách'), adjp(adj('hay'))), pp(p('ở'), np(n('thư viện'))))),
   s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách'), adjp(adj('hay')))), pp(p('ở'), np(n('thư viện'))))]).

derived('s15_adjp', 's15', adjp, ['sinh viên', 'này', 'không', 'nộp', 'bài', 'khó'],
  [s(np(n('sinh viên'), dem('này')), vp(neg('không'), v('nộp'), np(n('bài'), adjp(adj('khó')))))]).

derived('s20_adjp', 's20', adjp, ['nam', 'không', 'mượn', 'tờ', 'báo', 'cũ'],
  [s(np(pn('nam')), vp(neg('không'), v('mượn'), np(np(un('tờ'), n('báo')), adjp(adj('cũ')))))]).
