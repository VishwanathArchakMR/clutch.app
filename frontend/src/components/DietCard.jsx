import { motion } from 'framer-motion';
import { Flame, Apple, Droplet } from 'lucide-react';

const DietCard = ({ diet, onClick, isSelected = false }) => {
  if (!diet) return null;

  return (
    <motion.div
      whileHover={{ scale: 1.02 }}
      whileTap={{ scale: 0.98 }}
      onClick={onClick}
      className={`group card card-hover cursor-pointer ${isSelected ? 'ring-2 ring-primary' : ''}`}
    >
      {/* Header with goal indicator */}
      <div className="flex items-start justify-between mb-4">
        <div>
          <h3 className="font-bold text-white mb-1">{diet.name}</h3>
          <p className="text-xs text-gray-400">{diet.description}</p>
        </div>
        <div className="px-2 py-1 bg-primary/20 rounded text-xs font-bold text-primary">
          {diet.goal_type || 'Custom'}
        </div>
      </div>

      {/* Nutrition Overview */}
      <div className="grid grid-cols-3 gap-3 mb-4 p-3 bg-dark-800 rounded-lg">
        <div className="text-center">
          <Flame size={18} className="text-warning mx-auto mb-1" />
          <p className="text-xs text-gray-400 mb-1">Calories</p>
          <p className="font-bold text-white">{Math.round(diet.daily_calories)}</p>
        </div>

        <div className="text-center">
          <Apple size={18} className="text-success mx-auto mb-1" />
          <p className="text-xs text-gray-400 mb-1">Carbs</p>
          <p className="font-bold text-white">{Math.round(diet.carbs_grams || 0)}g</p>
        </div>

        <div className="text-center">
          <Droplet size={18} className="text-primary mx-auto mb-1" />
          <p className="text-xs text-gray-400 mb-1">Protein</p>
          <p className="font-bold text-white">{Math.round(diet.protein_grams || 0)}g</p>
        </div>
      </div>

      {/* Macro Distribution */}
      <div className="space-y-2 mb-4">
        <p className="text-xs font-bold text-gray-300 mb-2">Macro Split</p>

        {/* Protein */}
        <div>
          <div className="flex justify-between mb-1">
            <span className="text-xs text-gray-400">Protein</span>
            <span className="text-xs font-bold text-primary">
              {diet.protein_grams ? `${Math.round(diet.protein_grams)}g` : '-'}
            </span>
          </div>
          <div className="w-full bg-dark-800 rounded-full h-2">
            <div
              className="bg-primary h-2 rounded-full"
              style={{ width: `${Math.min((diet.protein_grams / (diet.daily_calories / 4)) * 100 || 0, 100)}%` }}
            ></div>
          </div>
        </div>

        {/* Carbs */}
        <div>
          <div className="flex justify-between mb-1">
            <span className="text-xs text-gray-400">Carbs</span>
            <span className="text-xs font-bold text-success">
              {diet.carbs_grams ? `${Math.round(diet.carbs_grams)}g` : '-'}
            </span>
          </div>
          <div className="w-full bg-dark-800 rounded-full h-2">
            <div
              className="bg-success h-2 rounded-full"
              style={{ width: `${Math.min((diet.carbs_grams / (diet.daily_calories / 4)) * 100 || 0, 100)}%` }}
            ></div>
          </div>
        </div>

        {/* Fats */}
        <div>
          <div className="flex justify-between mb-1">
            <span className="text-xs text-gray-400">Fats</span>
            <span className="text-xs font-bold text-warning">
              {diet.fats_grams ? `${Math.round(diet.fats_grams)}g` : '-'}
            </span>
          </div>
          <div className="w-full bg-dark-800 rounded-full h-2">
            <div
              className="bg-warning h-2 rounded-full"
              style={{ width: `${Math.min((diet.fats_grams / (diet.daily_calories / 9)) * 100 || 0, 100)}%` }}
            ></div>
          </div>
        </div>
      </div>

      {/* Status */}
      {diet.is_active !== false && (
        <div className="text-xs text-success font-bold">
          ✓ Active Plan
        </div>
      )}
    </motion.div>
  );
};

export default DietCard;
