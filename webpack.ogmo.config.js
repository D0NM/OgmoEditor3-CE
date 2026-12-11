const { spawn } = require('child_process');

module.exports = (env, argv) => {
  const buildMode = argv.mode || 'development';
  const debugMode = buildMode !== 'production';
  const dist = `${__dirname}/bin/`;

  return {
    entry: './ogmo.hxml',
    target: 'electron-renderer',
    output: {
      filename: 'ogmo.js',
      path: dist
    },
    resolve: {
      alias: {
        // cross-spawn only uses this fallback on Node versions below the supported range.
        'spawn-sync': false
      }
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
        },
        {
          test: /\.(woff|woff2|eot|ttf|otf)$/,
          type: 'javascript/auto',
          use: {
            loader: 'file-loader',
            options: { esModule: false }
          }
        },
        {
          test:/\.(s*)css$/,
          use:['style-loader','css-loader', 'sass-loader']
        },
        {
          test: /\.node$/,
          use: 'node-loader'
        }
      ]
    },
    devtool: 'source-map',
    devServer: {
      static: {
        directory: dist
      },
      client: {
        overlay: true
      },
      hot: true,
      devMiddleware: {
        stats: {
          colors: true,
          chunks: false,
          children: false
        }
      },
      setupMiddlewares(middlewares) {
        spawn(
          'electron',
          [dist],
          { shell: true, env: process.env, stdio: 'inherit' }
        )
        .on('close', code => process.exit(0))
        .on('error', spawnError => console.error(spawnError))
        return middlewares;
      }
    }
  }
}