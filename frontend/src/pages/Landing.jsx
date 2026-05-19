import { Link } from 'react-router-dom';
import { motion } from 'framer-motion';
import { ArrowRight, Zap, TrendingUp, Target, Users } from 'lucide-react';
import Navbar from '../components/Navbar';

const Landing = () => {
  const features = [
    {
      icon: Target,
      title: 'Smart Workouts',
      description: 'AI-powered workout recommendations based on your goals and fitness level',
    },
    {
      icon: TrendingUp,
      title: 'Progress Tracking',
      description: 'Track your progress with detailed analytics and visual charts',
    },
    {
      icon: Zap,
      title: 'Personalized Plans',
      description: 'Custom diet and workout plans tailored to your needs',
    },
    {
      icon: Users,
      title: 'Community',
      description: 'Connect with others and achieve your fitness goals together',
    },
  ];

  const containerVariants = {
    hidden: { opacity: 0 },
    visible: {
      opacity: 1,
      transition: {
        staggerChildren: 0.1,
        delayChildren: 0.2,
      },
    },
  };

  const itemVariants = {
    hidden: { opacity: 0, y: 20 },
    visible: {
      opacity: 1,
      y: 0,
      transition: { duration: 0.8 },
    },
  };

  return (
    <div className="min-h-screen bg-dark-900">
      <Navbar />

      {/* Hero Section */}
      <section className="relative py-20 px-4 sm:px-6 lg:px-8 overflow-hidden">
        {/* Background decorations */}
        <div className="absolute inset-0 overflow-hidden">
          <div className="absolute w-96 h-96 bg-primary/10 rounded-full -top-40 -right-40 blur-3xl"></div>
          <div className="absolute w-96 h-96 bg-secondary/10 rounded-full -bottom-40 -left-40 blur-3xl"></div>
        </div>

        <div className="max-w-7xl mx-auto relative z-10">
          <motion.div
            variants={containerVariants}
            initial="hidden"
            animate="visible"
            className="text-center"
          >
            <motion.h1
              variants={itemVariants}
              className="text-5xl sm:text-6xl font-display font-bold mb-6 text-white"
            >
              Your Fitness,{' '}
              <span className="text-gradient">Reimagined</span>
            </motion.h1>

            <motion.p
              variants={itemVariants}
              className="text-xl text-gray-400 mb-8 max-w-2xl mx-auto"
            >
              CLUTCH is your all-in-one fitness management platform. Get personalized
              workouts, track your progress, and achieve your goals with precision.
            </motion.p>

            <motion.div
              variants={itemVariants}
              className="flex flex-col sm:flex-row gap-4 justify-center"
            >
              <Link
                to="/signup"
                className="btn-gradient px-8 py-3 rounded-lg font-bold text-white flex items-center justify-center gap-2 hover:shadow-lg"
              >
                Get Started <ArrowRight size={20} />
              </Link>
              <Link
                to="/about"
                className="px-8 py-3 rounded-lg font-bold text-white border border-primary hover:bg-primary/10 transition-all"
              >
                Learn More
              </Link>
            </motion.div>
          </motion.div>

          {/* Dashboard Preview */}
          <motion.div
            initial={{ opacity: 0, y: 40 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.6, duration: 1 }}
            className="mt-20 rounded-xl overflow-hidden border border-dark-700 shadow-2xl bg-gradient-to-br from-dark-800 to-dark-900 p-8"
          >
            <div className="space-y-4">
              {/* Header */}
              <div className="h-4 bg-gradient-to-r from-primary to-secondary rounded w-1/3 opacity-60"></div>

              {/* Stats Cards */}
              <div className="grid grid-cols-4 gap-4 py-4">
                {[1, 2, 3, 4].map((i) => (
                  <div key={i} className="bg-dark-700/50 backdrop-blur h-24 rounded-lg border border-dark-600/50 flex items-end justify-center pb-3">
                    <div className="bg-primary/20 h-12 w-8 rounded-sm"></div>
                  </div>
                ))}
              </div>

              {/* Chart Preview */}
              <div className="h-40 bg-dark-700/30 rounded-lg border border-dark-600/50 flex items-end justify-around px-4 pb-4">
                {[20, 40, 35, 50, 45, 55, 60].map((height, i) => (
                  <div
                    key={i}
                    className="w-4 bg-gradient-to-t from-primary to-secondary rounded-t"
                    style={{ height: `${height}%` }}
                  ></div>
                ))}
              </div>

              {/* Progress Bar */}
              <div className="space-y-2">
                <div className="h-2 bg-dark-700 rounded-full overflow-hidden">
                  <div className="h-full w-2/3 bg-gradient-to-r from-primary to-secondary"></div>
                </div>
              </div>
            </div>
          </motion.div>
        </div>
      </section>

      {/* Features Section */}
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-dark-800/50 border-y border-dark-700">
        <div className="max-w-7xl mx-auto">
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.8 }}
            className="text-center mb-16"
          >
            <h2 className="text-4xl font-display font-bold mb-4 text-white">
              Why Choose CLUTCH?
            </h2>
            <p className="text-gray-400 max-w-2xl mx-auto">
              Everything you need to transform your fitness journey
            </p>
          </motion.div>

          <motion.div
            variants={containerVariants}
            initial="hidden"
            whileInView="visible"
            className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-8"
          >
            {features.map((feature, index) => {
              const Icon = feature.icon;
              return (
                <motion.div
                  key={index}
                  variants={itemVariants}
                  className="card group"
                >
                  <div className="bg-primary/10 w-12 h-12 rounded-lg flex items-center justify-center mb-4 group-hover:bg-primary/20 transition-colors">
                    <Icon className="text-primary" size={24} />
                  </div>
                  <h3 className="font-bold text-white mb-2">{feature.title}</h3>
                  <p className="text-gray-400 text-sm">{feature.description}</p>
                </motion.div>
              );
            })}
          </motion.div>
        </div>
      </section>

      {/* Stats Section */}
      <section className="py-20 px-4 sm:px-6 lg:px-8">
        <div className="max-w-7xl mx-auto">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-8 text-center">
            {[
              { number: '10,000+', label: 'Active Users' },
              { number: '500+', label: 'Workouts' },
              { number: '95%', label: 'Success Rate' },
            ].map((stat, index) => (
              <motion.div
                key={index}
                initial={{ opacity: 0, scale: 0.9 }}
                whileInView={{ opacity: 1, scale: 1 }}
                transition={{ delay: index * 0.1 }}
              >
                <p className="text-4xl font-bold text-primary mb-2">{stat.number}</p>
                <p className="text-gray-400">{stat.label}</p>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* CTA Section */}
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-gradient-to-r from-primary/10 to-secondary/10 border-t border-dark-700">
        <div className="max-w-4xl mx-auto text-center">
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.8 }}
          >
            <h2 className="text-3xl sm:text-4xl font-display font-bold mb-6 text-white">
              Ready to Transform Your Fitness?
            </h2>
            <p className="text-gray-400 mb-8 text-lg">
              Join thousands of users who've achieved their fitness goals with CLUTCH
            </p>
            <Link
              to="/signup"
              className="btn-gradient px-8 py-3 rounded-lg font-bold text-white inline-block hover:shadow-lg"
            >
              Start Your Journey Today
            </Link>
          </motion.div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-dark-700 py-12 px-4 sm:px-6 lg:px-8">
        <div className="max-w-7xl mx-auto text-center text-gray-400">
          <p>&copy; 2026 CLUTCH. All rights reserved.</p>
          <div className="flex justify-center gap-6 mt-4 text-sm">
            <a href="/about" className="hover:text-white transition-colors">About</a>
            <a href="#" className="hover:text-white transition-colors">Privacy</a>
            <a href="#" className="hover:text-white transition-colors">Terms</a>
          </div>
        </div>
      </footer>
    </div>
  );
};

export default Landing;
