import { z } from 'zod';

/** 45 00 00 00, with or without +222 before it. */
export const phoneDigits = (text: string) =>
  text.replace(/[\s.-]/g, '').replace(/^(\+|00)?222(?=\d{8}$)/, '');
export const isPhone = (text: string) => /^[234][0-9]{7}$/.test(phoneDigits(text));
export const toE164 = (text: string) => `+222${phoneDigits(text)}`;

export const phoneField = z.string().refine(isPhone);
export const optionalPhoneField = z.string().refine((text) => !text.trim() || isPhone(text));
