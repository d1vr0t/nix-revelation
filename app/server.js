#!/usr/bin/env node
import http from "node:http";
import os from "node:os";
import figlet from "figlet";

const port = Number(process.env.PORT ?? 8080);
const banner = figlet.textSync("ENGAGE", { font: "ANSI Shadow" });

const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "content-type": "text/plain" });
    res.end("ok\n");
    return;
  }
  const body = {
    service: "engage",
    host: os.hostname(),
    node: process.version,
    platform: `${os.platform()} ${os.arch()}`,
    uptime: Math.round(os.uptime()),
    banner,
  };
  res.writeHead(200, { "content-type": "application/json" });
  res.end(JSON.stringify(body, null, 2) + "\n");
});

server.listen(port, () => {
  console.log(banner);
  console.log(`engage-serve listening on :${port}`);
});
