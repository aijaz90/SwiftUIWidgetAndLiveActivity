import { BadGatewayException, BadRequestException, GoneException, Injectable, Logger } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { FirebaseService } from '../firebase/firebase.service';
import { SendActivityDto } from './dto/send-activity.dto';
import { SendNotificationDto } from './dto/send-notification.dto';

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(private readonly firebase: FirebaseService) {}

  async sendToDevice(dto: SendNotificationDto): Promise<{ messageId: string }> {
    if (!dto.token?.trim()) throw new BadRequestException('token is required');
    if (!dto.title?.trim()) throw new BadRequestException('title is required');
    if (!dto.body?.trim()) throw new BadRequestException('body is required');

    // An image can only show up in the notification because the Notification Service
    // Extension downloads and attaches it — that requires mutable-content, so force it on
    // whenever an image is supplied even if the caller left the checkbox unticked.
    const mutableContent = dto.imageUrl ? true : (dto.mutableContent ?? true);

    const message: admin.messaging.Message = {
      token: dto.token.trim(),
      notification: {
        title: dto.title,
        body: dto.body,
      },
      data: {
        ...dto.data,
        ...(dto.imageUrl ? { imageUrl: dto.imageUrl } : {}),
      },
      apns: {
        payload: {
          aps: {
            alert: { title: dto.title, body: dto.body },
            sound: 'default',
            mutableContent,
            contentAvailable: dto.contentAvailable ?? false,
          },
        },
        fcmOptions: dto.imageUrl ? { imageUrl: dto.imageUrl } : undefined,
      },
    };

    try {
      const messageId = await this.firebase.messaging.send(message);
      this.logger.log(`Sent notification ${messageId} to token ${dto.token.slice(0, 12)}…`);
      return { messageId };
    } catch (error) {
      this.logger.error('Failed to send notification', error as Error);
      throw toHttpException(error);
    }
  }

  // Starts or ends the "prayer time started" Live Activity on the device. The Notification
  // Service Extension (MyPoolNotificationServiceExtension) reads `activityAction` and the
  // accompanying fields out of the data payload and calls ActivityKit directly — this method
  // only has to shape that payload correctly.
  async sendActivity(dto: SendActivityDto): Promise<{ messageId: string }> {
    if (!dto.token?.trim()) throw new BadRequestException('token is required');
    if (dto.action !== 'start' && dto.action !== 'end') {
      throw new BadRequestException('action must be "start" or "end"');
    }

    const data: Record<string, string> = { activityAction: dto.action };
    let title = 'Prayer Time';
    let body = 'Tap to open MyPool';

    if (dto.action === 'start') {
      if (!dto.mosqueName?.trim()) throw new BadRequestException('mosqueName is required to start an activity');
      if (!dto.prayerName?.trim()) throw new BadRequestException('prayerName is required to start an activity');
      if (!dto.startTime) throw new BadRequestException('startTime is required to start an activity');
      if (!dto.iqamaTime) throw new BadRequestException('iqamaTime is required to start an activity');

      const startDate = new Date(dto.startTime);
      const iqamaDate = new Date(dto.iqamaTime);
      if (Number.isNaN(startDate.getTime()) || Number.isNaN(iqamaDate.getTime())) {
        throw new BadRequestException('startTime/iqamaTime must be valid dates');
      }

      data.mosqueName = dto.mosqueName;
      data.prayerName = dto.prayerName;
      data.activityStartTime = startDate.toISOString();
      data.activityIqamaTime = iqamaDate.toISOString();

      title = `${dto.prayerName} time has started`;
      body = `${dto.mosqueName} — Iqama at ${iqamaDate.toLocaleTimeString()}`;
    }

    const message: admin.messaging.Message = {
      token: dto.token.trim(),
      notification: { title, body },
      data,
      apns: {
        payload: {
          aps: {
            alert: { title, body },
            sound: 'default',
            mutableContent: true,
          },
        },
      },
    };

    try {
      const messageId = await this.firebase.messaging.send(message);
      this.logger.log(`Sent activity(${dto.action}) ${messageId} to token ${dto.token.slice(0, 12)}…`);
      return { messageId };
    } catch (error) {
      this.logger.error('Failed to send activity notification', error as Error);
      throw toHttpException(error);
    }
  }
}

// Firebase Admin throws plain Errors (not NestJS HttpExceptions) for send failures, so the
// default exception filter turns them into an opaque 500 with no detail. Surface the real
// reason (e.g. a stale/unregistered device token) as a proper 4xx instead.
function toHttpException(error: unknown): Error {
  const code = (error as { code?: string })?.code;
  const message = error instanceof Error ? error.message : 'Failed to send notification';

  if (code === 'messaging/registration-token-not-registered') {
    return new GoneException('This device token is no longer registered — the app was likely reinstalled or notifications were revoked. Get a fresh token from the running app.');
  }
  if (code === 'messaging/third-party-auth-error') {
    return new BadGatewayException(
      'Firebase rejected the request with the APNs server (Invalid APNs credential). This is a Firebase project config issue, not a bad token: ' +
        'in the Firebase Console, go to Project Settings → Cloud Messaging → Apple app configuration, and upload a valid APNs Authentication Key ' +
        '(.p8) or renew the APNs certificate for this app\'s bundle ID. This is expected right after switching Firebase projects until that key is uploaded.',
    );
  }
  if (code === 'messaging/invalid-registration-token' || code === 'messaging/invalid-argument') {
    return new BadRequestException(`Invalid device token or payload: ${message}`);
  }
  return error instanceof Error ? error : new BadRequestException(message);
}
