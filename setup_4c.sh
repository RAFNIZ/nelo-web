#!/bin/bash
set -e

mkdir -p src/types \
  src/lib/supabase \
  src/components \
  src/app/title/\[slug\] \
  src/app/watch/\[slug\]/\[ep\] \
  src/app/admin

# 1. Global Theme (Token Warna NELO)
cat << 'EOF' > src/app/globals.css
@import "tailwindcss";

@theme inline {
  --color-nelo-bg: #0C0C10;
  --color-nelo-surface: #14141B;
  --color-nelo-elevated: #1E1E28;
  --color-nelo-primary: #7C4DFF;
  --color-nelo-primary-light: #B39DDB;
  --color-nelo-text: #F5F5F7;
  --color-nelo-muted: #9E9EA7;
}

body {
  background-color: var(--color-nelo-bg);
  color: var(--color-nelo-text);
  -webkit-font-smoothing: antialiased;
}
EOF

# 2. Types (Sesuai Skema Database Tahap 2)
cat << 'EOF' > src/types/database.ts
export interface TitleItem {
  id: string;
  slug: string;
  title: string;
  synopsis: string;
  poster_url: string;
  banner_url?: string | null;
  aspect_ratio: "landscape" | "portrait";
  status: "ongoing" | "completed" | "upcoming";
  rating: number;
  total_episodes: number;
  view_count: number;
  is_trending: boolean;
  genres: string[];
  accent_hex: string;
}

export interface EpisodeItem {
  episode_number: number;
  episode_title: string;
  stream_url: string;
  is_free: boolean;
  coin_price: number;
}
EOF

# 3. Mock Data (Sinkron dengan Katalog Android NELO)
cat << 'EOF' > src/lib/mock-data.ts
import { TitleItem } from "@/types/database";

export const MOCK_TITLES: TitleItem[] = [
  {
    id: "nelo-001",
    slug: "chronicle-of-aether",
    title: "Chronicle of Aether",
    synopsis:
      "Di kota langit yang mulai runtuh, seorang kurir muda menemukan relik kuno yang mampu membalikkan waktu.",
    poster_url: "",
    aspect_ratio: "landscape",
    status: "ongoing",
    rating: 9.2,
    total_episodes: 24,
    view_count: 1850000,
    is_trending: true,
    genres: ["Fantasi", "Aksi", "Petualangan"],
    accent_hex: "#4A25AA",
  },
  {
    id: "nelo-002",
    slug: "pewaris-rahasia-ceo",
    title: "Pewaris Rahasia CEO",
    synopsis:
      "Drama pendek vertikal 9:16: Tiga tahun menyamar sebagai kurir biasa, identitas asli sang pewaris konglomerat akhirnya terbongkar.",
    poster_url: "",
    aspect_ratio: "portrait",
    status: "completed",
    rating: 9.0,
    total_episodes: 60,
    view_count: 2400000,
    is_trending: true,
    genres: ["Drama", "Romansa"],
    accent_hex: "#8E24AA",
  },
  {
    id: "nelo-003",
    slug: "neon-shadow-protocol",
    title: "Neon Shadow Protocol",
    synopsis:
      "Detektif siber memburu AI buronan yang menyusup ke jaringan memori manusia di Jakarta tahun 2089.",
    poster_url: "",
    aspect_ratio: "landscape",
    status: "ongoing",
    rating: 8.8,
    total_episodes: 12,
    view_count: 980000,
    is_trending: false,
    genres: ["Sci-Fi", "Thriller", "Aksi"],
    accent_hex: "#00695C",
  },
  {
    id: "nelo-004",
    slug: "kontrak-cinta-90-hari",
    title: "Kontrak Cinta 90 Hari",
    synopsis:
      "Pernikahan kontrak demi menyelamatkan perusahaan keluarga perlahan berubah menjadi pertarungan perasaan.",
    poster_url: "",
    aspect_ratio: "portrait",
    status: "ongoing",
    rating: 8.7,
    total_episodes: 45,
    view_count: 1320000,
    is_trending: false,
    genres: ["Romansa", "Drama"],
    accent_hex: "#C2185B",
  },
  {
    id: "nelo-005",
    slug: "blade-of-crimson-dawn",
    title: "Blade of Crimson Dawn",
    synopsis:
      "Pendekar pedang tanpa nama melintasi tujuh kerajaan untuk mematahkan kutukan bulan merah.",
    poster_url: "",
    aspect_ratio: "landscape",
    status: "completed",
    rating: 9.4,
    total_episodes: 16,
    view_count: 2150000,
    is_trending: true,
    genres: ["Aksi", "Fantasi"],
    accent_hex: "#B71C1C",
  },
  {
    id: "nelo-006",
    slug: "midnight-noodle-bar",
    title: "Midnight Noodle Bar",
    synopsis:
      "Kedai mi yang hanya buka tengah malam menyimpan kisah hangat dan rahasia para pengunjungnya.",
    poster_url: "",
    aspect_ratio: "landscape",
    status: "completed",
    rating: 8.9,
    total_episodes: 10,
    view_count: 760000,
    is_trending: false,
    genres: ["Slice of Life", "Drama"],
    accent_hex: "#E65100",
  },
];

