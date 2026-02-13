/**
 * 认证状态管理
 * 从原项目 src/modules/login.js 和 src/core/connection.js 迁移
 */

import { create } from 'zustand';
import { persist, createJSONStorage } from 'zustand/middleware';
import type { AuthState, LoginCredentials, ConnectionStatus } from '@/types';
import {
  DEFAULT_API_BASE_URL,
  DEFAULT_API_PORT,
  LEGACY_STORAGE_KEY_AUTH,
  STORAGE_KEY_AUTH
} from '@/utils/constants';
import { secureStorage } from '@/services/storage/secureStorage';
import { apiClient } from '@/services/api/client';
import { useConfigStore } from './useConfigStore';
import { detectApiBaseFromLocation, normalizeApiBase } from '@/utils/connection';
import { migrateLegacyLocalStorageKey } from '@/utils/storageMigration';

interface AuthStoreState extends AuthState {
  connectionStatus: ConnectionStatus;
  connectionError: string | null;

  // 操作
  login: (credentials: LoginCredentials) => Promise<void>;
  logout: () => void;
  checkAuth: () => Promise<boolean>;
  restoreSession: () => Promise<boolean>;
  updateServerVersion: (version: string | null, buildDate?: string | null) => void;
  updateConnectionStatus: (status: ConnectionStatus, error?: string | null) => void;
}

let restoreSessionPromise: Promise<boolean> | null = null;
const DOMAIN_DEFAULT_API_BASE = normalizeApiBase(DEFAULT_API_BASE_URL);
const LOCAL_API_FALLBACKS = [
  normalizeApiBase(`http://127.0.0.1:${DEFAULT_API_PORT}`),
  normalizeApiBase(`http://localhost:${DEFAULT_API_PORT}`)
];

migrateLegacyLocalStorageKey(STORAGE_KEY_AUTH, [LEGACY_STORAGE_KEY_AUTH]);

