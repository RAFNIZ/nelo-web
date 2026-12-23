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
