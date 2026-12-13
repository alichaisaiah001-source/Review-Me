import type { Metadata, Viewport } from 'next';
import './globals.css';
import { RegisterSW } from '@/components/register-sw';
export const metadata: Metadata = { title: 'REVIEW ME — Trust the work', description: 'Discover trusted skilled professionals across Nigeria.', applicationName: 'REVIEW ME', manifest: '/manifest.webmanifest' };
export const viewport: Viewport = { themeColor: '#080E18', width: 'device-width', initialScale: 1 };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="en"><body><RegisterSW />{children}</body></html>; }
