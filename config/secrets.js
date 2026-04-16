// Deliberately insecure config file for secrets scanning testing.
// Contains Web3-specific credentials that custom Gitleaks rules should detect.

module.exports = {
  // Web3 provider keys
  infura: {
    projectId: "a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6",
    apiKey: "a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6",
  },

  alchemy: {
    apiKey: "AbCdEfGhIjKlMnOpQrStUvWxYz012345",
  },

  etherscan: {
    apiKey: "ABCDEFGHIJKLMNOPQRSTUVWXYZ12345678",
  },

  // Ethereum private key — NEVER commit this
  deployer: {
    privateKey: "0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80",
  },

  // Database connection
  database: {
    host: "db.prod.example.com",
    port: 5432,
    user: "admin",
    password: "supersecret123",
  },
};
