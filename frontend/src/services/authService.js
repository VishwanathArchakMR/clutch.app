import api from './api';

const authService = {
  register: async (userData) => {
    try {
      console.log('Auth Service: Registering user with data:', userData);
      const response = await api.post('/auth/register', userData);
      console.log('Auth Service: Registration response:', response);

      const { tokens, data: userInfo } = response.data;

      if (tokens) {
        console.log('Auth Service: Saving registration tokens');
        localStorage.setItem('accessToken', tokens.accessToken);
        localStorage.setItem('refreshToken', tokens.refreshToken);
      }

      if (userInfo) {
        console.log('Auth Service: Saving registered user');
        localStorage.setItem('user', JSON.stringify(userInfo));
      }

      return {
        user: userInfo,
        tokens: tokens,
        success: response.data.success,
        message: response.data.message
      };
    } catch (error) {
      console.error('Auth Service: Registration error:', error.response?.data || error.message);
      throw error.response?.data || error;
    }
  },

  login: async (email, password) => {
    try {
      console.log('Auth Service: Logging in with email:', email);
      const response = await api.post('/auth/login', { email, password });
      console.log('Auth Service: Full response:', response);

      // Backend returns: { success, message, data: {user info}, tokens: {accessToken, refreshToken} }
      const { data: userData, tokens } = response.data;

      console.log('Auth Service: User data:', userData);
      console.log('Auth Service: Tokens:', tokens);

      // Save tokens
      if (tokens && tokens.accessToken && tokens.refreshToken) {
        console.log('Auth Service: Saving tokens');
        localStorage.setItem('accessToken', tokens.accessToken);
        localStorage.setItem('refreshToken', tokens.refreshToken);
      } else {
        console.error('Auth Service: Missing tokens in response');
      }

      // Save user data
      if (userData) {
        console.log('Auth Service: Saving user data');
        localStorage.setItem('user', JSON.stringify(userData));
      } else {
        console.error('Auth Service: Missing user data in response');
      }

      // Return in standardized format
      return {
        user: userData,
        tokens: tokens,
        success: response.data.success,
        message: response.data.message
      };
    } catch (error) {
      console.error('Auth Service: Login error:', error);
      console.error('Auth Service: Error response:', error.response?.data);
      console.error('Auth Service: Error status:', error.response?.status);
      throw error.response?.data || error;
    }
  },

  logout: () => {
    localStorage.removeItem('accessToken');
    localStorage.removeItem('refreshToken');
    localStorage.removeItem('user');
  },

  refreshToken: async () => {
    try {
      const refreshToken = localStorage.getItem('refreshToken');
      const response = await api.post('/auth/refresh', { refreshToken });
      if (response.data.tokens) {
        localStorage.setItem('accessToken', response.data.tokens.accessToken);
      }
      return response.data.tokens.accessToken;
    } catch (error) {
      throw error.response?.data || error;
    }
  },

  changePassword: async (oldPassword, newPassword) => {
    try {
      const response = await api.post('/auth/change-password', {
        oldPassword,
        newPassword,
      });
      return response.data;
    } catch (error) {
      throw error.response?.data || error;
    }
  },

  getCurrentUser: () => {
    const user = localStorage.getItem('user');
    return user ? JSON.parse(user) : null;
  },

  isAuthenticated: () => {
    return !!localStorage.getItem('accessToken');
  },

  getAccessToken: () => {
    return localStorage.getItem('accessToken');
  },

  setAccessToken: (token) => {
    localStorage.setItem('accessToken', token);
  },

  setRefreshToken: (token) => {
    localStorage.setItem('refreshToken', token);
  },
};

export default authService;
