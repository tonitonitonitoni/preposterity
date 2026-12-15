export const siteTagline = 'A reasonable establishment for unreasonable questions.';

export const rooms = {
  'reading-room': {
    name: 'The Reading Room',
    description: 'Knowledge, with the working attached.',
    topics: [
      'Assurance portfolio',
      'Research collections',
      'Claim catalogue',
      'Reusable mathematics',
      'Publications',
      'People We Learn From',
      'Audrey’s public research collection',
    ],
  },
  bistromaths: {
    name: 'The Bistromaths',
    description: 'The Not-So-Silent Majority.',
    topics: [
      'The Philosopher’s Guild',
      'Peer Reviewed from the Balcony',
      'Another One of Those',
      'Gemba Diaries',
      'We Stand Corrected',
      'An Exercise for the Author',
      'The Journal of Applied Eyebrow Raising',
    ],
  },
  playground: {
    name: 'The Playground',
    description: 'Things to think with.',
    topics: [
      'Feed Me, Seymour!',
      'Audrey TV',
      'The Addamorphisms',
      'Robot Homework Club',
      'LÖGO · modular robotics',
      'The Air-Pump Laboratory',
    ],
  },
} as const;

export type Room = keyof typeof rooms;
export const roomKeys = Object.keys(rooms) as Room[];

export const pieceLabels = {
  'case-study': 'Assurance case study',
  editorial: 'Editorial',
  exhibit: 'Exhibit',
} as const;

export function sitePath(path = '') {
  const base = import.meta.env.BASE_URL.replace(/\/$/, '');
  return path ? `${base}/${path}/` : `${base}/`;
}

export function piecePath(slug: string) {
  return sitePath(`read/${slug}`);
}