export const SAMPLE_STREAMS = [
  "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
  "https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4",
];
EOF

# 4. Supabase Clients (Aman jika .env.local belum diisi)
cat << 'EOF' > src/lib/supabase/client.ts
import { createBrowserClient } from "@supabase/ssr";

export function createClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!url || !key) return null;
  return createBrowserClient(url, key);
}
EOF

cat << 'EOF' > src/lib/supabase/server.ts
import { createServerClient } from "@supabase/ssr";
import { cookies } from "next/headers";

export async function createServerSupabase() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!url || !key) return null;

  const cookieStore = await cookies();

  return createServerClient(url, key, {
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },
      setAll(cookiesToSet) {
        try {
          cookiesToSet.forEach(({ name, value, options }) =>
            cookieStore.set(name, value, options)
          );
        } catch {
          // Diabaikan pada Server Component read-only
        }
      },
    },
  });
}
EOF

# 5. Catalog Data Fetcher (Supabase + Auto Fallback)
cat << 'EOF' > src/lib/catalog.ts
import { MOCK_TITLES, SAMPLE_STREAMS } from "./mock-data";
import { createServerSupabase } from "./supabase/server";
import { TitleItem } from "@/types/database";

export async function getAllTitles(): Promise<TitleItem[]> {
  try {
    const supabase = await createServerSupabase();
    if (!supabase) return MOCK_TITLES;

    const { data, error } = await supabase
      .from("titles")
      .select("*, title_genres(genres(name))")
      .eq("is_published", true)
      .order("view_count", { ascending: false })
      .limit(30);

    if (error || !data || data.length === 0) return MOCK_TITLES;

    return data.map((row: Record<string, unknown>) => ({
      id: String(row.id),
      slug: String(row.slug),
      title: String(row.title),
      synopsis: String(row.synopsis ?? ""),
      poster_url: String(row.poster_url ?? ""),
      banner_url: (row.banner_url as string) ?? null,
      aspect_ratio: row.aspect_ratio === "portrait" ? "portrait" : "landscape",
      status:
        row.status === "completed" || row.status === "upcoming"
          ? row.status
          : "ongoing",
      rating: Number(row.rating ?? 0),
      total_episodes: Number(row.total_episodes ?? 0),
      view_count: Number(row.view_count ?? 0),
      is_trending: Boolean(row.is_trending),
      genres: Array.isArray(row.title_genres)
        ? (row.title_genres as { genres?: { name?: string } }[])
            .map((g) => g.genres?.name)
            .filter((n): n is string => Boolean(n))
        : [],
      accent_hex: "#4A25AA",
    }));
  } catch {
    return MOCK_TITLES;
  }
}

