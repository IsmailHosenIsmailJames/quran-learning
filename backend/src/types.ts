export interface Env {
  AUDIO_BUCKET: R2Bucket;
  DB: D1Database;
  CDN_BASE_URL: string;
  ENVIRONMENT: string;
}

export interface AudioEntry {
  id: string;
  trackId: string;
  lessonId: string;
  itemId: string;
  reciterId: string;
  storageKey: string;
  url: string;
  version: number;
  durationMs: number;
  fileBytes: number;
  status: 'draft' | 'pending_review' | 'published' | 'rejected' | 'archived';
  uploadedBy?: string;
  reviewedBy?: string;
  createdAt: number;
  updatedAt: number;
}

export interface Reciter {
  id: string;
  name: string;
  style: string;
  bio?: string;
  avatarUrl?: string;
  isActive: boolean;
  createdAt: number;
}

export interface AdminUser {
  id: string;
  email: string;
  name?: string;
  role: 'admin' | 'qari' | 'reviewer';
  isActive: boolean;
  createdAt: number;
}

export interface CustomLessonItem {
  id: string;
  trackId: string;
  lessonId: string;
  itemId: string;
  arabicIndopak: string;
  arabicUthmani: string;
  transliterationBn: string;
  transliterationEn?: string;
  tajweedTag: string;
  makhrajZoneKey?: string;
  makhrajTitleBn?: string;
  makhrajTitleEn?: string;
  makhrajGuideBn?: string;
  makhrajGuideEn?: string;
  hintBn?: string;
  displayOrder: number;
  createdBy?: string;
  createdAt: number;
  updatedAt: number;
}

export interface CreateCustomLessonItemInput {
  trackId: string;
  lessonId: string;
  itemId?: string;
  arabicIndopak: string;
  arabicUthmani?: string;
  transliterationBn: string;
  transliterationEn?: string;
  tajweedTag?: string;
  makhrajZoneKey?: string;
  makhrajTitleBn?: string;
  makhrajTitleEn?: string;
  makhrajGuideBn?: string;
  makhrajGuideEn?: string;
  hintBn?: string;
  displayOrder?: number;
  createdBy?: string;
}
