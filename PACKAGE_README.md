# @yield-protocol/yieldspace-tv

TypeScript bindings and ABIs for YieldSpace AMM contracts deployed on Celo.

## Installation

```bash
npm install @yield-protocol/yieldspace-tv ethers
```

## Usage

### With TypeScript (Recommended)

```typescript
import { ethers } from 'ethers';
import { PoolNonTv__factory, celoDeployments } from '@yield-protocol/yieldspace-tv';

// Connect to Celo
const provider = new ethers.JsonRpcProvider('https://forno.celo.org');
const wallet = new ethers.Wallet('YOUR_PRIVATE_KEY', provider);

// Get deployment address
const poolAddress = celoDeployments.contracts.PoolNonTv_cKES.address;

// Create typed contract instance
const pool = PoolNonTv__factory.connect(poolAddress, wallet);

// Fully typed contract calls
const [sharesCached, fyTokenCached] = await pool.getCache();
console.log(`Shares: ${sharesCached}, FYToken: ${fyTokenCached}`);

// Execute transactions
const tx = await pool.mint(userAddress, userAddress, 0, 0);
await tx.wait();
```

### With React + wagmi

```typescript
import { useContractRead, useContractWrite } from 'wagmi';
import { PoolNonTv__factory, celoDeployments } from '@yield-protocol/yieldspace-tv';

const poolABI = PoolNonTv__factory.abi;
const poolAddress = celoDeployments.contracts.PoolNonTv_cKES.address;

function PoolInfo() {
  const { data: cache } = useContractRead({
    address: poolAddress,
    abi: poolABI,
    functionName: 'getCache',
  });

  const { write: mint } = useContractWrite({
    address: poolAddress,
    abi: poolABI,
    functionName: 'mint',
  });

  return (
    <div>
      <p>Shares Cached: {cache?.[0]?.toString()}</p>
      <button onClick={() => mint({ args: [userAddr, userAddr, 0, 0] })}>
        Mint
      </button>
    </div>
  );
}
```

### Using Raw ABIs

```typescript
import poolNonTvABI from '@yield-protocol/yieldspace-tv/abis/PoolNonTv.json';
import celoDeployments from '@yield-protocol/yieldspace-tv/deployments/celo.json';

// Use with any web3 library
const contract = new web3.eth.Contract(
  poolNonTvABI,
  celoDeployments.contracts.PoolNonTv_cKES.address
);
```

## Deployed Contracts (Celo Mainnet)

| Contract | Address | Base Token | FY Token |
|----------|---------|------------|----------|
| PoolNonTv (cKES) | `0xd398b65957B50F719b698e670f51F5cd4D77dbf4` | cKES | fycKES |
| PoolNonTv (USDT) | `0xE34Ad943bCbb864B46369D7210827939F26A324b` | USDT | fyUSDT |

## Pool Parameters

- **Time Stretch (ts)**: 2,339,826,654,429 (3-month tenor)
- **g1Fee**: 20 basis points (0.20%)

## Package Contents

- `dist/` - Compiled TypeScript types and factories
- `abis/` - Raw contract ABIs (JSON)
- `deployments/` - Deployment addresses per chain
- `types/` - TypeChain generated types

## Development

```bash
# Generate types from ABIs
npm run typechain

# Build package
npm run build

# Clean generated files
npm run clean
```

## License

Business Source License 1.1

## Links

- [GitHub](https://github.com/yieldprotocol/yieldspace-tv)
- [Yield Protocol](https://yieldprotocol.com)
- [Documentation](https://docs.yieldprotocol.com)
