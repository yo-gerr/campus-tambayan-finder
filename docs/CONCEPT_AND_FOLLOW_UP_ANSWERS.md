OCTOBER 29, 2026.

> **Tracking copy.** This file mirrors the team concept and the client's follow-up
> answers. It is kept with the project brief and is not part of the delivered app.
>
> Status key:
>
> - <span style="color:#1a7f37">✅ **Implemented**</span> — supported by the current application.
> - <span style="color:#9a6700">🟡 **Partial**</span> — some of the described behavior exists; the rest is pending or waiting on data.
> - ⬜ **Not yet** — not built, deferred, or outside current scope.
>
> 🔗 marks a linked follow-up question in the project brief or MVP plan.

The proposed application aims to help students find suitable tambayan places within Malinta, Valenzuela City, particularly near PLV Annex and CPAG. It will help students choose places based on their available time, budget, preferred environment, and emotional needs.

Agreed Features and Specifications

A. Platform and Language

<span style="color:#1a7f37">✅ **1. Android Application**</span>

The team chose Android as the target platform because it is widely used by students and supports convenient access to maps and location-based features.

<span style="color:#1a7f37">✅ **2. Language Options**</span>

The application will support Filipino (Tagalog) and English to make it accessible and easy to understand for students.

B. Location Listings and Categories

<span style="color:#1a7f37">✅ **3. Place Categories**</span>

The application will feature different types of student-friendly locations, including:

- Tambayan spots
- Coffee shops
- Open spaces and parks
- Karinderyas and affordable eateries
- Other suitable places for studying, eating, relaxing, and socializing

<span style="color:#9a6700">🟡 **4. Initial Location Coverage**</span>

The initial coverage will be limited to Malinta, Valenzuela City, particularly the areas near PLV Annex and CPAG.

