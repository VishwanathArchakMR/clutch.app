import { useState, useEffect } from 'react';
import { getAllExercises, searchExercises as searchAPI } from '../services/api/exerciseAPI';

export const useExercises = () => {
  const [exercises, setExercises] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const fetchExercises = async () => {
      try {
        setLoading(true);
        const response = await getAllExercises();
        setExercises(response.data);
      } catch (err) {
        setError(err.message);
      } finally {
        setLoading(false);
      }
    };

    fetchExercises();
  }, []);

  const searchExercises = (term) => {
    return exercises.filter(ex =>
      ex.name.toLowerCase().includes(term.toLowerCase())
    );
  };

  const filterByMuscle = (exs, muscle) => {
    return exs.filter(ex => ex.muscle_name === muscle);
  };

  const filterByDifficulty = (exs, difficulty) => {
    return exs.filter(ex => ex.difficulty_level === difficulty);
  };

  return {
    exercises,
    loading,
    error,
    searchExercises,
    filterByMuscle,
    filterByDifficulty
  };
};
