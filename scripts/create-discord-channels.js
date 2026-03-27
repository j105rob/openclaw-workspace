#!/usr/bin/env node
// Create ACME Thought Mill Discord channels

const https = require('https');
const { getDiscordBotToken } = require('./discord-env.js');

const BOT_TOKEN = getDiscordBotToken();
const GUILD_ID = '1486059677912531034';

const channels = [
  { name: 'research-briefs', topic: '📊 Daily AI moat research drops here', position: 0 },
  { name: 'deep-dives', topic: '🔬 Long-form company analysis', position: 1 },
  { name: 'command-center', topic: '⚙️ Your control panel', position: 2, exists: true, id: '1486059678675898476' },
  { name: 'market-watch', topic: '📈 Real-time market alerts', position: 3 },
  { name: 'automation-logs', topic: '🤖 Background task logs', position: 4 },
  { name: 'ideas-inbox', topic: '💡 Drop ideas, I\'ll research them', position: 5 },
  { name: 'knowledge-base', topic: '📚 Evergreen reference docs', position: 6 },
];

function discordRequest(method, path, data = null) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: 'discord.com',
      port: 443,
      path: `/api/v10${path}`,
      method: method,
      headers: {
        'Authorization': `Bot ${BOT_TOKEN}`,
        'Content-Type': 'application/json',
      }
    };

    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          resolve(JSON.parse(body || '{}'));
        } else {
          reject(new Error(`HTTP ${res.statusCode}: ${body}`));
        }
      });
    });

    req.on('error', reject);
    if (data) req.write(JSON.stringify(data));
    req.end();
  });
}

async function main() {
  console.log('🏭 Creating ACME Thought Mill channels...\n');

  const results = {};

  for (const channel of channels) {
    if (channel.exists) {
      console.log(`✓ ${channel.name}: ${channel.id} (already exists)`);
      results[channel.name] = channel.id;
      continue;
    }

    try {
      const response = await discordRequest('POST', `/guilds/${GUILD_ID}/channels`, {
        name: channel.name,
        type: 0, // Text channel
        topic: channel.topic,
        position: channel.position,
      });

      console.log(`✓ ${channel.name}: ${response.id}`);
      results[channel.name] = response.id;
      
      // Rate limit: wait 500ms between creations
      await new Promise(resolve => setTimeout(resolve, 500));
    } catch (error) {
      console.error(`✗ ${channel.name}: ${error.message}`);
    }
  }

  console.log('\n📋 Channel IDs:\n');
  console.log(JSON.stringify(results, null, 2));
  
  // Save to config file
  const fs = require('fs');
  const configPath = '/Users/rob/.openclaw/workspace/discord/channel-ids.json';
  fs.writeFileSync(configPath, JSON.stringify(results, null, 2));
  console.log(`\n✅ Saved to: ${configPath}`);
}

main().catch(console.error);
