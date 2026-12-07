import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';

const pieces = defineCollection({
  loader: glob({ base: './src/content/pieces', pattern: '**/*.{md,mdx}' }),
  schema: z.object({
    title: z.string().min(1),
    description: z.string().min(1),
    slug: z.string().regex(/^[a-z0-9]+(?:-[a-z0-9]+)*$/),
    room: z.enum(['reading-room', 'bistromaths', 'playground']),
    type: z.enum(['case-study', 'editorial', 'exhibit']),
    published: z.coerce.date(),
  }),
});

export const collections = { pieces };
