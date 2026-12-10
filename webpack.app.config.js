const CopyPlugin = require('copy-webpack-plugin');
const { CleanWebpackPlugin } = require('clean-webpack-plugin');

module.exports = (env, argv) => {
  const buildMode = argv.mode || 'development';
  const debugMode = buildMode !== 'production';
  const dist = `${__dirname}/bin/`;

  return {
    entry: './app.hxml',
    target: 'electron-main',
    output: {
      filename: 'app.js',
      path: dist
    },
    module: {
      rules: [
        {
          test: /\.hxml$/,
          loader: 'haxe-loader',
          options: {
            extra: `-D build_mode=${buildMode}`,
            debug: debugMode
          }
        },
        {
          test: /\.(png|jpg|gif)$/,
          type: 'javascript/auto',
          use: {
            loader: 'file-loader',
            options: { esModule: false }
          }
        }
      ]
    },
    plugins: [
      new CopyPlugin({
        patterns: [
          'assets',
          `${__dirname}/package.json`
        ]
      }),
      new CleanWebpackPlugin({
        cleanOnceBeforeBuildPatterns: ['**/*', '!settings.json']
      })
    ],
    node: {
      __dirname: false,
      __filename: false
    }
  }
}