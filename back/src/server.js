import { createApp } from './app.js';
import { config } from './config.js';

createApp().listen(config.port, '0.0.0.0', () => {
  console.log(`API prête sur http://localhost:${config.port}`);
  console.log(`Documentation Swagger : http://localhost:${config.port}/api-docs`);
});
