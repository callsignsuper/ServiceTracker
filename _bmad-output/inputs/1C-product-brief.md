# Phase 1C — Product Brief Input

> **Workflow:** `bmad-product-brief`
> **Agent:** Analyst
> **Start in a fresh chat.**
> **Prerequisites:** Feed this after brainstorming and market research are complete.

---

Create a product brief for "ServiceTrack" — a unified iOS app for tracking
service and maintenance across all asset types a household manages.

## PROBLEM
People own cars, motorcycles, boats, AND homes — all requiring regular
maintenance. Today they use separate apps for vehicles and home, or rely on
spreadsheets, paper, and memory. This leads to missed services, forgotten
warranties, lost receipts, and costly emergency repairs.

## SOLUTION
A single, beautifully designed iOS app that tracks maintenance for ANY asset
type — vehicles tracked by mileage/hours, homes tracked by date/season — with
smart reminders, expense tracking, document storage, and household sharing.

## TARGET USERS
- **Primary:** Homeowners aged 30-55 who own 2+ vehicles and a property
- **Secondary:** Car/boat enthusiasts who want meticulous service records
- **Tertiary:** Landlords/property managers with vehicles + rental properties

## ASSET TYPES
1. **Cars/Trucks** — mileage (km/miles) + date-based intervals
2. **Motorcycles/Bikes** — mileage + date-based intervals
3. **Boats/Watercraft** — engine hours + date-based intervals
4. **Home/Property** — date/seasonal intervals, organized by system
   (HVAC, plumbing, electrical, roof, appliances, exterior, etc.)

## CORE FEATURES
1. **Asset Dashboard** — all assets at a glance with health status (green/yellow/red)
2. **Service Logging** — date, description, cost, provider, notes, photo attachments
3. **Smart Reminders** — by date, mileage, engine hours; push notifications;
   seasonal home reminders; overdue escalation
4. **Pre-built Templates** — common services per asset type (oil change, hull
   cleaning, HVAC filter, gutter cleaning, etc.)
5. **Expense Reports** — cost per asset, per category, per time period; charts
6. **Document Vault** — warranties, manuals, insurance, registration per asset;
   camera receipt scanning
7. **iCloud Sync** — seamless across iPhone/iPad
8. **Family Sharing** — household members can view/edit shared assets

## MONETIZATION
- **Free:** up to 3 assets, basic logging + reminders
- **Pro** ($4.99/month or $39.99/year): unlimited assets, document vault,
  PDF export, advanced reports, family sharing

## TECH STACK
- SwiftUI (iOS 17+)
- SwiftData for local persistence
- CloudKit for iCloud sync
- UserNotifications for reminders
- VisionKit for receipt/document scanning

## DESIGN PRINCIPLES
- Clean, minimal UI with clear asset-type iconography
- Color-coded health status (green = current, yellow = upcoming, red = overdue)
- Dark mode support
- Tab bar: Dashboard | Assets | Add Service | Reports | Settings

## COMPETITIVE ADVANTAGE
First app to unify vehicle AND home maintenance in one experience.
Eliminates app-switching. One subscription covers everything you maintain.
