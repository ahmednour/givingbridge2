const User = require('../models/User');
const { sequelize } = require('../config/db');

async function updateDemoNames() {
  try {
    await sequelize.sync();

    console.log('🔄 Updating demo user names to Arabic...');

    // Update demo donor name
    const donor = await User.findOne({ where: { email: 'demo@example.com' } });
    if (donor) {
      await donor.update({ name: 'متبرع تجريبي' });
      console.log('✅ Updated demo donor name to: متبرع تجريبي');
    } else {
      console.log('⚠️  Demo donor not found');
    }

    // Update demo receiver name
    const receiver = await User.findOne({ where: { email: 'receiver@example.com' } });
    if (receiver) {
      await receiver.update({ name: 'مستقبل تجريبي' });
      console.log('✅ Updated demo receiver name to: مستقبل تجريبي');
    } else {
      console.log('⚠️  Demo receiver not found');
    }

    // Update admin name
    const admin = await User.findOne({ where: { email: 'admin@givingbridge.com' } });
    if (admin) {
      await admin.update({ name: 'مدير النظام' });
      console.log('✅ Updated admin name to: مدير النظام');
    } else {
      console.log('⚠️  Admin not found');
    }

    console.log('🎉 Demo user names updated successfully!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Error updating demo user names:', error);
    process.exit(1);
  }
}

updateDemoNames();
