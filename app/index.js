#!/usr/bin/env node
import figlet from "figlet";
import gradient from "gradient-string";
import chalk from "chalk";
import os from "node:os";

const banner = figlet.textSync("ENGAGE", { font: "ANSI Shadow" });
console.log(gradient.pastel.multiline(banner));

console.log();
console.log(chalk.bold("  host    "), os.hostname());
console.log(chalk.bold("  node    "), process.version);
console.log(chalk.bold("  platform"), `${os.platform()} ${os.arch()}`);
console.log(chalk.bold("  uptime  "), `${Math.round(os.uptime())}s`);
console.log();
console.log(chalk.green("He saw all he had made, and it was very good."));
console.log();
