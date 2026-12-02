import { supabase } from './supabase';
import { compressImageForUpload } from './image-compress';

const JOB_PHOTO_BUCKET = 'job-photos';

export interface UploadedPhoto {
  url: string;
  path: string;
}

async function uploadWatermarkedJpeg(folder: string, image: Blob): Promise<UploadedPhoto> {
  const isVideo = image.type.startsWith('video/');
  const compressed = isVideo ? image : await compressImageForUpload(image);
  const sub = compressed.type.split('/')[1]?.toLowerCase() || (isVideo ? 'mp4' : 'webp');
  const ext = isVideo ? (sub === 'quicktime' ? 'mov' : sub) : sub === 'jpeg' ? 'jpg' : sub;
  const path = `${folder}/${Date.now()}-${Math.random().toString(36).slice(2, 10)}.${ext}`;
  const { error } = await supabase.storage
    .from(JOB_PHOTO_BUCKET)
    .upload(path, compressed, { contentType: compressed.type || (isVideo ? 'video/mp4' : 'image/webp'), cacheControl: '31536000' });
  if (error) throw error;

  const { data } = supabase.storage.from(JOB_PHOTO_BUCKET).getPublicUrl(path);
  if (!data.publicUrl) throw new Error('Photo URL could not be created');
  return { url: data.publicUrl, path };
}

export async function uploadJobPhoto(jobId: string, image: Blob): Promise<string> {
  const uploaded = await uploadWatermarkedJpeg(jobId, image);
  return uploaded.url;
}

export function uploadProjectPhoto(image: Blob): Promise<UploadedPhoto> {
  return uploadWatermarkedJpeg('projects', image);
}

export async function removeJobPhotoFiles(paths: string[]): Promise<void> {
  const { error } = await supabase.storage.from(JOB_PHOTO_BUCKET).remove(paths);
  if (error) throw error;
}

// Appends Supabase image-transformation query params so grid previews fetch a
// server-resized thumbnail instead of the raw multi-megabyte original. Returns
// the URL unchanged for non-Supabase hosts (which reject unknown params).
export function withImageTransform(url: string, width = 800, quality = 75): string {
  try {
    const parsed = new URL(url);
    if (!parsed.hostname.endsWith('.supabase.co')) return url;
    parsed.searchParams.set('width', String(width));
    parsed.searchParams.set('quality', String(quality));
    return parsed.toString();
  } catch {
    return url;
  }
}
