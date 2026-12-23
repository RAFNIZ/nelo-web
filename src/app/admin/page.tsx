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
