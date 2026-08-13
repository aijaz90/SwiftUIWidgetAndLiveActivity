export interface SendNotificationDto {
  token: string;
  title: string;
  body: string;
  imageUrl?: string;
  data?: Record<string, string>;
  mutableContent?: boolean;
  contentAvailable?: boolean;
}
