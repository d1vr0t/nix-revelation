---
theme: seriph
title: ENGAGE — Nix & NixOS
info: |
  Reproducibility as an address, not a promise.
class: text-center
highlighter: shiki
drawings:
  persist: false
transition: slide-left
mdc: true
fonts:
  mono: 'JetBrains Mono'
---

# Nix & NixOS

**The path to configuration based enlightenment**

<div class="pt-12 opacity-70 text-sm">
  Press <kbd>space</kbd> to begin →
</div>

---
layout: section
---

# 1. The Sin

---

# The Sin
<v-clicks>

- "Works on my machine."
- `README.md` with 14 install steps that nobody touched in months.
- `Dockerfile` pins `node:22`. But pinned to *what exactly*? 
- `npm` / `pip` / `apt` — three resolvers, three lockfiles, three ways to drift.
- Production drifts from staging drifts from test machines.
- Server is FUBAR? Schrödingers Backup. Lets pray for the best.

</v-clicks>

<v-click>
  

> Chaos.
>
> **We need a saviour!**

</v-click>

---
layout: section
---

# 2. The Saviour

---
layout: image-right
image: ./Eelco.png
---

# The Saviour

<v-clicks>

- Eelco Dolstra is a dutch software engineer who developed the Nix package manager in 2003 as part of a research project at the University of Utrecht.

- The first prototype of NixOS was built by Armijn Hemel in 2006. After continuous development, the first stable version of NixOS was released in 2013.

- Since 2015 the NixOS Foundation, a dutch non-profit organisation supports development and infrastructure.

- NixOS follows a bi-annual release cycle. The current version is 26.11.

</v-clicks>

---
layout: section
---

# 3. The divine solution

<v-click>

## Pin everything by its inputs

</v-click>

---

# Pin everything by its inputs


Same inputs → same output.

<v-clicks>

- A package is a **function of its inputs**.
- **Inputs** = Source + dependencies + build steps + compiler + libc + ...
- Hash the inputs and you get an address. That address **is** the package:

  ```
  /nix/store/92qpbq31j7wh4562d0q05wdpiqc13mn4--engage-1.0.0
  ```

- `flake.lock` pins every input to a hash. A version controlled lockfile.

</v-clicks>


---
layout: section
---

# 4. Demo
## Dev environment on two machines

---

# Demo — dev shell, two machines
<v-click>

**Machine A**

With direnv the development environment is loaded on directory entry. It unloads as soon as we leave that directory.

```bash
cd nix-revelation/
node --version
npm --version
jq --version
cowsay hello
```
</v-click>

<v-click>

**Machine B**

We dont even need the sourcecode on our own machine. We can tell nix to evaluate the expression from github.

```bash
nix develop github:d1vr0t/nix-revelation
```

</v-click>


---

# What just happened


```nix {all|2|4|all}
# flake.nix
devShells.default = pkgs.mkShell {
  buildInputs = with pkgs; [
    nodejs_22
    jq
    cowsay
  ];
};
```

<v-clicks>

- In the project is a Nix expression that contains a **declaration of a shell**.

- Machine B just needs Nix to evaluate the expression and get the same dev environment.

- Direnv `.envrc` is two lines. Entering the directory *is* the setup.

- Nothing is installed globally. The shell is a view into `/nix/store`.

</v-clicks>
---
layout: section
---

# 5. How it works
## The three Nixes


---
layout: image-right
image: ./triniry.avif
backgroundSize: contain
---

# Trinity of Nix

<v-clicks>

### 1. Nix, the **language**
Nix is a functional programming language. You write expressions that describe
*how to build things*. `flake.nix` is a Nix expression.

### 2. Nix, the **package manager**
Evaluates those expressions into so called **derivations** (build recipes),
realises them into the read-only nix store `/nix/store/<hash>-…`

