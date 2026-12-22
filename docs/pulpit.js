// Strona jako pulpit Orbity. Bez bibliotek, ciasteczek i statystyk.
const $ = (s, e = document) => e.querySelector(s), $$ = (s, e = document) => [...e.querySelectorAll(s)]
const html = document.documentElement, duzy = matchMedia("(min-width: 900px)")
const pl = () => html.dataset.j === "pl", t = (p, e) => pl() ? p : e
const okna = $$(".okno"), nazwa = o => $(".tytul span:not(.sterowanie)[lang=" + html.dataset.j + "]", o).textContent
let gora = 10

// ---- okna ----
const miejsca = () => {
  const W = innerWidth, H = innerHeight, yz = Math.max(60, H * (H < 760 ? .11 : .2)), sz = Math.min(860, W * .45, (H - yz - 250) * 16 / 9)
  return { orbita: [W < 1200 ? 136 : W * .1, H * .13, Math.min(W > 1700 ? 600 : 520, W * .42)], zrzuty: [W - sz - W * .05, yz, sz], prywatnosc: [W * .3, H * .1, 580], uruchom: [W * .24, H * .09, 640], terminal: [W * .33, H * .2, 740] }
}
function ustaw(o) { const [x, y, w] = miejsca()[o.id]; o.style.setProperty("--x", x + "px"); o.style.setProperty("--y", Math.max(54, y) + "px"); o.style.setProperty("--w", w + "px") }
function naWierzch(o) { if (!duzy.matches) return; o.style.zIndex = ++gora; okna.forEach(x => x.classList.toggle("czynne", x === o)); dok() }
function otworz(id) {
  const o = $("#" + id)
  if (!duzy.matches) { o.scrollIntoView({ behavior: "smooth" }); return }
  if (o.hidden) { if (!o.dataset.byl) ustaw(o); o.hidden = false; o.classList.remove("wchodzi"); void o.offsetWidth; o.classList.add("wchodzi") }
  o.dataset.byl = 1; naWierzch(o)
  if (id === "terminal") $("#polecenie").focus({ preventScroll: true })
}
function schowaj(o) {
  o.hidden = true; o.classList.remove("czynne", "pelne")
  const nast = okna.filter(x => !x.hidden).sort((a, b) => b.style.zIndex - a.style.zIndex)[0]
  nast ? naWierzch(nast) : dok()
}
const zn = { mini: '<path d="M2 11h10"/>', maks: '<rect x="2" y="2" width="10" height="10" rx="2"/>', x: '<path d="M2.500 2.500l9 9M11.500 2.500l-9 9"/>' }
okna.forEach(o => {
  const ty = $(".tytul", o), s = document.createElement("span"); s.className = "sterowanie"
  for (const [k, p, e, f] of [["mini", "Schowaj", "Minimize", () => schowaj(o)], ["maks", "Powiększ", "Maximize", () => { o.classList.toggle("pelne"); naWierzch(o) }], ["x", "Zamknij", "Close", () => { schowaj(o); delete o.dataset.byl }]]) {
    const b = document.createElement("button"); b.innerHTML = `<svg viewBox="0 0 14 14">${zn[k]}</svg>`; b.dataset.pl = p; b.dataset.en = e; b.onclick = f; s.append(b)
  }
  ty.append(s)
  o.addEventListener("pointerdown", () => naWierzch(o))
  ty.addEventListener("dblclick", e => { if (!e.target.closest("button")) o.classList.toggle("pelne") })
  ty.addEventListener("pointerdown", e => {
    if (!duzy.matches || e.button || e.target.closest("button") || o.classList.contains("pelne")) return
    const r = o.getBoundingClientRect(), dx = e.clientX - r.left, dy = e.clientY - r.top
    ty.setPointerCapture(e.pointerId); o.classList.remove("wchodzi")
    const rusz = e => { o.style.setProperty("--x", Math.min(innerWidth - 90, Math.max(90 - r.width, e.clientX - dx)) + "px"); o.style.setProperty("--y", Math.min(innerHeight - 60, Math.max(46, e.clientY - dy)) + "px") }
    ty.addEventListener("pointermove", rusz)
    ty.addEventListener("lostpointercapture", () => ty.removeEventListener("pointermove", rusz), { once: true })
  })
})
const znak = i => `<svg aria-hidden="true"><use href="#${i === "terminal" ? "terminal-i" : i}"/></svg>`
const GIT = "https://github.com/JamJestMax/orbita-linux"

