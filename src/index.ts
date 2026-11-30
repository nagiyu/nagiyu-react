/**
 * @nagiyu/react
 *
 * React-specific utility library for Nagiyu Platform.
 * This package provides React hooks, components, and utilities that can be used
 * across all React-based services.
 */

// Export React hooks
export { useAPIRequest, usePushSubscription, useEnterSubmit } from './hooks/index.js';
export type {
  UseAPIRequestOptions,
  UseAPIRequestReturn,
  UsePushSubscriptionOptions,
  UsePushSubscriptionReturn,
  UseEnterSubmitOptions,
} from './hooks/index.js';

// Export React components
export { ServiceWorkerRegistration } from './components/index.js';
export type { ServiceWorkerRegistrationProps } from './components/index.js';

// Export API Client
export { ApiClient, APIError } from './api-client.js';
export type { APIRequestOptions, RetryConfig, ErrorInfo } from './api-client.js';
