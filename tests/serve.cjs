// No compression or cache: measure the actual files shipped in the ZIP.
const fs = require("node:fs");
const path = require("node:path");
const http = require("node:http");
const dir = path.join(__dirname, "../../CrazyGames");
const types = {js:"text/javascript",html:"text/html",mp3:"audio/mpeg",png:"image/png"};
const port = 8194;
http.createServer((req,res)=>{
  const name = req.url.split("?")[0].slice(1) || "index.html";
  if (!/^(index\.[a-z.]+|crazygames\.js|music\.mp3)$/.test(name) ||
      !fs.existsSync(path.join(dir,name))) {
    res.writeHead(404).end(); return;
  }
  const bytes = fs.readFileSync(path.join(dir,name));
  res.writeHead(200, {
    "Content-Type": types[name.split(".").pop()] || "application/octet-stream",
    "Cache-Control":"no-store", "Content-Length": bytes.length
  });
  res.end(bytes,()=>console.log(new Date().toISOString(), name, bytes.length));
}).listen(port,"127.0.0.1",()=>console.log("http://127.0.0.1:"+port+"/?measure=1"));
