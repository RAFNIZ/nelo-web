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
