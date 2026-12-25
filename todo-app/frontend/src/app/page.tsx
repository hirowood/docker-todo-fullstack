'use client';

import React, { useState, useEffect } from 'react';
import { Todo, CreateTodoData } from '../types/todo';
import { todoService } from '../services/todoService';
import TodoForm from '../components/TodoForm';
import TodoItem from '../components/TodoItem';
import LoginForm from '../components/LoginForm';
import { ApiError } from '../services/api';
import { authService } from '../services/authService';

const TodoApp: React.FC = () => {
  const [todos, setTodos] = useState<Todo[]>([]);
  const [editingTodo, setEditingTodo] = useState<Todo | null>(null);
  const [loading, setLoading] = useState(true);
  // null は、まだ確かめられていない状態
  const [loggedIn, setLoggedIn] = useState<boolean | null>(null);
  const [error, setError] = useState<string | null>(null);

  const showLogin = () => {
    setTodos([]);
    setEditingTodo(null);
    setError(null);
    setLoggedIn(false);
  };

  // ログインしていないか、期限が切れていれば、ログイン画面に戻す
  const handleError = (error: unknown, message: string) => {
    if (error instanceof ApiError && error.status === 401) {
      showLogin();
      return;
    }
    setError(message);
    console.error(message, error);
  };

  // Todoリストの取得
  const fetchTodos = async () => {
    try {
      setLoading(true);
      setError(null);
      const data = await todoService.getTodos();
      setTodos(data);
      setLoggedIn(true);
    } catch (error) {
      handleError(error, 'Todoの取得に失敗しました');
    } finally {
      setLoading(false);
    }
  };

  // 初回読み込み
  useEffect(() => {
    fetchTodos();
  }, []);

  // 新しいTodoの作成
  const handleCreate = async (data: CreateTodoData) => {
    try {
      setError(null);
      const newTodo = await todoService.createTodo(data);
      setTodos([newTodo, ...todos]);
    } catch (error) {
      handleError(error, 'Todoの作成に失敗しました');
    }
  };

  // Todoの更新
  const handleUpdate = async (id: number, completed: boolean) => {
    try {
      setError(null);
      const updatedTodo = await todoService.updateTodo(id, { completed });
      setTodos(todos.map(todo => 
        todo.id === id ? { ...todo, completed } : todo
      ));
    } catch (error) {
      handleError(error, 'Todoの更新に失敗しました');
    }
  };

  // Todoの編集
  const handleEdit = async (data: CreateTodoData) => {
    if (!editingTodo) return;
    
    try {
      setError(null);
      const updatedTodo = await todoService.updateTodo(editingTodo.id, data);
      setTodos(todos.map(todo => 
        todo.id === editingTodo.id ? updatedTodo : todo
      ));
      setEditingTodo(null);
    } catch (error) {
      handleError(error, 'Todoの編集に失敗しました');
    }
  };

  // Todoの削除
  const handleDelete = async (id: number) => {
    if (!confirm('このTodoを削除しますか？')) return;
    
    try {
      setError(null);
      await todoService.deleteTodo(id);
      setTodos(todos.filter(todo => todo.id !== id));
    } catch (error) {
      handleError(error, 'Todoの削除に失敗しました');
    }
  };

  const handleLogin = () => {
    setLoggedIn(null);
    fetchTodos();
  };

  const handleLogout = async () => {
    try {
      await authService.logout();
      showLogin();
    } catch (error) {
      handleError(error, 'ログアウトに失敗しました');
    }
  };

  // 統計情報の計算
  const completedCount = todos.filter(todo => todo.completed).length;
  const totalCount = todos.length;

  if (loading) {
    return (
      <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 flex items-center justify-center">
        <div className="bg-white rounded-lg shadow-md p-8">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600 mx-auto"></div>
          <p className="text-gray-600 mt-4 text-center">読み込み中...</p>
        </div>
      </div>
    );
  }

  if (loggedIn === false) {
    return <LoginForm onLogin={handleLogin} />;
  }

  // 最初の取得に失敗し、ログインしているか分からないとき
  if (loggedIn === null) {
    return (
      <main className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 flex items-center justify-center px-4">
        <div className="bg-white rounded-lg shadow-md p-8 text-center">
          <p role="alert" className="text-red-700 mb-4">{error}</p>
          <button
            type="button"
            onClick={fetchTodos}
            className="bg-blue-600 text-white py-2 px-4 rounded-lg hover:bg-blue-700 focus:ring-2 focus:ring-blue-500 focus:ring-offset-2 transition-colors font-medium"
          >
            もう一度試す
          </button>
        </div>
      </main>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 py-8">
      <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
        {/* ヘッダー */}
        <div className="text-right">
          <button
            type="button"
            onClick={handleLogout}
            className="text-gray-600 hover:text-gray-900 font-medium text-sm px-3 py-1 rounded border border-gray-300 bg-white hover:bg-gray-50 transition-colors"
          >
            ログアウト
          </button>
        </div>
        <div className="text-center mb-8">
          <h1 className="text-4xl font-bold text-gray-900 mb-2">
            📝 Todo アプリ
          </h1>
          <p className="text-gray-600">
            タスクを管理して生産性を向上させましょう
          </p>
        </div>

        {/* エラーメッセージ */}
        {error && (
          <div className="bg-red-50 border border-red-200 rounded-lg p-4 mb-6">
            <p className="text-red-700">{error}</p>
          </div>
        )}

        {/* 統計情報 */}
        <div className="bg-white rounded-lg shadow-md p-6 mb-6">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4 text-center">
            <div>
              <div className="text-3xl font-bold text-blue-600">{totalCount}</div>
              <div className="text-gray-600">総Todo数</div>
            </div>
            <div>
              <div className="text-3xl font-bold text-green-600">{completedCount}</div>
              <div className="text-gray-600">完了済み</div>
            </div>
            <div>
              <div className="text-3xl font-bold text-orange-600">{totalCount - completedCount}</div>
              <div className="text-gray-600">未完了</div>
            </div>
          </div>
          
          {totalCount > 0 && (
            <div className="mt-4">
              <div className="bg-gray-200 rounded-full h-2">
                <div
                  className="bg-green-500 h-2 rounded-full transition-all duration-300"
                  style={{ width: `${(completedCount / totalCount) * 100}%` }}
                ></div>
              </div>
              <p className="text-center text-sm text-gray-600 mt-2">
                進捗: {Math.round((completedCount / totalCount) * 100)}%
              </p>
            </div>
          )}
        </div>

        {/* Todo作成・編集フォーム */}
        <TodoForm
          // 編集の開始と終了で作り直し、入力欄を対象の Todo に合わせる
          key={editingTodo?.id ?? 'new'}
          onSubmit={editingTodo ? handleEdit : handleCreate}
          editingTodo={editingTodo}
          onCancel={() => setEditingTodo(null)}
        />

        {/* Todoリスト */}
        <div className="bg-white rounded-lg shadow-md">
          <div className="px-6 py-4 border-b border-gray-200">
            <h2 className="text-xl font-semibold text-gray-800">
              Todoリスト ({totalCount})
            </h2>
          </div>
          
          <div className="p-6">
            {todos.length === 0 ? (
              <div className="text-center py-12">
                <div className="text-6xl mb-4">📋</div>
                <p className="text-gray-500 text-lg mb-2">まだTodoがありません</p>
                <p className="text-gray-400">上のフォームから新しいTodoを追加してください</p>
              </div>
            ) : (
              <div className="space-y-0">
                {todos.map((todo) => (
                  <TodoItem
                    key={todo.id}
                    todo={todo}
                    onUpdate={handleUpdate}
                    onDelete={handleDelete}
                    onEdit={setEditingTodo}
                  />
                ))}
              </div>
            )}
          </div>
        </div>

        {/* フッター */}
        <div className="text-center mt-8">
          <p className="text-gray-500">
            作成者: Docker + Rails + Next.js Todo App
          </p>
        </div>
      </div>
    </div>
  );
};

export default TodoApp;