export async function getTitleBySlug(slug: string): Promise<TitleItem | null> {
  const all = await getAllTitles();
  return all.find((t) => t.slug === slug) ?? null;
}

export function getEpisodeStreamUrl(episodeNumber: number): string {
  return SAMPLE_STREAMS[(episodeNumber - 1) % SAMPLE_STREAMS.length];
}
EOF

# 6. Navbar Component
cat << 'EOF' > src/components/Navbar.tsx
import Link from "next/link";
import { Film, ShieldCheck } from "lucide-react";

export function Navbar() {
  return (
    <header className="sticky top-0 z-50 border-b border-white/10 bg-nelo-bg/90 backdrop-blur-md">
      <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-4 sm:px-6">
        <Link href="/" className="flex items-center gap-2">
          <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-nelo-primary">
            <Film className="h-4 w-4 text-white" />
          </div>
          <span className="text-xl font-black tracking-[0.2em] text-white">
            NELO
          </span>
        </Link>

        <nav className="flex items-center gap-6 text-sm font-medium text-nelo-muted">
          <Link href="/" className="transition hover:text-white">
            Beranda
          </Link>
          <Link
            href="/admin"
            className="flex items-center gap-1.5 rounded-lg border border-white/10 bg-nelo-surface px-3 py-1.5 text-xs font-semibold text-white transition hover:border-nelo-primary"
          >
            <ShieldCheck className="h-3.5 w-3.5 text-nelo-primary-light" />
            Admin CMS
          </Link>
        </nav>
      </div>
    </header>
  );
}
EOF

# 7. TitleCard Component
cat << 'EOF' > src/components/TitleCard.tsx
import Link from "next/link";
import { Star } from "lucide-react";
import { TitleItem } from "@/types/database";

export function TitleCard({ item }: { item: TitleItem }) {
  const statusLabel =
    item.status === "completed"
      ? "Tamat"
      : item.status === "upcoming"
      ? "Segera"
      : "Ongoing";

  return (
    <Link
      href={`/title/${item.slug}`}
      className="group flex flex-col gap-2 transition hover:-translate-y-1"
    >
      <div
        className="relative aspect-[2/3] w-full overflow-hidden rounded-xl border border-white/10"
        style={{
          background: `linear-gradient(180deg, ${item.accent_hex} 0%, #14141B 100%)`,
        }}
      >
        {item.poster_url && (
          // eslint-disable-next-line @next/next/no-img-element
          <img
            src={item.poster_url}
            alt={item.title}
            className="h-full w-full object-cover transition duration-300 group-hover:scale-105"
          />
        )}
        <div className="absolute inset-0 bg-gradient-to-t from-black/85 via-transparent to-black/20" />

        <div className="absolute top-2 right-2 left-2 flex items-center justify-between">
          <span className="flex items-center gap-1 rounded bg-black/60 px-1.5 py-0.5 text-[11px] font-bold text-amber-400">
            <Star className="h-3 w-3 fill-amber-400" />
            {item.rating.toFixed(1)}
          </span>
          {item.aspect_ratio === "portrait" && (
            <span className="rounded bg-nelo-primary px-1.5 py-0.5 text-[10px] font-bold text-white">
              9:16
            </span>
          )}
        </div>

        <span className="absolute bottom-2 left-2.5 text-[11px] font-semibold text-white/80">
          {item.total_episodes} Ep
        </span>
      </div>

      <div>
        <h3 className="truncate text-sm font-semibold text-white group-hover:text-nelo-primary-light">
          {item.title}
        </h3>
        <p className="text-xs text-nelo-muted">{statusLabel}</p>
      </div>
    </Link>
  );
}
EOF

# 8. Web HLS & MP4 Video Player (Dual-Format 16:9 & 9:16 + Auto-Next)
cat << 'EOF' > src/components/WebVideoPlayer.tsx
"use client";

import { useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import Hls from "hls.js";
import { SkipBack, SkipForward, Gauge } from "lucide-react";

interface WebVideoPlayerProps {
  slug: string;
  title: string;
  episodeNumber: number;
  totalEpisodes: number;
  aspectRatio: "landscape" | "portrait";
  streamUrl: string;
}

const SPEEDS = [1, 1.25, 1.5, 2];

export function WebVideoPlayer({
  slug,
  title,
  episodeNumber,
  totalEpisodes,
  aspectRatio,
  streamUrl,
}: WebVideoPlayerProps) {
  const videoRef = useRef<HTMLVideoElement | null>(null);
  const router = useRouter();
  const [speed, setSpeed] = useState(1);

  useEffect(() => {
    const video = videoRef.current;
    if (!video) return;

    let hls: Hls | null = null;
    const isHls = streamUrl.includes(".m3u8");

    if (isHls && Hls.isSupported()) {
      hls = new Hls();
      hls.loadSource(streamUrl);
      hls.attachMedia(video);
    } else {
      video.src = streamUrl;
    }

    return () => {
      if (hls) hls.destroy();
    };
  }, [streamUrl]);

  const cycleSpeed = () => {
    const next = SPEEDS[(SPEEDS.indexOf(speed) + 1) % SPEEDS.length];
    setSpeed(next);
    if (videoRef.current) videoRef.current.playbackRate = next;
  };

  const handleEnded = () => {
    if (episodeNumber < totalEpisodes) {
      router.push(`/watch/${slug}/${episodeNumber + 1}`);
    }
  };

  const isPortrait = aspectRatio === "portrait";

  return (
    <div className="flex flex-col items-center gap-4">
      <div
        className={`relative w-full overflow-hidden rounded-2xl border border-white/10 bg-black shadow-2xl ${
          isPortrait ? "max-w-[380px] aspect-[9/16]" : "aspect-video"
        }`}
      >
        <video
          ref={videoRef}
          controls
          autoPlay
          playsInline
          onEnded={handleEnded}
          className="h-full w-full object-contain"
        />
      </div>

      {/* Baris Kontrol Cepat */}
      <div className="flex w-full items-center justify-between rounded-xl border border-white/10 bg-nelo-surface px-4 py-3">
        <div>
          <p className="text-sm font-bold text-white">
            {title} — Episode {episodeNumber}
          </p>
          <p className="text-xs text-nelo-muted">
            Format {isPortrait ? "Vertikal 9:16" : "Landscape 16:9"} • Auto-Next Aktif
          </p>
        </div>

        <div className="flex items-center gap-2">
          <button
            onClick={cycleSpeed}
            className="flex items-center gap-1 rounded-lg bg-nelo-elevated px-3 py-1.5 text-xs font-bold text-nelo-primary-light hover:bg-white/10"
          >
            <Gauge className="h-3.5 w-3.5" />
            {speed}x
          </button>

          <button
            disabled={episodeNumber <= 1}
            onClick={() => router.push(`/watch/${slug}/${episodeNumber - 1}`)}
            className="flex items-center gap-1 rounded-lg bg-nelo-elevated px-3 py-1.5 text-xs font-semibold text-white disabled:opacity-30 hover:bg-white/10"
          >
            <SkipBack className="h-3.5 w-3.5" />
            Prev
          </button>

          <button
            disabled={episodeNumber >= totalEpisodes}
            onClick={() => router.push(`/watch/${slug}/${episodeNumber + 1}`)}
            className="flex items-center gap-1 rounded-lg bg-nelo-primary px-3 py-1.5 text-xs font-bold text-white disabled:opacity-30 hover:opacity-90"
          >
            Next
            <SkipForward className="h-3.5 w-3.5" />
          </button>
        </div>
      </div>
    </div>
  );
}
EOF

# 9. Root Layout (SEO Global)
cat << 'EOF' > src/app/layout.tsx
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
EOF

# 10. Public Home Page (SSR)
cat << 'EOF' > src/app/page.tsx
import Link from "next/link";
import { Play, Star } from "lucide-react";
import { getAllTitles } from "@/lib/catalog";
import { TitleCard } from "@/components/TitleCard";

export default async function HomePage() {
  const titles = await getAllTitles();
  const spotlight = titles.find((t) => t.is_trending) ?? titles[0];

  return (
    <div className="space-y-10">
      {/* Banner Sorotan Utama */}
      {spotlight && (
        <section
          className="relative overflow-hidden rounded-2xl border border-white/10 p-6 sm:p-10"
          style={{
            background: `linear-gradient(135deg, ${spotlight.accent_hex} 0%, #14141B 85%)`,
          }}
        >
          <div className="max-w-xl space-y-4">
            <span className="inline-block rounded-md bg-nelo-primary px-2.5 py-1 text-[11px] font-bold tracking-wider text-white">
              TRENDING #1 DI NELO
            </span>
            <h1 className="text-3xl font-black tracking-tight text-white sm:text-4xl">
              {spotlight.title}
            </h1>
            <p className="text-sm leading-relaxed text-white/80">
              {spotlight.synopsis}
            </p>
            <div className="flex items-center gap-4 text-xs text-white/75">
              <span className="flex items-center gap-1 font-bold text-amber-400">
                <Star className="h-4 w-4 fill-amber-400" />
                {spotlight.rating.toFixed(1)}
              </span>
              <span>{spotlight.genres.join(" • ")}</span>
              <span>{spotlight.total_episodes} Episode</span>
            </div>
            <div className="flex flex-wrap gap-3 pt-2">
              <Link
                href={`/watch/${spotlight.slug}/1`}
                className="inline-flex items-center gap-2 rounded-xl bg-nelo-primary px-5 py-3 text-sm font-bold text-white transition hover:opacity-90"
              >
                <Play className="h-4 w-4 fill-white" />
                Tonton Episode 1
              </Link>
              <Link
                href={`/title/${spotlight.slug}`}
                className="inline-flex items-center rounded-xl border border-white/15 bg-black/30 px-5 py-3 text-sm font-semibold text-white transition hover:bg-white/10"
              >
                Detail Judul
              </Link>
            </div>
          </div>
        </section>
      )}

      {/* Katalog Rekomendasi */}
      <section className="space-y-4">
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-bold text-white">Rekomendasi Untukmu</h2>
          <span className="text-xs text-nelo-muted">
            {titles.length} Judul Tersedia
          </span>
        </div>

        <div className="grid grid-cols-2 gap-4 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-6">
          {titles.map((item) => (
            <TitleCard key={item.id} item={item} />
          ))}
        </div>
      </section>
    </div>
  );
}
EOF

# 11. Title Detail Page (SSR + Dynamic SEO Metadata)
cat << 'EOF' > src/app/title/\[slug\]/page.tsx
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Lock, Play, Star } from "lucide-react";
import { getTitleBySlug } from "@/lib/catalog";

