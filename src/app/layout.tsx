import type { Metadata } from "next";
import { Inter } from "next/font/google";
import { Navbar } from "@/components/Navbar";
import "./globals.css";

const inter = Inter({ subsets: ["latin"] });

export const metadata: Metadata = {
  title: {
    default: "NELO — Streaming Drama & Hiburan Premium",
    template: "%s | NELO",
  },
  description:
    "Tonton drama pendek 9:16 dan serial pilihan berkualitas HD, cepat, dan tersinkronisasi antara Android dan Web.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="id" className="dark">
      <body className={`${inter.className} min-h-screen bg-nelo-bg text-nelo-text`}>
        <Navbar />
        <main className="mx-auto max-w-6xl px-4 py-8 sm:px-6">{children}</main>
      </body>
    </html>
  );
}
