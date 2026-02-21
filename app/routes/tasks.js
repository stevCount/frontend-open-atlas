import Route from '@ember/routing/route';
import { service } from '@ember/service';

export default class TasksRoute extends Route {
    @service auth;

    async beforeModel() {
        await this.auth.fetchToken();
    }

    async model() {
        const response = await fetch(`${this.auth.apiUrl}/api/users/4/tasks?page=1`, {
            headers: {
                'Authorization': `Bearer ${this.auth.token}`,
                'Accept': 'application/ld+json'
            }
        });
        return response.json();
    }
}