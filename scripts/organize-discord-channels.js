#!/usr/bin/env node
// Organize ACME Thought Mill Discord channels into categories

const https = require('https');
const fs = require('fs');
const { getDiscordBotToken } = require('./discord-env.js');

const BOT_TOKEN = getDiscordBotToken();
const GUILD_ID = '1486059677912531034';
const CHANNEL_IDS = JSON.parse(fs.readFileSync('/Users/rob/.openclaw/workspace/discord/channel-ids.json'));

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

async function createCategory(name, position) {
  const response = await discordRequest('POST', `/guilds/${GUILD_ID}/channels`, {
    name: name,
    type: 4, // Category type
    position: position,
  });
  return response.id;
}

async function moveChannelToCategory(channelId, categoryId, position) {
  await discordRequest('PATCH', `/channels/${channelId}`, {
    parent_id: categoryId,
    position: position,
  });
}

async function main() {
  console.log('🏗️  Organizing ACME Thought Mill channels into categories...\n');

  try {
    // Create categories
    console.log('Creating categories...');
    
    const researchCategory = await createCategory('📊 RESEARCH', 0);
    console.log(`✓ Created "📊 RESEARCH" category: ${researchCategory}`);
    await new Promise(resolve => setTimeout(resolve, 500));

    const controlCategory = await createCategory('⚙️ CONTROL', 1);
    console.log(`✓ Created "⚙️ CONTROL" category: ${controlCategory}`);
    await new Promise(resolve => setTimeout(resolve, 500));

    const systemCategory = await createCategory('🤖 SYSTEM', 2);
    console.log(`✓ Created "🤖 SYSTEM" category: ${systemCategory}`);
    await new Promise(resolve => setTimeout(resolve, 500));

    // Move channels into categories
    console.log('\nOrganizing channels...');

    // Research category
    await moveChannelToCategory(CHANNEL_IDS['research-briefs'], researchCategory, 0);
    console.log('✓ Moved #research-briefs to 📊 RESEARCH');
    await new Promise(resolve => setTimeout(resolve, 500));

    await moveChannelToCategory(CHANNEL_IDS['deep-dives'], researchCategory, 1);
    console.log('✓ Moved #deep-dives to 📊 RESEARCH');
    await new Promise(resolve => setTimeout(resolve, 500));

    await moveChannelToCategory(CHANNEL_IDS['market-watch'], researchCategory, 2);
    console.log('✓ Moved #market-watch to 📊 RESEARCH');
    await new Promise(resolve => setTimeout(resolve, 500));

    await moveChannelToCategory(CHANNEL_IDS['knowledge-base'], researchCategory, 3);
    console.log('✓ Moved #knowledge-base to 📊 RESEARCH');
    await new Promise(resolve => setTimeout(resolve, 500));

    // Control category
    await moveChannelToCategory(CHANNEL_IDS['command-center'], controlCategory, 0);
    console.log('✓ Moved #command-center to ⚙️ CONTROL');
    await new Promise(resolve => setTimeout(resolve, 500));

    await moveChannelToCategory(CHANNEL_IDS['ideas-inbox'], controlCategory, 1);
    console.log('✓ Moved #ideas-inbox to ⚙️ CONTROL');
    await new Promise(resolve => setTimeout(resolve, 500));

    // System category
    await moveChannelToCategory(CHANNEL_IDS['automation-logs'], systemCategory, 0);
    console.log('✓ Moved #automation-logs to 🤖 SYSTEM');

    console.log('\n✅ Channel organization complete!\n');
    console.log('Discord structure:');
    console.log('├── 📊 RESEARCH');
    console.log('│   ├── #research-briefs');
    console.log('│   ├── #deep-dives');
    console.log('│   ├── #market-watch');
    console.log('│   └── #knowledge-base');
    console.log('├── ⚙️ CONTROL');
    console.log('│   ├── #command-center');
    console.log('│   └── #ideas-inbox');
    console.log('└── 🤖 SYSTEM');
    console.log('    └── #automation-logs');

  } catch (error) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
}

main();
