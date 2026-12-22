import std/unittest
import std/[strutils, sequtils, math]
import ../src/cadero, ../models/parete

let p = rilievo()
let m = parete(p)

proc near(a, b: float): bool = abs(a - b) < 0.06

suite "parete di riferimento":
  test "la catena del fronte riproduce le quote della tavola":
    check p.catenaFronte == @[0.0, 6, 101, 131, 253, 265, 308, 316]
    check p.altezza == 316

  test "colonna destra e campata":
    check near(p.xRisega, 198.2) and near(p.xDivisorio, 196.4)
    let cx = p.colonneX
    check near(cx[3] + p.bassa.antaStretta, p.larghezza - p.bassa.margineLato)
    check near(p.spazioCassetti, 8.5) and near(p.gapAlti, 4)

  test "vista laterale: piano letto 104, testata 58, libreria fino al soffitto":
    check near(p.baseLibreria - p.pianoLetto, 58)     # testata (= comodino)
    check near(p.cimaLibreria, p.sottoSoffitto)       # libreria fino al soffitto
    check abs(p.vanoUtile - 32.5) < 0.5               # 3 vani da circa 32.5
    check near(p.soffittoNicchia, 265)                # un pannello solo sotto i vani alti
    check near(p.nicchiaZ - p.pianoLetto, 27)
    check near(p.nicchiaH, 122) and near(p.nicchiaFine, 181.5)
    check near(p.schienale, 41) and near(p.bordo, 10)

  test "il pannello frontale ha la nicchia e i gradini come aperture":
    check m.find("fronte").holes.len == 1 + p.bassa.nGradini

  test "tutto sta dentro l'ingombro (tranne il cassetto aperto)":
    for q in m.parts:
      if q.gruppo != "" and q.pos.y < 0: continue   # aperto
      if q.kind == kSoft: continue      # il materasso lo verificano i controlli
      if q.kind == kWall: continue      # il muro dietro, fuori dal mobile
      check q.pos.x >= -0.01 and q.x1 <= p.larghezza + 0.01
      check q.pos.z >= -0.01 and q.z1 <= p.altezza + 0.01
      check q.pos.y >= -0.01 and q.y1 <= p.profondita + 0.01

  test "il materasso sta sotto il bordo della fascia":
    let mat = m.find("materasso")
    check mat.z1 < p.catenaFronte[3]

  test "distinta":
    var cassetti = 0
    for r in bom(m):
      if r.name == "frontale cassetto": cassetti += r.count
    check cassetti == p.bassa.nCassetti

  test "l'altezza è quella della stanza: cambiando la nicchia si accorcia lo stacco":
    var p2 = rilievo()
    p2.altezze.nicchia = 149.2
    check p2.altezza == 316
    check near(p2.soffittoNicchia, 255) and near(p2.nicchiaH, 112)
    check p2.catenaFronte[5] == 265               # le ribalte restano dove sono
    check p2.controlli.len == 1                   # (il bordo di 10, come prima)

  test "le misure partono dal muro: col gioco il mobile si stringe":
    var pg = rilievo()
    pg.costruzione.gioco = 0.5
    check near(pg.larghezza, 236) and near(pg.altezza, 315.5) and near(pg.profondita, 79.5)
    check fuoriMuro(pg, parete(pg)).len == 0
    # ma mezzo centimetro basta: il materasso da 78 non entra più, tra le ribalte
    # restano 3.5 cm e le ribalte (misurate dal soffitto) scendono sul soffitto della
    # nicchia (misurato da terra)
    check pg.controlli.len == 4

  test "i ripiani stanno dentro la libreria":
    for h in p.ripiani:
      check h > 0 and p.baseLibreria + h < p.cimaLibreria
    # vani con la stessa altezza libera, quella di vanoUtile
    var piani = @[p.baseLibreria]
    for h in p.ripiani: piani.add p.baseLibreria + h
    piani.add p.soffittoNicchia
    for i in 1 ..< piani.len:
      check near(piani[i] - p.spessore - piani[i - 1], p.vanoUtile)

  test "vani della libreria: se ne fissano al massimo n, le libere si dividono il resto":
    var q = rilievo()
    q.libreria.vani = @[0.0, 40]
    let v = q.vani
    check v.len == 3 and near(v[1], 40) and near(v[0], v[2])
    check near(v[0] + v[1] + v[2] + 2 * q.spessore, q.cimaLibreria - q.baseLibreria)
    q.libreria.vani = @[30.0, 30, 30]          # tre su tre: la terza non conta
    check near(q.vani[2], 97.6 - 60) and q.controlli.len == 2
    q.libreria.scaffali = 3
    q.libreria.vani = @[]
    check q.vani.len == 4 and q.ripiani.len == 3

  test "formato delle quote":
    check fmtNum(198.2) == "198.2"
    check fmtNum(316.0) == "316"

  test "vincoli costruttivi: muro dietro, ai lati, sopra e sotto":
    check near(p.profColonna, 73)
    let r = m.find("risega (muro)")
    check r.kind == kWall and near(r.y1, p.profondita)
    # niente schienali, cielo o fondo
    for nome in ["schienale", "fondo", "cielo", "cielo libreria", "fondo gavone",
                 "fondo vani alti", "schiena vani alti"]:
      check not m.has(nome)
    # due soli pannelli lunghi orizzontali, da un muro all'altro, con la tacca per la
    # risega e il suo rivestimento
    for nome in ["piano letto", "soffitto nicchia"]:
      let q = m.find(nome)
      check near(q.size.x, p.larghezza) and near(q.y1, p.profondita)
      check q.taccheP.len == 1 and near(q.taccheP[0].z, p.profColonna - p.spessore)
    check near(m.find("piano letto").z1, p.pianoLetto)
    check near(m.find("soffitto nicchia").z1, p.soffittoNicchia)
    # tre fianchi per lato, spezzati dai pannelli lunghi
    for lato in ["sx", "dx"]:
      var h = 0.0
      for t in ["basso", "medio", "alto"]: h += m.find("fianco " & lato & " " & t).size.z
      check near(h + 2 * p.spessore, p.altezza)
    # il divisorio poggia sul piano letto e arriva al rivestimento della risega
    let d = m.find("divisorio")
    check near(d.pos.z, p.pianoLetto) and near(d.y1, p.profColonna - p.spessore)
    for row in bom(m): check row.kind != kWall           # il muro non va in distinta

  test "risega rivestita (in tre pezzi come i fianchi) o scoperta":
    var h = 0.0
    for t in ["basso", "medio", "alto"]:
      let sc = m.find("schienale colonna " & t)
      let pan = m.find("pannellino risega " & t)
      check near(sc.y1, p.profColonna) and near(pan.y1, p.profondita)
      check near(pan.pos.x, m.find("divisorio").pos.x)   # stesso piano del divisorio
      h += sc.size.z
    check near(h + 2 * p.spessore, p.altezza)
    var ps = rilievo()
    ps.libreria.risegaRivestita = false
    let ms = parete(ps)
    check not ms.has("schienale colonna basso") and not ms.has("pannellino risega basso")
    check ms.find("risega (muro, carta da parati)").kind == kWall
    check near(ms.find("piano letto").taccheP[0].z, p.profColonna)
    check near(ms.find("divisorio").y1, p.profColonna)
    check ps.controlli.len == 1

  test "nell'esploso i cassetti restano tra i loro fianchi":
    for q in m.parts:
      if q.name in ["fianco cassetti", "frontale cassetto", "fianco cassetto"]:
        check q.blocco == "cassetti"

  test "il fronte da solo non sta in una lastra":
    let f = fuoriLastra(m)
    check f.len == 1 and f[0].startsWith("fronte")

  test "dietro i gradini una scatola profonda 30, con due fianchi da terra":
    var n, fianchi = 0
    for q in m.parts:
      if q.name == "ripiano gradino": inc n
      if q.name == "fianco gradini":
        inc fianchi
        check near(q.pos.z, 0) and near(q.z1, p.pianoLetto - p.spessore)
    check n == p.bassa.nGradini and fianchi == 2
    check near(m.find("fondo gradini").pos.y, p.spessore + p.bassa.profGradini)

  test "i cassetti scorrono tra due fianchi fissi":
    var n = 0
    for q in m.parts:
      if q.name == "fianco cassetti":
        inc n
        check near(q.pos.z, 0) and near(q.z1, p.pianoLetto - p.spessore)
    check n == 2

  test "gavone: apertura nel comodino e due coperchi":
    let com = m.find("piano testata (comodino)")
    check com.holesPiano.len == 1
    let h = com.holesPiano[0]
    var n = 0
    var area = 0.0
    for q in m.parts:
      if q.name == "coperchio gavone":
        inc n
        area += q.size.x * q.size.y
        check q.apre == "alza" and near(q.z1, com.z1)
        check q.pos.x >= h.x and q.x1 <= h.x + h.w and q.pos.y >= h.z and q.y1 <= h.z + h.h
    check n == 2 and area > 0.95 * h.w * h.h
    # il fondo del gavone è il piano letto, che arriva fin sotto la testata
    check m.find("piano letto").x1 >= com.x1

  test "comodino a filo della risega, scaffali meno profondi":
    let com = m.find("piano testata (comodino)")
    check near(com.size.x, p.muro.risegaLarga) and near(com.pos.x + p.spessore, p.xRisega)
    check near(m.find("ripiano libreria").size.x, 26.5)

  test "controlli: solo il bordo di 10 cm; il materasso da 80 non entra":
    check p.controlli.len == 1 and "bordo" in p.controlli[0]
    check fuoriMuro(p, m).len == 0
    var p3 = rilievo()
    p3.materasso.larghezza = 80
    check p3.controlli.len == 2 and "materasso largo 80" in p3.controlli[0]

  test "materasso centrato: il gioco si calcola":
    let mat = m.find("materasso")
    let (gL, gP) = p.giocoMaterasso
    check near(gL, 2.3) and near(gP, 0.1)
    check near(mat.pos.x - p.spessore, gL) and near(mat.pos.y - p.spessore, gP)

  test "variante con tavolino":
    let pt = rilievo().conTavolino
    let mt = parete(pt)
    # il fronte ha un'apertura sola al posto dei primi 3 gradini
    check mt.find("fronte").holes.len == 1 + (pt.bassa.nGradini - pt.tavolino.gradini) + 1
    let fr = mt.find("frontale tavolino")
    check fr.holes.len == pt.tavolino.gradini and fr.gruppo == "tavolino"
    # estratto del tutto: il retro arriva al fronte del mobile
    var yMax = -Inf
    for q in mt.parts:
      if q.gruppo == "tavolino": yMax = max(yMax, q.y1)
    check near(yMax, 0)
    # il piano è un'altezza da tavolino per bambini e sta sotto il quarto gradino
    let piano = mt.find("piano tavolino")
    check piano.z1 > 55 and piano.z1 < 66
    # davanti poggia sui fianchi, da terra al piano; dietro su due gambe a pannello
    var gambe, fianchi = 0
    for q in mt.parts:
      if q.name == "gamba tavolino":
        inc gambe
        check near(q.pos.z, 0) and near(q.z1, piano.pos.z) and near(q.y1, piano.y1)
      if q.name == "fianco tavolino":
        inc fianchi
        check near(q.pos.z, 0) and near(q.z1, piano.pos.z)
    check gambe == 2 and fianchi == 2
    # un ripiano sotto ogni gradino e il fondo dei cassetti a profGradini dal frontale
    var ripiani = 0
    for q in mt.parts:
      if q.name == "ripiano gradino" and q.gruppo == "tavolino": inc ripiani
    check ripiani == pt.tavolino.gradini
    check near(mt.find("fondo cassetti").pos.y, fr.y1 + pt.tavolino.profCassetti)
    # frontale e apertura a spigoli dritti: tondi solo i vani
    check fr.r == 0
    check pt.controlli.len == 1
    # chiuso, tutto sta dentro il mobile
    for q in parete(rilievo().conTavolino(aperto = false)).parts:
      if q.gruppo == "tavolino": check q.pos.y >= 0 and q.y1 <= pt.profondita

  test "variante: antina ribaltabile sotto il tavolino":
    var pa = rilievo().conTavolino(aperto = false)
    pa.tavolino.antina = true
    let ma = parete(pa)
    let a = ma.find("antina tavolino")
    let piano = ma.find("piano tavolino")
    check a.apre == "ribalta dx" and a.dentro == "tavolino"
    # chiusa: sotto il piano, solo dietro i cassetti-gradino e davanti alle gambe
    check near(a.z1, piano.pos.z) and near(a.size.x, piano.size.x)
    check a.pos.y > ma.find("fondo cassetti").y1
    for q in ma.parts:
      if q.name == "gamba tavolino": check a.y1 < q.pos.y
    check pa.controlli.len == 1
    # aperta, con il tavolino estratto: affiancata a destra, alla quota del piano
    var po = rilievo().conTavolino(aperto = true)
    po.tavolino.antina = true
    po.disegno.antinaAperta = true
    let mo = parete(po)
    let ao = mo.find("antina tavolino")
    let pianoO = mo.find("piano tavolino")
    check near(ao.pos.x, pianoO.x1) and near(ao.pos.z, pianoO.pos.z)
    # senza la variante non c'è
    check not parete(rilievo().conTavolino).has("antina tavolino")

  test "scatola delle prese: sotto lo scaffale o sul comodino":
    const nome = "scatola prese (schuko, 2 USB-C, interruttore luce)"
    let sc = m.find(nome)
    let fianco = m.find("fianco dx medio")
    check near(sc.x1, fianco.pos.x)                      # contro il fianco destro
    var primo = Inf
    for q in m.parts:
      if q.name == "ripiano libreria": primo = min(primo, q.pos.z)
    check near(sc.z1, primo)                             # appesa sotto il primo scaffale
    let wBase = m.find("piano testata (comodino)").holesPiano[0].w
    var pc = rilievo()
    pc.prese.sulComodino = true
    let mc = parete(pc)
    let sc2 = mc.find(nome)
    let com = mc.find("piano testata (comodino)")
    check near(sc2.pos.z, com.z1)                        # appoggiata sul comodino
    let h = com.holesPiano[0]
    check h.x + h.w <= sc2.pos.x - 1.9 and h.w < wBase   # il gavone si stringe
    check pc.controlli.len == 1

