// Export TypeChain generated types
export * from './contracts';

// Export deployment addresses
export { default as celoDeployments } from '../deployments/celo.json';

// Re-export commonly used types
export type { Pool, PoolNonTv } from './contracts';
export { Pool__factory, PoolNonTv__factory } from './contracts';

// Deployment helper types
export interface Deployment {
  address: string;
  baseToken: string;
  fyToken: string;
  maturity: number;
  g1Fee: number;
}

export interface ChainDeployments {
  chainId: number;
  name: string;
  contracts: {
    [key: string]: Deployment;
  };
}
