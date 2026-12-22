## La Minibox da parete (Stilnovo, design Gae Aulenti e Piero Castiglioni, 1981):
## un corpo stretto e alto fissato al muro, in verticale, e una testa tonda, l'"occhio
## luminoso", attaccata con un magnete sulla faccia davanti del corpo e collegata al
## corpo con un cavo (come una torcia da minatore).
##
## Fonte: stilnovo.com, "Minibox Parete" (codici 9275-9279, M = 2700 K), con il disegno
## quotato ufficiale (in mm): corpo 45 × 121 di altezza, 78 dal muro; testa con il
## diffusore Ø 103 a 138 dal muro; 150 di altezza in tutto (la testa scende sotto il
## corpo). powerLED 10 W, 545 lm, 3000 o 2700 K, dimmer a taglio di fase, IP20. Cinque
## finiture lucide. Il resto (la sfera dietro la testa, dove esce il cavo) è `rilevato`
## in scala dal disegno.
##
## Due movimenti (Pietro, 22 dicembre): presa vicino al bordo da cui esce la luce, la
## testa gira (rotola sul magnete: il dietro è una cupola, il centro resta fermo); presa
## vicino al cavo, la testa si stacca e si porta dove si vuole, fin dove arriva il cavo.
##
## Riferimento della lampada: origine sul muro (la faccia della striscia) all'altezza
## del centro del corpo; `x` va via dal muro, `y` in su, `z` di lato (+z verso il muro
## di fondo, come per la Tolomeo).

import std/math

type
  ColoreMinibox* = object
    nome*: string        ## come lo diciamo noi
    ufficiale*: string   ## il nome nelle schede
    hex*: int            ## il colore nel visore (stimato dalle foto)

const coloriMinibox* = [
  ColoreMinibox(nome: "Bianco", ufficiale: "Polished White 9016 · 9275", hex: 0xf3f1ec),
  ColoreMinibox(nome: "Nero", ufficiale: "Polished Black 9005 · 9276", hex: 0x18191b),
  ColoreMinibox(nome: "Toffee", ufficiale: "Polished Toffee 1001 · 9277", hex: 0xc6a874),
  ColoreMinibox(nome: "Verde", ufficiale: "Polished Green 6002 · 9278", hex: 0x2e8a3a),
  ColoreMinibox(nome: "Rosso", ufficiale: "Polished Red 3000 · 9279", hex: 0xb8231f)]

const
  # --- dal disegno ufficiale (stilnovo.com) ---
  larghezzaCorpo* = 4.5
  altezzaCorpo* = 12.1
  profonditaCorpo* = 7.8        ## dal muro alla faccia davanti del corpo
  diametroTesta* = 10.3         ## il disco del diffusore, Ø
  profonditaMinibox* = 13.8     ## dal muro al davanti del diffusore
  altezzaMinibox* = 15.0        ## dal sopra del corpo al fondo del disco
  # --- rilevate in scala dal disegno ---
  raggioTesta* = diametroTesta / 2
  raggioSfera* = 2.9            ## rilevato: la sfera dietro il disco, sul magnete
  spessoreDisco* = 0.5          ## rilevato
  uscitaCavoX* = 5.3            ## rilevato: dove il cavo esce sopra il corpo, dal muro
  # --- derivate ---
  avantiTesta* = profonditaMinibox - profonditaCorpo - raggioSfera  ## dal centro della sfera al davanti del disco
  sottoTesta* = altezzaMinibox - altezzaCorpo - raggioTesta  ## il centro della testa, sopra il fondo del corpo (con il segno meno: sotto)
  # --- ipotesi ---
  cavoLungo* = 90.0             ## ipotesi: quanto cavo esce dal corpo con la testa staccata (arriva al materasso)
  agganciaEntro* = 5.0          ## lasciata più vicina di così al suo posto, il magnete la riprende

type
  Punto3* = tuple[x, y, z: float]

  PosaMinibox* = object
    ## Come sta la testa: attaccata sul corpo o staccata (con il centro della cupola dove
    ## si vuole), e dove guarda la luce (gradi).
    attaccata*: bool
    centro*: Punto3   ## il centro della cupola, quando è staccata
    gira*: float      ## attorno alla verticale: 0 = via dal muro, + verso il letto (−z)
    inclina*: float   ## sotto l'orizzontale: 0 = dritta, 90 = in giù

  LimiteMinibox* = tuple[min, max: float]

const
  limiteInclina*: LimiteMinibox = (-60.0, 60.0)        ## attaccata: oltre, il disco tocca il corpo
  limiteGiraMinibox*: LimiteMinibox = (-70.0, 70.0)
  limiteInclinaStaccata*: LimiteMinibox = (-90.0, 90.0)

proc dentro(x: float; l: LimiteMinibox): float = clamp(x, l.min, l.max)

proc `+`*(a, b: Punto3): Punto3 = (a.x + b.x, a.y + b.y, a.z + b.z)
proc `-`*(a, b: Punto3): Punto3 = (a.x - b.x, a.y - b.y, a.z - b.z)
proc `*`*(a: Punto3; s: float): Punto3 = (a.x * s, a.y * s, a.z * s)
proc lungo*(a: Punto3): float = sqrt(a.x * a.x + a.y * a.y + a.z * a.z)

proc centroAttaccata*(): Punto3 =
  ## la testa attaccata: la sfera sul magnete della faccia davanti, in basso (il disco
  ## scende sotto il corpo, come nel disegno)
  (profonditaCorpo + raggioSfera, -altezzaCorpo / 2 - sottoTesta, 0.0)

