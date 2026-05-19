import { motion } from 'framer-motion';
import { Play, Flame, Dumbbell, Target } from 'lucide-react';

const ExerciseCard = ({ exercise, onClick, isSelected = false }) => {
  if (!exercise) return null;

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
      {/* Video Preview */}
      <div className="relative mb-4 h-48 bg-dark-800 rounded-lg overflow-hidden">
        {exercise.video_url ? (
          <video
            src={exercise.video_url}
            className="w-full h-full object-cover group-hover:scale-110 transition-transform duration-300"
          />
        ) : (
          <div className="w-full h-full bg-gradient-to-br from-primary/30 to-secondary/30 flex items-center justify-center">
            <Dumbbell size={48} className="text-primary/50" />
          </div>
        )}

        {/* Play Button */}
        {exercise.video_url && (
          <div className="absolute inset-0 flex items-center justify-center bg-black/40 opacity-0 group-hover:opacity-100 transition-opacity">
            <div className="bg-primary p-3 rounded-full">
              <Play size={24} className="text-white fill-white" />
            </div>
          </div>
        )}

        {/* Difficulty Badge */}
        <div className={`absolute top-2 right-2 px-2 py-1 rounded-full text-xs font-bold text-white ${getDifficultyColor(exercise.difficulty)}`}>
          {exercise.difficulty}
        </div>
      </div>

      {/* Exercise Info */}
      <h3 className="font-bold text-white mb-1">{exercise.name}</h3>

      <p className="text-gray-400 text-sm mb-3 line-clamp-2">{exercise.instructions}</p>

      {/* Details Grid */}
      <div className="space-y-2 text-sm">
        <div className="flex items-center gap-2">
          <Target size={16} className="text-primary" />
          <span className="text-gray-300">{exercise.muscle_group}</span>
        </div>

        {exercise.calories_burned && (
          <div className="flex items-center gap-2">
            <Flame size={16} className="text-warning" />
            <span className="text-gray-300">{Math.round(exercise.calories_burned)} cal/min</span>
          </div>
        )}

        {exercise.equipment && (
          <div className="flex items-center gap-2">
            <Dumbbell size={16} className="text-secondary" />
            <span className="text-gray-300">{exercise.equipment}</span>
          </div>
        )}
      </div>

      {/* Reps/Sets Info */}
      {(exercise.reps || exercise.sets) && (
        <div className="mt-3 pt-3 border-t border-dark-700 grid grid-cols-2 gap-2 text-xs">
          {exercise.sets && (
            <div className="px-2 py-1 bg-dark-800 rounded text-center">
              <p className="text-gray-400">Sets</p>
              <p className="text-white font-bold">{exercise.sets}</p>
            </div>
          )}
          {exercise.reps && (
            <div className="px-2 py-1 bg-dark-800 rounded text-center">
              <p className="text-gray-400">Reps</p>
              <p className="text-white font-bold">{exercise.reps}</p>
            </div>
          )}
        </div>
      )}
    </motion.div>
  );
};

export default ExerciseCard;
