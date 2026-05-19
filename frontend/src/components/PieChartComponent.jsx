import {
  PieChart,
  Pie,
  Cell,
  ResponsiveContainer,
  Legend,
  Tooltip,
} from 'recharts';

const COLORS = ['#3b82f6', '#10b981', '#f59e0b', '#ef4444', '#8b5cf6'];

const PieChartComponent = ({ data, title, centerLabel = null }) => {
  if (!data || data.length === 0) {
    return (
      <div className="card flex items-center justify-center h-80">
        <p className="text-gray-400">No data available</p>
      </div>
    );
  }

  const CustomTooltip = ({ active, payload }) => {
    if (active && payload && payload.length) {
      return (
        <div className="bg-dark-800 p-2 rounded border border-dark-700">
          <p className="text-sm text-white font-bold">{payload[0].name}</p>
          <p className="text-sm" style={{ color: payload[0].fill }}>
            {Math.round(payload[0].value)}
          </p>
        </div>
      );
    }
    return null;
  };

  const total = data.reduce((sum, item) => sum + item.value, 0);

  return (
    <div className="card">
      {title && <h3 className="font-bold text-white mb-4">{title}</h3>}

      <ResponsiveContainer width="100%" height={300}>
        <PieChart>
          <Pie
            data={data}
            cx="50%"
            cy="50%"
            labelLine={false}
            outerRadius={80}
            fill="#8884d8"
            dataKey="value"
            label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}
          >
            {data.map((entry, index) => (
              <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
            ))}
          </Pie>
          <Tooltip content={<CustomTooltip />} />
          <Legend />
        </PieChart>
      </ResponsiveContainer>

      {centerLabel && (
        <div className="text-center mt-4">
          <p className="text-gray-400 text-sm">{centerLabel.label}</p>
          <p className="text-white font-bold text-lg">{Math.round(total)}</p>
        </div>
      )}
    </div>
  );
};

export default PieChartComponent;
