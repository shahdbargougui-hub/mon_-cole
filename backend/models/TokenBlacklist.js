const mongoose = require('mongoose');

const tokenBlacklistSchema = new mongoose.Schema(
  {
    token: { type: String, required: true, unique: true },
    expireA: { type: Date, required: true },
  },
  { timestamps: true }
);

// TTL Index : MongoDB supprime automatiquement les jetons expiré
tokenBlacklistSchema.index({ expireA: 1 }, { expireAfterSeconds: 0 });

module.exports = mongoose.model('TokenBlacklist', tokenBlacklistSchema);
