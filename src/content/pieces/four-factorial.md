---
title: "Four objects, twenty-four orders"
description: "A tabletop demonstration of why four factorial equals twenty-four."
slug: four-factorial
room: playground
type: exhibit
published: "2026-12-07"
---

Set four distinct objects on the table: a book, a cup, a pencil, and a spoon. How many ways can you arrange them in a row?

## Fill one place at a time

You have four choices for the first place. Once you pick its object, three remain for the second place, then two for the third, and one for the fourth. Every complete sequence of choices makes exactly one arrangement, and every arrangement comes from one such sequence.

Multiplying the choices gives $4!$, read as “four factorial.”

$$
4! = 4 \times 3 \times 2 \times 1 = 24.
$$

## Try it at the table

Keep the book fixed at the left. Write down all the ways to order the cup, pencil, and spoon. How many do you get? Then choose a different object for the left-hand spot and ask what changes.

<details>
<summary>Check your count</summary>

There are $3! = 6$ orders with the book fixed. Each of the four objects can go first, so there are four disjoint groups of six orders.

</details>
