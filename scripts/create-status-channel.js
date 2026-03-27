#!/usr/bin/env node
// Create #status channel under System category in ACME Thought Mill

const https = require('https');
const { getDiscordBotToken } = require('./discord-env.js');

const BOT_TOKEN = getDiscordBotToken();
const GUILD_ID = '1486059677912531034';
const SYSTEM_CATEGORY_ID = '1486084463044722881'; // 🤖 SYSTEM category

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

async function createStatusChannel() {
  try {
    console.log('Creating #status channel under 🤖 SYSTEM category...');
    
    const response = await discordRequest('POST', `/guilds/${GUILD_ID}/channels`, {
      name: 'status',
      type: 0, // Text channel
      topic: '📊 System health and status reports from Agent Scotty',
      parent_id: SYSTEM_CATEGORY_ID,
      position: 1,
    });

    console.log(`✅ #status channel created!`);
    console.log(`Channel ID: ${response.id}`);
    
    // Save channel ID
    const fs = require('fs');
    const configPath = '/Users/rob/.openclaw/workspace/discord/channel-ids.json';
    const config = JSON.parse(fs.readFileSync(configPath, 'utf-8'));
    config['status'] = response.id;
    fs.writeFileSync(configPath, JSON.stringify(config, null, 2));
    
    console.log(`✅ Saved to channel-ids.json`);
  } catch (error) {
    console.error('❌ Failed to create channel:', error.message);
    process.exit(1);
  }
}

createStatusChannel();
