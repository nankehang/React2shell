import Link from 'next/link';

const columns = [
  {
    title: 'Read',
    links: ['Library', 'New & notable', 'Collections', 'Reading lists', 'Gift a book'],
  },
  {
    title: 'Company',
    links: ['About', 'Imprints', 'Careers', 'Press', 'Contact'],
  },
  {
    title: 'Support',
    links: ['Help centre', 'Devices', 'Refunds', 'Accessibility', 'Status'],
  },
];

export default function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="wrap">
        <div className="footer-grid">
          <div>
            <Link href="/" className="logo">
              <span className="logo-mark" aria-hidden>
                W
              </span>
              Webbook
            </Link>
            <p>
              An independent bookshop that happens to live on the internet. Nine thousand titles,
              no algorithms you did not ask for.
            </p>
          </div>

          {columns.map((col) => (
            <div className="footer-col" key={col.title}>
              <h4>{col.title}</h4>
              <ul>
                {col.links.map((l) => (
                  <li key={l}>
                    <Link href="/library">{l}</Link>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </div>

        <div className="footer-bottom">
          <span>© {new Date().getFullYear()} Webbook Ltd. Registered in Chiang Mai.</span>
          <nav>
            <Link href="/library">Privacy</Link>
            <Link href="/library">Terms</Link>
            <Link href="/library">Cookies</Link>
          </nav>
        </div>
      </div>
    </footer>
  );
}
