import Link from 'next/link';
import BookCard from '@/components/BookCard';
import BookCover from '@/components/BookCover';
import Newsletter from '@/components/Newsletter';
import { books, featured } from '@/lib/books';
import { CloudIcon, DeviceIcon, PenIcon, StarIcon } from '@/components/icons';

const perks = [
  {
    icon: DeviceIcon,
    title: 'Reads anywhere',
    body: 'Phone, tablet, e-ink, desktop. Your place in the book follows you across all of them.',
  },
  {
    icon: CloudIcon,
    title: 'Yours to keep',
    body: 'Every purchase downloads as a clean, unlocked EPUB. No subscription, no expiry date.',
  },
  {
    icon: PenIcon,
    title: 'Notes that last',
    body: 'Highlight and annotate freely, then export the whole lot as Markdown whenever you like.',
  },
  {
    icon: StarIcon,
    title: 'Chosen by humans',
    body: 'Nine booksellers write every recommendation on this site. There is no engagement model.',
  },
];

export default function HomePage() {
  const newThisWeek = books.filter((b) => b.year >= 2024).slice(0, 5);
  const staffPicks = books.filter((b) => b.year < 2024).slice(0, 5);
  const shelf = books.slice(1, 5);

  return (
    <>
      <section className="hero">
        <div className="wrap hero-grid">
          <div>
            <span className="hero-eyebrow">Book of the month</span>
            <h1>{featured.title}</h1>
            <p className="hero-lede">{featured.blurb}</p>
            <div className="hero-cta">
              <Link href={`/book/${featured.slug}`} className="btn btn-primary">
                Read a sample
              </Link>
              <Link href="/library" className="btn btn-ghost">
                Browse the library
              </Link>
            </div>
            <dl className="hero-stats">
              <div>
                <dt>9,412</dt>
                <dd>Titles</dd>
              </div>
              <div>
                <dt>138</dt>
                <dd>Imprints</dd>
              </div>
              <div>
                <dt>4.8</dt>
                <dd>Avg. rating</dd>
              </div>
              <div>
                <dt>0</dt>
                <dd>Adverts</dd>
              </div>
            </dl>
          </div>

          <div className="hero-art" aria-hidden>
            {shelf.map((b) => (
              <BookCover key={b.slug} book={b} />
            ))}
          </div>
        </div>
      </section>

      <section className="section wrap">
        <div className="feature-strip">
          {perks.map(({ icon: Icon, title, body }) => (
            <div className="feature" key={title}>
              <Icon />
              <h3>{title}</h3>
              <p>{body}</p>
            </div>
          ))}
        </div>
      </section>

      <section className="section wrap">
        <div className="section-head">
          <div>
            <span className="eyebrow">Just arrived</span>
            <h2>New this week</h2>
          </div>
          <Link href="/library?sort=new">All new titles</Link>
        </div>
        <div className="book-grid">
          {newThisWeek.map((b) => (
            <BookCard key={b.slug} book={b} />
          ))}
        </div>
      </section>

      <section className="section wrap">
        <figure className="quote">
          <blockquote>
            “A bookshop is a machine for changing your mind slowly. We have simply put ours
            somewhere you can reach it at two in the morning.”
          </blockquote>
          <figcaption>Ama Boateng-Lund, founder</figcaption>
        </figure>
      </section>

      <section className="section wrap">
        <div className="section-head">
          <div>
            <span className="eyebrow">From the booksellers</span>
            <h2>Staff picks</h2>
          </div>
          <Link href="/library">See the whole shelf</Link>
        </div>
        <div className="book-grid">
          {staffPicks.map((b) => (
            <BookCard key={b.slug} book={b} />
          ))}
        </div>
      </section>

      <section className="section wrap">
        <Newsletter />
      </section>
    </>
  );
}
