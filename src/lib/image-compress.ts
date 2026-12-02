const MAX_DIMENSION = 1280;
const QUALITY = 0.78;
const MAX_BYTES = 200 * 1024;

// Re-encodes an image blob in the browser (max 1280px wide, WebP at quality
// 0.78, stepping quality down until it fits under 200 KB) so multi-megabyte
// originals never hit Supabase Storage or burn egress bandwidth.
export async function compressImageForUpload(image: Blob): Promise<Blob> {
  if (!image.type.startsWith('image/') || image.type === 'image/gif') return image;
  try {
    const bitmap = await createImageBitmap(image);
    const scale = Math.min(1, MAX_DIMENSION / bitmap.width);
    const canvas = document.createElement('canvas');
    canvas.width = Math.round(bitmap.width * scale);
    canvas.height = Math.round(bitmap.height * scale);
    const ctx = canvas.getContext('2d');
    if (!ctx) return image;
    ctx.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
    bitmap.close();

    let quality = QUALITY;
    let blob = await toBlob(canvas, 'image/webp', quality);
    if (!blob) return image;
    while (blob.size > MAX_BYTES && quality > 0.4) {
      quality -= 0.12;
      blob = await toBlob(canvas, 'image/webp', quality);
      if (!blob) return image;
    }
    return blob.size < image.size ? blob : image;
  } catch {
    return image;
  }
}

function toBlob(canvas: HTMLCanvasElement, type: string, quality: number): Promise<Blob | null> {
  return new Promise(resolve => canvas.toBlob(resolve, type, quality));
}