export const useAuthStore = create<AuthStoreState>()(
  persist(
    (set, get) => ({
      // 初始状态
      isAuthenticated: false,
      apiBase: '',
      managementKey: '',
      rememberPassword: false,
      serverVersion: null,
      serverBuildDate: null,
      connectionStatus: 'disconnected',
      connectionError: null,

      // 恢复会话并自动登录
      restoreSession: () => {
        if (restoreSessionPromise) return restoreSessionPromise;

        restoreSessionPromise = (async () => {
          secureStorage.migratePlaintextKeys(['apiBase', 'apiUrl', 'managementKey']);

          const wasLoggedIn = localStorage.getItem('isLoggedIn') === 'true';
          const legacyBase =
            secureStorage.getItem<string>('apiBase') ||
            secureStorage.getItem<string>('apiUrl', { encrypt: true });
          const legacyKey = secureStorage.getItem<string>('managementKey');

          const { apiBase, managementKey, rememberPassword } = get();
          const resolvedBase = normalizeApiBase(apiBase || legacyBase || detectApiBaseFromLocation());
          const resolvedKey = managementKey || legacyKey || '';
          const resolvedRememberPassword = rememberPassword || Boolean(managementKey) || Boolean(legacyKey);

          set({
            apiBase: resolvedBase,
            managementKey: resolvedKey,
            rememberPassword: resolvedRememberPassword
          });
          apiClient.setConfig({ apiBase: resolvedBase, managementKey: resolvedKey });

          if (wasLoggedIn && resolvedBase && resolvedKey) {
            try {
              await get().login({
                apiBase: resolvedBase,
                managementKey: resolvedKey,
                rememberPassword: resolvedRememberPassword
              });
              return true;
            } catch (error) {
              console.warn('Auto login failed:', error);
              return false;
            }
          }

          return false;
        })();

        return restoreSessionPromise;
      },

      // 登录
      login: async (credentials) => {
        const apiBase = normalizeApiBase(credentials.apiBase || DOMAIN_DEFAULT_API_BASE);
        const managementKey = credentials.managementKey.trim();
        const rememberPassword = credentials.rememberPassword ?? get().rememberPassword ?? false;

        const candidates = new Set<string>([apiBase]);
        if (apiBase === DOMAIN_DEFAULT_API_BASE) {
          LOCAL_API_FALLBACKS.forEach((fallback) => candidates.add(fallback));
        }

        let lastError: unknown;

        for (const candidateBase of candidates) {
          try {
            set({ connectionStatus: 'connecting' });

            // 配置 API 客户端
            apiClient.setConfig({
              apiBase: candidateBase,
              managementKey
            });

            // 测试连接 - 获取配置
            await useConfigStore.getState().fetchConfig(undefined, true);

            // 登录成功
            set({
              isAuthenticated: true,
              apiBase: candidateBase,
              managementKey,
              rememberPassword,
              connectionStatus: 'connected',
              connectionError: null
            });
            if (rememberPassword) {
              localStorage.setItem('isLoggedIn', 'true');
            } else {
              localStorage.removeItem('isLoggedIn');
            }
            return;
          } catch (error) {
            lastError = error;
          }
        }

        const message =
          lastError instanceof Error
            ? lastError.message
            : typeof lastError === 'string'
              ? lastError
              : 'Connection failed';
        set({
          connectionStatus: 'error',
          connectionError: message || 'Connection failed'
        });
        throw (lastError ?? new Error(message || 'Connection failed'));
      },

      // 登出
      logout: () => {
        restoreSessionPromise = null;
        useConfigStore.getState().clearCache();
        set({
          isAuthenticated: false,
          apiBase: '',
          managementKey: '',
          serverVersion: null,
          serverBuildDate: null,
          connectionStatus: 'disconnected',
          connectionError: null
        });
        localStorage.removeItem('isLoggedIn');
      },

      // 检查认证状态
      checkAuth: async () => {
        const { managementKey, apiBase } = get();

        if (!managementKey || !apiBase) {
          return false;
        }

        try {
          // 重新配置客户端
          apiClient.setConfig({ apiBase, managementKey });

          // 验证连接
          await useConfigStore.getState().fetchConfig();

          set({
            isAuthenticated: true,
            connectionStatus: 'connected'
          });

          return true;
        } catch {
          set({
            isAuthenticated: false,
            connectionStatus: 'error'
          });
          return false;
        }
      },

      // 更新服务器版本
      updateServerVersion: (version, buildDate) => {
        set({ serverVersion: version || null, serverBuildDate: buildDate || null });
      },

      // 更新连接状态
      updateConnectionStatus: (status, error = null) => {
        set({
          connectionStatus: status,
          connectionError: error
        });
      }
    }),
    {
      name: STORAGE_KEY_AUTH,
      storage: createJSONStorage(() => ({
        getItem: (name) => {
          const data = secureStorage.getItem<AuthStoreState>(name);
          if (data) return JSON.stringify(data);

          if (name === STORAGE_KEY_AUTH) {
            const legacy = secureStorage.getItem<AuthStoreState>(LEGACY_STORAGE_KEY_AUTH);
            if (legacy) {
              secureStorage.setItem(STORAGE_KEY_AUTH, legacy);
              secureStorage.removeItem(LEGACY_STORAGE_KEY_AUTH);
              return JSON.stringify(legacy);
            }
          }

          return null;
        },
        setItem: (name, value) => {
          secureStorage.setItem(name, JSON.parse(value));
        },
        removeItem: (name) => {
          secureStorage.removeItem(name);
        }
      })),
      partialize: (state) => ({
        apiBase: state.apiBase,
        ...(state.rememberPassword ? { managementKey: state.managementKey } : {}),
        rememberPassword: state.rememberPassword,
        serverVersion: state.serverVersion,
        serverBuildDate: state.serverBuildDate
      })
    }
  )
);

// 监听全局未授权事件
if (typeof window !== 'undefined') {
  window.addEventListener('unauthorized', () => {
    useAuthStore.getState().logout();
  });

  window.addEventListener(
    'server-version-update',
    ((e: CustomEvent) => {
      const detail = e.detail || {};
      useAuthStore.getState().updateServerVersion(detail.version || null, detail.buildDate || null);
    }) as EventListener
  );
}
