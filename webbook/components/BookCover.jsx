export default function BookCover({ book, imprint = 'WEBBOOK' }) {
  return (
    <div className="cover" style={{ '--c1': book.accent[0], '--c2': book.accent[1] }}>
      <span className="cover-rule" />
      <span className="cover-title">{book.title}</span>
      <span className="cover-author">{book.author}</span>
      <span className="cover-imprint">{imprint}</span>
    </div>
  );
}
