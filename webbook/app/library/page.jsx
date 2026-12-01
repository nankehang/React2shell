import Link from 'next/link';
import BookCard from '@/components/BookCard';
import { books, genres } from '@/lib/books';

export const metadata = {
  title: 'Library',
  description: 'Nine thousand titles, arranged by people who have read them.',
};

function sortBooks(list, sort) {
  const copy = [...list];
  if (sort === 'new') return copy.sort((a, b) => b.year - a.year);
  if (sort === 'rating') return copy.sort((a, b) => b.rating - a.rating);
  if (sort === 'price') return copy.sort((a, b) => a.price - b.price);
  return copy.sort((a, b) => a.title.localeCompare(b.title));
}

export default async function LibraryPage({ searchParams }) {
  const sp = await searchParams;
  const q = (sp?.q ?? '').toString().trim();
  const genre = (sp?.genre ?? 'All').toString();
  const sort = (sp?.sort ?? 'title').toString();

  let list = books;
  if (genre !== 'All') list = list.filter((b) => b.genre === genre);
  if (q) {
    const needle = q.toLowerCase();
    list = list.filter(
      (b) =>
        b.title.toLowerCase().includes(needle) ||
        b.author.toLowerCase().includes(needle) ||
        b.genre.toLowerCase().includes(needle),
    );
  }
  list = sortBooks(list, sort);

  const qs = (patch) => {
    const next = new URLSearchParams();
    const merged = { q, genre, sort, ...patch };
    if (merged.q) next.set('q', merged.q);
    if (merged.genre && merged.genre !== 'All') next.set('genre', merged.genre);
    if (merged.sort && merged.sort !== 'title') next.set('sort', merged.sort);
    const s = next.toString();
    return s ? `/library?${s}` : '/library';
  };

  return (
    <>
      <div className="page-head">
        <div className="wrap">
          <span className="tag">Catalogue</span>
          <h1 style={{ marginTop: 14 }}>The library</h1>
          <p>
            Everything we stock, arranged by people who have actually read it. Filter by shelf, or
            search for a title you half-remember.
          </p>
        </div>
      </div>

      <div className="wrap">
        <div className="toolbar">
          <div className="chip-row">
            {genres.map((g) => (
              <Link
                key={g}
                href={qs({ genre: g })}
                className="chip"
                aria-pressed={g === genre}
              >
                {g}
              </Link>
            ))}
          </div>
          <div className="chip-row" aria-label="Sort">
            {[
              ['title', 'A–Z'],
              ['new', 'Newest'],
              ['rating', 'Top rated'],
              ['price', 'Price'],
            ].map(([key, label]) => (
              <Link key={key} href={qs({ sort: key })} className="chip" aria-pressed={key === sort}>
                {label}
              </Link>
            ))}
          </div>
        </div>

        <p className="count" style={{ marginBottom: 26 }}>
          {list.length} {list.length === 1 ? 'title' : 'titles'}
          {q ? ` matching “${q}”` : ''}
          {genre !== 'All' ? ` on the ${genre} shelf` : ''}
        </p>

        {list.length ? (
          <div className="book-grid">
            {list.map((b) => (
              <BookCard key={b.slug} book={b} />
            ))}
          </div>
        ) : (
          <div className="empty">
            <p>Nothing on that shelf yet.</p>
            <p style={{ marginTop: 10 }}>
              <Link href="/library" className="btn btn-ghost" style={{ marginTop: 14 }}>
                Clear filters
              </Link>
            </p>
          </div>
        )}
      </div>
    </>
  );
}
