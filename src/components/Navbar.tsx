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
