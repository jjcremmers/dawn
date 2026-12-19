<p align="center">
  <img src="doc/dawn_logo.png" alt="Dawn" width="440">
</p>

# Dawn 2026.12: compiled release for Linux and WSL

Dawn is a finite and discrete element program for research and education in
computational mechanics. This folder contains a ready-to-run, optimised Dawn
executable (`bin/dawn`) for 64-bit (x86-64) Linux. On Windows it runs in
Ubuntu under WSL 2 (Windows Subsystem for Linux).

**Version 2026.12.** **Documentation:** [Latest manual](https://jorisremmers.com/dawn/latest/) · [This release (2026.12)](https://jorisremmers.com/dawn/2026.12/) · [All versions](https://jorisremmers.com/dawn/versions/)

You do not need a compiler or any extra libraries. Everything Dawn needs is in
`lib/`, apart from the basic C library that every Linux system provides.

## Contents

- `bin/dawn`: the Dawn executable.
- `lib/`: the shared libraries that `dawn` uses.
- `doc/html/index.html`: the User Manual as web pages.
- `doc/dawn-user-manual.pdf`: the User Manual as a PDF.
- `examples/`: examples, with their input files (`.pro`, `.dat`,
  `.gcode`, `.ndjson`, `.json`), helper scripts and a `README.md` for
  most of them; start with `examples/installation/` to check the
  installation.
- `licenses/`: license files of the bundled libraries.
- `LICENSE`, `LICENSE_RELEASE.md`, `THIRD_PARTY_NOTICES.md`: license terms.
- `BUILDINFO.txt`: version and build details.

## Requirements

- An x86-64 computer running one of:
  - Windows 10 (version 2004 or later) or Windows 11 with WSL 2 and Ubuntu
    24.04 or newer, or
  - a native Linux distribution with glibc 2.38 or newer (Ubuntu 24.04
    and later qualify).
- About 100 MB of disk space.

## Installation on Windows with WSL

### Step 1: install WSL and Ubuntu (once per computer)

Open **PowerShell as Administrator** and run:

```powershell
wsl --install -d Ubuntu-24.04
```

Restart the computer when asked. Then start **Ubuntu** from the Start menu and
choose a Linux user name and password. If WSL is already installed, check that
it uses version 2 with `wsl -l -v` in PowerShell.

All remaining commands are typed in the **Ubuntu terminal**, not in PowerShell.

### Step 2: get Dawn

Put Dawn in your Linux home folder. Do not put it on the Windows drive
(`/mnt/c/...`): files there are slow to read and write from WSL, and they can
lose their executable permission.

```bash
cd ~
git clone -b latest https://github.com/jjcremmers/dawn.git ~/dawn
cd ~/dawn
```

### Step 3: check the executable

```bash
./bin/dawn --version
```

This prints the Dawn version, build date and platform.

### Step 4: add Dawn to your PATH

This step lets you run `dawn` from any folder:

```bash
echo 'export PATH="$HOME/dawn/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
dawn --version
```

Do not copy `dawn` to another folder on its own: it finds its libraries
in `../lib` next to `bin/`. You can move the whole `dawn` folder.

### Step 5: run the installation example

```bash
cd ~/dawn/examples/installation
dawn test.pro
```

The installation works if the output ends with:

```text
Initialization phase completed successfully.
Runtime phase completed successfully.
Shutdown phase completed successfully.
```

The example writes its output files (`test.log`, `test.gnu`, `test.h5`,
`test.pvd`, `test_t1.vtu`) in the same folder.

## Installation on native Linux

Follow steps 2 to 5 above in a terminal.

## Using Dawn

Run an analysis by passing the input file to `dawn` from the folder that
contains it:

```bash
dawn myproblem.pro
```

`dawn --help` lists the command-line options, for example `-np 4` for a
parallel run on 4 cores.

Output files are written next to the input file.

### Opening results in Windows programs

Windows programs can open files in WSL through the `\\wsl$` network
location. For example, in ParaView choose *File > Open* and type
`\\wsl$\Ubuntu-24.04\home\<user>\...`. To open the current WSL folder
in Windows Explorer:

```bash
explorer.exe .
```

### Reading the User Manual

The User Manual is available online:

- **Latest** (always the newest build): <https://jorisremmers.com/dawn/latest/>
- **This release (2026.12)**: <https://jorisremmers.com/dawn/2026.12/>
- **All versions**: <https://jorisremmers.com/dawn/versions/>

It is also included in this package under `doc/`.

To open the bundled copy in your Windows web browser from WSL:

```bash
explorer.exe "$(wslpath -w ~/dawn/doc/html/index.html)"
```

On native Linux, use `xdg-open doc/html/index.html`.

## Updating

If you installed Dawn with `git clone`, update it to the newest release with:

```bash
cd ~/dawn
git fetch origin latest
git reset --hard FETCH_HEAD
```

Do not use `git pull`: every release replaces the `latest` branch with a new
history, so `git pull` stops with an error. The commands above overwrite any
changes you made to files that came with the release, such as the examples, so
work on copies of them outside the `dawn` folder. Files of your own are
kept.

Since release 2026.12 the program is called `dawn`; earlier releases called it
`dawn-opt`. Replace `dawn-opt` by `dawn` in your own scripts and job files.

## Troubleshooting

| Problem | Solution |
|---|---|
| `Permission denied` when starting `dawn` | Run `chmod +x ~/dawn/bin/dawn`. This happens when the files were copied through Windows; prefer `git clone` inside WSL. |
| `GLIBC_x.yy not found` | The Linux system is too old. Use Ubuntu 24.04 or newer (glibc 2.38 or newer). |
| `git pull` stops with `refusing to merge unrelated histories` or `divergent branches` | Every release replaces the `latest` branch. Update with the commands under Updating above instead. |
| `error while loading shared libraries` | Keep `bin/` and `lib/` together in the same folder. Check with `ldd ~/dawn/bin/dawn`. |
| Crashes or odd library errors in a conda or module environment | Run with a clean library path: `env -u LD_LIBRARY_PATH dawn test.pro`. |
| `dawn: command not found` | Step 4 was skipped or the terminal was not restarted. Run `source ~/.bashrc`. |
| `dawn-opt: command not found` after an update | Since release 2026.12 the program is called `dawn`. Use `dawn` instead of `dawn-opt`. |
| Very slow runs | Make sure the input files are in the WSL file system (`~/...`), not under `/mnt/c`. |

When reporting a problem, include the output of `dawn --version`, the
complete command line and the error message.

## License

Dawn is distributed under the terms in [LICENSE](LICENSE) and
[LICENSE_RELEASE.md](LICENSE_RELEASE.md). The bundled third-party libraries
keep their own licenses: see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)
and [licenses/](licenses/).

## Citation

If you use Dawn in research or teaching material, cite it as:

> J.J.C. Remmers, Dawn finite and discrete element software, version 2026.12.