function dok() {
  $("#dok").replaceChildren(...okna.map(o => {
    const b = document.createElement("button"); b.innerHTML = znak(o.dataset.ikona); b.title = nazwa(o); b.setAttribute("aria-label", nazwa(o))
    b.className = (o.hidden ? "" : "otwarty") + (o.classList.contains("czynne") && !o.hidden ? " czynny" : "")
    b.onclick = () => !o.hidden && o.classList.contains("czynne") ? schowaj(o) : otworz(o.id)
    b.oncontextmenu = e => { e.preventDefault(); e.stopPropagation(); const r = b.getBoundingClientRect()
      menu(r.left + 24, r.top - 18, [o.hidden ? [t("Otwórz", "Open"), () => otworz(o.id)] : [t("Schowaj okno", "Minimize window"), () => schowaj(o)], ...(o.hidden ? [] : [[t("Powiększ lub przywróć", "Maximize or restore"), () => { o.classList.toggle("pelne"); naWierzch(o) }], [t("Zamknij okno", "Close window"), () => { schowaj(o); delete o.dataset.byl }, "", "zle"]])], nazwa(o), true) }
    return b }), Object.assign(document.createElement("a"), { href: GIT, title: "GitHub", innerHTML: znak("kod") }))
}
function ikony() {
  $("#ikony").replaceChildren(...okna.map(o => { const b = document.createElement("button"); b.innerHTML = znak(o.dataset.ikona) + "<span></span>"; $("span", b).textContent = nazwa(o); b.onclick = () => otworz(o.id); return b }),
    Object.assign(document.createElement("a"), { href: GIT, innerHTML: znak("kod") + "<span>GitHub</span>" }))
}

// ---- menu ----
function menu(x, y, poz, tyt, wGore) {
  const m = $("#menu"); m.replaceChildren()
  if (tyt) m.append(Object.assign(document.createElement("strong"), { textContent: tyt }))
  for (const [n, f, ik, kl] of poz) { const b = document.createElement("button"); b.role = "menuitem"; b.innerHTML = (ik ? znak(ik).replace("<svg", '<svg class="i"') : "") + "<span></span>"; $("span", b).textContent = n; if (kl) b.className = kl; b.onclick = () => { zamknij(); f() }; m.append(b) }
  m.hidden = false
  const w = m.offsetWidth, h = m.offsetHeight, lx = wGore ? x - w / 2 : x, ly = wGore ? y - h : y
  m.style.left = Math.max(8, Math.min(lx, innerWidth - w - 8)) + "px"; m.style.top = Math.max(8, Math.min(ly, innerHeight - h - 8)) + "px"
  m.style.setProperty("--ox", wGore ? "50%" : "0"); m.style.setProperty("--oy", wGore ? "100%" : "0")
}
function zamknij() { $("#menu").hidden = true; $("#programy").setAttribute("aria-expanded", "false") }
const tapety = ["orbita", "zachod", "szmaragd"]
const tapeta = n => document.body.dataset.tapeta = n ?? tapety[(tapety.indexOf(document.body.dataset.tapeta) + 1) % 3]
$("#programy").onclick = e => {
  if (!$("#menu").hidden) return zamknij()
  menu(8, 52, [...okna.map(o => [nazwa(o), () => otworz(o.id), o.dataset.ikona]), ["GitHub", () => location.href = GIT, "kod"]]); e.currentTarget.setAttribute("aria-expanded", "true"); $("#menu button").focus()
}
addEventListener("pointerdown", e => { if (!e.target.closest("#menu, #programy")) zamknij() })
addEventListener("keydown", e => {
  if (e.key === "Escape") zamknij()
  if ((e.key === "ArrowDown" || e.key === "ArrowUp") && !$("#menu").hidden) { const b = $$("#menu button"), i = b.indexOf(document.activeElement); b[(i + (e.key === "ArrowDown" ? 1 : -1) + b.length) % b.length].focus(); e.preventDefault() }
})
addEventListener("contextmenu", e => {
  if (!duzy.matches || e.target.closest(".okno, #menu, #pasek, #dok, #ikony")) return
  e.preventDefault(); menu(e.clientX, e.clientY, [[t("Zmień tapetę", "Change wallpaper"), () => tapeta()], [t("Otwórz terminal", "Open terminal"), () => otworz("terminal")], [t("Ułóż okna od nowa", "Reset windows"), start]])
})
$$("[data-otworz]").forEach(a => a.onclick = e => { e.preventDefault(); otworz(a.dataset.otworz) })

