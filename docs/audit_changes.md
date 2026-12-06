# OpenDoor audit changes

## Auditing groups

Universe and Wakemeup

## Changes we made

- Events date filter: we added the selected date as a heading above the event list. TalkBack users can use heading navigation to jump past the date filter buttons and reach the results for that date. (Commit `626b229`)
- Event form validation: when someone tries to save an event with invalid or missing information, the app sends the validation messages to TalkBack so the user can hear what to correct. (Commit `626b229`)
- Phone number entry: the signup form starts the phone field with a default valie of `+1` so users can enter a US phone number without having to type the country code themselves. The prefix is editable and can be removed. The form accepts a number entered without `+1`. (Commit `df5b78c`)
- Profile fields autofill: we added a display name field at signup. When the app loads the profile, it uses the display name and phone number from the signup page to initialize the respective fields on the profile page and then saves the profile. This saves user the hassle of having to type in their info again after creating their profile. (Commit `df5b78c`)

## Recommendations we declined

- Taking profile photos in the app: we kept the photo picker because users can take a picture with their phone's camera app and then select it from their photos. We considered this existing functionality enough for the app. Adding an option to take a photo in the app is too much complexity for barely any reward back.
- Swiping between potential friend cards with TalkBack: we kept the card interact because TalkBack already has a gesture for horizontal scrolling. The strandard gesture is a two finger swipe left or right.