interface Props {
  params: Promise<{ slug: string }>;
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const item = await getTitleBySlug(slug);
  if (!item) return { title: "Judul Tidak Ditemukan" };

  return {
    title: item.title,
    description: item.synopsis,
  };
}

export default async function TitleDetailPage({ params }: Props) {
  const { slug } = await params;
  const item = await getTitleBySlug(slug);
  if (!item) notFound();

  const episodes = Array.from({ length: item.total_episodes }, (_, i) => i + 1);

  return (
    <div className="space-y-8">
      <div
        className="rounded-2xl border border-white/10 p-6 sm:p-8"
        style={{
          background: `linear-gradient(135deg, ${item.accent_hex} 0%, #14141B 85%)`,
        }}
      >
        <div className="flex flex-wrap items-center gap-2 text-xs">
          <span className="rounded bg-nelo-primary px-2 py-0.5 font-bold uppercase text-white">
            {item.status}
          </span>
          <span className="rounded bg-black/40 px-2 py-0.5 font-bold text-white/80">
            {item.aspect_ratio === "portrait" ? "VERTIKAL 9:16" : "WIDE 16:9"}
          </span>
          <span className="flex items-center gap-1 font-bold text-amber-400">
            <Star className="h-4 w-4 fill-amber-400" />
            {item.rating.toFixed(1)}
          </span>
        </div>

        <h1 className="mt-3 text-3xl font-black text-white">{item.title}</h1>
        <p className="mt-1 text-xs text-white/70">
          {item.genres.join(" • ")} • {item.total_episodes} Episode
        </p>
        <p className="mt-4 max-w-2xl text-sm leading-relaxed text-white/85">
          {item.synopsis}
        </p>

        <div className="mt-6">
          <Link
            href={`/watch/${item.slug}/1`}
            className="inline-flex items-center gap-2 rounded-xl bg-nelo-primary px-5 py-3 text-sm font-bold text-white hover:opacity-90"
          >
            <Play className="h-4 w-4 fill-white" />
            Mulai Menonton (Episode 1)
          </Link>
        </div>
      </div>

      {/* Grid Daftar Episode */}
      <section className="space-y-4">
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-bold text-white">
            Daftar Episode ({item.total_episodes})
          </h2>
          <span className="text-xs text-nelo-primary-light">
            Episode 1–5 Gratis
          </span>
        </div>

        <div className="grid grid-cols-3 gap-2.5 sm:grid-cols-6 md:grid-cols-8">
          {episodes.map((ep) => {
            const isLocked = ep > 5;
            return (
              <Link
                key={ep}
                href={`/watch/${item.slug}/${ep}`}
                className="relative flex items-center justify-center rounded-xl border border-white/10 bg-nelo-elevated py-3 text-sm font-semibold text-white transition hover:border-nelo-primary hover:bg-nelo-primary/20"
              >
                Ep {ep}
                {isLocked && (
                  <Lock className="absolute top-1.5 right-1.5 h-3 w-3 text-amber-400" />
                )}
              </Link>
            );
          })}
        </div>
      </section>
    </div>
  );
}
EOF

