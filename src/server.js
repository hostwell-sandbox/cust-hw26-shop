// Entry point. App Service tells the app which port to listen on via PORT.
import { createServer } from './app.js';

const port = Number(process.env.PORT ?? 8080);
const server = createServer();
server.listen(port, () => console.log(`cust-tst-hello listening on ${port}`));

// App Service sends SIGTERM on restart/swap/scale-in: finish in-flight requests, then exit.
process.on('SIGTERM', () => {
  console.log('SIGTERM received, closing');
  server.close(() => process.exit(0));
});
