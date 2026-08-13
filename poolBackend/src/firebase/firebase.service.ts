import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { existsSync, readFileSync } from 'fs';
import { join } from 'path';

@Injectable()
export class FirebaseService implements OnModuleInit {
  private readonly logger = new Logger(FirebaseService.name);
  private app!: admin.app.App;

  onModuleInit() {
    const serviceAccountPath =
      process.env.FIREBASE_SERVICE_ACCOUNT_PATH ?? join(process.cwd(), 'firebase-service-account.json');

    if (!existsSync(serviceAccountPath)) {
      throw new Error(
        `Firebase service account file not found at ${serviceAccountPath}. Set FIREBASE_SERVICE_ACCOUNT_PATH or place firebase-service-account.json in the poolBackend root.`,
      );
    }

    const serviceAccount = JSON.parse(readFileSync(serviceAccountPath, 'utf8'));

    this.app = admin.apps.length
      ? admin.app()
      : admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });

    this.logger.log(`Firebase Admin initialised for project "${serviceAccount.project_id}"`);
  }

  get messaging(): admin.messaging.Messaging {
    return this.app.messaging();
  }
}
