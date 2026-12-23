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
