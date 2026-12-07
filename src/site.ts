export const rooms = {
  'reading-room': {
    name: 'The Reading Room',
    description: 'Research, reusable mathematics, and the evidence behind engineering claims.',
    topics: [
      'Assurance portfolio',
      'Research collections',
      'Claim catalogue',
      'Reusable mathematics',
      'Publications',
      'People We Learn From',
    ],
  },
  bistromaths: {
    name: 'The Bistromaths',
    description: 'Essays, arguments, and corrections served at the same table.',
    topics: [
      "Philosopher’s Guild",
      'Not-So-Silent Majority',
      'Peer Reviewed from the Balcony',
      'Gemba Diaries',
      'We Stand Corrected',
    ],
  },
  playground: {
    name: 'The Playground',
    description: 'Small experiments in mathematics, robots, and how we learn.',
    topics: [
      'Feed Me, Seymour!',
      'Audrey TV',
      'Addamorphisms',
      'Robot Homework Club',
      'Air-Pump Laboratory',
      'Oh, the Huge Manatees!',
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
