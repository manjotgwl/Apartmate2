Reflection for OpenDoor: 

Course topics we applied, and how we applied them: 
1. We applied Accessing Phone Sensors by using the GPS position with the dart geolocator package. We used the geolocator to determine how far the user was from each event, allowing users to filter which events are shown on their page by distance. If the user does not have an available location, we just list all the events taking place. We also use it to indicate where an event is taking place. When a user creates a new event, the geocoding package turns a place name into map coordinates to use to calculate distances from users to events. 

2. Interacting with web services using APIs. We implemented this by using the Google Calendar API. On an events page, we can add events to the google calendar which allows users to sign in with google. This utilizes the google apis package and calls the Google Calendar REST API, inserting the title and details, start and end time into the user's main google calendar. Without a google account, the user cannot add this event to their google calendar. In the case that a user does not have a google account, the app indicates that it could not add the event to their calendar. 

3. Undo and Redo. We implemented this feature by having the text fields in event creation have undo and redo buttons next to the text box so that users can undo and redo their typing. There are undo and redo buttons for the title and detail fields for the events, using Flutter's UndoHistoryController. When the undo and redo buttons are pressed, the field moves through the history.

4. Data Persistence: There are multiple users and profiles on our app, different events, friends, and forum posts which requires data persistence. Shared data is stored in Supabase in data tables. A database function checks the event's spot in the database so two people can't take the last spot in the event at the same time. Profile photos are also in Supabase's storage. The repository folders contain the classes that query Superbase and turns the rows of data into Events/Friends/Prifiles. The screen rebuilds fromthe providers without touching the database because the repository classes turn the data into Dart models that call notifyListeners(), and tha databse updates in real time. 

5. Internationalization: We applied internationalization for users who prefer using Spanish. We did this by implementing translation files for Spanish, and Flutter generates the AppLocalizations class from them. On the profile page, users can choose English or Spanish, or choose it through their phone's primary language. The date and time formatting also changes using Flutter's MaterialLocalizations class because different languages word their dates and times differently. 

In addition to the topics above, we also implemented integration tests by using fake repositories so the app can run without the internet, testing for sign in connectivit, events, the borrowing forum, friends, location, and profiles. We utilized the provider, views, and models app architecture taught during class so that the screens will never directly access the supabase data tables, and the app's state and rules are isolated to the providers. The repositories contain the classes that access data outside the app such as tha databases, google apis, and gps. 

For Designing and Accessibility, we added semantic labels to all non-text content so that visually impaired users who are using accessibility features such as VoiceOver or TalkBack can still navigate the app. We also ensured that our app followed the WCAG color contrast guidelines to ensure that all of our text and buttons can be seen clearly. As for design principles, we followed Design Tip 7 by making tap targets large enough to press, and Design Tip 3: Minimizing saturated colors. We went with a pastel theme with a few saturated accents, making sure not to overwhelm the screen with too many bright widgets. 

Citations: 
We did not utilize significant portions of starter code for any part of this project. We also did not explicity ask for TA/Instructor help on project contents. We used Claude Sonnet for the project to help generate portions of the code, especially parts that required knowledge of frameworks beyond class content or long portions of the views. We utilized the supabase flutter package, geolocator, geocoding, shared_preferences, google_sign_in, googleapis, image_poicker, internet_connection_checker_plus for outside pakcages. 
Here is a summary of the main prompts we used to the best of our ability:

    how to connect google calendar to widget actions in flutter

    do the events need a supabase setup?

    create an sql script for making an events table in supabase

    flutter command to create geolocater package and connect with location permissions

    what information do I need to keep track of in my location repository, including what kinds of methods and fields?

    how to use .onPostgresChanges 

    show me a list of dart resources to use for my event_repository


    what are some required methods for the event provider and how can I implement the constructor in an efficient way that works with all the other pages, and what are some flutter and dart doc links I can use

    How do I approach loading the attendees for the event provider

    Show me some skeleton architecture of the event_repository

    how to throw an error in the calendar repository if the calendar isn't set up yet

    request permissions from android for location in the android file, do the same for ios

    connect main and also the authorization gate so that users can have preferences saved when they close the app

    aesthetic color scheme for the events page and creating the day of the week buttons that only change the bottom half of the screen to show the events for that day

    Create the rounded edge buttons of the events page for days of the week and containers for each event with a button allowing users to rsvp

    Add a button to middle of page allowing users to change the range in which they want to see the events, rounded 

    Create a checkmark allowing users to add events to their google calendar, grab information from providers as needed and give a list of icon buttons for type of event 

    For all current buttons on the page, darken the background color when it is clicked. 

    Limit dates to 14 days from today instead of just 1 week

    Lean my buttons towards the left side of the screen and space them apart evenly instead of having them in the middle of the screen, and show proper icons for each of the buttons including type of study, time, location, etc.

    create an events helper view to standardize event box containers, icons, null errors, and also locations

    how to set up conditionals for rsvp button in events

    how to set up google calendar with the program using the computer's app signing fingerprint and how to connect google calendar account with the user's login

    Create the google sign in packages using the google cloud api with android and ios support that I just added, and using the google sign in extention, by rewriting the calendar_repository I already have

    Create the google web client url to put in env

    Add profile changing compatibility to the profile page, and show me how to ask the ios or android users for permission to access their photos. use image_picker package in flutter

    create a constructor that supports a friend adding system including the states of a friend based on whether the req is pending or completed and create a list of these in the profile

    Create a friend repository that reads and writes the friend requests into supabase

    create an sql query that shows what is missing from the supabase chart and what I have to add

    Create bolder upcoming events cards by assigning different icons to each type of event 

    how to prevent the +1 from being required for adding phone numbers 

    Autofill the profile information upon login 

    Create a view for the forum provider for borrowing things that requires the user's contact information

