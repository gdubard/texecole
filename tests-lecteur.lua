package.path = "./?.lua;" .. package.path

local V = require("texecole-vocab")
local P = require("texecole-prose")
local L = require("texecole-lecteur")

local n_ok, n_ko = 0, 0
local function check(label, got, want)
  if got == want then
    n_ok = n_ok + 1
  else
    n_ko = n_ko + 1
    print("ÉCHEC : " .. label)
    print("  obtenu : " .. tostring(got))
    print("  attendu: " .. tostring(want))
  end
end
local function contains(label, got, needle)
  if got == nil then
    print("GOT NIL pour : " .. label); os.exit(1)
  end
  if got:find(needle, 1, true) then
    n_ok = n_ok + 1
  else
    n_ko = n_ko + 1
    print("ÉCHEC : " .. label)
    print("  obtenu : " .. tostring(got))
    print("  devait contenir : " .. tostring(needle))
  end
end

check("couleur simple", V.color("rouge"), "Red")
check("couleur composée", V.color("bleu marine"), "Navy")
check("couleur CamelCase filet de sécurité", V.color("Salmon"), "Salmon")
check("couleur inconnue", V.color("zinzolin"), nil)

local k, v = V.longest_match(V.TAGS, "table des matières>")
check("plus long préfixe : table des matières", k, "table des matières")
local k2 = V.longest_match(V.TAGS, "tableau [mc]>")
check("plus long préfixe : tableau ne matche pas table des matières", k2, "tableau")

local t = P.translate_trace_phrase(
  "le triangle ABC équilatéral, de côté 5 cm, avec les marques")
check("triangle équilatéral kind", t.kind, "draw")
contains("triangle équilatéral", t.line, "triangle ABC")
contains("triangle équilatéral (equilateral)", t.line, "equilateral")
contains("triangle équilatéral (side:5)", t.line, "side:5")
contains("triangle équilatéral (marks)", t.line, "marks:on")
contains("triangle équilatéral (measures)", t.line, "measures:cm")

local t2 = P.translate_trace_phrase(
  "le triangle ABC rectangle en A, de côté AB 3 cm et de côté AC 4 cm, avec les marques")
contains("triangle rectangle (right:A)", t2.line, "right:A")
contains("triangle rectangle (AB:3)", t2.line, "AB:3")
contains("triangle rectangle (AC:4)", t2.line, "AC:4")

local t3 = P.translate_trace_phrase("le cercle O, de rayon 3 cm, en rouge")
contains("cercle (circle O)", t3.line, "circle O")
contains("cercle (radius:3)", t3.line, "radius:3")
contains("cercle (color:Red)", t3.line, "color:Red")

local t4 = P.translate_trace_phrase(
  "le cercle, de centre (2;3) et de rayon 4 cm")
contains("cercle centre coordonnées", t4.line, "center:(2,3)")

local t5 = P.translate_trace_phrase(
  "la fonction f pour x appartient à [-2 ; 2] et y à [-3 ; 3], en bleu, avec 200 échantillons")
check("fonction -> plot", t5.kind, "plot")
contains("plot bornes x", t5.line, "x:{-2, 2}")
contains("plot bornes y", t5.line, "y:{-3, 3}")
contains("plot couleur", t5.line, "color:Blue")
contains("plot échantillons", t5.line, "samples:200")

local t6 = P.translate_trace_phrase(
  "le cercle trigonométrique, de rayon 3,2 cm, avec les valeurs pas:$pi/6$")
contains("trigcircle", t6.line, "trigcircle")
contains("trigcircle rayon décimal", t6.line, "radius:3.2")
contains("trigcircle valeurs", t6.line, "values:on")

local t7 = P.translate_trace_phrase("le point A(2;-1,5)")
contains("point coordonnées", t7.line, "point A (2,-1.5)")

local t8 = P.translate_trace_phrase(
  "le solide cube ABCDEFGH, d'arête 3 cm")
contains("solide cube", t8.line, "solid cube")
contains("solide arête", t8.line, "edge:3")

local ok, msg = pcall(P.translate_trace_phrase, "le zigouigoui, de rayon 3 cm")
check("figure inconnue -> erreur française", ok, false)
contains("message d'erreur en français", tostring(msg), "figure non reconnue")

local s1 = P.translate_soit_decl("un point A(2;-1,5)")
contains("Soit point (affichage)", s1.display, "un point A")
check("Soit point (stocké)", s1.points[1].nom, "A")
contains("Soit point (coordonnées)", s1.points[1].co, "(2,-1.5)")

