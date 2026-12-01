import Link from 'next/link';
import ThemeToggle from './ThemeToggle';
import { BagIcon, SearchIcon } from './icons';

export default function SiteHeader() {
  return (
    <header className="site-header">
      <div className="wrap header-inner">
        <Link href="/" className="logo">
          <span className="logo-mark" aria-hidden>
            W
          </span>
          Webbook
        </Link>

        <nav className="nav">
          <Link href="/library">Library</Link>
          <Link href="/library?genre=Literary">Fiction</Link>
          <Link href="/library?genre=Science">Non-fiction</Link>
          <Link href="/library?sort=new">New &amp; notable</Link>
        </nav>

        <div className="header-actions">
          <form className="search" action="/library" method="get" role="search">
            <SearchIcon />
            <input
              type="search"
              name="q"
              placeholder="Search titles, authors…"
              aria-label="Search the catalogue"
            />
          </form>
          <ThemeToggle />
          <button type="button" className="icon-btn" aria-label="Basket">
            <BagIcon />
          </button>
          <Link href="/library" className="btn btn-primary">
            Start reading
          </Link>
        </div>
      </div>
    </header>
  );
}
