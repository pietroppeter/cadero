## Il visore 3D (-> docs/visore3d.html): il modello dei falegnami
## (`models/falegnami.nim`), versione 2 (il PDF del 16 novembre, `falegnamiV2`, il
## punto di partenza) o versione 1 (pulsante "v1": le tavole del 3 novembre),
## con le quattro modifiche proposte da accendere una
## per una: tavolino (il pannellino estraibile), testata alta, risega stretta,
## vani alti. Una pagina
## nimib con un solo blocco di codice Nim compilato in JavaScript (`nbJsFromCode`).
##
## Si parte (Pietro, 7 novembre) con 3 orizzontali, testata alta, vani alti, pannello
## a L, nicchia e lampada accesi; la tavola sotto il visore
## cambia con i pulsanti.
##
##   nim r docsrc/visore3d.nim      (o `nimble docs`, che genera tutti i documenti)
##
## La pagina non usa il tema dei documenti: ha il suo aspetto da banco di lavoro,
## scritto in `tools/visore3d.tpl.html` (stile, pulsanti, posto per la tavola e
## per lo script) e riempito da `pagina_visore.nim`. Il codice del visore è in
## `src/cadero/visore.nim`, i binding di three.js in `src/cadero/js/three.nim`.
## Come funziona tutto insieme è spiegato in `docsrc/visore_nim.nim`. La nostra
## idea di partenza ha il suo visore: `visore3d_idea.nim`.
import std/[strformat, tables]
import nimib
import ../src/cadero, ../models/falegnami, pagina_visore

let f0 = falegnami()

proc tavolaVariante(f: Falegnami; chiave: string; nascosta: bool): string =
  ## una tavola per variante: il visore mostra quella del modello scelto
  "<div data-chiave=\"" & chiave & "\"" & (if nascosta: " hidden" else: "") & ">" &
    tavola(f, modello(f)) & "</div>"
# una tavola per ogni combinazione delle modifiche proposte: il visore mostra quella del modello scelto
var tavole = ""
# Pietro, 8 novembre: si semplifica. Restano sempre la testata alta, niente vani alti e
# niente tavolino, e le larghezze nuove in basso (`larghezzeNuove`); si scelgono
# solo pannello a L, nicchia, taglio del fronte e cornice.
for pal in [false, true]:
  for nic in [false, true]:
    let base = f0.conModifiche(false, true, false, false).conPannelloAL(pal).nicchiaAperta(nic)
                 .conLarghezzeBasse(larghezzeNuove)
    let chiave = chiaveModifiche(false, true, false, false, pal, nic)
    for t in TaglioFronte:
      for cor in [false, true]:
        tavole.add tavolaVariante(base.conTaglio(t).conCornice(cor),
          chiave & chiaveTaglio(t, cor), true)
# la versione 2 dei falegnami (16 novembre), il punto di partenza
let v2 = falegnamiV2()
tavole.add tavolaVariante(v2, chiaveV2, false)
for presa in [false, true]:
  for bordo in [false, true]:
    let k = chiaveProposteV2(presa, bordo)
    if k != "":
      tavole.add tavolaVariante(v2.conPresaPilastro(presa).conBordoLibreria(bordo), chiaveV2 & k, true)
nbInit(theme = temaVuoto, renderer = renderVisore(PaginaVisore(
  titolo: "Visore 3D",
  misure: &"v2: L <b>{v2.larghezza:g}</b> × H <b>{v2.altezza:g}</b> × P <b>{v2.profondita:g}</b> cm · melaminico 19 mm, multistrato 18 mm",
  tavola: tavole,
  didascalia: &"prospetto frontale, sezione laterale nella libreria (x = {f0.xSezione:g}) e pianta sopra il piano letto (z = 130), con le quote; cambia con le modifiche accese",
  nota: "<strong>Tocca cassetti, ante, ribalte e le altre parti mobili per aprirle o chiuderle.</strong> " &
    "Con <em>Tocca per: Misurare</em> un tocco prende le misure in orizzontale e in verticale fino ai bordi più vicini " &
    "(il bordo di un pannello, un foro, un muro, il materasso); con <em>Girare la venatura</em> un tocco gira la venatura di un pannello. " &
    "<em>Versione</em> passa dal progetto aggiornato dei falegnami (<b>v2</b>, 16 novembre, il punto di partenza) alle loro prime tavole " &
    "con le nostre modifiche (<b>v1</b>, 3 novembre). " &
    "Nella v1 <em>Fronte</em> cambia come è diviso il pannello frontale (a croce o in 3 orizzontali) e <em>Cornice</em> rimette le spalle ai lati. " &
    "<em>Lampada</em> sceglie tra la <b>Tolomeo Micro</b> da parete di Artemide (di base; misure e colori del sito ufficiale), la <b>Minibox</b> e la sfera. " &
    "La Tolomeo si muove trascinandola: il riflettore gira la testa, lo snodo in cima la sposta (il gomito resta fermo), " &
    "il gomito sposta il gomito, il disco a muro alza o abbassa l'attacco; <em>Rimetti</em> la riporta com'era. " &
    "C'è anche la <b>Minibox</b> da parete di Stilnovo (Aulenti e Castiglioni, misure del disegno ufficiale): presa dal bordo del disco da cui esce la luce, la testa gira sul magnete; " &
    "presa dal lato del cavo, si stacca e si appoggia dove si vuole, fin dove arriva il cavo (vicino al suo posto il magnete la riprende). " &
    "Trascina per ruotare, pizzica o usa la rotella per lo zoom, trascina con due dita (o tasto destro) per spostarti. " &
    "Il modello è generato dal codice Nim di Caderò a partire dalle tavole dei falegnami; misure rilevate e ipotesi " &
    "sono nel <a href=\"modello_falegnami.html\">documento del modello</a>. La nostra idea di partenza: " &
    "<a href=\"visore3d_idea.html\">Visore 3D - Idea</a>.")))

