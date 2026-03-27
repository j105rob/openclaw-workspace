#!/usr/bin/env node
// Set Discord bot avatar

const https = require('https');
const fs = require('fs');
const { getDiscordBotToken } = require('./discord-env.js');

const BOT_TOKEN = getDiscordBotToken();
const AVATAR_PATH = '/Users/rob/.openclaw/workspace/discord/agent-smith-avatar.jpg';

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

async function setAvatar() {
  console.log('🎨 Setting Discord bot avatar...');
  
  // Read image and convert to base64
  const imageBuffer = fs.readFileSync(AVATAR_PATH);
  const base64Image = imageBuffer.toString('base64');
  const dataUri = `data:image/jpeg;base64,${base64Image}`;
  
  try {
    const result = await discordRequest('PATCH', '/users/@me', {
      avatar: dataUri
    });
    
    console.log('✅ Avatar updated successfully!');
    console.log(`Bot: ${result.username}#${result.discriminator}`);
  } catch (error) {
    console.error('❌ Failed to set avatar:', error.message);
    process.exit(1);
  }
}

setAvatar();
