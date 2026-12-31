// Godot 4.5 single-threaded export. Keep the loader's retry and progress tracking.
// The .bin extension avoids transparent .gz decoding by the hosting server.
const fs = require("node:fs");
const path = require("node:path");
const zlib = require("node:zlib");
const dir = process.argv[2];
const file = name => path.join(dir,name);
const raw = fs.readFileSync(file("index.wasm"));
const packed = zlib.gzipSync(raw,{level:9});
if (!zlib.gunzipSync(packed).equals(raw)) throw Error("Invalid engine archive");
const html = fs.readFileSync(file("index.html"),"utf8");
const js = fs.readFileSync(file("index.js"),"utf8");
const size = '"index.wasm":' + raw.length;
const loader = 'preloader.loadPromise(`${loadPath}.wasm`, size, true)';
if (!html.includes(size) || js.split(loader).length !== 2) throw Error("Unexpected Godot loader version");
const replacement = `preloader.loadPromise(loadPath + ".bin", size, true).then(response => {
  if (!globalThis.DecompressionStream) throw Error("Aggiorna il browser per giocare.");
  const bytes = response.body.pipeThrough(new DecompressionStream("gzip"));
  return new Response(bytes, {headers: {"Content-Type":"application/wasm"}});
})`;
fs.writeFileSync(file("index.bin"),packed);
fs.writeFileSync(file("index.js"),js.replace(loader,replacement));
fs.writeFileSync(file("index.html"),html.replace(size,'"index.wasm":'+packed.length).replace('lang="en"','lang="it"').replace('Your browser does not support the canvas tag.','Il browser non supporta il canvas.').replace('The following features required to run Godot projects on the Web are missing:','Il browser non supporta alcune funzionalità necessarie al gioco:').replace('Check web browser configuration and hardware support','Controlla la configurazione del browser e il supporto hardware').replace('Error\\n','Errore\\n'));
