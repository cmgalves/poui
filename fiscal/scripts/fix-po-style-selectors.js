const fs = require('fs');
const path = require('path');

const files = [
  path.join(__dirname, '..', 'node_modules', '@po-ui', 'style', 'css', 'po-theme-default.min.css'),
  path.join(__dirname, '..', 'node_modules', '@po-ui', 'style', 'css', 'po-theme-core.min.css')
];

const replacements = [
  ['.po-accordion-item:is(:first-child)', '.po-accordion-item:first-child'],
  ['.po-checkbox-outline:is(:focus)', '.po-checkbox-outline:focus'],
  ['.po-checkbox-outline:is(:focus-visible)', '.po-checkbox-outline:focus-visible'],
  [
    '.po-menu-collapse-button-icon:is(:focus,:focus-visible)',
    '.po-menu-collapse-button-icon:focus,.po-menu-collapse-button-icon:focus-visible'
  ],
  [
    '.po-menu-item:not(.po-menu-item-no-data):is(:focus,:focus-visible)',
    '.po-menu-item:not(.po-menu-item-no-data):focus,.po-menu-item:not(.po-menu-item-no-data):focus-visible'
  ],
  [
    '.po-search .po-search-input:is(:focus,:focus-visible)',
    '.po-search .po-search-input:focus,.po-search .po-search-input:focus-visible'
  ],
  ['.po-search .po-search-input:is(:focus-visible)', '.po-search .po-search-input:focus-visible']
];

let patchedFiles = 0;

for (const filePath of files) {
  if (!fs.existsSync(filePath)) {
    continue;
  }

  const original = fs.readFileSync(filePath, 'utf8');
  let updated = original;

  for (const [from, to] of replacements) {
    updated = updated.split(from).join(to);
  }

  if (updated !== original) {
    fs.writeFileSync(filePath, updated, 'utf8');
    patchedFiles += 1;
  }
}

if (patchedFiles > 0) {
  console.log(`Patched PO-UI style selectors in ${patchedFiles} file(s).`);
} else {
  console.log('No PO-UI selector patch needed.');
}
