import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import Navbar from '../components/Navbar';
import { ArrowLeft } from 'lucide-react';

const NotFound = () => {
  return (
    <div className="min-h-screen bg-dark-900">
      <Navbar />

      <div className="flex items-center justify-center min-h-[calc(100vh-64px)] px-4">
        <motion.div
          initial={{ opacity: 0, scale: 0.9 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ duration: 0.6 }}
          className="text-center"
        >
          <h1 className="text-6xl font-display font-bold text-primary mb-4">404</h1>
          <h2 className="text-4xl font-display font-bold text-white mb-4">Page Not Found</h2>
          <p className="text-gray-400 mb-8 max-w-lg">
            The page you're looking for doesn't exist. It might have been moved or deleted.
          </p>

          <Link
            to="/"
            className="inline-flex items-center gap-2 btn-gradient px-8 py-3 rounded-lg font-bold text-white hover:shadow-lg"
          >
            <ArrowLeft size={20} />
            Go Back Home
          </Link>
        </motion.div>
      </div>
    </div>
  );
};

export default NotFound;
