## La Minibox da parete (Stilnovo, design Gae Aulenti e Piero Castiglioni, 1981):
## un corpo a scatola fissato al muro e una testa, l'"occhio luminoso", che ci sta
## sopra con un magnete e si collega al corpo con un cavo (come una torcia da minatore).
##
## Fonte: le schede dei rivenditori della versione da parete (archiproducts, agof,
## lumens; il sito stilnovo.com da qui non si apre): ingombro 10.3 × 13.8 × 15 cm,
## corpo in metallo, testa orientabile con aggancio magnetico, LED 8.5-10 W, cinque
## finiture lucide (bianco, nero, caffè, verde, rosso). I codici delle finiture non
## ci sono. Le misure del corpo e della testa non sono scritte: sono `ipotesi` scelte
## perché tornino gli ingombri (vedi i test).
##
## Due movimenti (Pietro, 22 dicembre): presa vicino al bordo da cui esce la luce, la
## testa gira (rotola sul magnete, il punto d'appoggio resta quello); presa vicino al
## cavo, la testa si stacca e si porta dove si vuole, fin dove arriva il cavo.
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
  # --- dalle schede (ingombro della versione da parete) ---
  larghezzaMinibox* = 10.3      ## di lato
  profonditaMinibox* = 13.8     ## dal muro in fuori
  altezzaMinibox* = 15.0        ## dal fondo del corpo al sopra della testa
  # --- ipotesi (tornano con l'ingombro) ---
  altezzaCorpo* = 10.0          ## ipotesi: il corpo, la scatola
  raggioTesta* = 2.5            ## ipotesi: la testa è un cilindro Ø 5 con il dietro a cupola
  avantiTesta* = 2.5            ## ipotesi: dal centro della cupola al diffusore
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
  limiteInclina*: LimiteMinibox = (-80.0, 60.0)        ## attaccata: oltre, il diffusore tocca il corpo
  limiteInclinaStaccata*: LimiteMinibox = (-90.0, 90.0)

proc dentro(x: float; l: LimiteMinibox): float = clamp(x, l.min, l.max)

proc `+`*(a, b: Punto3): Punto3 = (a.x + b.x, a.y + b.y, a.z + b.z)
proc `-`*(a, b: Punto3): Punto3 = (a.x - b.x, a.y - b.y, a.z - b.z)
proc `*`*(a: Punto3; s: float): Punto3 = (a.x * s, a.y * s, a.z * s)
proc lungo*(a: Punto3): float = sqrt(a.x * a.x + a.y * a.y + a.z * a.z)

proc centroAttaccata*(): Punto3 =
  ## la testa attaccata: la cupola appoggiata sul sopra del corpo, verso il davanti,
  ## così che con la luce dritta il diffusore arriva a filo dell'ingombro
  (profonditaMinibox - avantiTesta, altezzaCorpo / 2 + raggioTesta, 0.0)

proc uscitaCavo*(): Punto3 =
  ## dove il cavo esce dal corpo: sul sopra, verso il muro
  (2.5, altezzaCorpo / 2, 0.0)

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

proc retroTesta*(p: PosaMinibox): Punto3 =
  ## il dietro della cupola, dove entra il cavo
  p.centroTesta - p.direzione * raggioTesta

proc ingombro*(p: PosaMinibox): tuple[larghezza, profondita, altezza: float] =
  ## fin dove arriva la lampada (testa attaccata): di lato, dal muro, dal fondo del corpo
  let c = p.centroTesta
  let d = p.direzione
  var (zmax, xmax, ymax) = (larghezzaMinibox / 2, profonditaMinibox, altezzaCorpo / 2)
  # la cupola e il bordo del diffusore (un cerchio di raggio `raggioTesta`)
  xmax = max(xmax, c.x + raggioTesta)
  ymax = max(ymax, c.y + raggioTesta)
  let f = c + d * avantiTesta
  let r = raggioTesta * sqrt(max(0.0, 1 - d.x * d.x))   # quanto il bordo sporge in x
  xmax = max(xmax, f.x + r)
  ymax = max(ymax, f.y + raggioTesta * sqrt(max(0.0, 1 - d.y * d.y)))
  (2 * zmax, xmax, ymax + altezzaCorpo / 2)

proc guarda*(p: PosaMinibox; punto: Punto3): PosaMinibox =
  ## la testa gira verso un punto (la presa vicino al diffusore): rotola sulla cupola
  result = p
  let d = punto - p.centroTesta
  if d.lungo < 1: return
  result.gira = radToDeg(arctan2(-d.z, d.x))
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
  let (mx, my, mz) = (profonditaMinibox + raggioTesta, altezzaCorpo / 2 + raggioTesta,
                      larghezzaMinibox / 2 + raggioTesta)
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

proc cavoTeso*(p: PosaMinibox): float =
  ## quanto è lontana la testa dall'uscita del cavo (al massimo `cavoLungo`)
  (p.retroTesta - uscitaCavo()).lungo