# 12. Watch Player Page (/watch/[slug]/[ep])
cat << 'EOF' > src/app/watch/\[slug\]/\[ep\]/page.tsx
import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowLeft } from "lucide-react";
import { getEpisodeStreamUrl, getTitleBySlug } from "@/lib/catalog";
import { WebVideoPlayer } from "@/components/WebVideoPlayer";

interface Props {
  params: Promise<{ slug: string; ep: string }>;
}

export default async function WatchPage({ params }: Props) {
  const { slug, ep } = await params;
  const item = await getTitleBySlug(slug);
  if (!item) notFound();

  const episodeNumber = Math.max(
    1,
    Math.min(item.total_episodes, parseInt(ep, 10) || 1)
  );
  const streamUrl = getEpisodeStreamUrl(episodeNumber);
  const episodes = Array.from({ length: item.total_episodes }, (_, i) => i + 1);

  return (
    <div className="space-y-6">
      <Link
        href={`/title/${item.slug}`}
        className="inline-flex items-center gap-2 text-sm text-nelo-muted transition hover:text-white"
      >
        <ArrowLeft className="h-4 w-4" />
        Kembali ke {item.title}
      </Link>

      <WebVideoPlayer
        slug={item.slug}
        title={item.title}
        episodeNumber={episodeNumber}
        totalEpisodes={item.total_episodes}
        aspectRatio={item.aspect_ratio}
        streamUrl={streamUrl}
      />

      <section className="space-y-3 pt-2">
        <h2 className="text-base font-bold text-white">Pilih Episode</h2>
        <div className="grid grid-cols-4 gap-2 sm:grid-cols-8 md:grid-cols-10">
          {episodes.map((num) => {
            const active = num === episodeNumber;
            return (
              <Link
                key={num}
                href={`/watch/${item.slug}/${num}`}
                className={`flex items-center justify-center rounded-lg border py-2 text-xs font-bold transition ${
                  active
                    ? "border-nelo-primary-light bg-nelo-primary text-white"
                    : "border-white/10 bg-nelo-elevated text-white/80 hover:border-nelo-primary"
                }`}
              >
                Ep {num}
              </Link>
            );
          })}
        </div>
      </section>
    </div>
  );
}
EOF