import ../models/falegnami, ../models/falegnami_tavole

suite "modello dei falegnami":
  let f = falegnami()
  let mf = modello(f)
  test "le larghezze del fronte tornano con margini uguali":
    check near(f.larghezza, 236.8) and near(f.altezza, 319.6)
    check near(f.margine, 6.05) and near(f.margineAlto, 6.05)
    check near(f.spazioCassetti, 4)
    let c = f.colonne
    check near(c[3] + f.antaD + f.margine, f.spalla + 2 * f.pannelloL)
  test "le larghezze in basso scelte a mano: bordi uguali, tre spazi uguali":
    let l = f.larghezzeBasse
    check near(l.bordo, 11.95) and near(l.gradini, 25)
    # le stesse del disegno non cambiano niente
    let g0 = f.conLarghezzeBasse(l)
    check near(g0.spazioBasso, 4) and near(g0.mobileB, f.mobileB) and near(g0.mobileA, f.mobileA)
    var n = l
    n.bordo = 12; n.antaSx = 80.5; n.gradini = 30; n.antaDx = 52
    let g = f.conLarghezzeBasse(n)
    let c = g.colonne
    check near(c[0], 12)
    check near(g.larghezza - (c[3] + g.antaD), 12)
    check near(c[1] - (c[0] + g.antaA), c[2] - (c[1] + g.aperturaGradini))
    check near(c[2] - (c[1] + g.aperturaGradini), c[3] - (c[2] + g.cassetti))
    check near(g.aperturaGradini, 30) and near(g.mobileD, 51.8)
    check modello(g).guide.len == 3
  test "i gradini arrivano in cima alle ante, con e senza pannellino":
    for g in [f, f.senzaPannello]:
      let z = g.zGradini
      check near(z[0], g.zBassi)
      check near(z[^1] + g.gradini[^1], g.zBassi + g.altezzaAnte)
  test "il fronte è in quattro pezzi e la nicchia ne attraversa tutti":
    var pezzi = 0
    for q in mf.parts:
      if q.name.startsWith("fronte ") and q.name notin ["fronte fascia", "fronte spalla sx", "fronte spalla dx"]:
        inc pezzi
        check q.contorno.len > 4          # la tacca della nicchia
        for h in q.holes:                 # i fori stanno tutti dentro il pezzo
          check h.x > q.pos.x and h.x + h.w < q.x1 and h.z > q.pos.z and h.z + h.h < q.z1
    check pezzi == 4
  test "la nicchia nei pezzi: pieno solo fuori dall'apertura":
    let a = mf.find("fronte basso sx")
    let tratti = a.pieni('z', 150)       # sopra il piano letto, dentro l'apertura
    check tratti.len == 1 and near(tratti[0][0], a.pos.x) and near(tratti[0][1], f.colonne[0])
  test "i controlli segnalano altezza, profondità e testata":
    let c = controlli(f, mf).join("\n")
    check "alto 319.6" in c and "81.1" in c and "testata" in c

