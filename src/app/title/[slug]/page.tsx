export const instant = false;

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