proc uscitaCavo*(): Punto3 =
  ## dove il cavo esce dal corpo: sopra (Pietro, e il disegno)
  (uscitaCavoX, altezzaCorpo / 2, 0.0)

proc posaMinibox*(): PosaMinibox =
  ## la posa di partenza: attaccata, la luce un po' in giù verso il letto
  PosaMinibox(attaccata: true, centro: centroAttaccata(), gira: 0, inclina: 35)

proc centroTesta*(p: PosaMinibox): Punto3 =
  if p.attaccata: centroAttaccata() else: p.centro

proc direzione*(p: PosaMinibox): Punto3 =
  ## dove guarda la luce (lunghezza 1)
  let (g, i) = (degToRad(p.gira), degToRad(p.inclina))
  (cos(i) * cos(g), -sin(i), -cos(i) * sin(g))

proc diffusore*(p: PosaMinibox): Punto3 =
  ## il centro del diffusore, da dove esce la luce
  p.centroTesta + p.direzione * avantiTesta

proc suTesta*(p: PosaMinibox): Punto3 =
  ## il "su" della testa (perpendicolare alla luce, lunghezza 1)
  let (g, i) = (degToRad(p.gira), degToRad(p.inclina))
  (sin(i) * cos(g), cos(i), -sin(i) * sin(g))

proc retroTesta*(p: PosaMinibox): Punto3 =
  ## dove il cavo entra nella testa: sulla sfera, in alto dietro (a 45°)
  p.centroTesta + (p.suTesta - p.direzione) * (raggioSfera * sqrt(0.5))

proc ingombro*(p: PosaMinibox): tuple[larghezza, profondita, altezza: float] =
  ## fin dove arriva la lampada (testa attaccata): di lato, dal muro, in altezza
  let c = p.centroTesta
  let d = p.direzione
  proc fin(ce, de: float): float =
    ## fin dove arriva la testa lungo un asse (ce, de: centro e direzione su quell'asse):
    ## il bordo del disco, o la sfera
    let bordo = raggioTesta * sqrt(max(0.0, 1 - de * de))
    max([ce + de * avantiTesta + bordo, ce + de * (avantiTesta - spessoreDisco) + bordo,
         ce + raggioSfera])
  let zmax = max(larghezzaCorpo / 2, fin(c.z, d.z))
  let zmin = min(-larghezzaCorpo / 2, -fin(-c.z, -d.z))
  let ymax = max(altezzaCorpo / 2, fin(c.y, d.y))
  let ymin = min(-altezzaCorpo / 2, -fin(-c.y, -d.y))
  (zmax - zmin, max(profonditaCorpo, fin(c.x, d.x)), ymax - ymin)

proc guarda*(p: PosaMinibox; punto: Punto3): PosaMinibox =
  ## la testa gira verso un punto (la presa vicino al diffusore): rotola sulla cupola
  result = p
  let d = punto - p.centroTesta
  if d.lungo < 1: return
  result.gira = radToDeg(arctan2(-d.z, d.x))
  if p.attaccata: result.gira = result.gira.dentro(limiteGiraMinibox)
  let lim = if p.attaccata: limiteInclina else: limiteInclinaStaccata
  result.inclina = radToDeg(arctan2(-d.y, hypot(d.x, d.z))).dentro(lim)

proc staccata*(p: PosaMinibox; centro: Punto3; dMuro: float): PosaMinibox =
  ## La testa staccata con il centro in `centro`, ma dove può stare: non nel muro
  ## (né quello della striscia né quello di fondo, a `dMuro`), non dentro il corpo, e
  ## non più lontana dall'uscita del cavo della sua lunghezza.
  result = p
  result.attaccata = false
  var c = centro
  c.x = max(c.x, raggioTesta)
  c.z = min(c.z, dMuro - raggioTesta)
  # dentro il corpo (allargato del raggio): esce dal lato più vicino
  let (mx, my, mz) = (profonditaCorpo + raggioTesta, altezzaCorpo / 2 + raggioTesta,
                      larghezzaCorpo / 2 + raggioTesta)
  if c.x < mx and abs(c.y) < my and abs(c.z) < mz:
    let fuori = [mx - c.x, my - abs(c.y), mz - abs(c.z)]
    # verso il muro di fondo si esce di lato solo se c'è posto
    let latoOk = c.z < 0 or mz <= dMuro - raggioTesta
    if fuori[0] <= fuori[1] and (fuori[0] <= fuori[2] or not latoOk): c.x = mx
    elif fuori[1] <= fuori[2] or not latoOk: c.y = (if c.y < 0: -my else: my)
    else: c.z = (if c.z < 0: -mz else: mz)
  let u = uscitaCavo()
  let v = c - u
  if v.lungo > cavoLungo: c = u + v * (cavoLungo / v.lungo)
  result.centro = c
  result.inclina = result.inclina.dentro(limiteInclinaStaccata)

proc riaggancia*(p: PosaMinibox): PosaMinibox =
  ## lasciata vicino al suo posto sul corpo, il magnete la riprende
  result = p
  if not p.attaccata and (p.centro - centroAttaccata()).lungo < agganciaEntro:
    result.attaccata = true
    result.centro = centroAttaccata()
    result.inclina = result.inclina.dentro(limiteInclina)
    result.gira = result.gira.dentro(limiteGiraMinibox)

proc cavoTeso*(p: PosaMinibox): float =
  ## quanto è lontana la testa dall'uscita del cavo (al massimo `cavoLungo`)
  (p.retroTesta - uscitaCavo()).lungo
