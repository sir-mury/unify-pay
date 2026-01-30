# Unify Pay

A Solana - Flutter Project.

> 🚧 This repository contains an early-stage demo built to demonstrate the feasibility of healthcare payments using Solana Pay.

## 🏥 Project Overview

This project is a healthcare-focused payment gateway that enables clinics and hospitals to accept **USDC payments on the Solana blockchain** while pricing services in **local fiat currency (NGN)**.

It is designed to integrate seamlessly with **Electronic Medical Record (EMR) systems**, allowing healthcare providers to receive fast, verifiable, and low-cost payments without requiring blockchain expertise.

By leveraging **Solana Pay**, this project demonstrates how programmable money can be embedded into healthcare workflows to improve payment reliability, transparency, and access to care.

## ❗ Problem Statement

Healthcare payment systems in emerging markets face persistent challenges:

- Fragmented payment methods (cash, bank transfers, POS failures)
- Delayed or failed payments at point-of-care
- Limited support for cross-border payments and NGO funding
- Lack of transparency and auditability in patient sponsorships
- Poor integration between payment systems and EMRs

Existing payment gateways are not designed for programmable, verifiable, or borderless payments — limiting innovation in healthcare financing.

## 💡 Solution

This project introduces a **Solana-based healthcare payment gateway** that:

- Accepts **USDC payments via Solana Pay**
- Allows clinics to bill patients in **Naira**
- Confirms payments instantly and transparently on-chain
- Exposes APIs that can be embedded into existing EMR systems
- Requires no smart contract development

The system acts as a middleware layer between healthcare software and the Solana blockchain.

## ✨ Key Features

- 🧾 Bill generation in local currency (NGN)
- 🔄 Real-time fiat-to-USDC conversion
- 📱 Solana Pay QR code generation
- ⚡ Instant on-chain payment verification
- 🔍 Publicly verifiable transaction records
- 🔌 EMR-ready API design
- 🌍 Cross-border payment support

## 🏗️ Architecture Overview

The system is composed of three main layers:

Flutter Web / Mobile UI
        |
Backend API (Node.js / Firebase Functions)
        |
Solana Blockchain (USDC + Solana Pay)

- **Frontend (Flutter):** Bill creation, QR display, payment status
- **Backend:** Solana Pay URL generation and transaction verification
- **Blockchain:** Settlement and transparency via USDC on Solana

## 🔄 Typical Payment Flow

1. Clinic creates a bill in Naira via the web interface
2. Backend converts amount to USDC
3. Solana Pay QR code is generated
4. Patient or relative scans QR using a Solana wallet
5. USDC is transferred on-chain
6. Backend verifies the transaction
7. Clinic receives confirmation instantly

## 🩺 Use Cases

- Patient relatives paying hospital bills using USDC
- Cross-border payments for medical care
- NGO-funded healthcare sponsorships
- Transparent donation tracking for clinics
- Integration into hospital billing systems and EMRs

## 🔗 EMR Integration Vision

This project is designed to function as a **drop-in payment service**, similar to Paystack or Stripe, for healthcare software.

Future integrations will support:
- REST APIs for invoice creation
- Webhooks for payment confirmation
- SDKs for EMR vendors
- Patient-specific billing and sponsorship tracking

## 🤝 NGO & Donor Support

The platform enables NGOs and donors to:
- Fund clinics directly using USDC
- Sponsor specific patient bills
- Track fund utilization transparently on-chain
- Audit payments without relying on intermediaries

This opens new models for accountable healthcare financing.

## 🛠️ Tech Stack

- **Frontend:** Flutter (Web & Mobile)
- **Backend:** JavaScript (Node.js / Firebase Functions)
- **Blockchain:** Solana
- **Payments:** Solana Pay
- **Token:** USDC (SPL)

## 🚀 Roadmap

- [x] Solana Pay integration
- [x] USDC payment support
- [x] Web-based demo
- [ ] Mobile app support
- [ ] EMR SDKs
- [ ] NGO donation dashboards
- [ ] Multi-clinic support

## 🌱 Why Solana?

- Near-instant transaction finality
- Extremely low transaction fees
- Mature Solana Pay ecosystem
- Strong USDC support
- Ideal for real-time healthcare payments

