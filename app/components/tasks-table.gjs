import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import Component from '@glimmer/component';
import { service } from '@ember/service';
import { on } from '@ember/modifier';

class TasksTable extends Component {
    @service auth;

    @tracked tasks = [];
    @tracked page = 1;
    @tracked limit = 10;
    @tracked total = 0;
    @tracked userId = '';
    @tracked status = '';
    @tracked startDateFrom = '';
    @tracked startDateTo = '';
    @tracked loading = false;

    get totalPages() { return Math.ceil(this.total / this.limit) || 1; }
    get hasPrev() { return this.page > 1; }
    get hasNext() { return this.page < this.totalPages; }
    get prevDisabled() { return !this.hasPrev; }
    get nextDisabled() { return !this.hasNext; }

    async fetchTasks() {
        this.loading = true;
        const params = new URLSearchParams({ page: this.page, limit: this.limit });
        if (this.status) params.append('status', this.status);
        if (this.startDateFrom) params.append('startDateFrom', this.startDateFrom);
        if (this.startDateTo) params.append('startDateTo', this.startDateTo);

        const response = await fetch(
            `${this.auth.apiUrl}/api/users/${this.userId}/tasks?${params}`,
            {
                headers: {
                    Authorization: `Bearer ${this.auth.token}`,
                    Accept: 'application/ld+json',
                },
            }
        );
        const data = await response.json();
        this.tasks = data.data ?? [];
        this.total = data.total ?? 0;
        this.loading = false;
    }

    @action onUserIdChange(e) { this.userId = e.target.value; }
    @action onStatusChange(e) { this.status = e.target.value; }
    @action onStartDateFromChange(e) { this.startDateFrom = e.target.value; }
    @action onStartDateToChange(e) { this.startDateTo = e.target.value; }
    @action filter() { this.page = 1; this.fetchTasks(); }
    @action reset() {
        this.userId = '';
        this.status = '';
        this.startDateFrom = '';
        this.startDateTo = '';
        this.page = 1;
        this.fetchTasks();
    }
    @action prevPage() { if (this.hasPrev) { this.page--; this.fetchTasks(); } }
    @action nextPage() { if (this.hasNext) { this.page++; this.fetchTasks(); } }

    <template>
        <div class="container">
            <h1>Listado de Tareas</h1>
            <div class="filters">
                <div class="filter-group">
                    <label>ID Usuario</label>
                    <input type="number" value={{this.userId}} {{on "input" this.onUserIdChange}} />
                </div>
                <div class="filter-group">
                    <label>Estado</label>
                    <select {{on "change" this.onStatusChange}}>
                        <option value="">Todos</option>
                        <option value="pending">Pendiente</option>
                        <option value="in_progress">En progreso</option>
                        <option value="completed">Completadas</option>
                    </select>
                </div>
                <div class="filter-group">
                    <label>Desde</label>
                    <input type="date" value={{this.startDateFrom}} {{on "change" this.onStartDateFromChange}} />
                </div>
                <div class="filter-group">
                    <label>Hasta</label>
                    <input type="date" value={{this.startDateTo}} {{on "change" this.onStartDateToChange}} />
                </div>
                <div class="filter-actions">
                    <button class="btn-primary" {{on "click" this.filter}}>Filtrar</button>
                    <button class="btn-secondary" {{on "click" this.reset}}>Reiniciar</button>
                </div>
            </div>

            {{#if this.loading}}
                <p class="loading">Cargando...</p>
            {{else}}
                <table>
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>Título</th>
                            <th>Proyecto</th>
                            <th>Estado</th>
                            <th>Horas</th>
                            <th>Tarifa</th>
                            <th>Total</th>
                            <th>Inicio</th>
                            <th>Vence</th>
                        </tr>
                    </thead>
                    <tbody>
                        {{#each this.tasks as |task|}}
                        <tr>
                            <td>{{task.id}}</td>
                            <td>{{task.title}}</td>
                            <td>{{task.projectName}}</td>
                            <td><span class="badge {{task.status}}">{{task.status}}</span></td>
                            <td>{{task.hoursWorked}}</td>
                            <td>{{task.appliedHourlyRate}}</td>
                            <td>{{task.totalAmount}}</td>
                            <td>{{task.startDate}}</td>
                            <td>{{task.dueDate}}</td>
                        </tr>
                        {{/each}}
                    </tbody>
                </table>
                <div class="pagination">
                  <span class="pagination-total">Total: {{this.total}} registros</span>
                  <button {{on "click" this.prevPage}} disabled={{this.prevDisabled}}>Atras</button>
                  <span>Página {{this.page}} de {{this.totalPages}}</span>
                  <button {{on "click" this.nextPage}} disabled={{this.nextDisabled}}>Adelante</button>
              </div>
            {{/if}}
        </div>
    </template>
}

<template>
    <TasksTable />
</template>