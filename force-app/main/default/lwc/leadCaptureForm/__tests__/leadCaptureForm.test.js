import { createElement } from "lwc";
import { registerLdsTestWireAdapter } from "@salesforce/wire-service-jest-util";
import { getRecord } from "lightning/uiRecordApi";
import LeadCaptureForm from "c/leadCaptureForm";
import createLeads from "@salesforce/apex/LeadCaptureController.createLeads";

jest.mock(
  "@salesforce/apex/LeadCaptureController.createLeads",
  () => ({ default: jest.fn() }),
  { virtual: true }
);

const getRecordWireAdapter = registerLdsTestWireAdapter(getRecord);

async function flushPromises() {
  await Promise.resolve();
  await Promise.resolve();
}

function setFieldValue(element, field, value) {
  const input = element.shadowRoot.querySelector(`[data-field="${field}"]`);
  if (!input) {
    throw new Error(`Missing field ${field}`);
  }
  input.value = value;
  input.dispatchEvent(
    new CustomEvent("change", {
      bubbles: true,
      composed: true,
      detail: { value }
    })
  );
}

function clickSubmit(element) {
  const btn = element.shadowRoot.querySelector("button.slds-button_brand");
  if (!btn) {
    throw new Error("Submit button not found");
  }
  btn.click();
}

describe("c-lead-capture-form", () => {
  afterEach(() => {
    while (document.body.firstChild) {
      document.body.removeChild(document.body.firstChild);
    }
    jest.clearAllMocks();
  });

  it("renders capture card", async () => {
    const element = createElement("c-lead-capture-form", {
      is: LeadCaptureForm
    });
    element.recordId = "001000000000001AAA";
    document.body.appendChild(element);
    await flushPromises();
    const card = element.shadowRoot.querySelector("lightning-card");
    expect(card).not.toBeNull();
    expect(card.title).toBe("Capture Lead");
  });

  it("does not call Apex when validation fails", async () => {
    const element = createElement("c-lead-capture-form", {
      is: LeadCaptureForm
    });
    element.recordId = "001000000000001AAA";
    document.body.appendChild(element);
    await flushPromises();
    clickSubmit(element);
    await flushPromises();
    expect(createLeads).not.toHaveBeenCalled();
  });

  it("calls createLeads when form passes validation", async () => {
    createLeads.mockResolvedValue([
      { success: true, leadId: "00Q000000000001AAA", leadName: "Pat Smith" }
    ]);

    const element = createElement("c-lead-capture-form", {
      is: LeadCaptureForm
    });
    element.recordId = "001000000000001AAA";
    document.body.appendChild(element);
    await flushPromises();

    getRecordWireAdapter.emit({
      apiName: "Account",
      fields: {
        Name: { value: "Acme Co", displayValue: null }
      },
      id: "001000000000001AAA"
    });
    await flushPromises();

    setFieldValue(element, "lastName", "Smith");
    setFieldValue(element, "email", "pat@example.com");
    setFieldValue(element, "company", "Acme Co");
    setFieldValue(element, "leadSource", "Web");
    await flushPromises();

    clickSubmit(element);
    await flushPromises();
    await flushPromises();

    expect(createLeads).toHaveBeenCalledTimes(1);
    const arg = createLeads.mock.calls[0][0];
    expect(arg.requests[0].lastName).toBe("Smith");
    expect(arg.requests[0].accountId).toBe("001000000000001AAA");
  });

  it("invokes Apex error path without clearing fields when success is false", async () => {
    createLeads.mockResolvedValue([
      { success: false, message: "Duplicate value." }
    ]);

    const element = createElement("c-lead-capture-form", {
      is: LeadCaptureForm
    });
    element.recordId = "001000000000001AAA";
    document.body.appendChild(element);
    await flushPromises();

    setFieldValue(element, "lastName", "Smith");
    setFieldValue(element, "email", "pat@example.com");
    setFieldValue(element, "company", "Acme Co");
    setFieldValue(element, "leadSource", "Web");
    await flushPromises();

    clickSubmit(element);
    await flushPromises();
    await flushPromises();

    const lastAfter = element.shadowRoot.querySelector(
      '[data-field="lastName"]'
    ).value;
    expect(lastAfter).toBe("Smith");
    expect(createLeads).toHaveBeenCalled();
  });
});
