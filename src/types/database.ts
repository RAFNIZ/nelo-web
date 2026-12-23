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