local sp = P.translate_soit_decl("les points A(-1,5;3), B(2;5) et C(0;-4,3)")
check("Soit pluriel : trois points", #sp.points, 3)
check("Soit pluriel : noms", sp.points[1].nom .. sp.points[2].nom .. sp.points[3].nom, "ABC")
contains("Soit pluriel : décimales", sp.points[1].co, "(-1.5,3)")

local s2 = P.translate_soit_decl("une fonction f(x) = x^2 - 2")
check("Soit fonction -> fn", s2.fn ~= nil, true)
contains("Soit fonction (déf)", s2.fn, "f(x) = x^2 - 2")

check("soit -> let",
  L.traduire("soit titre = <gras 18pt centre>"),
  "let titre = <b 18pt c>")

check("pour de à -> for in ..",
  L.traduire("pour n de 1 à 5 {"),
  "for n in 1..5 {")

check("si au moins -> if >=",
  L.traduire("si note au moins 10 {"),
  "if note >= 10 {")

check("} sinon { -> } else {",
  L.traduire("} sinon {"),
  "} else {")

contains("balise cadre en prose",
  L.traduire("<Affiche un cadre avec une bordure bleue, un fond bleu Alice et des coins arrondis de 4 mm>{"),
  "<box")
contains("cadre : line:Blue",
  L.traduire("<Affiche un cadre avec une bordure bleue, un fond bleu Alice et des coins arrondis de 4 mm>{"),
  "line:Blue")
contains("cadre : fill:AliceBlue",
  L.traduire("<Affiche un cadre avec une bordure bleue, un fond bleu Alice et des coins arrondis de 4 mm>{"),
  "fill:AliceBlue")
contains("cadre : radius:4",
  L.traduire("<Affiche un cadre avec une bordure bleue, un fond bleu Alice et des coins arrondis de 4 mm>{"),
  "radius:4")

contains("tableau : placements traduits",
  L.traduire("<Dresse un tableau [mc, mg, mc] avec bordures et entête>{"),
  "[mc, ml, mc]")
contains("tableau : borders",
  L.traduire("<Dresse un tableau [mc, mg, mc] avec bordures et entête>{"),
  "borders")
contains("tableau : header",
  L.traduire("<Dresse un tableau [mc, mg, mc] avec bordures et entête>{"),
  "header")

check("table des matières",
  L.traduire("<table des matières>"),
  "<tableofcontents>")

check("liste numérotée (deux-points moteur)",
  L.traduire("<Dresse une liste numérotée>{"),
  "<list:decimal>{")

contains("statistique barres",
  L.traduire("<Affiche une statistique en barres avec les données {1: 4 | 2: 7}>"),
  "stats kind:bars")
check("statistique : valeur accolée intacte",
  L.traduire("<Affiche une statistique en barres avec les données {1: 4 | 2: 7}>"),
  "<stats kind:bars data:{1: 4 | 2: 7}>")

contains("tableau de variations",
  L.traduire("<Dresse le tableau de variations de f>"),
  "<vartab f>")

contains("Trace en ligne -> draw",
  L.traduire("<Trace>le carré ABCD, de côté 4 cm, avec les marques"),
  "<draw>square ABCD side:4")

contains("Trace fonction -> plot",
  L.traduire("<Trace la fonction f pour x appartient à [-5 ; 5] et y à [-10 ; 10]>"),
  "<plot f x:{-5, 5} y:{-10, 10}>")

local soit_bloc = L.traduire(
  "<Soit>{\n\tun point A(2;-1,5)\n\tun point B(-4,1;3,4)\n}")

local apres = L.traduire(
  "<Trace>{\n"
  .. "\tun repère où l'abscisse appartient à [-5 ; 5] et l'ordonnée à [-5 ; 5]\n"
  .. "\tla droite (AB)\n"
  .. "}")
contains("bloc Soit : A persiste", apres, "point A (2,-1.5)")
contains("bloc Soit : B persiste", apres, "point B (-4.1,3.4)")

local rep = L.traduire(
  "<Trace un repère où l'abscisse appartient à [-5 ; 5] et l'ordonnée à [-5 ; 5]>{\n"
  .. "\tle point A(2;3)\n"
  .. "\tle cercle C, de centre (0;0) et de rayon 3\n"
  .. "}")
contains("repère -> draw axes", rep, "axes:{-5, 5, -5, 5}")
contains("repère : point interne", rep, "point A (2,3)")
contains("repère : cercle interne", rep, "circle C center:(0,0) radius:3")

contains("math : somme -> sum",
  L.traduire("$somme(k=1;n) k^2$"),
  "$sum(k=1, n) k^2$")
contains("math : racine + décimale",
  L.traduire("La racine : #{racine(2,25)}"),
  "#{sqrt(2.25)}")

local oku, msgu = pcall(P.translate_trace_phrase, "le carré ABCD, de côté 5")
check("longueur sans unité -> erreur", oku, false)
contains("message unité obligatoire", tostring(msgu), "unité")

local tfr = P.translate_trace_phrase("le cercle C, de centre (0;0) et de rayon 3",
                                     { frame = true })
contains("repère : rayon en graduations accepté", tfr.line, "radius:3")

local tin = P.translate_trace_phrase(
  "un triangle ABC équilatéral, de côté 5 cm, avec les marques")
contains("Trace + article indéfini", tin.line, "triangle ABC")
contains("Trace + article indéfini (side)", tin.line, "side:5")
local pin = P.translate_trace_phrase("un point B(0;4)")
contains("un point B -> draw", pin.line, "point B (0,4)")

contains("note de bas de page",
  L.traduire("Selon Bourdieu<note>{BOURDIEU Pierre, La distinction, 1979}, les habitus..."),
  "<footnote>{BOURDIEU Pierre, La distinction, 1979}")

contains("barré -> st", L.traduire("<barré>{faux}"), "<st>{faux}")

local rep2 = L.traduire(
  "<Trace un repère où l'abscisse appartient à [-5 ; 5] et l'ordonnée à [-5 ; 5]>{\n"
  .. "\tun point A(-3;1)\n"
  .. "\tun point B(3;-1)\n"
  .. "\tun point C(2;4)\n"
  .. "\tla médiatrice de [AB], en bleu\n"
  .. "\tla bissectrice de l'angle ABC, avec les marques\n"
  .. "\tl'angle BAC, en vert\n"
  .. "}")
contains("médiatrice -> perpbisector", rep2, "perpbisector A B")
contains("médiatrice couleur", rep2, "perpbisector A B color:Blue")
contains("bissectrice -> anglebisector", rep2, "anglebisector A B C")
contains("bissectrice marques", rep2, "anglebisector A B C marks:on")
contains("angle -> anglemark", rep2, "anglemark B A C")
contains("angle couleur", rep2, "anglemark B A C color:Green")

local okp, msgp = pcall(P.translate_trace_phrase, "la médiatrice de [AB]")
check("médiatrice hors repère -> erreur", okp, false)
contains("message repère requis", tostring(msgp), "repère")

local tab = L.traduire(
  "<Dresse un tableau [mc, mg, md, md] avec bordures et entête>{\n"
  .. "\t<4colonnes mc entête>{Relevé de notes}\n"
  .. "\tJours\tMatières\tNotes\tCoefficients\n"
  .. "\t<2lignes mc entête>{lundi}\tMaths\t15\t4\n"
  .. "\t\tFrançais\t12\t3\n"
  .. "}")
contains("fusion horizontale", tab, "<colspan:4 mc>{<b>{Relevé de notes}}")
contains("rangée simple", tab, "Jours | Matières | Notes | Coefficients")
contains("fusion verticale", tab, "<rowspan:2 mc>{<b>{lundi}} | Maths | 15 | 4")
contains("continuation sans marqueur", tab, ". | Français | 12 | 3")

contains("gradient", L.traduire("$gradient(f)$"), "grad(f)")
contains("divergence", L.traduire("$divergence(F)$"), "div(F)")
contains("rotationnel", L.traduire("$rotationnel(F)$"), "curl(F)")
contains("laplacien", L.traduire("$laplacien f$"), "lap f")
contains("dérivée partielle", L.traduire("$partielle f / partielle x$"),
  "partial f / partial x")

local champ = L.traduire(
  "<Soit>un champ de vecteurs F de RR^3 dans RR^3 défini par F(x, y, z) = (x^2, yz, sin(z))")
contains("champ : affichage", champ,
  "un champ de vecteurs $F : RR^3 -> RR^3$ défini par $F(x, y, z) = (x^2, yz, sin(z))$")

local ang = L.traduire(
  "<Trace un repère où l'abscisse appartient à [-2 ; 2] et l'ordonnée à [-2 ; 2]>{\n"
  .. "\tun point O(0;0)\n"
  .. "\tun point A(1;0)\n"
  .. "\tun point B(0;1)\n"
  .. "\tun point C(1;1)\n"
  .. "\tl'angle AOB, en bleu et de mesure 90°\n"
  .. "\tl'angle orienté (OA;OB), en vert\n"
  .. "\tl'angle entre OA et OC, en rouge\n"
  .. "\tle vecteur u(1;0)\n"
  .. "\tle vecteur v(0;1)\n"
  .. "\tl'angle entre le vecteur u et le vecteur v, en orange et de mesure 90°\n"
  .. "}")
contains("angle mesuré", ang, "anglemark A O B color:Blue label:{90°}")
contains("angle orienté", ang, "anglemark A O B oriented:on color:Green")
contains("angle entre demi-droites", ang, "anglemark A O C color:Red")
contains("angle entre vecteurs", ang, "vecangle u v color:Orange label:{90°}")

local oka, msga = pcall(P.translate_trace_phrase,
  "l'angle entre OA et BC", { frame = true })
check("origines discordantes -> erreur", oka, false)
contains("message origine", tostring(msga), "même origine")

local C = require("texecole-calc")()
local rows, vars = C.parse_system("a + b + c = 2\n4a + 2b + c = 3\n9a + 3b + c = 6")
local res = C.solve_linear(rows, vars)
check("système 3x3 : nature", res.kind, "one")
check("système : a", C.fshow(res.sol.a), "1")
check("système : b", C.fshow(res.sol.b), "-2")
check("système : c", C.fshow(res.sol.c), "3")

local r2, v2 = C.parse_system("x + y = 1\n2x + 2y = 3")
check("système incompatible", C.solve_linear(r2, v2).kind, "none")
local r3, v3 = C.parse_system("x + y = 1")
check("système sous-déterminé", C.solve_linear(r3, v3).kind, "many")
local r4, v4 = C.parse_system("x + 0.5y = 1\nx - 1/2 y = 0")
local s4 = C.solve_linear(r4, v4)
check("fractions et décimaux", C.fshow(s4.sol.x), "\\tfrac{1}{2}")

local sys = L.traduire(
  "<Soit le système s>{\n"
  .. "\ta + b + c = 2\n"
  .. "\t4a + 2b + c = 3\n"
  .. "\t9a + 3b + c = 6\n"
  .. "}\n\n<Résous s>")
contains("système : affichage", sys, "<system>{")
contains("système : résolution", sys, "<solve>{")
contains("système : équations transmises", sys, "9a + 3b + c = 6")

local arbre = L.traduire(
  "<Construis un arbre avec les produits>{\n\tA 0,3 {\n\t\tB 0,6\n\t}\n}")
contains("arbre : décimales converties", arbre, "A 0.3")
contains("arbre : branches converties", arbre, "B 0.6")

local oke, msge = pcall(L.traduire, "<table [mc, ml]>{")
check("balise anglaise refusée", oke, false)
contains("suggestion française", tostring(msge), "tableau")
contains("table des matières passe",
  L.traduire("<table des matières>"), "<tableofcontents>")

local ana = L.traduire(
  "<Soit>une fonction p(x) = x^2 - 2\n\n"
  .. "<Calcule la dérivée de p>\n\n<Calcule la dérivée seconde de p>\n\n<Détermine les zéros de p>")
contains("Dérivée -> sympyderiv", ana, "<sympyderiv p 1 x>{\nx^2 - 2\n}")
contains("Dérivée seconde", ana, "<sympyderiv p 2 x>{")
contains("Zéros -> sympyzeros", ana, "<sympyzeros p x>{\nx^2 - 2\n}")

local pas = L.traduire(
  "<Soit le système t>{\n\tx + y = 5\n\tx - y = 1\n}\n\n<Résous t, pas à pas>")
contains("Résous pas à pas", pas, "<solve steps:on>{")

local pr = L.traduire(
  "<Soit>une fonction g(x) = 1/(x^2 + 1)\n\n<Calcule la primitive de g>\n\n<Développe (x+y)^4>")
contains("Primitive -> sympyprim", pr, "<sympyprim g x>{\n1/(x^2 + 1)\n}")
contains("Développe -> sympyexpand", pr, "<sympyexpand>{\n(x+y)^4\n}")

local pers = L.traduire(
  "<Soit>les points A(-3;1), B(3;-1) et C(2;4)\n\n"
  .. "<Trace>{\n"
  .. "\tun repère où l'abscisse appartient à [-5 ; 5] et l'ordonnée à [-5 ; 5]\n"
  .. "\tla médiatrice de [AB], en bleu\n"
  .. "\tla bissectrice de l'angle ABC, avec les marques\n"
  .. "}")
contains("repère première phrase", pers, "<draw axes:{-5, 5, -5, 5}>")
contains("point A injecté", pers, "point A (-3,1)")
contains("point B injecté", pers, "point B (3,-1)")
contains("point C injecté", pers, "point C (2,4)")
contains("médiatrice après persistance", pers, "perpbisector A B color:Blue")

contains("pour ... avec un pas de",
  L.traduire("pour i de 0 à 5 avec un pas de 0,25 {"),
  "for i in 0..5 step 0.25 {")
contains("sinon si",
  L.traduire("} sinon si note au moins 10 {"),
  "} elseif note >= 10 {")

local tr = L.traduire("<Trace>le cercle O, de rayon 3 cm, en rouge et de trait 0,5 mm")
contains("trait en millimètres", tr, "thickness:0.5")
local okt, msgt = pcall(L.traduire, "<Trace>le cercle O, de rayon 3 cm, en rouge et de trait 2")
check("trait sans unité refusé", okt, false)
contains("message unité du trait", tostring(msgt), "millimètres")

contains("trapèze", L.traduire("<Trace>un trapèze ABCD, de côté 4 cm"), "trapezoid")
contains("pentagone", L.traduire("<Trace>un pentagone ABCDE, de côté 3 cm"), "pentagon")

check("statistique en barres, données au point-virgule",
  L.traduire("<Affiche une statistique en barres avec les données {a: 12 ; b: 15 ; c: 9}>"),
  "<stats kind:bars data:{a: 12 | b: 15 | c: 9}>")
contains("boîte à moustaches",
  L.traduire("<Affiche une statistique en boîte à moustaches avec les données {12 ; 15 ; 9}>"),
  "kind:boxplot data:{12, 15, 9}")
contains("un pas de pi/6",
  L.traduire("<Trace>le cercle trigonométrique, de rayon 3,2 cm, avec les valeurs et un pas de $pi/6$"),
  "step:{pi/6}")
local tabnat = L.traduire(
  "<Dresse un tableau [mc, mg] avec bordures et entête>{\n"
  .. "\t<dans une cellule qui occupera 2 colonnes, en mc, avec une entête>{Titre}\n"
  .. "\tA\tB\n"
  .. "}")
contains("cellule naturelle", tabnat, "<colspan:2 mc>{<b>{Titre}}")
contains("image naturelle",
  L.traduire("<Insère une image avec 80 mm sur 60 mm et la légende {Figure 1}>{photo.png}"),
  "80x60")

local ni = L.traduire(
  "<Soit>une fonction g(x) = exp(-x^2)\n\n<Calcule l'intégrale numérique de g entre -2 et 2>")
contains("Intégrale numérique -> sympynint", ni, "<sympynint g x -2 2>{")

local sup = L.traduire(
  "<Soit>une fonction f(x) = sin(x)/x\n\n<Calcule la limite de f en 0>\n\n"
  .. "<Calcule la limite de f en 0 à droite>\n\n"
  .. "<Calcule le développement limité de f en 0 à l'ordre 4>\n\n"
  .. "<Factorise x^2 - 5x + 6>\n\n<Résous l'équation x^2 = 2x + 1>")
contains("Limite", sup, "<sympylimit f x 0>{")
contains("Limite dirigée", sup, "<sympylimit f x 0 droite>{")
contains("DL", sup, "<sympydl f x 0 4>{")
contains("Factorise", sup, "<sympyfactor>{")
contains("Résous l'équation", sup, "<sympysolveeq>{")

local mat = L.traduire(
  "<Soit la matrice M>{\n\t2 ; 1\n\t1 ; 1\n}\n\n<Calcule le déterminant de M>\n\n<Calcule l'inverse de M>")
contains("matrice affichée", mat, "<matrix>{")
contains("déterminant", mat, "<sympydet M>{")
contains("inverse", mat, "<sympyinv M>{")

local verbes = L.traduire(
  "<Dresse un tableau avec bordures et entête>{\n\tNom\tÂge\n\tAlice\t18\n}\n"
  .. "<Affiche une liste à puces>{premier}\n"
  .. "<Construis une grille avec les zones [a b]>{x}\n"
  .. "<Insère une image avec une largeur de 30 mm>{photo.png}\n"
  .. "<Dresse le tableau de signes de f>")
contains("Dresse un tableau", verbes, "<table borders header>{")
contains("rangée traduite malgré le verbe", verbes, "Nom | Âge")
contains("Affiche une liste", verbes, "<list:disc>{")
contains("Construis une grille", verbes, "<grid template:[a b]>{")
contains("Insère une image", verbes, "width:30")
contains("Dresse le tableau de signes", verbes, "<signtab f>")

local onpose = L.traduire("<On pose>une fonction f(x) = x^2 - 1")
contains("On pose : affichage", onpose, "On pose une fonction $f(x) = x^2 - 1$")
contains("On pose : fn enregistrée", onpose, "<fn f(x) = x^2 - 1>")
local onnote = L.traduire("<On note>les points A(1;2) et B(3;4)")
contains("On note : points", onnote, "On note les points A(1;2) et B(3;4)")
local okv, errv = pcall(L.traduire, "<On imagine>un point A(1;2)")
check("On + verbe inconnu refusé", okv, false)
contains("On + verbe inconnu : message", tostring(errv), "<On pose>")

local okp, errp = pcall(L.traduire, "<Soit>un point A(2;3) et un point B(-1;4)")
check("points non factorisés refusés", okp, false)
contains("message de factorisation", tostring(errp), "les points A(2;3) et")
local facto = L.traduire("<Soit>les points A(2;3) et B(-1;4)")
contains("points factorisés acceptés", facto, "les points A(2;3) et B(-1;4)")

local surab = L.traduire("<Soit>une fonction f(x) = x^2\n"
  .. "<Trace la fonction f sur [-2 ; 5], en bleu>")
contains("sur [a;b] : bornes x", surab, "<plot f x:{-2, 5} color:Blue>")
local surxy = L.traduire("<Soit>une fonction g(x) = x\n"
  .. "<Trace la fonction g sur [-3 ; 3], en ordonnée [0 ; 1,2], en rouge>")
contains("sur + en ordonnée", surxy, "x:{-3, 3}")
contains("en ordonnée : bornes y", surxy, "y:{0, 1.2}")

local ech = L.traduire("<Soit>une fonction h(x) = x^2\n"
  .. "<Trace la fonction h sur [0 ; 2], avec 300 échantillons>")
contains("échantillons en prose", ech, "samples:300")
local aire = L.traduire("<Soit>une fonction k(x) = x^2\n"
  .. "<Trace la fonction k sur [0 ; 2], avec l'aire entre 0 et 1>")
contains("aire en prose", aire, "area:{0, 1}")
local entre = L.traduire("<Soit>une fonction m(x) = x^2\n"
  .. "<Trace la fonction m sur [0 ; 2], avec l'aire jusqu'à g>")
contains("aire entre courbes en prose", entre, "between:g")
local gr = L.traduire("<Affiche une grille avec 4 colonnes et 2 lignes>{x}")
contains("colonnes en prose", gr, "cols:4")
contains("lignes en prose", gr, "rows:2")
local dg = L.traduire("<Trace la droite graduée, d'intervalle {[-2, 3)} et de points {1}>")
contains("intervalle en prose", dg, "set:{[-2, 3)}")
contains("points isolés en prose", dg, "points:{1}")

local dsq = L.traduire("<Trace>le disque O, de centre (0;0) et de rayon 2 cm")
contains("disque : espèce cercle", dsq, "circle O")
contains("disque : rempli", dsq, "fill:on")

local dom = L.traduire("<Résous dans CC l'équation x^2 + 1 = 0>")
contains("résolution dans CC", dom, "<sympysolveeq Complexes>{")
local dom2 = L.traduire("<Résous dans les entiers l'équation 2x = 4>")
contains("résolution dans les entiers", dom2, "<sympysolveeq Integers>{")
local okd, errd = pcall(L.traduire, "<Résous dans XX l'équation x = 1>")
check("domaine inconnu refusé", okd, false)

local ode = L.traduire("<Résous l'équation différentielle y'' + y = 0>")
contains("EDO : bloc", ode, "<sympyode y x>{")
local odet = L.traduire("<Résous l'équation différentielle N' = -0,12N, d'inconnue N(t)>")
contains("EDO : inconnue déclarée", odet, "<sympyode N t>{")
contains("EDO : variable t", odet, "Derivative(N(t),t)")
contains("EDO : dérivée seconde", ode, "Derivative(y(x),x,2)")
contains("EDO : y nu devenu y(x)", ode, "+ y(x)")
local ode1 = L.traduire("<Résous l'équation différentielle z' = 2z>")
contains("EDO ordre 1 : lettre détectée", ode1, "<sympyode z x>{")
contains("EDO ordre 1 : second membre", ode1, "2z(x)")

local dec = L.traduire("<Décompose en éléments simples (x+1)/(x^2-1)>")
contains("éléments simples", dec, "<sympyapart>{")
contains("éléments simples : expression", dec, "(x+1)/(x^2-1)")

local eig = L.traduire("<Soit la matrice A>{\n\t2 ; 1\n\t1 ; 2\n}\n"
  .. "<Calcule les valeurs propres de A>\n<Diagonalise A>")
contains("valeurs propres", eig, "<sympyeigen A>{")
contains("diagonalisation", eig, "<sympydiag A>{")

local som = L.traduire("<Calcule la somme de k^2 pour k de 1 à n>")
contains("somme close", som, "<sympysum k 1 n>{")
local prd = L.traduire("<Calcule le produit de k pour k de 1 à n>")
contains("produit clos", prd, "<sympyprod k 1 n>{")

local can = L.traduire("<Calcule la forme canonique de x^2 - 4x + 1>")
contains("forme canonique", can, "<sympycanon>{")
local can2 = L.traduire("<Mets 2x^2 + 4x sous forme canonique>")
contains("forme canonique (Mets)", can2, "<sympycanon>{")

local dev = L.traduire("<Développe et réduis (x+1)^3>")
contains("développe et réduis", dev, "<sympyexpand>{")
contains("développe et réduis : expression nue", dev, "(x+1)^3")

local edp = L.traduire("<Résous l'équation aux dérivées partielles u_x + u_y = u>")
contains("EDP : bloc", edp, "<sympypde u>{")
contains("EDP : dérivée partielle", edp, "Derivative(u(x,y),x)")

local etu = L.traduire("<Étudie les variations de f>")
contains("étudie les variations", etu, "<vartab f>")

local pr = L.traduire("<Calcule la probabilité que X <= 1,96 pour la loi normale(0 ; 1)>")
contains("probabilité : bloc", pr, "<scipyprob le 1.96 norm 0 1>{")
local pr2 = L.traduire("<Calcule la probabilité que X >= 3 pour la loi binomiale(10 ; 0,5)>")
contains("probabilité binomiale", pr2, "<scipyprob ge 3 binom 10 0.5>{")
local pr3 = L.traduire("<Calcule la probabilité que X = 2 pour la loi poisson(1,5)>")
contains("probabilité poisson égalité", pr3, "<scipyprob eq 2 poisson 1.5>{")
local okl, errl = pcall(L.traduire,
  "<Calcule la probabilité que X <= 1 pour la loi cauchy(0 ; 1)>")
check("loi inconnue refusée", okl, false)

local qt = L.traduire("<Calcule le quantile d'ordre 0,975 de la loi normale(0 ; 1)>")
contains("quantile", qt, "<scipyquantile 0.975 norm 0 1>{")

local esp = L.traduire("<Calcule l'espérance de la loi binomiale(10 ; 0,5)>")
contains("espérance", esp, "<scipymoment mean binom 10 0.5>{")
local ect = L.traduire("<Calcule l'écart type de la loi poisson(4)>")
contains("écart type", ect, "<scipymoment std poisson 4>{")

local rn = L.traduire("<Résous numériquement l'équation x^3 - 2 = 0 sur [1 ; 2]>")
contains("racine numérique : bloc", rn, "<scipyroot 1 2>{")
contains("racine numérique : équation", rn, "x^3 - 2 = 0")

local aj = L.traduire("<Ajuste f(x) = a*exp(b*x) aux données {(0;1) (1;2,7) (2;7,4)}>")
contains("ajustement : bloc", aj, "<scipyfit f x>{")
contains("ajustement : modèle", aj, "a*exp(b*x)")
contains("ajustement : données converties", aj, "{(0,1) (1,2.7) (2,7.4)}")

local tblsrc = "soit sondage = {\n\tJeudi: 8\n\tLundi: 5,\n\tVelo = 3\n}"
local tbl = L.traduire(tblsrc)
contains("table nommee : deux-points", tbl, '["Jeudi"] = 8,')
contains("table nommee : virgule toleree", tbl, '["Lundi"] = 5,')
contains("table nommee : forme egal", tbl, '["Velo"] = 3,')

local nex = L.traduire("$il n'existe pas de plus grand entier$")
contains("il n'existe pas", nex, "!exists")
local pt = L.traduire("<Soit>une fonction f(x) = x^2\n<Trace la fonction f pour x appartient à [-5 ; 5] et y à [-10 ; 10]>")
contains("pour x appartient à", pt, "x:{-5, 5}")
contains("et y à", pt, "y:{-10, 10}")
local pd = L.traduire("<Soit>une fonction g(x) = x\n<Trace la fonction g pour x dans [-3 ; 3] et y dans [0 ; 9]>")
contains("pour x dans / y dans", pd, "x:{-3, 3} y:{0, 9}")
local hf = L.traduire("<Dresse un tableau [mc] avec entête en blanc, sur fond bleu marine>{x}")
contains("entête compound comma", hf, "headertext:White headerfill:Navy")
local av = L.traduire("<Dresse un tableau [mc] avec bordures, entête et fond bleu Alice>{x}")
contains("avec introducteur", av, "borders header fill:AliceBlue")

local ok_av, err_av = pcall(L.traduire, "<Affiche un cadre une bordure bleue>{x}")
check("attributs sans avec refusés", ok_av, false)
contains("message avec", tostring(err_av), "s'ouvrent par « avec »")
local okg, errg = pcall(L.traduire, "<Dresse un tableau [mc] bordures>{a\tb}")
check("tableau sans avec refusé", okg, false)
local nu = L.traduire("<Affiche un cadre>{x}")
contains("cadre nu accepté", nu, "<box>{x}")
local pl = L.traduire("<Dresse un tableau [mc, mg]>{a\tb}")
contains("placement seul accepté", pl, "<table [mc, ml]>")

local sg1 = L.traduire("<Trace le segment de droite [AB] tel que AB = 4 cm>")
contains("segment tel que", sg1, "segment AB length:4 measures:cm")
local sg2 = L.traduire("<Trace le segment [CD] tel que CD = 28 mm>")
contains("segment court tel que mm", sg2, "segment CD length:28 measures:mm")
local dd1 = L.traduire("<Trace la demi-droite (AB] telle que AB = 3,5 cm>")
contains("demi-droite telle que", dd1, "ray AB length:3.5 measures:cm")
local dr1 = L.traduire("<Trace la droite (EF)>")
contains("droite sans longueur", dr1, "line through E F")
local oksg, errsg = pcall(L.traduire, "<Trace le segment [GH] tel que GH = 5>")
check("longueur sans unité refusée", oksg, false)

-- ============================================================
-- Repère : unités en prose, orthonormé/orthogonal
-- ============================================================

local ru1 = L.traduire("<Trace>un repère où l'abscisse appartient à "
  .. "[-5 ; 5] et l'ordonnée à [-4 ; 4], avec une unité de 1,5 cm")
contains("repère : unité unique x", ru1, "unitx:1.5")
contains("repère : unité unique y", ru1, "unity:1.5")

local ru2 = L.traduire("<Trace>un repère orthogonal où l'abscisse "
  .. "appartient à [-5 ; 5] et l'ordonnée à [-4 ; 4], avec des unités "
  .. "respectives de 2 cm et 0,5 cm")
contains("repère orthogonal : unitx", ru2, "unitx:2")
contains("repère orthogonal : unity", ru2, "unity:0.5")

local ru3 = L.traduire("<Trace>un repère où l'abscisse appartient à "
  .. "[-3 ; 3] et l'ordonnée à [-3 ; 3], avec des unités respectives "
  .. "de 10 mm et de 5 mm")
contains("unités en mm converties (x)", ru3, "unitx:1")
contains("unités en mm converties (y)", ru3, "unity:0.5")

local ru4 = L.traduire("<Trace un repère orthogonal où l'abscisse "
  .. "appartient à [-5 ; 5] et l'ordonnée à [-2 ; 2], avec des unités "
  .. "respectives de 1 cm et 2 cm>{\n"
  .. "\tle point A(1 ; 1)\n"
  .. "}")
contains("bloc : unités transmises au canevas", ru4, "unitx:1 unity:2")

local okon, erron = pcall(L.traduire, "<Trace>un repère orthonormé où "
  .. "l'abscisse appartient à [-5 ; 5] et l'ordonnée à [-5 ; 5], avec "
  .. "des unités respectives de 2 cm et 0,5 cm")
check("orthonormé à unités distinctes refusé", okon, false)
contains("message orthonormé/orthogonal", tostring(erron), "orthogonal")

local okun, errun = pcall(L.traduire, "<Trace>un repère où l'abscisse "
  .. "appartient à [-5 ; 5] et l'ordonnée à [-5 ; 5], avec une unité "
  .. "de 12")
check("unité du repère sans cm/mm refusée", okun, false)
contains("message unité du repère", tostring(errun), "obligatoire")

local okuk, erruk = pcall(L.traduire, "<Trace>un repère où l'abscisse "
  .. "appartient à [-5 ; 5] et l'ordonnée à [-5 ; 5], avec le "
  .. "quadrillage unité:10")
check("ancien réglage unité: refusé", okuk, false)
contains("message unité: en prose", tostring(erruk), "en prose")

local okqd, errqd = pcall(L.traduire, "<Trace>un repère où l'abscisse "
  .. "appartient à [-5 ; 5] et l'ordonnée à [-5 ; 5], avec le quadrillage")
check("avec le quadrillage refusé", okqd, false)
contains("message attribut non reconnu", tostring(errqd), "attribut")

-- ============================================================
-- Factorisation : nombre en article, coordonnées respectives
-- ============================================================

local fp1 = L.traduire("<Soit>3 points A(1 ; 2), B(-1 ; 2) et C(-1 ; -2)")
contains("3 points : affichage", fp1, "Soit 3 points")
local fp1b = L.traduire("<Soit>3 points A(1 ; 2), B(-1 ; 2) et C(-1 ; -2)\n"
  .. "<Trace un repère où l'abscisse appartient à [-3 ; 3] et l'ordonnée "
  .. "à [-3 ; 3]>{\n\tla droite (AB)\n}")
contains("3 points : A mémorisé", fp1b, "point A (1,2)")
contains("3 points : B mémorisé", fp1b, "point B (-1,2)")

local fp2 = L.traduire("<Soit>les points A, B et C de coordonnées "
  .. "respectives (1 ; 2), (-1 ; 2) et (-1 ; -2)\n"
  .. "<Trace un repère où l'abscisse appartient à [-3 ; 3] et l'ordonnée "
  .. "à [-3 ; 3]>{\n\tla droite (AC)\n}")
contains("respectives : affichage", fp2, "coordonnées respectives")
contains("respectives : C apparié", fp2, "point C (-1,-2)")

local fp3 = L.traduire("<Soit>2 points D et E de coordonnées "
  .. "respectives (0 ; 0) et (4 ; 3)\n"
  .. "<Trace un repère où l'abscisse appartient à [-1 ; 5] et l'ordonnée "
  .. "à [-1 ; 4]>{\n\tla droite (DE)\n}")
contains("nombre + respectives : D", fp3, "point D (0,0)")
contains("nombre + respectives : E", fp3, "point E (4,3)")

local okc1, errc1 = pcall(L.traduire, "<Soit>3 points A(1 ; 2) et B(2 ; 3)")
check("compte de points faux refusé", okc1, false)
contains("message compte de points", tostring(errc1), "compte")

local okc2, errc2 = pcall(L.traduire, "<Soit>les points A, B et C de "
  .. "coordonnées respectives (1 ; 2) et (3 ; 4)")
check("distribution boiteuse refusée", okc2, false)
contains("message distribution respective", tostring(errc2), "respectives")

-- ============================================================
-- Bordure : la forme nominale est la seule admise
-- ============================================================

local okbd, errbd = pcall(L.traduire,
  "<Affiche un cadre avec bordé de bleu et un fond bleu Alice>{x}")
check("bordé de refusé", okbd, false)
contains("message une bordure", tostring(errbd), "une bordure")

local bd1 = L.traduire("<Affiche un cadre avec une bordure bleue et un fond blanc>{x}")
contains("bordure féminin accordé", bd1, "line:Blue")
local bd2 = L.traduire("<Affiche un cadre avec une bordure bleu marine>{x}")
contains("bordure couleur composée", bd2, "line:Navy")

-- ============================================================
-- Factorisation : phrases calculantes et courbes plurielles
-- ============================================================

local base_fns = "<Soit>une fonction f(x) = x^2\n<Soit>une fonction g(x) = x^3\n"

local ca1 = L.traduire(base_fns .. "<Calcule les dérivées de f, g>")
contains("dérivée factorisée : f", ca1, "sympyderiv f")
contains("dérivée factorisée : g", ca1, "sympyderiv g")
local ca2 = L.traduire(base_fns .. "<Détermine les zéros de f et g>")
local oksg, errsg = pcall(L.traduire, base_fns .. "<Calcule la dérivée de f, g>")
check("singulier + liste refusé", oksg, false)
contains("message pluriel sur le nom", tostring(errsg), "pluriel")
contains("zéros factorisés : f", ca2, "sympyzeros f")
contains("zéros factorisés : g", ca2, "sympyzeros g")
local ca3 = L.traduire(base_fns .. "<Calcule la limite de f en 0>")
contains("limite non factorisée (pas une liste)", ca3, "sympylimit f x 0")

local pl1 = L.traduire(
  "<Trace les fonctions f, g et h pour x dans [-2 ; 2] et y dans [-3 ; 3], avec 200 échantillons>")
contains("courbes plurielles : noms", pl1, "plot f g h")
contains("courbes plurielles : fenêtre", pl1, "x:{-2, 2} y:{-3, 3}")
contains("courbes plurielles : échantillons", pl1, "samples:200")
local pl2 = L.traduire(
  "<Trace>2 fonctions f et g pour x dans [0 ; 1] et y dans [0 ; 1]")
contains("courbes plurielles : nombre", pl2, "plot f g")
local okpl, errpl = pcall(L.traduire,
  "<Trace>3 fonctions f et g pour x dans [0 ; 1] et y dans [0 ; 1]")
check("compte de fonctions faux refusé", okpl, false)
contains("message compte de fonctions", tostring(errpl), "compte")

-- ============================================================
-- v8 : règle n°12, zones, boucles, racines n-ièmes, image
-- ============================================================

local okv, errv = pcall(L.traduire, "<cadre avec un fond blanc>{x}")
check("objet nu refusé (règle 12)", okv, false)
contains("message règle 12", tostring(errv), "impératif")
local okv2 = pcall(L.traduire, "<Affiche un cadre avec un fond blanc>{\nx\n}")
check("objet verbé accepté", okv2, true)
local okv3, errv3 = pcall(L.traduire, "<Dérivée de f>")
check("nom calculant nu refusé", okv3, false)
contains("message calcul nu", tostring(errv3), "règle n°12")
local okv4 = pcall(L.traduire, "soit exo{n} = <Affiche un cadre avec un fond blanc>")
check("définition d'alias exemptée", okv4, true)

local zg = L.traduire('<Affiche une grille avec les zones:["a b"], des bordures et un écart de 3 mm>{\n'
  .. '  [a en mc avec une bordure bleue et un fond blanc]{x}\n  [b en j]{y}\n}')
contains("zone en mc avec attributs", zg, "<area a mc line:Blue fill:White>")
contains("zone justifiée en j", zg, "<area b j>")
local okz, errz = pcall(L.traduire,
  '<Affiche une grille avec les zones:["a b"]>{\n  [a mc]{x}\n  [b en j]{y}\n}')
check("code de zone sans en refusé", okz, false)
contains("message zone en", tostring(errz), "« en »")

contains("tant que ... faire", L.traduire("tant que n < 3 faire {\nx\n}"), "while n < 3 {")
contains("faire ... tant que (ouverture)", L.traduire("faire {\nx\n} tant que n < 3"), "repeat {")
contains("faire ... tant que (fermeture)", L.traduire("faire {\nx\n} tant que n < 3"), "} until n < 3")
contains("connecteur et", L.traduire("si a > 1 et b < 2 {\nx\n}"), "if a > 1 and b < 2 {")
contains("connecteur ou", L.traduire("si a > 1 ou b < 2 {\nx\n}"), "if a > 1 or b < 2 {")
contains("pas décimal", L.traduire("pour i de 0,5 à 2,5 avec un pas de 0,5 {\nx\n}"),
  "for i in 0.5..2.5 step 0.5 {")
local okp, errp = pcall(L.traduire, "pour i de 1 à 5 par pas de 2 {\nx\n}")
check("par pas de refusé", okp, false)
contains("message avec un pas de", tostring(errp), "avec un pas de")

contains("racines cinquièmes", L.traduire("<Calcule les racines cinquièmes de l'unité>"),
  "<sympynroots 5>")
contains("racines cubiques", L.traduire("<Détermine les racines cubiques de 8i>"),
  "<sympynroots 3>")
local okr, errr = pcall(L.traduire, "<Calcule les racines treizièmes de 1>")
check("ordinal inconnu refusé", okr, false)
contains("message ordinal", tostring(errr), "douzièmes")

contains("image : côté", L.traduire("<Insère une image avec un côté de 30 mm>{c.png}"),
  "<img side:30>")
contains("image : pourcentage", L.traduire("<Insère une image avec une largeur de 50 %>{c.png}"),
  "widthpct:50")
contains("image : dossier", L.traduire(
  "<Insère une image avec une largeur de 30 mm, dans le dossier {IMG}>{c.png}"),
  "dir:{IMG}")

local vt3 = L.traduire("<Soit>une fonction f(x) = x^2\n<Soit>une fonction g(x) = x^3\n"
  .. "<Dresse les tableaux de variations de f et g>")
contains("tableaux de variations factorisés (f)", vt3, "<vartab f>")
contains("tableaux de variations factorisés (g)", vt3, "<vartab g>")

print(("--- %d réussites, %d échecs ---"):format(n_ok, n_ko))
if n_ko > 0 then os.exit(1) end
