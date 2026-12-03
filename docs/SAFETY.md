# Safety & Privacy Notes

BhashaBridge is an 18+ language exchange MVP. Safety is a product requirement, not an optional add-on.

## Current MVP safety features

- **Age gate**: onboarding requires 18+ confirmation.
- **Terms/privacy acknowledgement**: onboarding requires acceptance.
- **Report/block UI**: available from chat menu; stored locally in demo mode.
- **Safety center**: tips and policy summaries.
- **Contact-detail warning**: chat warns when messages look like phone/email/contact sharing.
- **Account deletion/reset**: local demo data can be deleted/reset from profile.
- **AI disclosure**: AI Tutor discloses AI identity and data-use warning before use.

## AI safety

- AI is accessed only through backend endpoints.
- API keys are never shipped in the Flutter app.
- User sees disclosure: “AI can make mistakes” and “do not share personal/sensitive details”.
- Gemini data-use disclosure is shown in-app; verify exact wording required by current Google policies before production.
- Daily limits prevent accidental overuse on free tier.

## Not yet production-complete

- No centralized moderation queue.
- No real-time abuse detection backend.
- No identity verification/KYC.
- No end-to-end encrypted messaging implementation.
- No real call recording consent system because real calls/recording are not implemented.

## Before production launch

1. Add real backend moderation and report review.
2. Add server-side enforcement for blocks/reports/rate limits.
3. Add privacy policy, terms, community guidelines, and support contact.
4. Implement account deletion across all backend systems.
5. Review local laws/privacy requirements for target regions.
6. Add age-appropriate/adult-only store listing controls as required.
7. Conduct security review for auth, rules, storage, and API abuse.
