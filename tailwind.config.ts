import type { Config } from 'tailwindcss';
const config: Config = { content: ['./app/**/*.{js,ts,jsx,tsx,mdx}', './components/**/*.{js,ts,jsx,tsx,mdx}'], theme: { extend: { colors: { ink: '#0B1220', panel: '#111C2E', line: '#243249', accent: '#B8F36B' }, boxShadow: { glow: '0 12px 40px rgba(184,243,107,.08)' } } }, plugins: [] };
export default config;
