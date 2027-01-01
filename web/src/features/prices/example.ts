import type { PriceRow } from '@/api/generated/thiyabiAPI.schemas';

/** TY-2481, the example of docs/02-product.md: 4 boubous, 5 melhfas, 10 others. 638 for the customer, 600 for the laundry. */
const pieces: Record<string, number> = { boubou: 4, melhfa: 5, other: 10 };

/**
 * What the example order would cost with a price list that does not exist yet, to see a wrong price before customers
 * do. The only sum in the admin: everywhere else the API sends the amounts. Undefined when a garment is missing.
 */
export function exampleOrder(prices: PriceRow[], categories: { id: string; code: string }[]) {
  let customer = 0;
  let laundry = 0;
  for (const [code, quantity] of Object.entries(pieces)) {
    const id = categories.find((category) => category.code === code)?.id;
    const price = prices.find((row) => row.categoryId === id);
    if (!price) return undefined;
    customer += quantity * price.customerPrice;
    laundry += quantity * price.laundryPrice;
  }
  return { customer, laundry, margin: customer - laundry };
}
