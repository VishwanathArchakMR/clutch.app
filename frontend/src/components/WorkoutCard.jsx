import { motion } from 'framer-motion';
import { Play, Flame, Dumbbell, Clock } from 'lucide-react';
import { formatDuration } from '../utils/formatters';

const WorkoutCard = ({ workout, onClick, isSelected = false }) => {
  if (!workout) return null;

  const getDifficultyColor = (level) => {
    switch (level?.toLowerCase()) {
      case 'easy':
        return 'bg-green-500';
      case 'medium':
        return 'bg-yellow-500';
      case 'hard':
        return 'bg-orange-500';
      case 'expert':
        return 'bg-red-500';
      default:
        return 'bg-gray-500';
    }
  };

  return (
    <motion.div
      whileHover={{ scale: 1.02 }}
      whileTap={{ scale: 0.98 }}
      onClick={onClick}
      className={`group card card-hover cursor-pointer ${isSelected ? 'ring-2 ring-primary' : ''}`}
    >
      {/* Thumbnail/Video Preview Area */}
      <div className="relative mb-4 h-40 bg-dark-800 rounded-lg overflow-hidden">
        {workout.thumbnail_url ? (
          <img
            src={workout.thumbnail_url}
            alt={workout.name}
            className="w-full h-full object-cover group-hover:scale-110 transition-transform duration-300"
          />
        ) : (
          <div className="w-full h-full bg-gradient-to-br from-primary/30 to-secondary/30 flex items-center justify-center">
            <Dumbbell size={48} className="text-primary/50" />
          </div>
        )}

        {/* Play Button Overlay */}
        {workout.video_url && (
          <div className="absolute inset-0 flex items-center justify-center bg-black/40 opacity-0 group-hover:opacity-100 transition-opacity">
            <div className="bg-primary p-3 rounded-full">
              <Play size={24} className="text-white fill-white" />
            </div>
          </div>
        )}

        {/* Difficulty Badge */}
        <div className={`absolute top-2 right-2 px-2 py-1 rounded-full text-xs font-bold text-white ${getDifficultyColor(workout.difficulty)}`}>
          {workout.difficulty}
        </div>
      </div>

      {/* Workout Info */}
      <h3 className="font-bold text-white mb-2 line-clamp-2">{workout.name}</h3>

      <p className="text-gray-400 text-sm mb-4 line-clamp-2">{workout.description}</p>

      {/* Stats */}
      <div className="grid grid-cols-3 gap-2 text-xs">
        {workout.duration && (
          <div className="flex items-center gap-1 text-gray-300">
            <Clock size={14} />
            <span>{formatDuration(workout.duration)}</span>
          </div>
        )}
        {workout.calories_burned && (
          <div className="flex items-center gap-1 text-gray-300">
            <Flame size={14} />
            <span>{Math.round(workout.calories_burned)} cal</span>
          </div>
        )}
        {workout.muscle_group && (
          <div className="px-2 py-1 bg-dark-800 rounded text-gray-300">
            {workout.muscle_group}
          </div>
        )}
      </div>

      {/* Equipment */}
      {workout.equipment && (
        <div className="mt-3 pt-3 border-t border-dark-700">
          <p className="text-xs text-gray-400">Equipment: <span className="text-gray-300">{workout.equipment}</span></p>
        </div>
      )}
    </motion.div>
  );
};

export default WorkoutCard;
