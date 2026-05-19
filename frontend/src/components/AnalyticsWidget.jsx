import React from 'react';
import { LineChart, Line, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from 'recharts';

export default function AnalyticsWidget({ type = 'line', data, title, dataKey = 'value', xAxisKey = 'date' }) {
  if (!data || data.length === 0) {
    return (
      <div className="bg-gray-800 border border-purple-500 rounded-lg p-6">
        <h3 className="text-xl font-bold text-white mb-4">{title}</h3>
        <p className="text-gray-400">No data available</p>
      </div>
    );
  }

  return (
    <div className="bg-gray-800 border border-purple-500 rounded-lg p-6">
      <h3 className="text-xl font-bold text-white mb-4">{title}</h3>
      <ResponsiveContainer width="100%" height={300}>
        {type === 'line' ? (
          <LineChart data={data}>
            <CartesianGrid strokeDasharray="3 3" stroke="#444" />
            <XAxis dataKey={xAxisKey} stroke="#999" />
            <YAxis stroke="#999" />
            <Tooltip contentStyle={{ backgroundColor: '#1a1a1a', border: '1px solid #666' }} />
            <Legend />
            <Line type="monotone" dataKey={dataKey} stroke="#a855f7" strokeWidth={2} />
          </LineChart>
        ) : (
          <BarChart data={data}>
            <CartesianGrid strokeDasharray="3 3" stroke="#444" />
            <XAxis dataKey={xAxisKey} stroke="#999" />
            <YAxis stroke="#999" />
            <Tooltip contentStyle={{ backgroundColor: '#1a1a1a', border: '1px solid #666' }} />
            <Legend />
            <Bar dataKey={dataKey} fill="#a855f7" />
          </BarChart>
        )}
      </ResponsiveContainer>
    </div>
  );
}