Having generative AI was incredibly helpful when navigating the sheer bulk of views and providers required for the project, as well as walking us through how to use the variety of new packages required to execute our idea. For example, generative Ai helped us figure out how to create accounts for users and get locations from place names, as well as how to store friend requests and create events using the google calendar API. Aside from learning how to implement packages, it also helped us with course content we already understood such as creating views and visually pleasing widgets. Although we did the bulk of this ourselves, there were certain pages that would take a lot of manual writing to complete, so we used claude sonnet to help us complete the views and clean up spacing. An unhelpful part was that claude code could not see the databases outside of our project, so we had to navigate supabase errors on our own, but it was not a huge roadblock. 

How doing this project challenged and/or deepened each of your understanding of the technical methods or topics relevant to your project, including the five (or more) required techniques you used in your project: 

Our implementation of the app required us to utilize several packages that we were unfamiliar with, including google calendar and supabase which were the hardest to understand. We deepend our knowledge on how to call the API, and how to set up access for google users while making it compatible for Web, Android, and iPhone. We learned that Google checks which accounts can sign in and uses a SHA fingerprint to give access. For undo and redo, we learned that flutter has built in UndoHistoryController which made it easier to implement multiple undo redo widgets for different fields. The part where we learned the most from was Data Persistence. Since we had to store data accross numerous users, we learned how to utilize Supabase and how to enforce who can change what in the app. For internationalization, we learned that hardcoded text shouldnt live in the widgets if we want to support multiple languages, because it makes it hard to change what is displayed in a widget. Lastly, for the GPS, we learned how to read locactions, and we were challenged by learning how to handle null cases in the event that locations werent available or permissions were denied on someone's device. 

Describe what changed from your original concept to your final implementation and explain why your group made those changes from your original design vision: 

The biggest change we made was that we were originally going to allow users to chat with people of similar interests by clicking a chat icon on someone's reccommended profile on the homepage, which would open a new chat. We replaced this with a forum instead where people can post about whether they need something or what they want to give away. We agreed that the chat would make our scope too big and it was going to be quite hard to store everyone's chat history and display them properly, and we did not want to handle notifications. The forum still meet's our app's needs for people to borrow/give away items without needing a chat. We also added pre-determined interest categories that a user can add to their profile. This allows people to have a better understanding of the person, and allows us to sort reccomendations based on shared interests instead of just location. We did this because we want people to get to know others based on interests instead of proximity.

Describe two areas of future work for your app, including how you could increase the accessibility and usability of this app: 

One element we want to change is add spoken updates when something on the screen changes. Right now, if a user were to successfully RSVP to an event, or finished posting something on the forum, the screenreader does not say anything and theres no way to know whether the update was successful. We would fix this by having the screen reader say when an event fills up or a friend request arrives with SemanticsService.sendAnnouncement when the page updates. 
Another part we would change is to implement more privacy settings. Right now, the user's phone number/email is visible to everyone using the app which poses as a spam risk. I would make it so phone numbers are only available to the people in the friends list. We would do this by moving phone numbers to their own table in Supabase that only allows accepted friends to read them. 

Finally: thinking about CSE 340 as a whole:
 What do you feel was the most valuable thing you learned in CSE 340 that will help you beyond this class, and why?
 We felt that learning about app architecture was the most valuable part of CSE 340. Learning about how to layer the app using models, providers, has helped us understand the logic behind how to update, separate, and display data on a screen, and how information is passed back and forth between providers and views. If we were to build an app in the future whether for personal projects or for work, the architecture won't feel as unfamiliar to us. 

If you could go back and give yourself 2-3 pieces of advice at the beginning of the class, what would you say and why? (Alternatively: what 2-3 pieces of advice would you give to future students who take CSE 340 and why?)

1. Start projects early because even though a project concept may seem simple, creating views that you are satisfied with takes time. Views were a huge time sink for us and procrastinating doesn't leave room for creativity. 
2. Don't be afraid of being creative with how your app feels and looks. Not everything has to be a rectangular widget, and the effort you put into class directly correlates to how much you learn. The urge to create something simple looking just to get the assignment done is tempting but you will regret not taking the time to learn how to make something look amazing.
