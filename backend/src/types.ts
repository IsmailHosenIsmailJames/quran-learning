export interface Env {
  AUDIO_BUCKET: R2Bucket;
  DB: D1Database;
  CDN_BASE_URL: string;
  ENVIRONMENT: string;
  FIREBASE_PROJECT_ID?: string;
  GOOGLE_OAUTH_CLIENT_IDS?: string;
  WEB_APP_URL?: string;
}

export type StaffRole = 'admin' | 'scholar' | 'qari' | 'reviewer' | 'teacher';

export type ReciterVisibility = 'private' | 'pending_public' | 'public_verified' | 'suspended';

export type LessonPublicationStatus =
  | 'private'
  | 'pending_review'
  | 'approved'
  | 'rejected'
  | 'suspended';

export interface AppVariables {
  authUser?: AdminUser;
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
  contentType?: string;
  status: 'draft' | 'pending_review' | 'published' | 'rejected' | 'archived';
  uploadedBy?: string;
  reviewedBy?: string;
  reviewNotes?: string;
  waveformJson?: string;
  createdAt: number;
  updatedAt: number;
}

export interface ReciterApprovedLesson {
  trackId: string;
  lessonId: string;
  itemCount: number;
}

export interface ReciterRecordedLesson {
  trackId: string;
  lessonId: string;
  itemCount: number;
  requiredItemCount: number;
  status: LessonPublicationStatus;
  reviewNotes?: string;
}

export interface Reciter {
  id: string;
  name: string;
  nameEn?: string;
  title?: string;
  style: string;
  qiraat?: string;
  bio?: string;
  qualification?: string;
  avatarUrl?: string;
  ownerEmail?: string;
  visibility: ReciterVisibility;
  joinCode?: string;
  language?: string;
  country?: string;
  gender?: string;
  sampleAudioUrl?: string;
  isActive: boolean;
  isDefault?: boolean;
  recordingCount?: number;
  approvedLessonCount?: number;
  approvedLessons?: ReciterApprovedLesson[];
  recordedLessons?: ReciterRecordedLesson[];
  storageBytesUsed?: number;
  createdAt: number;
  updatedAt?: number;
}

export interface ReciterLessonPublication {
  id: string;
  reciterId: string;
  reciterName?: string;
  reciterTitle?: string;
  reciterQualification?: string;
  reciterLanguage?: string;
  reciterCountry?: string;
  reciterBio?: string;
  trackId: string;
  lessonId: string;
  status: LessonPublicationStatus;
  itemCount: number;
  requiredItemCount: number;
  needsRecheck: boolean;
  submittedAt?: number;
  reviewedBy?: string;
  reviewedAt?: number;
  reviewNotes?: string;
  updatedAt: number;
  sampleClips?: Array<{
    itemId: string;
    url: string;
    durationMs: number;
  }>;
}

export interface ContentReport {
  id: string;
  reciterId: string;
  reciterName?: string;
  trackId?: string;
  lessonId?: string;
  itemId?: string;
  reason: string;
  details?: string;
  reporterHint?: string;
  status: 'open' | 'dismissed' | 'action_taken';
  reviewedBy?: string;
  createdAt: number;
  updatedAt: number;
}

export interface AdminUser {
  id: string;
  email: string;
  name?: string;
  role: StaffRole;
  qualification?: string;
  linkedReciterId?: string;
  hasPasscode?: boolean;
  isActive: boolean;
  createdAt: number;
  updatedAt?: number;
}

export interface QaidaItemForms {
  isolated?: string;
  initial?: string;
  medial?: string;
  final?: string;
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
  vowelCategory?: string;
  breakdownComponents?: string[];
  forms?: QaidaItemForms;
  tajweedExplanationBn?: string;
  makhrajZoneKey?: string;
  makhrajTitleBn?: string;
  makhrajTitleEn?: string;
  makhrajGuideBn?: string;
  makhrajGuideEn?: string;
  hintBn?: string;
  displayOrder: number;
  status: 'published' | 'pending_review' | 'draft';
  isDeleted?: boolean;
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
  vowelCategory?: string;
  breakdownComponents?: string[];
  forms?: QaidaItemForms;
  tajweedExplanationBn?: string;
  makhrajZoneKey?: string;
  makhrajTitleBn?: string;
  makhrajTitleEn?: string;
  makhrajGuideBn?: string;
  makhrajGuideEn?: string;
  hintBn?: string;
  displayOrder?: number;
  status?: 'published' | 'pending_review' | 'draft';
  createdBy?: string;
}

export interface DynamicTrack {
  trackId: string;
  titleBn: string;
  titleEn: string;
  descriptionBn?: string;
  descriptionEn?: string;
  level: string;
  iconKey?: string;
  orderIndex: number;
  isActive: boolean;
  isBundled: boolean;
  createdBy?: string;
  createdAt: number;
  updatedAt: number;
}

export interface DynamicLesson {
  id: string;
  trackId: string;
  lessonId: string;
  orderIndex: number;
  titleBn: string;
  titleEn: string;
  subtitleBn?: string;
  subtitleEn?: string;
  ruleSummaryBn?: string;
  ruleSummaryEn?: string;
  detailedGuideBn?: string;
  scholarNotesBn?: string;
  lessonType: string;
  gridColumns: number;
  introAudioUrl?: string;
  introAudioKey?: string;
  status: 'published' | 'pending_review' | 'draft';
  isCustom: boolean;
  createdBy?: string;
  reviewedBy?: string;
  createdAt: number;
  updatedAt: number;
}

export interface CreateLessonInput {
  trackId: string;
  lessonId?: string;
  orderIndex?: number;
  titleBn: string;
  titleEn?: string;
  subtitleBn?: string;
  subtitleEn?: string;
  ruleSummaryBn?: string;
  ruleSummaryEn?: string;
  detailedGuideBn?: string;
  scholarNotesBn?: string;
  lessonType?: string;
  gridColumns?: number;
  status?: 'published' | 'pending_review' | 'draft';
  isCustom?: boolean;
  createdBy?: string;
}

export interface ScholarApplication {
  id: string;
  email: string;
  name: string;
  qualification?: string;
  phone?: string;
  bio?: string;
  requestedRole: 'qari' | 'scholar';
  status: 'pending' | 'approved' | 'rejected';
  reviewedBy?: string;
  createdAt: number;
  updatedAt: number;
}

export interface AuditLogEntry {
  id: string;
  actorEmail: string;
  actorRole: string;
  action: string;
  targetType: string;
  targetId: string;
  detailsJson?: string;
  createdAt: number;
}

export interface LessonManifestSummary {
  lessonId: string;
  publishedCount: number;
  pendingCount: number;
  totalDurationMs: number;
}
