# Budget Thuis Usage

A demo app that shows a Customer how much of their mobile Bundles they have used. Branded after Budget Thuis. The UI is available in Dutch and English; the terms below are the canonical English names, with the Dutch UI term noted.

## Language

**Customer**:
The person who holds one or more Subscriptions and views their usage.
_Avoid_: User, account, client

**Subscription**:
A single mobile line, identified by its phone number, with its own Bundles. A Customer can hold several. Dutch UI: _abonnement_.
_Avoid_: Line, plan, number, contract

**Selected Subscription**:
The Subscription whose Bundles are currently shown. It is remembered between launches and defaults to the Customer's first Subscription.
_Avoid_: Active subscription, current number

**Bundle**:
A fixed allowance of data or calling that belongs to a Subscription for one period, with a limit that may be unlimited. Dutch UI: _bundel_.
_Avoid_: Package, plan, allowance, quota

**Data Bundle**:
A Bundle measured in megabytes of mobile data (e.g. "Data NL & EU"). Shown under the "Internet verbruik" heading.
_Avoid_: Internet bundle, mobile internet

**Calling Bundle**:
A Bundle measured in minutes that covers calls and SMS together (e.g. "Onbeperkt bellen & sms"). Shown under the "Telefoon verbruik" heading.
_Avoid_: Phone bundle, voice bundle

**Usage**:
The amount of a Bundle already consumed in the current period, shown against the Bundle's limit. Dutch UI: _verbruik_.
_Avoid_: Consumption, spend

**Daily Usage**:
The part of a Bundle's Usage that happened on one calendar day. The Daily Usage of all days adds up to the Usage on the Bundle's card, and the Bundle's detail screen lists them, most recent first. Dutch UI: _verbruik per dag_.
_Avoid_: Daily consumption, history, breakdown

**Unlimited**:
A Bundle with no limit; its Usage is still reported but has no ceiling. Shown as ∞.
_Avoid_: Infinite, no cap

**Renewal**:
The moment a Subscription's Bundles reset to fresh allowances. The overview counts down the days to it ("Nieuwe bundels"). Dutch UI: _nieuwe bundels_.
_Avoid_: Reset, refill, new period

**Tab**:
A top-level destination of the app: Dashboard, Timeline, Service or More.
_Avoid_: Section, page, screen

**Dashboard**:
The first Tab: the Customer's home screen, with a greeting header, a strip of Sections and the content of the selected Section.
_Avoid_: Home, overview (the Mobile Section's content is the mobile usage overview)

**Section**:
One topic area of the Dashboard: Mobile, Energy or Internet & TV. Only Mobile has content today.
_Avoid_: Tab, category, page
