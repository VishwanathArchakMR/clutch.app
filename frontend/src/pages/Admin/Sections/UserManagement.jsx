import React, { useEffect, useState } from 'react';
import { Users } from 'lucide-react';
import { motion } from 'framer-motion';
import { getAllUsers, updateUserRole, deactivateUser } from '../../../services/api/adminAPI';

export default function UserManagement() {
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);

  const loadUsers = async () => {
    setLoading(true);
    try {
      const res = await getAllUsers(1, 50);
      setUsers(res.data?.data || []);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { loadUsers(); }, []);

  const promote = async (userId, currentRole) => {
    await updateUserRole(userId, currentRole === 'admin' ? 'user' : 'admin');
    loadUsers();
  };

  const deactivate = async (userId) => {
    await deactivateUser(userId);
    loadUsers();
  };

  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.6 }} className="bg-gray-800 border border-purple-500 rounded-lg p-6">
      <h3 className="font-bold text-white flex items-center gap-2 text-xl mb-6"><Users size={20} />Manage Users</h3>

      {loading ? <p className="text-gray-400">Loading...</p> : (
        <div className="overflow-x-auto">
          <table className="w-full">
            <thead>
              <tr className="border-b border-purple-500">
                <th className="text-left py-3 px-4 font-bold text-gray-300">Name</th>
                <th className="text-left py-3 px-4 font-bold text-gray-300">Email</th>
                <th className="text-left py-3 px-4 font-bold text-gray-300">Role</th>
                <th className="text-left py-3 px-4 font-bold text-gray-300">Status</th>
                <th className="text-left py-3 px-4 font-bold text-gray-300">Actions</th>
              </tr>
            </thead>
            <tbody>
              {users.map((user) => (
                <tr key={user.user_id} className="border-b border-purple-500 hover:bg-gray-700 transition-colors">
                  <td className="py-3 px-4 text-white">{user.name}</td>
                  <td className="py-3 px-4 text-gray-300">{user.email}</td>
                  <td className="py-3 px-4 text-gray-300">{user.role}</td>
                  <td className="py-3 px-4"><span className={`inline-block px-2 py-1 rounded text-xs font-bold ${user.is_active ? 'bg-green-900 text-green-400' : 'bg-red-900 text-red-400'}`}>{user.is_active ? 'Active' : 'Inactive'}</span></td>
                  <td className="py-3 px-4 flex gap-2">
                    <button onClick={() => promote(user.user_id, user.role)} className="text-purple-400 hover:text-purple-300 text-sm">{user.role === 'admin' ? 'Make User' : 'Make Admin'}</button>
                    <button onClick={() => deactivate(user.user_id)} className="text-red-400 hover:text-red-300 text-sm">Deactivate</button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </motion.div>
  );
}
