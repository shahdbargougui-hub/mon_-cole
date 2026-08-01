require('dotenv').config();
const mongoose = require('mongoose');
const path = require('path');

async function main() {
  const MONGO = process.env.MONGO_URI || 'mongodb://localhost:27017/mon_école';
  await mongoose.connect(MONGO, { useNewUrlParser: true, useUnifiedTopology: true });
  const User = require(path.join(__dirname, '..', 'models', 'User'));
  const email = process.argv[2] || 'testmobile@example.com';
  const user = await User.findOneAndUpdate({ email }, { emailVerifie: true }, { new: true });
  if (!user) {
    console.error('User not found:', email);
    process.exit(2);
  }
  console.log('User verified:', user.email);
  await mongoose.disconnect();
}

main().catch(err => { console.error(err); process.exit(1); });
