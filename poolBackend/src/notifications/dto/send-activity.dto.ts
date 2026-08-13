export interface SendActivityDto {
  token: string;
  action: 'start' | 'end';
  mosqueName?: string;
  prayerName?: string;
  startTime?: string; // ISO 8601
  iqamaTime?: string; // ISO 8601
}