suite "modello rivisto e vani alti":
  let r = falegnami().rivisto
  let v = r.vaniAlti
  test "testata 58 dal piano letto, due scaffali, niente pannellino":
    check abs(r.pianoComodino - r.pianoLetto - 58) < 1e-6
    check r.nScaffali == 2 and not r.pannello
    check r.zScaffali.len == 2
  test "pannello della risega largo 10, la libreria non entra nella risega":
    check abs(r.pannelloRisega - 10) < 1e-6
    check r.yMobili + r.profLibreria < r.yMuro - r.muro.risegaProf
  test "vani alti: apertura 41.7, il loro fronte, sotto non cambia niente":
    check abs(v.ribaltaH - 2 * v.sormonto - 41.7) < 1e-6
    check abs(v.fondoVani + v.vanoH - (v.zRibalte + v.ribaltaH)) < 1e-6
    check v.altezza == r.altezza and v.nicchiaZ == r.nicchiaZ and v.pianoLetto == r.pianoLetto
    check v.fondoVani + v.vanoH < 2 * v.pannelloH

suite "taglio del pannello frontale e venatura":
  let f = falegnami()
  proc pezzi(t: TaglioFronte; cornice: bool): seq[Part] =
    pezziDelFronte(f.conTaglio(t).conCornice(cornice))
  test "a croce: 4 pannelli e la fascia, con la cornice anche le spalle; venatura verticale":
    check pezzi(tCroce, true).len == 7 and pezzi(tCroce, false).len == 5
    for q in pezzi(tCroce, false): check q.verso == venVerticale
    check near(f.conCornice(false).modello.find("fronte basso sx").size.x, f.larghezza / 2)
  test "3 orizzontali: sotto fino a 109, sopra due pezzi uguali, da muro a muro, in lastra, orizzontali":
    let g = f.conTaglio(tTre).conCornice(false)
    let p = pezziDelFronte(g)
    check p.len == 3
    let m = modello(g)
    let mezzo = m.find("fronte mezzo")
    for q in p: check near(q.size.x, f.larghezza) and inLastra(q) and q.verso == venOrizzontale
    check near(mezzo.pos.z, f.hBassi) and near(mezzo.size.z, m.find("fronte sopra").size.z)
    check f.hBassi > f.zBassi + f.altezzaAnte   # poco sopra gradini e ante
    check pezzi(tTre, true).len == 5
  test "venature di base: ante verticali, cassetti e ribalte orizzontali":
    let m = modello(f)
    check m.find("anta A").verso == venVerticale and m.find("anta D").verso == venVerticale
    check m.find("frontale cassetto").verso == venOrizzontale and m.find("ribalta").verso == venOrizzontale
    check m.find("ribalta, parte fissa").verso == venOrizzontale
  test "la venatura scelta nel modello vale per quel pannello":
    var g = f
    g.venature = @[("fronte spalla sx", venOrizzontale)]
    let m = modello(g)
    check m.find("fronte spalla sx").verso == venOrizzontale and m.find("fronte spalla dx").verso == venVerticale

