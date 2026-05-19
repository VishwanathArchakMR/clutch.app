import React, { useState } from 'react';
import AdminLayout from './AdminLayout';
import AdminSidebar from './AdminSidebar';
import DashboardOverview from './Sections/DashboardOverview';
import UserManagement from './Sections/UserManagement';
import WorkoutManager from './Sections/WorkoutManager';
import DietManager from './Sections/DietManager';
import RecommendationManager from './Sections/RecommendationManager';
import AnalyticsSection from './Sections/AnalyticsSection';
import SettingsSection from './Sections/SettingsSection';

export default function AdminDashboard() {
  const [activeSection, setActiveSection] = useState('dashboard');

  const sections = {
    dashboard: <DashboardOverview />,
    users: <UserManagement />,
    workouts: <WorkoutManager />,
    diets: <DietManager />,
    recommendations: <RecommendationManager />,
    analytics: <AnalyticsSection />,
    settings: <SettingsSection />,
  };

  return (
    <AdminLayout>
      <div className="flex">
        <AdminSidebar activeSection={activeSection} setActiveSection={setActiveSection} />
        <div className="flex-1 ml-64 p-8">
          {sections[activeSection]}
        </div>
      </div>
    </AdminLayout>
  );
}
