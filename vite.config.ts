import { defineConfig } from 'vite';

// base './' : Capacitor(iOS/Android)에서 로컬 파일로 로드하기 위함
export default defineConfig({
  base: './',
  build: { target: 'es2022', chunkSizeWarningLimit: 1500 },
});
