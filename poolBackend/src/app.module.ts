import { Module } from '@nestjs/common';
import { FirebaseModule } from './firebase/firebase.module';
import { NotificationsModule } from './notifications/notifications.module';

@Module({
  imports: [FirebaseModule, NotificationsModule],
})
export class AppModule {}
