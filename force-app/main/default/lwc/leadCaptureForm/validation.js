import { MAX_NOTES_LENGTH } from "./constants";

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

/**
 * @param {object} state - Form fields from the LWC
 * @returns {{ valid: boolean, fieldErrors: Record<string, string> }}
 */
export function validateLeadForm(state) {
  const fieldErrors = {};

  if (!state.lastName || !String(state.lastName).trim()) {
    fieldErrors.lastName = "Last Name is required.";
  }
  if (!state.email || !String(state.email).trim()) {
    fieldErrors.email = "Email is required.";
  } else if (!EMAIL_PATTERN.test(String(state.email).trim())) {
    fieldErrors.email = "Enter a valid email address.";
  }
  if (!state.company || !String(state.company).trim()) {
    fieldErrors.company = "Company is required.";
  }
  if (!state.leadSource || !String(state.leadSource).trim()) {
    fieldErrors.leadSource = "Lead Source is required.";
  }

  const notes = state.captureNotes != null ? String(state.captureNotes) : "";
  if (notes.length > MAX_NOTES_LENGTH) {
    fieldErrors.captureNotes = `Notes cannot exceed ${MAX_NOTES_LENGTH} characters.`;
  }

  return {
    valid: Object.keys(fieldErrors).length === 0,
    fieldErrors
  };
}
