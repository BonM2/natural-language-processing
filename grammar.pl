:- encoding(utf8).
:- ensure_loaded(lexicon).

% --- Câu (S) ---
s(s(NP, VP))                 --> np(NP, _, _), vp(VP, _, _).
s(s(NP, VP, PP))             --> np(NP, _, _), vp(VP, _, no_pp), pp(PP).
s(s(AT, ',', NP, VP))        --> advp_time(AT), [','], np(NP, _, _), vp(VP, _, _).
s(s(AT, ',', NP, VP, PP))    --> advp_time(AT), [','], np(NP, _, _), vp(VP, _, no_pp), pp(PP).

% --- Cụm danh từ (NP) ---
np(np(PN), pn, person_noun)             --> pn(PN).
np(np(N), common, C)                    --> n_common(N, _, C).
np(np(N, ADJP), common, C)              --> n_common(N, _, C), adjp(ADJP).
np(np(N, DEM), common, C)               --> n_common(N, _, C), dem(DEM).
np(np(N, ADJP, DEM), common, C)         --> n_common(N, _, C), adjp(ADJP), dem(DEM).
np(Tree, un_bare, C)                    --> np_un(Tree, C).
np(np(NP_UN, ADJP), un_mod, C)          --> np_un(NP_UN, C), adjp(ADJP).
np(np(NP_UN, DEM), un_mod, C)           --> np_un(NP_UN, C), dem(DEM).
np(np(NP_UN, ADJP, DEM), un_mod, C)     --> np_un(NP_UN, C), adjp(ADJP), dem(DEM).
np(np(DET, NP), det, C)                 --> det(DET), np(NP, Kind, C), { countable_np(Kind) }.
np(np(NT, NP), titled, person_noun)     --> n_title(NT), np(NP, common, person_noun).

np_un(np(UN, N), Class) --> un(UN, U), n_common(N, Word, Class), { unit_for(U, Word) }.

% --- Định từ, Cụm tính từ, Cụm giới từ, Cụm phó từ ---
det(det(CD)) --> cd(CD).
det(det(W))  --> [W], { entry(W, determiner) }.

adjp(adjp(ADJ))      --> adj(ADJ).
adjp(adjp(ADV, ADJ)) --> adv(ADV, degree_adverb), adj(ADJ).

pp(pp(P, NP)) --> p(P), np(NP, _, place_noun).

advp(advp(ADV), AdvClass) --> adv(ADV, AdvClass).

% --- Cụm động từ (VP) ---
% Nhánh nội động từ (intransitive)
vp(vp(V), bare, no_pp)               --> v(V, intransitive).
vp(vp(V, PP), full, has_pp)          --> v(V, intransitive), pp(PP).
vp(vp(ADVP, V), full, no_pp)         --> advp(ADVP, AC), v(V, intransitive), { advp_for_verb(AC, V) }.
vp(vp(ADVP, V, PP), full, has_pp)    --> advp(ADVP, AC), v(V, intransitive), { advp_for_verb(AC, V) }, pp(PP).
vp(vp(NEG, V), full, no_pp)          --> neg(NEG), v(V, intransitive).
vp(vp(NEG, V, PP), full, has_pp)     --> neg(NEG), v(V, intransitive), pp(PP).
vp(vp(ADVP, NEG, V), full, no_pp)    --> advp(ADVP, aspect_adverb), neg(NEG), v(V, intransitive).
vp(vp(ADVP, NEG, V, PP), full, has_pp) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, intransitive), pp(PP).

% Nhánh ngoại động từ (transitive)
vp(vp(V, NP), bare, no_pp)                  --> v(V, transitive), np(NP, _, _).
vp(vp(V, NP, PP), full, has_pp)             --> v(V, transitive), np(NP, _, _), pp(PP).
vp(vp(ADVP, V, NP), full, no_pp)            --> advp(ADVP, AC), v(V, transitive), { advp_for_verb(AC, V) }, np(NP, _, _).
vp(vp(ADVP, V, NP, PP), full, has_pp)       --> advp(ADVP, AC), v(V, transitive), { advp_for_verb(AC, V) }, np(NP, _, _), pp(PP).
vp(vp(NEG, V, NP), full, no_pp)             --> neg(NEG), v(V, transitive), np(NP, _, _).
vp(vp(NEG, V, NP, PP), full, has_pp)        --> neg(NEG), v(V, transitive), np(NP, _, _), pp(PP).
vp(vp(ADVP, NEG, V, NP), full, no_pp)       --> advp(ADVP, aspect_adverb), neg(NEG), v(V, transitive), np(NP, _, _).
vp(vp(ADVP, NEG, V, NP, PP), full, has_pp)  --> advp(ADVP, aspect_adverb), neg(NEG), v(V, transitive), np(NP, _, _), pp(PP).

% Nhánh động từ nhận bổ ngữ cụm động từ (vp_complement_verb)
vp(vp(V, VP2), full, no_pp)                 --> v(V, vp_complement_verb), vp(VP2, bare, no_pp).
vp(vp(V, VP2, PP), full, has_pp)            --> v(V, vp_complement_verb), vp(VP2, bare, no_pp), pp(PP).
vp(vp(ADVP, V, VP2), full, no_pp)           --> advp(ADVP, AC), v(V, vp_complement_verb), { advp_for_verb(AC, V) }, vp(VP2, bare, no_pp).
vp(vp(ADVP, V, VP2, PP), full, has_pp)      --> advp(ADVP, AC), v(V, vp_complement_verb), { advp_for_verb(AC, V) }, vp(VP2, bare, no_pp), pp(PP).
vp(vp(NEG, V, VP2), full, no_pp)            --> neg(NEG), v(V, vp_complement_verb), vp(VP2, bare, no_pp).
vp(vp(NEG, V, VP2, PP), full, has_pp)       --> neg(NEG), v(V, vp_complement_verb), vp(VP2, bare, no_pp), pp(PP).
vp(vp(ADVP, NEG, V, VP2), full, no_pp)      --> advp(ADVP, aspect_adverb), neg(NEG), v(V, vp_complement_verb), vp(VP2, bare, no_pp).
vp(vp(ADVP, NEG, V, VP2, PP), full, has_pp) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, vp_complement_verb), vp(VP2, bare, no_pp), pp(PP).

% --- Vị từ phụ trợ ---
countable_np(common).
countable_np(un_bare).
countable_np(un_mod).
countable_np(titled).

advp_for_verb(aspect_adverb, _).
advp_for_verb(degree_adverb, v('thích')).

% --- Luật tiền kết thúc (tra lexicon.pl) ---
pn(pn(W))              --> [W], { entry(W, proper_name) ; entry(W, pronoun) }.
n_common(n(W), W, C)   --> [W], { (C = person_noun ; C = object_noun ; C = place_noun), entry(W, C) }.
n_title(n(W))          --> [W], { entry(W, title_noun) }.
un(un(W), W)           --> [W], { entry(W, unit_noun) }.
v(v(W), Subcat)        --> [W], { (Subcat = intransitive ; Subcat = transitive ; Subcat = vp_complement_verb), entry(W, Subcat) }.
adv(adv(W), AC)        --> [W], { (AC = aspect_adverb ; AC = degree_adverb), entry(W, AC) }.
neg(neg(W))            --> [W], { entry(W, negation) }.
adj(adj(W))            --> [W], { entry(W, adjective) }.
cd(cd(W))              --> [W], { entry(W, cardinal) }.
dem(dem(W))            --> [W], { entry(W, demonstrative) }.
p(p(W))                --> [W], { entry(W, preposition) }.
advp_time(advp_time(W)) --> [W], { entry(W, time_adverb) }.
