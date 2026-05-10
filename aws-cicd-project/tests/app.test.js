const request = require('supertest');
const app = require('../src/app');

describe('AWS CI/CD Demo App - Tests', () => {

  test('GET / should return 200 and HTML page', async () => {
    const res = await request(app).get('/');
    expect(res.statusCode).toBe(200);
    expect(res.headers['content-type']).toMatch(/html/);
  });

  test('GET /health should return status OK', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('OK');
    expect(res.body).toHaveProperty('timestamp');
  });

  test('GET /api/info should return app metadata', async () => {
    const res = await request(app).get('/api/info');
    expect(res.statusCode).toBe(200);
    expect(res.body).toHaveProperty('app');
    expect(res.body.app).toBe('AWS CI/CD Demo App');
    expect(res.body).toHaveProperty('deployed_by');
  });

});