// ---- zrzuty ----
const zrzuty = [["pulpit", "Pulpit po pierwszym uruchomieniu", "The desktop on first start"], ["pliki", "Dolphin i menu paska zadań pod prawym przyciskiem", "Dolphin and the taskbar's right-click menu"], ["terminal", "Terminal z fastfetchem", "The terminal running fastfetch"], ["instalator", "Instalator: wybór dysku", "The installer: choosing a disk"]]
let ktory = 0
function zrzut(i = ktory) {
  ktory = i; const [n, p, e] = zrzuty[i], pl_ = `zrzuty/${n}${pl() ? "" : "-en"}.webp`
  $("#obraz").src = pl_; $("#duzy").href = pl_; $("#obraz").alt = $("#podpis").textContent = t(p, e)
  $("#klisza").replaceChildren(...zrzuty.map(([n, p, e], j) => { const b = document.createElement("button"); b.innerHTML = `<img src="zrzuty/${n}${pl() ? "" : "-en"}.webp" alt="" width="320" height="180" loading="lazy">`; b.setAttribute("aria-label", t(p, e)); b.setAttribute("aria-current", j === i); b.onclick = () => zrzut(j); return b }))
}

// ---- terminal ----
const LOGO = `$2                       .  $3  *
$1            .-""""""-.   $2    _.-"
$1          .'          '$2_.-"" .'
$1         /          $2_.-" $1\\ $2.-'
$1        |       $2_.-"  $1_.-$2"|
$1        |   $2_.-" $1 _.$2-"   $1|
$2       _.-"$1\\ $2_.-"       $1/
$2   _.-" _.-$1'.          .'
$2  "--""      $1'-.____.-'   $3 .
$3     *                 .`
const pisz = (s, tag = "div") => { const e = document.createElement(tag); typeof s === "string" ? e.textContent = s : e.append(...s); $("#wyjscie").append(e); return e }
function fastfetch() {
  const g = pisz(""); g.className = "logo"; const a = document.createElement("div"), b = document.createElement("div"); a.setAttribute("aria-hidden", "true")
  for (const c of LOGO.split(/(?=\$\d)/)) a.append(Object.assign(document.createElement({ 1: "i", 2: "b", 3: "span" }[c[1]]), { textContent: c.slice(2) }))
  const d = [["System", "Orbita Linux"], [t("Baza", "Base"), "Arch Linux"], [t("Pulpit", "Desktop"), "Orbita (Hyprland, Quickshell)"], [t("Pliki", "Files"), "Dolphin"], ["Terminal", "Konsole"], [t("Języki", "Languages"), "polski, English"], [t("Twój ekran", "Your screen"), `${screen.width}x${screen.height}`]]
  b.append(Object.assign(document.createElement("i"), { textContent: "orbita@orbita\n\n" })); for (const [k, v] of d) b.append(Object.assign(document.createElement("b"), { textContent: k }), "  " + v + "\n")
  g.append(a, b)
}
const polecenia = {
  fastfetch, neofetch: fastfetch,
  help: () => pisz(t("fastfetch   informacje o systemie\nls          pliki na pulpicie\nopen NAZWA  otwiera okno\ntapeta      zmienia tapetę\nclear       czyści ekran", "fastfetch   system information\nls          files on the desktop\nopen NAME   opens a window\nwallpaper   changes the wallpaper\nclear       clears the screen")),
  ls: () => pisz(okna.map(o => o.id).join("  ")),
  open: a => $("#" + CSS.escape(a || "-") + ".okno") ? otworz(a) : pisz(t("Nie ma takiego okna. Wpisz ls.", "No such window. Type ls.")),
  tapeta: () => pisz(tapeta()), wallpaper: () => pisz(tapeta()), clear: () => $("#wyjscie").replaceChildren(),
  sudo: () => pisz(t("Na stronie nie ma czego psuć. Spróbuj w prawdziwej Orbicie.", "Nothing to break on a web page. Try it in the real Orbita.")), exit: () => schowaj($("#terminal"))
}
polecenia.pomoc = polecenia.help
$("#wiersz").onsubmit = e => {
  e.preventDefault(); const p = $("#polecenie"), [c, ...a] = p.value.trim().split(/\s+/); pisz("[orbita@orbita ~]$ " + p.value); p.value = ""
  if (c) Object.hasOwn(polecenia, c) ? polecenia[c](a.join(" ")) : pisz(`bash: ${c}: ` + t("nie znaleziono polecenia. Wpisz help.", "command not found. Type help."))
  const s = $("#terminal .tresc"); s.scrollTop = s.scrollHeight
}
$("#terminal .tresc").addEventListener("click", () => { if (!String(getSelection())) $("#polecenie").focus({ preventScroll: true }) })

