import Link from 'next/link';
import BookCover from './BookCover';
import { StarIcon } from './icons';

export default function BookCard({ book }) {
  return (
    <Link href={`/book/${book.slug}`} className="book-card">
      <BookCover book={book} />
      <div>
        <h3>{book.title}</h3>
        <p className="author">{book.author}</p>
        <div className="book-meta">
          <span className="stars">
            <StarIcon />
            {book.rating.toFixed(1)}
          </span>
          <span className="dot-sep">·</span>
          <span className="price">${book.price.toFixed(2)}</span>
        </div>
      </div>
    </Link>
  );
}
