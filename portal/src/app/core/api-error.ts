import { HttpErrorResponse } from '@angular/common/http';

const FALLBACK = 'Não foi possível concluir. Tente novamente.';

/** Mensagem pronta para exibir, a partir do ProblemDetail devolvido pela API. */
export function errorMessage(err: unknown, fallback = FALLBACK): string {
  if (err instanceof HttpErrorResponse) {
    if (err.status === 0) {
      return 'Sem conexão com o servidor. Verifique sua internet.';
    }
    const fields = err.error?.fields as Record<string, string> | undefined;
    const firstField = fields && Object.values(fields)[0];
    if (firstField) {
      return firstField;
    }
    if (typeof err.error?.detail === 'string') {
      return err.error.detail;
    }
  }
  return fallback;
}
