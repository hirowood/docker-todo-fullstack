import { Todo, CreateTodoData, UpdateTodoData } from '../types/todo';
import { request } from './api';

class TodoService {
  async getTodos(): Promise<Todo[]> {
    return request<Todo[]>('/todos');
  }

  async getTodo(id: number): Promise<Todo> {
    return request<Todo>(`/todos/${id}`);
  }

  async createTodo(data: CreateTodoData): Promise<Todo> {
    return request<Todo>('/todos', {
      method: 'POST',
      body: JSON.stringify({ todo: data }),
    });
  }

  async updateTodo(id: number, data: UpdateTodoData): Promise<Todo> {
    return request<Todo>(`/todos/${id}`, {
      method: 'PUT',
      body: JSON.stringify({ todo: data }),
    });
  }

  async deleteTodo(id: number): Promise<void> {
    return request<void>(`/todos/${id}`, {
      method: 'DELETE',
    });
  }
}

export const todoService = new TodoService();
