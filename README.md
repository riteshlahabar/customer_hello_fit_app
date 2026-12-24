# HelloFit — Customer App

Flutter customer app for the HelloFit fitness platform: browse services, book a home session, pay with Razorpay and track bookings.

**Stack:** Flutter · Dart · Riverpod 3 · go_router · Dio · flutter_secure_storage · Firebase · Razorpay

## Overview

The customer-side mobile client for HelloFit. Customers find a service, check that a trainer covers their address, book a session at home, pay for it and follow the booking through to completion and review.

## Features

- OTP sign-in with rotating token refresh
- Service discovery, favourites and service-area checks before booking
- Home-session booking with scheduling
- In-app payment through Razorpay
- Booking history, progress tracking and trainer reviews
- Push notifications via Firebase Cloud Messaging
- Profile photo capture and upload

## Technical highlights

- Riverpod 3 for state, go_router for navigation, Dio for the API client
- Tokens held in flutter_secure_storage (platform keystore/keychain), not plain preferences
- API client implements rotating refresh so a short-lived access token renews transparently
- One of four clients on a single NestJS REST contract

## Related repositories

- [`hello_fit_backend`](https://github.com/riteshlahabar/hello_fit_backend) — NestJS 12 + Prisma + PostgreSQL API
- [`hello_fit_instructor_app`](https://github.com/riteshlahabar/hello_fit_instructor_app) — Flutter instructor app

---

Built with **Claude Code (Claude Max)** as the primary development workflow — agent-driven feature delivery, specification and documentation-first development, AI code review and automated test generation.

**Ritesh Lahabar** — Flutter & Laravel developer, Amravati, India  
[GitHub](https://github.com/riteshlahabar) · [LinkedIn](https://www.linkedin.com/in/ritesh-lahabar-0a674b170)