suite "pannello a L in testa al letto":
  let f = falegnami()
  test "testata e pannello della risega diventano un pezzo a L, davanti ai fianchi":
    let m0 = modello(f)
    let m = modello(f.conPannelloAL)
    check m.find("pannello a L").contornoLato.len == 6
    check m.parts.filterIt(it.name in ["frontale gavone", "pannello risega"]).len == 0
    let pa = m.find("pannello a L")
    let pr = m0.find("pannello risega")
    check near(pa.pos.x, pr.pos.x) and near(pa.pos.y, m0.find("fianco libreria").pos.y) and near(pa.pos.y + pa.size.y, f.profondita)
    check m.parts.filterIt(it.name == "fianco libreria") == m0.parts.filterIt(it.name == "fianco libreria")
    check pa.pos.x + pa.size.x <= f.xRisega   # non tocca la risega
    check pa.contornoLato[^1][1] == m.find("piano comodino").pos.z + f.sMulti   # copre il bordo del comodino

suite "nicchia con le misure decise":
  let f = falegnami()
  test "15 a sinistra, 52 a destra, 10 sotto il cielo, 10 sopra il materasso da 18":
    let g = f.nicchiaAperta
    check near(g.nicchiaX, 15) and near(g.larghezza - g.nicchiaX - g.nicchiaL, 52)
    check near(g.cieloNicchia - (g.nicchiaZ + g.nicchiaH), 10)
    check g.materasso.altezza == 18 and near(g.bordo, 10)
    check near(f.nicchiaX, f.colonne[0])   # senza: allineata all'anta A
    check controlli(g, modello(g)).len > 0

