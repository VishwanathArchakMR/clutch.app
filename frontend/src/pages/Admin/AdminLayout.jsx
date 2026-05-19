import React from 'react';

export default function AdminLayout({ children }) {
  // ProtectedRoute in App.jsx already checks admin role
  // No need for duplicate check here
  return (
    <div className="min-h-screen bg-gray-900">
      {children}
    </div>
  );
}
