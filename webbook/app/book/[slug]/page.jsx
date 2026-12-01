import Link from 'next/link';
import { notFound } from 'next/navigation';
import BookCard from '@/components/BookCard';
import BookCover from '@/components/BookCover';
import { StarIcon } from '@/components/icons';
import { books, getBook, related } from '@/lib/books';

export function generateStaticParams() {
  return books.map((b) => ({ slug: b.slug }));
}

export async function generateMetadata({ params }) {
  const { slug } = await params;
  const book = getBook(slug);
  if (!book) return { title: 'Not found' };
  return { title: book.title, description: book.blurb };
}

export default async function BookPage({ params }) {
  const { slug } = await params;
  const book = getBook(slug);
  if (!book) notFound();

  const others = related(slug, 4);
  const perChapter = Math.round(book.pages / book.chapters.length);

  return (
    <>
      <div className="wrap">
        <nav className="breadcrumb">
          <Link href="/">Home</Link>
          <span>/</span>
          <Link href="/library">Library</Link>
          <span>/</span>
          <Link href={`/library?genre=${book.genre}`}>{book.genre}</Link>
          <span>/</span>
          <span style={{ color: 'var(--ink-2)' }}>{book.title}</span>
        </nav>

        <article className="detail">
          <aside className="detail-aside">
            <BookCover book={book} />
            <div className="buy-card">
              <div className="amount">${book.price.toFixed(2)}</div>
              <div className="vat">EPUB + Kindle · VAT included</div>
              <button type="button" className="btn btn-primary btn-block">
                Add to basket
              </button>
              <button type="button" className="btn btn-ghost btn-block">
                Read the first chapter
              </button>
              <p className="buy-note">
                Unlocked files, yours permanently. Re-download any time from your shelf.
              </p>
            </div>
          </aside>

          <div>
            <span className="tag">{book.genre}</span>
            <h1 style={{ marginTop: 14 }}>{book.title}</h1>
            {book.subtitle ? (
              <p className="byline" style={{ marginBottom: 8 }}>
                {book.subtitle}
              </p>
            ) : null}
            <p className="byline">
              by <strong>{book.author}</strong>
              <span className="dot-sep"> · </span>
              <span className="stars">
                <StarIcon />
                {book.rating.toFixed(1)}
              </span>
              <span className="dot-sep"> · </span>
              {book.reviews.toLocaleString()} reviews
            </p>

            <p className="detail-lede">{book.blurb}</p>

            <div className="prose">
              <p>{book.description}</p>
              <p>
                Published by Webbook Editions in {book.year}. This edition has been reflowed for
                screen reading, with the original pagination preserved in the margin for citation.
              </p>
            </div>

            <dl className="spec-list">
              <div>
                <dt>Published</dt>
                <dd>{book.year}</dd>
              </div>
              <div>
                <dt>Pages</dt>
                <dd>{book.pages}</dd>
              </div>
              <div>
                <dt>Format</dt>
                <dd>EPUB 3</dd>
              </div>
              <div>
                <dt>Language</dt>
                <dd>English</dd>
              </div>
            </dl>

            <h2 style={{ fontSize: '1.3rem', marginTop: 34 }}>Contents</h2>
            <ol className="toc">
              {book.chapters.map((c, i) => (
                <li key={c}>
                  <span>{c}</span>
                  <span className="pages">p. {i * perChapter + 1}</span>
                </li>
              ))}
            </ol>
          </div>
        </article>
      </div>

      <section className="section wrap" style={{ borderTop: '1px solid var(--line)' }}>
        <div className="section-head">
          <div>
            <span className="eyebrow">Keep going</span>
            <h2>Readers also bought</h2>
          </div>
          <Link href="/library">Browse all</Link>
        </div>
        <div className="book-grid">
          {others.map((b) => (
            <BookCard key={b.slug} book={b} />
          ))}
        </div>
      </section>
    </>
  );
}
