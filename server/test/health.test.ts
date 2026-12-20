import request from 'supertest';
import { createApp } from '../src/app';

describe('GET /api/v1/health', () => {
  it('returns ok', async () => {
    const response = await request(createApp()).get('/api/v1/health');

    expect(response.status).toBe(200);
    expect(response.body.ok).toBe(true);
    expect(response.body.time).toEqual(expect.any(String));
  });
});

describe('unknown route', () => {
  it('returns 404 error shape', async () => {
    const response = await request(createApp()).get('/api/v1/missing');

    expect(response.status).toBe(404);
    expect(response.body.error.code).toBe('NOT_FOUND');
  });
});

describe('GET /privacy', () => {
  it('serves the bilingual privacy policy page publicly', async () => {
    const response = await request(createApp()).get('/privacy');

    expect(response.status).toBe(200);
    expect(response.headers['content-type']).toMatch(/text\/html/);
    expect(response.text).toContain('Privacy Policy');
    expect(response.text).toContain('Soccer Field Ledger');
    expect(response.text).toContain('09450516036');
  });

  it('serves the privacy stylesheet', async () => {
    const response = await request(createApp()).get('/public/privacy.css');

    expect(response.status).toBe(200);
    expect(response.headers['content-type']).toMatch(/text\/css/);
  });
});
