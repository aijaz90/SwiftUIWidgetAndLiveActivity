import { Body, Controller, Post } from '@nestjs/common';
import { SendActivityDto } from './dto/send-activity.dto';
import { SendNotificationDto } from './dto/send-notification.dto';
import { NotificationsService } from './notifications.service';

@Controller('notifications')
export class NotificationsController {
  constructor(private readonly notifications: NotificationsService) {}

  @Post('send')
  send(@Body() dto: SendNotificationDto) {
    return this.notifications.sendToDevice(dto);
  }

  @Post('send-activity')
  sendActivity(@Body() dto: SendActivityDto) {
    return this.notifications.sendActivity(dto);
  }
}
