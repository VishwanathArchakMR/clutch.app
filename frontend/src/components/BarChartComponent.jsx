import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
} from 'recharts';

const BarChartComponent = ({
  data,
  title,
  dataKey = 'value',
  barColor = '#3b82f6',
  xAxisKey = 'name',
}) => {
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
          <p className="text-sm text-white font-bold">{payload[0].payload[xAxisKey]}</p>
          <p className="text-sm text-primary">{payload[0].name}: {Math.round(payload[0].value)}</p>
        </div>
      );
    }
    return null;
  };

  return (
    <div className="card">
      {title && <h3 className="font-bold text-white mb-4">{title}</h3>}

      <ResponsiveContainer width="100%" height={300}>
        <BarChart data={data} margin={{ top: 10, right: 30, left: 0, bottom: 0 }}>
          <CartesianGrid strokeDasharray="3 3" stroke="#374151" />
          <XAxis dataKey={xAxisKey} stroke="#9ca3af" style={{ fontSize: '12px' }} />
          <YAxis stroke="#9ca3af" style={{ fontSize: '12px' }} />
          <Tooltip content={<CustomTooltip />} />
          {Array.isArray(dataKey) ? (
            dataKey.map((key, index) => (
              <Bar
                key={key}
                dataKey={key}
                fill={Array.isArray(barColor) ? barColor[index] : barColor}
                radius={[8, 8, 0, 0]}
              />
            ))
          ) : (
            <Bar dataKey={dataKey} fill={barColor} radius={[8, 8, 0, 0]} />
          )}
        </BarChart>
      </ResponsiveContainer>
    </div>
  );
};

export default BarChartComponent;
