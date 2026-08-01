const CLOUDFLARE_AI_URL = 'https://livescore.achourahmed709.workers.dev';

async function testConnection() {
  console.log('📡 Testing connection to Cloudflare Workers AI using native fetch...');
  try {
    const response = await fetch(CLOUDFLARE_AI_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ message: 'What is the capital of Tunisia?' })
    });

    const data = await response.json();

    console.log('\n✅ Response received successfully!');
    console.log('--------------------------------------------------');
    console.log(`🤖 Model used: ${data.model_used || 'Not specified'}`);
    console.log(`💬 Reply: ${data.reply}`);
    console.log('--------------------------------------------------');
  } catch (error) {
    console.error('\n❌ Connection failed!');
    console.error('Error message:', error.message);
  }
}

testConnection();