### 3. Nix**OS**, the **operating system**
What we already did with development environments and software packages, we can expand to a whole operating system.
The entire configuration, users, partitions, preloaded software, display manager, ...

</v-clicks>

---
layout: image-right
image: ./nixrealize.svg
backgroundSize: contain
---

# Building software
The way god intended

<v-click>

Dev shells, software packages, virtual machines, ISOs. **Everything** is just realizing a derivation.

</v-click>

<v-click>

Build outputs are written to the store, where they can again function as inputs for other packages, spanning a complete tree of dependencies.

</v-click>

<v-click>

All dependencies of a package together are called a **closure**. 

</v-click>
---

# Nix store

<v-clicks>

The Nix store is a readonly partition where Nix saves all build outputs.

```bash
nix path-info ./result
# /nix/store/9k7m…-engage-1.0.0

nix derivation show .#engage | jq 'keys'
# [ "/nix/store/…-engage-1.0.0.drv" ]
```

The `.drv` is the recipe. The store path is the result.
Both are content-addressed by their inputs.

Typically, if you want to use any of the software in the Nix store, you symlink into it.
</v-clicks>

---
layout: section
---

# 6. NixOS
## The operating system

---

# NixOS

<v-clicks>
NixOS expands this way of pinning inputs to the whole operating system. Its still a Linux system, but most libraries, drivers, and applications are in the nix store and symlinked to where other application expect them. 


- Like any Nix expression, a NixOS config is a function: `{ modules } → system`.
- The system is a build output of the config that is derived from `flake.nix` + `flake.lock`.
- **Rollbacks**. Switch to the previous generation of the operating system either while running or on boot.


```nix
{ ... }:
{
  flake.modules.nixos.gnome = { pkgs, ... }: {

    services.displayManager.gdm.enable = true;
    services.desktopManager.gnome.enable = true;
    environment.systemPackages = with pkgs; [
      gnome-tweaks
      gnomeExtensions.appindicator
      gnomeExtensions.clipboard-indicator
      gnomeExtensions.arcmenu
      gnomeExtensions.fly-pie
      gnomeExtensions.clipboard-history-smart
      gnomeExtensions.tweaks-in-system-menu
    ];
  };
}
```

</v-clicks>

---
layout: center
---

# 7. Demo II
## Running our own Service in NixOS

---

## NixOS Service

<v-clicks>

The service is defined as a Nix module in ```nixos/module.nix``` and is imported and enabled in the system configuration.

```nix
# nixos/demo.nix
services.engage.enable = true;
```

We then can build that system configuration as virtual machine.

```bash
nix build .#nixosConfigurations.demo.config.system.build.vm
./result/bin/run-nixos-vm

# on host
curl -s localhost:8080 | jq

# on guest
systemctl status engage
```

</v-clicks>


---
layout: center
class: text-center
---

# The revelation

It builds on my machine. It builds on all machines.

<v-click>

All builds, development environmments and even developer workstations are version controlled.
The environment for a new developer is up and running in minutes.

</v-click>

<v-click>

Never again forget what a server does, how its network is configured or what hardware config it runs on. All neatly documented in its config file.

</v-click>

<v-click>

Revert mistakes. Updates can break your machine. You can revert to a previous generation and undo that.

</v-click>

---
layout: center
---
# Caveats
NixOS giveth, NixOS taketh.

---
layout: image-right
image: ./Learn.png
---

<v-clicks>

### - **Steep** learning courve.

* Functional programming
* Declarative paradigm
* Recursion

### - Growing community, but still a nieche OS (Rank 20 of distro popularity on distrowatch)

### - Its easy, because most stuff runs out of the box. Its hard when it doesnt. You have to debug software that were not meant to run from a readonly filesystem.

### - Active development. Widely used features, such as flakes are still marked as expeimental.

</v-clicks>

---
layout: center
class: text-center
---

# Questions?

<div class="pt-8 opacity-60 text-sm">
  github.com/d1vr0t/nix-revelation
</div>