// ---- jezyk, zegar, start ----
function zegar() { $("#zegar").textContent = new Intl.DateTimeFormat(pl() ? "pl" : "en-GB", { weekday: "short", day: "numeric", month: "short", hour: "2-digit", minute: "2-digit" }).format(new Date()).replace(/,/g, "") }
function jezyk(j) {
  html.dataset.j = html.lang = j; $$("[data-jezyk]").forEach(b => b.setAttribute("aria-pressed", b.dataset.jezyk === j))
  $$(".sterowanie button").forEach(b => { b.title = b.dataset[j]; b.setAttribute("aria-label", b.dataset[j]) })
  $("#wyjscie").replaceChildren(); pisz("[orbita@orbita ~]$ fastfetch"); fastfetch(); zegar(); ikony(); dok(); zrzut(); zamknij()
}
function start() {
  okna.forEach(o => { ustaw(o); o.classList.remove("pelne", "czynne"); delete o.dataset.byl; o.hidden = duzy.matches && !["orbita", "zrzuty"].includes(o.id); if (!o.hidden) o.dataset.byl = 1 })
  if (duzy.matches) { naWierzch($("#zrzuty")); naWierzch($("#orbita")) }
  const c = location.hash.slice(1); if (c && okna.some(o => o.id === c)) otworz(c)
}
document.body.classList.add("js")
for (let i = 0; i < 18; i++) { const s = document.createElement("s"), r = 2 + i % 3; s.style.cssText = `left:${(i * 379 + 90) % 1000 / 10}%;top:${6 + (i * 211 + 60) % 560 / 10}%;width:${r}px;height:${r}px;animation-delay:${-i * .7}s`; $("#niebo").append(s) }
$$("[data-jezyk]").forEach(b => b.onclick = () => jezyk(b.dataset.jezyk))
jezyk((navigator.language || "en").startsWith("pl") ? "pl" : "en"); start(); setInterval(zegar, 5000)
duzy.addEventListener("change", start)
