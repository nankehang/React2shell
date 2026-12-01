import Link from 'next/link';

export const metadata = { title: 'Page not found' };

export default function NotFound() {
  return (
    <div className="wrap nf">
      <span className="tag">404</span>
      <h1>That shelf is empty</h1>
      <p>The page you were looking for has been moved, sold, or was never catalogued.</p>
      <p>
        <Link href="/library" className="btn btn-primary">
          Back to the library
        </Link>
      </p>
    </div>
  );
}
