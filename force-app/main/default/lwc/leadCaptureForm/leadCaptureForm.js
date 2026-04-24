import { LightningElement, api, wire } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getRecord } from "lightning/uiRecordApi";
import ACCOUNT_NAME_FIELD from "@salesforce/schema/Account.Name";
import createLeads from "@salesforce/apex/LeadCaptureController.createLeads";
import { LEAD_SOURCE_OPTIONS } from "./constants";
import { validateLeadForm } from "./validation";

const ACCOUNT_FIELDS = [ACCOUNT_NAME_FIELD];

export default class LeadCaptureForm extends LightningElement {
  @api recordId;

  firstName = "";
  lastName = "";
  email = "";
  phone = "";
  company = "";
  leadSource = "";
  captureNotes = "";

  fieldErrors = {};
  accountName = "";

  leadSourceOptions = LEAD_SOURCE_OPTIONS;
  submitting = false;

  @wire(getRecord, { recordId: "$recordId", fields: ACCOUNT_FIELDS })
  wiredAccount({ data }) {
    if (data?.fields?.Name?.value != null) {
      this.accountName = data.fields.Name.value;
      if (!this.company) {
        this.company = this.accountName;
      }
    }
  }

  get isSubmitDisabled() {
    return this.submitting;
  }

  handleFieldChange(event) {
    const field = event.target.dataset.field;
    if (!field) {
      return;
    }
    const value =
      event.detail &&
      Object.prototype.hasOwnProperty.call(event.detail, "value")
        ? event.detail.value
        : event.target.value;
    this[field] = value;
    this.clearFieldError(field);
  }

  clearFieldError(field) {
    if (this.fieldErrors[field]) {
      const next = { ...this.fieldErrors };
      delete next[field];
      this.fieldErrors = next;
    }
  }

  getFormState() {
    return {
      firstName: this.firstName,
      lastName: this.lastName,
      email: this.email,
      phone: this.phone,
      company: this.company,
      leadSource: this.leadSource,
      captureNotes: this.captureNotes
    };
  }

  handleSubmit() {
    const state = this.getFormState();
    const validation = validateLeadForm(state);
    if (!validation.valid) {
      this.fieldErrors = validation.fieldErrors || {};
      return;
    }

    this.fieldErrors = {};
    this.submitting = true;

    const payload = {
      accountId: this.recordId,
      firstName: this.firstName?.trim() || null,
      lastName: this.lastName?.trim(),
      email: this.email?.trim(),
      phone: this.phone?.trim() || null,
      company: this.company?.trim(),
      leadSource: this.leadSource,
      captureNotes: this.captureNotes?.trim() || null
    };

    createLeads({ requests: [payload] })
      .then((results) => {
        const result = results && results[0];
        if (result?.success) {
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Lead created",
              message: result.leadName || "Lead was saved.",
              variant: "success"
            })
          );
          this.resetFormAfterSuccess();
        } else {
          const msg = result?.message || "Lead could not be created.";
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Lead not created",
              message: msg,
              variant: "error",
              mode: "sticky"
            })
          );
        }
      })
      .catch((error) => {
        const msg = this.reduceErrorToMessage(error);
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Lead not created",
            message: msg,
            variant: "error",
            mode: "sticky"
          })
        );
      })
      .finally(() => {
        this.submitting = false;
      });
  }

  resetFormAfterSuccess() {
    this.firstName = "";
    this.lastName = "";
    this.email = "";
    this.phone = "";
    this.leadSource = "";
    this.captureNotes = "";
    this.fieldErrors = {};
    this.company = this.accountName || "";
  }

  reduceErrorToMessage(error) {
    if (error?.body?.message) {
      return error.body.message;
    }
    if (Array.isArray(error?.body)) {
      return error.body.map((e) => e.message).join(", ");
    }
    return "Something went wrong. Try again.";
  }
}
