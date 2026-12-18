## La Tolomeo Micro da parete (Artemide, design Michele De Lucchi e Giancarlo Fassina):
## le misure e i colori del sito ufficiale e il braccio articolato.
##
## Fonte: artemide.com, "Tolomeo Micro Wall" (codici A010900, A010950, A010960,
## A010910, A010930, 0010920A; supporto a parete A025150), scheda aggiornata a febbraio
## 2025. Le misure ufficiali sono solo quelle d'ingombro: lunghezza 49 (fino a 73
## esteso), altezza 41 (fino a 74 esteso), disco a muro Ø 9.8. Le lunghezze dei due
## bracci e la testa non sono scritte: sono `ipotesi` prese in scala dalla foto
## ufficiale (il disco Ø 9.8 fa da righello) e scelte perché tornino gli ingombri
## ufficiali (vedi i test).
##
## Il braccio sta in un piano verticale che gira attorno al perno del supporto.
## In quel piano `u` va via dal muro e `v` in su, con l'origine al centro del disco.
## Gli angoli sono in gradi e assoluti (non relativi al pezzo prima): così un
## cursore muove un pezzo solo e il resto non si sposta.

import std/math

type
  ColoreTolomeo* = object
    nome*: string        ## come lo diciamo noi
    ufficiale*: string   ## il nome sul sito Artemide
    codice*: string      ## il codice del corpo lampada ("" se non c'è per la parete)
    hex*: int            ## il colore nel visore (stimato dalle foto: il sito non lo dà)
    metallo*, ruvido*: float  ## per il materiale del visore (anodizzato, lucido, opaco)
    matte*: bool         ## dell'edizione speciale Color Matte

const coloriTolomeo* = [
  # le sei finiture della pagina ufficiale della versione da parete
  ColoreTolomeo(nome: "Alluminio", ufficiale: "Aluminium", codice: "A010900",
                hex: 0xc9cdd2, metallo: 0.55, ruvido: 0.32),
  ColoreTolomeo(nome: "Nero", ufficiale: "Black", codice: "A010930",
                hex: 0x1e1f22, metallo: 0.25, ruvido: 0.45),
  ColoreTolomeo(nome: "Bianco lucido", ufficiale: "Glossy white", codice: "0010920A",
                hex: 0xf4f3ef, metallo: 0.0, ruvido: 0.15),
  ColoreTolomeo(nome: "Blu", ufficiale: "Metal blue (anodized)", codice: "A010950",
                hex: 0x2b5aa6, metallo: 0.45, ruvido: 0.3),
  ColoreTolomeo(nome: "Arancio", ufficiale: "Metal orange (anodized)", codice: "A010960",
                hex: 0xe2771e, metallo: 0.45, ruvido: 0.3),
  ColoreTolomeo(nome: "Rosso", ufficiale: "Metal red (anodized)", codice: "A010910",
                hex: 0xb5262c, metallo: 0.45, ruvido: 0.3),
  # l'edizione speciale Color Matte (Artemide con Danese Milano, 2025): verniciata
  # opaca; Artemide la mostra nelle versioni da tavolo, a parete non è confermata
  ColoreTolomeo(nome: "Giallo", ufficiale: "Color Matte giallo", hex: 0xf0b724,
                metallo: 0.0, ruvido: 0.85, matte: true),
  ColoreTolomeo(nome: "Verde", ufficiale: "Color Matte verde", hex: 0x3f7a3a,
                metallo: 0.0, ruvido: 0.85, matte: true),
  ColoreTolomeo(nome: "Lavanda", ufficiale: "Color Matte lavanda", hex: 0xb9a6dc,
                metallo: 0.0, ruvido: 0.85, matte: true),
  ColoreTolomeo(nome: "Azzurro", ufficiale: "Color Matte azzurro", hex: 0x6fa3c9,
                metallo: 0.0, ruvido: 0.85, matte: true),
  ColoreTolomeo(nome: "Blu matte", ufficiale: "Color Matte blu", hex: 0x2347a8,
                metallo: 0.0, ruvido: 0.85, matte: true)]

const
  # --- ufficiali (artemide.com) ---
  lunghezzaTolomeo* = 49.0      ## ingombro in lunghezza, a riposo
  altezzaTolomeo* = 41.0        ## ingombro in altezza, a riposo
  estesaLunghezza* = 73.0       ## "max extension length"
  estesaAltezza* = 74.0         ## "max extension height"
  discoTolomeo* = 9.8           ## il disco del supporto a parete, Ø
  # --- ipotesi (in scala dalla foto ufficiale, tornano con gli ingombri) ---
  braccioBasso* = 32.0          ## ipotesi: dal perno del supporto al gomito
  braccioAlto* = 30.0           ## ipotesi: dal gomito allo snodo della testa
  codaBraccio* = 5.0            ## ipotesi: il braccio alto sporge dietro il gomito (le molle)
  pernoFuori* = 3.0             ## ipotesi: il perno del supporto, quanto sta fuori dal muro
  pernoSopra* = 7.0             ## ipotesi: e quanto sta sopra il centro del disco
  testaAvanti* = 8.0            ## ipotesi: dallo snodo alla bocca del riflettore, lungo l'asse
  boccaRiflettore* = 11.0       ## ipotesi: Ø della bocca del riflettore
  altezzaRiflettore* = 9.0      ## ipotesi: dal fondo del riflettore alla bocca

