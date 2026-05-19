import React, { useState } from 'react';
import { Settings, Save } from 'lucide-react';
import { motion } from 'framer-motion';

export default function SettingsSection() {
  const [settings, setSettings] = useState({
    appName: 'CLUTCH Fitness',
    maintenanceMode: false,
    maxUsersDaily: 1000,
    recommendationEngineEnabled: true,
    videoStorageLimit: 1000,
  });

  const handleChange = (key, value) => {
    setSettings({ ...settings, [key]: value });
  };

  const handleSave = () => {
    console.log('Saving settings:', settings);
    // Call API to save settings
    alert('Settings saved successfully!');
  };

  return (
    <motion.div
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.6 }}
    >
      <div className="flex items-center gap-2 mb-8">
        <h2 className="text-3xl font-bold text-white flex items-center gap-2">
          <Settings size={28} />
          Settings & Configuration
        </h2>
      </div>

      <div className="bg-gray-800 border border-purple-500 rounded-lg p-8 max-w-2xl">
        <div className="space-y-6">
          {/* App Name */}
          <div>
            <label className="block text-white font-semibold mb-2">Application Name</label>
            <input
              type="text"
              value={settings.appName}
              onChange={(e) => handleChange('appName', e.target.value)}
              className="w-full px-4 py-2 bg-gray-700 border border-purple-500 rounded text-white focus:outline-none focus:border-purple-400"
            />
            <p className="text-gray-400 text-sm mt-1">The name displayed across the application</p>
          </div>

          {/* Maintenance Mode */}
          <div>
            <label className="flex items-center gap-3">
              <input
                type="checkbox"
                checked={settings.maintenanceMode}
                onChange={(e) => handleChange('maintenanceMode', e.target.checked)}
                className="w-5 h-5 accent-purple-600"
              />
              <span className="text-white font-semibold">Maintenance Mode</span>
            </label>
            <p className="text-gray-400 text-sm mt-1">Put the application in maintenance mode</p>
          </div>

          {/* Max Users Daily */}
          <div>
            <label className="block text-white font-semibold mb-2">Max New Users Per Day</label>
            <input
              type="number"
              value={settings.maxUsersDaily}
              onChange={(e) => handleChange('maxUsersDaily', parseInt(e.target.value))}
              className="w-full px-4 py-2 bg-gray-700 border border-purple-500 rounded text-white focus:outline-none focus:border-purple-400"
            />
            <p className="text-gray-400 text-sm mt-1">Limit on new user registrations per day</p>
          </div>

          {/* Recommendation Engine */}
          <div>
            <label className="flex items-center gap-3">
              <input
                type="checkbox"
                checked={settings.recommendationEngineEnabled}
                onChange={(e) => handleChange('recommendationEngineEnabled', e.target.checked)}
                className="w-5 h-5 accent-purple-600"
              />
              <span className="text-white font-semibold">Enable Recommendation Engine</span>
            </label>
            <p className="text-gray-400 text-sm mt-1">Enable personalized workout & diet recommendations</p>
          </div>

          {/* Video Storage Limit */}
          <div>
            <label className="block text-white font-semibold mb-2">Video Storage Limit (GB)</label>
            <input
              type="number"
              value={settings.videoStorageLimit}
              onChange={(e) => handleChange('videoStorageLimit', parseInt(e.target.value))}
              className="w-full px-4 py-2 bg-gray-700 border border-purple-500 rounded text-white focus:outline-none focus:border-purple-400"
            />
            <p className="text-gray-400 text-sm mt-1">Maximum storage for exercise videos on Cloudinary</p>
          </div>

          {/* Save Button */}
          <button
            onClick={handleSave}
            className="w-full mt-8 flex items-center justify-center gap-2 px-6 py-3 bg-purple-600 hover:bg-purple-700 text-white font-bold rounded-lg transition"
          >
            <Save size={20} />
            Save Settings
          </button>
        </div>
      </div>
    </motion.div>
  );
}
