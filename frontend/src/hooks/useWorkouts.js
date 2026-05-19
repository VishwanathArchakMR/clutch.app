import { useState, useEffect } from 'react';
import { getAllWorkouts, startWorkout, completeWorkout } from '../services/api/workoutAPI';

export const useWorkouts = () => {
  const [workouts, setWorkouts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const fetchWorkouts = async () => {
      try {
        setLoading(true);
        const response = await getAllWorkouts();
        setWorkouts(response.data);
      } catch (err) {
        setError(err.message);
      } finally {
        setLoading(false);
      }
    };

    fetchWorkouts();
  }, []);

  const startCurrentWorkout = async (workoutId) => {
    try {
      const response = await startWorkout(workoutId);
      return response.data;
    } catch (err) {
      setError(err.message);
      throw err;
    }
  };

  const completeCurrentWorkout = async (workoutId, data) => {
    try {
      const response = await completeWorkout(workoutId, data);
      return response.data;
    } catch (err) {
      setError(err.message);
      throw err;
    }
  };

  return {
    workouts,
    loading,
    error,
    startCurrentWorkout,
    completeCurrentWorkout
  };
};
