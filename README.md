# Dawn manuals (storage only)

This branch stores the User Manual of every published Dawn release:
`latest/` (the newest build), one directory per major release, and
`versions.json`. It is written by `.github/workflows/manual.yml` and
read by the build of the website (jjcremmers/jjcremmers.github.io), which serves the
manuals at https://jorisremmers.com/dawn/latest/ and https://jorisremmers.com/dawn/<version>/, and lists
them at https://jorisremmers.com/dawn/versions/.

GitHub Pages must stay disabled for this repository: its Pages site
would take over every address under https://jorisremmers.com/dawn/.