suite "la presa dietro la libreria":
  let f = falegnami()
  test "sulla schiena, sopra il comodino; segue la testata":
    let m = modello(f)
    let pl = m.find("presa: placca 3 moduli")
    let (y, z) = f.centroPresa
    check near(pl.pos.y + pl.size.y / 2, y) and near(pl.pos.z + pl.size.z / 2, z)
    check near(pl.pos.z, f.pianoComodino + marginePresa)
    check f.presaDallaRisega > 0
    let t = f.testataAlta
    check t.centroPresa.z > f.centroPresa.z
    echo "presa: centro a ", f.presaDallaRisega, " dalla risega e ", z, " da terra"

suite "la lampada in testa al letto":
  test "sulla striscia della risega, 20 più su di subito sotto il primo scaffale":
    let f = falegnami()
    let b = modello(f).find("lampada: base")
    check near(b.pos.x + b.size.x, f.xLibreria - f.sMulti)
    let t = f.testataAlta
    let s = modello(f).find("lampada: sfera")
    check near(s.pos.z + s.size.z, t.zScaffali[0] - 1 + alzataLampada)
    check near(t.centroLampada.z, f.centroLampada.z)   # la testata non la sposta

suite "falegnami, versione 2 (16 novembre)":
  let v = falegnamiV2()
  let m = modello(v)
  test "le misure scritte sul PDF":
    check near(v.larghezza, 234.8) and near(v.altezza, 317.6)
    check near(v.muro.altezza, 319.1) and controlli(v, m).allIt("alto 317.6" notin it)
    let pezzi = v.pezziFronte
    check pezzi.len == 3
    check near(pezzi[0][1].h, 118) and near(pezzi[1][1].h, 97.8) and near(pezzi[2][1].h, 101.8)
    # in basso: bordo 12, spazi 4
    check near(v.margine, 12) and near(v.spazioBasso, 4) and near(v.aperturaGradini, 30)
    check near(v.spazioCassetti, 4)
    # nicchia 15 / 167.8 / 52, da 132 a 254
    check near(v.nicchiaX, 15) and near(v.larghezza - v.nicchiaX - v.nicchiaL, 52)
    check near(v.nicchiaZ, 132) and near(v.nicchiaZ + v.nicchiaH, 254)
    # ribalte 6 sotto la cima, cima a filo delle scatole
    check near(v.zRibalte + v.ribaltaH, v.altezza - 6)
    check abs(v.fondoVani + v.vanoH - (v.zRibalte + v.ribaltaH)) < 0.15   # 311.5 e 311.6
    # il fondo e il cielo delle scatole, dentro, a filo dell'apertura
    check near(v.fondoVani + v.sMel, v.zRibalte + v.sormonto)
    check near(v.fondoVani + v.vanoH - v.sMel, v.zRibalte + v.ribaltaH - v.sormonto)
    # libreria: la L con il braccio basso a 58 dal fondo, scaffali a passo 30.7
    check near(v.pianoComodino - v.hBassi, 58 + 1.8) and near(v.schienale, 40)
    check abs(v.zScaffali[0] - v.pianoComodino - 31.4) < 0.1
    check near(v.cieloNicchia - (v.nicchiaZ + v.nicchiaH), 6.3)
  test "libreria: pannello colonna e frontale del gavone nello stesso piano, fino al cassone":
    let c = m.find("pannello colonna")
    let g = m.find("frontale gavone")
    check near(c.pos.x, v.sMulti + v.interno) and near(g.pos.x, c.pos.x)
    check near(g.pos.z + g.size.z, v.pianoComodino) and near(c.size.z, v.hLibreria)
    check near(g.size.y + c.size.y, v.prof)   # insieme larghi 77.5
    check near(v.raggioNicchia, 9)
  test "cassone e libreria alti uguali, 155.7 dentro":
    check near(v.cieloNicchia + v.sMulti, v.hBassi + v.hLibreria)
    check near(v.fondoVani - v.rialzoVani, v.cieloNicchia + v.sMulti)
  test "la v1 resta com'era":
    check near(falegnami().altezza, 319.6) and near(falegnami().fondoVani, 259)
  test "presa sul pilastro: la scatola da mobile sta nell'aria dietro il fianco":
    let p = falegnamiV2().conPresaPilastro
    check near(p.ariaDietroFianco, 7)
    # 4.5 di scatola: 1.8 nel fianco, 2.7 nell'aria, restano 4.3 fino alla risega
    check p.ariaDietroFianco - (profScatolaMobile - p.sMulti) > 4
    let m = modello(p)
    var placche = 0
    for q in m.parts:
      if q.name.startsWith("presa: placca"):
        inc placche
        check near(q.y1, p.yMobili + p.profLibreria - p.sMulti)   # sulla faccia del fianco dietro
    check placche == 1
  test "bordo libreria: testata larga fino al muro, bordi solo nel vano":
    let v0 = falegnamiV2()
    let b = v0.conBordoLibreria
    let m = modello(b)
    let xp = b.xLibreria - b.sMulti      # il piano della testata
    let zt = b.pianoComodino - b.sMulti
    var fianchiSopra = 0
    for q in m.parts:
      if q.name == "frontale gavone":
        check near(q.pos.y, b.yMobili) and near(q.y1, b.profondita) and near(q.z1, zt)
        check q.venatura == venVerticale
      if q.name in ["piano comodino", "cielo libreria"]: check near(q.pos.x, xp)
      if q.name == "fianco libreria" and near(q.pos.x, xp):
        inc fianchiSopra
        check near(q.pos.z, zt)
      if q.name == "pannello colonna": check near(q.pos.z, zt)
    check fianchiSopra == 2
  test "v2: i pannelli interni in piedi hanno la venatura verticale":
    for f in [falegnamiV2(), falegnamiV2().conBordoLibreria]:
      for q in modello(f).parts:
        if q.name in ["frontale gavone", "pannello colonna", "fianco libreria", "schiena libreria",
                      "fianco cassone"]:
          check q.verso == venVerticale

