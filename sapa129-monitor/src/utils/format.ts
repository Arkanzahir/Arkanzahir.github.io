import { format, parseISO } from 'date-fns';

export function formatDate(iso: string, f: string = 'dd MMM yyyy'): string {
  try {
    return format(parseISO(iso), f);
  } catch {
    return iso;
  }
}
