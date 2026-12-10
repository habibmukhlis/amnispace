import sharp from 'sharp';
import { mkdir } from 'node:fs/promises';

await mkdir('public/icons', { recursive: true });
const src = 'public/icons/icon.svg';
await sharp(src).resize(192, 192).png().toFile('public/icons/icon-192.png');
await sharp(src).resize(512, 512).png().toFile('public/icons/icon-512.png');
await sharp(src)
  .resize(512, 512, { fit: 'contain', background: '#0b3d24' })
  .png()
  .toFile('public/icons/icon-maskable-512.png');
console.log('icons generated');