import ../src/cadero/tolomeo
suite "la Tolomeo Micro da parete (misure Artemide)":
  test "tutta estesa torna con gli ingombri ufficiali (73 × 74)":
    # in lunghezza: bracci in orizzontale, testa dritta avanti
    check abs(Posa(basso: 90, alto: 0, testa: 0).estensione.lunghezza - estesaLunghezza) < 1
    # in altezza: bracci in verticale, testa dritta avanti (dal fondo del disco)
    check abs(Posa(basso: 0, alto: 90, testa: 0).estensione.altezza - estesaAltezza) < 1
  test "i colori: sei della pagina ufficiale (con il codice), cinque Matte":
    check coloriTolomeo.countIt(not it.matte and it.codice.len > 0) == 6
    check coloriTolomeo.countIt(it.matte) == 5
  test "trascinando, la bocca va dove si vuole (se ci arriva)":
    let p = posaLettura().versoBocca(40, 20)
    check abs(p.bocca.u - 40) < 0.01 and abs(p.bocca.v - 20) < 0.01
    # troppo lontano: i bracci si stendono verso il punto, senza superare i limiti
    let q = posaLettura().versoBocca(200, 0)
    check q.basso <= limiteBasso.max and q.bocca.u < estesaLunghezza
  test "girando verso il muro di fondo il braccio si ferma prima di toccarlo":
    let p = Posa(gira: -40, basso: 40, alto: 0, testa: 30).conMuro(7)
    for (q, aria) in [(p.gomito, 1.0), (p.snodo, 1.5), (p.bocca, boccaRiflettore / 2)]:
      check (q.u - pernoFuori) * sin(degToRad(-p.gira)) <= 7 - aria + 1e-6

