#!/usr/bin/env node
/*
 * Monta dist-hostinger/ só com o que precisa estar no ar.
 *
 *   node scripts/preparar-publicacao.mjs
 *
 * Depois envie o CONTEÚDO de dist-hostinger/ para public_html/ na Hostinger.
 * Não entram: .git, scripts/, templates/, PENDENTES-CLIENTE.md, README e os originais de mídia.
 * Sem dependências.
 */
import { cp, mkdir, readdir, rm, stat } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const DESTINO = path.join(RAIZ, 'dist-hostinger');

// Páginas, assets e arquivos de configuração do servidor.
const ITENS = [
  'index.html', '404.html', 'robots.txt', 'sitemap.xml', '.htaccess',
  'favicon.ico', 'apple-touch-icon.png',
  'assets', 'produtos', 'onde-comprar', 'seja-distribuidor'
];
// data/produtos.js é carregado no navegador pela home e pela página de distribuidor.
const EXTRAS = ['data/produtos.js'];
const IGNORAR = /(\.DS_Store|Thumbs\.db|desktop\.ini|\.md|\.psd|\.ai)$/i;

async function contar(dir) {
  let arquivos = 0;
  let bytes = 0;
  for (const nome of await readdir(dir)) {
    const caminho = path.join(dir, nome);
    const info = await stat(caminho);
    if (info.isDirectory()) {
      const sub = await contar(caminho);
      arquivos += sub.arquivos;
      bytes += sub.bytes;
    } else {
      arquivos += 1;
      bytes += info.size;
    }
  }
  return { arquivos, bytes };
}

if (path.basename(DESTINO) !== 'dist-hostinger') throw new Error('Destino inesperado; abortando.');
await rm(DESTINO, { recursive: true, force: true });
await mkdir(DESTINO, { recursive: true });

for (const rel of [...ITENS, ...EXTRAS]) {
  await cp(path.join(RAIZ, rel), path.join(DESTINO, rel), {
    recursive: true,
    filter: (origem) => !IGNORAR.test(origem)
  });
}

const { arquivos, bytes } = await contar(DESTINO);
console.log(`Pronto: dist-hostinger/ com ${arquivos} arquivos (${(bytes / 1024 / 1024).toFixed(1)} MB).`);
console.log('Envie o conteúdo dessa pasta para public_html/ na Hostinger.');