type
  Posa* = object
    ## Come è messa la lampada (gradi).
    gira*: float     ## il braccio attorno al perno: 0 = dritto via dal muro, ± di lato
    basso*: float    ## il braccio basso dalla verticale: 0 = dritto in su, 90 = orizzontale
    alto*: float     ## il braccio alto dall'orizzontale: + in su, − in giù
    testa*: float    ## il riflettore sotto l'orizzontale: 0 = dritto avanti, 90 = in giù
    giraTesta*: float  ## il riflettore attorno alla verticale, rispetto al braccio

  Limite* = tuple[min, max: float]

const
  limiteGira*: Limite = (-90.0, 90.0)    ## oltre andrebbe nel muro
  limiteBasso*: Limite = (-10.0, 90.0)   ## ipotesi: un po' verso il muro, fino in orizzontale
  limiteAlto*: Limite = (-75.0, 85.0)    ## ipotesi
  limiteTesta*: Limite = (-60.0, 120.0)  ## ipotesi: la testa gira quasi tutta
  limiteGiraTesta*: Limite = (-90.0, 90.0)

proc posaLettura*(): Posa =
  ## La posa di partenza: braccio basso un po' inclinato (come nella foto ufficiale),
  ## braccio alto un po' in giù, la testa verso il basso (per leggere a letto).
  Posa(gira: 0, basso: 20, alto: -20, testa: 55, giraTesta: 0)

proc dentro*(x: float; l: Limite): float = clamp(x, l.min, l.max)

proc limitata*(p: Posa): Posa =
  ## la posa con ogni angolo dentro i suoi limiti
  Posa(gira: p.gira.dentro(limiteGira), basso: p.basso.dentro(limiteBasso),
       alto: p.alto.dentro(limiteAlto), testa: p.testa.dentro(limiteTesta),
       giraTesta: p.giraTesta.dentro(limiteGiraTesta))

type Punto2* = tuple[u, v: float]

proc perno*(): Punto2 = (pernoFuori, pernoSopra)

proc gomito*(p: Posa): Punto2 =
  let a = degToRad(p.basso)
  (pernoFuori + braccioBasso * sin(a), pernoSopra + braccioBasso * cos(a))

proc snodo*(p: Posa): Punto2 =
  ## lo snodo della testa, in fondo al braccio alto
  let g = p.gomito
  let b = degToRad(p.alto)
  (g.u + braccioAlto * cos(b), g.v + braccioAlto * sin(b))

proc bocca*(p: Posa): Punto2 =
  ## il centro della bocca del riflettore (con la testa non girata di lato)
  let s = p.snodo
  let t = degToRad(p.testa)
  (s.u + testaAvanti * cos(t), s.v - testaAvanti * sin(t))

proc versoSnodo*(p: Posa; u, v: float): Posa =
  ## La posa con lo snodo della testa il più vicino possibile al punto (u, v) del
  ## piano del braccio: i due bracci come un compasso (gomito in alto). La testa
  ## resta inclinata come prima. Se il punto è troppo lontano o troppo vicino, ci
  ## si ferma al bordo di dove arriva.
  result = p
  let (du, dv) = (u - pernoFuori, v - pernoSopra)
  let d = clamp(hypot(du, dv), abs(braccioBasso - braccioAlto) + 1.0,
                braccioBasso + braccioAlto - 0.2)
  let fi = arctan2(dv, du)                       # dal perno verso il punto
  let alfa = arccos(clamp((braccioBasso ^ 2 + d ^ 2 - braccioAlto ^ 2) /
                          (2 * braccioBasso * d), -1.0, 1.0))
  let th1 = fi + alfa                            # il braccio basso, dall'orizzontale
  result.basso = 90 - radToDeg(th1)
  result.basso = result.basso.dentro(limiteBasso)
  let g = result.gomito
  # il braccio alto punta al punto voluto (fin dove arriva)
  let pu = pernoFuori + d * cos(fi)
  let pv = pernoSopra + d * sin(fi)
  result.alto = radToDeg(arctan2(pv - g.v, pu - g.u)).dentro(limiteAlto)

proc versoBocca*(p: Posa; u, v: float): Posa =
  ## come `versoSnodo`, ma il punto è la bocca del riflettore (quello che si trascina)
  let t = degToRad(p.testa)
  p.versoSnodo(u - testaAvanti * cos(t), v + testaAvanti * sin(t))

proc estensione*(p: Posa): tuple[lunghezza, altezza: float] =
  ## Fin dove arriva la lampada in questa posa, misurata come sul sito: in
  ## lunghezza dal muro alla parte più lontana, in altezza dal fondo del disco alla
  ## parte più alta (punti principali: gomito, snodo, bocca).
  var umax = pernoFuori
  var vmax = pernoSopra
  for q in [p.gomito, p.snodo, p.bocca]:
    umax = max(umax, q.u)
    vmax = max(vmax, q.v)
  (umax, vmax + discoTolomeo / 2)

proc conMuro*(p: Posa; dMuro: float): Posa =
  ## La lampada sta su una striscia vicina al muro di fondo (a `dMuro` dal centro del
  ## disco, verso le `gira` negative): il braccio può girare verso il muro solo finché
  ## nessun pezzo lo tocca (1 cm di aria, mezza bocca per il riflettore).
  result = p
  if p.gira >= 0: return
  var minimo = -90.0
  for (q, aria) in [(p.gomito, 1.0), (p.snodo, 1.5), (p.bocca, boccaRiflettore / 2)]:
    let l = q.u - pernoFuori
    if l > 0:
      minimo = max(minimo, -radToDeg(arcsin(clamp((dMuro - aria) / l, 0.0, 1.0))))
  result.gira = max(p.gira, minimo)
