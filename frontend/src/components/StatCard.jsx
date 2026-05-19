import { motion } from 'framer-motion';

const StatCard = ({ icon: Icon, label, value, unit = '', change = null, color = 'primary' }) => {
  const colorClasses = {
    primary: 'text-primary',
    success: 'text-success',
    warning: 'text-warning',
    danger: 'text-danger',
  };

  const bgClasses = {
    primary: 'bg-primary/10',
    success: 'bg-success/10',
    warning: 'bg-warning/10',
    danger: 'bg-danger/10',
  };

  return (
    <motion.div
      whileHover={{ scale: 1.02 }}
      className="card"
    >
      <div className="flex items-start justify-between">
        <div>
          <p className="text-gray-400 text-sm font-medium mb-2">{label}</p>
          <div className="flex items-baseline gap-2">
            <h3 className="text-3xl font-bold text-white">{value}</h3>
            {unit && <span className="text-gray-400 text-sm">{unit}</span>}
          </div>
          {change && (
            <p className={`text-xs mt-2 ${change > 0 ? 'text-success' : 'text-danger'}`}>
              {change > 0 ? '+' : ''}{change}% vs last month
            </p>
          )}
        </div>
        {Icon && (
          <div className={`${bgClasses[color]} p-3 rounded-lg`}>
            <Icon className={`${colorClasses[color]} w-6 h-6`} />
          </div>
        )}
      </div>
    </motion.div>
  );
};

export default StatCard;
