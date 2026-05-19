import React from 'react';
import {
  BarChart3, Users, Activity, Apple, Zap,
  Settings, LogOut, Home
} from 'lucide-react';
import { useAuth } from '../../hooks/useAuth';

export default function AdminSidebar({ activeSection, setActiveSection }) {
  const { logout } = useAuth();

  const menuItems = [
    { icon: Home, label: 'Dashboard', id: 'dashboard' },
    { icon: Users, label: 'Users', id: 'users' },
    { icon: Activity, label: 'Workouts', id: 'workouts' },
    { icon: Apple, label: 'Diets', id: 'diets' },
    { icon: Zap, label: 'Recommendations', id: 'recommendations' },
    { icon: BarChart3, label: 'Analytics', id: 'analytics' },
    { icon: Settings, label: 'Settings', id: 'settings' },
  ];

  return (
    <div className="w-64 bg-gray-800 border-r border-purple-500 p-6 min-h-screen fixed left-0 top-0 overflow-y-auto">
      <h1 className="text-2xl font-bold text-white mb-8 bg-gradient-to-r from-purple-400 to-pink-600 bg-clip-text text-transparent">
        CLUTCH Admin
      </h1>

      <nav className="space-y-2">
        {menuItems.map(item => (
          <button
            key={item.id}
            onClick={() => setActiveSection(item.id)}
            className={`w-full flex items-center gap-3 px-4 py-3 rounded-lg transition ${
              activeSection === item.id
                ? 'bg-purple-600 text-white'
                : 'text-gray-400 hover:bg-gray-700'
            }`}
          >
            <item.icon size={20} />
            <span>{item.label}</span>
          </button>
        ))}
      </nav>

      <button
        onClick={logout}
        className="w-full mt-12 flex items-center gap-3 px-4 py-3 rounded-lg text-red-400 hover:bg-red-900 hover:bg-opacity-20 transition"
      >
        <LogOut size={20} />
        <span>Logout</span>
      </button>
    </div>
  );
}
