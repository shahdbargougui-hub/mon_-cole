const mongoose = require('mongoose');

const otpSchema = new mongoose.Schema(
  {
    email: { type: String, required: true, lowercase: true, trim: true },
    code: { type: String, required: true },
    type: {
      type: String,
      enum: ['verification', 'reinitialisation'],
      required: true,
    },
    utilise: { type: Boolean, default: false },
    expireA: {
      type: Date,
      default: () => new Date(Date.now() + 10 * 60 * 1000), // 10 minutes
    },
  },
  { timestamps: true }
);

// Auto-suppression par MongoDB une fois expiré (TTL index)
otpSchema.index({ expireA: 1 }, { expireAfterSeconds: 0 });

module.exports = mongoose.model('OTP', otpSchema);
