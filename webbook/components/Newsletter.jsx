'use client';

import { useActionState } from 'react';
import { subscribe } from '@/app/actions';

export default function Newsletter() {
  const [state, formAction, pending] = useActionState(subscribe, null);

  return (
    <div className="newsletter">
      <div>
        <span className="tag">Thursdays</span>
        <h2 style={{ marginTop: 12 }}>The Marginalia</h2>
        <p>
          One letter a week: three books we loved, one we argued about, and whatever the shop cat
          has sat on. No tracking pixels.
        </p>
        {state ? (
          <p
            role="status"
            style={{
              marginTop: 12,
              fontWeight: 550,
              color: state.ok ? 'var(--accent)' : 'var(--rose)',
            }}
          >
            {state.message}
          </p>
        ) : null}
      </div>

      <form action={formAction}>
        <input
          type="email"
          name="email"
          placeholder="you@example.com"
          aria-label="Email address"
          required
        />
        <button type="submit" className="btn btn-primary" disabled={pending}>
          {pending ? 'Signing up…' : 'Subscribe'}
        </button>
      </form>
    </div>
  );
}
