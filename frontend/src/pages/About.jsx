import { motion } from 'framer-motion';
import { Link } from 'react-router-dom';
import Navbar from '../components/Navbar';
import { Database, Zap, BarChart3 } from 'lucide-react';

const About = () => {
  return (
    <div className="min-h-screen bg-dark-900">
      <Navbar />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-20">
        {/* Hero Section */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6 }}
          className="text-center mb-20"
        >
          <h1 className="text-4xl sm:text-5xl font-display font-bold mb-6 text-white">
            About <span className="text-gradient">CLUTCH</span>
          </h1>
          <p className="text-xl text-gray-400 max-w-2xl mx-auto">
            A professional fitness management system built with cutting-edge database architecture
            and intelligent recommendation algorithms.
          </p>
        </motion.div>

        {/* Mission Section */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.2, duration: 0.6 }}
          className="card mb-16"
        >
          <div className="grid md:grid-cols-2 gap-8">
            <div>
              <h2 className="text-3xl font-display font-bold text-white mb-4">Our Mission</h2>
              <p className="text-gray-300 mb-4">
                CLUTCH is a comprehensive fitness management platform designed to revolutionize
                how people approach their fitness goals. Built on enterprise-grade database
                architecture, we provide personalized workouts, nutrition plans, and detailed
                progress analytics.
              </p>
              <p className="text-gray-300">
                Our intelligent recommendation engine uses advanced SQL logic to analyze your
                fitness level, goals, and progress to deliver truly personalized experiences.
              </p>
            </div>
            <div className="bg-dark-800/50 rounded-lg p-8 flex items-center justify-center">
              <div className="text-center">
                <p className="text-5xl font-bold text-primary mb-2">2026</p>
                <p className="text-gray-400">Built with modern technology</p>
              </div>
            </div>
          </div>
        </motion.div>

        {/* Tech Stack */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.4, duration: 0.6 }}
          className="mb-16"
        >
          <h2 className="text-3xl font-display font-bold text-white mb-8 text-center">Technology Stack</h2>

          <div className="grid md:grid-cols-3 gap-8">
            {[
              {
                icon: Database,
                title: 'Advanced Database',
                description: 'MySQL with 3NF normalization, stored procedures, triggers, and intelligent views for powerful data analytics.',
              },
              {
                icon: Zap,
                title: 'Smart Backend',
                description: 'Node.js/Express API with JWT authentication, role-based access control, and comprehensive security features.',
              },
              {
                icon: BarChart3,
                title: 'Modern Frontend',
                description: 'React with Tailwind CSS and Framer Motion for beautiful animations and responsive design.',
              },
            ].map((tech, index) => {
              const Icon = tech.icon;
              return (
                <motion.div
                  key={index}
                  whileHover={{ scale: 1.05 }}
                  className="card"
                >
                  <div className="bg-primary/10 w-12 h-12 rounded-lg flex items-center justify-center mb-4">
                    <Icon className="text-primary" size={24} />
                  </div>
                  <h3 className="font-bold text-white mb-2">{tech.title}</h3>
                  <p className="text-gray-400 text-sm">{tech.description}</p>
                </motion.div>
              );
            })}
          </div>
        </motion.div>

        {/* Features */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.6, duration: 0.6 }}
          className="mb-16"
        >
          <h2 className="text-3xl font-display font-bold text-white mb-8 text-center">What We Offer</h2>

          <div className="grid md:grid-cols-2 gap-4">
            {[
              '✓ Personalized Workout Recommendations',
              '✓ Advanced Progress Analytics',
              '✓ Intelligent Nutrition Planning',
              '✓ BMI & Body Composition Tracking',
              '✓ Real-time Performance Metrics',
              '✓ Goal Management & Tracking',
              '✓ Exercise Video Library',
              '✓ Comprehensive Dashboard',
              '✓ Mobile Responsive Design',
              '✓ Admin Management Tools',
              '✓ Secure Authentication',
              '✓ Detailed Progress Reports',
            ].map((feature, index) => (
              <motion.div
                key={index}
                initial={{ opacity: 0, x: -20 }}
                animate={{ opacity: 1, x: 0 }}
                transition={{ delay: 0.7 + index * 0.05 }}
                className="flex items-center gap-3 text-gray-300"
              >
                <span className="text-success font-bold">{feature.split(' ')[0]}</span>
                <span>{feature.slice(2)}</span>
              </motion.div>
            ))}
          </div>
        </motion.div>

        {/* Stats */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: 1, duration: 0.6 }}
          className="bg-dark-800/50 rounded-lg p-12 text-center mb-16"
        >
          <h2 className="text-3xl font-display font-bold text-white mb-8">By The Numbers</h2>

          <div className="grid md:grid-cols-4 gap-8">
            {[
              { number: '11', label: 'Database Tables' },
              { number: '7', label: 'Stored Procedures' },
              { number: '10', label: 'Analytical Views' },
              { number: '60+', label: 'API Endpoints' },
            ].map((stat, index) => (
              <div key={index}>
                <p className="text-4xl font-bold text-primary mb-2">{stat.number}</p>
                <p className="text-gray-400">{stat.label}</p>
              </div>
            ))}
          </div>
        </motion.div>

        {/* CTA */}
        <motion.div
          initial={{ opacity: 0, scale: 0.95 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ delay: 1.2, duration: 0.6 }}
          className="text-center"
        >
          <h2 className="text-3xl font-display font-bold text-white mb-6">Ready to Start?</h2>
          <p className="text-gray-400 mb-8 max-w-lg mx-auto">
            Join thousands of users who are already transforming their fitness with CLUTCH
          </p>
          <div className="flex flex-col sm:flex-row gap-4 justify-center">
            <Link
              to="/signup"
              className="btn-gradient px-8 py-3 rounded-lg font-bold text-white hover:shadow-lg"
            >
              Get Started Free
            </Link>
            <Link
              to="/login"
              className="px-8 py-3 rounded-lg font-bold text-white border border-primary hover:bg-primary/10 transition-all"
            >
              Sign In
            </Link>
          </div>
        </motion.div>
      </div>
    </div>
  );
};

export default About;
