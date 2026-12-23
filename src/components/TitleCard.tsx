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