import ../src/cadero/minibox
suite "la Minibox da parete (Stilnovo)":
  test "con la testa dritta torna con il disegno ufficiale (Ø 103, 138 dal muro, 150 di altezza)":
    let i = PosaMinibox(attaccata: true).ingombro
    check abs(i.larghezza - diametroTesta) < 0.01
    check abs(i.profondita - profonditaMinibox) < 0.01
    check abs(i.altezza - altezzaMinibox) < 0.01
  test "le cinque finiture lucide, con il codice":
    check coloriMinibox.len == 5
    check coloriMinibox.allIt("927" in it.ufficiale)
  test "girando, la testa guarda il punto e la cupola resta sul magnete":
    let c = centroAttaccata()
    let p = posaMinibox().guarda((c.x + 10, c.y - 5, c.z - 10))
    check p.attaccata and p.centroTesta == c
    check abs(p.gira - 45) < 0.01
    check p.inclina <= limiteInclina.max
  test "staccata non va oltre il cavo, né nel muro né dentro il corpo":
    let lontano = posaMinibox().staccata((200.0, -100.0, 0.0), 7)
    check not lontano.attaccata
    check abs((lontano.centro - uscitaCavo()).lungo - cavoLungo) < 1e-6
    check posaMinibox().staccata((5.0, 0.0, 30.0), 7).centro.z <= 7 - raggioTesta
    let c = posaMinibox().staccata((6.0, 0.0, 0.0), 7).centro
    check c.x >= profonditaCorpo + raggioTesta or abs(c.y) >= altezzaCorpo / 2 + raggioTesta or
          abs(c.z) >= larghezzaCorpo / 2 + raggioTesta
  test "lasciata vicino al suo posto, il magnete la riprende":
    let c = centroAttaccata()
    check posaMinibox().staccata((c.x + 1, c.y + 2, c.z), 7).riaggancia.attaccata
    check not posaMinibox().staccata((c.x + 20, c.y, c.z), 7).riaggancia.attaccata
