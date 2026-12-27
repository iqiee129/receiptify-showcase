# Receiptify

**Turn a receipt photo into reviewable structured data using privately hosted AI.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat&logo=dart)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)
![Local AI](https://img.shields.io/badge/Local_AI-Qwen2.5--VL-4B5563)

**Mobile Cloud Computing group project · UiTM · 2026**

## My contribution

Irfan Raziq — receipt-field extraction and integration with a privately hosted vision model. This case study focuses on my technical contribution, not sole authorship of the team's mobile interface or shared project. The complete group repository and its original assets remain private.

## Problem and solution

Receipts contain useful information, but manually typing merchant names, dates and totals can be time-consuming. Receiptify sends the captured image from a Flutter Android client to a vision model hosted on a laptop. The model extracts fields into structured data, allowing the user to review and correct the result rather than silently accepting uncertain output.

## Architecture

~~~mermaid
flowchart LR
  A["Flutter Android client<br/>Capture / gallery"] -->|"Private VPN / HTTPS"| B["Open WebUI API<br/>Docker container"]
  B --> C["Ollama<br/>Qwen2.5-VL 3B"]
  C -->|"Structured fields"| B
  B --> A
  A --> D["Validate and review"]
  D --> E["Confirmed in-memory<br/>receipt summary"]
~~~

The vision model runs on the host laptop, not on the phone. Tailscale provides private connectivity between devices; Docker Compose runs the host services. The laptop needs to remain available for remote inference. No actual network addresses, credentials or images from real customers are included.

## Example

<p align="center"><img src="fixtures/sample-receipt.svg" width="270" alt="Synthetic Campus Print Shop receipt"></p>

Synthetic input, no real transaction or identity. Example structured fields:

~~~json
{
  "merchant": "Campus Print Shop",
  "date": "2026-12-12",
  "currency": "MYR",
  "total": "7.40",
  "receiptNumber": "DEMO-004"
}
~~~

This is an illustrative expected output, not a claimed live model response.

## Handling imperfect scans

- Invalid JSON or unexpected field types can be handled rather than trusted blindly.
- Unreadable values are not invented; they are flagged for user review.
- Service reachability, authentication and timeouts are separate from extraction accuracy.
- Users can edit and confirm extracted values before seeing the summary.

## Runnable example

[examples/review_receipt.dart](examples/review_receipt.dart) is a new, standalone portfolio demonstration of the review/validation concept. It is not copied from the shared team codebase and does not make a network request or require API credentials.

Run with Dart:

    dart run examples/review_receipt.dart fixtures/receipt.json
    dart run tests/review_receipt_test.dart

Try the [missing-total fixture](fixtures/missing-total.json) to see how an unreadable value is flagged for review.

## Engineering takeaway

This project combines mobile development, vision-model inference, containerized deployment and private networking. Its design keeps human review in the loop rather than trusting every AI-generated field blindly. Original-project automated tests covered input validation and error states; no public accuracy benchmark or production availability claim is made.

**Status:** Personal portfolio case study with a synthetic input and independent demonstration. Group-owned code and UI assets are not published here.
