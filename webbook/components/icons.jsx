const base = {
  xmlns: 'http://www.w3.org/2000/svg',
  viewBox: '0 0 24 24',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 1.7,
  strokeLinecap: 'round',
  strokeLinejoin: 'round',
  'aria-hidden': true,
};

export function SearchIcon(props) {
  return (
    <svg {...base} {...props}>
      <circle cx="11" cy="11" r="7" />
      <path d="m20 20-3.5-3.5" />
    </svg>
  );
}

export function StarIcon(props) {
  return (
    <svg {...base} fill="currentColor" stroke="none" {...props}>
      <path d="M12 2.6l2.9 5.9 6.5.9-4.7 4.6 1.1 6.4L12 17.4l-5.8 3 1.1-6.4L2.6 9.4l6.5-.9z" />
    </svg>
  );
}

export function SunIcon(props) {
  return (
    <svg {...base} {...props}>
      <circle cx="12" cy="12" r="4.2" />
      <path d="M12 2.4v2.1M12 19.5v2.1M4.2 4.2l1.5 1.5M18.3 18.3l1.5 1.5M2.4 12h2.1M19.5 12h2.1M4.2 19.8l1.5-1.5M18.3 5.7l1.5-1.5" />
    </svg>
  );
}

export function MoonIcon(props) {
  return (
    <svg {...base} {...props}>
      <path d="M20.5 14.3A8.6 8.6 0 1 1 9.8 3.5a6.9 6.9 0 0 0 10.7 10.8z" />
    </svg>
  );
}

export function BagIcon(props) {
  return (
    <svg {...base} {...props}>
      <path d="M5.5 8h13l-1 12h-11z" />
      <path d="M9 8V6a3 3 0 0 1 6 0v2" />
    </svg>
  );
}

export function DeviceIcon(props) {
  return (
    <svg {...base} {...props}>
      <rect x="3" y="4" width="13" height="16" rx="2" />
      <path d="M19 8h2v9a2 2 0 0 1-2 2" />
      <path d="M7 8h5M7 12h5" />
    </svg>
  );
}

export function CloudIcon(props) {
  return (
    <svg {...base} {...props}>
      <path d="M7 18.5h10a3.6 3.6 0 0 0 .4-7.2A5.4 5.4 0 0 0 7 10.9a3.8 3.8 0 0 0 0 7.6z" />
      <path d="M12 14v-3.5M10.4 12.1 12 10.5l1.6 1.6" />
    </svg>
  );
}

export function PenIcon(props) {
  return (
    <svg {...base} {...props}>
      <path d="M17 3.5 20.5 7 8 19.5H4.5V16z" />
      <path d="M14.2 6.3 17.7 9.8" />
    </svg>
  );
}
