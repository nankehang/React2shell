// Catalogue data. In production this comes from the content API; the static
// copy below is what we ship for the marketing site + offline reader cache.

export const genres = ['All', 'Literary', 'Science', 'Mystery', 'History', 'Design', 'Poetry'];

export const books = [
  {
    slug: 'the-salt-almanac',
    title: 'The Salt Almanac',
    subtitle: 'Notes from a year beside the sea',
    author: 'Marguerite Oyelaran',
    genre: 'Literary',
    year: 2024,
    pages: 328,
    rating: 4.8,
    reviews: 2841,
    price: 12.99,
    accent: ['#1f6f5c', '#0d3b31'],
    blurb:
      'A quiet, salt-stained record of twelve months spent in a fishing village that is slowly being reclaimed by the water.',
    description:
      'Oyelaran moved to Brenna Point to finish a different book entirely. What she wrote instead is this: a month-by-month almanac of tides, weather, neighbours, and the small negotiations a person makes with a place that will outlast them. The result reads less like memoir than like a logbook kept by someone who has decided to pay attention on purpose.',
    chapters: [
      'January — Ballast',
      'March — The Long Light',
      'June — Everything Smells of Rope',
      'September — Storm Glass',
      'December — Ledger',
    ],
    featured: true,
  },
  {
    slug: 'quiet-machines',
    title: 'Quiet Machines',
    subtitle: 'How infrastructure learned to disappear',
    author: 'Devin Harrow',
    genre: 'Science',
    year: 2023,
    pages: 412,
    rating: 4.6,
    reviews: 1902,
    price: 14.5,
    accent: ['#2d3f6b', '#141d35'],
    blurb: 'The best-designed systems are the ones nobody can describe. Harrow goes looking for them anyway.',
    description:
      'Water treatment, undersea cable, cold chain, load balancer. Harrow argues that modern life runs on a layer of machinery deliberately engineered to be forgettable, and that forgetting it is exactly how it fails. Reported across four continents and eleven very boring buildings.',
    chapters: [
      'The Politics of Beige',
      'Six Milliseconds',
      'Cold Chain',
      'What the Operator Sees',
      'Maintenance as Authorship',
    ],
    featured: false,
  },
  {
    slug: 'a-house-with-two-doors',
    title: 'A House With Two Doors',
    subtitle: null,
    author: 'Ileana Vos',
    genre: 'Mystery',
    year: 2025,
    pages: 286,
    rating: 4.4,
    reviews: 7310,
    price: 10.99,
    accent: ['#6b2d3f', '#2d1018'],
    blurb: 'Two families, one deed, forty years of very polite lying.',
    description:
      'When the Marsak estate is finally sold, the surveyor finds a second front door bricked up behind the pantry wall. Vos unspools the consequence slowly, in alternating voices, and resists every opportunity to make it a thriller. It is better than a thriller.',
    chapters: ['The Survey', 'Mrs Marsak Declines', 'The Pantry Wall', 'Two Deeds', 'Open House'],
    featured: false,
  },
  {
    slug: 'the-cartographers-apology',
    title: 'The Cartographer’s Apology',
    subtitle: 'Empire, error, and the maps that made both',
    author: 'Nnamdi Okonjo-Bright',
    genre: 'History',
    year: 2022,
    pages: 503,
    rating: 4.7,
    reviews: 1188,
    price: 16.0,
    accent: ['#8a5a1f', '#3a2208'],
    blurb: 'A history of the world told through its mistakes, drawn to scale.',
    description:
      'Every border is an argument that stopped. Okonjo-Bright reads four centuries of surveying records as a record of that argument, and finds that the errors were rarely accidents. Winner of the Hallam Prize.',
    chapters: ['Blank Space', 'The Chain and the Theodolite', 'Phantom Islands', 'Straight Lines', 'Apology'],
    featured: false,
  },
  {
    slug: 'margins',
    title: 'Margins',
    subtitle: 'Fifty years of reading in the margins of other people’s books',
    author: 'Paul-Henri Baptiste',
    genre: 'Design',
    year: 2021,
    pages: 240,
    rating: 4.5,
    reviews: 864,
    price: 11.25,
    accent: ['#4a4a44', '#1c1c18'],
    blurb: 'A typographer collects the annotations of strangers and finds a second literature hiding there.',
    description:
      'Baptiste spent five decades buying second-hand books for their marginalia alone. Reproduced here at actual size, with commentary, the notes become a strange communal diary: corrections, grocery lists, grief, one very long argument with Spinoza.',
    chapters: ['Pencil', 'Dog-ear', 'The Argument With Spinoza', 'Erasures', 'Endpapers'],
    featured: false,
  },
  {
    slug: 'small-weather',
    title: 'Small Weather',
    subtitle: 'Poems',
    author: 'Rhiannon Teke',
    genre: 'Poetry',
    year: 2025,
    pages: 96,
    rating: 4.9,
    reviews: 412,
    price: 9.0,
    accent: ['#1f5f6b', '#0a2a30'],
    blurb: 'Eighty-one short poems about the climate of a single kitchen.',
    description:
      'Teke writes weather at domestic scale: the draught under a door, steam on a window, the microclimate of a person leaving a room. Her second collection, and the one that will be taught.',
    chapters: ['i. Draught', 'ii. Boil', 'iii. Condensation', 'iv. Clearing'],
    featured: false,
  },
  {
    slug: 'the-understudy-effect',
    title: 'The Understudy Effect',
    subtitle: 'Why second choices run the world',
    author: 'Mira Lindqvist',
    genre: 'Science',
    year: 2024,
    pages: 355,
    rating: 4.2,
    reviews: 3077,
    price: 13.4,
    accent: ['#5a3f6b', '#231530'],
    blurb: 'Backups, redundancies, understudies, and the overlooked statistics of being the one who gets called.',
    description:
      'Lindqvist, a statistician by training and a stage manager by accident, examines what happens when the first choice falls through — in casting, in organ donation, in air traffic control, in marriage. A genuinely surprising book about contingency.',
    chapters: ['Called Up', 'The Depth Chart', 'Spare Parts', 'Second Best Is Not Worse', 'Curtain'],
    featured: false,
  },
  {
    slug: 'brackish',
    title: 'Brackish',
    subtitle: 'A novel',
    author: 'Tomás Oyinlola',
    genre: 'Literary',
    year: 2023,
    pages: 374,
    rating: 4.3,
    reviews: 5521,
    price: 12.0,
    accent: ['#2f6b4a', '#10301f'],
    blurb: 'Where the river meets the sea, two brothers run a ferry they are no longer licensed to operate.',
    description:
      'Oyinlola’s debut is set entirely within a two-mile estuary and somehow contains an entire economy, a religion, and the collapse of a family. The prose is plain and the effect is not.',
    chapters: ['Slack Water', 'The Licence', 'Spring Tide', 'Silt', 'Mouth'],
    featured: false,
  },
  {
    slug: 'nine-kinds-of-silence',
    title: 'Nine Kinds of Silence',
    subtitle: 'On listening as a discipline',
    author: 'Agnes Mbeki-Rowe',
    genre: 'Literary',
    year: 2022,
    pages: 268,
    rating: 4.6,
    reviews: 1440,
    price: 11.99,
    accent: ['#6b5a2d', '#302612'],
    blurb: 'An anechoic chamber, a monastery, a courtroom, a hospice.',
    description:
      'Mbeki-Rowe visits nine places that have organised themselves around quiet and asks what each one is actually for. The chapter set in a juvenile court is among the finest essays of the decade.',
    chapters: ['Anechoic', 'Vigil', 'Recess', 'Held', 'After'],
    featured: false,
  },
];

export function getBook(slug) {
  return books.find((b) => b.slug === slug);
}

export function related(slug, n = 3) {
  const book = getBook(slug);
  if (!book) return [];
  const sameGenre = books.filter((b) => b.slug !== slug && b.genre === book.genre);
  const rest = books.filter((b) => b.slug !== slug && b.genre !== book.genre);
  return [...sameGenre, ...rest].slice(0, n);
}

export const featured = books.find((b) => b.featured) ?? books[0];
