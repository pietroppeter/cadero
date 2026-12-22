## La Minibox da parete (Stilnovo, design Gae Aulenti e Piero Castiglioni, 1981):
## un corpo stretto e alto fissato al muro, in verticale, e una testa tonda, l'"occhio
## luminoso", attaccata con un magnete sulla faccia davanti del corpo e collegata al
## corpo con un cavo (come una torcia da minatore).
##
## Fonte: le schede dei rivenditori della versione da parete (archiproducts, arteluce,
## lightshopping, progettiinluce, crotti; il sito stilnovo.com da qui non si apre):
## altezza 15, profondità 13.8, diffusore Ø 10.3 (Ø 10 per arteluce); crotti dà anche
## 7.8; la versione da tavolo è larga 4.5. Corpo in metallo, testa orientabile con
## aggancio magnetico, LED 8.5-10 W, cinque finiture lucide (bianco, nero, caffè,
## verde, rosso). I codici delle finiture non ci sono. Come si dividono le misure tra
## corpo e testa non è scritto: sono `ipotesi` (vedi i test).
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
  ColoreMinibox(nome: "Bianco", ufficiale: "Glossy white", hex: 0xf3f1ec),
  ColoreMinibox(nome: "Nero", ufficiale: "Glossy black", hex: 0x18191b),
  ColoreMinibox(nome: "Caffè", ufficiale: "Coffee", hex: 0x5a3e2e),
  ColoreMinibox(nome: "Verde", ufficiale: "Green", hex: 0x2f5e45),
  ColoreMinibox(nome: "Rosso", ufficiale: "Red", hex: 0xb3262a)]

const
  # --- dalle schede (versione da parete) ---
  diametroTesta* = 10.3         ## il diffusore, Ø
  profonditaMinibox* = 13.8     ## dal muro alla testa
  altezzaMinibox* = 15.0        ## il corpo, in verticale
  # --- ipotesi (tornano con le schede) ---
  profonditaCorpo* = 7.8        ## ipotesi: la misura 7.8 di crotti, il corpo dal muro
  larghezzaCorpo* = 4.5         ## ipotesi: come la versione da tavolo
  altezzaCorpo* = altezzaMinibox
  raggioTesta* = diametroTesta / 2   ## il dietro della testa è una mezza sfera
  avantiTesta* = profonditaMinibox - profonditaCorpo - raggioTesta  ## dal centro al diffusore
  sopraTesta* = 2.0             ## ipotesi: il centro della testa, sopra il centro del corpo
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
  limiteInclina*: LimiteMinibox = (-75.0, 75.0)        ## attaccata: oltre, il bordo tocca il corpo
  limiteGiraMinibox*: LimiteMinibox = (-75.0, 75.0)
  limiteInclinaStaccata*: LimiteMinibox = (-90.0, 90.0)

proc dentro(x: float; l: LimiteMinibox): float = clamp(x, l.min, l.max)

proc `+`*(a, b: Punto3): Punto3 = (a.x + b.x, a.y + b.y, a.z + b.z)
proc `-`*(a, b: Punto3): Punto3 = (a.x - b.x, a.y - b.y, a.z - b.z)
proc `*`*(a: Punto3; s: float): Punto3 = (a.x * s, a.y * s, a.z * s)
proc lungo*(a: Punto3): float = sqrt(a.x * a.x + a.y * a.y + a.z * a.z)

proc centroAttaccata*(): Punto3 =
  ## la testa attaccata: la cupola appoggiata sulla faccia davanti del corpo, un po' in alto
  (profonditaCorpo + raggioTesta, sopraTesta, 0.0)

proc uscitaCavo*(): Punto3 =
  ## dove il cavo esce dal corpo: sopra (Pietro), verso il davanti
  (profonditaCorpo - 2.0, altezzaCorpo / 2, 0.0)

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
  ## dove il cavo entra nella testa: sul dietro della cupola, in alto (a 45°)
  p.centroTesta + (p.suTesta - p.direzione) * (raggioTesta * sqrt(0.5))

proc ingombro*(p: PosaMinibox): tuple[larghezza, profondita, altezza: float] =
  ## fin dove arriva la lampada (testa attaccata): di lato, dal muro, in altezza
  let c = p.centroTesta
  let d = p.direzione
  proc fin(ce, de: float): float =
    ## fin dove arriva la testa lungo un asse (ce, de: centro e direzione su quell'asse):
    ## il bordo del diffusore, o la cupola se dietro guarda da quella parte
    result = max(ce, ce + de * avantiTesta) + raggioTesta * sqrt(max(0.0, 1 - de * de))
    if de <= 0: result = max(result, ce + raggioTesta)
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
