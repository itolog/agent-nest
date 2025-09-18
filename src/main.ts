import { NestFactory } from '@nestjs/core';
import { Logger } from '@nestjs/common';
import {
  FastifyAdapter,
  NestFastifyApplication,
} from '@nestjs/platform-fastify';
import { AppModule } from './app.module';

const PORT = process.env.PORT ?? 3000;
const HOST = process.env.HOST ?? 'localhost';

async function bootstrap() {
  const app = await NestFactory.create<NestFastifyApplication>(
    AppModule,
    new FastifyAdapter(),
  );

  await app.listen(PORT, HOST, () => {
    Logger.log(`App listen on http://${HOST}:${PORT}`);
  });
}

bootstrap().catch((e) => console.log(e));