# 13. Admin CMS Page (/admin)
cat << 'EOF' > src/app/admin/page.tsx
"use client";

import { useState } from "react";
import { PlusCircle, UploadCloud, CheckCircle2 } from "lucide-react";
import { MOCK_TITLES } from "@/lib/mock-data";
import { createClient } from "@/lib/supabase/client";
import { TitleItem } from "@/types/database";

export default function AdminCmsPage() {
  const [titles, setTitles] = useState<TitleItem[]>(MOCK_TITLES);
  const [title, setTitle] = useState("");
  const [synopsis, setSynopsis] = useState("");
  const [aspectRatio, setAspectRatio] = useState<"landscape" | "portrait">(
    "portrait"
  );
  const [cdnVideoId, setCdnVideoId] = useState("");
  const [notice, setNotice] = useState<string | null>(null);

  const handleCreateTitle = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!title.trim()) return;

    const slug = title
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/(^-|-$)/g, "");

    const newItem: TitleItem = {
      id: `local-${Date.now()}`,
      slug,
      title: title.trim(),
      synopsis: synopsis.trim() || "Sinopsis belum ditambahkan.",
      poster_url: "",
      aspect_ratio: aspectRatio,
      status: "ongoing",
      rating: 9.0,
      total_episodes: 1,
      view_count: 0,
      is_trending: false,
      genres: ["Drama"],
      accent_hex: "#7C4DFF",
    };

    const supabase = createClient();
    if (supabase) {
      const { error } = await supabase.from("titles").insert({
        slug: newItem.slug,
        title: newItem.title,
        synopsis: newItem.synopsis,
        poster_url: newItem.poster_url,
        aspect_ratio: newItem.aspect_ratio,
        is_published: true,
      });

      if (error) {
        setNotice(`Gagal simpan ke Supabase (${error.message}). Disimpan lokal.`);
      } else {
        setNotice(`"${newItem.title}" berhasil dipublikasikan ke Supabase!`);
      }
    } else {
      setNotice(
        `"${newItem.title}" ditambahkan ke pratinjau lokal (isi .env.local untuk simpan ke Supabase).`
      );
    }

    setTitles((prev) => [newItem, ...prev]);
    setTitle("");
    setSynopsis("");
    setCdnVideoId("");
  };

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-black text-white">NELO Admin CMS</h1>
        <p className="text-sm text-nelo-muted">
          Kelola katalog judul, format video (9:16 / 16:9), dan tautan CDN HLS (.m3u8).
        </p>
      </div>

      {notice && (
        <div className="flex items-center gap-2 rounded-xl border border-nelo-primary/40 bg-nelo-primary/15 px-4 py-3 text-sm text-white">
          <CheckCircle2 className="h-4 w-4 text-nelo-primary-light" />
          {notice}
        </div>
      )}

      <div className="grid gap-6 lg:grid-cols-5">
        {/* Form Tambah Judul & Episode */}
        <form
          onSubmit={handleCreateTitle}
          className="space-y-4 rounded-2xl border border-white/10 bg-nelo-surface p-6 lg:col-span-2"
        >
          <h2 className="flex items-center gap-2 text-base font-bold text-white">
            <PlusCircle className="h-4 w-4 text-nelo-primary" />
            Tambah Judul Baru
          </h2>

          <div className="space-y-1.5">
            <label className="text-xs font-semibold text-nelo-muted">
              Judul Tayangan
            </label>
            <input
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              placeholder="Contoh: Rahasia Sang Pewaris"
              required
              className="w-full rounded-xl border border-white/10 bg-nelo-bg px-3.5 py-2.5 text-sm text-white outline-none focus:border-nelo-primary"
            />
          </div>

          <div className="space-y-1.5">
            <label className="text-xs font-semibold text-nelo-muted">
              Format Video
            </label>
            <select
              value={aspectRatio}
              onChange={(e) =>
                setAspectRatio(e.target.value as "landscape" | "portrait")
              }
              className="w-full rounded-xl border border-white/10 bg-nelo-bg px-3.5 py-2.5 text-sm text-white outline-none focus:border-nelo-primary"
            >
              <option value="portrait">Vertikal 9:16 (Drama Pendek ala Melolo)</option>
              <option value="landscape">Landscape 16:9 (Anime / Serial)</option>
            </select>
          </div>

          <div className="space-y-1.5">
            <label className="text-xs font-semibold text-nelo-muted">
              CDN Video ID / URL HLS (.m3u8) Episode 1
            </label>
            <div className="relative">
              <UploadCloud className="pointer-events-none absolute top-3 left-3 h-4 w-4 text-nelo-muted" />
              <input
                value={cdnVideoId}
                onChange={(e) => setCdnVideoId(e.target.value)}
                placeholder="https://cdn.nelo.app/vid_001/playlist.m3u8"
                className="w-full rounded-xl border border-white/10 bg-nelo-bg py-2.5 pr-3.5 pl-9 text-sm text-white outline-none focus:border-nelo-primary"
              />
            </div>
          </div>

          <div className="space-y-1.5">
            <label className="text-xs font-semibold text-nelo-muted">
              Sinopsis
            </label>
            <textarea
              rows={3}
              value={synopsis}
              onChange={(e) => setSynopsis(e.target.value)}
              placeholder="Ringkasan cerita singkat..."
              className="w-full rounded-xl border border-white/10 bg-nelo-bg px-3.5 py-2.5 text-sm text-white outline-none focus:border-nelo-primary"
            />
          </div>

          <button
            type="submit"
            className="w-full rounded-xl bg-nelo-primary py-3 text-sm font-bold text-white transition hover:opacity-90"
          >
            Publikasikan Judul
          </button>
        </form>

        {/* Tabel Katalog Aktif */}
        <div className="rounded-2xl border border-white/10 bg-nelo-surface p-6 lg:col-span-3">
          <h2 className="mb-4 text-base font-bold text-white">
            Katalog Aktif ({titles.length})
          </h2>

          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm">
              <thead className="border-b border-white/10 text-xs text-nelo-muted">
                <tr>
                  <th className="pb-3">Judul</th>
                  <th className="pb-3">Format</th>
                  <th className="pb-3">Episode</th>
                  <th className="pb-3">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-white/5">
                {titles.map((item) => (
                  <tr key={item.id} className="hover:bg-white/[0.02]">
                    <td className="py-3 font-semibold text-white">
                      {item.title}
                      <div className="text-[11px] font-normal text-nelo-muted">
                        /title/{item.slug}
                      </div>
                    </td>
                    <td className="py-3">
                      <span className="rounded bg-nelo-elevated px-2 py-0.5 text-[11px] font-bold text-nelo-primary-light">
                        {item.aspect_ratio === "portrait" ? "9:16" : "16:9"}
                      </span>
                    </td>
                    <td className="py-3 text-nelo-muted">
                      {item.total_episodes} Ep
                    </td>
                    <td className="py-3 capitalize text-emerald-400">
                      {item.status}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
}
EOF

echo "✅ Semua file Website Publik & Admin CMS (Tahap 4C) berhasil dibuat!"
