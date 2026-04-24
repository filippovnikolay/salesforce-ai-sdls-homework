import { validateLeadForm } from "../validation";
import { MAX_NOTES_LENGTH } from "../constants";

describe("leadCaptureForm validation", () => {
  it("accepts a fully valid payload", () => {
    const result = validateLeadForm({
      lastName: "Doe",
      email: "jane.doe@example.com",
      company: "Acme",
      leadSource: "Web",
      captureNotes: "Hello"
    });
    expect(result.valid).toBe(true);
    expect(Object.keys(result.fieldErrors).length).toBe(0);
  });

  it("requires last name", () => {
    const result = validateLeadForm({
      lastName: "   ",
      email: "a@b.com",
      company: "Acme",
      leadSource: "Web",
      captureNotes: ""
    });
    expect(result.valid).toBe(false);
    expect(result.fieldErrors.lastName).toBeTruthy();
  });

  it("requires email format", () => {
    const result = validateLeadForm({
      lastName: "Doe",
      email: "not-an-email",
      company: "Acme",
      leadSource: "Web",
      captureNotes: ""
    });
    expect(result.valid).toBe(false);
    expect(result.fieldErrors.email).toBeTruthy();
  });

  it("rejects notes over max length", () => {
    const longNotes = "n".repeat(MAX_NOTES_LENGTH + 1);
    const result = validateLeadForm({
      lastName: "Doe",
      email: "a@b.com",
      company: "Acme",
      leadSource: "Web",
      captureNotes: longNotes
    });
    expect(result.valid).toBe(false);
    expect(result.fieldErrors.captureNotes).toContain("500");
  });
});