let cartaSrc = cartaDaParati()

# Il blocco qui sotto non gira qui: nimib lo compila con `nim js` e lo mette
# nella pagina come <script>. `cartaSrc` passa dal programma alla pagina come
# JSON (è una variabile "catturata"). Il file da compilare nimib lo scrive nella
# cartella dei documenti (docs/), per questo gli import partono da `../`.
nbJsFromCode(cartaSrc):
  import ../src/cadero/visore, ../src/cadero/drawing, ../models/falegnami

  # nel visore tutto parte chiuso: cassetti, ante e ribalte si aprono toccandoli.
  # Una variante per ogni combinazione delle quattro modifiche proposte, che sono
  # indipendenti: il tavolino (il pannellino estraibile dei falegnami), la testata
  # alta, il pannello della risega stretto, i vani alti più aperti. La chiave è
  # "falegnami" seguita dalle modifiche accese (`chiaveModifiche`) e dal taglio
  # del pannello frontale (`chiaveTaglio`: niente per quello a croce senza cornice,
  # che è il punto di partenza). I modelli si
  # calcolano qui, nel browser, con lo stesso codice Nim delle tavole.
  var varianti: Table[string, Model]
  var parametri: Table[string, Falegnami]   # per ricalcolare con le larghezze scelte
  for pal in [false, true]:
    for nic in [false, true]:
      for t in TaglioFronte:
        for cor in [false, true]:
          let k = chiaveModifiche(false, true, false, false, pal, nic) & chiaveTaglio(t, cor)
          parametri[k] = falegnami().conModifiche(false, true, false, false).conPannelloAL(pal)
                           .nicchiaAperta(nic).conTaglio(t).conCornice(cor)
          varianti[k] = modello(parametri[k].conLarghezzeBasse(larghezzeNuove))
  # la versione 2 (16 novembre): il visore parte da qui
  varianti[chiaveV2] = modello(falegnamiV2())
  # le proposte sulla v2 (17 novembre): presa sul pilastro, bordo della libreria
  for presa in [false, true]:
    for bordo in [false, true]:
      varianti[chiaveV2 & chiaveProposteV2(presa, bordo)] =
        modello(falegnamiV2().conPresaPilastro(presa).conBordoLibreria(bordo))
  # il visore riconosce il modello dei falegnami dalla chiave "falegnami" (e parte da lì)
  varianti["falegnami"] = varianti[chiaveModifiche(false, true, false, false)]
  let carta = Carta(src: cartaSrc, w: 106, h: 52.6)
  # le larghezze della zona bassa (Pietro, 8 novembre): bordo ai lati, anta di
  # sinistra, gradini (dentro), cassetti, anta di destra; gli spazi tra i frontali
  # si calcolano uguali. I pulsanti − e + vanno di 5.
  # Si parte da quelle scelte (`larghezzeNuove`); "Larghezze vecchie" rimette quelle
  # del disegno dei falegnami.
  let (l0, lv) = (larghezzeNuove, falegnami().larghezzeBasse)
  let regolazioni = @[
    Regolazione(nome: "Bordo laterale", valore: l0.bordo, vecchio: lv.bordo, passo: 5),
    Regolazione(nome: "Anta di sinistra", valore: l0.antaSx, vecchio: lv.antaSx, passo: 5),
    Regolazione(nome: "Gradini (dentro)", valore: l0.gradini, vecchio: lv.gradini, passo: 5),
    Regolazione(nome: "Cassetti", valore: l0.cassetti, vecchio: lv.cassetti, passo: 5),
    Regolazione(nome: "Anta di destra", valore: l0.antaDx, vecchio: lv.antaDx, passo: 5)]
  proc ricalcola(chiave: string; v: seq[float]): tuple[modello: Model, nota, tavola: string] =
    let f0 = parametri.getOrDefault(chiave, falegnami().conModifiche(false, true, false, false))
    let f = f0.conLarghezzeBasse(LarghezzeBasse(bordo: v[0], antaSx: v[1], gradini: v[2],
                                                cassetti: v[3], antaDx: v[4]))
    result.modello = modello(f)
    result.nota = "Spazi uguali tra i frontali: <b>" & fmtNum(f.spazioBasso) & "</b> cm"
    # cosa non torna in più rispetto alle larghezze del disegno
    # (lo stesso avviso con altri numeri non conta: si confronta il testo fino al primo numero)
    proc testa(s: string): string =
      for ch in s:
        if ch in {'0'..'9'}: break
        result.add ch
    var prima: seq[string]
    for c in controlli(f0, modello(f0)): prima.add testa(c)
    for c in controlli(f, result.modello):
      if testa(c) notin prima: result.nota.add "<br><span class=\"male\">" & c & "</span>"
    if chiave.len > 0: result.tavola = tavola(f, result.modello)
  quandoThreePronto(proc () = avviaVisore(varianti, carta, regolazioni, ricalcola))

copiaThree($nb.doc.homeDir)   # three.js accanto alla pagina, in three/
nbSave
