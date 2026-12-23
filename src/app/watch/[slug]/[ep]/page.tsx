export const instant = false;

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