- 🔗 Follow-up: [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions) · [MVP plan › Phase 1](MVP_PLAN.md#phase-1---confirm-and-load-the-teams-place-listings)
- *The app already ships fixed PLV Annex and CPAG map anchors and uses Malinta in its copy. The real 15–20 verified listings for that area are still pending.*

<span style="color:#9a6700">🟡 **5. Location Information and Data Collection**</span>

The development team will gather and manage the initial list of establishments and locations. The information may include:

- Establishment name and address
- Photographs
- Available amenities
- Estimated prices
- Operating hours
- Other relevant information for students

The team will verify the information as much as possible and seek appropriate permission from establishment owners before publishing photographs or other materials when necessary.

- 🔗 Follow-up: [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions)
- *Every listed field has a place in the data model and the detail view. What is missing is the team's real data, photo permissions, and verification, which remain open items.*

⬜ **6. Estimated Travel Time**

The application will display estimated travel times from PLV Annex or CPAG to selected locations. Estimates may vary depending on the route and mode of transportation.

- 🔗 Follow-up: [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions) · [MVP plan › Phase 5](MVP_PLAN.md#phase-5---estimated-travel-time)
- *Deferred. The current map phase opens directions in Google Maps instead of showing an in-app ETA.*

<span style="color:#1a7f37">✅ **7. Operating Hours**</span>

Each listing will display the establishment’s opening and closing times and the days when it is open or closed, based on the latest available information.

- *Each listing can now store a per-day schedule. The detail view lists the week, marks days as closed, and shows an "open now" or "closed now" state. Days without data stay silent instead of reading as closed.*

C. Amenities, Comfort, and Budget Filters

<span style="color:#1a7f37">✅ **8. Amenities and Comfort Filters**</span>

Users will be able to filter locations according to their preferences, including:

- <span style="color:#1a7f37">✅ Free Wi-Fi</span>
- <span style="color:#1a7f37">✅ Air conditioning</span>
- <span style="color:#1a7f37">✅ Electrical outlets</span>
- <span style="color:#9a6700">🟡 Estimated capacity and spaciousness</span> — 🔗 [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions) · [MVP plan › Decisions and inputs still needed](MVP_PLAN.md#decisions-and-inputs-still-needed)
- <span style="color:#1a7f37">✅ Indoor or outdoor setting</span>
- <span style="color:#1a7f37">✅ Suitability for studying, eating, relaxing, or socializing</span>

*Capacity is represented only by a single boolean "Roomy" amenity, so there is no numeric seat estimate or size bucket yet.*

<span style="color:#1a7f37">✅ **9. Price Range and Budget Filter**</span>

Users will be able to set a preferred budget to find places that match their spending limits. Listings will include estimated prices or price ranges whenever reliable information is available.

- 🔗 Follow-up: [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions) · [MVP plan › Decisions and inputs still needed](MVP_PLAN.md#decisions-and-inputs-still-needed)
- *Budget chips and optional price ranges are implemented. Two details are still open: prices are optional rather than required, and a budget is currently matched against the lowest estimated spend.*

D. User Experience and Accessibility

<span style="color:#1a7f37">✅ **10. Basic Instructions**</span>

When users open the application for the first time, an introductory pop-up or guide will explain how to use its main features. Instructions will also remain accessible within the app.

⬜ **11. Location Permission**

The application will request permission to access the user’s device location when needed for location-based features.

- 🔗 Follow-up: [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions)
- *No device-location feature exists yet, so no location permission is requested. The app can be used without granting one.*

<span style="color:#1a7f37">✅ **12. Online Application**</span>

The application will be available digitally through Android devices. An internet connection may be required to access updated listings, maps, and location-based services.

⬜ **13. Anonymous Nicknames**

Users may use nicknames instead of their full names to support privacy and encourage comfortable participation.

- 🔗 Follow-up: [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions) · [MVP plan › Phase 4](MVP_PLAN.md#phase-4---optional-mood-check-in)
- *Depends on the mood check-in, which is not built. The stored design avoids linking a response to a user profile.*

⬜ **14. Optional Mood Tracking**

The application may include an optional mood check-in after a user visits a listed location. Possible responses include:

- Happy
- Relaxed
- Stressed
- Sad

This feature connects the project to psychology by exploring how students’ environments and experiences may relate to their moods and well-being.

- 🔗 Follow-up: [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions) · [MVP plan › Phase 4](MVP_PLAN.md#phase-4---optional-mood-check-in)
- *Not built. Consent, nickname necessity, storage, retention, access, and deletion are all open.*

F. Establishment Management and Access

<span style="color:#1a7f37">✅ **15. Shop Owner Access**</span>

Shop owners will not be required to create accounts, log in, submit identification through the application, or make online payments. The development team will manage the initial establishment listings and updates.

G. Terms, Conditions, and Legal Considerations

⬜ **16. Terms and Conditions**

The application will establish rules and guidelines for proper use, accurate location information, respectful behavior, mood, and reporting inaccurate listings.
The team will consider relevant Philippine laws, including:

- Data Privacy Act of 2012 (RA 10173) — relevant to the collection, use, storage, and protection of personal information, including applicable location and mood-related data.
- Consumer Act of the Philippines (RA 7394) — potentially relevant to consumer protection concerns, including misleading information where applicable.

The team will review the applicable requirements to help ensure that the application handles user information responsibly and presents establishment details accurately.

- 🔗 Follow-up: [brief › Privacy, accuracy, and legal considerations](PROJECT_BRIEF.md#privacy-accuracy-and-legal-considerations)
- *Terms, in-app reporting, and legal review are not implemented. This is a scope and legal question, not a missing screen. Nothing here should be read as a claim of legal compliance.*

Team Responsibilities and Initial Data Collection

The development team will take responsibility for gathering the initial location list, photographs, addresses, amenities, estimated prices, and operating hours as much as possible.

The team will also verify the information and seek appropriate consent or permission when needed before publishing establishment-specific photographs or materials.

Meeting Agreement

All the decisions listed above reflect the agreements reached during the meeting held today. All members agreed with the proposed features, scope, and initial responsibilities, and no disagreements were raised.

Note: These are the team’s agreed plans and proposed specifications. Final implementation details may be adjusted based on technical feasibility, testing, and applicable legal requirements.

Additional follow-ups raised after this document

These are not part of the client's original copy. They are tracked in the project brief.

- 🔗 Closed places on the map — [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions) · [MVP plan › Decisions and inputs still needed](MVP_PLAN.md#decisions-and-inputs-still-needed)
  - The map shows every listing, including places that are closed right now. Should a closed place's pin be hidden, or kept visible but marked as closed? Should closed places also be left out of the place list by default, or only when the "Open now" filter is on?
- 🔗 24-hour places — [brief › Decisions and open questions](PROJECT_BRIEF.md#decisions-and-open-questions)
  - The app has no value for a place that stays open around the clock, so identical opening and closing times are read as unknown instead of 24 hours. Should a 24-hour place get its own value, or is an around-the-clock schedule not needed for these listings?


#

Question

Answer/Decision

1. Ano ang expected na deliverable? Clickable prototype lang, installable APK para sa class presentation/testing, or app na ipu-publish sa Google Play? Kailangan din ba ng separate public webpage na magpapakilala sa app at may download link? Separate scope ito sa Android app, at maaaring may dagdag na hosting/domain or publishing costs.

Installable Android APK for class presentation and testing lang po

No need to publish the app on Google Play

2. Ano ang deadline at top must-have features para sa presentation? Paki-rank kung alin ang pinaka-importante sa first version: place listings/details, filters, map, travel estimates, bilingual text, at introductory guide. Makakatulong ito para ma-prioritize natin yung features na kaya sa deadline 

A. Place listings and details

B. Map

C. Mood

D. Estimated travel time

E. Filipino and English language options

F. Introductory guide

3. Ano ang ibig sabihin ng “available time” sa concept? Travel time ba papunta sa place, o gaano katagal puwedeng tumambay ang student? Nabanggit din sa document ang operating hours at estimated travel time, kaya gusto ko lang makumpirma kung alin ang ibig sabihin ninyo.

Operating hours of the shop po (Opening and closing times) and estimated travel time going to the place

4. Paano ninyo gustong gumana ang directions? Puwedeng ipakita ng app ang place, tapos bubuksan ang directions sa Google Maps. Mas simple ito dahil kumpleto na roon ang navigation, at puwedeng makabawas sa development work at paggamit ng routing service—pero lilipat ang user sa ibang app.
Alternatively, puwedeng magpakita ang app ng estimated travel time mismo, pero mas dagdag itong integration, testing, at posibleng service cost. Alin ang mas importante sa inyo?

Okay na po yung i-redirect po sila sa google maps

5. Ilang listings ang target, at ano ang inaasahan ninyong contribution ko sa pagbuo ng listahan? Nakasulat sa concept na ang development team ang mangangalap at magma-manage ng initial listings, kasama ang details at photos. Para malinaw ang workload, pakisabi:
Ilang places ang target sa first version?
May maibibigay ba kayong compiled list, photos, at available details?
Inaasahan ba ninyong kasama sa trabaho ko ang pag-research, pagpunta o pag-contact sa establishments, pagkuha ng photos, at pag-verify ng prices at operating hours? Puwede bang ibigay ang information sa spreadsheet o agreed template?

A. Target listings po namin

15-20 establishments only

B. The team would provide a compiled list of establishments along with photos and available information

C. Included po ung establishment names, locations, descriptions, operating hours and prices

6. Para sa pag-update ng listings, mas simple at mas pasok sa budget kung authorized team members lang ang mag-e-edit manually sa database provider’s dashboard—walang custom admin screen sa app. Kung gusto ninyo ng sariling admin screen para magdagdag o mag-edit ng places, kailangan ko itong buuin at i-test bilang hiwalay na feature, kaya makaaapekto ito sa presyo at timeline. Alin ang gusto ninyo para sa first version?

No need na raw po for a separate admin screen and authorized members nalang po ang makakapag edit ng mga informations

7. View-only ba ang students, o kailangan nilang mag-post ng ratings/comments? Nabanggit ang nicknames at optional mood check-in. Gusto ba talaga ninyo na ma-link ang mood responses sa parehong nickname over time? Kahit walang totoong pangalan, puwede pa ring masundan ang activity ng isang user gamit ang persistent nickname. Mas simple at mas privacy-friendly na option ang gawing optional ang mood check-in at hindi ito i-link sa persistent user profile. Alin ang mas bagay sa project ninyo?

A. For browsing lang po ung app para makakita sila ng available tambayan

B. Optional mood check-in nalang din po with their nicknames

C. Mood responses should not be linked to a user profile

8. Ano ang preference ninyo tungkol sa recurring service costs at payment details? Uunahin ko ang options na walang recurring fee at hindi nangangailangan ng card kung kaya ng requirements. Pero may free tiers na may limits, maaaring mag-pause, o nangangailangan pa rin ng billing setup para sa ilang feature. Kung may kailangang paid service o card, magbibigay muna ako ng estimate at hihingi ng approval bago ito i-enable. Okay ba ang ganitong approach?

Okay naman po

9.May required bang programming language, framework, o Android version mula sa school? Kung wala, ako ang magrerekomenda ng tools base sa requirements at budget.

Wala po

10. Ano ang final app name, at sino ang magbibigay ng logo, photos, at iba pang assets? Kung wala pang logo, puwede muna tayong gumamit ng simple text-based placeholder para hindi ma-delay ang prototype.
Still on going pa po ang creation logo designs and such

