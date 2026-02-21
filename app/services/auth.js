import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';

export default class AuthService extends Service {
    @tracked token = null;
    apiUrl = import.meta.env.VITE_API_URL;

    async fetchToken() {
        const response = await fetch(`${this.apiUrl}/api/login_check`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                username: import.meta.env.VITE_API_USERNAME,
                password: import.meta.env.VITE_API_PASSWORD
            })
        });
        const data = await response.json();
        this.token = data.token;
    }
}