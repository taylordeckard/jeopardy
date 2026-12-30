module.exports = {
  css: {
    loaderOptions: {
      // eslint-disable-next-line global-require
      sass: { implementation: require('sass') },
    },
  },
  baseUrl: '/jprdy',
  devServer: {
    proxy: 'http://localhost:8080',
  },
};
