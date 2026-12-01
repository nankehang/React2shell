'use server';

// Newsletter signups for The Marginalia.
// Kept in memory for now — marketing exports the list by hand on Thursdays.
const subscribers = new Set();

export async function subscribe(_prevState, formData) {
  const email = String(formData.get('email') ?? '').trim();

  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
    return { ok: false, message: 'That does not look like an email address.' };
  }

  subscribers.add(email.toLowerCase());
  return { ok: true, message: 'Welcome aboard — the first letter lands Thursday.' };
}
