import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
    vus: 300,          // จำนวน concurrent users
    duration: '30s',   // ระยะเวลาทดสอบ
    thresholds: {
        http_req_failed: ['rate<0.01'],     // error < 1%
        http_req_duration: ['p(95)<500'],   // p95 < 500ms
    },
};

export default function () {
    const res = http.get(__ENV.BASE_URL);

    check(res, {
        'status is 200': (r) => r.status === 200,
    });

    sleep(1); // simulate user think time
}
